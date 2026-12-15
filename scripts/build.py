"""Build both offline Mac editions deterministically. Run with Python 3.9+."""
from pathlib import Path
import argparse
import hashlib
import json
from io import BytesIO
import zipfile

ROOT = Path(__file__).resolve().parents[1]
EDITION = {"logbook": "Logbook-Mac", "isd-logbook": "ISD-Logbook-Mac"}


def read(rel):
    p = ROOT / rel
    if p.resolve() != p or not p.is_file():
        raise ValueError(rel)
    return p.read_bytes()


def digest(data):
    return hashlib.sha256(data).hexdigest()


def checksums(files):
    return "".join(f"{digest(data)}  {k}\n" for k, data in sorted(files.items())).encode()


def chooser():
    """Fill the offline course picker from the same catalog the installer reads."""
    page = read("profiles/isd/Choose-Courses.html").decode()
    rows = [s.split("\t") for s in read("profiles/isd/subjects.tsv").decode().splitlines()]
    if not rows or any(len(row) != 6 for row in rows) or len({row[1] for row in rows}) != len(rows):
        raise ValueError("Invalid subject catalog")
    marker = "/* CATALOG */[]"
    if page.count(marker) != 1:
        raise ValueError("Course picker template mismatch")
    data = json.dumps(rows, ensure_ascii=False, separators=(",", ":")).replace("<", r"\u003c")
    return page.replace(marker, data).encode()


def edition(name):
    files = {"install.pl": read("scripts/install.pl")}
    for key in ("project-rules.md", "log-guide.md", "quickstart.md", "SKILL.md", "agents/openai.yaml"):
        out = "README.md" if key == "quickstart.md" else f"{name}/{key}" if key in ("SKILL.md", "agents/openai.yaml") else key
        files[out] = read(f"skills/{name}/{key}")
    for key in ("logbook.pl", "files.pl", "reviews.pl"):
        files[f"{name}/scripts/{key}"] = read(f"core/{key}")
    files[f"{name}/references/guide.md"] = read("core/guide.md")
    if name == "isd-logbook":
        files["subjects.tsv"] = read("profiles/isd/subjects.tsv")
        files["Choose-Courses.html"] = chooser()
        for item in ("chat-titles.tsv", "Chat-Titles.html"):
            files[item] = read("profiles/isd/" + item)
    files["CHECKSUMS.txt"] = checksums(files)
    return files


def pack(folder, contents, executable=()):
    output = BytesIO()
    with zipfile.ZipFile(output, "w") as zf:
        for relative, payload in sorted(contents.items()):
            item = zipfile.ZipInfo(f"{folder}/{relative}", (2026, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = (0o100755 if relative in executable else 0o100644) << 16
            # Store small files verbatim for byte-identical builds across zlib versions.
            zf.writestr(item, payload, compress_type=zipfile.ZIP_STORED)
    return output.getvalue()


def build():
    outputs = {f"{edition_name}.zip": pack(edition_name, edition(name))
               for name, edition_name in EDITION.items()}
    outputs["SHA256SUMS"] = checksums(outputs)
    return outputs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="read-only check of all release bytes")
    args = parser.parse_args()
    directory = ROOT / "downloads"
    if directory.is_symlink():
        raise SystemExit("Invalid downloads path")
    if not args.check:
        directory.mkdir(exist_ok=True)
    for key, payload in build().items():
        output = directory / key
        if output.is_symlink() or (output.exists() and output.stat().st_nlink != 1):
            raise SystemExit(f"Unsafe target: {key}")
        if args.check and (not output.is_file() or output.read_bytes() != payload):
            raise SystemExit(f"Stale release: {key}")
        if not args.check and (not output.exists() or output.read_bytes() != payload):
            output.write_bytes(payload)
        print(f"{digest(payload)}  {key}")


if __name__ == "__main__":
    main()

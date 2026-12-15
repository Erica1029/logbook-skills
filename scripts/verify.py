"""Read-only release gate. Optional --export emits an allowlisted source archive outside this tree."""
import argparse
import io
import re
import struct
from pathlib import Path
from urllib.parse import unquote
from zipfile import ZipFile
import build

ROOT = build.ROOT
PUBLIC = {
    ".gitattributes", ".gitignore", "README.md", "README.en.md", "INSTALL.md",
    "core/guide.md", "core/logbook.pl", "core/files.pl", "core/reviews.pl",
    "profiles/isd/Choose-Courses.html", "docs/usage.md", "docs/isd.md", "docs/verification.md",
    "profiles/isd/chat-titles.tsv", "profiles/isd/Chat-Titles.html",
    "scripts/Start.command", "scripts/install.pl", "scripts/build.py", "scripts/verify.py",
    "profiles/isd/subjects.tsv", "tests/preview.cjs", "tests/test_logbook.py",
    "downloads/Logbook-Mac.zip", "downloads/ISD-Logbook-Mac.zip", "downloads/SHA256SUMS",
}
for edition in build.EDITION:
    for item in ("SKILL.md", "agents/openai.yaml", "references/guide.md", "log-guide.md", "project-rules.md", "quickstart.md"):
        PUBLIC.add(f"skills/{edition}/{item}")
PUBLIC.update(f"docs/assets/{im}.png" for im in ("logbook", "logbook-en", "example", "example-en", "courses", "chat-titles"))

DANGER = re.compile(
    r"(?i)(?:/Users/[\w.\-]+/|/home/[\w.\-]+/|/private/(?:tmp|var)/[a-z]|"
    r"[\w.+-]+@(?!(?:example\.)?invalid\b|example\.invalid\b)[\w.-]+\.[a-z]{2,}|"
    r"-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[a-z0-9]{20,}|github_pat_[a-z0-9_]{30,}|"
    r"sk-[\w-]{22,}|https?://(?:[^/]+\.)?(?:figma\.com|instructure\.com|drive\.google\.com)/|"
    r"^\s*<!-- (?:isd-day-v1|logbook-day-v2) -->\s*$|<!-- logbook-view-v2 [0-9a-f]{64}|"
    r"\b[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\b)"
)


def check(ok, reason):
    if not ok:
        raise SystemExit(reason)


def scan(label, data):
    if label.endswith(".png"):
        check(data[:8] == b"\x89PNG\r\n\x1a\n", f"Invalid PNG: {label}")
        pos = 8
        while pos < len(data):
            n, kind = struct.unpack(">I4s", data[pos:pos+8])
            check(kind in (b"IHDR", b"IDAT", b"IEND", b"sRGB", b"gAMA", b"cHRM", b"pHYs", b"PLTE", b"tRNS"),
                  f"Unexpected image metadata: {label}")
            pos += 12+n
        check(pos == len(data) and kind == b"IEND", f"Truncated image: {label}")
        return
    if label.endswith(".zip"):
        with ZipFile(io.BytesIO(data)) as z:
            check(z.testzip() is None, "Bad ZIP")
            for name in z.namelist():
                check(not name.endswith(".zip"), "Unexpected nested ZIP")
                scan(name, z.read(name))
        return
    text = data.decode("utf-8")
    for n, line in enumerate(text.splitlines(), 1):
        check(not DANGER.search(line), f"Review possible private value in {label} line {n}")


def verify_links(files):
    for key, payload in files.items():
        if not key.endswith(".md") or key.endswith(("log-guide.md", "quickstart.md")):
            continue
        for url in re.findall(r"\]\(([^()\n]+)\)", payload.decode()):
            if url.startswith(("https://", "#")):
                continue
            path = (ROOT / key).parent / unquote(url.split("?")[0].split("#")[0])
            check(path.is_file() and path.resolve().is_relative_to(ROOT), f"Broken local link {key} -> {url}")


def verify():
    actual = set()
    for p in ROOT.rglob("*"):
        rel = p.relative_to(ROOT)
        if rel.parts[0] == ".git":
            continue
        check(not p.is_symlink(), "Unexpected symlink")
        if p.is_file() and p.name != ".DS_Store" and "__pycache__" not in rel.parts:
            actual.add(rel.as_posix())
    check(actual == PUBLIC, f"Release file mismatch: {sorted(actual ^ PUBLIC)}")
    files = {k: build.read(k) for k in sorted(PUBLIC)}
    for name, data in build.build().items():
        check(files["downloads/"+name] == data, f"Rebuild {name}")
    for name, payload in files.items():
        scan(name, payload)
    for edition in build.EDITION.values():
        name = f"{edition}.zip"
        archive = files["downloads/" + name]
        row = f"| `{name}` | `{build.digest(archive)}` |"
        check(files["INSTALL.md"].count(row.encode()) == 1, f"Stale install guide hash for {name}")
        with ZipFile(io.BytesIO(archive)) as z:
            for info in z.infolist():
                check(not info.filename.endswith(".command") and (info.external_attr >> 16) == 0o100644, "Unexpected launcher or file mode")
    verify_links(files)
    fingerprint = build.digest(build.checksums(files))
    print(f"PASS {len(files)} files, 2 reproducible installers, local links, metadata and text checks")
    print(f"Content manifest SHA-256 {fingerprint}")
    return files


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--export", type=Path)
    parser.add_argument("--list", action="store_true")
    opts = parser.parse_args()
    files = verify()
    if opts.list:
        print("\n".join(files))
    if opts.export:
        to = opts.export.resolve()
        check(not to.is_relative_to(ROOT) and to.suffix == ".zip" and not opts.export.is_symlink(), "Choose a fresh ZIP outside this tree")
        data = build.pack("logbook-skills", files, {"scripts/Start.command"})
        if to.exists():
            check(to.read_bytes() == data, "Destination already used")
        else:
            with to.open("xb") as h:
                h.write(data)
        check(to.read_bytes() == data, "Export readback failed")
        print(f"Source ZIP {build.digest(data)}")

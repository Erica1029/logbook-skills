"""Local black-box integration tests. All material is fictional and stays in a temp tree."""
import concurrent.futures
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import select
import subprocess
import sys
import tempfile
import time
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
PERL = "/usr/bin/perl"
GEN, ISD = "Logbook-Mac", "ISD-Logbook-Mac"
WEEK = "2024-02-29"
DAY = "2024-02-27"


def digest(data):
    return hashlib.sha256(data).hexdigest()


def tree(root):
    return {str(path.relative_to(root)): digest(path.read_bytes()) for path in root.rglob("*")
            if path.is_file() and not path.is_symlink()}


def command(args, cwd, data="", ok=True, env=None):
    p = subprocess.run(args, cwd=cwd, text=True, input=data, capture_output=True, env=env, timeout=20)
    if (p.returncode == 0) != ok:
        raise AssertionError((args, p.returncode, p.stdout, p.stderr))
    if ok and p.stderr:
        raise AssertionError(p.stderr)
    return p.stdout if ok else p.stderr


def unpack(zip_path, dest):
    with zipfile.ZipFile(zip_path) as z:
        for item in z.infolist():
            assert not item.filename.startswith("/") and ".." not in Path(item.filename).parts
            assert item.external_attr >> 16 == 0o100644
    if Path("/usr/bin/ditto").is_file():
        command(["/usr/bin/ditto", "-x", "-k", str(zip_path), str(dest)], dest)
    else:
        with zipfile.ZipFile(zip_path) as z:
            z.extractall(dest)


class Workspace(unittest.TestCase):
    def setUp(self):
        d = tempfile.TemporaryDirectory(prefix="journal-test-")
        self.addCleanup(d.cleanup)
        self.temp = Path(d.name).resolve()
        for name in (GEN, ISD):
            unpack(ROOT / f"downloads/{name}.zip", self.temp)

    def install(self, edition=GEN, *args, leaf="Test Space", ok=True):
        self.home = self.temp / leaf
        self.kit = self.temp / edition
        self.edition = edition
        self.subject = "SD5532" if edition == ISD else "DESIGN"
        self.book = self.home / ("90_CROSS_COURSE/LOGBOOK" if edition == ISD else "LOGBOOK")
        folder = "isd-logbook" if edition == ISD else "logbook"
        self.cli = self.home / f".agents/skills/{folder}/scripts/logbook.pl"
        return command([PERL, "install.pl", "--dest", str(self.home), *args], self.kit, ok=ok)

    def log(self, *args, data="", ok=True):
        return command([PERL, self.cli, *args], self.home, data=data, ok=ok)

    def note(self, key, msg="新一轮讨论", kind="discussion", *args, date=None, when="10:30", ok=True):
        prefix = ("backfill", date, when) if date else ()
        return self.log(*prefix, "note", self.subject, kind, key, *args, data=msg+"\n", ok=ok)

    def test_reproducible_build_and_checksums(self):
        command([sys.executable, "-B", "scripts/build.py", "--check"], ROOT)
        for name in (GEN, ISD):
            self.assertIn("VERIFIED", command([PERL, "install.pl", "--verify"], self.temp / name))
        k = self.temp / ISD
        k.joinpath("subjects.tsv").write_text("tampered")
        self.assertIn("verification failed", self.install(ISD, ok=False))
        self.assertFalse(self.home.exists())

    def test_mac_assistant_packages_and_cancel(self):
        env = dict(os.environ, HOME=str(self.temp))
        for name, line, leaf in [(ISD, "3, 1 3\n课程实验\n\n", "课程实验"), (GEN, "\n\n", "My_Logbook")]:
            folder = self.temp / name
            self.assertFalse((folder / "Start.command").exists())
            self.assertFalse(any(x.is_file() and os.access(x, os.X_OK) for x in folder.rglob('*')))
            self.assertIn("INSTALLED", command([PERL, folder/"install.pl","--interactive"], self.temp, line, env=env))
            self.assertTrue((self.temp / leaf / "AGENTS.md").is_file())
        courses = (self.temp / "课程实验/90_CROSS_COURSE/LOGBOOK/courses.tsv").read_text().splitlines()
        self.assertEqual([s.split("\t")[0] for s in courses], ["SD5532", "SD5512"])
        self.assertNotIn("INSTALLED", command([PERL, self.temp/GEN/"install.pl", "--interactive"], self.temp, "Other\n:q\n", env=env))
        self.assertFalse((self.temp / "Other").exists())

    def assistant(self, kit, home, *args, expect=True, fake=None):
        env = dict(PATH="/usr/bin:/bin", LANG="C")
        if home is not None:
            env["HOME"] = str(home)
        cmd = [PERL]
        if fake is not None:
            # Replace only the OS dispatch in a separate interpreter. Never open a real window.
            (self.temp / 'MockLaunch.pm').write_text(r"""
package MockLaunch;
BEGIN {
    *CORE::GLOBAL::system = sub {
        die "unexpected invocation" unless @_==2 && $_[0] eq '/usr/bin/open';
        open(my $file,'>>',$ENV{MOCK_CALLS}) or die $!;
        print {$file} "$_[1]\n";
        close $file;
        return $ENV{MOCK_RESULT};
    };
}
1;
""")
            env.update(MOCK_CALLS=str(self.temp/'calls'), MOCK_RESULT=str(fake))
            cmd += ['-I', str(self.temp), '-MMockLaunch']
        cmd += [self.temp / kit / 'install.pl', '--assistant', *args]
        raw = command(cmd, self.temp, ok=expect, env=env)
        return json.loads(raw) if expect else raw

    def test_no_terminal_defaults_and_existing_install(self):
        home = self.temp / "林 同学 🍎"
        home.mkdir()
        for kit, folder, profile in [(GEN,"My_Logbook","GENERAL"),(ISD,"ISD_2027_Spring","ISD")]:
            reply = self.assistant(kit, home)
            self.assertEqual(Path(reply["project"]),home/folder)
            self.assertEqual((reply["verified"],reply["mode"],reply["profile"],reply["open"]),
                             ("EMPTY_PROJECT","ACTIVE",profile,"NOT_REQUESTED"))
            self.assertEqual(reply["courses"], [] if kit==GEN else ["SD5512","SD5514","SD5532","SD5538"])
            self.assertTrue((home/folder/"AGENTS.md").is_file())
            before = tree(home)
            self.assertEqual(self.assistant(kit, home)["status"], "UNCHANGED")
            self.assertEqual(tree(home), before)

    def test_titles_selected_order_copy_page_and_general_isolation(self):
        general = self.assistant(GEN, self.temp)
        self.assertNotIn("chat_titles", general)
        self.assertNotIn("chat_files", general)
        self.assertFalse(list(Path(general["project"]).rglob("CHAT_TITLES.*")))
        result = self.assistant(ISD, self.temp)
        expected = ["🛠 SD5512 Prototyping", "📊 SD5514 Visualisation", "🔬 SD5532 Systems", "🎨 SD5538 Studio"]
        self.assertEqual(result["chat_titles"], expected)
        md, page = [Path(result["project"]) / p for p in result["chat_files"]]
        text = md.read_text()
        self.assertEqual([line.split(" | ")[0][2:] for line in text.splitlines() if line.startswith("| ") and "SD" in line], expected)
        self.assertNotIn("SD5413", text)
        self.assertEqual(result["open"], "NOT_REQUESTED")
        source = page.read_text()
        data, _ = json.JSONDecoder().raw_decode(source.split("const courses = ", 1)[1])
        self.assertEqual([r["title"] for r in data if r["selected"]], expected)
        self.assertEqual(len(set(r["title"] for r in data)), 12)
        self.assertFalse((self.temp/"calls").exists())

    def test_title_catalog_matches_all_spring_courses_and_guide(self):
        rows = [line.split("\t") for line in (self.temp/ISD/"subjects.tsv").read_text().splitlines()]
        spring = [row for row in rows if row[0] == '2']
        self.assertEqual(len(spring), 12)
        result = self.assistant(ISD, self.temp, "--courses", ",".join(r[1] for r in spring))
        self.assertEqual(len(result["chat_titles"]), 12)
        doc = (ROOT/"docs/isd.md").read_text()
        for row, title in zip(spring, result["chat_titles"]):
            self.assertEqual(title.split()[1], row[1])
            self.assertTrue(any(title in line and row[4] in line for line in doc.splitlines()), title)

    def test_mixed_and_repeat_titles_no_unselected_chats(self):
        args = ("--courses", "SD5413 sd5512 SD5413 SD5008 SD5539")
        result = self.assistant(ISD, self.temp, *args)
        self.assertEqual(result["chat_titles"][:2], ["🌐 SD5413 Service Ecosystem","🛠 SD5512 Prototyping"])
        self.assertEqual([t.split()[1] for t in result["chat_titles"]],["SD5413","SD5512","SD5008","SD5539"])
        root = Path(result["project"])
        md, page = [root / p for p in result["chat_files"]]
        self.assertNotIn("SD5514", md.read_text())
        data, _ = json.JSONDecoder().raw_decode(page.read_text().split("const courses = ",1)[1])
        self.assertEqual([r["title"] for r in data if r["selected"]], result["chat_titles"])
        self.assertEqual(len(data), 14)
        # Mimic an older compatible project missing the optional files.
        for p in (md, page):
            p.rename(self.temp / p.name)
        before = tree(root)
        again = self.assistant(ISD, self.temp, *args)
        self.assertEqual(again["status"], "UNCHANGED")
        self.assertNotIn("chat_files", again)
        self.assertEqual(again["chat_titles"],result["chat_titles"])
        self.assertEqual(tree(root), before)

    def test_tampered_title_catalog_fails_before_creation(self):
        (self.temp/ISD/"chat-titles.tsv").write_text("SD5538\t🎨\tOther\n")
        self.assistant(ISD, self.temp, expect=False)
        self.assertFalse((self.temp/"ISD_2027_Spring").exists())

    def test_selected_finder_folder_and_paused_retry(self):
        dest=self.temp / "Cafe\u0301 设计 27"
        dest.mkdir()
        ds=dest/".DS_Store"
        ds.write_bytes(b'Finder metadata')
        args=('--dest',str(dest),'--courses','sd5532，SD5512')
        result=self.assistant(ISD, self.temp,*args)
        self.assertTrue(Path(result["project"]).samefile(dest))
        self.assertEqual(result["courses"],["SD5532","SD5512"])
        self.assertEqual(ds.read_bytes(), b'Finder metadata')
        tool=dest/'.agents/skills/isd-logbook/scripts/logbook.pl'
        self.assertIn('PAUSED',command([PERL,tool,'mode','pause','--confirmed'],dest))
        previous=tree(dest)
        result=self.assistant(ISD,self.temp,*args,'--open-codex',fake=0)
        self.assertEqual((result["status"],result["mode"],result["open"]),("UNCHANGED","PAUSED","SKIPPED"))
        self.assertNotIn("chat_titles", result)
        self.assertNotIn("chat_files", result)
        self.assertEqual(tree(dest),previous)
        self.assertFalse((self.temp/'calls').exists())

    @unittest.skipUnless(sys.platform=='darwin','macOS dispatch')
    def test_codex_launch_success_failure_encoding_and_no_reopen(self):
        from urllib.parse import urlsplit, parse_qs
        for attempt, code in enumerate([0,256]):
            home=self.temp / f"项目 + #?&% 测试 {attempt}"
            home.mkdir()
            args=('--open-codex','--courses','SD5532')
            result=self.assistant(ISD,home,*args,fake=code)
            dest=home/'ISD_2027_Spring'
            self.assertTrue((dest/'AGENTS.md').is_file())
            self.assertEqual(result['open'], 'REQUESTED' if not code else 'SELECT_FOLDER')
            self.assertEqual(self.assistant(ISD,home,*args,fake=0)['open'],'SKIPPED')
            calls=(self.temp/'calls').read_text().splitlines()
            self.assertEqual(len(calls),attempt+1)
            parts=urlsplit(calls[-1])
            self.assertEqual((parts.scheme,parts.netloc,parts.path,parts.fragment),('codex','threads','/new',''))
            self.assertEqual(parse_qs(parts.query),{'path':[str(dest)]})

    def test_assistant_refuses_ambiguous_or_unavailable_targets(self):
        dest=self.temp/"Not empty"
        dest.mkdir()
        (dest/'Keep').write_text("existing")
        alias=self.temp/"Alias"
        alias.symlink_to(dest, target_is_directory=True)
        empty=self.temp/'Unexpected'
        empty.mkdir()
        (empty/'.DS_Store').symlink_to(dest/'Keep')
        before=tree(self.temp)
        for path in [dest, alias, empty, self.temp, self.temp/ISD/"nested",self.temp/"absent"/"nested"]:
            self.assistant(ISD,self.temp,'--dest',str(path),expect=False)
        for flags in [('--attach',),('--interactive',),('--verify',),('--list',),('--courses',''),('--courses','unknown')]:
            self.assistant(ISD,self.temp,*flags,expect=False)
        self.assistant(ISD,None,expect=False)
        self.assertEqual(tree(self.temp),before)
        self.assertFalse((self.temp/'ISD_2027_Spring').exists())

    def test_no_permission_does_not_start_a_partial_project(self):
        if os.geteuid()==0:
            self.skipTest("requires unprivileged test process")
        base=self.temp/'unwritable'
        base.mkdir(mode=0o500)
        try:
            self.assistant(ISD,base,expect=False)
            self.assistant(ISD,self.temp,'--dest',str(base),expect=False)
            self.assertEqual(list(base.iterdir()),[])
        finally:
            base.chmod(0o700)

    def test_each_subject_and_selective_install(self):
        table = [s.split("\t") for s in (self.temp / ISD / "subjects.tsv").read_text().splitlines()]
        self.assertEqual([sum(row[0] == str(t) for row in table) for t in (1, 2, 3)], [15, 12, 2])
        self.assertEqual(len({row[1] for row in table}), 29)
        self.assertEqual(len({row[2] for row in table}), 29)
        self.assertIn("SD5538", command([PERL, "install.pl", "--list"], self.temp / ISD))
        self.install(ISD, "--courses", "SD5532, SD5532，sd5514")
        self.assertEqual(len(list(self.home.glob("*_SD*"))), 2)
        self.assertEqual(len((self.book / "courses.tsv").read_text().splitlines()), 2)
        self.assertIn("REVIEW", self.log("route", "SD5512", "special"))
        self.log("note", "SD5512", "question", "test-unsel", data="skip", ok=False)
        self.install(ISD, "--courses", " ".join(r[1] for r in table), leaf="Catalog")
        for row in table:
            p = self.home / row[2]
            self.assertTrue((p / row[3] / "README.md").is_file())
            for f in ("ASSIGNMENT_TRACKER.md", "SOURCE_INDEX.md", "COURSE_CONTEXT.md"):
                self.assertTrue((p / f).is_file())
            self.assertIn("计划目录", (p / "COURSE_CONTEXT.md").read_text())
        for code in ("missing", "0", "30", "1,XYZ123"):
            self.install(ISD, "--courses", code, leaf="reject", ok=False)
            self.assertFalse(self.home.exists())

    def test_default_courses_and_routes(self):
        self.install(ISD)
        self.assertEqual([p.name.split("_")[1] for p in sorted(self.home.glob("*_SD*"))],
                         ["SD5512", "SD5514", "SD5532", "SD5538"])
        for line in (self.book / "courses.tsv").read_text().splitlines():
            code, path, extra, *_ = line.split("\t")
            for kind in "syllabus lecture reading note assignment group special".split():
                result = self.log("route", code, kind)
                self.assertIn(f"ROUTE {path}/", result)
                self.assertTrue((self.home / result.strip().split(" ", 1)[1]).is_dir())
                if kind == "special":
                    self.assertIn(extra, result)

    def test_repeat_preserves_work_and_rejects_selection_change(self):
        self.install(ISD, leaf="个人学期")
        self.note("first-run")
        snapshot = tree(self.home)
        self.assertIn("UNCHANGED", self.install(ISD, leaf="个人学期"))
        self.install(ISD, "--courses", "SD5514", leaf="个人学期", ok=False)
        self.assertEqual(tree(self.home), snapshot)
        self.install(GEN, leaf="个人学期", ok=False)
        self.assertEqual(tree(self.home), snapshot)
        self.assertIn("ENTRIES 1", self.install_doctor(ISD, "个人学期"))

    def install_doctor(self, edition, leaf):
        self.install(edition, leaf=leaf)
        return self.log("doctor")

    def test_attach_is_explicit_and_append_only(self):
        p = self.temp / "Existing"
        p.mkdir()
        for name in ("README.md", "AGENTS.md", ".gitignore", "HANDOFF.md"):
            (p / name).write_text("keep me\n")
        before = tree(p)
        self.install(leaf="Existing", ok=False)
        self.assertEqual(tree(p), before)
        self.install(GEN, "--attach", leaf="Existing")
        for name in before:
            self.assertTrue((p / name).read_text().startswith("keep me\n"))
        self.assertEqual((p / "HANDOFF.md").read_text(), "keep me\n")
        self.assertIn("SAVED", self.note("attach-key"))
        self.assertIn("UNCHANGED", self.install(GEN, "--attach", leaf="Existing"))
        self.assertEqual((p / "AGENTS.md").read_text().count("logbook-v2 enabled"), 1)

    def test_attach_rejects_non_directory_parents_without_changes(self):
        for n, rel in enumerate((".agents", ".agents/skills")):
            with self.subTest(parent=rel):
                root = self.temp / f"Blocked{n}"
                path = root / rel
                path.parent.mkdir(parents=True)
                path.write_text("keep me\n")
                (root / ".gitignore").write_text("local/\n")
                (root / "AGENTS.md").write_text("existing rules\n")
                before = tree(root), set(root.rglob("*"))
                error = self.install(GEN, "--attach", leaf=root.name, ok=False)
                self.assertIn("expected a directory", error)
                self.assertEqual((tree(root), set(root.rglob("*"))), before)

    def test_install_unsafe_target(self):
        victim = self.temp / "Victim"
        victim.mkdir()
        (self.temp / "Link").symlink_to(victim, target_is_directory=True)
        self.install(leaf="Link", ok=False)
        self.assertEqual(list(victim.iterdir()), [])
        p = self.temp / "Taken"
        p.mkdir()
        (p / "SOURCE_INDEX.md").write_text("original")
        self.install(GEN, "--attach", leaf="Taken", ok=False)
        self.assertEqual((p / "SOURCE_INDEX.md").read_text(), "original")
        self.assertFalse((p / "LOGBOOK").exists())
        self.install(GEN, leaf="unsafe-->name", ok=False)

    def test_incorrect_workspace_and_removed_consent(self):
        self.install()
        command([PERL, self.cli, "doctor"], self.temp, ok=False)
        (self.home / "AGENTS.md").write_text("Different rules\n")
        self.note("no-consent", ok=False)
        self.assertFalse(list(self.book.glob("20*.md")))

    def test_private_skip_and_pause(self):
        self.install()
        before = tree(self.home)
        self.assertEqual(self.log("skip").strip(), "SKIPPED")
        for unsafe in ["never@example.invalid", "http://example.invalid", "密码", "访谈原文", "abcdef\nmore",
                       "<b>tags</b>", "A"*211, "123456789", "api_key value", "private_key", "x\u200by",
                       "ＭＹ ｐａｓｓｗｏｒｄ", "[a](foo.md)", ""]:
            self.note("private-key", unsafe, ok=False)
        self.assertEqual(tree(self.home), before)
        self.log("mode", "pause", ok=False)
        self.assertIn("PAUSED", self.log("mode", "pause", "--confirmed"))
        before = tree(self.home)
        self.assertEqual(self.note("paused-test").strip(), "PAUSED")
        self.assertEqual(tree(self.home), before)
        self.log("mode", "enable", "--confirmed")
        self.assertIn("ACTIVE", self.log("mode", "show"))
        self.assertIn("SAVED", self.note("enabled-test"))

    def test_pause_while_note_is_reading_input(self):
        self.install()
        read_fd, write_fd = os.pipe()
        with os.fdopen(read_fd, "rb") as reader, os.fdopen(write_fd, "wb") as writer:
            writer.write(b"Draft to skip\n")
            writer.flush()
            cmd = [PERL, self.cli, "note", self.subject, "discussion", "paused-draft"]
            with subprocess.Popen(cmd, cwd=self.home, stdin=reader, stdout=subprocess.PIPE,
                                  stderr=subprocess.PIPE, text=True) as proc:
                try:
                    # Wait until the child has read the draft, but keep EOF pending.
                    deadline = time.monotonic() + 5
                    while select.select([reader], [], [], 0)[0]:
                        self.assertIsNone(proc.poll())
                        self.assertLess(time.monotonic(), deadline, "note did not read stdin")
                        time.sleep(0.01)
                    self.assertEqual(self.log("mode", "pause", "--confirmed").strip(), "PAUSED")
                    before = tree(self.home)
                finally:
                    writer.close()
                out, err = proc.communicate(timeout=15)
                self.assertEqual((proc.returncode, out.strip(), err), (0, "PAUSED", ""))
                self.assertEqual(tree(self.home), before)

    def test_parallel_threads_and_retries(self):
        self.install()
        jobs = list(range(16)) + list(range(8))
        def one(n):
            return self.note(f"concurrent-{n}", f"讨论项目第 {n} 项。", "discussion", "--task", f"ITEM-{n}")
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
            results = list(pool.map(one, jobs))
        self.assertEqual(sum(s.startswith("SAVED ") for s in results), 16)
        self.assertEqual(sum(s.startswith("UNCHANGED ") for s in results), 8)
        self.assertIn("ENTRIES 16", self.log("doctor"))
        self.assertEqual(len(self.log("recent", "DESIGN").splitlines()), 5)
        self.assertIn("项目第 2 项", self.log("recent", "DESIGN", "ITEM-2"))
        self.assertNotIn("项目第 2 项", self.log("recent", "DESIGN", "ITEM-3"))

    def test_same_key_different_payload(self):
        self.install()
        self.note("same-turn", "方案一")
        before = tree(self.home)
        self.assertIn("UNCHANGED", self.note("same-turn", "方案一"))
        self.note("same-turn", "方案二", ok=False)
        self.log("note", "OTHER", "discussion", "same-turn", data="方案一", ok=False)
        self.assertEqual(tree(self.home), before)
        self.note("next-turn", "上轮方案以第二版为准。", "更正")
        self.assertIn("更正", self.log("recent", "DESIGN"))

    def test_date_and_cross_day_duplicates(self):
        self.install()
        self.note("back-date", date=DAY)
        self.assertIn("UNCHANGED", self.note("back-date", date=DAY))
        for bad in (WEEK, "2024-02-31", "2098-12-31", "2023-02-29"):
            self.note("back-date", date=bad, ok=False)
        self.note("back-date", ok=False)
        self.note("bad-hour", date=WEEK, when="27:40", ok=False)
        self.assertIn("补录", self.log("recent", "DESIGN"))
        self.assertIn("ENTRIES 1", self.log("doctor"))

    def test_readback_special_characters_and_utf8_refs(self):
        self.install(ISD)
        p = "30_SD5532_Systems_Construction/04_notes/测试 方案.md"
        (self.home / p).write_text("demo")
        self.note("new-turn", "第 1 版 [参考] #2 | *候选*。", "delivery", p, "--task", "LAB-A")
        self.assertIn("%20", self.log("resume", "SD5532", "LAB-A"))
        self.assertIn("UNRESOLVED_REFS 0", self.log("doctor"))
        self.note("too-wide", "说明", "delivery", "README.md", ok=False)
        self.note("outside", "说明", "delivery", "../README.md", ok=False)
        self.note("wrong-ref", "说明", "delivery", "10_SD5512_Prototyping/COURSE_CONTEXT.md", ok=False)
        (self.home / p).rename(self.home / (p + ".old"))
        self.assertIn("UNRESOLVED_REFS 1", self.log("doctor"))
        self.assertIn("位置待核", self.log("resume", "SD5532"))

    def test_reject_links_and_wrong_roots(self):
        self.install()
        outside = self.temp / "outside.md"
        outside.write_text("untouched")
        (self.home / "alias.md").symlink_to(outside)
        self.note("bad-alias", "说明", "delivery", "alias.md", ok=False)
        (self.book / "write.lock").symlink_to(outside)
        self.note("bad-lock", ok=False)
        self.assertEqual(outside.read_text(), "untouched")
        self.log("route", "DESIGN", "work", "HANDOFF.md", ok=False)
        self.assertFalse(list(self.book.glob("20*.md")))

    def test_finished_periods_and_same_second_late_entry(self):
        self.install()
        self.note("old-discussion", "先验证原型。", date=DAY)
        self.assertEqual(self.log("due").splitlines(), ["month-2024-02-01", "week-2024-02-26"])
        self.note("today-note")
        self.assertEqual(self.log("due").strip(), "NOTHING_DUE")
        week = self.book / "Reviews/week-2024-02-26.md"
        month = self.book / "Reviews/month-2024-02-01.md"
        self.assertIn("先验证原型", week.read_text())
        self.assertIn("2024-02-29", month.read_text())
        self.note("late-entry", "更新测试条件。", "correction", date=DAY)
        # A coarse timestamp comparison would miss this source replacement.
        same = int(week.stat().st_mtime)
        os.utime(self.book / f"{DAY}.md", (same, same))
        self.assertIn("week-2024-02-26", self.log("due"))
        self.log("catchup")
        for doc in (month, week):
            self.assertIn("更新测试条件", doc.read_text())
        self.assertEqual(self.log("catchup"), "")
        self.assertIn("UNCHANGED", self.log("review", "week", WEEK, "--save"))

    def test_period_boundaries_and_portfolio(self):
        self.install()
        self.note("year-end", "跨年项目。", "discussion", date="2023-12-31")
        self.note("new-year", "本地演示已验证。", "delivery", "HANDOFF.md", date="2024-01-01")
        self.note("last-day", "文件待核。", "open", date="2024-01-07")
        self.assertNotIn("跨年项目", self.log("review", "week", "2024-01-01"))
        self.assertIn("本地演示", self.log("review", "week", "2024-01-07"))
        self.assertIn("EMPTY", self.log("review", "week", "2024-01-08"))
        self.log("review", "term", "2023-12-31", "2024-01-01", "--save")
        view = (self.book / "Reviews/term-2023-12-31_2024-01-01.md").read_text()
        self.assertIn("可回看的作品版本", view)
        self.assertIn("../../HANDOFF.md", view)
        self.assertNotIn("文件待核", view)
        self.log("review", "term", "2024-01-01", "2023-12-31", ok=False)
        self.log("review", "week", "2099-12-31", ok=False)

    def test_review_evidence_and_stale_ai_layer(self):
        self.install()
        self.note("reflect-one", "第一轮结果尚未核实。", "open", date=DAY)
        loop = ("week", DAY)
        preview = self.log("review", *loop)
        stamp = re.search(r"SOURCE ([0-9a-f]{20})", preview).group(1)
        rid = digest(b"reflect-one")[:24]
        line = f"{rid}\t应回查第一轮结果。\n"
        self.log("reflect", *loop, stamp, data="0"*24+"\t无来源\n", ok=False)
        self.log("reflect", *loop, stamp, data=f"{rid}\tname@example.invalid", ok=False)
        self.assertIn("SAVED", self.log("reflect", *loop, stamp, data=line))
        self.assertIn("UNCHANGED", self.log("reflect", *loop, stamp, data=line))
        self.log("reflect", *loop, stamp, data=f"{rid}\t其他说法", ok=False)
        self.assertIn("应回查", self.log("review", *loop))
        self.note("reflect-two", "第一轮已核对。", "correction", date=WEEK)
        self.log("reflect", *loop, stamp, data=line, ok=False)
        self.log("catchup")
        self.assertNotIn("应回查", (self.book / "Reviews/week-2024-02-26.md").read_text())
        self.assertEqual(len(list((self.book / "Reviews/insights").glob("*.md"))), 1)

    def test_preference_consent_revocation_and_edit_protection(self):
        self.install()
        self.note("wish-test", "演示页倾向短标题。", "preference", date=WEEK)
        self.note("trial-test", "可试试暖色。", "discussion", date=WEEK)
        self.log("catchup")
        candidate = digest(b"wish-test")[:24]
        self.assertNotIn("短标题", self.log("memory", "show"))
        self.assertIn("短标题", (self.book / "Reviews/month-2024-02-01.md").read_text())
        self.assertFalse((self.book / "MEMORY.md").exists())
        self.log("memory", "approve", WEEK, candidate, ok=False)
        self.log("memory", "approve", WEEK, digest(b"trial-test")[:24], "--confirmed", ok=False)
        self.log("memory", "revoke", WEEK, candidate, "--confirmed", ok=False)
        self.log("memory", "approve", WEEK, candidate, "--confirmed")
        self.assertIn("短标题", self.log("memory", "show"))
        self.assertNotIn("暖色", self.log("memory", "show"))
        self.assertIn("UNCHANGED", self.log("memory", "approve", WEEK, candidate, "--confirmed"))
        self.log("memory", "revoke", WEEK, candidate, "--confirmed")
        self.assertNotIn("短标题", self.log("memory", "show"))
        self.assertEqual(len((self.book / "preferences.tsv").read_text().splitlines()), 2)
        self.assertIn("短标题", (self.book / f"{WEEK}.md").read_text())
        self.log("doctor")
        path = self.book / "MEMORY.md"
        path.write_text("my notes\n")
        self.log("memory", "approve", WEEK, candidate, "--confirmed", ok=False)
        self.assertEqual(path.read_text(), "my notes\n")

    def test_verified_preferences_cannot_silently_drift(self):
        self.install()
        self.note("fixed-pref", "喜欢小图。", "preference", date=DAY)
        rid = digest(b"fixed-pref")[:24]
        self.log("memory", "approve", DAY, rid, "--confirmed")
        daily = self.book / f"{DAY}.md"
        daily.write_text(daily.read_text().replace("小图", "大图"))
        self.log("memory", "show", ok=False)
        self.log("doctor", ok=False)
        self.assertNotIn("大图", (self.book / "MEMORY.md").read_text())

    def test_scoped_literal_search(self):
        self.install()
        self.note("lookup-first", "试用 A_B [原型]", "discussion", "--task", "X1", date=DAY)
        self.note("lookup-second", "试用 a_b [原型]", "discussion", "--task", "X2", date=WEEK)
        self.log("note", "OTHER", "check", "lookup-other", data="外部话题 A_B")
        self.assertEqual(len(self.log("search", "DESIGN", data="a_b").splitlines()), 2)
        self.assertIn("试用 A_B", self.log("search", "DESIGN", "--task", "X1", data="[原型]"))
        self.assertNotIn("试用 A_B", self.log("search", "DESIGN", WEEK, WEEK, data="试用"))
        self.assertIn("NO_MATCH", self.log("search", "DESIGN", data=".*"))
        self.assertIn("NO_MATCH", self.log("search", "DESIGN", data="外部话题"))

    def test_semester_scale_recovery(self):
        self.install(ISD)
        start = dt.date(2024, 1, 1)
        subjects = ["SD5512", "SD5514", "SD5532", "SD5538"]
        for n in range(100):
            date = start + dt.timedelta(days=n)
            topic = subjects[n % 4]
            text = f"<!-- isd-day-v1 -->\n# {date} · 学期日志\n\n## {topic}\n\n"
            for i in range(10):
                marker = digest(f"log-{n}-{i}".encode())[:24]
                text += f"- 14:{i:02d} · 讨论 · 第 {n+1} 天的方向 {i+1} 已讨论。下一步核对示例版本，团队意见和提交尚未确认。 <!-- {marker} -->\n"
            (self.book / f"{date}.md").write_text(text)
        self.note("after-import", "索引已重建。", "check")
        self.assertIn("PENDING", self.log("catchup"))
        self.log("catchup")
        self.assertIn("NOTHING_DUE", self.log("due"))
        self.assertIn("ENTRIES 1001", self.log("doctor"))
        self.note("log-0-0", ok=False)
        size = sum(p.stat().st_size for p in self.book.rglob("*") if p.is_file())
        self.assertLess(size, 1_000_000)
        if os.environ.get("LOGBOOK_REPORT") == "1":
            print(f"SYNTHETIC 1001 notes, {len(list((self.book / 'Reviews').glob('*.md')))} reviews, {size} logical bytes")

    def test_manual_edits_protected(self):
        self.install()
        self.note("sample-1", "演示第一版。", "delivery", date=DAY)
        self.log("catchup")
        view = self.book / "Reviews/week-2024-02-26.md"
        view.write_text(view.read_text() + "my addition\n")
        self.log("review", "week", DAY, "--save", ok=False)
        self.assertTrue(view.read_text().endswith("my addition\n"))
        self.log("doctor", ok=False)
        self.assertIn("SAVED", self.note("sample-2", "新一版。", "delivery", date=WEEK))
        day = self.book / f"{DAY}.md"
        day.write_text("manually created\n")
        self.note("bad-new", date=DAY, ok=False)
        self.assertEqual(day.read_text(), "manually created\n")

    def test_current_not_just_any_talk(self):
        self.install()
        self.note("sample-1", "试试蓝色。")
        self.assertFalse((self.book / "CURRENT.md").exists())
        self.note("sample-2", "选米色。", "decision", "--task", "DEMO")
        self.note("sample-3", "改为黑色。", "correction", "--task", "DEMO")
        view = (self.book / "CURRENT.md").read_text()
        self.assertIn("改为黑色", view)
        self.assertNotIn("米色", view)
        self.assertNotIn("蓝色", view)
        self.assertIn("米色", self.log("recent", self.subject))

    def test_topic_insertion_no_mixing(self):
        self.install()
        for count, topic in enumerate(["DESIGN", "WRITING", "DESIGN", "DESIGNER", "WRITING", "DESIGN"]):
            self.subject = topic
            self.note(f"key-{topic}-{count}", f"note-{topic}-{count}")
        self.assertEqual(len(self.log("recent", "DESIGN").splitlines()), 3)
        self.assertNotIn("DESIGNER", self.log("recent", "DESIGN"))
        self.assertNotIn("WRITING", self.log("recent", "DESIGN"))
        self.assertIn("ENTRIES 6", self.log("doctor"))

    def test_intake_task_provenance_and_version(self):
        self.install(ISD)
        paper = "00_INBOX/演示 Sample.pdf"
        (self.home / paper).write_bytes(b"first")
        p = self.home / "30_SD5532_Systems_Construction"
        special = p / "07_experiments"
        args = ("intake", "SD5532", "special", paper, "--task", "EXP-A", "--week", "W02")
        self.log(*args, "--approved", data="Demo\tPage one", ok=False)
        self.assertIn("CREATED", self.log("task", "SD5532", "special", "EXP-A"))
        (special / "EXP-A/README.md").write_text("Keep my version")
        self.assertIn("EXISTING", self.log("task", "SD5532", "special", "EXP-A"))
        self.assertEqual((special / "EXP-A/README.md").read_text(), "Keep my version")
        self.assertIn("NOT_INDEXED", self.log("route", "SD5532", "special", paper))
        self.log(*args, data="Demo\tPage one", ok=False)
        self.log(*args, "--approved", data="Demo", ok=False)
        self.assertIn("COPIED", self.log(*args, "--approved", data="Demo\tPage one"))
        self.assertIn("INDEX_MATCH", self.log("route", "SD5532", "special", paper))
        self.assertEqual((self.home / paper).read_bytes(), b"first")
        self.assertIn("UNCHANGED", self.log(*args, "--approved", data="Demo\tPage one"))
        self.assertIn("REUSED", self.log(*args, "--approved", data="Lecture\t未阅读"))
        self.assertEqual(len(list(special.rglob("*.pdf"))), 1)
        (self.home / paper).write_bytes(b"second")
        self.assertIn("COPIED", self.log(*args, "--approved", data="Demo\tPage one"))
        self.assertEqual({p.read_bytes() for p in special.rglob("*.pdf")}, {b"first", b"second"})
        index = (p / "SOURCE_INDEX.md").read_text()
        self.assertEqual(index.count("<!-- intake "), 3)
        self.assertEqual(index.count(digest(b"first")), 2)
        self.assertEqual(index.count(digest(b"second")), 1)
        self.assertIn("W02", index)
        self.assertIn("Lecture", index)
        self.assertIn("未阅读", index)

    def test_generic_intake_conflict_and_missing_evidence(self):
        self.install()
        source = "00_INBOX/file.md"
        (self.home / source).write_bytes(b"sample")
        cmd = ("intake", self.subject, "source", source, "--approved")
        self.log(*cmd, data="Local\tLine one")
        dest = self.home / "01_SOURCES/file.md"
        dest.write_bytes(b"changed")
        self.log(*cmd, data="Local\tLine one", ok=False)
        self.assertEqual(dest.read_bytes(), b"changed")
        self.assertEqual((self.home / source).read_bytes(), b"sample")

    def test_intake_refuses_unsafe_paths_and_metadata(self):
        self.install()
        outside = self.temp / "outside.pdf"
        outside.write_bytes(b"test")
        inbox = self.home / "00_INBOX"
        (inbox / "alias.pdf").symlink_to(outside)
        os.link(outside, inbox / "hard.pdf")
        for relative in ("file.md", "data.zip", "secret-key.csv", ".hidden.pdf", "test.command"):
            (inbox / relative).write_text("test")
        before = tree(self.home)
        for relative in ("alias.pdf", "hard.pdf", "data.zip", "secret-key.csv", ".hidden.pdf", "test.command",
                         "../HANDOFF.md", "../../outside.pdf"):
            self.log("intake", "DESIGN", "source", f"00_INBOX/{relative}", "--approved", data="source\tunread", ok=False)
        self.log("intake", "DESIGN", "source", "00_INBOX/file.md", "--approved", data="me@example.invalid\tp1", ok=False)
        self.assertEqual(tree(self.home), before)

    def test_v1_source_and_daily_notes_survive(self):
        self.install(ISD)
        setup = self.book / "README.md"
        setup.write_text(setup.read_text().replace("isd-logbook-v2", "isd-logbook-v1"))
        (self.home / "AGENTS.md").write_text("Use isd-logbook in this semester.\n")
        old_note = f"<!-- isd-day-v1 -->\n# {DAY} · 学期日志\n\n## SD5532\n\n- 12:30 · 讨论 · 早期设想。 <!-- {digest(b'old-key')[:24]} -->\n"
        dated = self.book / f"{DAY}.md"
        dated.write_text(old_note)
        self.assertIn("早期设想", self.log("recent", "SD5532"))
        self.note("v2-later", "新的说明。", "discussion", date=DAY)
        self.assertTrue(dated.read_text().startswith(old_note))
        p = self.home / "30_SD5532_Systems_Construction"
        (p / "01_syllabus/Plan v1.pdf").write_bytes(b"first")
        index = p / "SOURCE_INDEX.md"
        index.write_text(f"- [Plan](01_syllabus/Plan%20v1.pdf) · SHA-256 {digest(b'first')}\n\n" + index.read_text())
        (self.home / "00_INBOX/Sample.pdf").write_bytes(b"first")
        result = self.log("intake", "SD5532", "lecture", "00_INBOX/Sample.pdf", "--approved", data="Another channel\t未阅读")
        self.assertIn("REUSED", result)
        self.assertEqual(len(list(p.rglob("*.pdf"))), 1)
        self.assertIn("ENTRIES 2", self.log("doctor"))


if __name__ == "__main__":
    unittest.main()

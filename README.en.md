![Logbook · Project notes in local Markdown for Codex on macOS](docs/assets/logbook-en.png)

[中文](README.md)　·　[Installation and privacy (中文)](docs/usage.md)　·　[Checksums](downloads/SHA256SUMS)

**Did we keep the opening slide?** Open a new Codex chat in the same project. Ask it to find the decision and check the exported deck. You can read the notes yourself in Finder.

| Download for Mac | Choose this for |
| --- | --- |
| **[General edition ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/Logbook-Mac.zip)** | Portfolios, research, writing and product work, organised by topic. |
| **[ISD semester edition ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/ISD-Logbook-Mac.zip)** | PolyU ISD 2026/27. Course folders for readings, assignments, presentations and experiments. |

Choose one ZIP per project. Each contains the complete [Codex skill](https://learn.chatgpt.com/docs/build-skills) and an offline installer. The project templates and some installer prompts are in Chinese.

## First use

1. Verify the download, unzip and open `Start.command`. Choose a new folder in your home directory. For ISD you can first open `Choose-Courses.html`, switch to English, select subjects and paste the codes into the installer.
2. Open the **new folder printed by the installer** in local Codex. Try “We agreed to keep the intro slide. We'll decide how long it gets after rehearsal. Save a note and show me the file.”
3. In another chat in that folder, ask “Read only. What did we settle on and what’s still open?” Compare the answer with today’s `YYYY-MM-DD.md`.

The installer uses macOS Perl and zsh. It is unsigned. If blocked, check the source and checksum before proceeding. In the unpacked folder, run `/usr/bin/perl ./install.pl --verify`. Only if you trust the package, run `/usr/bin/perl ./install.pl --interactive`. Leave macOS protections enabled.

## One deck, three notes

![Fictional example. The team agreed to keep the opening slide. The local PDF was checked, but submission remains unverified.](docs/assets/example-en.png)

On an eligible turn, the assistant writes one or two sentences under the date and topic. A suggestion, a decision and a verified export have distinct meanings. Look in `LOGBOOK/` or `90_CROSS_COURSE/LOGBOOK/` for ISD.

- **Dated Markdown** keeps the reasoning and points back to the work.
- **CURRENT.md** highlights recent decisions and open questions.
- **Reviews/** holds weekly and monthly extracts, filled in on later writes.
- **MEMORY.md** lists project preferences you explicitly approved.

## How it fits with memory

[Context compaction](https://learn.chatgpt.com/docs/developer-commands?surface=cli) shortens the active conversation. [ChatGPT Memory](https://help.openai.com/en/articles/8590148-memory-in-chatgpt) personalises responses. [Codex Memories](https://learn.chatgpt.com/docs/customization/memories?surface=app), when enabled, can distil useful context from eligible conversations. **Logbook** keeps a separate, dated trail in your chosen folder. You can check the original file behind a decision. Compaction does not trigger a write.

## Course folders

The optional picker lists 29 subject codes across three terms. Change the four examples to match your plans. Check enrolment in eStudent. [Course guide (中文)](docs/isd.md) · [Subject list](profiles/isd/subjects.tsv)

**Share the original ZIP or repository link. Keep your working directory private.** Say “Skip this turn” or “Pause project logging” at any time. Private, restricted and read-only turns are skipped. The assistant needs write access and must invoke the skill. Interrupted or missed calls leave gaps. No background monitoring or automatic uploads. Your own cloud drive may sync project files.

[Usage](docs/usage.md) · [Commands](core/guide.md) · [Build and tests](docs/verification.md)

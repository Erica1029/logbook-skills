![Logbook · Project notes in local Markdown for Codex on macOS](docs/assets/logbook-en.png)

[中文](README.md)　·　[Assistant installation guide](INSTALL.md)　·　[Checksums](downloads/SHA256SUMS)

**Paste one line into a local Codex chat on your Mac.** The assistant checks the package, sets up the selected project and requests a new chat in that folder. You don’t need to use Terminal.

```text
Install the ISD 27 edition of https://github.com/Erica1029/logbook-skills and open the new project.
```

The default folder is `~/ISD_2027_Spring`. Sample subjects are SD5512, SD5514, SD5532 and SD5538. Add “Only include SD5512 and SD5532” to customise. If you already created an empty local project, add “Use the current empty folder”.

For portfolios, research and personal projects, choose the general edition.

```text
Install the general edition of https://github.com/Erica1029/logbook-skills and open the new project.
```

An assistant handling a bare link and “install” should consult [INSTALL.md](INSTALL.md) and confirm the edition. Use a local assistant with Mac file and tool access. Review any access or trust prompt yourself. Templates are mainly in Chinese.

## First use

1. Check the path the assistant returns. If no chat opens, create a local project in Codex and choose that folder as its source. Opening a local chat does not guarantee a permanent sidebar entry.
2. Say “We agreed to keep the intro slide. We'll decide how long it gets after rehearsal. Save a note and show me the file.”
3. In another chat in that folder, ask “Read only. What did we settle on and what’s still open?” Compare the answer with today's `YYYY-MM-DD.md`.

The project [skill](https://learn.chatgpt.com/docs/build-skills) keeps brief notes on eligible turns, skipping private and read-only conversations. It has no background recorder.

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

<details>
<summary>Offline packages for your local assistant</summary>

[General edition ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/Logbook-Mac.zip) · [ISD semester edition ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/ISD-Logbook-Mac.zip) · [SHA-256](downloads/SHA256SUMS)

</details>

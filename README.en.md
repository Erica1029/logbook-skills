# Project Logbook

[中文](README.md)　·　[Installation guide](INSTALL.md)　·　[PolyU MDes ISD edition ↗](docs/isd.md)

**Start a new chat where your project left off.** What did we decide, why did we change it, and which file did we check? Project Logbook helps Codex on your Mac keep those answers in dated Markdown files alongside your work. Ask in a new chat or open the notes yourself.

![Fictional example. The team agreed to keep the opening slide. The local PDF was checked, but submission remains unverified.](docs/assets/example-en.png)

## Get started

Paste this into a local Codex chat on your Mac with file and tool access. No Terminal steps.

```text
Install the general edition of https://github.com/Erica1029/logbook-skills and open the new project.
```

The default folder is `~/My_Logbook`. If you already selected an empty local project, add “Use the current empty folder.” Review any system access prompts yourself. If a chat doesn’t open, choose the returned folder when you create a local project. [Existing project setup](docs/usage.md#已有通用项目) is a separate opt-in. Templates are primarily in Chinese.

**Try a handoff**

1. In the new project, say “Lead with the prototype demo in my portfolio. The cover colour is still open. Log this and show me the file.”
2. Open another chat **in the same folder**. Ask “Read only. Check my local log for the portfolio. What did I decide and what’s still open? Show the source path.”
3. Open the dated note in `LOGBOOK/` and check both details.

## Questions you can bring to a new chat

| Project | Example |
| --- | --- |
| Design and portfolios | Which review comments did I adopt for the homepage? |
| Research and writing | Which claims have sources, and what do I still need to verify? |
| Product and engineering | Which build worked? Which device still needs a test? |

The assistant saves one or two sentences per eligible turn, grouped by day and topic. Check important decisions and versions against the original work. Weekly and monthly extracts are filled in on subsequent writes.

```text
LOGBOOK/
├── 2027-03-12.md    Discussions, decisions and open questions
├── CURRENT.md       Recent notes
├── Reviews/         Weekly and monthly extracts
└── MEMORY.md        Project preferences you individually approved
```

## How it works with ChatGPT Memory

[ChatGPT Memory](https://help.openai.com/en/articles/8590148-memory-in-chatgpt) can use preferences and context to personalise replies when enabled. It may omit details. **Project Logbook** gives you dated files you can search, back up and verify in the project folder.

[Context compaction](https://learn.chatgpt.com/docs/developer-commands?surface=cli) shortens the active conversation. [Codex Memories](https://learn.chatgpt.com/docs/customization/memories?surface=app) can capture reusable context. The project [skill](https://learn.chatgpt.com/docs/build-skills) writes the log independently. Compaction does not trigger a write.

**You control what gets saved.** Say “Skip this turn” or “Pause project logging.” Private, restricted and read-only turns are skipped. No background monitoring or automatic uploads. Missing calls, interrupted writes or insufficient permissions can leave gaps. Your own cloud drive may sync project files.

[Usage](docs/usage.md)　·　[Assistant instructions](INSTALL.md)　·　[Commands](core/guide.md)　·　[Build and tests](docs/verification.md)

<details>
<summary>Backup download</summary>

Have your local assistant verify the [general edition](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/Logbook-Mac.zip) against the [checksums](downloads/SHA256SUMS). Share the public link and keep your working folder private.

</details>

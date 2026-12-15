![Logbook · 保存在项目里的 Markdown 日志，适用于 macOS 上的 Codex](docs/assets/logbook.png)

[English](README.en.md)　·　[安装与隐私](docs/usage.md)　·　[ISD 课程目录](docs/isd.md)　·　[文件校验值](downloads/SHA256SUMS)

**上周说要删的那页，最后留了吗？** 在同一个项目里新开聊天，Codex 可以先查当天的简短记录，再打开那一版文件核对。你也可以直接在 Finder 里读这些 Markdown。

| 下载到 Mac | 适合的工作 |
| --- | --- |
| **[下载通用版 ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/Logbook-Mac.zip)** | 作品集、研究、产品开发。按主题找回讨论、版本和下一步。 |
| **[下载 ISD 学期版 ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/ISD-Logbook-Mac.zip)** | PolyU ISD 2026/27。按课号整理讲义、作业、小组汇报和实验。 |

每个项目选一版。两个 ZIP 都是空白模板，内含完整 Skill 和本地安装程序。

## 第一次用

1. 解压后双击 `Start.command`，按提示新建一个文件夹。ISD 版可以先打开 `Choose-Courses.html`，选课后把课号粘贴给安装程序。
2. 在本机 Codex 打开安装程序显示的**新文件夹**。试着说「这次汇报先保留开场页，时长等彩排后再定。记下来，告诉我存在哪。」
3. 在同一项目新开聊天，问「只读查一下，上次定了什么？还有什么没定？」对照当天的 `YYYY-MM-DD.md`，确认能接上。

需要支持[本地 Skills](https://learn.chatgpt.com/docs/build-skills) 的 Codex。安装程序未签名。若 macOS 提示拦截，先查[校验与安装说明](docs/usage.md)，无需关闭系统保护。

## 一份汇报，三次记录

![虚构示例。上午讨论删开场页，下午小组决定保留，随后核对本地第三版。新聊天能查到文件，仍需核实提交回执。](docs/assets/example.png)

每次允许记录的对话结束前，助手在当日文件里写一两句。讨论、决定和核查结果分开记。上图是虚构示例，下面是对应的文件位置。

```text
LOGBOOK/
├── 2027-03-12.md    当天讨论，按主题分组
├── CURRENT.md       找最近的决定和待核项
├── Reviews/         周、月回顾
└── MEMORY.md        你逐条批准的项目偏好
```

ISD 版把这套日志放在 `90_CROSS_COURSE/LOGBOOK/`。讲义和交付物留在各门课的文件夹里。周、月结束后，助手下次成功记录时会补上摘录。想知道为什么改方案，可以问「对比这周的两个版本，列出改动和依据」。

## 和内置记忆怎么配合

| 你想做什么 | 可以用什么 |
| --- | --- |
| 让一段很长的对话继续下去 | [Codex 上下文压缩](https://learn.chatgpt.com/docs/developer-commands?surface=cli)把当前对话概括成更短的上下文。 |
| 让回答考虑你的习惯 | [ChatGPT Memory](https://help.openai.com/en/articles/8590148-memory-in-chatgpt) 按设置参考相关偏好和背景。 |
| 在后续工作中复用以前的经验 | [Codex Memories](https://learn.chatgpt.com/docs/customization/memories?surface=app) 开启后，可以从符合条件的会话中提炼本地记忆。 |
| 查某天做了什么，回到具体文件 | **Logbook** 在你选的项目里保存可检索的 Markdown。关键结论可以回到原件核实。 |

Logbook 独立于上述功能。上下文压缩不会触发日志写入。你可以说「这轮别记」或「暂停本项目日志」。

## ISD 学期版

![ISD 离线选课工具。选中课程后复制课号，安装程序只建立所选课程的文件夹。](docs/assets/courses.png)

安装包提供 29 个课号，预选四门示例课，可自行改选。实际注册以 eStudent 为准。[查看课程清单、Figma 协作和目录示例](docs/isd.md)

**分享时只发仓库链接或原始 ZIP。** 日志由可读写本项目的助手主动保存，私密、受限、只读和要求跳过的轮次不记。它不会监听其他聊天或自动上传。中断、无权限或未调用时可能漏记，云盘也可能同步你的工作目录。

[常用说法与已有项目接入](docs/usage.md)　·　[命令参考](core/guide.md)　·　[构建与测试](docs/verification.md)

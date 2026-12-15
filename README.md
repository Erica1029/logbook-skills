![Logbook · 保存在项目里的 Markdown 日志，适用于 macOS 上的 Codex](docs/assets/logbook.png)

[English](README.en.md)　·　[给安装助手的指引](INSTALL.md)　·　[课程清单](docs/isd.md)　·　[隐私与使用](docs/usage.md)

**把这句话发给 Mac 上的 Codex。** 它会核对安装包，创建学期文件夹，按课号整理目录，并尝试在新聊天里打开这个项目。全程不用操作终端。

```text
安装 https://github.com/Erica1029/logbook-skills 的 ISD 27 版，并打开新项目。
```

默认在 `~/ISD_2027_Spring` 建立 SD5512、SD5514、SD5532、SD5538 四门示例课。想换课，直接在上面那句后面加「只选 SD5512、SD5532」。已在 Codex 新建了空项目，可以说「装到当前空文件夹」。

做作品集、写作或产品开发，使用通用版。

```text
安装 https://github.com/Erica1029/logbook-skills 的通用版，并打开新项目。
```

只发「安装」和仓库链接也可以。助手会先确认版本。请使用能在本机读写文件、运行工具的 AI。安装助手请先读 [INSTALL.md](INSTALL.md)，按用户选择操作，不需要学生运行命令。

## 第一次打开

1. 检查助手返回的项目路径。遇到系统访问或信任提示，由你确认。若未自动打开，在 Codex「新建本地项目」中把这个文件夹选为源文件夹。打开聊天与长期固定在侧边栏分别操作。
2. 试着说「这次汇报先保留开场页，时长等彩排后再定。记下来，告诉我存在哪。」
3. 在同一项目新开聊天，问「只读查一下，上次定了什么？还有什么没定？」对照当天的 `YYYY-MM-DD.md`。

每轮允许记录的对话只留一两句摘要。私密、只读和要求跳过的轮次不记。无后台监听。需要兼容[本地 Skills](https://learn.chatgpt.com/docs/build-skills) 的客户端。[Mac 兼容性和打不开时的处理](docs/usage.md)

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

<details>
<summary>离线备用包 · 交给本机 AI 核验与安装</summary>

[下载通用版 ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/Logbook-Mac.zip) · [下载 ISD 学期版 ↓](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/ISD-Logbook-Mac.zip) · [SHA-256](downloads/SHA256SUMS)

</details>

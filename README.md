# Project Logbook

[English](README.en.md)　·　[安装指南](docs/usage.md)　·　[PolyU MDes ISD 学期版 ↗](docs/isd.md)

**换一个聊天，接着做上次的项目。** 哪个方案定了，为什么改，最后核对的是哪个文件？Project Logbook 让 Mac 上的 Codex 把这些线索留在项目文件夹里。你可以在新对话里继续问，也可以自己打开 Markdown 查看。

![一份汇报的虚构示例。上午讨论删页，下午决定保留，随后核对了本地 PDF。新聊天能查到版本，提交仍待核实。](docs/assets/example.png)

## 从一句话开始

复制到能读写本机文件的 **Mac 版 Codex**。无需操作终端。

```text
安装 https://github.com/Erica1029/logbook-skills 的通用版，并打开新项目。
```

默认创建 `~/My_Logbook`。已选好空项目，可以加一句「装到当前空文件夹」。按需确认系统的访问提示。若没有自动打开，在 Codex 新建本地项目时选助手返回的目录。[已有文件的项目怎么接入](docs/usage.md#已有通用项目)

**试一次跨聊天接续**

1. 在新项目里说「作品集首页先放原型演示，封面颜色还没定。记下来，告诉我文件路径。」
2. 在**同一文件夹**另开聊天，问「只读查本地日志，作品集首页决定了什么？什么还没定？给我依据路径。」
3. 打开助手给出的 `LOGBOOK/YYYY-MM-DD.md`，核对是否写清了已定和未定两件事。

## 一份项目日志能回答什么

| 工作场景 | 新聊天里可以直接问 |
| --- | --- |
| 设计与作品集 | 「上次为什么改了首页？把评审建议和我采纳的改动分开。」 |
| 研究与写作 | 「上周哪条观点找到了来源？哪些还需要补证据？」 |
| 产品与开发 | 「上次跑通的是哪个版本？还有哪台设备没测？」 |

助手在允许记录的回合结束前，按日期和主题保存一两句摘要。重要决定和版本回到任务文件核实。周、月结束后，下一次成功写入时会补上回顾摘录。

```text
LOGBOOK/
├── 2027-03-12.md    当日讨论、决定和待核项
├── CURRENT.md       近期记录入口
├── Reviews/         周、月回顾
└── MEMORY.md        你逐条批准的项目偏好
```

## 与 ChatGPT Memory 一起用

[ChatGPT Memory](https://help.openai.com/en/articles/8590148-memory-in-chatgpt) 开启后可参考偏好和相关背景，未必保留每次讨论的细节。**Project Logbook** 把项目记录写成有日期的本地文件。你可以查找、备份、逐条核对。换到同一目录的另一个聊天，先读日志就能接上。

[上下文压缩](https://learn.chatgpt.com/docs/developer-commands?surface=cli)会缩短当前对话的上下文。[Codex Memories](https://learn.chatgpt.com/docs/customization/memories?surface=app) 可以提炼可复用的经验。日志写入由项目里的 [Skill](https://learn.chatgpt.com/docs/build-skills) 单独完成，压缩时不会自动补写。

**记录由你控制。** 说「这轮别记」或「暂停本项目日志」。私密、受限和只读回合跳过。没有后台监听或自动上传。未调用技能、写入中断或权限不足时可能漏记。项目放在云盘时，云盘仍可能同步文件。

[常用说法](docs/usage.md)　·　[安装助手请读 INSTALL.md](INSTALL.md)　·　[命令参考](core/guide.md)　·　[构建与测试](docs/verification.md)

<details>
<summary>备用下载</summary>

将[通用版空白包](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/Logbook-Mac.zip)与可信的[校验值](downloads/SHA256SUMS)交给本机助手核对。分享仓库链接即可，自己的工作目录请留在本机。

</details>

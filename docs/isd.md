# ISD Logbook · PolyU MDes

**2027 Spring**　·　Mac 版 Codex　·　[其他项目用通用版](../README.md)

上次 Studio 评图，老师提了哪些建议？小组采纳了哪几条？下次汇报该从哪一版接着改？ISD Logbook 帮你把讨论摘要、待确认的问题和文件线索按课号与日期保存在自己的 Mac 上。队友照常用 Figma，无需跟着安装或填表。

[ChatGPT Memory](https://help.openai.com/en/articles/8590148-memory-in-chatgpt) 能参考你的偏好和相关背景，未必保留每次讨论的细节。Logbook 多留一份你能亲自打开的 Markdown 记录，换聊天也能核对。**只分享本页链接，保留自己的学习目录。**

**已经有 Spring 项目了？** [只补建课程聊天](#已经装过)，不用重新安装。

## 直接安装推荐四门

在能读写本机文件的 **Mac 版 Codex** 里开一个新聊天，复制整段发给它。想换课可先看[自选课程](#想选别的课)。

```text
安装 https://github.com/Erica1029/logbook-skills 的 ISD 27 版。

使用默认四门课程，创建独立的 ISD_2027_Spring 本地项目并打开。

安装完成后，按照课程标题库，为每门已选课程各创建一个带 Emoji、课号和英文短名的聊天。

已有同课号聊天就跳过，不改名，不重复创建。

如果当前客户端无法自动创建，请直接列出可复制的标题，并告诉我如何操作。

全程不需要我使用终端。
```

| 编号 | 聊天标题 | 课程全名 | 重点记录 |
| --- | --- | --- | --- |
| 01 | 🛠 SD5512 Prototyping | Prototyping and Scripting | 原型、脚本、运行方法 |
| 02 | 📊 SD5514 Visualisation | Advanced Visualisation and Interaction | 数据口径、图表、交互验证 |
| 03 | 🔬 SD5532 Systems | Lab Studies in Intelligent Systems Construction | 实验条件、结果、复现步骤 |
| 04 | 🎨 SD5538 Studio | ISD Specialism Studio | 评图反馈、小组决定、版本 |

默认创建 `~/ISD_2027_Spring`。系统如需访问确认，由你核对。没有自动打开时，在 Codex 新建本地项目，选择助手给出的文件夹。这里选的是**本机目录模板**，正式注册和上课安排以 eStudent 为准。

## 已经装过

**只有项目，没看到课程聊天？** 在 Codex 左侧选中已有的 `ISD_2027_Spring`，在这个项目里新建一个聊天，或打开已有的 Setup，复制下面整段发送。旧版没有标题文件也可以用。

```text
请在当前 ISD_2027_Spring 本地项目里补建课程聊天，不重装、不新建项目、不改文件。

先核对项目目录和 90_CROSS_COURSE/LOGBOOK/courses.tsv 里的已选课。
找不到清单或选课不明确时，先问我，不要猜。

只建已选的课。默认四门的标题如下。
🛠 SD5512 Prototyping
📊 SD5514 Visualisation
🔬 SD5532 Systems
🎨 SD5538 Studio

其他已选课请查 https://github.com/Erica1029/logbook-skills/blob/main/profiles/isd/chat-titles.tsv

核对本项目全部聊天标题，不读正文。同课号就跳过，不改名。
用客户端原生功能逐个创建，每建一个就核对标题和所属项目。
无法核对或创建时请停下，给我可复制的标题和手动步骤。
最后列出已建、已有和待确认的课程。全程无需我操作终端。
```

如果连选课清单也找不到，先确认打开的是安装时返回的文件夹。侧栏没有聊天和本地文件夹为空是两种情况。

## 课程聊天标题

自动建聊需要客户端支持项目和聊天管理。如果需要首条消息，每个新聊天会收到一次只读确认。只想看标题时，可以在安装提示里把建聊要求换成「只列出已选课的标题，不创建聊天」。

**手动创建**　选中原项目，逐门新建聊天，用「重命名」粘贴[上表](#直接安装推荐四门)中缺少的标题。其他课见[完整标题库](../profiles/isd/chat-titles.tsv)。

<details>
<summary>复制单个标题或一次复制整段建聊指令</summary>

打开新项目里的 `90_CROSS_COURSE/CHAT_TITLES.html`。点击一门课复制完整标题，或点「复制建聊指令」，粘贴到本项目的 Codex。折叠区里的其他课程不会被加进指令。中英文界面都可离线使用。

![默认四门课与其他八门课的离线复制页面](assets/chat-titles.png)

标题也在 `90_CROSS_COURSE/CHAT_TITLES.md`，不需要浏览器授权剪贴板。

</details>

## 想选别的课？

**知道课号**　把安装提示里的「使用默认四门课程」换成以下任意一句。

| 你想做什么 | 直接说 |
| --- | --- |
| 换一门 | 把默认的 SD5514 换成 SD5413，其他三门不变 |
| 加一门 | 默认四门再加 SD5414 |
| 自己组合 | 只建 SD5512 和 SD5532 |

**不记得课号**　把这句发给 Codex，等它列出本学期的 12 个选项，再回编号。

```text
帮我安装 https://github.com/Erica1029/logbook-skills 的 ISD 27 版。先列出第二学期的课程让我选，等我回复编号后再安装并打开项目。
```

回复「默认」选前四门。回复「只选 01 03 04 07」会保留原型、实验和 Studio，第四门选 SD5413。只需回复最终组合。

<details>
<summary>另外 8 门课 · 展开看编号和英文名</summary>

| 编号 | 聊天标题 | 课程全名 |
| --- | --- | --- |
| 05 | 🦋 SD5116 Transformation | Design for Transformation |
| 06 | 🧶 SD5117 Culture | Innovate with Lifestyle and Culture |
| 07 | 🌐 SD5413 Service Ecosystem | Socio-Technical Service Ecosystem |
| 08 | 🔭 SD5414 Future Services | Systemic Innovation and Designing Future Services |
| 09 | 🔄 SD5712 Design for Change | Design for Change |
| 10 | 🗺️ SD5717 Territories | Territories, Societies, and Spatial Complexes |
| 11 | 📈 SD5432 Service Data | Lab Studies in Data-Driven Service Design |
| 12 | 🛰️ SD5732 Territorial Tech | Lab Studies in Applied Technologies for Territorial Design |

</details>

<details>
<summary>更喜欢勾选？可以用安装包自带的离线选课页</summary>

请助手校验 [ISD 安装包](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/ISD-Logbook-Mac.zip) 后，先打开包内的 `Choose-Courses.html`，等你选完再安装。默认勾选四门，可切换学期。点「复制课号」，贴回同一个聊天。下图是界面预览。

![本机选课页预览。默认勾选前四门，右侧可以复制课号。](assets/courses.png)

</details>

以上换课示例用于第一次安装。安装器只建立新工作区，重复安装同版本同选择不覆盖已有内容。学期中改选时先保留原目录，要求助手核对学校证据并单独安排增补。不要用重装覆盖旧学期。没有许可的客户材料、访谈、原始个人数据和作答限制内容均跳过。

## 怎么知道记住了？

1. 在新项目里说「记一条练习，演示代号叫蓝鲸，视频时长还没定。写入本地日志，告诉我文件路径。」
2. 在**同一个项目另开新聊天**，问「只读查本地日志，上次练习的演示代号是什么？还有什么没定？给出日期和文件路径。」
3. 核对回答里有「蓝鲸」和「时长未定」，再打开 `90_CROSS_COURSE/LOGBOOK/YYYY-MM-DD.md` 确认原文。只有聊天答对、找不到对应文件，仍需检查。

没找到时，先核对打开的是助手返回的学期目录，再说「只读检查 isd-logbook 是否可用、是否暂停，以及最近一次成功写入的路径」。[常见问题](usage.md) · [安装助手指引](../INSTALL.md)

记录由本机助手执行，每次允许记录的对话留一两句摘要。私密、受限、只读和要求跳过的轮次不记。不会监听其他聊天、读取队友进度或自动上传。权限不足、未调用或中断时可能漏记。电脑的云盘设置仍可能同步文件。

<details>
<summary>其他学期与来源 · 三个学期共 29 个课号</summary>

[课程数据](../profiles/isd/subjects.tsv)

目录按 School of Design 的 *MDes Suggested Study Plan (2026/27) · Intelligent Systems Design* 2026 年 8 月 10 日版整理，英文课名对照[学院公开课程结构](https://www.polyu.edu.hk/sd/study/tpg/intelligent-systems-design/programme-structure/?sc_lang=en)。安装包只含课号、标题与本工具的整理建议。未收录学院文件、课件、个人课表、学生或小组资料。

| 修读表 | 去重后的课号 |
| --- | --- |
| 第一学期 · 15 门 | ABCT5T01、SD5008、SD5513、SD5114、SD5115、SD5411、SD5412、SD5511、SD5711、SD5713、SD5716、SD5131、SD5431、SD5531、SD5731 |
| 第二学期 · 12 门 | SD5512、SD5514、SD5532、SD5538、SD5116、SD5117、SD5413、SD5414、SD5712、SD5717、SD5432、SD5732 |
| 第三学期 · 2 门 | SD5009、SD5539 |

同一课号出现在不同类别只建一份。这里按这版建议表的学期栏列出，官网列出的其他科目不会被猜测分配到某学期。示例没有替你判断毕业要求。计划表对 SD5513 和 SD5514 有择一安排。SD5514 列出 SD5511 先修，SD5532 列出 SD5008、SD5531 先修及 SD5512 同修。实际适用条件、开课和选课结果请复核学院最新要求及 eStudent。

</details>

## 一周怎么用

以下均为虚构情境，不代表学校布置了任务。

| 你照常说 | 助手保留什么 | 对应位置 |
| --- | --- | --- |
| SD5512 这个原型终于能跑了，帮我记下演示方法。 | 运行环境、输入、实际验证过的步骤、尚未测试的设备 | `07_prototypes/` |
| SD5514 这两张图为什么看起来相反？ | 数据版本、计算口径、交互条件与待验证原因 | `07_visualisation/` |
| SD5532 今天这次实验失败了，帮我留给下周。 | 条件、观察、失败与重试建议，各自分开 | `07_experiments/` |
| SD5538 老师给了意见，组里还没拍板。 | 区分教师反馈、团队选择、待改内容和画布版本 | `07_reviews/` |

**同时做两项作业**　一个学期目录即可。给每项任务一个稳定短名，由助手自动沿用。比如 `LAB-A` 与 `DECK-B`。每个聊天只写自己负责的任务包，合并共享记录前重新读取。新聊天只需说“接着 LAB-A，先找依据”。不同工作树可能看到不同文件。

**团队演示**　有授权时引用现成 Figma 页面、节点和版本，在 `06_group_project/DECK-B/README.md` 记可核改动、仍需确认的结论与下一步。队友不用统一 AI 或改画布。编辑次数不能证明贡献。画布存在、导出成功、团队同意和正式提交需要不同的证据。

## 文件放哪里

```text
00_INBOX/                       新资料先到这里
01_ADMIN/timetable/             当期课表，注册与地点另核
30_SD5532_Systems_Construction/  只展示一门选中课
  COURSE_CONTEXT.md             当前进度、要求和未核项
  ASSIGNMENT_TRACKER.md         有依据的任务和状态
  SOURCE_INDEX.md               文件、出处、阅读范围和指纹
  01_syllabus/                  课程说明
  02_lectures/                  讲义
  03_readings/                  阅读材料
  04_notes/                     个人笔记
  05_assignments/               各自的任务包
  06_group_project/             组作和汇报
  07_experiments/               本课专项
  99_archive/                   已核旧版本
90_CROSS_COURSE/
  LOGBOOK/                      每天的线索、回顾、偏好
  KNOWLEDGE_INDEX.md            所选课程入口
  MASTER_DEADLINES.md           已核实的跨课期限
  HANDOFF.md                    学期交接
```

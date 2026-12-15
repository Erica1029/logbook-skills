# ISD Logbook · PolyU MDes

**2027 Spring**　·　Mac 版 Codex　·　[其他项目用通用版](../README.md)

**上次 Studio 评图后，哪一版能拿去汇报？** ISD Logbook 让 Codex 把讨论要点、已确认的决定和文件位置按课号与日期留在你的 Mac 上。换个聊天，仍能找到上次的依据。队友照常用 Figma，无需安装或填表。

[安装四门课](#直接安装推荐四门) · [自选课程](#想选别的课) · [为什么用 Logbook](#为什么用-logbook) · [学期与聊天分工](#为什么一个学期建一个项目) · [同一门课并行做两件事](#同一门课怎么并行做两件事)

## 直接安装推荐四门

在能读写本机文件的 **Mac 版 Codex** 里开一个新聊天，复制整段发给它。想换课可先看[自选课程](#想选别的课)。分享给同学时只发本页链接，保留自己的学习目录。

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

## 为什么用 Logbook

假设这周你在做自助寄存柜。周一老师建议加一个倒计时，周三小组决定先试文字提示，周五你要准备汇报。打开新聊天，最容易弄混的是**谁提过、最后选了什么、哪一版真的做出来了**。

| 你想找什么 | 去哪里看 | 这个例子里能核对什么 |
| --- | --- | --- |
| 上次讨论过什么 | 按日期和课号查本地日志 | 周一有倒计时建议，尚未采纳 |
| 为什么改方案 | 查看该任务文件夹里的 `README.md` | 周三选了文字提示。理由没记清就保留为待核 |
| 能否把它写进汇报 | 回到获准查看的原型、截图或 Figma 版本 | 界面里有文字提示，不代表已经做过用户测试 |

[ChatGPT Memory](https://help.openai.com/en/articles/8590148-memory-in-chatgpt) 可以参考你的偏好和相关背景，但可能省略具体讨论。Logbook 把允许记录的回合写成一两句有日期的 Markdown，方便你自己打开、查找和纠正。重要版本另存到任务文件夹。

**换聊天时靠文件接续。** 新聊天需要能访问同一个本地目录，并实际读过记录。Logbook 不会同步各个聊天的全文。即使聊天很长、上下文经过压缩，已经保存的文件也可以重新打开。没写进文件的内容不会因压缩而自动补记。

下次开新聊天，可以直接这样问。

```text
只读，接着 SD5538 上次的评图。请查最近的课程日志和任务文件。
老师建议了什么？小组最后选了什么？哪一版能演示？
给我对应的文件位置，找不到依据的地方标成待核。
```

## 为什么一个学期建一个项目

**学期共用一份日程，每门课保留自己的材料。** 例如周五要做 Studio 汇报，同一周还要演示原型。放在同一个本地项目里，助手可以一次对照各课作业表和 `90_CROSS_COURSE/MASTER_DEADLINES.md`，看出哪里撞期。每门课各建项目也可以，只是跨课排期时要另外汇总，不同项目里的日期可能更新得不一样。

每次做单科作业，只让助手读这门课的要求、最近记录和相关文件。下学期另建目录，避免沿用旧的截止日期。**有独立保密要求、不同访问权限或单独代码仓库时，建议把那部分工作分开。** 聊天名称不能隔离文件权限。

| 聊天 | 什么时候用 | 可以直接这样说 |
| --- | --- | --- |
| 🎨 SD5538 Studio 等课程主聊天 | 一门课的要求、版本与决定 | 这次评图之后，有哪两页要改？ |
| 🏠 Semester HQ | 跨课排期、汇报冲突、整周计划 | 对照四门课的已核期限，帮我排这周。组内目标另列。 |
| ⚙️ Spring Setup | 目录、日志和工具设置 | 只读检查昨天的实验记录存在哪，为什么新聊天没找到？ |

安装提示只请求创建所选课程的主聊天。**四门课一起上，建议再开一个 Semester HQ。** 偶尔的设置问题也可以在这里问。经常调整工具时，再把 Spring Setup 单独开出来。两个入口都可选，日常说课号和任务就够了。

## 同一门课怎么并行做两件事

以 SD5538 的一次小组评图为例。你想一边试寄存柜原型，一边做汇报。**选中同一个学期项目，用两个普通本地聊天分头做。** 如果课程主聊天已经在做原型，只需再开一个汇报聊天。两个聊天都先读同一份项目说明，各写自己的文件。

**① 原型聊天** · `SD5538 · 原型测试`

```text
接着 SD5538 的寄存柜评图，只负责原型测试。先查本课要求和上次确认的版本。
在本课 06_group_project/LOCKER-DEMO/README.md 记录版本、实测结果和没测的地方。
没有可运行的原型就写待验证。别改汇报稿、共享画布或课程总表。
```

**② 汇报聊天** · `SD5538 · 汇报稿`

```text
接着 SD5538 的寄存柜评图，先查本课要求和上次确认的版本，只准备三分钟汇报。
在本课 06_group_project/LOCKER-DECK/ 写大纲和讲稿，在该目录的 README.md 记版本。
可以读 LOCKER-DEMO 的记录，没验证的结果先留空。别改原型、共享画布或课程总表。
```

**③ 回到课程主聊天** · 等两边都保存后再发

```text
重新读取 LOCKER-DEMO 和 LOCKER-DECK 的最新文件，检查汇报有没有用旧截图、
把建议写成决定，或把未测试的内容写成成功。列出冲突和证据路径。
只把核实过的变化更新到本课项目记录里，有分歧的留给我确认。
```

文件夹短名可以让助手起，之后沿用即可。两边都要改同一页时，先分别出草稿，由一个聊天合并。普通课程文档用本地聊天就够了。只有代码已用 Git 管理、确实需要隔离改动时，再考虑 [Git 工作树](https://learn.chatgpt.com/docs/environments/git-worktrees)。每个工作树有自己的文件副本，切换前要核对版本。

## 一周怎么用

以下均为虚构情境，不代表学校布置了任务。

| 你照常说 | 助手保留什么 | 对应位置 |
| --- | --- | --- |
| SD5512 这个原型终于能跑了，帮我记下演示方法。 | 运行环境、输入、实际验证过的步骤、尚未测试的设备 | `07_prototypes/` |
| SD5514 这两张图为什么看起来相反？ | 数据版本、计算口径、交互条件与待验证原因 | `07_visualisation/` |
| SD5532 今天这次实验失败了，帮我留给下周。 | 条件、观察、失败与重试建议，各自分开 | `07_experiments/` |
| SD5538 老师给了意见，组里还没拍板。 | 区分教师反馈、团队选择、待改内容和画布版本 | `07_reviews/` |

**团队演示**　有授权时引用现成 Figma 页面、节点和版本，在 `06_group_project/LOCKER-DECK/README.md` 记可核改动、仍需确认的结论与下一步。队友不用统一 AI 或改画布。编辑次数不能证明贡献。画布存在、导出成功、团队同意和正式提交需要不同的证据。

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

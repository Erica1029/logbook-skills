# ISD · 用自己选的课开始

[回到首页](../README.md)　·　[ISD Mac 版](https://github.com/Erica1029/logbook-skills/raw/refs/heads/main/downloads/ISD-Logbook-Mac.zip)　·　[课程数据](../profiles/isd/subjects.tsv)

![离线课程选择界面。可跨学期挑选、复制课号和预览每门课的专项目录。](assets/courses.png)

在 Mac 本地 Codex 里说「安装 https://github.com/Erica1029/logbook-skills 的 ISD 27 版，并打开新项目」。可以直接补充课号，或打开备用包的 `Choose-Courses.html` 勾选后把课号发给助手。默认四门为 SD5512、SD5514、SD5532、SD5538。

## 选课范围

目录按 School of Design 的 *MDes Suggested Study Plan (2026/27) · Intelligent Systems Design* 2026 年 8 月 10 日版整理，英文课名对照[学院公开课程结构](https://www.polyu.edu.hk/sd/study/tpg/intelligent-systems-design/programme-structure/?sc_lang=en)。安装包只含课号、标题与本工具的整理建议。未收录学院文件、课件、个人课表、学生或小组资料。

| 修读表 | 去重后的课号 |
| --- | --- |
| 第一学期 · 15 门 | ABCT5T01、SD5008、SD5513、SD5114、SD5115、SD5411、SD5412、SD5511、SD5711、SD5713、SD5716、SD5131、SD5431、SD5531、SD5731 |
| 第二学期 · 12 门 | SD5512、SD5514、SD5532、SD5538、SD5116、SD5117、SD5413、SD5414、SD5712、SD5717、SD5432、SD5732 |
| 第三学期 · 2 门 | SD5009、SD5539 |

同一课号出现在不同类别只建一份。这里按这版建议表的学期栏列出，官网列出的其他科目不会被猜测分配到某学期。示例没有替你判断毕业要求。计划表对 SD5513 和 SD5514 有择一安排。SD5514 列出 SD5511 先修，SD5532 列出 SD5008、SD5531 先修及 SD5512 同修。实际适用条件、开课和选课结果请复核学院最新要求及 eStudent。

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

## 安装之后

安装器只建立新工作区，重复安装同版本同选择不覆盖已有内容。学期中改选时先保留原目录，要求助手核对学校证据并单独安排增补。不要用重装覆盖旧学期。没有许可的客户材料、访谈、原始个人数据和作答限制内容均跳过。

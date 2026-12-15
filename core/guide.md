# Logbook · 助手操作指南

使用实际启用的版本。在当前项目根目录把下文的 `LOG` 替换为 `/usr/bin/perl .agents/skills/logbook/scripts/logbook.pl` 或 `/usr/bin/perl .agents/skills/isd-logbook/scripts/logbook.pl`。不要求使用者手输命令。传入数据一律作为参数或标准输入，不把原始文本拼进 shell。引用路径须相对于项目根。以项目规则为先。

## 轮次

- 整个项目长期暂停时，应本人明确要求才用 `LOG mode pause --confirmed`。暂停时不读写日志，单轮别记直接跳过即可。本人明确恢复时用 `LOG mode enable --confirmed`，再用 `LOG mode show` 确认。暂停期间不补抓。

- 用户要求只读、别记、临时或暂停时不写。任何涉及身份、客户、受限材料、访问凭证、访谈、私信、健康或财务细节的轮次直接跳过，连占位都不存，不把内容传进程序。不能依赖正则自动脱敏。不要监听或抓取别的聊天。无法判断时先跳过。
- 取一个本轮唯一键，6–100 位 ASCII 字母、数字、下划线、连字符。优先用界面已提供的轮次 ID，取不到就用 `/usr/bin/uuidgen` 生成一次，不能用会跨轮重复的 thread ID。只存截短的哈希。重试沿用同一键、主题、正文及参数。最多一个主主题。任务号以字母开头，最多 32 位，不用人名。
- `LOG note TOPIC TYPE KEY [relative.md] [--task ID]`。一行一两句，最多 210 字符，由 stdin 提供。可选依据只允许已回读、可安全引用的本地 Markdown。课程主题只引本课；不指向原始资料、收件箱、私人文件或日志自身。
- TYPE 可用 question 问答、discussion 讨论、decision 决定、delivery 交付、check 核查、correction 更正、next 下一步、open 待核、feedback 反馈、preference 偏好。文件交付不能证明已提交。纠正保留旧记录，并在新句点明改的内容。一个回复包含多件事时，一条短日志指向主任务的详细记录。
- 终端显示 SAVED 或 UNCHANGED 后按主题调用 `LOG recent TOPIC [任务号]` 复核。`NOTE_SAVED_REVIEW_PENDING` 表示日记已保存，派生页需要另查。若写入冲突，保留原件，先核对。不能确认写入时明确报告，不换新键重试。依项目允许，可另存单独一份手动笔记并标明不在自动视图中。
- 仅在用户明确授权补记且有可靠时间和依据时运行 `LOG backfill YYYY-MM-DD HH:MM note TOPIC TYPE KEY`。补记完成后用 `LOG refresh` 和 `LOG catchup`。不能凭上下文猜日期或复原原文。

## 找回与提炼

- 旧讨论可用 `LOG search TOPIC [--task ID] [START END]`，从 stdin 提供不超过 60 字符的普通关键词。按时间倒序最多十条，只查本主题可见摘要。普通词不用正则表达式。必要时再回到任务包或原件确认。

- `LOG recent TOPIC [任务号]` 查最近五条。`LOG resume TOPIC [任务号]` 先列最近变化与待核线索，再列五条摘要。`LOG refresh` 更新 CURRENT.md。该页提取最近 60 个有记录的日期内的变化，限 12 条，不能代替任务表或正式决定。要核对真实文件和后续更正。
- `LOG due` 只看已结束且有记录的周、月。下一条常规日志写入后顺带处理最多两个待更新周期。`LOG catchup` 每次补最多十二份。周一至周日，ISD 用香港日期，通用版用本机日期。空周期不造记录。没有轮次时没有定时任务。
- `LOG review week YYYY-MM-DD`、`LOG review month YYYY-MM-DD`、`LOG review term START END`。日期使用 ISO 格式，term 首尾都计。默认只读，列出指纹和最近最多 60 条可引用的摘要。`--save` 只保存简明视图。每类摘录有上限。原始日期记录始终保留。学期复盘给出有依据的交付线索，使用前重新核实个人贡献与发布许可。
- 需要深度复盘时，先读预览，按同一主题找出实际进展、理由变化、未决问题，区分提议与确认。以 `LOG reflect week YYYY-MM-DD 指纹` 或对应的 month、term 参数保存，stdin 每行 `来源ID[,其他来源ID]`、真实制表符、提炼句。至多 6 行，每行 1–4 个已核 ID。禁止捏造、跨主题拼错因果或把讨论写成决定。指纹失效则重读。相同输入只存一个版本，新增日志后重新生成会保留旧版本，最新回顾只挂当前指纹。程序验证引用是否存在，语义由助手与人复核。
- `LOG doctor` 核对日志结构、重复键、缺失引用、派生页和积压。它无法证明覆盖了全部对话。派生页手改时保留现场，勿强制覆盖。

## 本地偏好

用户表达长期习惯才用 preference，不附任务或路径。月度回顾包含候选与 ID。只在本人明确同意**这条具体偏好**时用 `LOG memory approve YYYY-MM-DD ID --confirmed`，日期取候选所在日志。撤销用 `revoke` 替代 `approve`，保留历史。`LOG memory show` 核对实际有效内容。仅此工作区的 MEMORY.md 随之更新，不写入平台记忆、全局配置或其他项目。别把学期事实、提交、截止、个人身份或未经确认的 AI 推断做成偏好。

## 资料与任务

1. 先确认本人有保存权且文件属于本项目。`LOG route TOPIC KIND [相对文件]` 只查目标和索引指纹。INDEX_MATCH 只是索引里出现过。保持归属不明的文件在 00_INBOX。
2. `LOG task TOPIC KIND TASK_ID` 在通用版 work 或 ISD 的 group、assignment、special 下创建空白交接页。若存在则复用，跨聊天只写各自包，合并共同文件前重读。
3. 明确授权才调用 `LOG intake TOPIC KIND '00_INBOX/sample.pdf' [--task TASK_ID] [--week W02] --approved`。先建任务。周次仅限 ISD 已知周次，未知时省略。stdin 一行 `来源与版本`、真实制表符、`实际阅读范围`，不能用猜测或隐私替代。支持普通 PDF、文本、表格、图片、现代 Office、Keynote、FIG、MP4、MOV，拒绝可执行文件、压缩包与链接。程序只做本地保存与 SHA-256 校验，不读取语义。保存后重读索引和目标文件。若中断留下已复制文件，核对原件后用相同参数重试即可。绝不删除、覆盖、自动解压或上传。

```sh
printf '公开文档 v2\t只读过摘要\n' | /usr/bin/perl .agents/skills/logbook/scripts/logbook.pl intake RESEARCH source '00_INBOX/Notes.pdf' --approved
printf '课堂材料 v2\t选读第 1 至 3 页\n' | /usr/bin/perl .agents/skills/isd-logbook/scripts/logbook.pl intake SD5532 lecture '00_INBOX/Slides.pdf' --week W02 --approved
```

私人日志保存在普通本地文件中。放在云盘的位置可能被系统同步。勿把整份项目加入共享仓库。

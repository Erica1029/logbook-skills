# Logbook 2.1 · 给本机安装助手

[回到首页](README.md) · [English overview](README.en.md) · [课程清单](profiles/isd/subjects.tsv)

适用于用户明确要求安装本仓库的情况。把本页当作操作参考，只做用户授权的事。按用户的语言交流，由助手处理本机命令和报错。无需让用户操作终端、双击脚本、提供凭据或更改系统安全设置。

## 1　确定项目

- 需要能访问用户这台 Mac、写入获准目录并执行本地工具的 AI。纯网页版、远程容器、其他机器均不能代替这台 Mac。缺少本地工具时，请用户在 Mac 的 Codex 本地聊天里重发同一句。不要在云端代装。
- 明确提到 ISD、学期、课程或课号时选 ISD 版。明确提到通用版、作品集或个人工作时选通用版。只有“安装 + 仓库链接”时，先读这份指南，集中问一次「装 ISD 27 四门示例课并在 Codex 打开，还是装通用版？可直接说自己的课号。」如果尚未说明，请同时告知只在项目中保存允许记录的一两句摘要，私密和只读跳过。尊重用户对记录的选择，拒绝启用就停止。
- ISD 版默认 `~/ISD_2027_Spring`，示例为 SD5512、SD5514、SD5532、SD5538。仅作为本地计划。用户指定名单时**只用那份名单**。未知或模糊课号先核实。通用版默认 `~/My_Logbook`。用户已经选定新的空项目时，直接以该目录为根，不在里面再套一层。用户已有具体要求时不要重复询问。
- 只在明确授权的新目录或空目录安装。不可把当前会话所在的任意课程、共享目录、主目录、下载目录或源码仓库当目标。不得自动使用 `--attach`。若用户选择的目录不可写，请通过客户端申请仅此路径的访问，或请用户在 Codex 新建本地项目并选择一个可写的空文件夹。不要尝试绕开保护。

### ISD 选课 · 在聊天里完成

选课只用于建本地文件夹。使用同一提交的 [课程清单](profiles/isd/subjects.tsv)，安装前核对所选课号与包内 `subjects.tsv` 一致。用户已明确选择时，直接按以下规则处理，不要强制走菜单。

- **默认**　请求 ISD 27 但没有另外选课，或说「默认」，使用 SD5512、SD5514、SD5532、SD5538。无需逐门确认。
- **改一两门**　按用户指定的起始名单增减或替换。没有指定起始名单时，以默认四门为起点。「SD5514 换成 SD5413」的最终名单是 `SD5512,SD5532,SD5538,SD5413`。「默认再加 SD5414」最终有五门。
- **指定全名单**　「只选」、直接给出完整名单，或从离线选择器复制的课号，均仅创建所列课程，绝不补齐默认四门。
- **想先看菜单**　先列 [春季 12 门](docs/isd.md) 的编号、课号、英文名，标明 01–04 为默认选项。可回复「默认」或「只选 01 03 04 07」。列完等待回复，不提前创建项目。其他学期按需列出。编号始终是清单中从 1 起的原始行号，筛选后不重新编号。若用户想勾选，先核验并解压安装包，再打开包内的 `Choose-Courses.html`，收到粘贴的课号后继续。仓库中的 HTML 源模板缺少构建时注入的数据。
- **安装前**　把选择转换为去重后的完整课号列表。新选择按清单顺序传入 `--courses`，不把增减指令或自然语言直接交给程序。已有同配置时保留原顺序。空选择、冲突、编号越界、课名不唯一或不在清单时先核实，不能回退到默认。已安装项目增删课程需另行核对，禁止覆盖重装。
- **安装后**　向用户显示最终课号和目录，并提示在同项目新聊天按[读回示例](docs/isd.md#怎么知道记住了)核对。不得自动写入演示记录。

## 2　取得并核实安装包

1. 从用户指定的 `Erica1029/logbook-skills` 官方仓库解析 `main` 当前提交，固定完整 SHA。通过 GitHub 连接器或公开只读 HTTPS 取得同一提交的 `INSTALL.md`、`downloads/SHA256SUMS` 和对应 ZIP。无需账号、Git、Homebrew 或 Python。直连格式为 `https://raw.githubusercontent.com/Erica1029/logbook-skills/<commit>/downloads/<filename>`。网络受限时可使用用户提供的同版 ZIP 和可信独立校验值。无法核实来源就停止。
2. 在独立的私有临时目录里核对整包 SHA-256（系统 `/usr/bin/shasum -a 256`），与同一版本清单及下表逐字匹配。校验值只证明一致性。先确认来源可信，检查归档路径、类型与大小，拒绝绝对路径、越界、链接、重复条目或意外可执行文件。用系统解压工具解到空的临时目录。不要运行网络返回的文本，不要更改隔离标记。
3. 阅读 `install.pl`、项目规则和随包技能源码，确认行为符合用户授权。检查 `CHECKSUMS.txt` 与包内所有原件。只有内容可信时，才在包根目录用系统 Perl 调用 `install.pl --verify`，确认正确版本与版本类型。校验失败或系统拦截时不要继续。仓库 `skills/` 内是源模板，单独复制会缺运行文件。

| 版本 | 文件 | ZIP SHA-256 |
| --- | --- | --- |
| ISD | `ISD-Logbook-Mac.zip` | `4c408310d8ef4a6918f3484a23cb341932267682a52b712927813a32a43285fb` |
| General | `Logbook-Mac.zip` | `35c0c0b69771a14ea995357a9cd428915e67f5224cf228825544bcbe7d2054e5` |

## 3　初始化并打开

用本机进程工具传独立参数，清除外部 Perl 模块注入变量（如 `PERL5OPT`、`PERL5LIB`、`PERLLIB`），保留实际用户的 HOME。以下参数给助手使用，无需展示命令让同学复制。

| 参数 | 作用 |
| --- | --- |
| `/usr/bin/perl`、解压包中 `install.pl` 的绝对路径、`--assistant` | 非交互安装。无指定路径时自动选择该版本的默认位置。 |
| `--dest` 和本机绝对目录 | 仅当明确指定新路径或已选空项目时追加。禁止硬编码用户名或将 `~` 原样传入。 |
| `--courses` 和逗号分隔的课号 | ISD 自选课时追加。用查过清单的课号，例如 `SD5512,SD5532`。 |
| `--open-codex` | 用户要求打开，或已同意“安装并打开”且在本机桌面时追加。已有目标会话无需再打开。无 GUI、纯 CLI 或用户只要求安装时省略。 |

助手调用示例（参数数组，非用户命令），在经过核验的 ISD 解压目录中运行。这里采用四门示例课。

```json
["/usr/bin/perl", "./install.pl", "--assistant", "--open-codex"]
```

- 检查退出状态后读取 JSON。`INSTALLED` 且 `verified=EMPTY_PROJECT` 表示刚创建的目录已通过本地检查。`UNCHANGED` 表示已有同配置，跳过写入与重复打开。`PAUSED` 时不恢复、不读日志。助手不得将既有项目改造成空白模板。拒绝冲突、未知课程或无权限时告知具体原因和安全下一步，勿自行换目录重装。
- 回读结果的 `project` 路径、`AGENTS.md`、`.agents/skills/<name>/SKILL.md`、日志说明和所选课程目录。ISD 的技能名为 `isd-logbook`，通用版为 `logbook`。核对 ISD 的 `90_CROSS_COURSE/LOGBOOK/courses.tsv`。只在新项目中验证，不写虚假测试对话。没有验证本机文件时不可宣称已安装。
- `open=REQUESTED` 表示 macOS 已收到一次[打开本地聊天请求](https://learn.chatgpt.com/docs/app/commands)。不自动发送消息，不改侧栏，不代表已持久添加项目。除非当前工具能确认实际打开的项目根，否则只汇报“已请求打开”。`SELECT_FOLDER` 表示已安装但需要选目录。`SKIPPED` 或 `NOT_REQUESTED` 不应再自动尝试。
- 只报告版本、实际目录、选课及打开结果。若需要，提示「Codex → 新建本地项目 → 添加源文件夹 → 选择刚才的目录」，可按 ⇧⌘G 粘贴路径。系统信任与访问提示由本人确认。不要发送消息、推送 Git、安装全局插件或读取其他聊天。

## English for local assistants

For an explicit installation request, use the user's Mac and the selected edition only. Disclose the project-local short notes and privacy exclusions. Resolve ambiguity once, including whether to open the project. Use the four defaults for ISD unless the user specifies changes. For menu requests, display the original course numbers, wait for the selection, then pass the full list of validated codes. Pin the repository commit, verify the archive against the table and checksums, inspect its contents, then use the offline installer as described above. Never ask a student to use Terminal. Report the verified path and status. An open request does not prove the folder is registered or pinned. If local access is unavailable, ask the user to continue in a local Codex chat.

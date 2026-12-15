# ISD Logbook · Mac 2.0.1

1. 解压。想图形选课可先打开 `Choose-Courses.html` 并复制课号。双击 `Start.command`。只给你选定的新文件夹安装，不要求管理员权限。按回车使用四门示例，或输入空格分隔的序号或课号。以学院实际安排为准。
2. 在本机 Codex 中打开终端显示的文件夹，开始新聊天。输入“$isd-logbook 带我熟悉这里，告诉我日志在哪里”。打开 `90_CROSS_COURSE/LOGBOOK` 下的当日日记核对。
3. 换个新聊天，仍在同一目录，说“只读，接上一次讨论”。私密和只读跳过。关闭时不会丢失已经写好的本地文件。

Mac 若拦截未签名脚本，先核实来源和校验值。可以在已解压的本目录查看源码并执行 `/usr/bin/perl ./install.pl --verify`。确认可信后也可以执行 `/usr/bin/perl ./install.pl --interactive`。无需关闭系统保护。缺少系统 Perl 时停止，无需安装第三方库。

`/usr/bin/perl ./install.pl --list` 可查看三个学段的选项。每个文件夹用一份个人选择。目录名只是工作区标签。

日志由能读写项目且遵守规则的本机助手写入。没有后台收集、跨平台同步或自动发布。工作目录仅属个人，系统可能同步云盘文件。分享时仅用原始空白 ZIP。

## English

Unzip. Optionally open Choose-Courses.html to pick and copy your subject codes. Double-click Start.command. Press Return to select four sample courses, or type course numbers or codes separated by spaces. This is a personal plan only. Choose a fresh folder in Home, then open the printed path as a local Codex project. Try “$isd-logbook show me how to pick up here tomorrow.” Check the dated Markdown file in `90_CROSS_COURSE/LOGBOOK`. Start another chat in the same folder and ask for a read-only recap. No sign-in, upload, scripts running in the background or paid API key are required by this installer. Keep your working folder private.

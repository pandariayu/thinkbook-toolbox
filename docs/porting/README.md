# 用 AI 编程助手适配你的联想机型 / Port to your Lenovo model with an AI coding agent

**中文**

ThinkBook Toolbox 目前支持 ThinkBook 16p G4 IRH 和 G6 ADR。很多联想 IdeaPad / Yoga / ThinkBook
机型用的是同一套固件接口（`VPC2004` 设备），所以大部分功能可以直接用，剩下的差异（传感器字段、
麦克风静音键、Fn+Q 等）可以让 AI 编程助手照着已有机型的做法来适配。

1. 克隆本仓库，用 Claude Code、Codex、Gemini CLI、Cursor 等编程助手打开。
2. 打开 [`prompt.md`](prompt.md)，把分隔线下面的全部内容复制给助手，并先填好两处 `<…>`：
   你的机型和型号代码（如 21LD），以及你能在哪些系统上运行命令。
3. 助手会先收集信息、对比已有机型，然后**停下来给你一份对比表和计划**，等你同意后才写代码。
   需要 `sudo`、写 EFI、装 kext 或重启的步骤，它会先问你。
4. 先用 **U 盘上的 EFI** 测试 kext，保留一份能正常启动的 EFI。
5. 测试完用 [`hardware-report.md`](hardware-report.md) 整理结果，向本仓库提交 PR。
   愿意的话，你可以成为该机型的维护者。

ThinkPad 用的是另一套固件接口（`HKEY`），不在本项目范围内。

**English**

ThinkBook Toolbox supports the ThinkBook 16p G4 IRH and G6 ADR today. Many Lenovo IdeaPad / Yoga
/ ThinkBook models share the same firmware interface (the `VPC2004` device), so most features
work as is; the differences (sensor fields, mic-mute key, Fn+Q, …) can be ported by an AI coding
agent following the existing models.

1. Clone this repository and open it in Claude Code, Codex, Gemini CLI, Cursor or similar.
2. Copy everything below the line in [`prompt.md`](prompt.md) into the agent, after filling in
   the two `<…>` placeholders: your model and machine type, and where you can run commands.
3. The agent collects facts, compares them with the supported models, then **stops with a
   comparison table and a plan** before writing code. It asks before anything that needs `sudo`,
   writes an EFI, installs a kext or reboots.
4. Test the kext from a **USB EFI** first, and keep a known-good EFI.
5. Summarise the results with [`hardware-report.md`](hardware-report.md) and open a PR. If you
   like, become the maintainer for your model.

ThinkPads use a different firmware interface (`HKEY`) and are out of scope.

Files: [`prompt.md`](prompt.md) (the prompt) · [`hardware-report.md`](hardware-report.md)
(results template) · [`../../AGENTS.md`](../../AGENTS.md) (repo guide every agent reads first).

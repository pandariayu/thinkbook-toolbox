---
name: New model support / 新机型适配
about: Report a Lenovo model you tested or want to add / 报告你测试过或想适配的联想机型
title: "New model: <model> (<machine type>)"
labels: new-model
---

<!--
EN: Tip: docs/porting/prompt.md lets an AI coding agent do most of the porting work for you.
    Fill in docs/porting/hardware-report.md below. Redact serial numbers, MLB/ROM/UUID,
    user names and Wi-Fi names.
中文：提示：docs/porting/prompt.md 可以让 AI 编程助手帮你完成大部分适配工作。
    请按 docs/porting/hardware-report.md 填写下面的内容，并去掉序列号、MLB/ROM/UUID、用户名和 Wi-Fi 名称。
-->

## Machine / 机器

- Model / machine type:
- CPU:
- BIOS:
- macOS / OpenCore:
- ThinkBook Toolbox / ThinkBookVPC version:

## ACPI facts / ACPI 信息

(See docs/porting/hardware-report.md → "ACPI facts")

## Test results / 测试结果

(See docs/porting/hardware-report.md → "Test results")

## Logs (redacted) / 日志（已脱敏）

```text
tbctl status
tbctl drivers
ioreg -c local_thinkbook_VPC -r -l | grep -E 'ECSource|EC.*Field|VPC|LastVPC'
```

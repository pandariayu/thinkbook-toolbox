# Porting prompt for coding agents

Copy everything below the line into your AI coding agent (Claude Code, Codex, Gemini CLI,
Cursor, …) from a clone of this repository. Replace the two `<…>` placeholders first.

---

You are helping me port **ThinkBook Toolbox** (https://github.com/pandariayu/thinkbook-toolbox), a
macOS (OpenCore Hackintosh) replacement for Lenovo Vantage, to my laptop:

- **My laptop:** `<model name and machine type, e.g. "ThinkBook 14+ G6 IMH, 21LD">`
- **Where I can run commands:** `<"macOS only" / "macOS and Windows (dual boot)" / "macOS and Linux">`

Work in this repository. Read `AGENTS.md` first and follow its hard rules for the whole task.
Then read `docs/details.md` (sections "How it works", "Temperatures and fans", "Mute keys",
"ThinkBook 16p G6 ADR support") and `docs/vantage-reverse-engineering.md`. The G6 ADR port
(`ThinkBookKit/Machine.swift`, `G6Status.swift`, `acpi/make-ssdt-kbc0-micmute.py`, kext
`ECSource = "acpi"`, `FnQKey.swift`) is a complete worked example of adding a model: use it as
your template.

## Safety rules (repeat of AGENTS.md, do not skip)

- Explore read-only first. **Ask me before** any command that needs `sudo`, installs or loads a
  kext, writes an EFI partition, changes NVRAM or reboots. Never flash BIOS/EC firmware.
- The kext must never write EC RAM or evaluate an ACPI name you haven't read in my DSDT. New
  allowed methods/arguments go into `kext/ThinkBookVPCPolicy.hpp` only with DSDT evidence, with
  allow and deny tests in `tests/kext-policy.cpp`.
- Don't change behaviour on the existing models (G4 IRH, G6 ADR). New code paths only for my
  model, selected by `ThinkBookModel.detect`.
- Never put serial numbers, MLB/ROM/UUID, user names, Wi-Fi names or Lenovo calibration reports in
  code, commits, logs or the PR. Redact before showing me anything you'll post.
- If my laptop is a **ThinkPad** (no `VPC2004` device; ThinkPads use `HKEY`/`thinkpad_acpi`),
  stop after Phase 1 and tell me: this project's architecture doesn't cover it.

## Phase 0: collect facts

Give me the commands to run (I'll paste the output), or run read-only ones yourself if you have
a shell on the machine. Collect:

**macOS (with ThinkBook Toolbox installed if possible):**
```bash
sysctl -n machdep.cpu.brand_string machdep.cpu.vendor
tbctl status; tbctl drivers; tbctl color
tbctl raw DYTC 0; tbctl raw HALS; tbctl raw GBMD
ioreg -c local_thinkbook_VPC -r -l | grep -E 'ECSource|EC.*Field|VPC|LastVPC|GBMD|HALS'
ioreg -l | grep -E 'IOHDACodecFunctionSubsystemID|IOHDACodecVendorID'
ioreg -lw0 -p IOACPIPlane | grep -E 'VPC2004|PNP0C09|PNP0C14|PNP0303|_UID'
ioreg -lw0 | grep -E 'DisplayVendorID|DisplayProductID'
kmutil showloaded --list-only 2>/dev/null | grep -iE 'thinkbook|lilu|applealc|simplehda|voodoo|yoga'
```
Then, with my OK: `tbctl keys` while I press Fn+Q, F1, F4 and the brightness keys, and
`tbctl ec` (sensors).

**ACPI tables (needed):** one of
- OpenCore: set `Misc → Debug → SysReport = true`, boot once, copy `EFI/SysReport/ACPI/`;
- Windows (PowerShell): `$k=Get-ChildItem 'HKLM:\HARDWARE\ACPI\DSDT' -Recurse | Select -Last 1; [IO.File]::WriteAllBytes("$HOME\dsdt.aml",(Get-ItemProperty $k.PSPath).'00000000')`;
- Linux: `sudo cat /sys/firmware/acpi/tables/DSDT > dsdt.aml`.

Decompile with `iasl -d dsdt.aml` (ACPICA) and read the `.dsl`.

**Windows (if available, read-only):** model and machine type
(`Get-CimInstance Win32_ComputerSystem`), Lenovo WMI classes
(`Get-CimClass -Namespace root\WMI | ? CimClassName -match 'LENOVO'`), the Vantage add-ins in
`C:\ProgramData\Lenovo\Vantage\Addins`, and whether
`C:\ProgramData\Lenovo\SmartColorAddin\AddinData\icc\ColorCalibration\` exists. Optional deeper
look: REA (https://github.com/morluto/rea), `rea inspect-managed-members <addin>.dll --detail complete --json`.

## Phase 1: compare with the known models, then STOP

From the DSDT and outputs, fill this table for my laptop next to the G4 IRH and G6 ADR values
(take those from the code and `docs/details.md`):

| Item | Where to look |
|---|---|
| VPC device path, `_HID "VPC2004"` | DSDT `Device (VPC0)` |
| Methods present: GBMD, SBMC, HALS, SALS, DYTC, KBLC, VPCR, VPCW | inside VPC0 |
| DYTC version | `tbctl raw DYTC 0` (bits 28–31) |
| EC device path | `Device (EC0)` scope (G4 `\_SB.PC00.LPCB`, G6 `\_SB.PCI0.LPC0`) |
| EC sensor fields and their region | `OperationRegion`/`Field` with CPUT, GPUT, FANS, FA2S, B1DC; region address |
| Fn+Q path | `_Q44` (or the query that notifies VPC0): does it set `WEID`? is `\_SB.WM00` defined? |
| Other hotkeys | `_Qxx` methods that `Notify (VPC0, …)` or touch WMIU |
| Keyboard device path and mic-mute scancode | `PNP0303` device (G4 `PS2K`, G6 `KBC0`); `tbctl keys` / VoodooPS2 log |
| Lenovo WMI devices | WMIU (`_UID "LSK20"`, WMSK), GZFD (`"GMZN"`) |
| HDA codec subsystem | ioreg `IOHDACodecFunctionSubsystemID` |
| CPU vendor | sysctl |
| Panel ID and X-Rite calibration | ioreg Display IDs; `tbctl color`; Windows color folder |

Then **stop and report**: the table, what already works on my laptop without changes, what
needs code, what can't be supported, and your plan. Wait for my go-ahead before writing code.

## Phase 2: minimal changes

Typical changes, only where Phase 1 showed a difference:

1. **Detection:** add a case to `ThinkBookModel` with a rule from unique hardware facts (codec
   ID first; else CPU vendor + EC path), plus tests in `MachineTests.swift`. The existing models'
   tests must still pass unchanged.
2. **Sensors:** if the EC fields have other names, add only those exact names (read with
   `validateObject` + `evaluateInteger`, never write), mapped to the same offsets.
3. **Mic-mute key:** if the keyboard ACPI path differs, add a generator next to
   `acpi/make-ssdt-*-micmute.py` and set `micMuteSSDT` for my model.
4. **Hotkeys:** if Fn+Q doesn't arrive as WEID 0xF4, use the VPC event bits (`FnQKey`,
   `tbctl fnq-bit`); measure the bit with `tbctl keys` and hard-code it for my model.
5. **Drivers page:** a read-only status view for my model, like `G6Status.swift`. Don't reuse the
   G4 speaker/microphone installers on other hardware.
6. **Kext allow-list:** only if my firmware needs a different argument, with DSDT evidence and
   tests.
7. Every new user-facing string: add the Chinese translation to
   `app/Resources/zh-Hans.lproj/Localizable.strings`.

Keep the change focused on my model. No unrelated refactors, no updater or EFI changes.

## Phase 3: build and test

Run (or give me) the commands from `AGENTS.md → Build and test`; all must pass. Then give me a
hardware test checklist for my laptop: install the kext from a **USB EFI first**, reboot, and
check `tbctl status`, power modes (Battery Saving / Intelligent Cooling / Extreme
Performance), conservation mode, Fn lock, keyboard light, temperatures and fans, Fn+Q, F1/F4 and
their lights, speaker tuning and color calibration if applicable. Record what passed, what
failed and what wasn't tested.

## Phase 4: pull request

Fill in `docs/porting/hardware-report.md` with my results (redacted) and open a PR against
`main` titled `Add <model> (<machine type>) support`. In the PR: the Phase 1 table, the
changes, the test results, and anything untested. Add my laptop to the "Maintainers" table in
both READMEs if I agree to maintain it.

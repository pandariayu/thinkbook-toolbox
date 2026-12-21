# Hardware report: <model> (<machine type>)

Fill this in for a new-model PR or a "new model" issue. Redact serial numbers, MLB/ROM/UUID,
user names and Wi-Fi names before posting.

## Machine

| | |
|---|---|
| Model / machine type | e.g. ThinkBook 14+ G6 IMH / 21LD |
| CPU | `sysctl -n machdep.cpu.brand_string` |
| GPU(s) | |
| BIOS version | |
| macOS version | |
| OpenCore version | |
| ThinkBook Toolbox / ThinkBookVPC version | |

## ACPI facts (from the DSDT)

| Item | Value | DSDT evidence (method/field, short snippet) |
|---|---|---|
| VPC device path (`VPC2004`) | | |
| VPC methods present (GBMD, SBMC, HALS, SALS, DYTC, KBLC, VPCR, VPCW) | | |
| DYTC version (`tbctl raw DYTC 0`) | | |
| EC device path | | |
| EC sensor fields (CPUT, GPUT, FANS, FA2S, …) and region address | | |
| Fn+Q query (`_Q44`?) sets WEID? `\_SB.WM00` exists? | | |
| Keyboard device path (PNP0303) | | |
| WMIU (`LSK20`) / GZFD (`GMZN`) present | | |
| HDA codec subsystem ID | | |
| Panel ID / X-Rite calibration file | | |

## Test results

Mark each: ✅ works, ❌ doesn't, ➖ not applicable, ❔ not tested.

| Feature | Result | Notes / output |
|---|---|---|
| Kext loads (`kmutil showloaded`, version) | | |
| `tbctl status` model detection | | |
| Power modes (3) | | |
| Conservation mode / rapid charge | | |
| Fn lock | | |
| Keyboard backlight levels | | |
| Always-on USB | | |
| Temperatures and fans (`ECSource`) | | |
| Fn+Q (`tbctl keys` output) | | |
| F1 speaker mute + light | | |
| F4 mic mute + light (SSDT used) | | |
| Speaker tuning | | |
| Factory color calibration | | |
| Drivers page | | |
| Sleep / wake with the kext | | |

## Logs (redacted)

```text
tbctl status
tbctl drivers
ioreg -c local_thinkbook_VPC -r -l | grep -E 'ECSource|EC.*Field|VPC|LastVPC'
tbctl keys   (Fn+Q, F1, F4, brightness)
```

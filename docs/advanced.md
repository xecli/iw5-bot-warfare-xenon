# Bot Warfare 2.4.1-XenonSE: advanced settings

Settings most hosts never need. The other dvars are in the [README](../README.md#dvars).

## `bots_port_opt` bits

With `bots_port_perf` 1 or more, each bit of `bots_port_opt` turns one performance change on. The default, 223, is
every bit below.

| Bit | Change |
|---|---|
| 1 | target search over the players CodXe IW5 finds in view (`botcandidates`) |
| 2 | the look done by CodXe IW5 (`botlookat`) |
| 4 | vest box list twice a second |
| 8 | Bot Warfare's own menu text four times a second |
| 16 | team and class polls twice a second |
| 64 | bone tests by CodXe IW5 (`botcansee`) |
| 128 | movement, aim and last stand threads as one |

Bits 1, 2 and 64 fall back to the script on a plugin without the native bot helpers, which are described in the
[CodXe IW5 documentation](https://github.com/xecli/codxe/blob/iw5-v0.1.0-beta.1/docs/iw5.md#gsc-player-methods).

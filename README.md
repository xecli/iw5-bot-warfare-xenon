# Bot Warfare 2.4.1-XenonSE (Xbox 360, Modern Warfare 3 TU24, CodXe)

Computer-controlled players (bots) for Modern Warfare 3 multiplayer on the Xbox 360, run by CodXe. Bots join, pick
classes, move along waypoints, fight, play the objectives and use killstreaks in private matches, System Link and
split screen. The host adds and tunes them from an in-game menu.

## Credits

1. **Bot Warfare** by **INeedGames / INeedBots**: https://github.com/ineedbots/iw5_bot_warfare. All credit for the
   bot scripts goes to them and to the people their README names: the Plutonium team, the CoD4x team, tinkie101,
   the PeZBot team, apdonato, Ability, Salvation, Xensik (gsc-tool), and the waypoint creators FragsAreUs, Aesirix,
   EpikIzCool, doa3, ghostwulf, LeRutY and GaryTheNoTrashCougar.
2. **The first Xbox 360 port, 2.4.1-xenon**, by **Michael Oliver (codxenon)**:
   https://github.com/codxenon/iw5-bot-warfare-xenon. It moved Bot Warfare onto CodXe (the CodXe adapter, console
   menu controls, native blur, bot names from a file, configurable awareness, bots kept between games). This
   repository is a fork of it.
3. **2.4.1-XenonSE changes** by **XeCLI**:
   - a new host menu: two pages, four colour themes, presets, fill lobby up to 6v6 and 9v9, humans vs bots,
     rebalance, freeze, kick a chosen bot, names and clan tags on or off, save as default, readable feed colours;
   - bots that look like real players: 300 gamertag-style names, clan tags, and ranks, prestige, titles and emblems
     spread like a real lobby's;
   - fixes for current CodXe: start-up from one entry script instead of a replaced stock script, Bot Warfare's
     scripts in `mod.ff`, no vector constants in the compiled script;
   - less script work per bot and server frame, with CodXe's native bot helpers where the build has them;
   - a feed line when a map has no waypoints.

The original Bot Warfare README, as it is in 2.4.1-xenon, is kept as [README.bot-warfare.md](README.bot-warfare.md)
(the full list of `bots_*` dvars and the waypoint editor).

License: Bot Warfare has no license file; its README says "Feel free to use code, host on other sites, host on
servers, mod it and merge mods with it, just give credit where credit is due". The same applies here.

## Install

1. [CodXe](https://github.com/xecli/codxe) IW5 v0.1.0-beta.1 or later (Modern Warfare 3, TU24) on the console, with
   its `newscripts`, `gsc`, `bots`, `usermaps` and `overrides` modules on (the default).
2. Make the folder `Hdd:\Games\Modern Warfare 3\_codxe\games\iw5\mods\bot_warfare\` and copy into it:
   - `xenonse/package/mod.ff`;
   - the `scriptdata` folder of this repository (`botnames.txt`, `clantags.txt`, `waypoints\*_wp.csv`).

   `sh xenonse/build.sh ...` also puts the whole folder together in `xenonse/out/mods/bot_warfare/`.
3. `_codxe\games\iw5\codxe.json`: `{"active_mod": "bot_warfare"}`. With another mod:
   `{"base_mods": ["bot_warfare"], "active_mod": "<other mod>"}`.
4. The `_codxe\mods\bot_warfare` folder of 2.4.1-xenon is not read any more.

A match starts without bots; the host adds them from the menu.

## Controls

Host only, in a match:

| Button | Action |
|---|---|
| D-pad down | open the menu; on `More settings`: back to the first page; on the first page: close |
| LT / RT | previous / next row (the list wraps round) |
| D-pad left / right | previous / next value of the row (wrapping; On/Off rows switch either way); only while the menu is open |
| A | choose: run the row, or step its value to the next one (as d-pad right); on `Add bots` add the N bots shown |

D-pad up is not used. The bottom line of the panel shows these buttons. Rows that d-pad left/right change show
their value as `< value >` (`Kick a bot` too: `< name >`, or `None` with no bots). While the menu is open weapon
switching is off, so d-pad right does not pull out a killstreak and d-pad left does not change the weapon. While the menu is open the player stands still on the ground
(as with Bot Warfare's menu; in the air he is not held). The buttons keep their game function otherwise (d-pad down
also uses its action slot: on the console the game's own killstreak code shuffles the killstreak selection down on
it, as with Bot Warfare's own menu). The rows (2.4.1-XenonSE, see Changes):

| Page | Row | D-pad left / right; A does |
|---|---|---|
| Bot Warfare | `Add bots < N >` | left/right: N from 1 to 17; A: adds N bots (what fits; `Lobby full (n/max)` when none fits) |
| | `Kick a bot < name >` | left/right: the previous / next bot; A: the next bot |
| | `Confirm kick` | kicks the bot shown |
| | `Remove all bots` | kicks every bot; turns `Fill lobby` off |
| | `Preset` | Casual, Normal, Sweaty |
| | `Difficulty` | Mixed, Easy, Normal, Hard, Expert |
| | `Fill lobby` | Off, 4, 6, 8, 6v6, 9v9 |
| | `Humans vs bots` | On / Off (team modes) |
| | `Rebalance teams now` | moves bots until the teams are even (team modes) |
| | `More settings` | second page |
| More settings | `Bot team` | Auto, Allies, Axis (greyed with 6v6, 9v9 or humans vs bots) |
| | `Killstreaks`, `Objectives`, `Camping`, `Grenades`, `Good classes only` | On / Off |
| | `Reaction speed` | Fastest, Fast, Normal, Slow, Slowest |
| | `Freeze bots` | On / Off |
| | `Names and clan tags` | On / Off (for bots that join afterwards) |
| | `Theme` | Dark, CodXe, Blue, Contrast |
| | `Save as default` | writes `scriptdata\bw_defaults.txt` |

On the value rows (`Preset` to `Theme`) d-pad right and A give the next value in the order shown, d-pad left the
one before. D-pad down goes back from `More settings`. The `rx_menu` port of the
[IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection) uses d-pad up and left, X and B, but
only while its own menu is open, and Bot Warfare uses d-pad left/right only while its menu is open, so the two
do not clash.


## Dvars

The port's own (Bot Warfare's are listed in [README.bot-warfare.md](README.bot-warfare.md)):

| Dvar | Default | Meaning |
|---|---|---|
| `bots_port_menu` | 1 | 1 the XenonSE menu, 0 Bot Warfare's own (read at map start) |
| `bots_menu_theme` | 0 | 0 Dark, 1 CodXe, 2 Blue, 3 Contrast |
| `bots_port_addn` | 1 | the number `Add bots` adds (1-17) |
| `bots_port_fill` | 0 | Fill lobby: 0 Off, 1 4, 2 6, 3 8, 4 6v6, 5 9v9 (the menu applies it to Bot Warfare's `bots_manage_fill`, `bots_manage_fill_mode`, `bots_manage_fill_kick`, `bots_team` and `bots_team_force`) |
| `bots_port_hvb` | 0 | 1 humans vs bots |
| `bots_port_freeze` | 0 | 1 bots held still |
| `bots_port_names` | 1 | 1 names from `botnames.txt` and clan tags; 0 plain names, no tags |
| `bots_port_identity` | 1 | 1 ranks, prestige, titles and emblems spread like a real lobby's; 0 Bot Warfare's |
| `bots_port_perf` | 2 | 0 Bot Warfare as shipped; 1 the target thread spread over the server frames; 2 and the cheap checks first; 3 test level (`bots_port_perf_mask`). Read at map start |
| `bots_port_opt` | 223 | with `bots_port_perf` 1 or more, one bit each: 1 target search over the players CodXe finds in view, 2 the look done by CodXe, 4 vest box list twice a second, 8 Bot Warfare's own menu text four times a second, 16 team and class polls twice a second, 64 bone tests by CodXe, 128 movement, aim and last stand threads as one. Bits 1, 2 and 64 fall back to the script on a CodXe without the native bot helpers |
| `bots_loadout_prestige` | -2 | random prestige for the weapons pick (Bot Warfare's default gives every bot the first player's) |

## Fixes

Compared with Bot Warfare 2.4.1 and the first Xbox port 2.4.1-xenon:

- **Start-up broke on current CodXe.** The old port replaced the stock callback script with a larger one, which
  CodXe now refuses, and used loose script files CodXe no longer loads. Now `scripts/bot_warfare` in `mod.ff` is a
  new script CodXe starts at every map start, and Bot Warfare's scripts are script files in the same `mod.ff`.
- **The server stopped for good at the first bot join** (an early build of this port). Vector constants such as
  `( 0, 0, 50 )` compiled by gsc-tool 1.4.10 (`-s xb2`) have a zero byte before their numbers, which the game takes
  for a heap value and frees. The entry script makes vectors from variables, and the build fails on any vector
  constant (`tools/check_vectors.py`, `tools/fix_vectors.py --check`).
- **Every bot named `bota` ... `botq`, the same order every launch.** 300 gamertag-style names, starting at a random
  place each launch.
- **Bots showed the rank of an empty profile on the scoreboard; every bot had the first player's prestige; ranks,
  titles and emblems nobody of that rank could have.** Rank, prestige (0 to 10), title and emblem are set per bot at
  the end of its connect frame, spread like a real lobby's and allowed for its rank.
- **No clan tags.** CodXe gives about 3 bots in 4 a tag from `clantags.txt`.
- **`Add 5 bots` in a full lobby said `Adding 5 bots` and nothing happened.** The add rows count the free slots and
  say `Lobby full (18/18)` or add what fits.
- **Menu feed lines hard to read on a TV.** Green for done, yellow for refused or warnings.
- **Bot Warfare's PC menu was hard to read and use on a TV** (40 entries in three lists, a blinking cursor). The new
  menu has plain wording, two pages and themes; it sends a row's text only when it changes, so it costs little
  script time.
- **Script time:** the vest box list ran every server frame for the whole match, the open menu rebuilt all its texts
  every frame, the team and class polls ran every frame for every bot, the target search traced to every player,
  and bots that spawned together all traced in the same frame. Each is throttled, spread or done by CodXe (see
  `bots_port_perf` and `bots_port_opt`); the bots' decisions stay Bot Warfare's.
- **No sign on the console when a map has no waypoints.** A yellow feed line, three times.

## Known limits

- Up to 18 players, bots included.
- Maps with waypoints: the disc and DLC maps and a few others (`scriptdata/waypoints`). On any other map bots fight what they see but
  do not navigate; the feed says so.
- Bot Warfare's scripts are the compiled scripts of 2.4.1-xenon, unchanged (`xenonse/xenon-bin`). The sources under
  `maps/mp/bots` use the PC names of stock functions and do not compile to the same scripts for the Xbox 360.
- The waypoint editor is in the package (off unless `bots_main_debug` is set); its keys are PC keys.
- `Humans vs bots` moves players who are on the wrong team; a team change in the middle of a life kills, as the
  stock team menu does.
- Split screen: the menu was laid out for one full screen.

## Build

```
sh xenonse/build.sh <gsc-tool.exe> <OpenAssetTools bin folder>
```

gsc-tool 1.4.10 (https://github.com/xensik/gsc-tool) and an OpenAssetTools build with IW5 Xbox 360 support
(`Linker.exe`, `Unlinker.exe`). The script compiles `scripts/bot_warfare.gsc`, checks it, links it with
`xenonse/xenon-bin` into `xenonse/package/mod.ff` and puts the console folder together in `xenonse/out/`.

## Repository layout

| Path | What it is |
|---|---|
| `scripts/bot_warfare.gsc` | the entry script: start-up, CodXe adapter, menu, names and ranks, performance changes |
| `maps/mp/bots/` | Bot Warfare's sources, unchanged |
| `scriptdata/` | bot names, clan tags, waypoints |
| `xenonse/build.sh`, `xenonse/tools/` | the build and its checks; `make_clantags.py` writes `clantags.txt` |
| `xenonse/xenon-bin/` | Bot Warfare's compiled scripts of 2.4.1-xenon, with SHA-256 sums |
| `xenonse/zone_source/mod.zone` | the zone that becomes `mod.ff` |
| `xenonse/package/mod.ff` | the built mod |
| `README.bot-warfare.md` | Bot Warfare's README as in 2.4.1-xenon |

The start-up scripts of 2.4.1-xenon (`maps/mp/gametypes/_callbacksetup.gsc` and the four `scripts/mp/bots*.gsc`)
are folded into `scripts/bot_warfare.gsc`; they are in the history of this repository and of 2.4.1-xenon.

## Changelog

- **2.4.1-XenonSE**: the new host menu (two pages, themes, presets, fill lobby with 6v6 and 9v9, humans vs bots,
  rebalance, freeze, kick a chosen bot, names and clan tags on or off, save as default, `Lobby full` instead of a
  false "Adding" line, coloured feed lines); 300 gamertag-style names and clan tags; ranks, prestige, titles and
  emblems like real players'; start-up from one CodXe entry script with Bot Warfare's scripts in `mod.ff`; no
  vector constants; less script work per bot with CodXe's native bot helpers; feed line for maps without waypoints;
  d-pad left/right change values, `Add bots` picks 1 to 17 in one row, no killstreak from d-pad right while the
  menu is open; `Kick a bot` shows `< name >` like the other value rows.
- **2.4.1-xenon** (Michael Oliver): the first Xbox 360 port on CodXe.

<!-- header: docs/images/header.png (888x350, owner) -->
<!-- <p align="center"><img src="docs/images/header.png" alt="Bot Warfare 2.4.1-XenonSE header" width="888"></p> -->

<h1 align="center">Bot Warfare 2.4.1-XenonSE for MW3 Xbox 360</h1>

<p align="center">
  Bots for Modern Warfare 3 multiplayer on the Xbox 360, with a host menu built for a TV and a controller.
</p>

<p align="center">
  <a href="https://github.com/xecli/iw5-bot-warfare-xenon/releases"><img src="https://img.shields.io/badge/release-2.4.1--XenonSE-orange" alt="Release 2.4.1-XenonSE"></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/platform-Xbox%20360%20%7C%20MW3%20TU24-107C10" alt="Platform: Xbox 360, MW3 TU24"></a>
  <a href="https://github.com/xecli/codxe"><img src="https://img.shields.io/badge/requires-CoD%20Xe%20IW5%20v0.1.0--beta.1-8A2BE2" alt="Requires CoD Xe IW5 v0.1.0-beta.1"></a>
  <a href="#licence"><img src="https://img.shields.io/badge/licence-free%20use%20with%20credit-lightgrey" alt="Licence: free use with credit"></a>
  <a href="https://www.patreon.com/c/XeCLI"><img src="https://img.shields.io/badge/Patreon-Support-F96854?logo=patreon&logoColor=white" alt="Support on Patreon"></a>
</p>

<p align="center">
  <a href="https://github.com/xecli/iw5-bot-warfare-xenon/releases"><b>Download</b></a> ·
  <a href="#documentation"><b>Documentation</b></a> ·
  <a href="#reporting-problems"><b>Report a problem</b></a> ·
  <a href="#support"><b>Support</b></a> ·
  <a href="#credits-and-upstream"><b>Credits</b></a>
  <br>
  <sub>Release: Bot Warfare 2.4.1-XenonSE for CodXe IW5 v0.1.0-beta.1 (Modern Warfare 3, Xbox 360, TU24)</sub>
</p>

Computer-controlled players (bots) for Call of Duty: Modern Warfare 3 multiplayer on the Xbox 360, run as a
[CodXe](https://github.com/xecli/codxe) mod. Bots join, pick classes, move along waypoints, fight, play the objectives
and use kill streaks in private matches, System Link and split screen. The host adds and tunes them from a new
in-game menu built for a TV and a controller. 2.4.1-XenonSE is based on Bot Warfare by INeedGames / INeedBots and the
first Xbox 360 port, 2.4.1-xenon, by Michael Oliver (codxenon). It is for players with a modded console running
CodXe IW5 who want to play against or alongside bots.

<table>
  <tr>
    <td align="center" width="33%"><a href="docs/images/menu.png"><img src="docs/images/menu.png" width="280" alt="Close-up of the Bot Warfare host menu: Add bots, Kick a bot, Preset, Difficulty, Fill lobby"></a><br><sub>The host menu, first page</sub></td>
    <td align="center" width="33%"><a href="docs/images/menu-in-match.jpg"><img src="docs/images/menu-in-match.jpg" width="280" alt="The Bot Warfare host menu open during a match"></a><br><sub>The menu in a match (d-pad down)</sub></td>
    <td align="center" width="33%"><a href="docs/images/scoreboard.jpg"><img src="docs/images/scoreboard.jpg" width="280" alt="Free-for-all scoreboard with 18 players, bots with clan tags, ranks and emblems"></a><br><sub>A full lobby: names, clan tags, ranks and emblems</sub></td>
  </tr>
</table>

> **Support the project** — 2.4.1-XenonSE is built and tested on real hardware by one developer. If it's useful to you, please consider supporting the work on [Patreon](https://www.patreon.com/c/XeCLI).

## Requirements

| | |
|---|---|
| Console | An Xbox 360 that runs unsigned code (RGH, JTAG or a development kit), or Xenia Canary |
| Game | Call of Duty: Modern Warfare 3 with **title update 24** (TU24) |
| Plugin | [CodXe IW5](https://github.com/xecli/codxe) v0.1.0-beta.1 or later, with its `newscripts`, `gsc`, `bots`, `usermaps` and `overrides` modules on (the default) |

## Download and install

1. Download `bot-warfare-2.4.1-XenonSE.zip` from the
   [Releases page](https://github.com/xecli/iw5-bot-warfare-xenon/releases).
2. Copy its `_codxe` folder onto `Hdd:\Games\Modern Warfare 3\` and let it merge. This makes
   `_codxe\games\iw5\mods\bot_warfare\` with `mod.ff` and `scriptdata\` (bot names, clan tags, waypoints).
3. In `_codxe\games\iw5\codxe.json` load it as a base mod, so it stays loaded under any other mod:
   `{"base_mods": ["bot_warfare"], "active_mod": ""}` (or `{"active_mod": "bot_warfare"}` on its own).
4. Start multiplayer again. In a match the host presses **d-pad down** for the bot menu.

A match starts without bots; the host adds them from the menu. The `_codxe\mods\bot_warfare` folder of 2.4.1-xenon is
not read any more. To install from this repository instead, copy `xenonse/package/mod.ff` and the `scriptdata` folder
into the same mod folder.

## Features

### Bots

Bot Warfare's bots with realistic names, clan tags, ranks and emblems, and waypoints for 42 maps.

<details>
<summary>Bot features</summary>

| Feature | Details |
|---|---|
| Bot Warfare's bots | Bots pick classes, follow waypoints, fight, play the objectives, use kill streaks, camp and throw grenades, as in Bot Warfare 2.4.1. [README.bot-warfare.md](README.bot-warfare.md) |
| Realistic names | 300 gamertag-style names from `scriptdata/botnames.txt`, starting at a random place each launch. [Fixes](#fixes) |
| Clan tags | About 3 bots in 4 get a clan tag from `scriptdata/clantags.txt`. [Fixes](#fixes) |
| Ranks and emblems | Rank, prestige (0 to 10), title and emblem per bot, spread like a real lobby's and allowed for its rank (`bots_port_identity`). [Dvars](#dvars) |
| Waypoints | 42 maps with waypoints: the disc and DLC maps and a few others (`scriptdata/waypoints`). On other maps bots fight what they see, and the feed says the map has no waypoints. [Known limits](#known-limits) |

</details>

### Host menu

Two controller-friendly pages: add and kick bots, presets, fill lobby up to 9v9, themes and save as default.

<details>
<summary>Menu features</summary>

| Feature | Details |
|---|---|
| Two pages | **Bot Warfare** (add, kick, presets, difficulty, fill lobby, teams) and **More settings** (bot team, behaviour, reaction speed, freeze, names, theme, save). [Menu rows](#menu-rows) |
| Controller-friendly | D-pad down opens, LT / RT move, d-pad left / right change values, A chooses; the buttons are shown at the bottom of the panel. [Controls](#controls) |
| Add bots | `Add bots < N >` adds 1 to 17 bots from one row, or says `Lobby full (n/max)`. [Menu rows](#menu-rows) |
| Presets | Casual (Easy, no camping, no grenades, slow reactions), Normal, Sweaty (Expert, camping, grenades, fast reactions). [Menu rows](#menu-rows) |
| Fill lobby | Off, 4, 6, 8, **6v6** and **9v9**; humans vs bots and rebalance teams for team modes. [Menu rows](#menu-rows) |
| Kick a chosen bot | Pick a bot by name and confirm, or remove all bots. [Menu rows](#menu-rows) |
| Themes | Dark, CodXe, Blue and Contrast (`bots_menu_theme`). [Dvars](#dvars) |
| Save as default | Writes the current settings to `scriptdata\bw_defaults.txt`, read at the first map of every launch. [Menu rows](#menu-rows) |
| Clear feedback | Green feed lines for done, yellow for refused or warnings. [Fixes](#fixes) |

</details>

### Performance

Less script work per bot and server frame: the vest box list, the menu texts and the team and class polls are
throttled, bots that spawn together no longer trace in the same frame, and the target search, look and bone tests use
CodXe's native bot helpers where the CodXe build has them. The bots' decisions stay Bot Warfare's. Each change has a
bit in `bots_port_opt`, and `bots_port_perf 0` runs Bot Warfare as shipped. [Dvars](#dvars), [Fixes](#fixes)

### Works with current CodXe

Bot Warfare starts from one entry script, `scripts/bot_warfare`, that CodXe runs at every map start, with Bot
Warfare's scripts in the same `mod.ff`; it runs as a base mod under game mode mods such as the
[IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection). [Fixes](#fixes)

## Controls

Host only, in a match:

| Button | Action |
|---|---|
| D-pad down | open the menu; on `More settings`: back to the first page; on the first page: close |
| LT / RT | previous / next row (the list wraps round) |
| D-pad left / right | previous / next value of the row (wrapping; On/Off rows switch either way); only while the menu is open |
| A | choose: run the row, or step its value to the next one (as d-pad right); on `Add bots` add the N bots shown |

D-pad up is not used. Rows that d-pad left/right change show their value as `< value >` (`Kick a bot` too: `< name >`,
or `None` with no bots). While the menu is open weapon switching is off, so d-pad right does not pull out a
killstreak and d-pad left does not change the weapon, and the player stands still on the ground (as with Bot
Warfare's menu; in the air he is not held). The buttons keep their game function otherwise (d-pad down also uses its
action slot: on the console the game's own killstreak code shuffles the killstreak selection down on it, as with Bot
Warfare's own menu).

The `rx_menu` port of the [IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection) uses
d-pad up and left, X and B, but only while its own menu is open, and Bot Warfare uses d-pad left/right only while its
menu is open, so the two do not clash.

### Menu rows

Ten rows on the **Bot Warfare** page and eleven on **More settings**.

<details>
<summary>All menu rows</summary>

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

</details>

On the value rows (`Preset` to `Theme`) d-pad right and A give the next value in the order shown, d-pad left the
one before. D-pad down goes back from `More settings`.

## Dvars

The port's own (Bot Warfare's are listed in [README.bot-warfare.md](README.bot-warfare.md)):

`bots_port_menu`, `bots_menu_theme`, `bots_port_fill`, `bots_port_names`, `bots_port_identity`, `bots_port_perf`,
`bots_port_opt` and more; the defaults give the menu, names, ranks and performance changes described above.

<details>
<summary>All XenonSE dvars</summary>

| Dvar | Default | Meaning |
|---|---|---|
| `bots_port_menu` | 1 | 1 the XenonSE menu, 0 Bot Warfare's own (read at map start) |
| `bots_menu_theme` | 0 | 0 Dark, 1 CodXe, 2 Blue, 3 Contrast |
| `bots_port_addn` | 1 | the number `Add bots` adds (1-17) |
| `bots_port_fill` | 0 | Fill lobby: 0 Off, 1 4, 2 6, 3 8, 4 6v6, 5 9v9 (the menu applies it to Bot Warfare's `bots_manage_fill`, `bots_manage_fill_mode`, `bots_manage_fill_kick`, `bots_team` and `bots_team_force`) |
| `bots_port_hvb` | 0 | 1 humans vs bots |
| `bots_port_freeze` | 0 | 1 bots held still |
| `bots_port_kick_rx`, `bots_port_kick_gap`, `bots_port_kick_pad`, `bots_port_kick_cw` | unset: 0, 12, 6, 6 | layout of `< name >` on `Kick a bot`, in 640 x 480 units, read when the menu opens: `>` ends `rx` right of where the values end, the name ends `gap` left of that, `<` ends `pad` before the name's estimated start (`cw` units a character) |
| `bots_port_names` | 1 | 1 names from `botnames.txt` and clan tags; 0 plain names, no tags |
| `bots_port_identity` | 1 | 1 ranks, prestige, titles and emblems spread like a real lobby's; 0 Bot Warfare's |
| `bots_port_perf` | 2 | 0 Bot Warfare as shipped; 1 the target thread spread over the server frames; 2 and the cheap checks first; 3 test level (`bots_port_perf_mask`). Read at map start |
| `bots_port_opt` | 223 | with `bots_port_perf` 1 or more, one bit each: 1 target search over the players CodXe finds in view, 2 the look done by CodXe, 4 vest box list twice a second, 8 Bot Warfare's own menu text four times a second, 16 team and class polls twice a second, 64 bone tests by CodXe, 128 movement, aim and last stand threads as one. Bits 1, 2 and 64 fall back to the script on a CodXe without the native bot helpers |
| `bots_loadout_prestige` | -2 | random prestige for the weapons pick (Bot Warfare's default gives every bot the first player's) |

</details>

## Fixes

Compared with Bot Warfare 2.4.1 and the first Xbox port 2.4.1-xenon: start-up on current CodXe, the server stop at
the first bot join, names, ranks and clan tags, the full-lobby message, readable menu and feed lines, script time,
and maps without waypoints.

<details>
<summary>All fixes (symptom, cause and fix)</summary>

- **Start-up broke on current CodXe.** The old port replaced the stock callback script with a larger one, which
  CodXe now refuses, and used loose script files CodXe no longer loads. Now `scripts/bot_warfare` in `mod.ff` is a
  new script CodXe starts at every map start, and Bot Warfare's scripts are script files in the same `mod.ff`.
- **The server stopped for good at the first bot join** (an early build of this port). Vector constants such as
  `( 0, 0, 50 )` compiled by gsc-tool 1.4.10 (`-s xb2`) have a zero byte before their numbers, which the game takes
  for a heap value and frees. The entry script makes vectors from variables, and the build fails on any vector
  constant (`xenonse/tools/check_vectors.py`, `xenonse/tools/fix_vectors.py --check`).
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

</details>

## Documentation

| Document | Contents |
|---|---|
| This README | Install, features, [controls](#controls), [menu rows](#menu-rows), [dvars](#dvars), [fixes](#fixes), [changelog](#changelog) |
| [README.bot-warfare.md](README.bot-warfare.md) | The original Bot Warfare README as in 2.4.1-xenon: the full list of `bots_*` dvars and the waypoint editor |
| [CodXe IW5 documentation](https://github.com/xecli/codxe/blob/iw5-v0.1.0-beta.1/docs/iw5.md) | Mod folders, base mods, bot functions and the material planner |

## Known limits

- Up to 18 players, bots included.
- Bots navigate only on maps with waypoints: the disc and DLC maps and a few others (`scriptdata/waypoints`). On any
  other map bots fight what they see but do not move around the map; the feed says so.
- Bots do not appear in the pre-game lobby. Bots added there join when the match starts again.
- A match holds at most 4704 materials. With Bot Warfare and the CodXe menu fonts loaded, the largest stock map
  (Resistance) needs about 4684, so other mods can add only about 20 materials on the largest maps. CodXe refuses a
  lobby start that would go over the limit.
- Bot Warfare's scripts are the compiled scripts of 2.4.1-xenon, unchanged (`xenonse/xenon-bin`). The sources under
  `maps/mp/bots` use the PC names of stock functions and do not compile to the same scripts for the Xbox 360.
- The waypoint editor is in the package (off unless `bots_main_debug` is set); its keys are PC keys.
- `Humans vs bots` moves players who are on the wrong team; a team change in the middle of a life kills, as the
  stock team menu does.
- Split screen: the menu is laid out for one full screen.

## Reporting problems

Open an issue on [xecli/iw5-bot-warfare-xenon](https://github.com/xecli/iw5-bot-warfare-xenon/issues) (not on the
original Bot Warfare repositories) with the version (2.4.1-XenonSE), the CodXe build string from the first line of
`_codxe\games\iw5\codxe.log`, your `codxe.json`, the map and mode, and `codxe.log`.

## Building from source

```
sh xenonse/build.sh <gsc-tool.exe> <OpenAssetTools bin folder>
```

gsc-tool 1.4.10 (https://github.com/xensik/gsc-tool) and
[OpenAssetTools IW5 Xbox 360](https://github.com/xecli/OpenAssetTools) (`Linker.exe`, `Unlinker.exe`). The script
compiles `scripts/bot_warfare.gsc`, checks it, links it with `xenonse/xenon-bin` into `xenonse/package/mod.ff` and puts
the console folder together in `xenonse/out/mods/bot_warfare/`.

### Repository layout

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

- **2.4.1-XenonSE**: the new host menu, realistic bot names, clan tags and ranks, start-up on current CodXe and less
  script work per bot.
- **2.4.1-xenon** (Michael Oliver): the first Xbox 360 port on CodXe.

<details>
<summary>Full changelog</summary>

- **2.4.1-XenonSE**: the new host menu (two pages, themes, presets, fill lobby with 6v6 and 9v9, humans vs bots,
  rebalance, freeze, kick a chosen bot, names and clan tags on or off, save as default, `Lobby full` instead of a
  false "Adding" line, coloured feed lines); 300 gamertag-style names and clan tags; ranks, prestige, titles and
  emblems like real players'; start-up from one CodXe entry script with Bot Warfare's scripts in `mod.ff`; no
  vector constants; less script work per bot with CodXe's native bot helpers; feed line for maps without waypoints;
  d-pad left/right change values, `Add bots` picks 1 to 17 in one row, no killstreak from d-pad right while the
  menu is open; `Kick a bot` shows `< name >` like the other value rows.
- **2.4.1-xenon** (Michael Oliver): the first Xbox 360 port on CodXe.

</details>

## Support

2.4.1-XenonSE is free. If you would like to support its further development and testing on real consoles, you can do so on [Patreon](https://www.patreon.com/c/XeCLI). Bug reports help too: see [Reporting problems](#reporting-problems).

## Credits and upstream

This repository is a fork of [codxenon/iw5-bot-warfare-xenon](https://github.com/codxenon/iw5-bot-warfare-xenon), the
first Xbox 360 port, which is itself based on [ineedbots/iw5_bot_warfare](https://github.com/ineedbots/iw5_bot_warfare).
Upstream provides the bots themselves and the CodXe adapter of 2.4.1-xenon; this fork adds the changes listed above.

1. **Bot Warfare** by **INeedGames / INeedBots**: https://github.com/ineedbots/iw5_bot_warfare. All credit for the
   bot scripts goes to them and to the people their README names: the Plutonium team, the CoD4x team, tinkie101,
   the PeZBot team, apdonato, Ability, Salvation, Xensik (gsc-tool), and the waypoint creators FragsAreUs, Aesirix,
   EpikIzCool, doa3, ghostwulf, LeRutY and GaryTheNoTrashCougar.
2. **The first Xbox 360 port, 2.4.1-xenon**, by **Michael Oliver (codxenon)**:
   https://github.com/codxenon/iw5-bot-warfare-xenon. It moved Bot Warfare onto CodXe (the CodXe adapter, console
   menu controls, native blur, bot names from a file, configurable awareness, bots kept between games).
3. **2.4.1-XenonSE** by XeCLI.

The original Bot Warfare README, as it is in 2.4.1-xenon, is kept as [README.bot-warfare.md](README.bot-warfare.md).

## Licence

Bot Warfare has no licence file; its README says "Feel free to use code, host on other sites, host on servers, mod it
and merge mods with it, just give credit where credit is due". The same applies here.

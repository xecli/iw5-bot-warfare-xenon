# Advanced settings

Settings most hosts never need, the files the mod reads, and how to build it. The menu is described in
[menu.md](menu.md).

## Dvars

These are the port's own dvars. Bot Warfare's own `bots_*` dvars are listed in
[README.bot-warfare.md](../README.bot-warfare.md). Most have a menu row; a script or `Save as default` can set them
too.

- `bots_port_menu` (default 1): 1 the XenonSE menu, 0 Bot Warfare's own. Read at map start.
- `bots_menu_theme` (default 0): 0 Dark, 1 CodXe, 2 Blue, 3 Contrast.
- `bots_port_addn` (default 1): the number `Add bots` adds, 1 to 17.
- `bots_port_fill` (default 0): Fill lobby: 0 Off, 1 for 4, 2 for 6, 3 for 8, 4 for 6v6, 5 for 9v9.
- `bots_port_hvb` (default 0): 1 humans vs bots.
- `bots_port_freeze` (default 0): 1 holds bots still.
- `bots_port_carry` (default 0): 1 carries bots added with `Add bots` over to the next match.
- `bots_port_names` (default 1): 1 names from `botnames.txt` and clan tags; 0 plain names.
- `bots_port_identity` (default 1): 1 ranks, prestige, titles and emblems like a real lobby's; 0 Bot Warfare's.
- `bots_loadout_prestige` (default -2): random prestige for the weapons a bot may pick.
- `bots_port_perf` (default 2): the performance changes. 0 is Bot Warfare as shipped; 1 spreads the target search
  over server frames; 2 also runs the cheap checks first. Read at map start.
- `bots_port_opt` (default 223): which performance changes are on, one bit each ([below](#bots_port_opt-bits)).

## `bots_port_opt` bits

With `bots_port_perf` at 1 or more, each bit of `bots_port_opt` turns one performance change on. Add the numbers of
the ones you want; the default, 223, is all of them. The bots' decisions stay Bot Warfare's either way.

- 1: the target search looks only at the players CodXe IW5 finds in the bot's view.
- 2: CodXe IW5 turns the bot's view toward its target.
- 4: the vest box list is checked twice a second.
- 8: Bot Warfare's own menu text is sent four times a second.
- 16: team and class are polled twice a second.
- 64: CodXe IW5 does the line-of-sight tests.
- 128: the movement, aim and last stand threads run as one.

Bits 1, 2 and 64 use the bot functions of CodXe IW5
([Bot control](https://github.com/xecli/codxe/blob/iw5/docs/iw5.md#bot-control)) and fall back to the script on a
plugin without them.

## Files in `scriptdata`

The mod folder is `_codxe\games\iw5\mods\bot_warfare\`:

```text
bot_warfare\
    mod.ff                       the scripts
    scriptdata\
        botnames.txt             bot names, one per line
        clantags.txt             clan tags, one per line
        bw_defaults.txt          written by Save as default
        waypoints\mp_dome_wp.csv one file per map
```

- Edit `botnames.txt` and `clantags.txt` to use your own names. Bots start at a random place in the name list each
  launch. Clan tags have at most 4 characters, and the `# percent 75` line sets how many bots in a hundred get one.
- A map has waypoints when `waypoints\<map>_wp.csv` exists. The package has them for 42 maps. Another mod can bring
  waypoints for more maps from its own `scriptdata\waypoints\` folder: the Starter Pack's `cx_waypoints` does this
  for its test room, mp_testroom.
- The waypoint editor of Bot Warfare is in the package, off unless `bots_main_debug` is set. Its keys are PC keys.

## How it loads

Bot Warfare starts from one entry script, `scripts/bot_warfare`, which CodXe IW5 runs at every map start; Bot
Warfare's own scripts are in the same `mod.ff`. It needs the CodXe IW5 modules `usermaps`, `overrides`, `newscripts`,
`gsc` and `bots`, which are all on unless you turned them off.

It takes one of the four base mod slots, and its entry script is one of the 64 new scripts that all loaded mods
share.

## Building from source

```
sh xenonse/build.sh <gsc-tool.exe> <OpenAssetTools bin folder>
```

You need [gsc-tool 1.4.10](https://github.com/xensik/gsc-tool) and
[OpenAssetTools IW5 Xbox 360](https://github.com/xecli/OpenAssetTools) (`Linker.exe`, `Unlinker.exe`). The script
compiles `scripts/bot_warfare.gsc`, checks it, links it with the compiled Bot Warfare scripts into
`xenonse/package/mod.ff` and puts the console folder together in `xenonse/out/mods/bot_warfare/`.

To install from the repository without building, copy `xenonse/package/mod.ff` and the `scriptdata` folder into the
mod folder.

### Repository layout

- `scripts/bot_warfare.gsc`: the entry script: start-up, the CodXe IW5 adapter, the menu, names and ranks, and the
  performance changes.
- `maps/mp/bots/`: Bot Warfare's sources, unchanged.
- `scriptdata/`: bot names, clan tags and waypoints.
- `xenonse/build.sh`, `xenonse/tools/`: the build and its checks.
- `xenonse/xenon-bin/`: the compiled Bot Warfare scripts of the 2.4.1-xenon port, used as they are. The sources
  under `maps/mp/bots` use the PC names of stock functions and do not compile to the same scripts for the Xbox 360.
- `xenonse/zone_source/mod.zone`: the zone that becomes `xenonse/package/mod.ff`.

The start-up scripts of the 2.4.1-xenon port (`maps/mp/gametypes/_callbacksetup.gsc` and the four
`scripts/mp/bots*.gsc`) are folded into `scripts/bot_warfare.gsc`; they are in the history of this repository.

> [!WARNING]
> The build fails on any vector constant such as `( 0, 0, 50 )` in the entry script. gsc-tool 1.4.10 compiles them in
> a way that can stop the server at the first bot join, so the script makes its vectors from variables.

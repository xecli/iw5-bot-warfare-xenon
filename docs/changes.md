# Changes

## 2.4.1-XenonSE

New in this version, compared with Bot Warfare 2.4.1 and the first Xbox 360 port:

- **A host menu for a TV and a controller.** Two pages with plain wording in place of 40 entries in three lists:
  add 1 to 17 bots from one row, kick a bot by name, presets, fill lobby with 6v6 and 9v9, humans vs bots, rebalance,
  freeze, four colour themes and saved defaults ([the menu](menu.md)).
- **Bots that look like players.** 300 gamertag-style names starting at a random place each launch, clan tags, and a
  rank, prestige, title and emblem per bot that fit together.
- **Runs as a base mod** on CodXe IW5, from one entry script, so it stays loaded under other mods.
- **Less work per bot.** A console hosting 17 bots runs at 60 fps on average. The bots' decisions stay Bot Warfare's
  ([the switches](advanced.md#bots_port_opt-bits)).

### Fixes

Each entry gives what you saw, why, and what changed.

- **The server stopped for good at the first bot join.** gsc-tool 1.4.10 compiles vector constants such as
  `( 0, 0, 50 )` in a way the game frees by mistake. The entry script now makes vectors from variables, and the build
  fails on any vector constant.
- **The mod did not start on CodXe IW5.** The older port started from a copy of the stock callback script and loose
  script files. Now `scripts/bot_warfare` in `mod.ff` is a new script that CodXe IW5 starts at every map start, with
  Bot Warfare's scripts in the same `mod.ff`.
- **Bots came back in the next match.** Bot Warfare keeps the bot count for the next map, which suits a server's map
  rotation but not a console lobby. The count is now cleared at every map start unless `bots_port_carry` is 1. Fill
  lobby still keeps its size.
- **Every bot was named `bota` to `botq`, in the same order every launch.** Names now come from a list of 300 and
  start at a random place.
- **Bots showed the rank of an empty profile, and all had the first player's prestige.** Rank, prestige, title and
  emblem are now set per bot, and each bot's title and emblem are ones its rank allows.
- **No clan tags.** About three bots in four now get one from `clantags.txt`.
- **Adding bots to a full lobby said "Adding 5 bots" and nothing happened.** The row now counts the free slots and
  says `Lobby full (18/18)`, or adds what fits.
- **`Confirm kick` seemed to do nothing.** With Fill lobby on, a new bot joins about a second after a kick, so the
  count did not drop. `Confirm kick` now checks that the bot has left, kicks it again if not, and says
  `Could not kick <name>` if it is still there. The feed says when Fill lobby brings a new bot in.
- **`Kick a bot` showed `None` with bots in the match.** The row now shows `< name >` like the other value rows.
- **Menu rows went blank in the Contrast theme** after a change of page. The row that had been selected kept the
  selected text colour, which is black in that theme. Every row is now painted again when the page changes.
- **Menu and feed lines were hard to read on a TV.** The new menu has themes, and feed lines are green for done and
  yellow for refused.
- **No sign when a map has no waypoints.** A yellow feed line now says so.
- **Bots cost too much script time.** The vest box list ran every server frame, the open menu rebuilt all its texts
  every frame, team and class were polled every frame for every bot, the target search traced to every player, and
  bots that spawned together all traced in the same frame. Each of these is now done less often, spread over frames,
  or done by CodXe IW5.

## 2.4.1-xenon

By Michael Oliver: the first Xbox 360 port, on CoD Xe.
[codxenon/iw5-bot-warfare-xenon](https://github.com/codxenon/iw5-bot-warfare-xenon)

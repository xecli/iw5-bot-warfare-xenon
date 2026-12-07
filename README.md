<p align="center"><img src="docs/images/header.png" width="888" alt="Bot Warfare SE 2.4.1-XenonSE: Xbox 360 port of Bot Warfare for MW3"></p>

<p align="center">
  <a href="https://github.com/xecli/iw5-bot-warfare-xenon/releases"><img src="https://img.shields.io/badge/release-2.4.1--XenonSE-blue" alt="Release 2.4.1-XenonSE"></a>
  <a href="#what-you-need"><img src="https://img.shields.io/badge/platform-Xbox%20360%20%7C%20MW3%20TU24-107C10" alt="Platform: Xbox 360, MW3 TU24"></a>
  <a href="#licence"><img src="https://img.shields.io/badge/licence-free%20use%20with%20credit-blue" alt="Licence: free use with credit"></a>
</p>

<p align="center">
  <a href="https://discord.gg/7fyndzCjkk"><img src="docs/images/button-discord.svg" width="250" height="40" alt="Join us on Discord"></a>
  <a href="https://www.patreon.com/c/XeCLI"><img src="docs/images/button-patreon.svg" width="250" height="40" alt="Support us on Patreon"></a>
  <a href="https://x.com/saveeditors"><img src="docs/images/button-x.svg" width="250" height="40" alt="Follow us on X: @saveeditors"></a>
</p>

<h1 align="center">Bot Warfare SE for MW3 Xbox 360</h1>

<p align="center">
  Bots for Modern Warfare 3 multiplayer on the Xbox 360, with a host menu built for a TV and a controller.
</p>

<p align="center">
  <a href="https://github.com/xecli/iw5-bot-warfare-xenon/releases"><b>Download</b></a> ·
  <a href="#where-to-go-next"><b>Documentation</b></a> ·
  <a href="#get-help"><b>Get help</b></a> ·
  <a href="#support"><b>Support</b></a> ·
  <a href="#credits-and-upstream"><b>Credits</b></a>
  <br>
  <sub>Release: Bot Warfare SE 2.4.1-XenonSE for CodXe IW5 v1.0.0 (Modern Warfare 3, Xbox 360, TU24)</sub>
</p>

Computer-controlled players for Call of Duty: Modern Warfare 3 multiplayer on the Xbox 360. Bots join your match,
pick classes, move around the map, fight, play the objectives and use kill streaks. The host adds and tunes them from
an in-game menu made for a TV and a controller.

Bot Warfare SE is the Xbox 360 port of [Bot Warfare](https://github.com/ineedbots/iw5_bot_warfare) by INeedGames /
INeedBots, building on the first Xbox 360 port, 2.4.1-xenon, by Michael Oliver. The SE, from its version 2.4.1-XenonSE,
tells it apart from the original Bot Warfare and from that first port. It runs as a mod for
[CodXe IW5](https://github.com/xecli/codxe/tree/iw5).

<table>
  <tr>
    <td align="center" width="33%"><a href="docs/images/menu.png"><img src="docs/images/menu.png" width="280" alt="Close-up of the Bot Warfare host menu: Add bots, Kick a bot, Preset, Difficulty, Fill lobby"></a><br><sub>The host menu, first page</sub></td>
    <td align="center" width="33%"><a href="docs/images/menu-in-match.jpg"><img src="docs/images/menu-in-match.jpg" width="280" alt="The Bot Warfare host menu open during a match"></a><br><sub>The menu in a match (d-pad down)</sub></td>
    <td align="center" width="33%"><a href="docs/images/scoreboard.jpg"><img src="docs/images/scoreboard.jpg" width="280" alt="Free-for-all scoreboard with 18 players, bots with clan tags, ranks and emblems"></a><br><sub>A full lobby: names, clan tags, ranks and emblems</sub></td>
  </tr>
</table>

## What you need

- An Xbox 360 that runs unsigned code (RGH, JTAG or a development kit).
- Call of Duty: Modern Warfare 3 with **title update 24** (TU24).
- [CodXe IW5](https://github.com/xecli/codxe/tree/iw5) v1.0.0 or later, installed and working.

Bots play in **Private Match and System Link**. The Split Screen game has no free slot for bots, but split-screen
players can join a System Link game or a Private Match.

> [!WARNING]
> Never play public matches with it; signed in, use Private Match only. Read the
> [Xbox Live note](https://github.com/xecli/codxe/tree/iw5#xbox-live) in the CodXe IW5 README before you sign in.

## Install

1. Download `bot-warfare-2.4.1-XenonSE.zip` from the
   [Releases page](https://github.com/xecli/iw5-bot-warfare-xenon/releases).
2. Copy its `_codxe` folder into the game folder, for example `Hdd:\Games\Modern Warfare 3\`, and let it merge with
   the one that is there. This adds `_codxe\games\iw5\mods\bot_warfare\`.
3. Add `bot_warfare` to `base_mods` in `_codxe\games\iw5\codxe.json`:

   ```json
   {
     "base_mods": ["bot_warfare"],
     "active_mod": ""
   }
   ```

   With the Starter Pack, keep its fonts in the list: `"base_mods": ["cxfonts", "bot_warfare"]`. The list takes up to
   four mods.
4. Start the game again.

> [!NOTE]
> If the older 2.4.1-xenon port is installed, delete its `bot_warfare` folder first (in `_codxe\mods\` or
> `_codxe\games\iw5\mods\`). Do not copy the new files over it, or its old start-up scripts load too.

## Play

A match starts without bots. As the host, in a match:

1. Press **d-pad down** to open the bot menu.
2. On `Add bots < N >`, press d-pad left or right to choose how many (1 to 17), then **A** to add them.
3. Press d-pad down again to close the menu.

The controls, while the menu is open:

- **D-pad down**: open the menu, go back a page, close.
- **LT / RT**: previous / next row.
- **D-pad left / right**: change the value of a row.
- **A**: run the row, or step its value.

Things to try on the first page:

- **Preset**: Casual (easy bots that do not camp or throw grenades), Normal, or Sweaty (expert bots with fast
  reactions).
- **Fill lobby**: tops the lobby up with bots to 4, 6 or 8 players, or to 6v6 or 9v9.
- **Humans vs bots**: every human on one team, every bot on the other.
- **Kick a bot**: pick one by name, or remove them all.

**More settings** opens the second page: bot team, kill streaks, objectives, camping, grenades, reaction speed, bot
names, the menu's colour theme, and **Save as default**, which keeps your settings for the next time you play.
Every row is described in [docs/menu.md](docs/menu.md).

## What is in it

- **Bots that look like players.** 300 gamertag-style names, clan tags on about three bots in four, and a rank,
  prestige, title and emblem for each bot, spread like a real lobby's.
- **Waypoints for 42 maps**: the disc and DLC maps and a few others. On a map without waypoints bots fight what they
  see but do not move around the map, and the message feed says so.
- **Smooth hosting.** A console hosting 17 bots runs at 60 fps on average.
- **Works next to other mods.** Bot Warfare loads as a base mod, so it stays loaded under game modes from the
  [IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection/tree/xbox-ports). The two menus use different
  buttons.

## Good to know

- A match holds 18 players, bots included: at most 17 bots with one human.
- Bots do not show in the pre-game lobby. They join when the match starts.
- `Humans vs bots` moves players who are on the wrong team, and a team change in the middle of a life kills, as the
  game's own team menu does.
- In Split Screen the menu is laid out for one full screen.
- With many mods loaded, the largest stock maps can be over the game's material limit. CodXe IW5 then refuses the
  lobby start and says why.

## Where to go next

- [The host menu](docs/menu.md): every row on both pages, the themes and saved defaults.
- [Advanced settings](docs/advanced.md): the port's dvars, the performance switches, the files in `scriptdata`,
  building from source.
- [Changes](docs/changes.md): what is new in 2.4.1-XenonSE and every fix.
- [README.bot-warfare.md](README.bot-warfare.md): the original Bot Warfare README, with all `bots_*` dvars and the
  waypoint editor.
- [CodXe IW5 reference](https://github.com/xecli/codxe/blob/iw5/docs/iw5.md): mod folders, base mods and the bot
  functions for script writers.

## Get help

- **Discord:** ask in `#help` on the XeCLI Discord: https://discord.gg/7fyndzCjkk
- **GitHub Issues:** report a bug on [xecli/iw5-bot-warfare-xenon](https://github.com/xecli/iw5-bot-warfare-xenon/issues),
  not on the original Bot Warfare repositories.
- **First checks:** [Troubleshooting](https://github.com/xecli/codxe/blob/iw5/docs/troubleshooting.md) in the CodXe
  IW5 docs.

Attach to a report: `codxe.log` and `codxe.prev.log` from `_codxe\games\iw5\`, your `codxe.json`, the map and mode,
and what you did.

## Support

If you'd like to support development, you can do so on Patreon: https://www.patreon.com/c/XeCLI.

## Credits and upstream

1. **Bot Warfare** by **INeedGames / INeedBots**: https://github.com/ineedbots/iw5_bot_warfare. All credit for the
   bot scripts goes to them and to the people their README names: the Plutonium team, the CoD4x team, tinkie101,
   the PeZBot team, apdonato, Ability, Salvation, Xensik (gsc-tool), and the waypoint creators FragsAreUs, Aesirix,
   EpikIzCool, doa3, ghostwulf, LeRutY and GaryTheNoTrashCougar.
2. **The first Xbox 360 port, 2.4.1-xenon**, by **Michael Oliver (codxenon)**:
   [codxenon/iw5-bot-warfare-xenon](https://github.com/codxenon/iw5-bot-warfare-xenon). It moved Bot Warfare onto
   CoD Xe: the CoD Xe adapter, console menu controls, bot names from a file, bots kept between games. This repository
   is a fork of it.
3. **2.4.1-XenonSE** by XeCLI: the new host menu, bot names and ranks, start-up on CodXe IW5 and the performance
   work.

The original Bot Warfare README, as it is in 2.4.1-xenon, is kept as [README.bot-warfare.md](README.bot-warfare.md).

## Related projects

- [CodXe IW5](https://github.com/xecli/codxe/tree/iw5): the plugin. Install it first.
- [Starter Pack](https://github.com/xecli/iw5-xbox-starter-pack): menu theme, fonts, Global Thermonuclear War, a test
  room and 28 example mods with source.
- [Bot Warfare SE 2.4.1-XenonSE](https://github.com/xecli/iw5-bot-warfare-xenon/tree/xenonse) (this repository):
  bots, with a host menu made for a TV and a controller.
- [IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection/tree/xbox-ports): game modes and gameplay scripts,
  ported from Resxt's Plutonium scripts.
- [OpenAssetTools IW5 Xbox 360](https://github.com/xecli/OpenAssetTools/tree/iw5-xenon): the PC tools that build fastfiles and
  assets. Its guide is at [xecli.github.io/OpenAssetTools](https://xecli.github.io/OpenAssetTools/).

## Licence

Bot Warfare has no licence file; its README says "Feel free to use code, host on other sites, host on servers, mod it
and merge mods with it, just give credit where credit is due". The same applies here.

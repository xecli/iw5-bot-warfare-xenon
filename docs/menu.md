# The host menu

The host opens the menu in a match with **d-pad down**. It has two pages: **Bot Warfare** for adding and removing
bots, and **More settings** for how they behave.

## Controls

- **D-pad down**: open the menu. On `More settings` it goes back to the first page; on the first page it closes the
  menu.
- **LT / RT**: previous / next row. The list wraps round.
- **D-pad left / right**: previous / next value of the row.
- **A**: run the row, or step its value to the next one. On `Add bots` it adds the number shown.

Rows with a value show it as `< value >`. While the menu is open you stand still and cannot switch weapons. D-pad up
is not used.

Feed lines tell you what happened: green when something was done, yellow when it was refused or needs your attention.

## Bot Warfare page

- `Add bots < N >`: left and right set N from 1 to 17; A adds that many bots, or as many as fit. In a full lobby it
  says `Lobby full (18/18)`.
- `Kick a bot < name >`: left and right pick a bot. `Confirm kick` kicks it.
- `Remove all bots`: kicks every bot and turns `Fill lobby` off.
- `Preset`: sets several rows at once.
  - Casual: Easy, no camping, no grenades, slow reactions.
  - Normal.
  - Sweaty: Expert, camping, grenades, fast reactions.
- `Difficulty`: Mixed, Easy, Normal, Hard, Expert.
- `Fill lobby`: Off, 4, 6, 8, 6v6, 9v9. Bots fill the lobby up to that size.
- `Humans vs bots`: On or Off, for team modes.
- `Rebalance teams now`: moves bots until the teams are even.
- `More settings`: opens the second page.

> [!NOTE]
> With `Fill lobby` on, a new bot joins about a second after you kick one, so the bot count does not drop. The feed
> says so. Turn `Fill lobby` off first if you want fewer bots.

## More settings page

- `Bot team`: Auto, Allies, Axis. Greyed out with 6v6, 9v9 or humans vs bots.
- `Killstreaks`, `Objectives`, `Camping`, `Grenades`: On or Off.
- `Good classes only`: On or Off.
- `Freeze bots`: holds every bot still.
- `Reaction speed`: Fastest, Fast, Normal, Slow, Slowest.
- `Names and clan tags`: On or Off, for bots that join afterwards.
- `Theme`: Dark, CodXe, Blue, Contrast.
- `Save as default`: saves your settings.

## Saved defaults

`Save as default` writes the current settings to `scriptdata\bw_defaults.txt` in the mod folder. They are read at the
first map of every launch, so the menu opens the way you left it. Delete the file to go back to the port's defaults.

Bots added with `Add bots` do not come back in the next match; `Fill lobby` keeps its size from match to match.

## With the script collection's menu

The `rx_menu` ports of the [IW5 Xbox Script Collection](https://github.com/xecli/IW5-Xbox-Script-Collection) open with
aim and melee held together and use d-pad up and left, X and B. Bot Warfare uses d-pad down, and d-pad left and right
only while its own menu is open, so the two menus do not clash.

## Bot Warfare's own menu

The original PC menu is still there: set the dvar `bots_port_menu` to 0 before a map starts. It was made for a mouse
and keyboard, and its waypoint editor uses PC keys.

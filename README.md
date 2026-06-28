# IRL Bounties

**RPG-Fitness integration for World of Warcraft Classic Era.**
Turns in-game actions (kills, ability casts, distance traveled) into real-life
exercise "bounties" you owe — then lets you pay them off as you work out.

> Tracks the debt between Azeroth and IRL. Built for NicoalaTV hardcore runs.

## Features

- **Automatic combat tracking** — maps class abilities to exercises (configurable).
- **Movement tracking** — distance traveled becomes a "Run" bounty (meters).
- **Interactive bounty board** — movable, resizable, with sort/filter.
- **Focus window** — right-click any bounty to spotlight one exercise
  (owed / total / paid) in a small movable, lockable, resizable window.
- **Payment & history** — pay bounties as you complete them, with a workout log.
- **Achievements** — titles and milestones for reps owed and reps paid.
- **Hardcore-aware** — detects a recreated character (same name, new GUID) after
  death, archives the dead run to a "graveyard", and resets bounties.
- **Sync engine** — broadcasts live state on a hidden channel for external
  tools (OBS overlay / desktop dashboard).

## Slash commands

| Command | What it does |
|---|---|
| `/fitname [name]` | Set a custom display name on the board |
| `/fitlock` | Lock/unlock the board window |
| `/fitscale [0.5-2.0]` | Scale the board |
| `/fitmin` | Minimize/restore the board |
| `/fitreset` | Reset window position/size |
| `/fitnewlife confirm` | Archive the current life and reset all bounties + quests |
| `/fitgraves` | List archived lives (graveyard) |

## Project structure

- `IRLBounties/` — the addon (Lua + TOC). This is what runs inside WoW.
- `IRLBountiesVisualizer/` — Node.js server hosting the OBS overlay / dashboard.
- Saved data lives in `WTF/Account/<ACCOUNT>/<REALM>/<CHAR>/SavedVariables/IRLBounties.lua`.

## Install

Copy the `IRLBounties` folder into `World of Warcraft/_classic_era_/Interface/AddOns/`,
then `/reload` (or restart) the game.

## License

MIT — see [LICENSE](LICENSE).

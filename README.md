# Sticks & Stones

**A PvP domination overhaul for Call to Arms: Gates of Hell - Ostfront**

Start with nothing but bolt-actions and grenades. Fight for territory. Earn Scrap.
Escalate into armor. Win the war.

## The Concept

Every match plays through three phases:

1. **Sticks & Stones** -- Primitive infantry combat. Bolt-action rifles, basic grenades, raw tactics.
2. **Scrap War** -- Capture zones to generate Scrap. Unlock SMGs, MGs, mortars, and light vehicles.
3. **Iron Rain** -- Pour your Scrap into tanks and elite units. Overwhelm or be overwhelmed.

The team that controls territory controls the pace of escalation. Domination ticket bleed remains the win condition.

## Project Structure

```
modprojectcta/
|-- mod/                              <- THE MOD (deploy to game's mods/ folder)
|   |-- mod.info
|   |-- resource/
|   |   |-- set/
|   |   |   |-- multiplayer/units/    <- Unit rosters, costs, availability
|   |   |   |-- breed/mp/            <- Infantry loadouts per faction/period
|   |   |   |-- dynamic_campaign/    <- Conquest settings (if supporting conquest)
|   |   |-- entity/-vehicle/         <- Vehicle stat modifications
|   |   |-- texture/common/          <- Texture overrides (if any)
|   |   |-- interface/scene/         <- UI art (portraits, icons)
|   |   |-- sound/ | music/          <- Audio replacements (if any)
|   |-- localization/                <- Text: rename MP to Scrap, unit descriptions
|
|-- vanilla_reference/               <- (gitignored) Extracted vanilla files for reference
|-- DESIGN.md                        <- Full design document
|-- deploy.ps1                       <- Deploy mod to game directory
|-- .gitignore
```

## Prerequisites

All installed:
- [x] **Notepad++** -- Edit game data files
- [x] **7-Zip** -- Open .pak archives from game
- [x] **GIMP 3** -- Edit textures if needed

## Getting Started

1. Read `DESIGN.md` for the full design breakdown
2. Extract vanilla files from your game's `.pak` archives using 7-Zip
3. Place extracted files in `vanilla_reference/` for reference
4. Copy only files you're modifying into the matching `mod/resource/` path
5. Run `.\deploy.ps1` to push the mod to your game directory
6. Activate in-game: Extras -> Workshop -> SticksAndStones

## Quick Links

- [Gates of Hell Modding Guide](https://steamcommunity.com/sharedfiles/filedetails/?id=2807056750)
- [Conquest Modding Guide by Schwienyy](https://steamcommunity.com/sharedfiles/filedetails/?id=3629209372)
- [Call to Arms Modding Wiki](https://calltoarms.fandom.com/wiki/Modding/Basics)
- [GoH Modding Scripts (Python)](https://github.com/owz00/GoHScripts)

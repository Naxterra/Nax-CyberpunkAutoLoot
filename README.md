# Nax-CyberpunkAutoLoot

Automatic 3D-radius looting, optional through-wall loot highlights, granular item filters, CET hotkeys, and safe lower-tier item dismantling for Cyberpunk 2077 (`1.2.0`).

## Behavior

- Collects eligible loot from defeated or dead NPCs, containers, loot bags, dropped items, and loose world pickups within the configured 3D on-foot (`2` to `50` metres) or vehicle (`2` to `25` metres) radius without requiring line of sight or camera focus.
- Runs during combat and while mounted in vehicles by default, with independent Mod Settings toggles and radii under `Nax AutoLoot`.
- Provides granular source toggles (containers, defeated NPCs, loose items), category filters (cash, ammo, components, consumables, recipes, junk, jewellery, progression shards, readable shards, weapons, broken weapons, iconics, clothing, attachments, weapon mods, and other items), and a minimum equipment pickup tier (`1` to `5`).
- Protects clue items, player stash contents, wardrobe items, heavy machine guns, `UnequipBlocked` items, `TakeAndEquip` items, companions, vendors, and friendly NPCs from automatic collection, and keeps quest items and broken weapons disabled by default.
- Optionally highlights nearby loot through walls (yellow for quest or clue, orange for iconic, cyan for collectible, and red for blocked or filtered loot), combines repeated Activity Log pickup notifications, controls notification hold time, and plays a pickup sound.
- Dismantles only eligible non-quest, non-iconic, non-crafted, non-favourite, non-equipped, and non-jewellery items collected by this mod when `Dismantle collected lower-tier items` is enabled and item tier does not exceed `Highest tier to dismantle`.

## Requirements

- Cyberpunk 2077 with Redscript (`redscript` / `scc.exe`).
- Cyber Engine Tweaks.
- Mod Settings.
- Optional compatibility: Equipment-EX (checked automatically via `@if(ModuleExists("EquipmentEx"))`).

## Mod Settings (`Nax AutoLoot`)

- `Collection`: Configure `Automatic looting`, `Loot during combat`, `On-foot radius (metres)` (`2` to `50`), `Loot while in vehicles`, `Vehicle radius (metres)` (`2` to `25`), `Collect quest items and containers` (default: disabled), and `Quest loot radius (metres)` (`2` to `10`).
- `Sources`: Toggle `Loot containers`, `Loot defeated NPCs`, and `Loot loose items and drops`.
- `Item Filters`: Toggle individual item categories, `Broken weapons` (default: disabled), and `Lowest equipment tier to collect` (`1` to `5`).
- `Highlights`: Toggle `Show loot highlights through walls` (default: disabled), `Highlight blocked or filtered loot`, and `Highlight radius (metres)` (`5` to `50`).
- `Notifications`: Configure `Play pickup sound`, `Combine identical loot notifications`, and `Loot notification hold time (seconds)` (`0` to `6`).
- `Dismantling`: Configure `Dismantle collected lower-tier items` and `Highest tier to dismantle` (`1` to `4`).

## Hotkeys (Cyber Engine Tweaks Bindings)

- `Toggle automatic looting`: Toggles automatic looting on or off and posts a confirmation to the Activity Log.
- `Hold to pause automatic looting`: Temporarily pauses automatic looting while held and resumes on release.
- `Toggle loot highlights`: Toggles through-wall loot highlights on or off and clears active highlights immediately when turned off.

## Build and Verification

Run `build.ps1` with the game directory and Lua executable path to validate full and minimal Redscript builds, run automated tests, and assemble `dist\Nax-CyberpunkAutoLoot-1.2.0.zip`.

```powershell
pwsh -NoProfile -File .\build.ps1 -GameDirectory "<Cyberpunk 2077>" -LuaExecutable "<lua51.exe>"
```

## Installation and Removal

Run `install.ps1` while Cyberpunk 2077 is closed to back up any existing `NaxAutoLoot` files, install the package, verify installed SHA-256 hashes, and write `NaxAutoLoot.uninstall.json` inside the game directory.

```powershell
pwsh -NoProfile -File .\install.ps1 -GameDirectory "<Cyberpunk 2077>"
```

Run `uninstall.ps1` while Cyberpunk 2077 is closed to back up and remove installed `NaxAutoLoot` files cleanly.

```powershell
pwsh -NoProfile -File .\uninstall.ps1 -GameDirectory "<Cyberpunk 2077>"
```

## Console Check

In the Cyber Engine Tweaks console, inspect runtime status with `GetMod("NaxAutoLoot").Status()`.

## License

This software is under the Nax Source-Available License 1.1. You may install and use the official release builds, privately and at work, and you may read the source code. Modifying the software, redistributing it and selling it need the written permission of the owner. See [LICENSE](LICENSE).

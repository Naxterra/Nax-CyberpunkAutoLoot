# Nax-CyberpunkAutoLoot

Automatic 3D-radius looting and optional lower-tier item dismantling for Cyberpunk 2077 (`1.1.0`).

## Behavior

- Collects eligible loot from defeated or dead NPCs, containers, loot bags, dropped items, and loose world pickups within the configured 3D collection radius without requiring line of sight or camera focus.
- Runs during combat by default and can be toggled in Mod Settings under `Nax AutoLoot`.
- Protects quest items, clue items, player stash contents, wardrobe items, heavy machine guns, `UnequipBlocked` items, `TakeAndEquip` items, companions, vendors, and friendly NPCs from automatic collection.
- Dismantles only eligible non-quest, non-iconic, non-crafted, non-favourite, non-equipped, and non-jewellery items collected by this mod when `Dismantle collected lower-tier items` is enabled and item tier does not exceed `Highest tier to dismantle`.

## Requirements

- Cyberpunk 2077 with Redscript (`redscript` / `scc.exe`).
- Cyber Engine Tweaks.
- Mod Settings.
- Optional compatibility: Equipment-EX (checked automatically via `@if(ModuleExists("EquipmentEx"))`).

## Mod Settings (`Nax AutoLoot`)

- `Automatic looting`: Enables or pauses all automatic looting (default: enabled).
- `Loot during combat`: Enables automatic looting while the player is in combat (default: enabled).
- `Collection radius (metres)`: Sets the 3D collection radius from `2` to `30` metres (default: `12`).
- `Dismantle collected lower-tier items`: Dismantles qualifying lower-tier weapons, clothing, weapon mods, parts, and non-jewellery junk collected by this mod (default: enabled).
- `Highest tier to dismantle`: Sets the highest dismantled tier from `1` to `4` while always keeping Tier 5 and above (default: `4`).

## Build and Verification

Run `build.ps1` with the game directory and Lua executable path to validate full and minimal Redscript builds, run automated tests, and assemble `dist\Nax-CyberpunkAutoLoot-1.1.0.zip`.

```powershell
pwsh -NoProfile -File .\build.ps1 -GameDirectory "<Cyberpunk 2077>" -LuaExecutable "<lua51.exe>"
```

## Installation and Removal

Run `install.ps1` while Cyberpunk 2077 is closed to back up any existing `NaxAutoLoot` files, install the package, verify installed SHA-256 hashes, and write `NaxAutoLoot.uninstall.json` inside the game directory.

```powershell
pwsh -NoProfile -File .\install.ps1 -GameDirectory "<Cyberpunk 2077>"
```

Run `uninstall.ps1` while Cyberpunk 2077 is closed to remove installed `NaxAutoLoot` files and restore backed-up files if present.

```powershell
pwsh -NoProfile -File .\uninstall.ps1 -GameDirectory "<Cyberpunk 2077>"
```

## Console Check

In the Cyber Engine Tweaks console, inspect runtime status with `GetMod("NaxAutoLoot").Status()`.

## License

This software is under the Nax Source-Available License 1.0. You may install and use the official release builds, privately and at work, and you may read the source code. Modifying the software, redistributing it and selling it need the written permission of the owner. See [LICENSE](LICENSE).

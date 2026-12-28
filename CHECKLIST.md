# Nax-CyberpunkAutoLoot Checklist

The mod must never trigger or violate any of the following invariants:

- The mod must never steal or loot clue items, player stash contents, wardrobe items, heavy machine guns, or items flagged `UnequipBlocked` or `TakeAndEquip`, and it must never collect quest items or broken weapons unless their opt-in Mod Settings toggles are explicitly enabled.
- The mod must never dismantle iconic items, quest items, jewellery, junk variants marked safe by native dismantle guards, or items whose quality exceeds `maxTier`.
- The mod must never loot while the player is dead, in a menu, in braindance, in photo mode, in a scene with blocked interactions, in a rewindable scene, in a non-vehicle workspot, during a takedown, or inside a vehicle when `lootInVehicles` is disabled.
- The mod must never enforce line-of-sight occlusion checks or vertical cliff caps inside the configured 3D loot radius.
- The mod must never block automatic looting during combat when `lootInCombat` is enabled, and it must always skip combat looting when `lootInCombat` is disabled.
- The mod must never leave stale entity registrations, active vision highlights, pending dismantle entries, or per-instance state across detach, highlight toggle-off, save reload, or death transitions.
- The CET runtime driver must never crash on tick or hotkey failures, never retain stale pause or tick timers after `onShutdown`, overlay open, or save-load events, and always pause cleanly while the CET overlay is open or hold-to-pause is held.

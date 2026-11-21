# Nax-CyberpunkAutoLoot Checklist

The mod must never trigger or violate any of the following invariants:

- The mod must never steal or loot quest items, clue items, player stash contents, wardrobe items, heavy machine guns, or items flagged `UnequipBlocked` or `TakeAndEquip`.
- The mod must never dismantle iconic items, quest items, jewellery, junk variants marked safe by native dismantle guards, or items whose quality exceeds `maxTier`.
- The mod must never loot while the player is dead, in a menu, in braindance, in a vehicle, in photo mode, in a scene with blocked interactions, in a rewindable scene, in a workspot, or during a takedown.
- The mod must never enforce line-of-sight occlusion checks or vertical cliff caps inside the configured 3D loot radius.
- The mod must never block automatic looting during combat when `lootInCombat` is enabled, and it must always skip combat looting when `lootInCombat` is disabled.
- The mod must never leave stale entity registrations, pending dismantle entries, or per-instance state across detach, save reload, or death transitions.
- The CET runtime driver must never crash on tick failures or retain stale tick timers after `onShutdown` or save-load events, and it must always pause cleanly when the CET overlay opens.

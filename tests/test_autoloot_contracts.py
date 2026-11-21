from pathlib import Path
import re
import unittest


REPO_ROOT = Path(__file__).resolve().parent.parent
REDS_PATH = REPO_ROOT / "package" / "r6" / "scripts" / "NaxAutoLoot" / "NaxAutoLoot.reds"
LUA_PATH = (
    REPO_ROOT
    / "package"
    / "bin"
    / "x64"
    / "plugins"
    / "cyber_engine_tweaks"
    / "mods"
    / "NaxAutoLoot"
    / "init.lua"
)


class TestAutoLootContracts(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        cls.reds_text = REDS_PATH.read_text(encoding="utf-8")
        cls.lua_text = LUA_PATH.read_text(encoding="utf-8")

    def test_no_los_or_vertical_cap_in_redscript(self) -> None:
        self.assertNotIn("IsPositionVisible", self.reds_text)
        self.assertNotIn("SenseManager", self.reds_text)
        self.assertNotIn("AbsF(playerPosition.Z - objectPosition.Z)", self.reds_text)
        self.assertIn("Vector4.Distance(playerPosition, object.GetWorldPosition()) <= radius", self.reds_text)
        self.assertIn('GetTargetSlotTransform(object, n"Hips"', self.reds_text)
        self.assertIn("lootObject.GetOwner()", self.reds_text)

    def test_combat_toggle_defaults_enabled_and_guards_combat_when_off(self) -> None:
        self.assertIn("public let lootInCombat: Bool = true;", self.reds_text)
        self.assertIn('@runtimeProperty("ModSettings.displayName", "Loot during combat")', self.reds_text)
        self.assertIn("let lootInCombat: Bool = IsDefined(player.naxALSettings) ? player.naxALSettings.lootInCombat : true;", self.reds_text)
        self.assertIn("if !lootInCombat && player.IsInCombat()", self.reds_text)
        self.assertIn("AreSceneInteractionsBlocked()", self.reds_text)
        self.assertIn("IsRewindableSectionActive()", self.reds_text)
        self.assertIn("IsActorInWorkspot(player)", self.reds_text)
        self.assertIn("(sceneTier == 1 || sceneTier == 2)", self.reds_text)

    def test_all_loot_candidate_sources_and_attachment_hooks_present(self) -> None:
        self.assertIn("public class Registry extends ScriptableSystem", self.reds_text)
        for target in (
            "PlayerPuppet",
            "NPCPuppet",
            "gameLootContainerBase",
            "gameLootBag",
            "gameItemDropObject",
            "ItemObject",
            "GameObject",
        ):
            self.assertIn(f"@wrapMethod({target})", self.reds_text)
        self.assertIn("GetMappinEntries(gamemappinsMappinTargetType.World", self.reds_text)
        self.assertIn("hud.NaxALCandidates(game)", self.reds_text)
        self.assertIn("GetTargetParts(player, query, parts)", self.reds_text)

    def test_accessible_handles_loose_items_and_ragdolled_npcs(self) -> None:
        accessible_block = self.reds_text.split("private func Accessible", 1)[1].split("private func Remember", 1)[0]
        npc_branch = accessible_block.split("if IsDefined(npc) {", 1)[1].split("if StatusEffectSystem.ObjectHasStatusEffect", 1)[0]
        self.assertNotIn("NonInteractable", npc_branch)
        self.assertIn("IsDefined(object as gameLootObject)", accessible_block)
        self.assertIn("item.IsConnectedWithDrop()", accessible_block)
        self.assertIn("bag.IsContainer()", accessible_block)
        self.assertIn("!npc.IsVendor()", npc_branch)
        self.assertIn("!npc.IsPlayerCompanion()", npc_branch)
        for blocked in (
            "BaseProjectile",
            "ProjectileLauncherRound",
            "WeaponGrenade",
            "InspectableItemObject",
            "IsPlayerStash()",
            "IsWardrobe()",
        ):
            self.assertIn(blocked, accessible_block)

    def test_collect_and_scrap_protections_enforced(self) -> None:
        collect_item_block = self.reds_text.split("private func CanCollectItem", 1)[1].split("public func CanScrap", 1)[0]
        for tag in ('n"Quest"', 'n"UnequipBlocked"', 'n"TakeAndEquip"', "Wea_HeavyMachineGun"):
            self.assertIn(tag, collect_item_block)

        can_scrap_block = self.reds_text.split("public func CanScrap", 1)[1].split("private func Accessible", 1)[0]
        for guard in (
            'n"Quest"',
            'n"UnequipBlocked"',
            'n"IconicWeapon"',
            'n"IconicRecipe"',
            'n"Iconic"',
            'n"Jewellery"',
            "Gen_Jewellery",
            "RPGManager.IsItemIconic(data)",
            "gamedataStatType.IsItemIconic",
            "RPGManager.IsItemCrafted(data)",
            "IsItemPlayerFavourite",
            "OutfitEquipped",
        ):
            self.assertIn(guard, can_scrap_block)

        remember_block = self.reds_text.split("private func Remember", 1)[1].split("private func TransferInventory", 1)[0]
        self.assertIn("if Equals(existing.itemID, id)", remember_block)
        self.assertIn("existing.quantity += amount;", remember_block)

        scrap_block = self.reds_text.split("private func ScrapPending", 1)[1].split("private func PushCandidate", 1)[0]
        self.assertIn("IsDefined(action)", scrap_block)

    def test_drop_collection_falls_back_to_transfer_and_take_item(self) -> None:
        drop_block = self.reds_text.split("private func CollectDrop", 1)[1].split("private func CollectFrom", 1)[0]
        self.assertIn("hadDropItemInInventory", drop_block)
        self.assertIn("TransferInventory(ts, player, drop, budget)", drop_block)
        self.assertIn("TransferItem(drop, player, id, beforeDrop", drop_block)
        self.assertIn("ts.TakeItem(player, dropItem)", drop_block)
        self.assertIn("if playerAdded > 0 || sourceRemoved > 0", drop_block)
        collect_from_block = self.reds_text.split("private func CollectFrom", 1)[1].split("private func ScrapPending", 1)[0]
        self.assertIn("allowOwnerFallback", collect_from_block)
        self.assertIn("return this.CollectFrom(player, drop, radius, budget, processedIDs, false);", collect_from_block)
        accessible_block = self.reds_text.split("private func Accessible", 1)[1].split("private func Remember", 1)[0]
        self.assertIn("this.Accessible(player, connectedDrop, radius)", accessible_block)

    def test_detach_and_attach_clear_stale_state(self) -> None:
        attach_block = self.reds_text.split("@wrapMethod(PlayerPuppet)\nprotected cb func OnGameAttached()", 1)[1].split("@wrapMethod(PlayerPuppet)\nprotected cb func OnDetach()", 1)[0]
        detach_block = self.reds_text.split("@wrapMethod(PlayerPuppet)\nprotected cb func OnDetach()", 1)[1].split("@wrapMethod(NPCPuppet)", 1)[0]
        ensure_block = self.reds_text.split("private func EnsureSettings", 1)[1].split("public func CanRun", 1)[0]
        self.assertIn("ArrayClear(this.naxALPending);", attach_block)
        self.assertNotIn("registry.Clear();", attach_block)
        self.assertIn("ArrayClear(this.naxALPending);", detach_block)
        self.assertIn("if !this.IsReplacer()", detach_block)
        self.assertIn("registry.Clear();", detach_block)
        self.assertIn("!player.IsAttached()", ensure_block)
        candidates_block = self.reds_text.split("public func Candidates(game: GameInstance)", 1)[1].split("public func GetLootRegistry", 1)[0]
        self.assertIn("this.m_entities = retained;", candidates_block)

    def test_uninstall_removes_payload_instead_of_restoring_prior_mod(self) -> None:
        install_text = (REPO_ROOT / "install.ps1").read_text(encoding="utf-8")
        uninstall_text = (REPO_ROOT / "uninstall.ps1").read_text(encoding="utf-8")
        manifest_block = install_text.split("$manifest = [ordered]@{", 1)[1].split("  $manifestPath", 1)[0]
        self.assertNotIn("backedUpFiles =", manifest_block)
        self.assertIn("preInstallBackupDir =", manifest_block)
        self.assertIn("Remove-Item -LiteralPath $target -Force", uninstall_text)
        self.assertNotIn("Restored backup:", uninstall_text)

    def test_package_layout_and_manifest_match_install_targets(self) -> None:
        package_files = sorted(p.relative_to(REPO_ROOT / "package").as_posix() for p in (REPO_ROOT / "package").rglob("*") if p.is_file())
        self.assertEqual(
            package_files,
            [
                "bin/x64/plugins/cyber_engine_tweaks/mods/NaxAutoLoot/init.lua",
                "r6/scripts/NaxAutoLoot/NaxAutoLoot.reds",
            ],
        )
        self.assertIn('version = "1.1.0"', self.lua_text)
        self.assertIn("if elapsed < 0.5 then return end", self.lua_text)
        self.assertIn("Nax AutoLoot 1.1.0", self.reds_text)
        forbidden_origin = "Cyberpunk" + "QoL"
        for text_file in REPO_ROOT.rglob("*"):
            rel_parts = text_file.relative_to(REPO_ROOT).parts
            if rel_parts and rel_parts[0] in {".git", "build", "dist"}:
                continue
            if text_file.is_file() and text_file.suffix in {".md", ".reds", ".lua", ".ps1", ".py", ".txt"}:
                content = text_file.read_text(encoding="utf-8")
                self.assertNotIn(forbidden_origin, content, f"unexpected {forbidden_origin} reference in {text_file.name}")
                if text_file.resolve() != Path(__file__).resolve():
                    self.assertIsNone(re.search(r"[A-Za-z]:\\Users\\", content), f"unexpected user path in {text_file.name}")

    def test_checklist_and_license_files_conform_to_formatting_rules(self) -> None:
        license_path = REPO_ROOT / "LICENSE"
        notices_path = REPO_ROOT / "THIRD-PARTY-NOTICES.txt"
        checklist_path = REPO_ROOT / "CHECKLIST.md"
        readme_path = REPO_ROOT / "README.md"
        self.assertTrue(license_path.is_file(), "LICENSE must exist")
        self.assertTrue(notices_path.is_file(), "THIRD-PARTY-NOTICES.txt must exist")
        self.assertTrue(checklist_path.is_file(), "CHECKLIST.md must exist")
        self.assertTrue(readme_path.is_file(), "README.md must exist")
        self.assertIn("Nax Source-Available License", license_path.read_text(encoding="utf-8"))
        readme_text = readme_path.read_text(encoding="utf-8")
        self.assertIn("1.1.0", readme_text)
        self.assertIsNone(re.search(r"\b\d+\s+tests?\b", readme_text, re.IGNORECASE))
        for doc in (checklist_path, readme_path, notices_path):
            content = doc.read_text(encoding="utf-8")
            self.assertNotIn("\u2014", content, f"em-dash found in {doc}")


if __name__ == "__main__":
    unittest.main()

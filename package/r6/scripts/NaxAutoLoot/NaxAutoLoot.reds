module NaxAutoLoot

@if(ModuleExists("EquipmentEx"))
import EquipmentEx.OutfitSystem

// EquipmentEx renders preview copies rather than equipping the inventory ID.
// Native equipment checks alone cannot identify these outfits.
@if(ModuleExists("EquipmentEx"))
public func OutfitEquipped(player: ref<PlayerPuppet>, id: ItemID) -> Bool {
  let outfit: ref<OutfitSystem> = OutfitSystem.GetInstance(player.GetGame());
  return IsDefined(outfit) && outfit.IsEquipped(id);
}

@if(!ModuleExists("EquipmentEx"))
public func OutfitEquipped(player: ref<PlayerPuppet>, id: ItemID) -> Bool {
  return false;
}

public class Settings {
  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Automatic looting")
  public let enabled: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Loot during combat")
  public let lootInCombat: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Collection radius (metres)")
  @runtimeProperty("ModSettings.min", "2")
  @runtimeProperty("ModSettings.max", "30")
  @runtimeProperty("ModSettings.step", "1")
  public let radius: Float = 12.0;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Dismantling")
  @runtimeProperty("ModSettings.displayName", "Dismantle collected lower-tier items")
  @runtimeProperty("ModSettings.description", "Only items collected by this mod. Keeps Tier 5 and higher, iconics, quest items, favourites, equipped items, crafted items, jewellery, consumables and cyberware.")
  public let dismantle: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Dismantling")
  @runtimeProperty("ModSettings.displayName", "Highest tier to dismantle")
  @runtimeProperty("ModSettings.min", "1")
  @runtimeProperty("ModSettings.max", "4")
  @runtimeProperty("ModSettings.step", "1")
  public let maxTier: Int32 = 4;
}

public class PendingScrap {
  public let itemID: ItemID;
  public let quantity: Int32;
  public let previousQuantity: Int32;
}

public class Registry extends ScriptableSystem {
  private let m_entities: array<EntityID>;

  private func OnDetach() -> Void {
    ArrayClear(this.m_entities);
  }

  public func Register(entity: ref<GameObject>) -> Void {
    if !IsDefined(entity) || !entity.IsAttached() {
      return;
    };
    let id: EntityID = entity.GetEntityID();
    if EntityID.IsDefined(id) && !ArrayContains(this.m_entities, id) {
      ArrayPush(this.m_entities, id);
    };
  }

  public func Clear() -> Void {
    ArrayClear(this.m_entities);
  }

  public func Count() -> Int32 {
    return ArraySize(this.m_entities);
  }

  // Returns attached objects from tracked IDs while pruning stale despawned IDs.
  public func Candidates(game: GameInstance) -> array<ref<GameObject>> {
    let result: array<ref<GameObject>>;
    let retained: array<EntityID>;
    let object: ref<GameObject>;
    for id in this.m_entities {
      if EntityID.IsDefined(id) {
        object = GameInstance.FindEntityByID(game, id) as GameObject;
        if IsDefined(object) && object.IsAttached() {
          ArrayPush(retained, id);
          ArrayPush(result, object);
        };
      };
    };
    this.m_entities = retained;
    return result;
  }
}

public func GetLootRegistry(game: GameInstance) -> ref<Registry> {
  return GameInstance.GetScriptableSystemsContainer(game).Get(n"NaxAutoLoot.Registry") as Registry;
}

public func RegisterLootEntity(object: ref<GameObject>) -> Void {
  if !IsDefined(object) || !object.IsAttached() {
    return;
  };
  let registry: ref<Registry> = GetLootRegistry(object.GetGame());
  if IsDefined(registry) {
    registry.Register(object);
  };
}

@addField(PlayerPuppet)
public let naxALSettings: ref<Settings>;

@addField(PlayerPuppet)
public let naxALPending: array<ref<PendingScrap>>;

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  ArrayClear(this.naxALPending);
  let registry: ref<Registry> = GetLootRegistry(this.GetGame());
  if IsDefined(registry) {
    registry.Clear();
  };
  if !IsDefined(this.naxALSettings) {
    this.naxALSettings = new Settings();
    ModSettings.RegisterListenerToClass(this.naxALSettings);
  };
  return result;
}

@wrapMethod(PlayerPuppet)
protected cb func OnDetach() -> Bool {
  if IsDefined(this.naxALSettings) {
    ModSettings.UnregisterListenerToClass(this.naxALSettings);
  };
  this.naxALSettings = null;
  ArrayClear(this.naxALPending);
  let registry: ref<Registry> = GetLootRegistry(this.GetGame());
  if IsDefined(registry) {
    registry.Clear();
  };
  return wrappedMethod();
}

@wrapMethod(NPCPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  RegisterLootEntity(this);
  return result;
}

@wrapMethod(gameLootContainerBase)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  RegisterLootEntity(this);
  return result;
}

@wrapMethod(gameLootBag)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  RegisterLootEntity(this);
  return result;
}

@wrapMethod(gameItemDropObject)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  RegisterLootEntity(this);
  return result;
}

@wrapMethod(ItemObject)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  RegisterLootEntity(this);
  return result;
}

@wrapMethod(GameObject)
protected cb func OnPostInitialize(evt: ref<entPostInitializeEvent>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  // Placed loose pickups inherit gameLootObject without gameItemDropObject.
  if IsDefined(this as gameLootObject) && !IsDefined(this as gameItemDropObject) {
    RegisterLootEntity(this);
  };
  return result;
}

@addMethod(HUDManager)
public func NaxALCandidates(game: GameInstance) -> array<ref<GameObject>> {
  let result: array<ref<GameObject>>;
  let actors: array<ref<HUDActor>> = this.GetAllActors();
  let object: ref<GameObject>;
  for actor in actors {
    if IsDefined(actor) && !actor.IsClue() {
      object = GameInstance.FindEntityByID(game, actor.GetEntityID()) as GameObject;
      if IsDefined(object) {
        ArrayPush(result, object);
      };
    };
  };
  return result;
}

@addMethod(gameLootContainerBase)
public func NaxALUnlocked() -> Bool {
  let state: ref<gameLootContainerBasePS> = this.GetPS();
  return IsDefined(state) && !state.IsLocked() && !state.IsDisabled();
}

@addMethod(ScriptedPuppet)
public func NaxALInventoryAccessible() -> Bool {
  return IsDefined(this.m_inventoryComponent) && this.m_inventoryComponent.IsAccessible();
}

public class Runtime extends IScriptable {
  private func EnsureSettings(player: ref<PlayerPuppet>) -> Bool {
    if !IsDefined(player) {
      return false;
    };
    if !IsDefined(player.naxALSettings) {
      player.naxALSettings = new Settings();
      ModSettings.RegisterListenerToClass(player.naxALSettings);
    };
    return IsDefined(player.naxALSettings);
  }

  public func CanRun(player: ref<PlayerPuppet>) -> Bool {
    if !IsDefined(player) || !player.IsAttached() || player.IsReplacer() || player.IsDead() {
      return false;
    };
    let lootInCombat: Bool = IsDefined(player.naxALSettings) ? player.naxALSettings.lootInCombat : true;
    if !lootInCombat && player.IsInCombat() {
      return false;
    };
    let game: GameInstance = player.GetGame();
    if IsDefined(GetMountedVehicle(player)) || GameInstance.GetPhotoModeSystem(game).IsPhotoModeActive() {
      return false;
    };
    if GameInstance.GetInteractionManager(game).AreSceneInteractionsBlocked() {
      return false;
    };
    if GameInstance.GetSceneSystem(game).GetScriptInterface().IsRewindableSectionActive() {
      return false;
    };
    if GameInstance.GetWorkspotSystem(game).IsActorInWorkspot(player) {
      return false;
    };
    let boards: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(game);
    let menu: ref<IBlackboard> = boards.Get(GetAllBlackboardDefs().UI_System);
    let bd: ref<IBlackboard> = boards.Get(GetAllBlackboardDefs().Braindance);
    let state: ref<IBlackboard> = boards.GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if !IsDefined(menu) || !IsDefined(bd) || !IsDefined(state) {
      return false;
    };
    let sceneTier: Int32 = state.GetInt(GetAllBlackboardDefs().PlayerStateMachine.SceneTier);
    return !menu.GetBool(GetAllBlackboardDefs().UI_System.IsInMenu)
      && !bd.GetBool(GetAllBlackboardDefs().Braindance.IsActive)
      && (sceneTier == 1 || sceneTier == 2)
      && state.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Takedown) == 0;
  }

  public func Tier(quality: gamedataQuality) -> Int32 {
    switch quality {
      case gamedataQuality.Common:
      case gamedataQuality.CommonPlus:
        return 1;
      case gamedataQuality.Uncommon:
      case gamedataQuality.UncommonPlus:
        return 2;
      case gamedataQuality.Rare:
      case gamedataQuality.RarePlus:
        return 3;
      case gamedataQuality.Epic:
      case gamedataQuality.EpicPlus:
        return 4;
      default:
        return 5;
    };
  }

  private func WithinRadius(player: ref<PlayerPuppet>, object: ref<GameObject>, radius: Float) -> Bool {
    let playerPosition: Vector4 = player.GetWorldPosition();
    if Vector4.Distance(playerPosition, object.GetWorldPosition()) <= radius {
      return true;
    };
    // Ragdolled corpses can leave the root transform away from the fallen body.
    if IsDefined(object as NPCPuppet) {
      let hipsTransform: WorldTransform;
      if AIActionHelper.GetTargetSlotTransform(object, n"Hips", hipsTransform) {
        let hipsPos: Vector4 = WorldPosition.ToVector4(WorldTransform.GetWorldPosition(hipsTransform));
        if Vector4.Distance(playerPosition, hipsPos) <= radius {
          return true;
        };
      };
    };
    let lootObject: ref<gameLootObject> = object as gameLootObject;
    if IsDefined(lootObject) {
      let owner: wref<GameObject> = lootObject.GetOwner();
      if IsDefined(owner) && Vector4.Distance(playerPosition, owner.GetWorldPosition()) <= radius {
        return true;
      };
    };
    return false;
  }

  private func CanCollectItem(data: ref<gameItemData>) -> Bool {
    if !IsDefined(data) {
      return false;
    };
    if data.HasTag(n"Quest") || data.HasTag(n"UnequipBlocked") || data.HasTag(n"TakeAndEquip") {
      return false;
    };
    if Equals(data.GetItemType(), gamedataItemType.Wea_HeavyMachineGun) {
      return false;
    };
    return true;
  }

  public func CanScrap(player: ref<PlayerPuppet>, data: ref<gameItemData>) -> Bool {
    if !IsDefined(data) || !IsDefined(player.naxALSettings) || !player.naxALSettings.dismantle {
      return false;
    };
    if data.HasTag(n"Quest")
      || data.HasTag(n"UnequipBlocked")
      || data.HasTag(n"IconicWeapon")
      || data.HasTag(n"IconicRecipe")
      || data.HasTag(n"Iconic")
      || data.HasTag(n"Jewellery")
      || Equals(data.GetItemType(), gamedataItemType.Gen_Jewellery)
      || RPGManager.IsItemIconic(data)
      || data.GetStatValueByType(gamedataStatType.IsItemIconic) > 0.0
      || RPGManager.IsItemCrafted(data) {
      return false;
    };
    let tier: Int32 = this.Tier(RPGManager.GetItemDataQuality(data));
    if tier > Clamp(player.naxALSettings.maxTier, 1, 4) {
      return false;
    };
    if RPGManager.IsItemEquipped(player, data.GetID())
      || GameInstance.GetTransactionSystem(player.GetGame()).HasItemInAnySlot(player, data.GetID())
      || OutfitEquipped(player, data.GetID()) {
      return false;
    };
    let ui: ref<UIScriptableSystem> = UIScriptableSystem.GetInstance(player.GetGame());
    if !IsDefined(ui) || ui.IsItemPlayerFavourite(data.GetID()) {
      return false;
    };
    let record: ref<Item_Record> = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(data.GetID()));
    if !IsDefined(record) || !IsDefined(record.ItemCategory()) {
      return false;
    };
    let category: gamedataItemCategory = record.ItemCategory().Type();
    if NotEquals(category, gamedataItemCategory.Weapon)
      && NotEquals(category, gamedataItemCategory.Clothing)
      && NotEquals(category, gamedataItemCategory.WeaponMod)
      && NotEquals(category, gamedataItemCategory.Part)
      && NotEquals(data.GetItemType(), gamedataItemType.Gen_Junk) {
      return false;
    };
    return RPGManager.CanItemBeDisassembled(player.GetGame(), data.GetID());
  }

  private func Accessible(player: ref<PlayerPuppet>, object: ref<GameObject>, radius: Float) -> Bool {
    if !IsDefined(object)
      || !object.IsAttached()
      || object.IsPlayer()
      || object.IsPlayerStash()
      || object.IsWardrobe()
      || object.IsQuest()
      || object.IsAnyClueEnabled() {
      return false;
    };
    if IsDefined(object as BaseProjectile)
      || IsDefined(object as ProjectileLauncherRound)
      || IsDefined(object as WeaponGrenade)
      || IsDefined(object as InspectableItemObject) {
      return false;
    };
    if !this.WithinRadius(player, object, radius) {
      return false;
    };
    let npc: ref<NPCPuppet> = object as NPCPuppet;
    if IsDefined(npc) {
      return npc.NaxALInventoryAccessible()
        && !npc.IsPlayerCompanion()
        && !npc.IsVendor()
        && !GameObject.IsFriendlyTowardsPlayer(npc)
        && (npc.IsDead() || ScriptedPuppet.IsDefeated(npc) || ScriptedPuppet.IsUnconscious(npc));
    };
    if StatusEffectSystem.ObjectHasStatusEffect(object, t"BaseStatusEffect.NonInteractable") {
      return false;
    };
    let container: ref<gameLootContainerBase> = object as gameLootContainerBase;
    if IsDefined(container) {
      let lockedContainer: ref<gameContainerObjectBase> = object as gameContainerObjectBase;
      if IsDefined(lockedContainer) && lockedContainer.IsLocked(player) {
        return false;
      };
      return container.NaxALUnlocked() && !container.IsDisabled() && !container.IsEmpty();
    };
    let bag: ref<gameLootBag> = object as gameLootBag;
    if IsDefined(bag) {
      return bag.IsContainer();
    };
    let drop: ref<gameItemDropObject> = object as gameItemDropObject;
    if IsDefined(drop) {
      return !drop.IsEmpty();
    };
    if IsDefined(object as gameLootObject) {
      return true;
    };
    let item: ref<ItemObject> = object as ItemObject;
    if IsDefined(item) {
      if item.IsContainer() {
        return true;
      };
      if item.IsConnectedWithDrop() {
        let connectedDrop: ref<gameItemDropObject> = item.GetConnectedItemDrop();
        return IsDefined(connectedDrop) && !connectedDrop.IsEmpty();
      };
      return false;
    };
    return false;
  }

  private func Remember(player: ref<PlayerPuppet>, id: ItemID, previous: Int32, amount: Int32) -> Void {
    let data: ref<gameItemData> = GameInstance.GetTransactionSystem(player.GetGame()).GetItemData(player, id);
    if amount <= 0 || !this.CanScrap(player, data) {
      return;
    };
    for existing in player.naxALPending {
      if Equals(existing.itemID, id) {
        existing.quantity += amount;
        return;
      };
    };
    let pending: ref<PendingScrap> = new PendingScrap();
    pending.itemID = id;
    pending.quantity = amount;
    pending.previousQuantity = previous;
    ArrayPush(player.naxALPending, pending);
  }

  private func TransferInventory(ts: ref<TransactionSystem>, player: ref<PlayerPuppet>, source: ref<GameObject>, budget: Int32) -> Int32 {
    let items: array<wref<gameItemData>>;
    ts.GetItemList(source, items);
    let collected: Int32 = 0;
    let id: ItemID;
    let beforeSource: Int32;
    let afterSource: Int32;
    let previousPlayer: Int32;
    let playerAdded: Int32;
    let sourceRemoved: Int32;
    for data in items {
      if collected >= budget {
        break;
      };
      if this.CanCollectItem(data) {
        id = data.GetID();
        beforeSource = ts.GetItemQuantity(source, id);
        previousPlayer = ts.GetItemQuantity(player, id);
        if beforeSource > 0 && ts.TransferItem(source, player, id, beforeSource, data.GetDynamicTags()) {
          afterSource = ts.GetItemQuantity(source, id);
          playerAdded = Max(0, ts.GetItemQuantity(player, id) - previousPlayer);
          sourceRemoved = Max(0, beforeSource - afterSource);
          this.Remember(player, id, previousPlayer, playerAdded);
          if playerAdded > 0 || sourceRemoved > 0 {
            collected += 1;
          };
        };
      };
    };
    return collected;
  }

  private func CollectDrop(ts: ref<TransactionSystem>, player: ref<PlayerPuppet>, drop: ref<gameItemDropObject>, budget: Int32) -> Int32 {
    let dropItem: ref<ItemObject> = drop.GetItemObject();
    let hadDropItemInInventory: Bool = IsDefined(dropItem) && ts.GetItemQuantity(drop, dropItem.GetItemID()) > 0;
    let collected: Int32 = this.TransferInventory(ts, player, drop, budget);
    if collected >= budget || !IsDefined(dropItem) || dropItem.IsQuest() || !this.CanCollectItem(dropItem.GetItemData()) {
      return collected;
    };
    let id: ItemID = dropItem.GetItemID();
    let beforeDrop: Int32 = ts.GetItemQuantity(drop, id);
    if hadDropItemInInventory && beforeDrop <= 0 {
      return collected;
    };
    let previousPlayer: Int32 = ts.GetItemQuantity(player, id);
    let taken: Bool = false;
    if beforeDrop > 0 {
      taken = ts.TransferItem(drop, player, id, beforeDrop, dropItem.GetItemData().GetDynamicTags());
    };
    if !taken {
      taken = ts.TakeItem(player, dropItem);
    };
    if taken {
      let playerAdded: Int32 = Max(0, ts.GetItemQuantity(player, id) - previousPlayer);
      let sourceRemoved: Int32 = beforeDrop > 0 ? Max(0, beforeDrop - ts.GetItemQuantity(drop, id)) : 1;
      this.Remember(player, id, previousPlayer, playerAdded);
      if playerAdded > 0 || sourceRemoved > 0 {
        collected += 1;
      };
    };
    return collected;
  }

  private func CollectFrom(player: ref<PlayerPuppet>, object: ref<GameObject>, radius: Float, budget: Int32, processedIDs: script_ref<array<EntityID>>, allowOwnerFallback: Bool) -> Int32 {
    if budget <= 0 || !this.Accessible(player, object, radius) {
      return 0;
    };
    let objectID: EntityID = object.GetEntityID();
    if !EntityID.IsDefined(objectID) || ArrayContains(Deref(processedIDs), objectID) {
      return 0;
    };
    ArrayPush(Deref(processedIDs), objectID);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(player.GetGame());
    let itemObject: ref<ItemObject> = object as ItemObject;
    let drop: ref<gameItemDropObject> = object as gameItemDropObject;
    if !IsDefined(drop) && IsDefined(itemObject) && itemObject.IsConnectedWithDrop() {
      drop = itemObject.GetConnectedItemDrop();
      if IsDefined(drop) {
        let dropID: EntityID = drop.GetEntityID();
        if !EntityID.IsDefined(dropID) || ArrayContains(Deref(processedIDs), dropID) {
          return 0;
        };
        ArrayPush(Deref(processedIDs), dropID);
      };
    };
    if IsDefined(drop) {
      return this.CollectDrop(ts, player, drop, budget);
    };
    if IsDefined(itemObject) {
      if itemObject.IsQuest() || !this.CanCollectItem(itemObject.GetItemData()) {
        return 0;
      };
      let inventoryCount: Int32 = this.TransferInventory(ts, player, itemObject, budget);
      if inventoryCount > 0 {
        return inventoryCount;
      };
      let id: ItemID = itemObject.GetItemID();
      let previousPlayer: Int32 = ts.GetItemQuantity(player, id);
      if ts.TakeItem(player, itemObject) {
        let playerAdded: Int32 = Max(0, ts.GetItemQuantity(player, id) - previousPlayer);
        this.Remember(player, id, previousPlayer, playerAdded);
        return 1;
      };
      return 0;
    };
    let collected: Int32 = this.TransferInventory(ts, player, object, budget);
    if collected == 0 && allowOwnerFallback && IsDefined(object as gameLootObject) {
      let owner: wref<GameObject> = object.GetOwner();
      if IsDefined(owner) && NotEquals(owner.GetEntityID(), object.GetEntityID()) {
        collected = this.CollectFrom(player, owner, radius, budget, processedIDs, false);
      };
    };
    return collected;
  }

  private func ScrapPending(player: ref<PlayerPuppet>) -> Int32 {
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(player.GetGame());
    let requests: Int32 = 0;
    let data: ref<gameItemData>;
    let quantity: Int32;
    let action: wref<ObjectAction_Record>;
    for pending in player.naxALPending {
      data = ts.GetItemData(player, pending.itemID);
      if this.CanScrap(player, data) {
        quantity = Min(pending.quantity, Max(0, ts.GetItemQuantity(player, pending.itemID) - pending.previousQuantity));
        action = ItemActionsHelper.GetDisassembleAction(pending.itemID);
        if quantity > 0 && IsDefined(action) && ItemActionsHelper.ProcessItemAction(player.GetGame(), player, data, action.GetID(), true, quantity) {
          requests += quantity;
        };
      };
    };
    ArrayClear(player.naxALPending);
    return requests;
  }

  private func PushCandidate(candidates: script_ref<array<ref<GameObject>>>, seenIDs: script_ref<array<EntityID>>, object: ref<GameObject>) -> Void {
    if !IsDefined(object) {
      return;
    };
    let id: EntityID = object.GetEntityID();
    if EntityID.IsDefined(id) && !ArrayContains(Deref(seenIDs), id) {
      ArrayPush(Deref(seenIDs), id);
      ArrayPush(Deref(candidates), object);
    };
  }

  private func GatherCandidates(game: GameInstance, player: ref<PlayerPuppet>, radius: Float) -> array<ref<GameObject>> {
    let candidates: array<ref<GameObject>>;
    let seenIDs: array<EntityID>;
    let registry: ref<Registry> = GetLootRegistry(game);
    if IsDefined(registry) {
      for tracked in registry.Candidates(game) {
        this.PushCandidate(candidates, seenIDs, tracked);
      };
    };
    let mappinSystem: ref<MappinSystem> = GameInstance.GetMappinSystem(game);
    if IsDefined(mappinSystem) {
      let mappinEntries: array<MappinEntry>;
      let mappin: wref<IMappin>;
      mappinSystem.GetMappinEntries(gamemappinsMappinTargetType.World, mappinEntries);
      for entry in mappinEntries {
        mappin = mappinSystem.GetMappin(entry.id);
        if IsDefined(mappin) && EntityID.IsDefined(mappin.GetEntityID()) {
          this.PushCandidate(candidates, seenIDs, GameInstance.FindEntityByID(game, mappin.GetEntityID()) as GameObject);
        };
      };
    };
    let hud: ref<HUDManager> = GameInstance.GetScriptableSystemsContainer(game).Get(n"HUDManager") as HUDManager;
    if IsDefined(hud) {
      for hudObject in hud.NaxALCandidates(game) {
        this.PushCandidate(candidates, seenIDs, hudObject);
      };
    };
    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.maxDistance = radius;
    query.filterObjectByDistance = true;
    query.ignoreInstigator = true;
    query.includeSecondaryTargets = false;
    let parts: array<TS_TargetPartInfo>;
    let component: ref<TargetingComponent>;
    GameInstance.GetTargetingSystem(game).GetTargetParts(player, query, parts);
    for part in parts {
      component = TS_TargetPartInfo.GetComponent(part);
      if IsDefined(component) {
        this.PushCandidate(candidates, seenIDs, component.GetEntity() as GameObject);
      };
    };
    return candidates;
  }

  public func Tick(player: ref<PlayerPuppet>) -> String {
    if !this.EnsureSettings(player) {
      return "";
    };
    if !player.naxALSettings.enabled || !player.naxALSettings.dismantle {
      ArrayClear(player.naxALPending);
    };
    if !player.naxALSettings.enabled || !this.CanRun(player) {
      // A temporary pause preserves pending dismantle entries for the next active tick.
      return "";
    };
    let requests: Int32 = this.ScrapPending(player);
    let game: GameInstance = player.GetGame();
    let radius: Float = ClampF(player.naxALSettings.radius, 2.0, 30.0);
    let candidates: array<ref<GameObject>> = this.GatherCandidates(game, player, radius);
    let processedIDs: array<EntityID>;
    let collected: Int32 = 0;
    let budget: Int32 = 48;
    for candidate in candidates {
      if collected >= budget {
        break;
      };
      collected += this.CollectFrom(player, candidate, radius, budget - collected, processedIDs, true);
    };
    if collected > 0 || requests > 0 {
      return s"collected stacks=\(collected); dismantle requests=\(requests)";
    };
    return "";
  }

  public func Status(player: ref<PlayerPuppet>) -> String {
    if !this.EnsureSettings(player) {
      return "Load a save to activate Nax AutoLoot.";
    };
    let settings: ref<Settings> = player.naxALSettings;
    let registry: ref<Registry> = GetLootRegistry(player.GetGame());
    let trackedCount: Int32 = IsDefined(registry) ? registry.Count() : 0;
    return s"Nax AutoLoot 1.1.0: enabled=\(settings.enabled), lootInCombat=\(settings.lootInCombat), dismantle=\(settings.dismantle), radius=\(settings.radius) m, highest dismantled tier=\(settings.maxTier), gameplay ready=\(this.CanRun(player)), tracked=\(trackedCount), pending stacks=\(ArraySize(player.naxALPending)).";
  }
}

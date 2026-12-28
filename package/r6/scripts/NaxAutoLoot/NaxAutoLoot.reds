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
  @runtimeProperty("ModSettings.displayName", "On-foot radius (metres)")
  @runtimeProperty("ModSettings.min", "2")
  @runtimeProperty("ModSettings.max", "50")
  @runtimeProperty("ModSettings.step", "1")
  public let radius: Float = 12.0;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Loot while in vehicles")
  public let lootInVehicles: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Vehicle radius (metres)")
  @runtimeProperty("ModSettings.min", "2")
  @runtimeProperty("ModSettings.max", "25")
  @runtimeProperty("ModSettings.step", "1")
  public let vehicleRadius: Float = 10.0;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Collect quest items and containers")
  @runtimeProperty("ModSettings.description", "Disabled by default. Enabling this allows collecting quest-tagged items and containers within the quest radius.")
  public let lootQuestItems: Bool = false;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Collection")
  @runtimeProperty("ModSettings.displayName", "Quest loot radius (metres)")
  @runtimeProperty("ModSettings.min", "2")
  @runtimeProperty("ModSettings.max", "10")
  @runtimeProperty("ModSettings.step", "1")
  public let questRadius: Float = 5.0;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Sources")
  @runtimeProperty("ModSettings.displayName", "Loot containers")
  public let lootContainers: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Sources")
  @runtimeProperty("ModSettings.displayName", "Loot defeated NPCs")
  public let lootBodies: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Sources")
  @runtimeProperty("ModSettings.displayName", "Loot loose items and drops")
  public let lootLooseItems: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Cash and money shards")
  public let lootCash: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Ammo")
  public let lootAmmo: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Crafting components")
  public let lootComponents: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Consumables")
  public let lootConsumables: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Crafting recipes")
  public let lootRecipes: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Junk")
  public let lootJunk: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Jewellery")
  public let lootJewellery: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Skill and cyberware shards")
  public let lootProgressionShards: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Readable and encrypted shards")
  public let lootReadableShards: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Weapons")
  public let lootWeapons: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Broken weapons")
  @runtimeProperty("ModSettings.description", "Disabled by default to avoid native auto-disassembly edge cases on broken drops.")
  public let lootBrokenWeapons: Bool = false;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Iconic items")
  public let lootIconics: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Clothing")
  public let lootClothing: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Weapon attachments (scopes and muzzles)")
  public let lootAttachments: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Weapon and cyberware mods")
  public let lootWeaponMods: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Other items")
  public let lootOtherItems: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Item Filters")
  @runtimeProperty("ModSettings.displayName", "Lowest equipment tier to collect")
  @runtimeProperty("ModSettings.min", "1")
  @runtimeProperty("ModSettings.max", "5")
  @runtimeProperty("ModSettings.step", "1")
  public let minPickupTier: Int32 = 1;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Highlights")
  @runtimeProperty("ModSettings.displayName", "Show loot highlights through walls")
  public let highlightsEnabled: Bool = false;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Highlights")
  @runtimeProperty("ModSettings.displayName", "Highlight blocked or filtered loot")
  public let highlightBlocked: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Highlights")
  @runtimeProperty("ModSettings.displayName", "Highlight radius (metres)")
  @runtimeProperty("ModSettings.min", "5")
  @runtimeProperty("ModSettings.max", "50")
  @runtimeProperty("ModSettings.step", "5")
  public let highlightRadius: Float = 25.0;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Notifications")
  @runtimeProperty("ModSettings.displayName", "Play pickup sound")
  public let lootSound: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Notifications")
  @runtimeProperty("ModSettings.displayName", "Combine identical loot notifications")
  public let combineNotifications: Bool = true;

  @runtimeProperty("ModSettings.mod", "Nax AutoLoot")
  @runtimeProperty("ModSettings.category", "Notifications")
  @runtimeProperty("ModSettings.displayName", "Loot notification hold time (seconds)")
  @runtimeProperty("ModSettings.min", "0")
  @runtimeProperty("ModSettings.max", "6")
  @runtimeProperty("ModSettings.step", "0.5")
  public let notificationHoldSeconds: Float = 2.0;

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
  private let m_highlighted: array<EntityID>;

  private func OnDetach() -> Void {
    ArrayClear(this.m_entities);
    ArrayClear(this.m_highlighted);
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

  public func HighlightedCount() -> Int32 {
    return ArraySize(this.m_highlighted);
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

  public func ApplyHighlight(object: ref<GameObject>, player: ref<PlayerPuppet>, outline: EFocusOutlineType, fill: EFocusForcedHighlightType) -> Void {
    if !IsDefined(object) || !object.IsAttached() || !IsDefined(player) {
      return;
    };
    let id: EntityID = object.GetEntityID();
    if !EntityID.IsDefined(id) {
      return;
    };
    let data: ref<FocusForcedHighlightData> = new FocusForcedHighlightData();
    data.sourceID = player.GetEntityID();
    data.sourceName = n"NaxAutoLoot";
    data.outlineType = outline;
    data.highlightType = fill;
    data.priority = EPriority.Medium;
    data.inTransitionTime = 0.0;
    data.outTransitionTime = 0.25;
    data.isRevealed = true;
    data.isSavable = false;
    GameObject.ForceVisionAppearance(object, data);
    if !ArrayContains(this.m_highlighted, id) {
      ArrayPush(this.m_highlighted, id);
    };
  }

  private func RemoveHighlightOnObject(object: ref<GameObject>, playerID: EntityID) -> Void {
    if !IsDefined(object) || !object.IsAttached() {
      return;
    };
    let data: ref<FocusForcedHighlightData> = new FocusForcedHighlightData();
    data.sourceID = playerID;
    data.sourceName = n"NaxAutoLoot";
    data.outlineType = EFocusOutlineType.INVALID;
    data.highlightType = EFocusForcedHighlightType.INVALID;
    data.priority = EPriority.Medium;
    data.inTransitionTime = 0.0;
    data.outTransitionTime = 0.1;
    data.isRevealed = false;
    data.isSavable = false;
    let evt: ref<ForceVisionApperanceEvent> = new ForceVisionApperanceEvent();
    evt.forcedHighlight = data;
    evt.apply = false;
    object.QueueEvent(evt);
  }

  public func PruneHighlights(game: GameInstance, playerID: EntityID, activeIDs: array<EntityID>) -> Void {
    let retained: array<EntityID>;
    let object: ref<GameObject>;
    for id in this.m_highlighted {
      if ArrayContains(activeIDs, id) {
        ArrayPush(retained, id);
      } else {
        object = GameInstance.FindEntityByID(game, id) as GameObject;
        this.RemoveHighlightOnObject(object, playerID);
      };
    };
    this.m_highlighted = retained;
  }

  public func ClearHighlights(game: GameInstance, playerID: EntityID) -> Void {
    let object: ref<GameObject>;
    for id in this.m_highlighted {
      object = GameInstance.FindEntityByID(game, id) as GameObject;
      this.RemoveHighlightOnObject(object, playerID);
    };
    ArrayClear(this.m_highlighted);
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

public func IsItemIconicData(data: ref<gameItemData>) -> Bool {
  if !IsDefined(data) {
    return false;
  };
  return RPGManager.IsItemIconic(data)
    || data.GetStatValueByType(gamedataStatType.IsItemIconic) > 0.0
    || data.HasTag(n"IconicWeapon")
    || data.HasTag(n"IconicRecipe")
    || data.HasTag(n"Iconic");
}

@addField(PlayerPuppet)
public let naxALSettings: ref<Settings>;

@addField(PlayerPuppet)
public let naxALPending: array<ref<PendingScrap>>;

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  ArrayClear(this.naxALPending);
  if !IsDefined(this.naxALSettings) {
    this.naxALSettings = new Settings();
    ModSettings.RegisterListenerToClass(this.naxALSettings);
  };
  return result;
}

@wrapMethod(PlayerPuppet)
protected cb func OnDetach() -> Bool {
  let registry: ref<Registry> = GetLootRegistry(this.GetGame());
  if IsDefined(registry) {
    registry.ClearHighlights(this.GetGame(), this.GetEntityID());
    if !this.IsReplacer() {
      registry.Clear();
    };
  };
  if IsDefined(this.naxALSettings) {
    ModSettings.UnregisterListenerToClass(this.naxALSettings);
  };
  this.naxALSettings = null;
  ArrayClear(this.naxALPending);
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

@addField(activityLogEntryLogicController)
public let naxALBaseText: String;

@addField(activityLogEntryLogicController)
public let naxALRepeatCount: Int32;

@addField(activityLogEntryLogicController)
public let naxALHoldSeconds: Float;

@addMethod(activityLogEntryLogicController)
public func NaxALTryCombine(text: String, holdSeconds: Float) -> Bool {
  if this.IsAvailable() || this.m_size > Cast<Uint16>(0) || NotEquals(this.naxALBaseText, text) || Equals(text, "") {
    return false;
  };
  this.naxALRepeatCount += 1;
  this.naxALHoldSeconds = holdSeconds;
  let combined: String = s"\(text) (x\(this.naxALRepeatCount))";
  this.m_displayText = combined;
  if IsDefined(this.m_root) {
    this.m_root.SetLetterCase(textLetterCase.UpperCase);
    this.m_root.SetText(combined);
    this.m_root.SetOpacity(1.0);
  };
  this.m_disappearingAnim.Stop();
  let delay: Float = holdSeconds > 0.0 ? holdSeconds : 1.0;
  this.m_disappearingAnim = new inkAnimController();
  this.m_disappearingAnim.Select(this.m_root).Interpolate(n"transparency", 1.0, 0.0).Delay(delay).Duration(0.5).Type(inkanimInterpolationType.Linear).Mode(inkanimInterpolationMode.EasyOut);
  this.m_disappearingAnim.Play();
  this.m_disappearingAnim.RegisterToCallback(inkanimEventType.OnFinish, this, n"OnDisappeared");
  return true;
}

@wrapMethod(activityLogEntryLogicController)
public func SetText(const displayText: script_ref<String>) -> Void {
  this.naxALBaseText = Deref(displayText);
  this.naxALRepeatCount = 1;
  wrappedMethod(displayText);
}

@wrapMethod(activityLogEntryLogicController)
public func Reset() -> Void {
  this.naxALBaseText = "";
  this.naxALRepeatCount = 0;
  wrappedMethod();
}

@wrapMethod(activityLogEntryLogicController)
protected cb func OnStopTyping(proxy: ref<inkAnimProxy>) -> Bool {
  if this.naxALHoldSeconds > 0.0 && IsDefined(this.m_root) {
    this.m_disappearingAnim = new inkAnimController();
    this.m_disappearingAnim.Select(this.m_root).Interpolate(n"transparency", 1.0, 0.0).Delay(this.naxALHoldSeconds).Duration(0.5).Type(inkanimInterpolationType.Linear).Mode(inkanimInterpolationMode.EasyOut);
  };
  return wrappedMethod(proxy);
}

@wrapMethod(activityLogGameController)
public func AddNewEntry(const value: script_ref<String>) -> Void {
  let player: ref<PlayerPuppet> = this.GetPlayerControlledObject() as PlayerPuppet;
  let combine: Bool = IsDefined(player) && IsDefined(player.naxALSettings) && player.naxALSettings.combineNotifications;
  let holdSeconds: Float = IsDefined(player) && IsDefined(player.naxALSettings) ? ClampF(player.naxALSettings.notificationHoldSeconds, 0.0, 6.0) : 0.0;
  let text: String = Deref(value);
  let count: Int32 = inkVerticalPanelRef.GetNumChildren(this.m_panel);
  let i: Int32 = 0;
  let entry: wref<activityLogEntryLogicController>;
  while i < count {
    entry = inkVerticalPanelRef.GetWidget(this.m_panel, i).GetController() as activityLogEntryLogicController;
    if IsDefined(entry) {
      entry.naxALHoldSeconds = holdSeconds;
      if combine && entry.NaxALTryCombine(text, holdSeconds) {
        if this.m_readIndex < this.m_writeIndex {
          this.m_entries[this.m_readIndex % this.m_maxSize] = "";
          this.m_readIndex += 1;
          if this.m_readIndex < this.m_writeIndex {
            this.AddNewEntry(this.m_entries[this.m_readIndex % this.m_maxSize]);
          } else {
            this.m_readIndex = 0;
            this.m_writeIndex = 0;
          };
        };
        return;
      };
    };
    i += 1;
  };
  wrappedMethod(value);
}

public class Runtime extends IScriptable {
  private func EnsureSettings(player: ref<PlayerPuppet>) -> Bool {
    if !IsDefined(player) || !player.IsAttached() {
      return false;
    };
    if !IsDefined(player.naxALSettings) {
      player.naxALSettings = new Settings();
      ModSettings.RegisterListenerToClass(player.naxALSettings);
    };
    return IsDefined(player.naxALSettings);
  }

  private func PostActivityLog(player: ref<PlayerPuppet>, message: String) -> Void {
    if !IsDefined(player) || !player.IsAttached() || Equals(message, "") {
      return;
    };
    let logSystem: ref<ActivityLogSystem> = GameInstance.GetActivityLogSystem(player.GetGame());
    if IsDefined(logSystem) {
      logSystem.AddLog(message);
    };
  }

  public func ToggleEnabled(player: ref<PlayerPuppet>) -> String {
    if !this.EnsureSettings(player) {
      return "";
    };
    player.naxALSettings.enabled = !player.naxALSettings.enabled;
    if !player.naxALSettings.enabled {
      ArrayClear(player.naxALPending);
    };
    let msg: String = player.naxALSettings.enabled ? "Nax AutoLoot: Enabled" : "Nax AutoLoot: Disabled";
    this.PostActivityLog(player, msg);
    return msg;
  }

  public func ToggleHighlights(player: ref<PlayerPuppet>) -> String {
    if !this.EnsureSettings(player) {
      return "";
    };
    player.naxALSettings.highlightsEnabled = !player.naxALSettings.highlightsEnabled;
    if !player.naxALSettings.highlightsEnabled {
      let registry: ref<Registry> = GetLootRegistry(player.GetGame());
      if IsDefined(registry) {
        registry.ClearHighlights(player.GetGame(), player.GetEntityID());
      };
    };
    let msg: String = player.naxALSettings.highlightsEnabled ? "Nax AutoLoot: Highlights ON" : "Nax AutoLoot: Highlights OFF";
    this.PostActivityLog(player, msg);
    return msg;
  }

  public func NotifyPause(player: ref<PlayerPuppet>, paused: Bool) -> Void {
    if !this.EnsureSettings(player) {
      return;
    };
    let msg: String = paused ? "Nax AutoLoot: Paused" : "Nax AutoLoot: Resumed";
    this.PostActivityLog(player, msg);
  }

  public func CanRun(player: ref<PlayerPuppet>) -> Bool {
    if !IsDefined(player) || !player.IsAttached() || player.IsReplacer() || player.IsDead() {
      return false;
    };
    let lootInCombat: Bool = IsDefined(player.naxALSettings) ? player.naxALSettings.lootInCombat : true;
    if !lootInCombat && player.IsInCombat() {
      return false;
    };
    let lootInVehicles: Bool = IsDefined(player.naxALSettings) ? player.naxALSettings.lootInVehicles : true;
    let inVehicle: Bool = IsDefined(GetMountedVehicle(player));
    if inVehicle && !lootInVehicles {
      return false;
    };
    let game: GameInstance = player.GetGame();
    if GameInstance.GetPhotoModeSystem(game).IsPhotoModeActive() {
      return false;
    };
    if GameInstance.GetInteractionManager(game).AreSceneInteractionsBlocked() {
      return false;
    };
    if GameInstance.GetSceneSystem(game).GetScriptInterface().IsRewindableSectionActive() {
      return false;
    };
    if !inVehicle && GameInstance.GetWorkspotSystem(game).IsActorInWorkspot(player) {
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

  private func IsAttachmentType(itemType: gamedataItemType) -> Bool {
    switch itemType {
      case gamedataItemType.Prt_Scope:
      case gamedataItemType.Prt_ShortScope:
      case gamedataItemType.Prt_LongScope:
      case gamedataItemType.Prt_PowerSniperScope:
      case gamedataItemType.Prt_TechSniperScope:
      case gamedataItemType.Prt_ScopeRail:
      case gamedataItemType.Prt_Muzzle:
      case gamedataItemType.Prt_RifleMuzzle:
      case gamedataItemType.Prt_HandgunMuzzle:
        return true;
      default:
        return false;
    };
  }

  private func CanCollectItem(player: ref<PlayerPuppet>, source: ref<GameObject>, data: ref<gameItemData>) -> Bool {
    if !IsDefined(data) || !IsDefined(player) || !IsDefined(player.naxALSettings) {
      return false;
    };
    let settings: ref<Settings> = player.naxALSettings;
    if data.HasTag(n"UnequipBlocked") || data.HasTag(n"TakeAndEquip") {
      return false;
    };
    if data.HasTag(n"Quest") {
      if !settings.lootQuestItems || !IsDefined(source) || !this.WithinRadius(player, source, ClampF(settings.questRadius, 2.0, 10.0)) {
        return false;
      };
    };
    let itemType: gamedataItemType = data.GetItemType();
    if Equals(itemType, gamedataItemType.Wea_HeavyMachineGun) {
      return false;
    };
    if RPGManager.IsItemBroken(data) && !settings.lootBrokenWeapons {
      return false;
    };
    let isIconic: Bool = IsItemIconicData(data);
    if isIconic {
      return settings.lootIconics;
    };
    if Equals(itemType, gamedataItemType.Gen_MoneyShard) || Equals(ItemID.GetTDBID(data.GetID()), t"Items.money") {
      return settings.lootCash;
    };
    if Equals(itemType, gamedataItemType.Con_Ammo) {
      return settings.lootAmmo;
    };
    if Equals(itemType, gamedataItemType.Gen_CraftingMaterial) {
      return settings.lootComponents;
    };
    if data.HasTag(n"Recipe") {
      return settings.lootRecipes;
    };
    if Equals(itemType, gamedataItemType.Gen_Jewellery) || data.HasTag(n"Jewellery") {
      return settings.lootJewellery;
    };
    if Equals(itemType, gamedataItemType.Gen_Junk) {
      return settings.lootJunk;
    };
    if Equals(itemType, gamedataItemType.Con_Skillbook)
      || Equals(itemType, gamedataItemType.CyberwareStatsShard)
      || Equals(itemType, gamedataItemType.CyberwareUpgradeShard) {
      return settings.lootProgressionShards;
    };
    if Equals(itemType, gamedataItemType.Gen_Readable) || Equals(itemType, gamedataItemType.Gen_DataBank) {
      return settings.lootReadableShards;
    };
    let record: ref<Item_Record> = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(data.GetID()));
    let category: gamedataItemCategory = IsDefined(record) && IsDefined(record.ItemCategory()) ? record.ItemCategory().Type() : gamedataItemCategory.Invalid;
    let minTier: Int32 = Clamp(settings.minPickupTier, 1, 5);
    let tier: Int32 = this.Tier(RPGManager.GetItemDataQuality(data));
    if Equals(category, gamedataItemCategory.Consumable)
      || Equals(itemType, gamedataItemType.Con_Edible)
      || Equals(itemType, gamedataItemType.Con_Inhaler)
      || Equals(itemType, gamedataItemType.Con_Injector)
      || Equals(itemType, gamedataItemType.Con_LongLasting) {
      return settings.lootConsumables;
    };
    if Equals(category, gamedataItemCategory.Weapon) {
      return settings.lootWeapons && tier >= minTier;
    };
    if Equals(category, gamedataItemCategory.Clothing) {
      return settings.lootClothing && tier >= minTier;
    };
    if this.IsAttachmentType(itemType) {
      return settings.lootAttachments && tier >= minTier;
    };
    if Equals(category, gamedataItemCategory.WeaponMod) || Equals(category, gamedataItemCategory.Part) {
      return settings.lootWeaponMods && tier >= minTier;
    };
    return settings.lootOtherItems;
  }

  public func CanScrap(player: ref<PlayerPuppet>, data: ref<gameItemData>) -> Bool {
    if !IsDefined(data) || !IsDefined(player.naxALSettings) || !player.naxALSettings.dismantle {
      return false;
    };
    if data.HasTag(n"Quest")
      || data.HasTag(n"UnequipBlocked")
      || data.HasTag(n"Jewellery")
      || Equals(data.GetItemType(), gamedataItemType.Gen_Jewellery)
      || IsItemIconicData(data)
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
      || object.IsAnyClueEnabled() {
      return false;
    };
    if IsDefined(object as BaseProjectile)
      || IsDefined(object as ProjectileLauncherRound)
      || IsDefined(object as WeaponGrenade)
      || IsDefined(object as InspectableItemObject) {
      return false;
    };
    let settings: ref<Settings> = player.naxALSettings;
    let effectiveRadius: Float = radius;
    if object.IsQuest() {
      if !IsDefined(settings) || !settings.lootQuestItems {
        return false;
      };
      effectiveRadius = MinF(radius, ClampF(settings.questRadius, 2.0, 10.0));
    };
    if !this.WithinRadius(player, object, effectiveRadius) {
      return false;
    };
    let npc: ref<NPCPuppet> = object as NPCPuppet;
    if IsDefined(npc) {
      if IsDefined(settings) && !settings.lootBodies {
        return false;
      };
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
      if IsDefined(settings) && !settings.lootContainers {
        return false;
      };
      let lockedContainer: ref<gameContainerObjectBase> = object as gameContainerObjectBase;
      if IsDefined(lockedContainer) && lockedContainer.IsLocked(player) {
        return false;
      };
      return container.NaxALUnlocked() && !container.IsDisabled() && !container.IsEmpty();
    };
    let bag: ref<gameLootBag> = object as gameLootBag;
    if IsDefined(bag) {
      if IsDefined(settings) && !settings.lootLooseItems {
        return false;
      };
      return bag.IsContainer();
    };
    let drop: ref<gameItemDropObject> = object as gameItemDropObject;
    if IsDefined(drop) {
      if IsDefined(settings) && !settings.lootLooseItems {
        return false;
      };
      return !drop.IsEmpty();
    };
    if IsDefined(object as gameLootObject) {
      if IsDefined(settings) && !settings.lootLooseItems {
        return false;
      };
      return true;
    };
    let item: ref<ItemObject> = object as ItemObject;
    if IsDefined(item) {
      if IsDefined(settings) && !settings.lootLooseItems {
        return false;
      };
      if item.IsConnectedWithDrop() {
        let connectedDrop: ref<gameItemDropObject> = item.GetConnectedItemDrop();
        return IsDefined(connectedDrop) && this.Accessible(player, connectedDrop, radius);
      };
      return item.IsContainer();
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
      if this.CanCollectItem(player, source, data) {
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
    let allowQuest: Bool = IsDefined(player.naxALSettings) && player.naxALSettings.lootQuestItems;
    if collected >= budget || !IsDefined(dropItem) || (dropItem.IsQuest() && !allowQuest) || !this.CanCollectItem(player, drop, dropItem.GetItemData()) {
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
        return this.CollectFrom(player, drop, radius, budget, processedIDs, false);
      };
      return 0;
    };
    if IsDefined(drop) {
      return this.CollectDrop(ts, player, drop, budget);
    };
    if IsDefined(itemObject) {
      let allowQuest: Bool = IsDefined(player.naxALSettings) && player.naxALSettings.lootQuestItems;
      if (itemObject.IsQuest() && !allowQuest) || !this.CanCollectItem(player, itemObject, itemObject.GetItemData()) {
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

  private func HasHighlightableLoot(ts: ref<TransactionSystem>, object: ref<GameObject>) -> Bool {
    let items: array<wref<gameItemData>>;
    ts.GetItemList(object, items);
    if ArraySize(items) > 0 {
      return true;
    };
    let drop: ref<gameItemDropObject> = object as gameItemDropObject;
    if IsDefined(drop) {
      return !drop.IsEmpty();
    };
    let item: ref<ItemObject> = object as ItemObject;
    if IsDefined(item) {
      return IsDefined(item.GetItemData());
    };
    return false;
  }

  private func ObjectContainsIconic(ts: ref<TransactionSystem>, object: ref<GameObject>) -> Bool {
    let items: array<wref<gameItemData>>;
    ts.GetItemList(object, items);
    for data in items {
      if IsItemIconicData(data) {
        return true;
      };
    };
    let drop: ref<gameItemDropObject> = object as gameItemDropObject;
    if IsDefined(drop) && IsDefined(drop.GetItemObject()) {
      return IsItemIconicData(drop.GetItemObject().GetItemData());
    };
    let item: ref<ItemObject> = object as ItemObject;
    if IsDefined(item) {
      return IsItemIconicData(item.GetItemData());
    };
    return false;
  }

  private func IsLootCandidateObject(object: ref<GameObject>) -> Bool {
    if !IsDefined(object) || !object.IsAttached() || object.IsPlayer() || object.IsPlayerStash() || object.IsWardrobe() {
      return false;
    };
    if IsDefined(object as BaseProjectile)
      || IsDefined(object as ProjectileLauncherRound)
      || IsDefined(object as WeaponGrenade)
      || IsDefined(object as InspectableItemObject) {
      return false;
    };
    let npc: ref<NPCPuppet> = object as NPCPuppet;
    if IsDefined(npc) {
      return !npc.IsPlayerCompanion()
        && !npc.IsVendor()
        && !GameObject.IsFriendlyTowardsPlayer(npc)
        && (npc.IsDead() || ScriptedPuppet.IsDefeated(npc) || ScriptedPuppet.IsUnconscious(npc));
    };
    return IsDefined(object as gameLootContainerBase)
      || IsDefined(object as gameLootBag)
      || IsDefined(object as gameLootObject)
      || IsDefined(object as ItemObject);
  }

  private func HasCollectibleLoot(player: ref<PlayerPuppet>, ts: ref<TransactionSystem>, object: ref<GameObject>) -> Bool {
    let items: array<wref<gameItemData>>;
    ts.GetItemList(object, items);
    for data in items {
      if this.CanCollectItem(player, object, data) {
        return true;
      };
    };
    let drop: ref<gameItemDropObject> = object as gameItemDropObject;
    if IsDefined(drop) && IsDefined(drop.GetItemObject()) {
      return this.CanCollectItem(player, drop, drop.GetItemObject().GetItemData());
    };
    let item: ref<ItemObject> = object as ItemObject;
    if IsDefined(item) {
      return this.CanCollectItem(player, item, item.GetItemData());
    };
    return false;
  }

  private func UpdateHighlights(game: GameInstance, player: ref<PlayerPuppet>, candidates: array<ref<GameObject>>) -> Void {
    let registry: ref<Registry> = GetLootRegistry(game);
    if !IsDefined(registry) {
      return;
    };
    let settings: ref<Settings> = player.naxALSettings;
    if !settings.highlightsEnabled {
      if registry.HighlightedCount() > 0 {
        registry.ClearHighlights(game, player.GetEntityID());
      };
      return;
    };
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(game);
    let hlRadius: Float = ClampF(settings.highlightRadius, 5.0, 50.0);
    let activeIDs: array<EntityID>;
    let id: EntityID;
    for candidate in candidates {
      if this.IsLootCandidateObject(candidate) && this.WithinRadius(player, candidate, hlRadius) && this.HasHighlightableLoot(ts, candidate) {
        id = candidate.GetEntityID();
        if candidate.IsQuest() || candidate.IsAnyClueEnabled() {
          registry.ApplyHighlight(candidate, player, EFocusOutlineType.QUEST, EFocusForcedHighlightType.QUEST);
          ArrayPush(activeIDs, id);
        } else {
          if this.ObjectContainsIconic(ts, candidate) {
            registry.ApplyHighlight(candidate, player, EFocusOutlineType.IMPORTANT_INTERACTION, EFocusForcedHighlightType.IMPORTANT_INTERACTION);
            ArrayPush(activeIDs, id);
          } else {
            if settings.enabled && this.Accessible(player, candidate, hlRadius) && this.HasCollectibleLoot(player, ts, candidate) {
              registry.ApplyHighlight(candidate, player, EFocusOutlineType.ITEM, EFocusForcedHighlightType.ITEM);
              ArrayPush(activeIDs, id);
            } else {
              if settings.highlightBlocked {
                registry.ApplyHighlight(candidate, player, EFocusOutlineType.HOSTILE, EFocusForcedHighlightType.HOSTILE);
                ArrayPush(activeIDs, id);
              };
            };
          };
        };
      };
    };
    registry.PruneHighlights(game, player.GetEntityID(), activeIDs);
  }

  public func Tick(player: ref<PlayerPuppet>) -> String {
    if !this.EnsureSettings(player) {
      return "";
    };
    let settings: ref<Settings> = player.naxALSettings;
    if !settings.enabled || !settings.dismantle {
      ArrayClear(player.naxALPending);
    };
    let game: GameInstance = player.GetGame();
    if !this.CanRun(player) {
      let registry: ref<Registry> = GetLootRegistry(game);
      if IsDefined(registry) && registry.HighlightedCount() > 0 {
        registry.ClearHighlights(game, player.GetEntityID());
      };
      return "";
    };
    let inVehicle: Bool = IsDefined(GetMountedVehicle(player));
    let lootRadius: Float = inVehicle ? ClampF(settings.vehicleRadius, 2.0, 25.0) : ClampF(settings.radius, 2.0, 50.0);
    let queryRadius: Float = settings.highlightsEnabled ? MaxF(lootRadius, ClampF(settings.highlightRadius, 5.0, 50.0)) : lootRadius;
    if !settings.enabled {
      if settings.highlightsEnabled {
        let hlCandidates: array<ref<GameObject>> = this.GatherCandidates(game, player, queryRadius);
        this.UpdateHighlights(game, player, hlCandidates);
      } else {
        let registry: ref<Registry> = GetLootRegistry(game);
        if IsDefined(registry) && registry.HighlightedCount() > 0 {
          registry.ClearHighlights(game, player.GetEntityID());
        };
      };
      return "";
    };
    let requests: Int32 = this.ScrapPending(player);
    let candidates: array<ref<GameObject>> = this.GatherCandidates(game, player, queryRadius);
    let processedIDs: array<EntityID>;
    let collected: Int32 = 0;
    let budget: Int32 = 48;
    for candidate in candidates {
      if collected >= budget {
        break;
      };
      collected += this.CollectFrom(player, candidate, lootRadius, budget - collected, processedIDs, true);
    };
    if collected > 0 && settings.lootSound {
      GameObject.PlaySoundEvent(player, n"ui_loot_generic");
    };
    this.UpdateHighlights(game, player, candidates);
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
    let highlightedCount: Int32 = IsDefined(registry) ? registry.HighlightedCount() : 0;
    return s"Nax AutoLoot 1.2.0: enabled=\(settings.enabled), lootInCombat=\(settings.lootInCombat), lootInVehicles=\(settings.lootInVehicles), radius=\(settings.radius) m, vehicleRadius=\(settings.vehicleRadius) m, highlights=\(settings.highlightsEnabled) (\(highlightedCount)), dismantle=\(settings.dismantle), maxTier=\(settings.maxTier), gameplay ready=\(this.CanRun(player)), tracked=\(trackedCount), pending stacks=\(ArraySize(player.naxALPending)).";
  }
}

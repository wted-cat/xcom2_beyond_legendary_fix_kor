class X2DLCInfo_CoarsePortalCapture extends X2DownloadableContentInfo;

struct PortalRoster
{
    var XComGameState_AIReinforcementSpawner Spawner;
    var array<name> Units;
};

var private transient array<PortalRoster> PendingRosters;

struct StoryRoster
{
    var XComGameState_MissionSite Site;
    var array<name> Units;
};

var private transient array<StoryRoster> PendingStories;

// The original strategy-load hook checks these events before the normal post-load pass.
static event OnLoadedSavedGameToStrategy()
{
    if (`SecondWaveEnabled('ARFMPerilousYearning'))
    {
        class'CoarseYearningStrategy'.static.RestoreYearningDarkEvents();
    }
}

static function PostEncounterCreation(out name EncounterName, out PodSpawnInfo SpawnInfo, int ForceLevel, int AlertLevel, optional XComGameState_BaseObject SourceObject)
{
    local StoryRoster Roster;
    local X2DLCInfo_CoarsePortalCapture Storage;

    Roster.Site = XComGameState_MissionSite(SourceObject);
    if (Roster.Site == none)
    {
        return;
    }
    switch (Roster.Site.GeneratedMission.Mission.MissionFamily)
    {
        case "GoldenPath1_LW":
        case "GoldenPath2_LW":
        case "GoldenPath3_LW":
        case "GoldenPath4_LW":
            // Preserve the native draw before the Golden Path plugin overwrites optional slots.
            Storage = GetStorage();
            Roster.Units = SpawnInfo.SelectedCharacterTemplateNames;
            Storage.PendingStories.AddItem(Roster);
            break;
    }
}

static private function bool IsOptionalStoryUnit(name UnitName)
{
    switch (UnitName)
    {
        case 'AdventCustodian':
        case 'Mk2_Custodian':
        case 'ExaltedCustodian':
        case 'ExaltedCustodian_Grandmaster':
        case 'DromeDome_Fire':
        case 'DromeDome_Poison':
        case 'DromeDome_Cryo':
        case 'ExaltedPurgeArchbishop':
        case 'ExaltedPurgePriest':
        case 'Muton_Prowler':
            return true;
    }
    return false;
}

static function RestoreMissingStoryUnits(out PodSpawnInfo SpawnInfo, XComGameState_BaseObject SourceObject)
{
    local X2DLCInfo_CoarsePortalCapture Storage;
    local X2CharacterTemplateManager Manager;
    local int Index, Slot;
    local name UnitName;
    local StoryRoster Roster;

    Storage = GetStorage();
    for (Index = Storage.PendingStories.Length - 1; Index >= 0; --Index)
    {
        if (Storage.PendingStories[Index].Site != SourceObject)
        {
            continue;
        }
        Roster = Storage.PendingStories[Index];
        Storage.PendingStories.Remove(Index, 1);
        Manager = class'X2CharacterTemplateManager'.static.GetCharacterTemplateManager();
        // Work backwards so removing an unavailable extra cannot shift an unprocessed slot.
        for (Slot = SpawnInfo.SelectedCharacterTemplateNames.Length - 1; Slot >= 0; --Slot)
        {
            UnitName = SpawnInfo.SelectedCharacterTemplateNames[Slot];
            if (!IsOptionalStoryUnit(UnitName) || Manager.FindCharacterTemplate(UnitName) != none)
            {
                continue;
            }
            if (Slot < Roster.Units.Length && Manager.FindCharacterTemplate(Roster.Units[Slot]) != none)
            {
                SpawnInfo.SelectedCharacterTemplateNames[Slot] = Roster.Units[Slot];
            }
            else
            {
                SpawnInfo.SelectedCharacterTemplateNames.Remove(Slot, 1);
            }
        }
        return;
    }
}

static function bool IsFortressPortal(name Bucket)
{
    switch (Bucket)
    {
        case 'LIST_FinalShowdown_T1RNF':
        case 'LIST_FinalShowdown_T2RNF':
        case 'LIST_FinalShowdown_T3RNF':
        case 'LIST_FinalShowdown_PurgeTeam':
        case 'LIST_FinalShowdown_AvatarTeam':
        case 'LIST_FinalShowdown_DualAvatarTeam':
            return true;
    }
    return false;
}

static function PostReinforcementCreation(out name EncounterName, out PodSpawnInfo Encounter, int ForceLevel, int AlertLevel, optional XComGameState_BaseObject SourceObject, optional XComGameState_BaseObject ReinforcementState)
{
    local XComGameState_BattleData Battle;
    local XComGameState_AIReinforcementSpawner Spawner;
    local X2DLCInfo_CoarsePortalCapture Storage;
    local PortalRoster Roster;

    Battle = XComGameState_BattleData(SourceObject);
    Spawner = XComGameState_AIReinforcementSpawner(ReinforcementState);
    if (Battle == none || Spawner == none || !Spawner.bKismetInitiatedReinforcements
        || Battle.MapData.ActiveMission.sType != "GP_FortressShowdown_LW"
        || Encounter.SelectedCharacterTemplateNames.Length == 0)
    {
        return;
    }

    // SelectPodAtLocation operates on the new state. The callback also receives the
    // original spawner, which still has the requested bucket if native code resolved a variant.
    if (IsFortressPortal(Spawner.SpawnInfo.EncounterID) || IsFortressPortal(EncounterName))
    {
        Roster.Spawner = Spawner;
        Roster.Units = Encounter.SelectedCharacterTemplateNames;
        Storage = GetStorage();
        Storage.PendingRosters.AddItem(Roster);
    }
}

static function RestoreRoster(out PodSpawnInfo Encounter, XComGameState_BaseObject ReinforcementState)
{
    local int Index;
    local X2DLCInfo_CoarsePortalCapture Storage;

    // The two hooks bracket the same synchronous spawner invocation, including nested spawns.
    Storage = GetStorage();
    for (Index = Storage.PendingRosters.Length - 1; Index >= 0; --Index)
    {
        if (Storage.PendingRosters[Index].Spawner == ReinforcementState)
        {
            Encounter.SelectedCharacterTemplateNames = Storage.PendingRosters[Index].Units;
            Storage.PendingRosters.Remove(Index, 1);
            return;
        }
    }
}

static private function X2DLCInfo_CoarsePortalCapture GetStorage()
{
    return X2DLCInfo_CoarsePortalCapture(class'XComEngine'.static.GetClassDefaultObject(class'X2DLCInfo_CoarsePortalCapture'));
}

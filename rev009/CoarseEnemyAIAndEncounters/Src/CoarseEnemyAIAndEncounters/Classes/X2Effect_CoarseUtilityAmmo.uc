class X2Effect_CoarseUtilityAmmo extends ARFM_Effect_UtilityAmmo;

simulated protected function OnEffectAdded(const out EffectAppliedData ApplyEffectParameters, XComGameState_BaseObject kNewTargetState, XComGameState NewGameState, XComGameState_Effect NewEffectState)
{
	local XComGameState_Unit Unit;
	local XComGameState_Item Item;
	local array<XComGameState_Item> Items;

	Unit = XComGameState_Unit(kNewTargetState);
	if (Unit == none || NewGameState == none)
	{
		return;
	}

	// The utility slot can hold a vest and several grenades. Grant the configured bonus once per unit.
	// Calling the parent's single-slot lookup as well could give the same grenade a second bonus.
	Items = Unit.GetAllItemsInSlot(eInvSlot_Utility, NewGameState);
	foreach Items(Item)
	{
		if (Item != none && !Item.bMergedOut && Item.Ammo > 0 && X2GrenadeTemplate(Item.GetMyTemplate()) != none)
		{
			Item = XComGameState_Item(NewGameState.ModifyStateObject(Item.Class, Item.ObjectID));
			Item.Ammo += class'ARFM_Effect_UtilityAmmo'.default.ARFM_SITREP_UtilityAmmo;
			return;
		}
	}
}

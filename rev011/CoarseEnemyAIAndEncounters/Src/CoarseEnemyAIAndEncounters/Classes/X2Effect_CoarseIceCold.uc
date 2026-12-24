class X2Effect_CoarseIceCold extends ARFM_Effect_IceColdPassive;

function GetToHitModifiers(XComGameState_Effect EffectState, XComGameState_Unit Attacker, XComGameState_Unit Target, XComGameState_Ability AbilityState, class<X2AbilityToHitCalc> ToHitType, bool bMelee, bool bFlanking, bool bIndirectFire, out array<ShotModifierInfo> ShotModifiers)
{
	local ShotModifierInfo Modifier;

	if (Attacker != none && Attacker.IsUnitAffectedByEffectName(class'X2StatusEffects'.default.BurningName))
	{
		Modifier.ModType = eHit_Success;
		Modifier.Value = class'ARFM_Effect_IceColdPassive'.default.IceColdAim;
		Modifier.Reason = FriendlyName;
		ShotModifiers.AddItem(Modifier);
	}
}

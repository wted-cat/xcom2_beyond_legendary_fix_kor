class X2AbilityToHitCalc_CoarseYearningDoctrineRoll extends ARFM_AbilityToHit_BrutalityDoctrine;

var private X2AbilityToHitCalc_StatCheck Original;

function RollForAbilityHit(XComGameState_Ability Ability, AvailableTarget Target, out AbilityResultContext Result)
{
	local X2AbilityToHitCalc_CoarseYearningDoctrineRoll Roll;

	// The template is shared. Only this invocation may change the hit threshold of each target.
	Roll = new class'X2AbilityToHitCalc_CoarseYearningDoctrineRoll'(self);
	Roll.Original = self;
	Roll.ResolveTargets(Ability, Target, Result);
}

private function ResolveTargets(XComGameState_Ability Ability, AvailableTarget Target, out AbilityResultContext Result)
{
	super.RollForAbilityHit(Ability, Target, Result);
}

function int GetAttackValue(XComGameState_Ability Ability, StateObjectReference TargetRef)
{
	if (Original == none)
	{
		return super.GetAttackValue(Ability, TargetRef);
	}
	return super.GetAttackValue(Ability, TargetRef) + class'CoarseYearningStatRolls'.static.CardModifier(Ability, TargetRef, Class);
}

function int RollForEffectTier(XComGameState_Ability Ability, StateObjectReference TargetRef, bool bMultiTarget)
{
	// The degree of a successful effect still uses the original stat ratio.
	if (Original != none)
	{
		return Original.RollForEffectTier(Ability, TargetRef, bMultiTarget);
	}
	return super.RollForEffectTier(Ability, TargetRef, bMultiTarget);
}

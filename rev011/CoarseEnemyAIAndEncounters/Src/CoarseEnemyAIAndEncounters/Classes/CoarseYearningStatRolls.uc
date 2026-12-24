class CoarseYearningStatRolls extends Object;

static function Install(X2AbilityTemplateManager Manager)
{
	local array<name> Names;
	local array<X2AbilityTemplate> Variants;
	local X2AbilityTemplate Ability;
	local name Id;

	Manager.GetTemplateNames(Names);
	foreach Names(Id)
	{
		Variants.Length = 0;
		Manager.FindAbilityTemplateAllDifficulties(Id, Variants);
		foreach Variants(Ability)
		{
			Ability.AbilityToHitCalc = WithCardRoll(Ability.AbilityToHitCalc);
			Ability.AbilityToHitOwnerOnMissCalc = WithCardRoll(Ability.AbilityToHitOwnerOnMissCalc);
		}
	}
}

static private function X2AbilityToHitCalc WithCardRoll(X2AbilityToHitCalc Calc)
{
	if (Calc == none)
	{
		return none;
	}
	if (Calc.Class == class'X2AbilityToHitCalc_StatCheck_UnitVsUnit')
	{
		return new(Calc.Outer) class'X2AbilityToHitCalc_CoarseYearningUnitRoll'(Calc);
	}
	if (Calc.Class == class'X2AbilityToHitCalc_PanicCheck')
	{
		return new(Calc.Outer) class'X2AbilityToHitCalc_CoarseYearningPanicRoll'(Calc);
	}
	if (Calc.Class == class'ARFM_AbilityToHit_BrutalityDoctrine')
	{
		return new(Calc.Outer) class'X2AbilityToHitCalc_CoarseYearningDoctrineRoll'(Calc);
	}
	return Calc;
}

static function int CardModifier(XComGameState_Ability Ability, StateObjectReference TargetRef, class<X2AbilityToHitCalc> ToHitType)
{
	local XComGameState_Unit Source, Target;
	local XComGameState_Effect Effect;
	local X2Effect_Persistent Modifier;
	local StateObjectReference Ref;
	local array<ShotModifierInfo> Parts;
	local ShotModifierInfo Part;
	local int Total;

	Source = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(Ability.OwnerStateObject.ObjectID));
	Target = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(TargetRef.ObjectID));
	if (Source == none || Target == none)
	{
		return 0;
	}

	// Only replay the TPY effects omitted by the stat roll. Highlander already shows them in the preview.
	foreach Source.AffectedByEffects(Ref)
	{
		Effect = XComGameState_Effect(`XCOMHISTORY.GetGameStateForObjectID(Ref.ObjectID));
		if (Effect == none || Effect.bRemoved)
		{
			continue;
		}
		switch (Effect.ApplyEffectParameters.EffectRef.SourceTemplateName)
		{
		case 'ARFMPYP_SectoidPsi':
		case 'ARFMPYP_LancerStun':
		case 'ARFMPYP_BerserkerRoll':
		case 'ARFMPYP_MutonRoll':
			Modifier = ARFM_Effect_RollAugment(Effect.GetX2Effect());
			break;
		case 'ARFMPYP_SectoidTeaParty':
			Modifier = ARFM_Effect_SectoidTeaParty(Effect.GetX2Effect());
			break;
		default:
			Modifier = none;
			break;
		}
		if (Modifier != none)
		{
			Modifier.GetToHitModifiersForStatCheck(Effect, Source, Target, Ability, ToHitType, Parts);
		}
	}
	foreach Target.AffectedByEffects(Ref)
	{
		Effect = XComGameState_Effect(`XCOMHISTORY.GetGameStateForObjectID(Ref.ObjectID));
		if (Effect == none || Effect.bRemoved || Effect.ApplyEffectParameters.EffectRef.SourceTemplateName != 'ARFMDESW_PsychicScreens')
		{
			continue;
		}
		Modifier = ARFM_Effect_PsychicScreens(Effect.GetX2Effect());
		if (Modifier != none)
		{
			Modifier.GetToHitAsTargetModifiersForStatCheck(Effect, Source, Target, Ability, ToHitType, Parts);
		}
	}
	foreach Parts(Part)
	{
		if (Part.ModType == eHit_Success)
		{
			Total += Part.Value;
		}
	}
	return Total;
}

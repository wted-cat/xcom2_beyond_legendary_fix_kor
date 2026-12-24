class X2Effect_CoarseAdaptiveEvolution extends ARFM_Effect_AdaptiveEvolution;

function RegisterForEvents(XComGameState_Effect EffectGameState)
{
	local XComGameState_Unit Unit;
	local Object Listener;

	// XComGameState_Effect.OnUnitAttacked removes limited-use damage immunities.
	// This passive needs a counter, including misses, without expiring after the next self buff.
	Listener = EffectGameState;
	Unit = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(EffectGameState.ApplyEffectParameters.TargetStateObjectRef.ObjectID));
	if (Unit != none)
	{
		`XEVENTMGR.RegisterForEvent(Listener, 'UnitAttacked', CountHostileAttack, ELD_OnStateSubmitted, , Unit, , EffectGameState);
	}
}

static private function EventListenerReturn CountHostileAttack(Object EventData, Object EventSource, XComGameState GameState, name EventID, Object CallbackData)
{
	local XComGameState_Unit Unit, Attacker;
	local XComGameStateContext_Ability Context;
	local XComGameState_Effect Effect;
	local XComGameState Pending;

	Unit = XComGameState_Unit(EventSource);
	Effect = XComGameState_Effect(CallbackData);
	if (Unit == none || GameState == none || Effect == none || Unit.ObjectID != Effect.ApplyEffectParameters.TargetStateObjectRef.ObjectID)
	{
		return ELR_NoInterrupt;
	}

	Context = XComGameStateContext_Ability(GameState.GetContext());
	if (Context == none || Context.InputContext.SourceObject.ObjectID == Unit.ObjectID || Context.InterruptionStatus == eInterruptionStatus_Interrupt)
	{
		return ELR_NoInterrupt;
	}
	Attacker = XComGameState_Unit(`XCOMHISTORY.GetGameStateForObjectID(Context.InputContext.SourceObject.ObjectID));
	Effect = XComGameState_Effect(`XCOMHISTORY.GetGameStateForObjectID(Effect.ObjectID));
	if (Attacker == none || !Unit.IsEnemyUnit(Attacker) || Effect == none || Effect.bRemoved)
	{
		return ELR_NoInterrupt;
	}

	Pending = class'XComGameStateContext_ChangeContainer'.static.CreateChangeState("Count attack for Adaptive Evolution");
	Effect = XComGameState_Effect(Pending.ModifyStateObject(class'XComGameState_Effect', Effect.ObjectID));
	++Effect.AttacksReceived;
	`TACTICALRULES.SubmitGameState(Pending);
	return ELR_NoInterrupt;
}

function float GetPreDefaultDefendingDamageModifier_CH(XComGameState_Effect EffectState, XComGameState_Unit SourceUnit, XComGameState_Unit TargetUnit, XComGameState_Ability AbilityState, const out EffectAppliedData ApplyEffectParameters, float CurrentDamage, X2Effect_ApplyWeaponDamage WeaponDamageEffect, XComGameState NewGameState)
{
	// A wounded spawn may have no prior damage record. The parent reads that record and the attacking ability.
	if (EffectState == none || TargetUnit == none || TargetUnit.DamageResults.Length == 0
		|| AbilityState == none || WeaponDamageEffect == none || CurrentDamage <= 0)
	{
		return 0;
	}

	return super.GetPreDefaultDefendingDamageModifier_CH(EffectState, SourceUnit, TargetUnit, AbilityState, ApplyEffectParameters, CurrentDamage, WeaponDamageEffect, NewGameState);
}

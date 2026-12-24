class X2Effect_CoarseRageBait extends ARFM_Effect_RageBait;

function bool PreDeathCheck(XComGameState NewGameState, XComGameState_Unit UnitState, XComGameState_Effect EffectState)
{
	local UnitValue Used;

	if (UnitState == none || (UnitState.GetUnitValue(default.RageBaited, Used) && Used.fValue > 0))
	{
		return false;
	}

	// SYNC_RAND_STATIC(100) yields 0..99. The parent would also roll and accept the threshold itself.
	if (`SYNC_RAND_STATIC(100) >= class'ARFM_Effect_RageBait'.default.RagebaitChance)
	{
		return false;
	}

	UnitState.SetCurrentStat(eStat_HP, 3);
	UnitState.SetUnitFloatValue(default.RageBaited, 1, eCleanup_BeginTacticalChain);
	return true;
}

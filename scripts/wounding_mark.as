class Influence
{
	// Displays influence at the top of the screen when its global
    bool IsGlobal() {return true;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return true;}
	// there seems to be a bug where not displaying the widget prevents future executions of trigger methods, IE GetModifiedDamage_Additive
	bool HasWidget(){return true;}
	
	MonsterFunc@ removeAllOtherMonsters = MonsterFunc(RemoveOtherMarks);
	// Class variable to hold the monster id attached to this mark
	int currentMonsterId = -1;
	
	// Mark influences are pushed with the PushInfluence block
	// Counters are updated with the modify influence block
	// These influences only go on monsters, and we're unable to do it via code
	void Init(BCCGInfluenceInstanceBase@ influenceBase)
	{
		BCCGInfluenceInstanceBase@ existingMark = FindPushedInfluenceByTag("mark", influenceBase.GetLinkedCharacterId());
		BCCGInfluenceInstanceBase@ existingSelfMark = FindPushedInfluenceByTag("wounding_mark", influenceBase.GetLinkedCharacterId());
		
		currentMonsterId = influenceBase.GetLinkedCharacterId();
		
		// Checks if marks exist on this character before removing them from other monsters
		if(existingMark == null){
			BCCGMultiplayerObj@ monsterObj = cast<BCCGMultiplayerObj>(GetObjById(influenceBase.GetLinkedCharacterId()));
			influenceBase.TriggerOwnerEffects(GetDungeon());
            influenceBase.TriggerUsedEffect();
            TriggerInfluenceEffectOnTarget(influenceBase, GetDungeon(), monsterObj);
			
			ForEachMonster(removeAllOtherMonsters);
		}
		else if(existingSelfMark == null){
			// Removes the new mark if a mark exists.
			// The card handles adding to an existing mark
			influenceBase.ForceRemove();
		}
	}
	
	void BeginExecute(BCCGInfluenceExecuteContext@ context, BCCGInfluenceInstanceBase@ influence)
    {
		// Executes only at the end of the player round.
        if(context.m_Turn != BCCGInfluenceTurn::BeginRound)
            return;

        if(context.m_pController.GetRound() <= 1)
            return;
			
		BCCGMultiplayerObj@ monsterObj = cast<BCCGMultiplayerObj>(GetObjById(influence.GetLinkedCharacterId()));
		influence.TriggerOwnerEffects(GetDungeon());
        influence.TriggerUsedEffect();
        TriggerInfluenceEffectOnTarget(influence, GetDungeon(), monsterObj);
    }  
	
	// Triggered when calculating and damaging monster
	// Modifies the damage by the number of marks
	int GetModifiedDamage_Additive(BCCGCardContext@ context, BCCGMultiplayerObj@ target, int original_damage, BCCGInfluenceInstanceBase@ influence){
		if(influence.GetLinkedCharacterId() == GetId(target))
			return original_damage + influence.GetCounter();
		else
			return original_damage;
	}
	
	// Looking to remove the other marks from enemies.
	// We don't want to look for it's own mark because only 1 instance can exist at a time. And theres jank where we delete the previous instance a few ms before adding the new one.
	void RemoveOtherMarks(BCCGMonsterObj@ monster){
		int monsterId = GetId(monster);
		
		if(monsterId != currentMonsterId){
			BCCGInfluenceInstanceBase@ bleedingMarkExists = FindPushedInfluenceByTag("bleeding_mark", monsterId);
			BCCGInfluenceInstanceBase@ arcaneMarkExists = FindPushedInfluenceByTag("arcane_mark", monsterId);
			BCCGInfluenceInstanceBase@ executionersMarkExists = FindPushedInfluenceByTag("executioners_mark", monsterId);
			if(bleedingMarkExists != null) bleedingMarkExists.ForceRemove();
			if(arcaneMarkExists != null) arcaneMarkExists.ForceRemove();
			if(executionersMarkExists != null) executionersMarkExists.ForceRemove();
		}
	}
} 


Influence@ CreateInfluence()
{
    return Influence();
}
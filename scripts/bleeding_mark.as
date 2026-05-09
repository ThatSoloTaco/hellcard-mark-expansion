class Influence
{
	// Displays influence at the top of the screen when its global
    bool IsGlobal() {return true;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return true;}
	// there seems to be a bug where not displaying the widget prevents future executions of trigger methods, IE BeginExecute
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
		BCCGInfluenceInstanceBase@ existingSelfMark = FindPushedInfluenceByTag("bleeding_mark", influenceBase.GetLinkedCharacterId());
		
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
		
		// Executes only at the end of the player round.
        if(context.m_Turn != BCCGInfluenceTurn::EndPlayerRound)
            return;

        if(context.m_pController.GetRound() <= 1)
            return;
		
		int counter = influence.GetCounter();
		if(counter > 0){
			// Controller to make the monster take damage according to the number of marks on a monster.
			BCCGMonsterObj@ monster = cast<BCCGMonsterObj>(GetObjById(influence.GetLinkedCharacterId()));
		
			BCCGMonsterHitController@ damage = BCCGMonsterHitController();
			InitMonsterHitController(damage, counter, 0, BCCGSwistLook::SWIST_LOOK_MISSILE);
			damage.SetActionBegin(monster.GetControllerQueueEndTimestamp());
		
			monster.PushController(damage, false);
		}
		// Decrement the counter
        influence.SetCounter(counter - 1);

        if(influence.GetCounter() <= 0)
        {
            BCCGMultiplayerObj@ owner = GetObjById(influence.GetLinkedCharacterId());
            
            if(!owner.IsOwnedByLocalPlayer())
                return;
			// Removes the mark at 0
            influence.ForceRemove();
        }
    }  
	
	// Looking to remove the other marks from enemies.
	// We don't want to look for it's own mark because only 1 instance can exist at a time. And theres jank where we delete the previous instance a few ms before adding the new one.
	void RemoveOtherMarks(BCCGMonsterObj@ monster){
		int monsterId = GetId(monster);
		
		if(monsterId != currentMonsterId){
			BCCGInfluenceInstanceBase@ woundingMarkExists = FindPushedInfluenceByTag("wounding_mark", monsterId);
			BCCGInfluenceInstanceBase@ arcaneMarkExists = FindPushedInfluenceByTag("arcane_mark", monsterId);
			BCCGInfluenceInstanceBase@ executionersMarkExists = FindPushedInfluenceByTag("executioners_mark", monsterId);
		
			if(woundingMarkExists != null) woundingMarkExists.ForceRemove();
			if(arcaneMarkExists != null) arcaneMarkExists.ForceRemove();
			if(executionersMarkExists != null) executionersMarkExists.ForceRemove();
		}
	}
} 


Influence@ CreateInfluence()
{
    return Influence();
}
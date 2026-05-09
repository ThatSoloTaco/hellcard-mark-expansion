class Influence
{
	
	// Displays influence at the top of the screen when its global
    bool IsGlobal() {return true;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return true;}
	// there seems to be a bug where not displaying the widget prevents future executions of trigger methods, IE OnMonsterKilled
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
		BCCGInfluenceInstanceBase@ existingSelfMark = FindPushedInfluenceByTag("arcane_mark", influenceBase.GetLinkedCharacterId());
		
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
	
	// Triggered when monster dies
	void OnMonsterKilled(BCCGDungeon@ dung, BCCGMonsterObj@ monster, BodDungObj@ killer, BCCGCardContext@ context, BCCGInfluenceInstanceBase@ influence){
		if(influence.GetLinkedCharacterId() == GetId(monster)){
			int mana = (influence.GetCounter()/5) + 1;
			// Controller to give player mana
			BCCGCharacterObj@ character = cast<BCCGCharacterObj>(killer);
			
			BCCGCharacterManaController@ manaController = BCCGCharacterManaController();
			manaController.Init(mana, true);
			manaController.SetPlayedById(GetId(character));
		   
		   character.PushController(manaController);
	   }
	}
	
	// Looking to remove the other marks from enemies.
	// We don't want to look for it's own mark because only 1 instance can exist at a time. And theres jank where we delete the previous instance a few ms before adding the new one.
	void RemoveOtherMarks(BCCGMonsterObj@ monster){
		int monsterId = GetId(monster);
		
		if(monsterId != currentMonsterId){
			BCCGInfluenceInstanceBase@ woundingMarkExists = FindPushedInfluenceByTag("wounding_mark", monsterId);
			BCCGInfluenceInstanceBase@ bleedingMarkExists = FindPushedInfluenceByTag("bleeding_mark", monsterId);
			BCCGInfluenceInstanceBase@ executionersMarkExists = FindPushedInfluenceByTag("executioners_mark", monsterId);

			if(woundingMarkExists != null) woundingMarkExists.ForceRemove();
			if(bleedingMarkExists != null) bleedingMarkExists.ForceRemove();
			if(executionersMarkExists != null) executionersMarkExists.ForceRemove();
		}
	}
} 


Influence@ CreateInfluence()
{
    return Influence();
}
class Influence
{
	// Displays influence at the top of the screen when its global
    bool IsGlobal() {return true;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return true;}
	// there seems to be a bug where not displaying the widget prevents future executions of trigger methods, IE OnMonsterDamage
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
		BCCGInfluenceInstanceBase@ existingSelfMark = FindPushedInfluenceByTag("executioners_mark", influenceBase.GetLinkedCharacterId());
		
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
	
	// Triggers when monster is taking damage
	void OnMonsterDamage(BCCGDungeon@ dung, BCCGMonsterObj@ monster, BodDungObj@ from, s32 absorbed, s32 blocked, DmgDesc@ desc, BCCGInfluenceInstanceBase@ influence){
		
		if(monster.IsDead())
			return;
			
		if(influence.GetLinkedCharacterId() != GetId(monster))
			return;
			
		int currentMarks = influence.GetCounter();
		// Needs over 75 to cull
		// 3% chance to cull at 1 mark, 25% chance to cull at 10 marks. 100% Chance to cull at 375 marks. Might be one of the things I need to tweak after release
		int cullChance = GetRandomInt((currentMarks/5), 75 + (2.5 * currentMarks));
		BCCGCharacterObj@ character = cast<BCCGCharacterObj>(from);
		
		if(cullChance >= 75){
			BCCGMonsterHitController@ damage = BCCGMonsterHitController();
			InitMonsterHitController(damage, 999, GetId(character), BCCGSwistLook::SWIST_LOOK_MISSILE);
			damage.SetActionBegin(monster.GetControllerQueueEndTimestamp());
			damage.SetPlayedById(GetId(character));
		
			monster.PushController(damage, false);
		}
	}
	
	// Looking to remove the other marks from enemies.
	// We don't want to look for it's own mark because only 1 instance can exist at a time. And theres jank where we delete the previous instance a few ms before adding the new one.
	void RemoveOtherMarks(BCCGMonsterObj@ monster){
		int monsterId = GetId(monster);

		if(monsterId != currentMonsterId){
			BCCGInfluenceInstanceBase@ woundingMarkExists = FindPushedInfluenceByTag("wounding_mark", monsterId);
			BCCGInfluenceInstanceBase@ bleedingMarkExists = FindPushedInfluenceByTag("bleeding_mark", monsterId);
			BCCGInfluenceInstanceBase@ arcaneMarkExists = FindPushedInfluenceByTag("arcane_mark", monsterId);
			
			if(woundingMarkExists != null) woundingMarkExists.ForceRemove();
			if(bleedingMarkExists != null) bleedingMarkExists.ForceRemove();
			if(arcaneMarkExists != null) arcaneMarkExists.ForceRemove();

			
		}
	}
} 


Influence@ CreateInfluence()
{
    return Influence();
}
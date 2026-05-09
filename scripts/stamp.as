class Influence{ 
	// Displays influence in the player bar
    bool IsGlobal() {return false;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return true;}
	// there seems to be a bug where not displaying the widget prevents future executions of trigger methods, IE OnMonsterKilled
	bool HasWidget(){return true;}
	
	void BeginExecute(BCCGInfluenceExecuteContext@ context, BCCGInfluenceInstanceBase@ influence)
    {
		// Only executes at the end of the player round.
        if(context.m_Turn != BCCGInfluenceTurn::EndPlayerRound)
            return;

        if(context.m_pController.GetRound() <= 1)
            return;
			
		int characterId = influence.GetLinkedCharacterId();
		
		// Get any instances of stamps on a player and check if the artifact exists
		BCCGInfluenceInstanceBase@ stampCollectionInfluence = FindPushedInfluenceByTag("stamp_collection", characterId);
		BCCGInfluenceInstanceBase@ woundingStamp = FindPushedInfluenceByTag("wounding_stamp", characterId);
		BCCGInfluenceInstanceBase@ arcaneStamp = FindPushedInfluenceByTag("arcane_stamp", characterId);
		BCCGInfluenceInstanceBase@ executionersStamp = FindPushedInfluenceByTag("executioners_stamp", characterId);
		BCCGInfluenceInstanceBase@ bleedingStamp = FindPushedInfluenceByTag("bleeding_stamp", characterId);
		
		// Sees how many types of stamps the player is currently using. Most of the time it should be 0 or 1
		int stampCount = 0;
		if(woundingStamp != null) stampCount += 1;
		if(arcaneStamp != null) stampCount += 1;
		if(executionersStamp != null) stampCount += 1;
		if(bleedingStamp != null) stampCount += 1;
		
		// if the artifact doesn't exist decrement stamps as usual. If there are multiple stamps calculate how many additional counters to decrement by.
		if(stampCollectionInfluence == null){
			int counter = influence.GetCounter();
			influence.SetCounter(counter - 1);
		}
		else if(stampCount > 1){
			int counter = influence.GetCounter();
			influence.SetCounter(counter - (stampCount - 1));
		}
		
		// Cleaning up stamps with 0 or less counters.
		if(influence.GetCounter() <= 0)
		{
			BCCGMultiplayerObj@ owner = GetObjById(characterId);
				
			if(!owner.IsOwnedByLocalPlayer())
				return;
			influence.ForceRemove();
		}
    }
}

Influence@ CreateInfluence()
{
    return Influence();
}
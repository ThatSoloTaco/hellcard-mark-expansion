class Influence
{
	
	// Displays influence at the top of the screen when its global
    bool IsGlobal() {return false;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return true;}
	//there seems to be a bug where not displaying the counter prevents future executions of trigger methods, IE BeginExecute
	bool HasWidget(){return true;}
	
	MonsterFunc@ searchForMark = MonsterFunc(SearchForMarkExists);
    
	void BeginExecute(BCCGInfluenceExecuteContext@ context, BCCGInfluenceInstanceBase@ influence)
    {
		// Only executes during the start of the round
		if(context.m_Turn != BCCGInfluenceTurn::BeginRound)
            return;

        if(context.m_pController.GetRound() <= 1)
            return;
		
		// Executes a function on each monster in the dungeon.
		ForEachMonster(searchForMark);
    }
	
	// Looks for any monsters with a mark tag to increment that counter
	void SearchForMarkExists(BCCGMonsterObj@ monster) {
        if(monster == null)
            return;
    
        if(monster.IsDead() || monster.IsDying())
            return;
			
		int monId = GetId(monster);
		BCCGInfluenceInstanceBase@ markInfl = FindPushedInfluenceByTag("mark", monId);
		// Increments the counter of the mark that exists.
		if(markInfl != null) markInfl.SetCounter(markInfl.GetCounter() + 1);
	}
} 


Influence@ CreateInfluence()
{
    return Influence();
}
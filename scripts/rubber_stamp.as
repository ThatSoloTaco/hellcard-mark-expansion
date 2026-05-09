class Influence{ 
	// Influence only effects the current character. Displays in the player bar.
	bool IsGlobal(){return false;}
	
	// Show the additionalMarker when theres a widget
    bool ShouldDisplayCounter() {return true;}
	// there seems to be a bug where not displaying the widget prevents future executions of trigger methods, IE OnMonsterKilled
	bool HasWidget(){return true;}
	
	// Character ID that has the influence
	int characterId = -1;
	
	// Counter for how many extra stamps to add
	int additionalMark = 0;
	
	void Init(BCCGInfluenceInstanceBase@ influenceBase)
	{
		characterId = influenceBase.GetLinkedCharacterId();
		additionalMark = influenceBase.GetCounter();
		Print("LOG   ");
	}
	
	// Triggers when a monster dies with this mark.
	void OnMonsterKilled(BCCGDungeon@ dung, BCCGMonsterObj@ monster, BodDungObj@ killer, BCCGCardContext@ context, BCCGInfluenceInstanceBase@ influence){
		Print("KILL?");
		// Checks if stamp_collection exists, one of the teaser artifacts for the next release. There will be about 4-5 new ones around marks.
		BCCGInfluenceInstanceBase@ stampCollectionInfluence = FindPushedInfluenceByTag("stamp_collection", characterId);
	
		BCCGCharacterObj@ character = cast<BCCGCharacterObj>(GetObjById(characterId));
		
		// Checks if the dead monster has a mark. If it does give it a stamp
		int monsterId = GetId(monster);
		BCCGInfluenceInstanceBase@ markExists = FindPushedInfluenceByTag("mark", monsterId);
		Print("Mark Exists? " + (markExists != null));
		if(markExists != null) {
			
			string stampType = GetStampForMark(monsterId);
			BCCGInfluenceInstanceBase@ existingStampStack = FindPushedInfluenceByTag(stampType,  characterId);
			Print("Exists? " + (existingStampStack != null) + " " (markExists != null) + " " + stampType);
			 if(existingStampStack != null && stampType != ""){
				Print("Yes " + stampType + " " + additionalMark + " " + existingStampStack.GetCounter());
				int stampSize = existingStampStack.GetCounter() + additionalMark;
				PushStamp(character, stampType, stampSize);
			}
			else{
				Print("No " + stampType + " " + additionalMark + " " + markExists.GetCounter());
				PushStamp(character, stampType, markExists.GetCounter() + additionalMark);
			}
			
			// Remove other stamps than this type when the player doesn't have stamp collection
			if(stampCollectionInfluence == null){
				RemoveOtherStamps(stampType);
			}
		}
	}
	
	void PushStamp(BCCGCharacterObj@ character, string stampType, int additionalMarker){
		BCCGInfluenceClass@ stampInfl = FindInfluence(stampType);
		BCCGInfluenceInstanceBase@ stamp = CreateInfluenceInstance(stampInfl, GetId(character));
		Print("WEIRD: " + stampType + " " + stamp.GetCounter() + " " + additionalMarker);
		stamp.SetCounter(additionalMarker);
		PushInfluence(GetDungeon(), stamp, character);
		Release(stamp);
	}
	
	// Removes the other stamps in the player collection.
	void RemoveOtherStamps(string currentStamp){
		BCCGInfluenceInstanceBase@ arcaneMarkExists = FindPushedInfluenceByTag("arcane_stamp", characterId);
		BCCGInfluenceInstanceBase@ woundingMarkExists = FindPushedInfluenceByTag("wounding_stamp", characterId);
		BCCGInfluenceInstanceBase@ bleedingMarkExists = FindPushedInfluenceByTag("bleeding_stamp", characterId);
		BCCGInfluenceInstanceBase@ executionersMarkExists = FindPushedInfluenceByTag("executioners_stamp", characterId);
		BCCGInfluenceInstanceBase@ markExists = FindPushedInfluenceByTag("mark_stamp", characterId);
		
		if(arcaneMarkExists != null && currentStamp != "arcane_stamp") arcaneMarkExists.ForceRemove();
		if(woundingMarkExists != null && currentStamp != "wounding_stamp") woundingMarkExists.ForceRemove();
		if(bleedingMarkExists != null && currentStamp != "bleeding_stamp") bleedingMarkExists.ForceRemove();
		if(executionersMarkExists != null && currentStamp != "executioners_stamp") executionersMarkExists.ForceRemove();

		if(markExists != null && currentStamp != "mark_stamp") markExists.ForceRemove();
	}
	
	// Return stamp tag name based on the monster id
	string GetStampForMark(int monsterId){
		BCCGInfluenceInstanceBase@ arcaneMarkExists = FindPushedInfluenceByTag("arcane_mark", monsterId);
		BCCGInfluenceInstanceBase@ woundingMarkExists = FindPushedInfluenceByTag("wounding_mark", monsterId);
		BCCGInfluenceInstanceBase@ bleedingMarkExists = FindPushedInfluenceByTag("bleeding_mark", monsterId);
		BCCGInfluenceInstanceBase@ executionersMarkExists = FindPushedInfluenceByTag("executioners_mark", monsterId);
		BCCGInfluenceInstanceBase@ markExists = FindPushedInfluenceByTag("mark", monsterId);
		
		if(arcaneMarkExists != null) return "arcane_stamp";
		if(woundingMarkExists != null) return "wounding_stamp";
		if(bleedingMarkExists != null) return "bleeding_stamp";
		if(executionersMarkExists != null) return "executioners_stamp";
		if(markExists != null) return "mark_stamp";
		return "";
	}
}
Influence@ CreateInfluence()
{
    return Influence();
}
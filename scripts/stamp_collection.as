class Influence
{
	
	// Displays influence at the top of the screen when its global
    bool IsGlobal() {return false;}
	// Show the counter when theres a widget
    bool ShouldDisplayCounter() {return false;}
	//there seems to be a bug where not displaying the counter prevents future executions of trigger methods, IE BeginExecute
	bool HasWidget(){return true;}

} 


Influence@ CreateInfluence()
{
    return Influence();
}
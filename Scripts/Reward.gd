extends Node

enum RewardResult {FULL , GOOD , ALREADY}
var last_reward : RewardResult 

func reward(pnj : String, objet : String , amount : int) -> RewardResult:
	var flag_name = "recompense" +"." + pnj +"." + objet 
	if GameState.get_flag_status(flag_name):
		last_reward = RewardResult.ALREADY
		return  RewardResult.ALREADY
	if !InventoryManager.give_item(objet , amount):
		last_reward = RewardResult.FULL
		return  RewardResult.FULL
	GameState.write_flag(flag_name, true)
	last_reward = RewardResult.GOOD
	return RewardResult.GOOD

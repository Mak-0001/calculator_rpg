extends AbilityScript;

#Parametry (ability.extra):
#time_limit - ile sekund na rozwiązanie
#fast_time - jeśli rozwiążesz w tylu sekundach lub szybciej -> fast_multiplier
#multiplier / fast_multiplier - mnożnik obrażeń
#rounds - na ile kolejnych rund działa bonus
static func main(source: Ability) -> int:
	var user: Entity = BattleMenager.nodes_in_battle[BattleMenager.turn_index];
	var time_limit: float = source.extra.get("time_limit", 10.0);
	var fast_time: float = source.extra.get("fast_time", time_limit / 2.0);
	var normal_mult: float = source.extra.get("multiplier", 1.5);
	var fast_mult: float = source.extra.get("fast_multiplier", 2.0);
	var rounds: int = source.extra.get("rounds", 3);

	if(BattleMenager.arena_node == null):
		return ability_type.SPECIAL;

	var challenge := MathChallenge.new();
	challenge.time_limit = time_limit;
	BattleMenager.arena_node.add_child(challenge);
	var result: Dictionary = await challenge.finished;

	#walka mogła się skończyć w międzyczasie
	if(not is_instance_valid(user)):
		return ability_type.SPECIAL;

	if(not result.get("success", false)):
		BattleMenager.add_battle_log(TranslationServer.translate("MATH_FAIL"));
		return ability_type.SPECIAL;

	var elapsed: float = result.get("elapsed", time_limit);
	var mult: float = fast_mult if elapsed <= fast_time else normal_mult;
	user.apply_damage_boost(mult, rounds);
	BattleMenager.add_battle_log(
		TranslationServer.translate("MATH_BOOST_ON").format({"mult": str(mult), "rounds": rounds})
	);
	return ability_type.SPECIAL;

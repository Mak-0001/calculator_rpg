extends Node

signal end_of_current_action;

var arena: String = "res://scenes/world/arena.tscn";
var arena_node: CanvasLayer;
var progress: Array = [];

#var player_res: Resource;
var nodes_in_battle: Array[Entity];
#var enemy_res: EnemyFileResource;

enum WHOSE_TURN {PLAYER = 0, ENEMY = 1, OTHER = -1, NONE = -2};
var turn_of: WHOSE_TURN = WHOSE_TURN.NONE:
	set(value):
		turn_of = value;
		if(arena_node):
			(arena_node.turn_banner as Label).text = WHOSE_TURN.keys()[turn_of];
var turn_index: int:
	set(value):
		value = value % (len(nodes_in_battle) if len(nodes_in_battle) != 0 else 1);
		if(value == 0 or value == -1):
			turn_of = value as WHOSE_TURN;
			if(value == 0):
				SignalBus.next_turn.emit();
		elif(value > 0):
			turn_of = 1 as WHOSE_TURN;
		else:
			turn_of = WHOSE_TURN.NONE;
		turn_index = value;
		#| dodane przez Klaudiusza
		#V
		if(len(nodes_in_battle) > 0 and is_instance_valid(nodes_in_battle[value])):
			nodes_in_battle[value].block = 0;

enum BATTLE_STATE {LOADING = 0, IN_PROGRESS = 1, OFF = -1};
var state_of_battle: BATTLE_STATE;

var escapeAllowed: bool = true;

func _on_ready() -> void:
	SignalBus.battle_to_start.connect(start_battle);
	SignalBus.battle_to_end.connect(func(): 
		await end_of_current_action;
		nodes_in_battle.clear();
		turn_of = WHOSE_TURN.NONE;
		state_of_battle = BATTLE_STATE.OFF;
		escapeAllowed = true;
		set_process(false);
	);
	SignalBus.end_my_turn.connect(func(): 
		await end_of_current_action;
		turn_index+=1;
		#await get_tree().create_timer(1).timeout;
		set_process(true);
	);
	SignalBus.next_turn.connect(func():
		#print("===END OF TURN===");
		add_battle_log("===" + tr("END_OF_ROUND") + "===");
		await get_tree().create_timer(0.2).timeout;
		for ent in nodes_in_battle:
			ent.action_count += ent.actions_per_turn;
			ent.tick_boost();
		SignalBus.update_battle_info.emit();
		)
	SignalBus.update_players_btns.connect(func():
		if(arena_node):
			arena_node.update_btns();
		)

func go_to_battle() -> void:
	
	TransitionScript.fade_in(Color(0,0,255));
	await TransitionScript.fade_in_complete;
	var state = ResourceLoader.load_threaded_request(arena, "", true);
	
	if state == OK:
		state_of_battle = BATTLE_STATE.LOADING;
		set_process(true);
	
func _process(_delta: float) -> void:
	if(state_of_battle == BATTLE_STATE.IN_PROGRESS):
		if(turn_of != WHOSE_TURN.PLAYER):
			set_process(false);
			await get_tree().create_timer(1).timeout;
			if (state_of_battle == BATTLE_STATE.IN_PROGRESS):
				handle_single_turn(nodes_in_battle[turn_index].my_turn(), 0);
				set_process(true);
	
	if(state_of_battle == BATTLE_STATE.LOADING):
		var load_status = ResourceLoader.\
			load_threaded_get_status(arena, progress);
		match load_status:
			ResourceLoader.THREAD_LOAD_INVALID_RESOURCE, ResourceLoader.THREAD_LOAD_FAILED:
				set_process(false);
				state_of_battle = BATTLE_STATE.OFF;
			ResourceLoader.THREAD_LOAD_LOADED:
				var loaded = ResourceLoader.load_threaded_get(arena);
				if loaded:
					var scene = loaded as PackedScene
					if scene:
						var instance = scene.instantiate()
						get_tree().current_scene.add_child(instance)
						SignalBus.battle_started.emit();

func start_battle(_enemy: Enemy):
	nodes_in_battle.append(GameMenager.playerNode);
	nodes_in_battle.append(_enemy);
	if(_enemy.aligment == Enemy.ALIGMENT.TOTAL_AGGRESSIVE):
		escapeAllowed = false;
	for i in nodes_in_battle:
		i.action_count = 0;
		i.clear_boost();
	turn_of = WHOSE_TURN.PLAYER;
	turn_index = 0;
	go_to_battle();

func arena_ready(arena_node_temp: CanvasLayer):
	arena_node = arena_node_temp as Arena;
	(arena_node.turn_banner as Label).text = WHOSE_TURN.keys()[turn_of];
	arena_node.set_battlefield(
		GameMenager.playerNode, 
		nodes_in_battle.slice(1,len(nodes_in_battle))
	);
	state_of_battle = BATTLE_STATE.IN_PROGRESS;
	set_process(true);


func handle_single_turn(_ability: Callable, target_ind: int):
	var attacker: Entity = nodes_in_battle[turn_index];
	#await, bo umiejętność może być asynchroniczna (np. czeka na rozwiązanie zadania)
	var output = await _ability.call();
	if(output >= 0):
		if(is_instance_valid(attacker) and attacker.damage_multiplier != 1.0):
			var boosted: int = roundi(output * attacker.damage_multiplier);
			add_battle_log("x" + str(attacker.damage_multiplier) + ": " + str(output) + " -> " + str(boosted));
			output = boosted;
		deal_damage_to(target_ind, output);
	SignalBus.update_battle_info.emit();
	if(nodes_in_battle[turn_index].action_count == 0 or output == AbilityScript.ability_type.SKIP_TURN):
		SignalBus.end_my_turn.emit();
	self.end_of_current_action.emit();


func deal_damage_to(target_index: int, damage: int) -> void:
	var target: Entity = nodes_in_battle[target_index];
	target.take_damage(damage);

func add_battle_log(ab_name: String, text: String=""):
	if(arena_node):
		arena_node.add_log(tr(ab_name) + text);

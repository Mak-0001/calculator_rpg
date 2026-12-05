extends Entity;

class_name Enemy;


@export var enemy_res_file: EnemyFileResource:
	set(value):
		enemy_res_file = value;
		max_health = enemy_res_file.max_health
		current_health = enemy_res_file.max_health
		actions_per_turn = enemy_res_file.actions_per_turn;
		max_actions = enemy_res_file.max_action;
		grass_val = enemy_res_file.grass_value;
		connect_icon_texture(enemy_res_file.battle_image);
@export var aligment: ALIGMENT;

var grass_val: int;

func start_battle() -> void:
	SignalBus.battle_to_start.emit(
		self
	);

func my_turn() -> Callable:
	if(len(ability_list) <= 0 or action_count < min_cost_ability):
		return empty_turn;
	var att_ind: int = randi_range(0, len(ability_list) - 1);
	for i in len(ability_list):
		if(!ability_list[(att_ind + 1) % len(ability_list)]):
			return empty_turn;
		if(ability_list[(att_ind + 1) % len(ability_list)].ability_cost <= action_count):
			att_ind = (att_ind + 1) % len(ability_list);
			break;
	action_count -= ability_list[att_ind].ability_cost;
	return ability_list[att_ind].ability_main;

func die():
	SignalBus.battle_to_end.emit();
	get_tree().current_scene.grass_overwhelmed -= grass_val;
	BattleMenager.add_battle_log(enemy_res_file.enemy_name + " died");
	queue_free();

func connect_interaction(area: InteractArea):
	match aligment:
		ALIGMENT.FRIENDLY:
			pass
		ALIGMENT.NEUTRAL:
			area.player_entered.connect(area.interact_label_show);
			area.interact_now.connect(start_battle);
		ALIGMENT.AGGRESIVE:
			area.player_interact.connect(start_battle);
		ALIGMENT.TOTAL_AGGRESSIVE:
			area.player_interact.connect(start_battle);
			BattleMenager.escapeAllowed = false;


func _on_ready() -> void:
	pass # Replace with function body.

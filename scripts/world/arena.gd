extends CanvasLayer
class_name Arena

@onready var player_options: GridContainer = %PlayerOptions
@onready var turn_banner: Label = %turn_banner
@onready var battle_tag: RichTextLabel = %battleTag

var player: PlayerMain;
var enemy: Enemy;

var banners: Array[Control];
var volunteers: Array[Entity];#0: player, 1..: [enemy]

var btn_costs: Array[int];

func _on_ready() -> void:
	banners.append(%FramePlayer);
	banners.append(%FrameEnemy);
	BattleMenager.arena_ready(self);
	#BattleMenager.set_battlefield();
	SignalBus.battle_started.connect(battle_start);
	SignalBus.battle_to_end.connect(battle_end);
	SignalBus.update_battle_info.connect(update_banner)
	battle_tag.text = "===" + tr("BATTLE_STARTED") + "===";
	self.layer = 0;

func battle_start():
	pass

func battle_end():
	visible = false;
	queue_free();


func set_battlefield(player_temp: PlayerMain, enemy_temp: Array[Entity]):
	#player = player_temp;
	#enemy = enemy_temp;
	volunteers.append(player_temp);
	volunteers.append_array(enemy_temp);
	TransitionScript.show_folder((volunteers[1] as Enemy).enemy_res_file.enemy_name);

	for i in range(len(volunteers)):
		render_battle_profile(i);
	update_banner();
	update_btns();
	await get_tree().create_timer(0.5).timeout;
	TransitionScript.fade_out(Color(0,0,255));
	await TransitionScript.fade_out_complete;
	self.layer = 1;

func render_battle_profile(i: int):
	#var container: Control = %FramePlayer if entit is PlayerMain else %FrameEnemy;
	#var container: Control = banners[i];
	var entit: Entity = volunteers[i];
	
	if(entit is PlayerMain):
		var btn_temp: Button;
		for ab in entit.ability_list:
			btn_temp = Button.new();
			btn_temp.text = tr(ab.ability_name) + "[" + str(ab.ability_cost) + "]";
			player_options.add_child(btn_temp);
			btn_temp.pressed.connect(func():
				if BattleMenager.turn_of == 0:
					volunteers[0].action_count -= ab.ability_cost;
					BattleMenager.handle_single_turn(ab.ability_main, 1);
			);
			btn_costs.append(ab.ability_cost);
		btn_temp = Button.new();
		btn_temp.text = tr("SKIP_TURN");
		player_options.add_child(btn_temp);
		btn_temp.pressed.connect(func():
			if BattleMenager.turn_of == 0:
				BattleMenager.handle_single_turn(volunteers[0].empty_turn, 0)
		);
		btn_costs.append(0);
		for btn in player_options.get_children():
			(btn as Button).theme = preload("res://resources/ui/btn_battle.tres");

func update_banner() -> void:
	var container: Control;
	var entit: Entity;
	
	for i in range(len(volunteers)):
		container = banners[i];
		entit = volunteers[i];
		
		var sprite = container.find_child("sprite");
		var label = container.find_child("HBoxContainer").find_child("label");
		var actions = container.find_child("HBoxContainer").find_child("actions");
		
		sprite.texture = load(entit.icon_path);
		label.text = "Health:{cur_hp}/{max_hp}".format({"cur_hp": entit.current_health, "max_hp": entit.max_health});
		if(entit.block > 0):
			label.text += " Block:" + str(entit.block);
		if(entit.damage_multiplier != 1.0):
			label.text += " Dmg x" + str(entit.damage_multiplier) + " (" + str(entit.boost_rounds_left) + ")";
		actions.text = "{cur_act}/{max_act}".format({"cur_act": entit.action_count, "max_act": entit.max_actions});

func add_log(text: String):
	battle_tag.newline();
	battle_tag.append_text(text);

func update_btns():
	var temp_btns: Array[Node] = player_options.get_children() ;
	for i in range(len(temp_btns)):
		if(i == 0 and !BattleMenager.escapeAllowed):
			(temp_btns[0] as Button).set_deferred("disabled", true);
			continue
		temp_btns[i].set_deferred("disabled",btn_costs[i] > GameMenager.playerNode.action_count);

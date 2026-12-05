extends Entity;
class_name PlayerMain;
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D;

#region enums
enum POSS_DIRECTION {Up, Right, Down, Left, NONE};
#endregion
#region stałe
const MAX_SPEED := 80.00;

#endregion
var curr_direction : POSS_DIRECTION;
var can_interact: bool = true;

#region basics
func _on_ready() -> void:
	connect_icon_path("res://assets/sprites/kalki_battle.png");
	GameMenager.playerNode = self;
	SignalBus.room_changed.connect(enter_room);
	SignalBus.battle_to_start.connect(battle_ready);
	SignalBus.battle_to_end.connect(battle_over);
	actions_per_turn = 3;
	max_actions = 4;

func _on_tree_exited() -> void:
	GameMenager.playerNode = null;

func _physics_process(_delta: float) -> void:
	anim_play();
	
	var left_right_vec := Input.get_axis("left","right");
	var down_up_vec := Input.get_axis("up", "down");
	
	if(left_right_vec != 0):
		velocity.x = MAX_SPEED * left_right_vec;
		velocity.y = 0;
		curr_direction = POSS_DIRECTION.Right if left_right_vec > 0 else POSS_DIRECTION.Left;
	elif(down_up_vec != 0):
		velocity.y = MAX_SPEED * down_up_vec;
		velocity.x = 0;
		curr_direction = POSS_DIRECTION.Down if down_up_vec > 0 else POSS_DIRECTION.Up;
	else:
		velocity = Vector2.ZERO;
		curr_direction = POSS_DIRECTION.NONE;
	move_and_slide();

func enter_room(pos:Vector2, dir: int) -> void:
	global_position = pos;
	curr_direction = dir as POSS_DIRECTION;
#endregion

#region animations
func anim_play() -> void:
	if(velocity == Vector2.ZERO):
		animated_sprite_2d.pause()
		#oparte na wektorze ruchu
		#if(velocity.x != 0):
			#animated_sprite_2d.play("side")
			#animated_sprite_2d.flip_h = velocity.x < 0;
		#else:
			#if(velocity.y > 0):
				#animated_sprite_2d.play("forward");
			#else:
				#animated_sprite_2d.play("backward");
		#oparte na kierunku
	match curr_direction:
		POSS_DIRECTION.Down:
			animated_sprite_2d.play("forward");
			animated_sprite_2d.flip_h = false;
		POSS_DIRECTION.Up:
			animated_sprite_2d.play("backward");
			animated_sprite_2d.flip_h = false;
		POSS_DIRECTION.Right:
			animated_sprite_2d.play("side");
			animated_sprite_2d.flip_h = false;
		POSS_DIRECTION.Left:
			animated_sprite_2d.play("side");
			animated_sprite_2d.flip_h = true;
		_:
			pass;

#endregion
#region battle
func battle_ready(_enemy):
	self.can_interact = false;
	self.set_physics_process(false);
	velocity = Vector2.ZERO;
	anim_play();

func battle_over():
	self.can_interact = true;
	self.set_physics_process(true);

func actions_changed():
	SignalBus.update_players_btns.emit();

#endregion
#region health
func die() -> void:
	SignalBus.battle_to_end.emit();
	if(GameMenager.game_mode == GameMenager.modes.ONE_LIFE):
		GameMenager.show_story(2);
	else:
		current_health = max_health;

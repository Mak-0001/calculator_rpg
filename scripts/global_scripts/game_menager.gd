extends Node2D;

const defaultVec: Vector2 = Vector2(-100000,-100000);

enum story_types {THE_END = 0, HIDE_HOME = 1, DEAD_CALC_TELL_NO_TALES = 2};
enum modes {NORMAL = 0, ONE_LIFE = 1};

var playerNode: PlayerMain = null;
var pause_screen: CanvasLayer;

var game_running: bool = true;

var story_being_told: bool = false;
var game_mode: modes = modes.NORMAL;

var available_languages: PackedStringArray = TranslationServer.get_loaded_locales();
var lang_index: int: 
	set(value):
		lang_index = value % available_languages.size();
		TranslationServer.set_locale(available_languages[lang_index]);

var grass_gates: Dictionary[String, bool];

func _on_ready() -> void:
	lang_index = 0;

func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("escape") and !story_being_told):
		handle_pause(!get_tree().paused);

func handle_pause(toStop: bool):
	game_running = !toStop;
	get_tree().paused = toStop;
	if(pause_screen):
		pause_screen.visible = toStop;

func change_language(index: int):
	lang_index = index;

func end_game():
	grass_gates = {};
	handle_pause(false);
	MapMenager.go_to_level("res://scenes/ui/main_menu.tscn","");

func show_story(story_num: int):
	var story_type: story_types = story_num as story_types;
	story_being_told = true;
	get_tree().paused = true;
	var story: Array[String];
	match story_type:
		story_types.THE_END:
			story = ["THE_END_1","THE_END_2","THE_END_3","THE_END_4","THE_END_5"];
		story_types.HIDE_HOME:
			story = ["HIDE_HOME_1","HIDE_HOME_2","HIDE_HOME_3"];
		story_types.DEAD_CALC_TELL_NO_TALES:
			story = ["DEAD_CALC_TELL_NO_TALES_1"];
		_:
			story = [];
	var board: StoryBoard = preload("res://scenes/ui/story_board.tscn").instantiate()
	var layer := CanvasLayer.new();
	get_tree().current_scene.add_child(layer)
	layer.add_child(board);
	board.tell_story(story);
	await board.story_told;
	story_being_told = false;
	end_game();

func change_mode(mode: modes):
	game_mode = mode;
			

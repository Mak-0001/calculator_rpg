extends Panel
class_name StoryBoard;

signal carry_on;
signal story_told;

@onready var narrator_label: Label = $narrator_label

#@export var story_keys: Array[String] = ["STORY_1", "STORY_2", "STORY_3"];
var tween: Tween;
const CHAR_READ_RATE := 0.05;

func _on_ready() -> void:
	set_process(false);

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact") or Input.is_action_just_pressed("mouse"):
		carry_on.emit();

func tell_story(story_keys: Array[String]):
	show();
	set_process(true);
	for key in story_keys:
		display_story(tr(key));
		await carry_on;
	#MapMenager.go_to_level("res://scenes/world/lobby.tscn", "");
	story_told.emit()
	#hide();

func display_story(text: String):
	if(tween):
		tween.kill();
	tween = create_tween();
	tween.set_trans(Tween.TRANS_LINEAR);
	tween.finished.connect(set_process.bind(true))
	narrator_label.visible_characters = 0;
	narrator_label.text = text;
	tween.tween_property(\
	narrator_label, "visible_characters", \
	len(text), len(text) * CHAR_READ_RATE);

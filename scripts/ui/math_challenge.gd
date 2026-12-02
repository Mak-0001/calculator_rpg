extends CanvasLayer;
class_name MathChallenge;

#Okienko z zadaniem matematycznym i odliczaniem.
#Sygnał finished wysyła {"success": bool, "elapsed": float (sekundy)}.
signal finished(result: Dictionary);

var time_limit: float = 10.0;
var time_left: float;

var _answer: int;
var _done: bool = false;
var _time_label: Label;
var _info_label: Label;
var _bar: ProgressBar;
var _input: LineEdit;

func _ready() -> void:
	layer = 10;
	time_left = time_limit;
	var task: Dictionary = generate_task();
	_answer = task["answer"];
	_build_ui(task["text"]);
	_update_timer_ui();
	_input.grab_focus.call_deferred();

func _process(delta: float) -> void:
	if(_done):
		return;
	time_left -= delta;
	if(time_left <= 0.0):
		time_left = 0.0;
		_update_timer_ui();
		_finish(false);
		return;
	_update_timer_ui();

static func generate_task() -> Dictionary:
	var a: int = randi_range(2, 12);
	var b: int = randi_range(2, 12);
	var c: int = randi_range(2, 9);
	var text: String;
	var answer: int;
	match randi() % 4:
		0:
			text = "%d + %d × %d" % [a, b, c];
			answer = a + b * c;
		1:
			text = "(%d + %d) × %d" % [a, b, c];
			answer = (a + b) * c;
		2:
			var d: int = randi_range(1, a * b - 1);
			text = "%d × %d - %d" % [a, b, d];
			answer = a * b - d;
		_:
			var e: int = randi_range(2, 9);
			var f: int = randi_range(2, 9);
			text = "%d × %d + %d × %d" % [a, c, e, f];
			answer = a * c + e * f;
	return {"text": text + " = ?", "answer": answer};

func _build_ui(question: String) -> void:
	#przyciemnienie, które blokuje klikanie w przyciski walki pod spodem
	var dim := ColorRect.new();
	dim.color = Color(0, 0, 0, 0.6);
	dim.set_anchors_preset(Control.PRESET_FULL_RECT);
	dim.mouse_filter = Control.MOUSE_FILTER_STOP;
	add_child(dim);

	var center := CenterContainer.new();
	center.set_anchors_preset(Control.PRESET_FULL_RECT);
	dim.add_child(center);

	var panel := PanelContainer.new();
	center.add_child(panel);

	var margin := MarginContainer.new();
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16);
	panel.add_child(margin);

	var box := VBoxContainer.new();
	box.custom_minimum_size = Vector2(360, 0);
	box.add_theme_constant_override("separation", 10);
	margin.add_child(box);

	var title := Label.new();
	title.text = TranslationServer.translate("MATH_TITLE");
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
	box.add_child(title);

	var question_label := Label.new();
	question_label.text = question;
	question_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
	question_label.add_theme_font_size_override("font_size", 32);
	box.add_child(question_label);

	_input = LineEdit.new();
	_input.alignment = HORIZONTAL_ALIGNMENT_CENTER;
	_input.text_submitted.connect(_on_submit);
	box.add_child(_input);

	_bar = ProgressBar.new();
	_bar.max_value = time_limit;
	_bar.show_percentage = false;
	_bar.custom_minimum_size = Vector2(0, 16);
	box.add_child(_bar);

	_time_label = Label.new();
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
	box.add_child(_time_label);

	_info_label = Label.new();
	_info_label.text = TranslationServer.translate("MATH_HINT");
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;
	box.add_child(_info_label);

	var btn := Button.new();
	btn.text = TranslationServer.translate("MATH_SUBMIT");
	btn.pressed.connect(func(): _on_submit(_input.text));
	box.add_child(btn);

func _update_timer_ui() -> void:
	_bar.value = time_left;
	_time_label.text = "%.1f s" % time_left;

func _on_submit(text: String) -> void:
	if(_done):
		return;
	text = text.strip_edges();
	if(text.is_valid_int() and text.to_int() == _answer):
		_finish(true);
	else:
		#zła odpowiedź - można próbować dalej, dopóki leci czas
		_info_label.text = TranslationServer.translate("MATH_WRONG");
		_input.clear();
		_input.grab_focus();

func _finish(success: bool) -> void:
	if(_done):
		return;
	_done = true;
	finished.emit({"success": success, "elapsed": time_limit - time_left});
	queue_free();

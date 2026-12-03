extends Node2D

class_name room;

var pause_screen = preload("res://scenes/ui/pause_screen.tscn");
var player_to_add = preload("res://scenes/player/player_main.tscn")

var grass_overwhelmed: int = 0:
	set(value):
		grass_overwhelmed = value;
		print(self.name + "::grass_overwhlemed:" + str(grass_overwhelmed));
		SignalBus.grass_changed.emit(value);
		
var grass_gates: Dictionary[String, bool];

func _on_ready() -> void:
	GameMenager.curr_level = self;
	self.add_child(pause_screen.instantiate());
	self.add_child(player_to_add.instantiate());
	for child in self.get_children():
		if child is Enemy:
			grass_overwhelmed += child.grass_val;
	if(MapMenager.dest_door == ""):
		SignalBus.room_changed.emit(Vector2.ZERO, 2);#2 -> DIRECTION.Down
		print("gate not defined");
	else:
		var door_path = "gates/" + MapMenager.dest_door;
		var door = get_node_or_null(door_path) as Gate;
		if door:
			SignalBus.room_changed.emit(door.spawn_point.global_position, door.direction);
		else:
			print("gate not found");
			SignalBus.room_changed.emit(Vector2.ZERO, 2);#2 -> DIRECTION.Down

func save_level():
	for gate_name in grass_gates.keys():
		GameMenager.grass_gates[gate_name] = grass_gates[gate_name];

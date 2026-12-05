@tool
extends StaticBody2D

@export var gate_unique_name : String = self.name;
@export var grass_to_open: int = 0;
@export_group("tile size")
@export_range(1, 10, 1, "or_greater") var width: int = 1:
	set(value):
		width = value;
		update_tile_size()
@export_range(1, 10, 1, "or_greater") var height: int = 1:
	set(val):
		height = val;
		update_tile_size()

@onready var grass: TextureRect = $grass
@onready var gate: CollisionShape2D = $gate
@onready var area: InteractArea = %Area

const tile_size := 32;
var opened : bool = false

func _on_ready() -> void:
	update_tile_size();
	SignalBus.grass_changed.connect(func(value):
		gatekeeper(value <= grass_to_open \
			or GameMenager.grass_gates.get(gate_unique_name, false));
	);
	area.player_entered.connect(func():
		if(get_tree().current_scene.grass_overwhelmed - grass_to_open <= 0 or opened):
			return;
		area.label.text = \
			tr("TO_OPEN") + \
			": " + \
			str(
				get_tree().current_scene.grass_overwhelmed - grass_to_open
			);
		area.interact_label_show();
	)

func gatekeeper(isOpen: bool):
	grass.visible = !isOpen;
	gate.set_deferred("disabled", isOpen);
	opened = isOpen;
	get_tree().current_scene.grass_gates[gate_unique_name] = isOpen;

func update_tile_size():
	if !is_instance_valid(grass):
		return;
	
	grass.size = Vector2(width * tile_size, height * tile_size);
	@warning_ignore("integer_division")
	grass.position = Vector2(width * tile_size / -2, height * tile_size / -2);
	gate.shape.size = Vector2(width * tile_size, height * tile_size);
	$Area/CollisionShape2D.shape.size = Vector2((width + 1)* tile_size, (height + 1) * tile_size);
	

extends Resource;
class_name EnemyFileResource;

@export var enemy_name: String;
@export var enemy_title: String;
@export var max_health: int = 10;
@export var max_action: int = 2;
@export var actions_per_turn: int = 2;
@export_category("Grass.exe")
@export var grass_value: int = 10;
@export var battle_image: Texture2D;

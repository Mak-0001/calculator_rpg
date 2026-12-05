extends Sprite2D




func _on_ready() -> void:
	$Area.player_entered.connect(GameMenager.show_story.bind(0));

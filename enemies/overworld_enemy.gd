class_name OverworldEnemy
extends Area2D

signal combat_requested(enemy: OverworldEnemy)

@export var enemy_data: EnemyData

var enemy_id: String

func _ready() -> void:
	# ID automático: caminho da sala + caminho deste nó dentro dela
	var root: Node = owner if owner != null else self
	enemy_id = "%s:%s" % [root.scene_file_path, root.get_path_to(self)]
	if GameState.is_defeated(enemy_id):
		queue_free()
		return
	add_to_group("overworld_enemies")
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		set_deferred("monitoring", false)
		combat_requested.emit(self)

func _draw() -> void:
	draw_rect(Rect2(-6, -6, 12, 12), Color.CRIMSON)

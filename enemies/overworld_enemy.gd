@tool
class_name OverworldEnemy
extends Area2D

signal combat_requested(enemy: OverworldEnemy)

@export var enemy_data: EnemyData
@export var respawns := true

@export_group("Visão")
@export var aggressive := false:
	set(value):
		aggressive = value
		queue_redraw()
@export_range(0.0, 360.0) var facing_degrees := 0.0:  
	set(value):
		facing_degrees = value
		_facing = Vector2.from_angle(deg_to_rad(value))
		queue_redraw()
@export var vision_range := 40.0:
	set(value):
		vision_range = value
		queue_redraw()
@export_range(10.0, 180.0) var vision_angle := 60.0:  
	set(value):
		vision_angle = value
		queue_redraw()

@export_group("Patrulha")
@export var patrol_speed := 30.0
@export var wait_time := 0.5  

var enemy_id: String
var _facing := Vector2.RIGHT
var _points: Array[Vector2] = []
var _target_index := 1
var _wait_left := 0.0
var _triggered := false
var _player: Node2D

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# ID automático: caminho da sala + caminho deste nó dentro dela
	var root: Node = owner if owner != null else self
	enemy_id = "%s:%s" % [root.scene_file_path, root.get_path_to(self)]
	if GameState.is_defeated(enemy_id):
		queue_free()
		return
	# a patrulha começa na posição do inimigo e passa pelos Marker2D de "Route"
	_points.append(global_position)
	var route := get_node_or_null("Route")
	if route != null:
		for marker in route.get_children():
			_points.append((marker as Node2D).global_position)
	add_to_group("overworld_enemies")
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _triggered:
		return
	_patrol(delta)
	if aggressive:
		_look_for_player()

func _patrol(delta: float) -> void:
	if _points.size() < 2:
		return
	if _wait_left > 0.0:
		_wait_left -= delta
		return
	var to_target := _points[_target_index] - global_position
	var step := patrol_speed * delta
	if to_target.length() <= step:
		global_position = _points[_target_index]
		_target_index = (_target_index + 1) % _points.size()
		_wait_left = wait_time
	else:
		var dir := to_target.normalized()
		_facing = dir
		queue_redraw()
		global_position += dir * step

func _look_for_player() -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return
	if _can_see(_player):
		_trigger_combat()

func _can_see(target: Node2D) -> bool:
	var to_target := target.global_position - global_position
	if to_target.length() > vision_range:
		return false
	if absf(_facing.angle_to(to_target)) > deg_to_rad(vision_angle) * 0.5:
		return false
	# paredes e obstáculos bloqueiam a visão (o raio ignora o próprio jogador)
	var query := PhysicsRayQueryParameters2D.create(
		global_position, target.global_position, 1, [target.get_rid()])
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_trigger_combat()

func _trigger_combat() -> void:
	if _triggered:
		return
	_triggered = true
	set_deferred("monitoring", false)
	combat_requested.emit(self)

func _draw() -> void:
	draw_rect(Rect2(-6, -6, 12, 12), Color.CRIMSON)
	if aggressive:
		var half := deg_to_rad(vision_angle) * 0.5
		var points := PackedVector2Array([Vector2.ZERO])
		for i in 9:
			points.append(_facing.rotated(lerpf(-half, half, i / 8.0)) * vision_range)
		draw_colored_polygon(points, Color(1.0, 0.2, 0.2, 0.25))

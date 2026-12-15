extends Node

class_name ActorManager

@export var hero: Hero
@export var villain: Villain


var camera: Camera2D
var max_zoom: float
var hero_ground_y: float
var villain_ground_y: float


func _ready() -> void:
	GameEvents.animation_ended.connect(start)


func start() -> void:
	hero.active = true
	villain.active = true
	camera = hero.get_node("ShakeCamera")
	max_zoom = camera.zoom.x
	camera.top_level = true
	camera.drag_horizontal_enabled = false
	camera.drag_vertical_enabled = false
	camera.position_smoothing_enabled = false
	hero_ground_y = hero.global_position.y
	villain_ground_y = villain.global_position.y
	camera.global_position = (hero.global_position + villain.global_position) * 0.5
	_process(0.0)
	camera.enabled = true
	camera.make_current()


func _process(delta: float) -> void:
	if not camera:
		return
	if hero.is_on_floor() or hero._actual_state == Actor.STATE_CLIMBING:
		hero_ground_y = hero.global_position.y
	if villain.is_on_floor():
		villain_ground_y = villain.global_position.y

	var size: Vector2 = camera.get_viewport_rect().size
	var span: Vector2 = (hero.global_position - villain.global_position).abs()
	var fit: Vector2 = size / (span + Vector2(112, 96))
	var target: float = minf(max_zoom, minf(fit.x, fit.y))
	var scale_factor: float = minf(target, lerpf(camera.zoom.x, target, 1.0 - exp(-5.0 * delta)))
	camera.zoom = Vector2.ONE * scale_factor
	# Godot cannot clamp both edges when the view is taller than the level.
	camera.limit_enabled = size.y / scale_factor <= camera.limit_bottom - camera.limit_top
	var center: Vector2 = (hero.global_position + villain.global_position) * 0.5
	var landing_y: float = (hero_ground_y + villain_ground_y) * 0.5
	var follow_y: float = lerpf(camera.global_position.y, landing_y, 1.0 - exp(-8.0 * delta))
	# Follow long falls early enough to keep both players in view.
	var slack: float = (size.y / scale_factor - span.y) * 0.5 - 32.0
	camera.global_position = Vector2(center.x, clampf(follow_y, center.y - slack, center.y + slack))


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("reset"):
		get_tree().reload_current_scene.call_deferred()

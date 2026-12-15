extends Node2D

signal show_map_ended()

@export_range(0.1, 10.0) var duration_per_position: float = 1.5
@export_range(0.1, 10.0) var return_duration: float = 2.5

@export var first_target: Node2D
var target_camera: Camera2D


func _ready() -> void:
	if self == get_tree().current_scene:
		return
	if not first_target or not first_target.has_node("ShakeCamera"):
		push_error("The camera intro requires an actor with a ShakeCamera.")
		breakpoint
		return
	target_camera = first_target.get_node("ShakeCamera")
	$Camera2D.global_position = first_target.global_position
	get_tree().paused = true


func virtual_start_animation() -> void:
	start_animation(target_camera.global_position)
	

func start_animation(target_position: Vector2) -> void:
	get_tree().paused = true
	GameEvents.emit_signal("call_bars", 0)
	$Camera2D.make_current()
	
	$Camera2D.global_position = target_position
	var tween: Tween = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN_OUT)
	for child in get_children():
		if child is Marker2D:
			tween.tween_property($Camera2D, "global_position", child.global_position, duration_per_position)
	tween.tween_property($Camera2D, "global_position", target_position, return_duration)
	await tween.finished

	target_camera.enabled = true
	target_camera.make_current()
	$Camera2D.enabled = false
	GameEvents.emit_signal("call_bars", 1)
	GameEvents.emit_signal("animation_ended")
	get_tree().paused = false
	show_map_ended.emit()

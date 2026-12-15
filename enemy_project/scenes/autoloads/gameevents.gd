extends Node

signal call_shake(trauma_amount) #0.0 - 1.0
signal call_bars(type) #0, 1
signal preview_skip_requested()
signal animation_ended()
signal fadeout()
signal actor_stuned(actor)


func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_window().close_requested.connect(quit_game)


func quit_game() -> void:
	if get_tree().current_scene == null:
		return
	# Allow the audio thread to release active streams before engine shutdown.
	get_tree().unload_current_scene()
	await get_tree().create_timer(0.1, true, false, true).timeout
	get_tree().quit()

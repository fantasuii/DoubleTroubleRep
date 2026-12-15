extends Control

@export var first_level: PackedScene


func _input(event):
	if event.is_action_pressed("action"):
		go_to_first_level()


func go_to_first_level():
	$AnimationPlayer.play("fade")


func change_scene_to_file():
	get_tree().change_scene_to_packed(first_level)


func virtual_start():
	$AnimationPlayer.play("fadein")

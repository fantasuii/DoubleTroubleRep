extends Control

@export var cutscene: PackedScene


func _ready():
	$CenterContainer/MarginContainer/VBoxContainer/Button.grab_focus()
	$CenterContainer/MarginContainer/VBoxContainer/Button.connect("button_down", Callable(self, "start_game"))
	$CenterContainer/MarginContainer/VBoxContainer/Button2.button_down.connect(GameEvents.quit_game, CONNECT_DEFERRED)


func change_scene_to_file():
	get_tree().change_scene_to_packed(cutscene)

func start_game():
#	$AudioBlip.play()
	$AnimationPlayer.play("play")

extends Node

class_name ActorManager

@export var hero: Hero
@export var villain: Villain


var _actual_actor : Actor


func _ready():
	GameEvents.animation_ended.connect(start)


func start():
	_actual_actor = hero
	hero.active = true
	villain.active = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("reset"):
		get_tree().reload_current_scene.call_deferred()
		return
	if event.is_action_pressed("change_character"):
		
		if _actual_actor is Hero:
			change_to_villain()
		
		elif _actual_actor is Villain:
			change_to_hero()
		
		GameEvents.emit_signal("call_shake", 0.20)


func change_to_villain() -> void:
	_actual_actor = villain
	hero.active = false
	villain.active = true


func change_to_hero() -> void:
	_actual_actor = hero
	villain.active = false
	hero.active = true

extends Area2D

var actor_count = 0
@export var next_level: PackedScene


func _ready():
	self.connect("body_entered", Callable(self, "on_actor_enter"))
	self.connect("body_exited", Callable(self, "on_actor_exited"))


func on_actor_enter(body):
	if body is Actor:
		actor_count += 1
		
	if actor_count == 2:
		GameEvents.emit_signal("fadeout")
		await get_tree().create_timer(1.3).timeout
		get_tree().change_scene_to_packed(next_level)


func on_actor_exited(body):
	if body is Actor:
		actor_count -= 1

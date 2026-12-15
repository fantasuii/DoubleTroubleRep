extends ActorManager


func _ready() -> void:
	GameEvents.actor_stuned.connect(on_stun)


func on_stun(_actor: Actor) -> void:
	if hero._actual_state == Actor.STATE_STUNED and villain._actual_state == Actor.STATE_STUNED:
		get_tree().reload_current_scene.call_deferred()

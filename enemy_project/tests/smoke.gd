extends SceneTree


func _initialize() -> void:
	run.call_deferred()


func frames(count: int) -> void:
	for i: int in count:
		await physics_frame


func tap(action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await frames(2)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await frames(2)


func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	await frames(90)
	await tap(&"action")
	await frames(150)
	for level: String in ["first_level", "second_level", "third_level", "final_boss"]:
		print("Checking ", level)
		assert(current_scene.scene_file_path.get_file() == level + ".tscn")
		await frames(960 if level != "final_boss" else 180)
		assert(not paused)
		for layer: TileMapLayer in current_scene.find_children("*", "TileMapLayer"):
			assert(not layer.get_used_cells().is_empty())
			for cell: Vector2i in layer.get_used_cells():
				assert(layer.get_cell_tile_data(cell) != null)
		for actor: CharacterBody2D in [current_scene.get_node("Hero"), current_scene.get_node("Villain")]:
			assert(actor.get("active") and actor.is_on_floor())
			assert(actor.get_node("ShakeCamera").is_current())
			var start_y: float = actor.position.y
			await tap(&"jump")
			assert(actor.position.y < start_y)
			await frames(55)
			if level == "third_level" and actor.name == &"Villain":
				var ground: TileMapLayer = current_scene.get_node("CaveTilemap")
				var blocks: Array[Vector2i] = ground.get_used_cells_by_id(5)
				assert(not blocks.is_empty())
				actor.global_position = ground.to_global(ground.map_to_local(blocks[0])) + Vector2.UP * 10
				await frames(10)
				await tap(&"action")
				await frames(60)
				assert(ground.get_used_cells_by_id(5).size() < blocks.size())
			await tap(&"change_character")
		if level == "first_level":
			var previous: int = current_scene.get_instance_id()
			await tap(&"reset")
			await frames(960)
			assert(current_scene.get_instance_id() != previous)
		if level == "final_boss":
			for hand: Node in current_scene.find_children("BossHand*"):
				for hit: int in hand.get("life"):
					hand.call("on_damage_taken", current_scene.get_node("Hero"))
			await frames(350)
		else:
			for actor: CharacterBody2D in [current_scene.get_node("Hero"), current_scene.get_node("Villain")]:
				actor.global_position = current_scene.get_node("EndZone").global_position
			await frames(100)
	assert(current_scene.scene_file_path.ends_with("/credits.tscn"))
	unload_current_scene()
	# Let the audio thread release the credits stream during accelerated tests.
	OS.delay_msec(100)
	await frames(30)
	print("Campaign smoke test passed")
	quit()

extends SceneTree


func _initialize() -> void:
	run.call_deferred()


func frames(count: int) -> void:
	for i: int in count:
		await physics_frame


func tap(action: StringName, held_frames: int = 2) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await frames(held_frames)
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
			assert(current_scene.get_node("Hero/ShakeCamera").is_current())
			var start_y: float = actor.position.y
			var before_jump: float = root.get_camera_2d().global_position.y
			await tap(actor.get("jump_action"))
			if level == "first_level":
				await frames(10)
				assert(is_equal_approx(root.get_camera_2d().global_position.y, before_jump))
			assert(actor.position.y < start_y)
			await frames(55)
			if level == "third_level" and actor.name == &"Villain":
				var ground: TileMapLayer = current_scene.get_node("CaveTilemap")
				var blocks: Array[Vector2i] = ground.get_used_cells_by_id(5)
				assert(not blocks.is_empty())
				actor.global_position = ground.to_global(ground.map_to_local(blocks[0])) + Vector2.UP * 10
				await frames(10)
				await tap(&"villain_smash")
				await frames(60)
				assert(ground.get_used_cells_by_id(5).size() < blocks.size())
		if level == "first_level":
			var hero: CharacterBody2D = current_scene.get_node("Hero")
			var villain: CharacterBody2D = current_scene.get_node("Villain")
			var camera: Camera2D = root.get_camera_2d()
			var hero_start: Vector2 = hero.global_position
			var villain_start: Vector2 = villain.global_position
			Input.action_press(&"hero_right")
			Input.action_press(&"villain_left")
			await frames(10)
			Input.action_release(&"hero_right")
			Input.action_release(&"villain_left")
			assert(hero.global_position.x > hero_start.x and villain.global_position.x < villain_start.x)
			await frames(20)
			villain.global_position.x = hero_start.x + 560.0
			await frames(3)
			assert(camera.zoom.x < 1.0)
			for player: CharacterBody2D in [hero, villain]:
				var screen: Vector2 = player.get_global_transform_with_canvas().origin
				assert(root.get_visible_rect().grow(-16.0).has_point(screen))
			villain.global_position = villain_start
			hero.global_position.x = villain.global_position.x
			await frames(5)
			var floor_y: float = hero.global_position.y
			var floor_camera_y: float = camera.global_position.y
			await tap(&"jump", 30)
			await frames(25)
			assert(hero.is_on_floor() and hero.get_last_slide_collision().get_collider() == villain.get_node("OneWayStatic"))
			assert(camera.global_position.y < floor_camera_y)
			assert(camera.zoom.x > 0.99)
			var platform_y: float = hero.global_position.y
			await tap(&"jump")
			assert(hero.global_position.y < platform_y)
			await frames(55)
			assert(absf(hero.global_position.y - platform_y) < 1.0)
			await tap(&"hero_down")
			await frames(45)
			assert(absf(hero.global_position.y - floor_y) < 1.0)
			var previous: int = current_scene.get_instance_id()
			await tap(&"reset")
			await frames(90)
			assert(paused)
			await tap(&"action", 20)
			assert(paused)
			await tap(&"action", 50)
			assert(not paused)
			assert(current_scene.get_node("Hero/ShakeCamera").is_current())
			await frames(45)
			assert(current_scene.get_node("FrontLayer/BlackBars/Bottom").position.y >= 216.0)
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

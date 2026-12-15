# Double Trouble

Double Trouble is a Godot 4.8 GDScript game made for Game Jaaj 7.
Open `enemy_project/project.godot`. All `res://` paths start in `enemy_project/`.
Keep the 384×216 viewport, nearest texture filtering and Compatibility renderer.

## Run and verify

Run these commands from the repository root with Godot 4.8 stable.

```sh
godot --version
godot --headless --path enemy_project --import
godot --path enemy_project
godot --headless --path enemy_project --fixed-fps 60 --quit-after 8500 --script res://tests/smoke.gd
```

- F5 starts `res://scenes/cutscenes/initial_cutscene.tscn`. Use F6 for independent scenes.
- Require `Campaign smoke test passed` with no errors. The test skips the intro, checks tile data, jumps, switching, camera ownership and reset, then moves the actors to exits and applies boss damage to reach the credits.
- Play changed levels with both characters. Check puzzles, collisions, animations, camera transitions, audio and the debugger. The smoke test skips puzzle solutions and boss strategy.
- Review `git status --short` and `git diff --check`. Track source assets, import settings (`*.import`) and script/shader `.uid` files. Leave generated `.godot/` and legacy `.import/` caches out of Git.

## GDScript

- Use Godot 4 APIs including `@export`, `@onready`, `await`, `CharacterBody2D.velocity`, `move_and_slide()`, `TileMapLayer`, `create_tween()` and `PackedScene.instantiate()`.
- Explicitly type new variables, parameters, returns and containers such as `Array[NodePath]` and `Dictionary[String, int]`. Prefer type-specific math such as `maxf()`, `clampi()` and `signf()`.
- Match existing tab indentation. Use English, `snake_case` for functions, variables, files, and signals, `PascalCase` for classes, and `UPPER_SNAKE_CASE` for constants. Preserve existing identifiers referenced by scenes, signals, and animations unless updating all references together.

## Scenes and gameplay

- Keep scenes in `res://scenes/`, scripts in `res://scripts/`, and runtime assets in `res://assets/`. Follow the existing feature folders. Keep shared movement and states in `scripts/actor/actor.gd`, character-specific behavior in Hero and Villain, and switching logic in `scripts/gameplaystate/`.
- Build nodes and UI in `.tscn` files. For runtime spawns, preload reusable scenes as constants and call `.instantiate()`. Only construct nodes directly for temporary audio or when explicitly requested.
- Cache local children with `@onready`. Inject dependencies through typed `@export` node and resource references. Validate required references once in `_ready()` with `push_error()` and `breakpoint`. Avoid parent traversal, absolute paths, and repeated lookups in frame callbacks.
- Use typed local signals for nearby nodes. Connect with `signal_name.connect(callback)` in `_ready()` and emit with `signal_name.emit(args)`. For events across independent scenes, reuse the `GameEvents` autoload in `res://scenes/autoloads/gameevents.gd`. Justify and document any new autoload here.
- Store shared configuration and persistent data in typed Resource classes. Keep state transitions in the actor state machine.
- Reuse Input Map actions such as `jump`, `action`, `change_character`, and `reset`. Keep key bindings in project settings.
- As a script approaches 300 lines, split independent responsibilities into child nodes or focused helpers before adding more behavior.
- For new music and sound effects, use original work or assets licensed for commercial use unless the user explicitly approves an exception. Record the asset, author, license, and source in `docs/ATTRIBUTIONS.md` and the in-game credits when adding audio.

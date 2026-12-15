# Double Trouble

Double Trouble is a Godot 3 GDScript game made for Game Jaaj 7. Open
`enemy_project/project.godot` in Godot 3. All `res://` paths start in
`enemy_project/`. The exact engine patch version is unconfirmed.

## Run and verify

- From the repository root, run `godot3 --path enemy_project` with a Godot 3 binary, or press F5 in the editor. Startup begins at `res://scenes/cutscenes/initial_cutscene.tscn`.
- Test the affected scene with F6 when it can run independently. For gameplay changes, also play through the affected level and check both characters, switching, and reset. Check the debugger for script errors, missing resources, and broken signal connections.
- Review `git status --short` and `git diff --check`. The repository tracks `enemy_project/.import/`. Keep unrelated reimports and editor rewrites out of changes. Never hand-edit generated cache files.

## GDScript

- Use Godot 3 syntax and APIs. Use `export`, `onready`, `yield`, `KinematicBody2D`, `PackedScene.instance()`, and `connect("signal", target, "method")`. Avoid Godot 4 annotations, typed collections, and automatic project conversion.
- Explicitly type new variables, parameters, and return values where Godot 3 supports it. Reserve `:=` for literals. For a variable or function result, write the type, e.g. `var speed: float = ground_max_velocity`.
- Match existing tab indentation. Use English, `snake_case` for functions, variables, files, and signals, `PascalCase` for classes, and `UPPER_SNAKE_CASE` for constants. Preserve existing identifiers referenced by scenes, signals, and animations unless updating all references together.

## Scenes and gameplay

- Keep scenes in `res://scenes/`, scripts in `res://scripts/`, and runtime assets in `res://assets/`. Follow the existing feature folders. Keep shared movement and states in `scripts/actor/actor.gd`, character-specific behavior in Hero and Villain, and switching logic in `scripts/gameplaystate/`.
- Build nodes and UI in `.tscn` files. For runtime spawns, preload reusable scenes as constants and call `.instance()`. Only construct nodes directly for temporary audio or when explicitly requested.
- Cache local children with `onready`. For external dependencies, use `export(NodePath)` or exported resources. Validate required references once in `_ready()` with `push_error()` and `breakpoint`. Avoid parent traversal, absolute paths, and repeated lookups in frame callbacks.
- Use local signals for nearby nodes. For events across independent scenes, reuse the `GameEvents` autoload in `res://scenes/autoloads/gameevents.gd`. Justify and document any new autoload here.
- Reuse Input Map actions such as `jump`, `action`, `change_character`, and `reset`. Keep key bindings in project settings.
- As a script approaches 300 lines, split independent responsibilities into child nodes or focused helpers before adding more behavior.
- For new music and sound effects, use original work or assets licensed for commercial use unless the user explicitly approves an exception. Record the asset, author, license, and source in `docs/ATTRIBUTIONS.md` and the in-game credits when adding audio.

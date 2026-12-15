extends CanvasLayer

@onready var bars_animation_player: AnimationPlayer = $BlackBars/AnimationPlayer
@onready var bottom: ColorRect = $BlackBars/Bottom
@onready var skip: TextureProgressBar = $BlackBars/Bottom/Skip
@onready var key: Sprite2D = $BlackBars/Bottom/Skip/Key


func _ready() -> void:
	set_process(false)
	$BlackBars.visible = true
	GameEvents.call_bars.connect(on_bars_called)


func on_bars_called(type: int) -> void:
	set_process(type == 0)
	match type:
		0:
			skip.value = 0.0
			bars_animation_player.play("close_bars")
		1:
			# A quick skip can reverse the bars before they finish sliding in.
			var remaining: float = (216.0 - bottom.position.y) / bottom.size.y
			bars_animation_player.play("open_bars")
			bars_animation_player.seek((1.0 - remaining) * 0.7, true)


func _process(delta: float) -> void:
	var held: bool = Input.is_action_pressed("action")
	key.position.y = 13.0 if held else 12.0
	skip.value = skip.value + delta if held else 0.0
	if skip.value >= skip.max_value:
		GameEvents.preview_skip_requested.emit()

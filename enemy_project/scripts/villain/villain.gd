extends Actor
class_name Villain


@onready var animation_playback = $AnimationTree.get("parameters/playback")
@onready var jump_sfx = $JumpSound
var _tile_map : TileMapLayer
var _down_atack = false

var forbidden_animations = ["down_attack", "side_attack"]


func _ready():
	$ShakeCamera.enabled = active


func manage_animations():
	if _actual_state == STATE_STAND:
		animation_playback.travel("stand")
		
		
	elif _actual_state == STATE_MOVE:
		animation_playback.travel("walk")
		
	
	elif _actual_state == STATE_AIR:
		if (_velocity.y > 0 and _was_jumped) or (_fall_distance > min_jump_size):
			animation_playback.travel('fall')
		elif _velocity.y < 0 :
			animation_playback.travel('jump')
			
			
	if Input.is_action_pressed("villain_smash") and active and _actual_state != STATE_STUNED && is_on_floor():
		_down_atack = true
		_direction = 0.0
		animation_playback.travel("down_attack")


func pause_animation():
	$AnimationTree.active = false


func start_animation():
	$AnimationTree.active = true



func _get_direction() -> float:
	if (not animation_playback.get_current_node() in forbidden_animations) and active:
		return Input.get_axis(&"villain_left", &"villain_right")
	return 0.0


func call_shake(trauma: float):
	GameEvents.emit_signal("call_shake", trauma)


func jump():
	if (not animation_playback.get_current_node() in forbidden_animations) and active:
		jump_sfx.play()
		_velocity.y = -jump_force
		_was_jumped = true


func destroy_tiles():
	if not _tile_map:
		get_tile()
	if is_instance_valid(_tile_map):
		for child in $BreakPositions.get_children():
			var tile_pos = _tile_map.local_to_map(_tile_map.to_local(child.global_position))
			if _tile_map.get_cell_source_id(tile_pos) == 5:
				_tile_map.erase_cell(tile_pos)
					

func get_tile():
	if $BreakTileRay.is_colliding():
		var collider = $BreakTileRay.get_collider()
		if collider is TileMapLayer:
			_tile_map = collider
			$BreakTileRay.enabled = false

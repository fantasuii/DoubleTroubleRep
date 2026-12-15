extends Node

enum {SHOW_MAP, VILLAIN_TURN, HERO_TURN}
var actual_game_state = SHOW_MAP

@onready var villain = preload("res://scenes/villain/villain.tscn")
@onready var hero = preload("res://scenes/hero/hero.tscn")

@export var hud: Node
@export var camera_anim: Node

@export var start_position: Marker2D
@export var end_zone: Area2D

@export var next_stage: PackedScene

@export var is_active: bool = true

var current_actor = null
var current_hero = null
var current_villain = null


func _ready():
	await get_tree().current_scene.ready
	
	if is_active:
		end_zone.connect("body_entered", Callable(self, "on_end_zone_reached"))
		
		start_villain_turn()
		
		if actual_game_state == SHOW_MAP:
			camera_anim.start_animation(current_villain.global_position)
			await camera_anim.show_map_ended
			update_actor(current_villain)
			actual_game_state = VILLAIN_TURN
	

func start_hero_turn():
	var h = hero.instantiate()
	get_tree().current_scene.call_deferred("add_child", h)
	h.global_position = start_position.global_position
	current_hero = h
	
	
func start_villain_turn():
	var v = villain.instantiate()
	get_tree().current_scene.add_child(v)
	v.global_position = start_position.global_position
	current_villain = v


func update_actor(actor):
	hud.target = actor
	current_actor = actor
	current_actor.get_node("ShakeCamera").make_current()
	
	
func on_end_zone_reached(body):
	if is_active:
		if body is Villain:
			actual_game_state = HERO_TURN
			GameEvents.emit_signal("call_shake", 0.25)
			
			start_hero_turn()
			camera_anim.return_to_origin(current_actor.get_node("ShakeCamera").get_camera_screen_center())
			await camera_anim.show_map_ended
			
			current_actor.queue_free()
			update_actor(current_hero)
			
		if body is Hero:
			get_tree().change_scene_to_packed(next_stage)
			#aqui tem depedencia cyclica e godot chora
	#		get_tree().change_scene("res://scenes/master.tscn")
			pass

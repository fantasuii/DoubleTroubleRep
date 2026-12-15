extends Area2D
class_name _Button

signal activated()
signal desactivated()

@export var activate_nodepaths_list: Array[NodePath] = []
@export var target = 'Villain' # (String, 'Villain', 'Hero', 'Both')
@export var mode = 'press_stand' # (String, 'press_stand', 'press_release')

var _bodies = []
var activate_nodes = []
var was_activated = false


func _ready():
	self.connect("body_entered", Callable(self, "on_body_press"))
	self.connect("body_exited", Callable(self, "on_body_exited"))
	
	for nodepath in activate_nodepaths_list:
		var node = get_node(nodepath)
		activate_nodes.append(node)


func on_body_press(body):
	if target == "Both" and body is Actor:
		_bodies.append(body)
	if (body.is_in_group(target) or (body is Actor and target == 'Both')) and was_activated == false:
		activate()
	
	if not (body.is_in_group(target)) and was_activated == false:
		semi_activate()


func on_body_exited(body):
	if (body.is_in_group(target) or (body is Actor and target == 'Both')) and was_activated == false:
		$AnimationPlayer.play("RESET")
	
	if (body.is_in_group(target) or (body is Actor and target == 'Both')) and mode == 'press_release':
		_bodies.erase(body)
		if target == "Both" and not _bodies.is_empty():
			return
		desactivate()


func activate():
	emit_signal("activated")
	$AnimationPlayer.play("pressbutton")
	for node in activate_nodes:
		if node.has_method("activate"):
			node.activate()
	was_activated = true


func semi_activate():
	$AnimationPlayer.play("semipress")


func desactivate():
	emit_signal("desactivated")
	$AnimationPlayer.play("RESET")
	was_activated = false
	for node in activate_nodes:
		if node.has_method("desactivate"):
			node.desactivate()

extends Area2D

@export var activate_nodepaths_list: Array[NodePath] = []
@export var mode = 'press_stand' # (String, 'press_stand', 'press_release')
var _actors_count = 2
var _bodies := []
var _activate_nodes = []


func _ready():
	self.connect("body_entered", Callable(self, "on_body_entered"))
	self.connect("body_exited", Callable(self, "on_body_exited"))
	
	for nodepath in activate_nodepaths_list:
		var node = get_node(nodepath)
		_activate_nodes.append(node)


func on_body_entered(body):
	if body is Actor:
		_bodies.append(body)
		if _bodies.size() == _actors_count:
			activate()


func on_body_exited(body):
	if body is Actor and _bodies.has(body):
		_bodies.erase(body)
		if mode == 'press_release':
			desactivate()


func activate():
#	press animation
	for node in _activate_nodes:
		node.activate()


func desactivate():
#	release animation
	for node in _activate_nodes:
		node.desactivate()

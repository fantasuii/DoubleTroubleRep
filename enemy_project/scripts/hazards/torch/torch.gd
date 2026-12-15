extends Node2D
class_name Torch

signal state_changed

enum States{OFF, ON}
@export var actual_state: States = States.ON


func _ready():
	$Detector.connect("body_entered", Callable(self, "detect_actor"))
	update_animation()


func _process(_delta):
	if $VisibleOnScreenNotifier2D.is_on_screen():
		$TochaSheet.visible = true
		if actual_state == States.ON:
			$PointLight2D.enabled = true
			$SmokeParticle.emitting = true
	else:
		$TochaSheet.visible = false
		$PointLight2D.enabled = false
		$SmokeParticle.emitting = false
	

func update_animation():
	if actual_state == States.ON:
		$AnimationPlayer.play("on")
		$PointLight2D.enabled = true
		$SmokeParticle.emitting = true
	
	elif actual_state == States.OFF:
		$AnimationPlayer.play("off")
		$PointLight2D.enabled = false
		$SmokeParticle.emitting = false
	

func detect_actor(body):
	if body is Hero:
		if actual_state == States.OFF:
			$AnimationPlayer.play("on")
			actual_state = States.ON
			$PointLight2D.visible = true
			state_changed.emit()

extends CanvasLayer


func _ready():
	GameEvents.connect("fadeout", Callable(self, "playanim"))


func playanim():
	$Fade/AnimationPlayer.play("fadeout")

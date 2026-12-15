extends Camera2D

@export var decay = 0.5 # (float, 0, 1)
@export var max_roll: float = 0.1
@export var max_offset: Vector2 = Vector2(90, 80)

var trauma = 0
var trauma_power = 2
var noise_y = 0

@onready var noise = FastNoiseLite.new()
@onready var sfx_audios : Array = []


func _ready():
	GameEvents.connect("call_shake", Callable(self, "add_trauma"))
	randomize()
	noise.seed = randi()
	noise.frequency = 0.25
	noise.fractal_octaves = 2
	for child in self.get_children():
		if child is AudioStreamPlayer:
			sfx_audios.append(child)


func add_trauma(amount):
	#this will add trauma to the current trauma, the higher more shake that exists.
	trauma = min(trauma + amount, 1.0)
	var music = sfx_audios[randi() % sfx_audios.size()]
	music.pitch_scale = randf_range(0.5, 2.7)
	music.play()


func _process(delta):
	if trauma:
		trauma = max(trauma - decay * delta, 0)
		shake()
		
		
func shake():
	var amount = pow(trauma, trauma_power)
	noise_y += 1
	rotation = max_roll * amount * noise.get_noise_2d(0.0, noise_y)
	offset.x = max_offset.x * amount * noise.get_noise_2d(1.0, noise_y)
	offset.y = max_offset.y * amount * noise.get_noise_2d(2.0, noise_y)

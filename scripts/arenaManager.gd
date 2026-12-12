extends Node3D


var fade_in_time = 0
var screen_shift_strength = 0
var game_over = false
var screen_fade_timer = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Environment.environment.ambient_light_energy = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if fade_in_time < 1.5:
		fade_in_time += delta
		$Environment.environment.ambient_light_energy = fade_in_time / 2
	else:
		$Environment.environment.ambient_light_energy = 1.5 / 2

	if screen_shift_strength > 0:
		screen_shift_strength -= delta
		$Environment.environment.ambient_light_color = Color(1, 1 - screen_shift_strength, 1 - screen_shift_strength)
	else:
		$Environment.environment.ambient_light_color = Color(1, 1, 1)

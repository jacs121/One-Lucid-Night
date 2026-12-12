extends Node3D
class_name Enemy

@export var max_health: int = 100
var health = max_health
var damage_flash = 0
var death_flash = 0
@onready var player: CharacterBody3D = get_tree().current_scene.get_node("Player")
@onready var sceneManager = get_tree().current_scene

func damage(amount: int):
	if health == 0:
		return
	health = max(0, health - amount)
	if health == 0:
		death_flash = 1.0
	else:
		damage_flash = 0.5
	return health != 0

func attack(amount: float):
	var damage_mul = (1 - (max_health/health if health > 0 else 0))
	player.health = max(player.health - damage_mul*amount, 0)
	print(player.health)
	if player.health > 0:
		sceneManager.screen_shift_strength = 0.5
		player.get_node("HurtSound").pitch_scale = 1.0
		player.get_node("HurtSound").play()
	else:
		sceneManager.game_over = true
		sceneManager.screen_fade_timer = 1
		player.get_node("HurtSound").pitch_scale = 0.25
		player.get_node("HurtSound").play()

extends Enemy

@export var speed: float = 3
@export var ai_active: bool = true
@export var base_color: Color = Color(1, 1, 1)
@onready var texture_seed: int = randi_range(0,1000000)

var is_moving = false

@export var attack_range: float = 1.0
@export var awareness_range: float = 10.0
@export var attack_damage: float = 20.0
@onready var mat: ShaderMaterial = $"./Skinned Mesh 0/Skeleton3D/Mesh_0_002".get_active_material(0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	health = 20
	max_health = 20

func damage(amount: int):
	var damaged = super(amount)
	if damaged == null:
		return
	var vol = (20.0 / position.distance_to(player.position)) if position.distance_to(player.position) > 0 else 0.0
	if damaged:
		$DeathSound.volume_linear = vol/2
		$DeathSound.play()
	else:
		$HitSound.volume_linear = vol
		$HitSound.play()

func update_texture_offset():
	mat.set_shader_parameter("offset", Vector2(
		0.25*randf_range(0, 1 - health/max_health),
		0.25*randf_range(0, 1 - health/max_health)
	))

func _process(delta: float) -> void:
	# visuals
	if mat:
		if death_flash > 0:
			death_flash -= delta
			mat.set_shader_parameter("tint", Color.from_hsv(
				0,
				death_flash,
				death_flash
			))
		elif health != 0 and damage_flash > 0:
			damage_flash -= delta
			mat.set_shader_parameter("Seed", randi_range(0,1000000))
			mat.set_shader_parameter("tint", Color.from_hsv(
				randi_range(0,360),
				lerpf(0.75, base_color.s, 1-damage_flash),
				lerpf(health/max_health, base_color.v, 1-damage_flash))
			)

		elif health != 0:
			damage_flash = 0
			mat.set_shader_parameter("tint", base_color)
	
	if health != 0 and ai_active:
		is_moving = false
		var dist = position.distance_to(player.position)
		if awareness_range > dist:
			var direction = player.position.direction_to(position)
			var forward = Vector3(
					cos(-player.rotation.y),
					0,
					sin(-player.rotation.y)
				)
			var angle = rad_to_deg(
				acos(
					clamp(forward.dot(direction), -1, 1)
				)
			)
			if angle > player.view_cone_half_angle or player.reloading:
				var target_rotation_y = (atan2(direction.x, direction.z))
				rotation.y = lerp_angle(rotation.y, target_rotation_y, delta * 5)

				if dist <= attack_range*scale.length():
					if $AnimationPlayer.current_animation != "attack":
						$AnimationPlayer.play("attack")
				elif int(target_rotation_y - rotation.y * 1000)/1000:
					position -= direction * min(
						speed * delta * (1 - 0.5 * int(player.reloading)),
						dist
					)
					is_moving = true
					if $AnimationPlayer.current_animation != "walking":
						$AnimationPlayer.play("walking")
		elif $AnimationPlayer.current_animation == "attack" and int($AnimationPlayer.current_animation_position*31) < 15:
			$AnimationPlayer.stop()

		if $AnimationPlayer.current_animation == "attack" and int($AnimationPlayer.current_animation_position*31) == 15:
			attack(attack_damage)

		if dist <= 1 and $AnimationPlayer.current_animation != "attack":
			$AnimationPlayer.play("idle")

	if health != 0:
		update_texture_offset()

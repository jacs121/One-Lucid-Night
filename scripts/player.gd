extends CharacterBody3D

@export var SPEED: float = 2.5
@export var can_move: bool = false
@export var shotgun_pellet_count: int = 4
@export var pellet_spread: int = 10
@export var experience: float = 0
@export var shotgun_ammo_count: int = 0
@export var ammo_packets_count: int = 0
@export var attack_damage = 12.5
@export var health = 100
@export var max_health = health
@export var view_cone_half_angle = 45

var bulletsInHand = 0
var shotgun_ready = true
var shotgun_pumping = false
var pump_progress = 0.0
var open_magazine = false
var reloading = false
var shotgun_recoil = 0.0
var pump_back_amount = 0.0
var camera_shake = 0.0
var pump_stroke_dir = 0
var pump_stroke_dist = 0.0
var pump_strokes = 0
var rotation_offset = 1.49810907675
var input_dir: Vector2

func _spawn_fading_beam(start_pos: Vector3, end_pos: Vector3, color: Color, fade_duration: float) -> void:
	var distance := start_pos.distance_to(end_pos)
	if distance <= 0.001:
		return

	var mesh_instance := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.025
	cylinder.bottom_radius = 0.025
	cylinder.height = distance
	mesh_instance.mesh = cylinder

	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh_instance.material_override = mat

	get_tree().root.add_child(mesh_instance)
	mesh_instance.global_position = (start_pos + end_pos) * 0.5

	# CylinderMesh points along +Y by default, so align +Y with the ray direction
	var dir := (end_pos - start_pos).normalized()
	var up := Vector3.UP if abs(dir.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	mesh_instance.basis = Basis.looking_at(dir, up) * Basis(Vector3.RIGHT, PI * 0.5)

	var tween := create_tween()
	tween.tween_property(mat, "albedo_color:a", 0.0, fade_duration)
	tween.tween_callback(mesh_instance.queue_free)

func shoot() -> void:
	$SoundEvents/ShootSound.play()
	shotgun_ammo_count -= 1
	var bullets_hit = {}
	for i in range(shotgun_pellet_count):
		var spread_angle = deg_to_rad(randf_range(-pellet_spread, pellet_spread)/(1.0 + 0.5*int(input_dir.length() == 0 and not Input.is_action_pressed("sprint"))))
		var dir := Vector3(cos(spread_angle-rotation.y), 0, sin(spread_angle-rotation.y))
		var end_pos := Vector3($Shotgun/ShootingCast.global_position.x, 0.5, $Shotgun/ShootingCast.global_position.z) + dir*20

		var space_state := get_world_3d().direct_space_state
		var query := PhysicsRayQueryParameters3D.create(Vector3($Shotgun/ShootingCast.global_position.x, 0.5, $Shotgun/ShootingCast.global_position.z), end_pos)
		query.collision_mask = 3
		query.collide_with_areas = true
		query.hit_from_inside = true
		var result := space_state.intersect_ray(query)
		if result:
			var t = Vector3($Shotgun/ShootingCast.global_position.x, 0.5, $Shotgun/ShootingCast.global_position.z).distance_to(end_pos)
			var rangeMultiplier = 1.0
			if (t > 1.5):
				rangeMultiplier = max(0.0, 1.0 - ((t - 1.5) / 23.5))
			bullets_hit.set(result, bullets_hit.get(result, 0) + (attack_damage * rangeMultiplier * randf_range(0.38, 0.75)))
		else:
			_spawn_fading_beam(Vector3($Shotgun/ShootingCast.global_position.x, 0.5, $Shotgun/ShootingCast.global_position.z), end_pos, Color.RED, 1)

	for result in bullets_hit.keys():
		var end_pos = result.position
		_spawn_fading_beam(Vector3($Shotgun/ShootingCast.global_position.x, 0.5, $Shotgun/ShootingCast.global_position.z), end_pos, Color.RED, 1)
		if $Shotgun/ShootingCast.is_colliding():
			if result.collider.get_parent() is Enemy:
				result.collider.get_parent().damage(bullets_hit.get(result))
				experience += int(bullets_hit.get(result)*10)/10

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("shoot") && not open_magazine && not reloading:
		if shotgun_ammo_count:
			shoot()
		else:
			$SoundEvents/EmptyShootSound.play()
	elif event.is_action_pressed("toggle_magazine") && not open_magazine:
		open_magazine = true
		$Camera/magazineMenu.show()
		$Camera/magazineMenu/CloseChamber.show()
	elif event.is_action_pressed("toggle_magazine") && open_magazine:
		$Camera/magazineMenu/CloseChamber.hide()
		$Camera/magazineMenu/ReloadChamber/OpenChamber/reloadingTutorial.show()
		reloading = true
	elif event.is_action_pressed("close_magazine"):
		if reloading:
			reloading = false
			$Camera/magazineMenu/ReloadChamber/OpenChamber/reloadingTutorial.hide()
			$Camera/magazineMenu/CloseChamber.show()
		else:
			open_magazine = false
			$Camera/magazineMenu.hide()
	elif event.is_action_pressed("grab_bullets") && reloading && ammo_packets_count > 0:
		bulletsInHand += 1
	elif event.is_action_pressed("load_bullets") && reloading && bulletsInHand > 0:
		bulletsInHand -= 1
		shotgun_ammo_count += 1
		$SoundEvents/InsertBullet.play()
		
		$Camera/magazineMenu/ReloadChamber/OpenChamber/reloadingTutorial/GrabedBullets.text = str(ammo_packets_count)
		$Camera/magazineMenu/ReloadChamber/OpenChamber/reloadingTutorial/LoadedBullets.text = str(bulletsInHand)
	
		if ammo_packets_count > 0:
			$Camera/magazineMenu/ReloadChamber/reloadingTutorial/GrabBullets.set_instance_shader_parameter("Color", Color.WHITE)
		else:
			$Camera/magazineMenu/ReloadChamber/reloadingTutorial/GrabBullets.set_instance_shader_parameter("Color", Color.BLACK)
		if bulletsInHand > 0:
			$Camera/magazineMenu/ReloadChamber/reloadingTutorial/GrabBullets.set_instance_shader_parameter("Color", Color.WHITE)
		else:
			$Camera/magazineMenu/ReloadChamber/reloadingTutorial/GrabBullets.set_instance_shader_parameter("Color", Color.BLACK)

func _process(delta: float) -> void:
	$Void.global_position = Vector3.ZERO
	if not open_magazine && not reloading:
		var mouse_pos := get_viewport().get_mouse_position()
		var origin = $Camera.project_ray_origin(mouse_pos)
		var normal = $Camera.project_ray_normal(mouse_pos)

		# Intersect ray with a horizontal plane at this object's Y height
		var plane := Plane(Vector3.UP, global_position.y)
		var hit = plane.intersects_ray(origin, normal)
		if hit != null:
			var target_pos: Vector3 = hit
			if global_position.distance_to(target_pos) >= 0.05:
				# rotate the vector to fix a moplayer model issue
				var target_xform := global_transform.looking_at(target_pos, Vector3.UP).rotated(Vector3.UP, rotation_offset)
				global_transform.basis = global_transform.basis.slerp(target_xform.basis, 10*delta).orthonormalized()
				$Camera.rotation.y = -rotation.y
				$Void.global_rotation = Vector3.ZERO
				$Void.global_position.x = global_position.x
				$Void.global_position.z = global_position.z

	if not $SoundEvents/AmbientSound.playing:
		$SoundEvents/AmbientSound.play()

func _physics_process(delta: float) -> void:
	if open_magazine || reloading:
		return
	var speed = SPEED * int(can_move)
	if Input.is_action_pressed("sprint"):
		speed *= 2

	input_dir = Input.get_vector("left", "right", "forward", "backward")
	var direction = (global_transform.rotated(Vector3.UP, -rotation_offset).basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if speed > 0:
		if input_dir == Vector2.ZERO:
			$AnimationPlayer.play("idle", -1, speed / 3)
		elif input_dir == Vector2.UP:
			$AnimationPlayer.play("forwards", -1, speed / 3)
		elif input_dir == Vector2.DOWN:
			$AnimationPlayer.play("backwards", -1, speed / 3)
		elif input_dir == Vector2.LEFT:
			$AnimationPlayer.play("left", -1, speed / 3)
		elif input_dir == Vector2.RIGHT:
			$AnimationPlayer.play("right", -1, speed / 3)

		if int($AnimationPlayer.current_animation_position*speed*17/6) % int($AnimationPlayer.current_animation_length*(speed*17/12)) == 4 && $AnimationPlayer.current_animation != "idle":
			$SoundEvents/StepSound.play()
	
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

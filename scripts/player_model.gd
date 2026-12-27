extends Node3D
class_name CricketPlayerModel

@export var team_color := Color(0.08, 0.28, 0.72)
@export var trim_color := Color(0.92, 0.94, 0.98)
@export var skin_color := Color(0.72, 0.48, 0.34)
@export var helmet_color := Color(0.06, 0.08, 0.12)
@export var show_bat := true
@export_range(0, 99, 1) var jersey_number := 7
@export var is_wicketkeeper := false

signal ball_collected(fielder: Node3D)
signal ball_caught(fielder: Node3D)
@export var catch_radius := 1.25
@export var catch_min_height := 1.35
@export var catch_max_height := 3.25

var animation_time := 0.0
var pose_elapsed := 0.0
var chase_target: Node3D
var chase_velocity := Vector3.ZERO
@export var chase_acceleration := 22.0
@export var chase_speed := 8.0
@export var pickup_radius := 0.85
@export var prediction_time := 0.22
@export var fielding_bounds := Vector2(22.0, 28.0)
var current_pose := "idle"
var _parts: Dictionary = {}
var _materials: Dictionary = {}

func _ready() -> void:
	_build_materials()
	_build_player()

func _process(delta: float) -> void:
	animation_time += delta
	pose_elapsed += delta
	_apply_pose()
	_update_chase(delta)

func chase_ball(target: Node3D) -> void:
	if not is_instance_valid(target):
		return
	if chase_target != target:
		chase_velocity = Vector3.ZERO
	chase_target = target
	play_pose("running")

func stop_chasing() -> void:
	chase_target = null
	chase_velocity = Vector3.ZERO
	play_pose("idle")

func _update_chase(delta: float) -> void:
	if not is_instance_valid(chase_target):
		chase_target = null
		return
	var target_position := chase_target.global_position
	if chase_target is CricketBall:
		var ball := chase_target as CricketBall
		var horizontal_velocity := Vector3(ball.linear_velocity.x, 0.0, ball.linear_velocity.z)
		target_position += horizontal_velocity * prediction_time
	var direction := target_position - global_position
	direction.y = 0.0
	var distance := direction.length()
	if chase_target is CricketBall:
		var live_ball := chase_target as CricketBall
		var effective_catch_radius := catch_radius + (0.3 if is_wicketkeeper else 0.0)
		if live_ball.global_position.y >= catch_min_height and live_ball.global_position.y <= catch_max_height and distance <= effective_catch_radius:
			chase_target = null
			play_pose("catching")
			ball_caught.emit(self)
			return
	var effective_pickup_radius := pickup_radius + (0.15 if is_wicketkeeper else 0.0)
	if distance <= effective_pickup_radius:
		chase_target = null
		play_pose("pickup")
		ball_collected.emit(self)
		return
	var step := direction / maxf(distance, 0.001)
	var speed_scale := clampf(distance / 3.0, 0.45, 1.0)
	var desired_velocity := step * chase_speed * speed_scale
	chase_velocity = chase_velocity.move_toward(desired_velocity, chase_acceleration * delta)
	global_position += chase_velocity * delta
	global_position.x = clampf(global_position.x, -fielding_bounds.x, fielding_bounds.x)
	global_position.z = clampf(global_position.z, -fielding_bounds.y, fielding_bounds.y)
	if step.length_squared() > 0.001:
		look_at(global_position + step, Vector3.UP)

func play_pose(pose_name: String) -> void:
	if ["idle", "batting", "bowling", "running", "celebration", "catching", "pickup", "diving", "throwing", "keeper_ready", "front_foot", "back_foot", "defensive", "lofted"].has(pose_name):
		if current_pose != pose_name:
			current_pose = pose_name
			pose_elapsed = 0.0

func set_team_colors(primary: Color, secondary: Color) -> void:
	team_color = primary
	trim_color = secondary
	if is_inside_tree():
		_rebuild()

func _rebuild() -> void:
	for child in get_children():
		remove_child(child)
		child.free()
	_parts.clear()
	_build_materials()
	_build_player()

func _build_materials() -> void:
	_materials = {
		"team": _mat(team_color, 0.25),
		"trim": _mat(trim_color, 0.35),
		"skin": _mat(skin_color, 0.45),
		"helmet": _mat(helmet_color, 0.2),
		"pad": _mat(Color(0.88, 0.89, 0.86), 0.65),
		"shoe": _mat(Color(0.08, 0.09, 0.11), 0.4),
		"bat": _mat(Color(0.68, 0.43, 0.19), 0.35),
		"rubber": _mat(Color(0.13, 0.14, 0.16), 0.7),
		"face_detail": _mat(Color(0.12, 0.07, 0.045), 0.55)
	}

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _build_player() -> void:
	var root := Node3D.new()
	root.name = "RigRoot"
	add_child(root)
	_parts["rig"] = root

	_add_capsule(root, "Torso", Vector3(0, 1.48, 0), Vector3(0.46, 0.62, 0.28), "team")
	_add_sphere(root, "ShoulderLeft", Vector3(-0.31, 1.78, 0), Vector3(0.2, 0.2, 0.2), "team")
	_add_sphere(root, "ShoulderRight", Vector3(0.31, 1.78, 0), Vector3(0.2, 0.2, 0.2), "team")
	_add_capsule(root, "Neck", Vector3(0, 1.91, 0), Vector3(0.12, 0.18, 0.13), "skin")
	_add_capsule(root, "Head", Vector3(0, 2.13, 0), Vector3(0.25, 0.29, 0.24), "skin")
	_add_sphere(root, "EarLeft", Vector3(-0.245, 2.13, 0), Vector3(0.065, 0.085, 0.07), "skin")
	_add_sphere(root, "EarRight", Vector3(0.245, 2.13, 0), Vector3(0.065, 0.085, 0.07), "skin")
	_add_sphere(root, "EyeLeft", Vector3(-0.085, 2.17, 0.205), Vector3(0.035, 0.028, 0.018), "face_detail")
	_add_sphere(root, "EyeRight", Vector3(0.085, 2.17, 0.205), Vector3(0.035, 0.028, 0.018), "face_detail")
	_add_sphere(root, "Nose", Vector3(0, 2.105, 0.235), Vector3(0.045, 0.065, 0.045), "skin")
	_add_sphere(root, "Helmet", Vector3(0, 2.31, -0.015), Vector3(0.29, 0.22, 0.28), "helmet")
	_add_box(root, "HelmetPeak", Vector3(0, 2.2, 0.22), Vector3(0.38, 0.045, 0.28), "helmet")
	_add_box(root, "HelmetSideGuardLeft", Vector3(-0.25, 2.07, 0.1), Vector3(0.045, 0.28, 0.12), "helmet")
	_add_box(root, "HelmetSideGuardRight", Vector3(0.25, 2.07, 0.1), Vector3(0.045, 0.28, 0.12), "helmet")
	for bar_index in range(5):
		var bar_x := -0.14 + float(bar_index) * 0.07
		_add_box(root, "HelmetGrillVertical%d" % bar_index, Vector3(bar_x, 2.055, 0.245), Vector3(0.018, 0.2, 0.025), "rubber")
	for bar_index in range(3):
		var bar_y := 1.99 + float(bar_index) * 0.065
		_add_box(root, "HelmetGrillHorizontal%d" % bar_index, Vector3(0, bar_y, 0.245), Vector3(0.32, 0.018, 0.025), "rubber")

	var arm_l := _make_pivot(root, "ArmLeft", Vector3(-0.39, 1.76, 0))
	_add_limb(arm_l, "UpperArm", Vector3(0, -0.22, 0), Vector3(0.14, 0.34, 0.14), "team")
	_add_limb(arm_l, "Forearm", Vector3(0, -0.55, 0.015), Vector3(0.12, 0.31, 0.12), "skin")
	var glove_scale := Vector3(0.19, 0.14, 0.16) if is_wicketkeeper else Vector3(0.15, 0.11, 0.13)
	_add_sphere(arm_l, "Glove", Vector3(0, -0.76, 0.05), glove_scale, "pad")
	_parts["arm_l"] = arm_l

	var arm_r := _make_pivot(root, "ArmRight", Vector3(0.39, 1.76, 0))
	_add_limb(arm_r, "UpperArm", Vector3(0, -0.22, 0), Vector3(0.14, 0.34, 0.14), "team")
	_add_limb(arm_r, "Forearm", Vector3(0, -0.55, 0.015), Vector3(0.12, 0.31, 0.12), "skin")
	_add_sphere(arm_r, "Glove", Vector3(0, -0.76, 0.05), glove_scale, "pad")
	_parts["arm_r"] = arm_r

	var leg_l := _make_pivot(root, "LegLeft", Vector3(-0.16, 1.12, 0))
	_add_limb(leg_l, "Thigh", Vector3(0, -0.23, 0), Vector3(0.17, 0.38, 0.18), "team")
	_add_limb(leg_l, "Pad", Vector3(0, -0.62, 0.08), Vector3(0.17, 0.42, 0.16), "pad")
	_add_box(leg_l, "Shoe", Vector3(0, -0.98, 0.12), Vector3(0.23, 0.12, 0.38), "shoe")
	_parts["leg_l"] = leg_l

	var leg_r := _make_pivot(root, "LegRight", Vector3(0.16, 1.12, 0))
	_add_limb(leg_r, "Thigh", Vector3(0, -0.23, 0), Vector3(0.17, 0.38, 0.18), "team")
	_add_limb(leg_r, "Pad", Vector3(0, -0.62, 0.08), Vector3(0.17, 0.42, 0.16), "pad")
	_add_box(leg_r, "Shoe", Vector3(0, -0.98, 0.12), Vector3(0.23, 0.12, 0.38), "shoe")
	_parts["leg_r"] = leg_r

	_add_box(root, "JerseyCollar", Vector3(0, 1.91, 0.015), Vector3(0.2, 0.055, 0.25), "trim")
	_add_box(root, "ChestStripe", Vector3(0, 1.61, 0.145), Vector3(0.48, 0.055, 0.025), "trim")
	_add_box(root, "ChestSeamLeft", Vector3(-0.205, 1.49, 0.147), Vector3(0.018, 0.22, 0.02), "trim")
	_add_box(root, "ChestSeamRight", Vector3(0.205, 1.49, 0.147), Vector3(0.018, 0.22, 0.02), "trim")
	_add_box(root, "WaistBand", Vector3(0, 1.13, 0), Vector3(0.43, 0.1, 0.29), "trim")
	_add_jersey_number(root, "FrontJerseyNumber", Vector3(0.0, 1.48, 0.292), 0.0028, 36, false)
	_add_jersey_number(root, "BackJerseyNumber", Vector3(0.0, 1.52, -0.292), 0.0032, 48, true)
	_add_box(arm_l, "SleeveCuff", Vector3(0, -0.39, 0), Vector3(0.155, 0.065, 0.155), "trim")
	_add_box(arm_r, "SleeveCuff", Vector3(0, -0.39, 0), Vector3(0.155, 0.065, 0.155), "trim")
	_add_box(leg_l, "PadStrapUpper", Vector3(0, -0.43, 0.09), Vector3(0.18, 0.035, 0.035), "rubber")
	_add_box(leg_l, "PadStrapLower", Vector3(0, -0.72, 0.09), Vector3(0.18, 0.035, 0.035), "rubber")
	_add_box(leg_r, "PadStrapUpper", Vector3(0, -0.43, 0.09), Vector3(0.18, 0.035, 0.035), "rubber")
	_add_box(leg_r, "PadStrapLower", Vector3(0, -0.72, 0.09), Vector3(0.18, 0.035, 0.035), "rubber")
	_add_box(leg_l, "ShoeSole", Vector3(0, -1.045, 0.12), Vector3(0.24, 0.035, 0.39), "rubber")
	_add_box(leg_r, "ShoeSole", Vector3(0, -1.045, 0.12), Vector3(0.24, 0.035, 0.39), "rubber")

	if show_bat:
		var bat := Node3D.new()
		bat.name = "Bat"
		bat.position = Vector3(0, -0.82, 0.08)
		arm_r.add_child(bat)
		_add_box(bat, "Blade", Vector3(0, -0.26, 0), Vector3(0.12, 0.56, 0.055), "bat")
		_add_box(bat, "Handle", Vector3(0, 0.12, 0), Vector3(0.055, 0.24, 0.055), "rubber")
		_parts["bat"] = bat

func _add_jersey_number(parent: Node3D, part_name: String, at: Vector3, pixel_scale: float, size: int, face_backwards: bool) -> void:
	var number := Label3D.new()
	number.name = part_name
	number.text = str(jersey_number)
	number.position = at
	number.pixel_size = pixel_scale
	number.font_size = size
	number.modulate = trim_color
	number.outline_size = 8
	number.outline_modulate = helmet_color
	if face_backwards:
		number.rotation.y = PI
	parent.add_child(number)

func _make_pivot(parent: Node3D, part_name: String, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = part_name
	pivot.position = at
	parent.add_child(pivot)
	return pivot

func _add_capsule(parent: Node3D, part_name: String, at: Vector3, scale_value: Vector3, material_key: String) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	_add_mesh(parent, part_name, at, scale_value, mesh, material_key)

func _add_limb(parent: Node3D, part_name: String, at: Vector3, scale_value: Vector3, material_key: String) -> void:
	_add_capsule(parent, part_name, at, scale_value, material_key)

func _add_sphere(parent: Node3D, part_name: String, at: Vector3, scale_value: Vector3, material_key: String) -> void:
	_add_mesh(parent, part_name, at, scale_value, SphereMesh.new(), material_key)

func _add_box(parent: Node3D, part_name: String, at: Vector3, scale_value: Vector3, material_key: String) -> void:
	_add_mesh(parent, part_name, at, scale_value, BoxMesh.new(), material_key)

func _add_mesh(parent: Node3D, part_name: String, at: Vector3, scale_value: Vector3, mesh: Mesh, material_key: String) -> void:
	var node := MeshInstance3D.new()
	node.name = part_name
	node.position = at
	node.scale = scale_value
	node.mesh = mesh
	node.material_override = _materials[material_key]
	parent.add_child(node)

func _apply_pose() -> void:
	var rig: Node3D = _parts.get("rig")
	if rig != null:
		rig.position = Vector3.ZERO
		rig.rotation = Vector3.ZERO
	var left_arm: Node3D = _parts.get("arm_l")
	var right_arm: Node3D = _parts.get("arm_r")
	var left_leg: Node3D = _parts.get("leg_l")
	var right_leg: Node3D = _parts.get("leg_r")
	if left_arm == null:
		return
	var swing := sin(animation_time * 7.0) * 0.45
	match current_pose:
		"batting":
			left_arm.rotation.x = -0.8
			right_arm.rotation.x = -1.15
			left_arm.rotation.z = -0.35
			right_arm.rotation.z = 0.35
			left_leg.rotation.x = -0.12
			right_leg.rotation.x = 0.12
		"front_foot":
			var drive_phase := smoothstep(0.0, 0.62, pose_elapsed)
			left_arm.rotation = Vector3(-0.72, 0.0, -0.28).lerp(Vector3(-1.65, 0.0, -0.62), drive_phase)
			right_arm.rotation = Vector3(-0.9, 0.0, 0.32).lerp(Vector3(-1.85, 0.0, 0.58), drive_phase)
			left_leg.rotation = Vector3(-0.18, 0.0, 0.0).lerp(Vector3(-0.62, 0.0, 0.0), drive_phase)
			right_leg.rotation = Vector3(0.08, 0.0, 0.0).lerp(Vector3(0.32, 0.0, 0.0), drive_phase)
			if rig != null:
				rig.rotation.y = -0.22 * drive_phase
		"back_foot":
			var backfoot_phase := smoothstep(0.0, 0.5, pose_elapsed)
			left_arm.rotation = Vector3(-0.95, 0.0, -0.35).lerp(Vector3(-1.75, 0.0, -0.68), backfoot_phase)
			right_arm.rotation = Vector3(-0.82, 0.0, 0.35).lerp(Vector3(-1.6, 0.0, 0.62), backfoot_phase)
			left_leg.rotation = Vector3(0.12, 0.0, 0.0).lerp(Vector3(0.38, 0.0, 0.0), backfoot_phase)
			right_leg.rotation = Vector3(-0.18, 0.0, 0.0).lerp(Vector3(-0.55, 0.0, 0.0), backfoot_phase)
			if rig != null:
				rig.rotation.y = 0.18 * backfoot_phase
		"defensive":
			var block_phase := smoothstep(0.0, 0.32, pose_elapsed)
			left_arm.rotation = Vector3(-0.5, 0.0, -0.2).lerp(Vector3(-0.82, 0.0, -0.3), block_phase)
			right_arm.rotation = Vector3(-0.55, 0.0, 0.2).lerp(Vector3(-0.9, 0.0, 0.3), block_phase)
			left_leg.rotation = Vector3(-0.04, 0.0, 0.0)
			right_leg.rotation = Vector3(0.04, 0.0, 0.0)
		"lofted":
			var loft_phase := smoothstep(0.0, 0.72, pose_elapsed)
			left_arm.rotation = Vector3(-0.85, 0.0, -0.3).lerp(Vector3(-2.25, 0.0, -0.62), loft_phase)
			right_arm.rotation = Vector3(-1.0, 0.0, 0.3).lerp(Vector3(-2.4, 0.0, 0.62), loft_phase)
			left_leg.rotation = Vector3(-0.1, 0.0, 0.0).lerp(Vector3(-0.32, 0.0, 0.0), loft_phase)
			right_leg.rotation = Vector3(0.08, 0.0, 0.0).lerp(Vector3(0.24, 0.0, 0.0), loft_phase)
			if rig != null:
				rig.rotation.y = -0.28 * loft_phase
		"bowling":
			# Gather, delivery stride, release and follow-through are blended over
			# one compact action so the mobile rig stays lightweight.
			var gather := smoothstep(0.0, 0.24, pose_elapsed)
			var release := smoothstep(0.24, 0.68, pose_elapsed)
			var follow := smoothstep(0.68, 1.08, pose_elapsed)
			var gather_left := Vector3(-0.35, 0.0, -0.18)
			var gather_right := Vector3(-1.25, 0.0, 0.62)
			var release_left := Vector3(-1.7, 0.0, -0.58)
			var release_right := Vector3(-2.65, 0.0, 0.16)
			var finish_left := Vector3(-1.15, 0.0, -0.32)
			var finish_right := Vector3(-2.0, 0.0, 0.05)
			left_arm.rotation = Vector3(-0.15, 0.0, -0.08).lerp(gather_left, gather)
			left_arm.rotation = left_arm.rotation.lerp(release_left, release)
			left_arm.rotation = left_arm.rotation.lerp(finish_left, follow)
			right_arm.rotation = Vector3(0.25, 0.0, 0.18).lerp(gather_right, gather)
			right_arm.rotation = right_arm.rotation.lerp(release_right, release)
			right_arm.rotation = right_arm.rotation.lerp(finish_right, follow)
			left_leg.rotation.x = lerpf(0.0, -0.48, release)
			right_leg.rotation.x = lerpf(0.0, 0.58, release)
			if rig != null:
				rig.rotation.x = lerpf(0.0, -0.16, release) + lerpf(0.0, 0.08, follow)
				rig.rotation.y = lerpf(0.0, -0.12, release)
		"running":
			if rig != null:
				var run_intensity := clampf(chase_velocity.length() / maxf(chase_speed, 0.01), 0.0, 1.0)
				rig.position.y = absf(sin(animation_time * 14.0)) * 0.045 * maxf(run_intensity, 0.25)
				rig.rotation.x = -0.08 * run_intensity
				rig.rotation.z = sin(animation_time * 7.0) * 0.025 * maxf(run_intensity, 0.25)
			left_arm.rotation.x = swing
			right_arm.rotation.x = -swing
			left_leg.rotation.x = -swing * 0.8
			right_leg.rotation.x = swing * 0.8
		"catching":
			left_arm.rotation.x = -2.8
			right_arm.rotation.x = -2.8
			left_arm.rotation.z = -0.35
			right_arm.rotation.z = 0.35
			left_leg.rotation.x = -0.08
			right_leg.rotation.x = 0.08
		"keeper_ready":
			if rig != null:
				rig.position.y = -0.12
			left_arm.rotation = Vector3(-0.95, 0.0, -0.3)
			right_arm.rotation = Vector3(-0.95, 0.0, 0.3)
			left_leg.rotation = Vector3(-0.42, 0.0, 0.0)
			right_leg.rotation = Vector3(-0.42, 0.0, 0.0)
		"throwing":
			var release := clampf((pose_elapsed - 0.12) / 0.3, 0.0, 1.0)
			left_arm.rotation = Vector3(-1.0, 0.0, -0.65)
			right_arm.rotation = Vector3(-1.05, 0.0, 0.72).lerp(Vector3(-2.35, 0.0, 0.18), release)
			if rig != null:
				rig.rotation.x = -0.06 * release
			left_leg.rotation.x = -0.12
			right_leg.rotation.x = 0.12
		"pickup":
			var scoop_phase := smoothstep(0.0, 0.42, pose_elapsed)
			left_arm.rotation = Vector3(-0.35, 0.0, -0.18).lerp(Vector3(-1.55, 0.0, -0.52), scoop_phase)
			right_arm.rotation = Vector3(-0.35, 0.0, 0.18).lerp(Vector3(-1.55, 0.0, 0.52), scoop_phase)
			left_leg.rotation = Vector3.ZERO.lerp(Vector3(-0.62, 0.0, 0.0), scoop_phase)
			right_leg.rotation = Vector3.ZERO.lerp(Vector3(-0.62, 0.0, 0.0), scoop_phase)
			if rig != null:
				rig.position.y = -0.28 * scoop_phase
		"diving":
			var dive_reach := smoothstep(0.0, 0.3, pose_elapsed)
			var dive_landing := smoothstep(0.3, 0.62, pose_elapsed)
			left_arm.rotation = Vector3(-0.45, 0.0, -0.25).lerp(Vector3(-2.15, 0.0, -0.85), dive_reach)
			right_arm.rotation = Vector3(-0.45, 0.0, 0.25).lerp(Vector3(-2.15, 0.0, 0.85), dive_reach)
			left_leg.rotation = Vector3.ZERO.lerp(Vector3(0.75, 0.0, 0.0), dive_reach)
			right_leg.rotation = Vector3.ZERO.lerp(Vector3(-0.5, 0.0, 0.0), dive_reach)
			if rig != null:
				rig.position.y = lerpf(0.0, -0.34, dive_landing)
				rig.rotation.z = -0.22 * dive_reach
		"celebration":
			left_arm.rotation.x = -2.4
			right_arm.rotation.x = -2.4
			left_arm.rotation.z = -0.7
			right_arm.rotation.z = 0.7
		_:
			left_arm.rotation = Vector3.ZERO
			right_arm.rotation = Vector3.ZERO
			left_leg.rotation = Vector3.ZERO
			right_leg.rotation = Vector3.ZERO

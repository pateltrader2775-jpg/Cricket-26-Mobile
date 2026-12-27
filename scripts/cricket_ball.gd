extends RigidBody3D
class_name CricketBall

@export var bounce_factor: float = 0.72
@export var air_drag: float = 0.015
@export var spin_strength: float = 0.0
var swing_acceleration: float = 0.0
@export var boundary_radius_x := 25.0
@export var boundary_radius_z := 31.0
@export var ground_roll_damping := 1.8
@export var ground_speed_cutoff := 0.22
var boundary_triggered := false
var grounded := false
var has_bounced := false

signal boundary_crossed(is_six: bool)

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4
	continuous_cd = true
	linear_damp = air_drag
	angular_damp = 0.08
	boundary_triggered = false
	grounded = false

func bowl(velocity: Vector3, spin: Vector3 = Vector3.ZERO, swing: float = 0.0) -> void:
	boundary_triggered = false
	grounded = false
	has_bounced = false
	linear_velocity = velocity
	angular_velocity = spin * spin_strength
	swing_acceleration = swing

func apply_bat_hit(direction: Vector3, power: float) -> void:
	var normalized_direction := direction.normalized()
	var safe_power := clampf(power, 0.0, 35.0)
	apply_central_impulse(normalized_direction * safe_power * mass)
	var sidespin := Vector3(normalized_direction.z, 0.0, -normalized_direction.x)
	angular_velocity += sidespin * safe_power * 0.12

func _physics_process(_delta: float) -> void:
	if boundary_triggered:
		return
	var normalized_x := global_position.x / boundary_radius_x
	var normalized_z := global_position.z / boundary_radius_z
	if normalized_x * normalized_x + normalized_z * normalized_z >= 1.0:
		boundary_triggered = true
		boundary_crossed.emit(not has_bounced and global_position.y > 1.5)

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	grounded = false
	if not is_zero_approx(swing_acceleration):
		state.apply_central_force(Vector3(swing_acceleration, 0.0, 0.0) * mass)
	for i in range(state.get_contact_count()):
		var normal := state.get_contact_local_normal(i)
		if normal.y > 0.65:
			grounded = true
			if state.linear_velocity.y < -0.2:
				has_bounced = true
			if state.linear_velocity.y < 0.0:
				state.linear_velocity.y = absf(state.linear_velocity.y) * bounce_factor
	if grounded:
		var horizontal := Vector3(state.linear_velocity.x, 0.0, state.linear_velocity.z)
		horizontal = horizontal.move_toward(Vector3.ZERO, ground_roll_damping * state.step)
		if horizontal.length() < ground_speed_cutoff:
			horizontal = Vector3.ZERO
		state.linear_velocity.x = horizontal.x
		state.linear_velocity.z = horizontal.z

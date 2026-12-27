extends RigidBody3D
class_name CricketBall

@export var bounce_factor: float = 0.72
@export var air_drag: float = 0.015
@export var spin_strength: float = 0.0
var swing_acceleration: float = 0.0

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4
	continuous_cd = true
	linear_damp = air_drag
	angular_damp = 0.08

func bowl(velocity: Vector3, spin: Vector3 = Vector3.ZERO, swing: float = 0.0) -> void:
	linear_velocity = velocity
	angular_velocity = spin * spin_strength
	swing_acceleration = swing

func apply_bat_hit(direction: Vector3, power: float) -> void:
	var normalized_direction := direction.normalized()
	var safe_power := clampf(power, 0.0, 35.0)
	apply_central_impulse(normalized_direction * safe_power * mass)
	var sidespin := Vector3(normalized_direction.z, 0.0, -normalized_direction.x)
	angular_velocity += sidespin * safe_power * 0.12

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if not is_zero_approx(swing_acceleration):
		state.apply_central_force(Vector3(swing_acceleration, 0.0, 0.0) * mass)
	for i in range(state.get_contact_count()):
		var normal := state.get_contact_local_normal(i)
		if normal.y > 0.65 and state.linear_velocity.y < 0.0:
			state.linear_velocity.y = absf(state.linear_velocity.y) * bounce_factor

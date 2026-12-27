extends RefCounted
class_name BowlingRunup

static func get_progress(elapsed: float, duration: float) -> float:
	if duration <= 0.0:
		return 1.0
	return smoothstep(0.0, 1.0, clampf(elapsed / duration, 0.0, 1.0))

static func get_position(start: Vector3, finish: Vector3, elapsed: float, duration: float) -> Vector3:
	return start.lerp(finish, get_progress(elapsed, duration))

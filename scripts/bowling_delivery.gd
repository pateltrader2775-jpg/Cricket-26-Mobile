extends RefCounted
class_name BowlingDelivery

const TYPES := ["FAST", "INSWING", "OUTSWING", "SPIN"]

static func get_profile(index: int) -> Dictionary:
	match posmod(index, TYPES.size()):
		0:
			return {"name":"FAST", "speed":13.5, "lateral":0.0, "spin":Vector3.ZERO, "swing":0.0}
		1:
			return {"name":"INSWING", "speed":11.6, "lateral":-0.8, "spin":Vector3(0,1.8,0), "swing":-0.7}
		2:
			return {"name":"OUTSWING", "speed":11.6, "lateral":0.8, "spin":Vector3(0,-1.8,0), "swing":0.7}
		_:
			return {"name":"SPIN", "speed":8.4, "lateral":0.35, "spin":Vector3(0,7.0,1.2), "swing":0.0}

static func get_velocity(profile: Dictionary, line_offset: float = 0.0) -> Vector3:
	return Vector3(float(profile.lateral) + line_offset, -0.1, float(profile.speed))

static func get_types() -> Array:
	return TYPES.duplicate()

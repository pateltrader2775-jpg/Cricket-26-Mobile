extends RefCounted
class_name ShotPlacement

static func classify(direction: Vector3, is_lofted: bool = false) -> Dictionary:
	var horizontal := Vector2(direction.x, direction.z)
	if horizontal.length_squared() < 0.0001:
		return {"zone":"STRAIGHT","side":"STRAIGHT","lofted":is_lofted}
	var side := "OFF SIDE" if horizontal.x >= 0.0 else "LEG SIDE"
	var zone := "SQUARE"
	if absf(horizontal.z) > absf(horizontal.x) * 1.35:
		zone = "STRAIGHT" if horizontal.z < 0.0 else "BEHIND SQUARE"
	elif absf(horizontal.x) > absf(horizontal.z) * 1.35:
		zone = "POINT" if horizontal.x > 0.0 else "SQUARE LEG"
	else:
		zone = "COVER" if horizontal.x > 0.0 else "MIDWICKET"
	return {"zone":zone,"side":side,"lofted":is_lofted}

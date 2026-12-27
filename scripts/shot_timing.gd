extends RefCounted
class_name ShotTiming

const PERFECT_LIMIT := 0.28
const GOOD_LIMIT := 0.72

static func assess(distance: float, maximum_distance: float = 1.45) -> Dictionary:
	var safe_distance := maxf(distance, 0.0)
	if safe_distance > maximum_distance:
		return {"grade":"MISS","multiplier":0.0,"contact":false}
	if safe_distance <= PERFECT_LIMIT:
		return {"grade":"PERFECT","multiplier":1.15,"contact":true}
	if safe_distance <= GOOD_LIMIT:
		return {"grade":"GOOD","multiplier":1.0,"contact":true}
	return {"grade":"RUSHED","multiplier":0.72,"contact":true}

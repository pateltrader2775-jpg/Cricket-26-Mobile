extends RefCounted
class_name CricketShot

static func resolve_runs(power: float) -> int:
	if power >= 28.0:
		return 6
	if power >= 18.0:
		return 4
	if power >= 10.0:
		return 2
	return 1

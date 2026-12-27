extends RefCounted
class_name RunBetweenWickets

var completed_runs: int = 0
var running: bool = false
var end_index: int = 0
var diving: bool = false

func start_run() -> bool:
	if running:
		return false
	running = true
	diving = false
	return true

func complete_run() -> bool:
	if not running:
		return false
	running = false
	diving = false
	completed_runs += 1
	end_index = 1 - end_index
	return true

func throw_target_is_batter_end() -> bool:
	# The batter starts at the batter end (index 0) and runs to the opposite end.
	# After each completed run, the target alternates with end_index.
	return end_index == 1

func attempt_dive() -> bool:
	if not running or diving:
		return false
	diving = true
	return true

# Returns true when the fielder arrives before the batter makes the crease.
# A timed dive gives the batter a safe-arrival window in this prototype.
func resolve_fielding_pickup() -> bool:
	if not running:
		return false
	if diving:
		complete_run()
		return false
	running = false
	return true

func finish() -> int:
	running = false
	diving = false
	return completed_runs

func reset() -> void:
	completed_runs = 0
	running = false
	diving = false
	end_index = 0

# Smooth, deterministic batter travel between the two creases.
static func get_run_position(start: Vector3, finish: Vector3, elapsed: float, duration: float) -> Vector3:
	var progress := clampf(elapsed / maxf(duration, 0.001), 0.0, 1.0)
	return start.lerp(finish, smoothstep(0.0, 1.0, progress))

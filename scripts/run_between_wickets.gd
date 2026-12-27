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

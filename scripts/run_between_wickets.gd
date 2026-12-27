extends RefCounted
class_name RunBetweenWickets

var completed_runs: int = 0
var running: bool = false
var end_index: int = 0

func start_run() -> bool:
	if running:
		return false
	running = true
	return true

func complete_run() -> bool:
	if not running:
		return false
	running = false
	completed_runs += 1
	end_index = 1 - end_index
	return true

func finish() -> int:
	running = false
	return completed_runs

func reset() -> void:
	completed_runs = 0
	running = false
	end_index = 0

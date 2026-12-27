extends SceneTree

const RunSystem = preload("res://scripts/run_between_wickets.gd")

func _initialize() -> void:
	var runs = RunSystem.new()
	assert(runs.completed_runs == 0)
	assert(runs.start_run())
	assert(not runs.start_run())
	assert(runs.complete_run())
	assert(runs.completed_runs == 1 and runs.end_index == 1)
	assert(not runs.complete_run())
	assert(runs.start_run())
	assert(runs.complete_run())
	assert(runs.completed_runs == 2 and runs.end_index == 0)
	assert(runs.finish() == 2)
	runs.reset()
	assert(runs.completed_runs == 0 and not runs.running and runs.end_index == 0)
	print("PASS: running-between-wickets state tests")
	quit(0)

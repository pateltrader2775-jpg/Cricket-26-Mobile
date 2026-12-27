extends SceneTree

const RunSystem = preload("res://scripts/run_between_wickets.gd")

func _initialize() -> void:
	_test_run_and_strike_rotation()
	_test_run_out_before_crease()
	_test_dive_safe_arrival()
	_test_throw_target_alternates()
	_test_idle_pickup_and_reset()
	_test_smooth_crease_travel()
	print("PASS: running, run-out, dive, and alternating throw-target tests")
	quit(0)

func _test_run_and_strike_rotation() -> void:
	var runs = RunSystem.new()
	assert(runs.start_run())
	assert(not runs.start_run())
	assert(runs.complete_run())
	assert(runs.completed_runs == 1 and runs.end_index == 1)
	assert(runs.start_run())
	assert(runs.complete_run())
	assert(runs.completed_runs == 2 and runs.end_index == 0)

func _test_run_out_before_crease() -> void:
	var runs = RunSystem.new()
	assert(runs.start_run())
	assert(runs.resolve_fielding_pickup())
	assert(not runs.running)
	assert(runs.completed_runs == 0)

func _test_dive_safe_arrival() -> void:
	var runs = RunSystem.new()
	assert(runs.start_run())
	assert(runs.attempt_dive())
	assert(not runs.attempt_dive())
	assert(not runs.resolve_fielding_pickup())
	assert(not runs.running)
	assert(runs.completed_runs == 1)
	assert(runs.end_index == 1)


func _test_throw_target_alternates() -> void:
	var runs = RunSystem.new()
	assert(not runs.throw_target_is_batter_end()) # First run targets bowler end.
	assert(runs.start_run())
	assert(runs.complete_run())
	assert(runs.throw_target_is_batter_end()) # Return run targets batter end.
	assert(runs.start_run())
	assert(runs.complete_run())
	assert(not runs.throw_target_is_batter_end()) # Next run alternates again.

func _test_idle_pickup_and_reset() -> void:
	var runs = RunSystem.new()
	assert(not runs.resolve_fielding_pickup())
	assert(runs.start_run())
	assert(runs.complete_run())
	assert(runs.finish() == 1)
	runs.reset()
	assert(runs.completed_runs == 0)
	assert(not runs.running and not runs.diving and runs.end_index == 0)

func _test_smooth_crease_travel() -> void:
	var start := Vector3(0.0, 0.0, 2.1)
	var finish := Vector3(0.0, 0.0, -7.0)
	var halfway: Vector3 = RunSystem.get_run_position(start, finish, 0.4, 0.8)
	assert(halfway.z < start.z and halfway.z > finish.z, "Batter should travel continuously between creases")
	assert(RunSystem.get_run_position(start, finish, 0.0, 0.8).is_equal_approx(start))
	assert(RunSystem.get_run_position(start, finish, 0.8, 0.8).is_equal_approx(finish))

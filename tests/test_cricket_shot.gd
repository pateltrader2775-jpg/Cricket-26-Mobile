extends SceneTree

func _initialize() -> void:
	assert(CricketShot.resolve_runs(5.0) == 1)
	assert(CricketShot.resolve_runs(12.0) == 2)
	assert(CricketShot.resolve_runs(22.0) == 4)
	assert(CricketShot.resolve_runs(30.0) == 6)
	print("PASS: shot outcome thresholds")
	quit(0)

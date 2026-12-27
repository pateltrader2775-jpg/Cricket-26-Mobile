extends SceneTree

const RUNUP = preload("res://scripts/bowling_runup.gd")

func _initialize() -> void:
	var start := Vector3(0.0, 0.0, -7.0)
	var finish := Vector3(0.0, 0.0, -6.45)
	var initial := RUNUP.get_position(start, finish, 0.0, 0.58)
	var midpoint := RUNUP.get_position(start, finish, 0.29, 0.58)
	var final := RUNUP.get_position(start, finish, 0.58, 0.58)
	assert(initial.is_equal_approx(start), "Run-up must begin at the bowler's mark")
	assert(midpoint.z > start.z and midpoint.z < finish.z, "Run-up must advance smoothly toward the crease")
	assert(final.is_equal_approx(finish), "Run-up must finish at the delivery stride mark")
	assert(is_equal_approx(RUNUP.get_progress(0.29, 0.58), 0.5), "Run-up easing should be symmetric at its midpoint")
	assert(RUNUP.get_position(start, finish, 1.0, 0.0).is_equal_approx(finish), "Zero-duration run-up must resolve safely to its endpoint")
	print("PASS: bowling run-up easing and delivery stride")
	quit(0)

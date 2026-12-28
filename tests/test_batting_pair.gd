extends SceneTree

const Pair = preload("res://scripts/batting_pair.gd")

func _initialize() -> void:
	assert(is_equal_approx(Pair.opposite_crease_z(2.1), -7.0))
	assert(is_equal_approx(Pair.opposite_crease_z(-7.0), 2.1))
	assert(Pair.next_batter_index(0, 1, 11) == 2)
	assert(Pair.next_batter_index(4, 2, 11) == 5)
	assert(Pair.next_batter_index(9, 10, 11) == -1)
	assert(not Pair.roles_swap_after_completed_runs(0))
	assert(Pair.roles_swap_after_completed_runs(1))
	assert(not Pair.roles_swap_after_completed_runs(2))
	assert(Pair.roles_swap_after_completed_runs(3))
	print("PASS: batting pair position and roster rules")
	quit(0)

extends SceneTree

const Rotation = preload("res://scripts/bowling_rotation.gd")

func _initialize() -> void:
	_test_over_limits()
	_test_rotation_and_quota()
	_test_no_eligible_bowler()
	print("PASS: bowling rotation tests")
	quit(0)

func _test_over_limits() -> void:
	assert(Rotation.get_max_overs_per_bowler(20, 5) == 4)
	assert(Rotation.get_max_overs_per_bowler(10, 5) == 2)
	assert(Rotation.get_max_overs_per_bowler(5, 5) == 1)
	assert(Rotation.get_max_overs_per_bowler(2, 5) == 1)

func _test_rotation_and_quota() -> void:
	var indices: Array[int] = [6, 7, 8, 9, 10]
	var counts := {6: 1, 7: 1, 8: 0, 9: 0, 10: 0}
	assert(Rotation.select_next_bowler(indices, counts, 6, 2) == 7)
	counts = Rotation.record_completed_over(counts, 6)
	assert(counts[6] == 2)
	assert(Rotation.select_next_bowler(indices, counts, 6, 2) == 8)
	counts = {6: 2, 7: 2, 8: 2, 9: 2, 10: 1}
	assert(Rotation.select_next_bowler(indices, counts, 9, 2) == 10)

func _test_no_eligible_bowler() -> void:
	var indices: Array[int] = [6, 7, 8, 9, 10]
	var counts := {6: 2, 7: 2, 8: 2, 9: 2, 10: 2}
	assert(Rotation.select_next_bowler(indices, counts, 10, 2) == -1)

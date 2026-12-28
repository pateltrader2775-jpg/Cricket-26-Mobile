extends SceneTree

const MatchStateScript = preload("res://scripts/match_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_basic_scoring()
	_test_extras_and_legal_balls()
	_test_strike_rotation_and_over_end()
	_test_wickets_and_dismissal_restrictions()
	_test_completed_runs_before_run_out()
	_test_chase_and_result()
	_test_second_innings_and_target_not_reached()
	_test_tied_match_result()
	_test_extra_run_strike_rotation()
	_test_invalid_inputs_and_reset()
	print("PASS: expanded cricket rules tests")
	quit(0)

func _new_state(overs: int = 2, wickets_limit: int = 10):
	var state = MatchStateScript.new()
	root.add_child(state)
	state.overs_limit = overs
	state.wickets_limit = wickets_limit
	return state

func _test_basic_scoring() -> void:
	var state = _new_state(1)
	assert(state.record_delivery(4))
	assert(state.runs == 4 and state.legal_balls == 1)
	assert(state.get_score_text() == "4/0")
	assert(state.get_overs_text() == "0.1")
	assert(state.record_delivery(1))
	assert(state.batting_end == 0, "A completed run changes striker identity, not the crease")
	state.queue_free()

func _test_extras_and_legal_balls() -> void:
	var state = _new_state(2)
	assert(state.record_delivery(0, "wide", 1, 0))
	assert(state.runs == 1 and state.legal_balls == 0)
	assert(state.record_delivery(2, "no_ball", 1, 0))
	assert(state.runs == 4 and state.legal_balls == 0)
	assert(not state.record_delivery(0, "no_ball", 1, 0, true, "bowled"))
	assert(state.record_delivery(0, "bye", 2, 2))
	assert(state.runs == 6 and state.legal_balls == 1)
	assert(state.record_delivery(0, "leg_bye", 1, 1))
	assert(state.runs == 7 and state.legal_balls == 2)
	state.queue_free()

func _test_strike_rotation_and_over_end() -> void:
	var state = _new_state(2)
	assert(state.record_delivery(1))
	assert(state.batting_end == 0)
	assert(state.record_delivery(0))
	assert(state.batting_end == 0)
	for i in range(4):
		assert(state.record_delivery(0))
	assert(state.legal_balls == 6)
	assert(state.batting_end == 1, "The striker crease changes at the end of the over")
	assert(state.get_overs_text() == "1.0")
	state.queue_free()

func _test_wickets_and_dismissal_restrictions() -> void:
	var state = _new_state(2, 2)
	assert(not state.record_delivery(0, "wide", 1, 0, true, "bowled"))
	assert(not state.record_delivery(0, "no_ball", 1, 0, true, "caught"))
	assert(state.record_delivery(0, "no_ball", 1, 0, true, "run_out"))
	assert(state.wickets == 1 and state.legal_balls == 0)
	assert(state.record_delivery(0, "wide", 1, 0, true, "stumped"))
	assert(state.wickets == 2 and state.innings_over)
	assert(state.result == "ALL_OUT")
	assert(not state.record_delivery(1))
	state.queue_free()

	var catch_state = _new_state(2, 10)
	assert(catch_state.record_delivery(0, "none", 0, 0, true, "caught"))
	assert(catch_state.wickets == 1 and catch_state.legal_balls == 1)
	catch_state.queue_free()

func _test_completed_runs_before_run_out() -> void:
	var state = _new_state(2)
	assert(state.record_delivery(0, MatchStateScript.EXTRA_NONE, 0, 1, true, "run_out"))
	assert(state.runs == 1 and state.wickets == 1 and state.legal_balls == 1)
	assert(state.batting_end == 0, "Run-out completed runs are resolved by the pair controller")
	state.queue_free()

func _test_chase_and_result() -> void:
	var state = _new_state(2)
	assert(state.start_chase(5))
	assert(not state.start_chase(8))
	assert(state.record_delivery(4))
	assert(not state.innings_over)
	assert(state.record_delivery(1))
	assert(state.innings_over)
	assert(state.result == "TARGET_REACHED")
	state.queue_free()

func _test_second_innings_and_target_not_reached() -> void:
	var state = _new_state(1, 2)
	assert(state.record_delivery(3))
	for i in range(5):
		assert(state.record_delivery(0))
	assert(state.innings_over and state.result == "OVERS_COMPLETE")
	assert(state.begin_second_innings(4))
	assert(state.innings_number == 2 and state.runs == 0 and state.legal_balls == 0)
	assert(state.target_runs == 4 and not state.innings_over)
	for i in range(6):
		assert(state.record_delivery(0))
	assert(state.innings_over and state.result == "TARGET_NOT_REACHED")
	assert(state.get_result_text() == "Target not reached")
	assert(not state.begin_second_innings(5))
	state.queue_free()

func _test_tied_match_result() -> void:
	var state = _new_state(1)
	assert(state.record_delivery(2))
	for i in range(5):
		assert(state.record_delivery(0))
	assert(state.begin_second_innings(3))
	assert(state.record_delivery(2))
	for i in range(5):
		assert(state.record_delivery(0))
	assert(state.innings_over and state.result == "TIED")
	assert(state.get_result_text() == "Match tied")
	state.queue_free()
func _test_extra_run_strike_rotation() -> void:
	var state = _new_state(2)
	assert(state.record_delivery(0, MatchStateScript.EXTRA_BYE, 1, 1))
	assert(state.batting_end == 0, "The batting-pair controller handles odd-run striker changes")
	assert(state.record_delivery(0, MatchStateScript.EXTRA_WIDE, 2, 1))
	assert(state.batting_end == 0, "A wide does not directly change the striker crease")
	state.queue_free()

func _test_invalid_inputs_and_reset() -> void:
	var state = _new_state(1)
	assert(not state.record_delivery(-1))
	assert(not state.record_delivery(0, "unknown", 0))
	assert(not state.record_delivery(0, "none", 1))
	assert(not state.record_delivery(0, "wide", 0))
	assert(state.record_delivery(2))
	state.reset_innings()
	assert(state.runs == 0 and state.wickets == 0 and state.legal_balls == 0)
	assert(not state.innings_over and state.batting_end == 0 and state.result == "")
	assert(state.record_delivery(0))
	state.queue_free()

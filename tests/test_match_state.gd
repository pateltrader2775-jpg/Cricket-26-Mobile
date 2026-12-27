extends SceneTree

const MatchStateScript = preload("res://scripts/match_state.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var state = MatchStateScript.new()
	root.add_child(state)
	state.overs_limit = 1
	state.wickets_limit = 10

	assert(state.add_runs(4))
	assert(state.runs == 4)
	assert(state.legal_balls == 1)
	assert(state.get_score_text() == "4/0")
	assert(state.get_overs_text() == "0.1")

	assert(state.add_extras(1, false))
	assert(state.runs == 5)
	assert(state.legal_balls == 1)

	for i in range(5):
		assert(state.add_runs(1))
	assert(state.get_overs_text() == "1.0")
	assert(state.innings_over)
	assert(not state.add_runs(6))

	state.reset_innings()
	assert(state.runs == 0)
	assert(state.wickets == 0)
	assert(state.legal_balls == 0)
	assert(not state.innings_over)

	state.wickets_limit = 1
	assert(state.add_wicket())
	assert(state.innings_over)
	assert(not state.add_wicket())

	print("PASS: match-state tests")
	quit(0)

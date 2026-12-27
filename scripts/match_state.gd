extends Node
class_name MatchState

signal score_changed(runs: int, wickets: int, legal_balls: int)
signal innings_complete

@export_range(1, 50, 1) var overs_limit: int = 2
@export_range(1, 10, 1) var wickets_limit: int = 10

var runs: int = 0
var wickets: int = 0
var legal_balls: int = 0
var innings_over: bool = false

func reset_innings() -> void:
	runs = 0
	wickets = 0
	legal_balls = 0
	innings_over = false
	score_changed.emit(runs, wickets, legal_balls)

func add_runs(value: int, legal_delivery: bool = true) -> bool:
	if innings_over or value < 0:
		return false
	runs += value
	if legal_delivery:
		legal_balls += 1
	_update_state()
	return true

func add_wicket(legal_delivery: bool = true) -> bool:
	if innings_over:
		return false
	wickets += 1
	if legal_delivery:
		legal_balls += 1
	_update_state()
	return true

func add_extras(value: int, legal_delivery: bool = false) -> bool:
	if innings_over or value < 0:
		return false
	runs += value
	if legal_delivery:
		legal_balls += 1
	_update_state()
	return true

func get_overs_text() -> String:
	return "%d.%d" % [int(legal_balls / 6), legal_balls % 6]

func get_score_text() -> String:
	return "%d/%d" % [runs, wickets]

func _update_state() -> void:
	score_changed.emit(runs, wickets, legal_balls)
	if wickets >= wickets_limit or legal_balls >= overs_limit * 6:
		if not innings_over:
			innings_over = true
			innings_complete.emit()

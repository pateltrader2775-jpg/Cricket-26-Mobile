extends Node
class_name MatchState

signal score_changed(runs: int, wickets: int, legal_balls: int)
signal innings_complete
signal target_reached

const EXTRA_NONE := "none"
const EXTRA_WIDE := "wide"
const EXTRA_NO_BALL := "no_ball"
const EXTRA_BYE := "bye"
const EXTRA_LEG_BYE := "leg_bye"

@export_range(1, 50, 1) var overs_limit: int = 2
@export_range(1, 10, 1) var wickets_limit: int = 10

var runs: int = 0
var wickets: int = 0
var legal_balls: int = 0
var innings_over: bool = false
var target_runs: int = 0
var batting_end: int = 0
var result: String = ""
var innings_number: int = 1

func reset_innings() -> void:
	runs = 0
	wickets = 0
	legal_balls = 0
	innings_over = false
	target_runs = 0
	batting_end = 0
	result = ""
	innings_number = 1
	score_changed.emit(runs, wickets, legal_balls)

func start_chase(target: int) -> bool:
	if target <= 0 or legal_balls != 0 or runs != 0 or wickets != 0 or innings_over or target_runs != 0:
		return false
	target_runs = target
	return true

# Records one delivery.
# extra_runs is the total extras charged on this delivery, including any penalty.
# completed_runs is the number of runs physically completed by the batters.
# wicket_type is used to enforce the basic no-ball/wide dismissal restrictions.
func record_delivery(
		batter_runs: int = 0,
		extra_type: String = EXTRA_NONE,
		extra_runs: int = 0,
		completed_runs: int = 0,
		wicket: bool = false,
		wicket_type: String = "bowled"
	) -> bool:
	if innings_over or batter_runs < 0 or extra_runs < 0 or completed_runs < 0:
		return false

	var kind := extra_type.to_lower()
	if not [EXTRA_NONE, EXTRA_WIDE, EXTRA_NO_BALL, EXTRA_BYE, EXTRA_LEG_BYE].has(kind):
		return false
	if kind == EXTRA_NONE and extra_runs != 0:
		return false
	if kind == EXTRA_WIDE and (extra_runs < 1 or batter_runs != 0):
		return false
	if kind == EXTRA_NO_BALL and extra_runs < 1:
		return false
	if (kind == EXTRA_BYE or kind == EXTRA_LEG_BYE) and (extra_runs < 1 or batter_runs != 0):
		return false
	if wicket:
		var dismissal := wicket_type.to_lower()
		if not ["bowled", "caught", "lbw", "run_out", "stumped", "hit_wicket"].has(dismissal):
			return false
		if kind == EXTRA_NO_BALL and dismissal != "run_out":
			return false
		if kind == EXTRA_WIDE and not ["run_out", "stumped", "hit_wicket"].has(dismissal):
			return false

	var legal_delivery := kind != EXTRA_WIDE and kind != EXTRA_NO_BALL
	var delivery_runs := batter_runs + extra_runs
	if kind == EXTRA_NONE or kind == EXTRA_NO_BALL:
		delivery_runs += completed_runs
	runs += delivery_runs
	if wicket:
		wickets += 1
	if legal_delivery:
		legal_balls += 1

	var strike_runs := completed_runs
	if kind == EXTRA_NONE or kind == EXTRA_NO_BALL:
		strike_runs += batter_runs
	if strike_runs % 2 == 1:
		batting_end = 1 - batting_end
	if legal_delivery and legal_balls > 0 and legal_balls % 6 == 0:
		batting_end = 1 - batting_end

	_update_state()
	return true

# Compatibility helpers used by the simple practice HUD.
func add_runs(value: int, legal_delivery: bool = true) -> bool:
	if value < 0:
		return false
	return record_delivery(value, EXTRA_NONE if legal_delivery else EXTRA_NO_BALL,
		0 if legal_delivery else 1, 0)

func add_wicket(legal_delivery: bool = true) -> bool:
	return record_delivery(0, EXTRA_NONE if legal_delivery else EXTRA_NO_BALL,
		0 if legal_delivery else 1, 0, true, "bowled" if legal_delivery else "run_out")

func add_extras(value: int, legal_delivery: bool = false) -> bool:
	if value < 0:
		return false
	if legal_delivery:
		return record_delivery(0, EXTRA_BYE, value, value)
	return record_delivery(0, EXTRA_WIDE, max(1, value), max(0, value - 1))

func get_overs_text() -> String:
	return "%d.%d" % [int(legal_balls / 6), legal_balls % 6]

func get_score_text() -> String:
	return "%d/%d" % [runs, wickets]

func get_balls_remaining() -> int:
	return max(0, overs_limit * 6 - legal_balls)

func _update_state() -> void:
	score_changed.emit(runs, wickets, legal_balls)
	if target_runs > 0 and runs >= target_runs:
		result = "TARGET_REACHED"
		if not innings_over:
			innings_over = true
			target_reached.emit()
			innings_complete.emit()
	elif wickets >= wickets_limit:
		result = "ALL_OUT"
		_finish_innings()
	elif legal_balls >= overs_limit * 6:
		result = "OVERS_COMPLETE"
		_finish_innings()

func _finish_innings() -> void:
	if not innings_over:
		if target_runs > 0 and runs < target_runs:
			result = "TIED" if runs == target_runs - 1 else "TARGET_NOT_REACHED"
		innings_over = true
		innings_complete.emit()

func begin_second_innings(target: int) -> bool:
	if not innings_over or innings_number != 1 or target <= 0:
		return false
	runs = 0
	wickets = 0
	legal_balls = 0
	innings_over = false
	target_runs = target
	batting_end = 0
	result = ""
	innings_number = 2
	score_changed.emit(runs, wickets, legal_balls)
	return true

func get_result_text() -> String:
	match result:
		"TARGET_REACHED":
			return "Chase successful"
		"TARGET_NOT_REACHED":
			return "Target not reached"
		"TIED":
			return "Match tied"
		"ALL_OUT":
			return "All out"
		"OVERS_COMPLETE":
			return "Overs complete"
		_:
			return "In progress"

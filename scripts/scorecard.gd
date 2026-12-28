extends RefCounted
class_name CricketScorecard

var batters: Dictionary = {}
var bowlers: Dictionary = {}
var overs: Array[Dictionary] = []
var current_over_runs := 0
var current_over_wickets := 0
var current_over_legal_balls := 0
var total_runs := 0
var total_wickets := 0
var total_legal_balls := 0
var total_extras := 0
var dot_balls := 0
var extras: Dictionary = {"wides": 0, "no_balls": 0, "byes": 0, "leg_byes": 0}

func reset() -> void:
	batters.clear()
	bowlers.clear()
	overs.clear()
	current_over_runs = 0
	current_over_wickets = 0
	current_over_legal_balls = 0
	total_runs = 0
	total_wickets = 0
	total_legal_balls = 0
	total_extras = 0
	dot_balls = 0
	extras = {"wides": 0, "no_balls": 0, "byes": 0, "leg_byes": 0}

func record_delivery(batter_name: String, bowler_name: String, batter_runs: int = 0, extra_type: String = "none", extra_runs: int = 0, legal_ball: bool = true, wicket_type: String = "", completed_runs: int = 0, dismissed_batter_name: String = "") -> void:
	if batter_runs < 0 or extra_runs < 0 or completed_runs < 0:
		return
	var kind := extra_type.to_lower()
	if not ["none", "wide", "no_ball", "bye", "leg_bye"].has(kind):
		return
	if kind == "none" and extra_runs != 0:
		return
	if kind == "wide" and (extra_runs < 1 or batter_runs != 0 or legal_ball):
		return
	if kind == "no_ball" and (extra_runs < 1 or legal_ball):
		return
	if (kind == "bye" or kind == "leg_bye") and (extra_runs < 1 or batter_runs != 0 or not legal_ball):
		return
	var batter_line: Dictionary = batters.get(batter_name, {"runs": 0, "balls": 0, "fours": 0, "sixes": 0, "dismissal": "not out"})
	var bowler_line: Dictionary = bowlers.get(bowler_name, {"runs_conceded": 0, "wickets": 0, "legal_balls": 0})
	var credited_runs := batter_runs
	if kind == "none" or kind == "no_ball":
		credited_runs += completed_runs
	var team_runs := batter_runs + extra_runs
	if kind == "none" or kind == "no_ball":
		team_runs += completed_runs
	var bowler_runs := batter_runs + extra_runs
	if kind == "none" or kind == "no_ball":
		bowler_runs += completed_runs
	if kind == "bye" or kind == "leg_bye":
		bowler_runs = batter_runs
	batter_line.runs += credited_runs
	if kind != "wide":
		batter_line.balls += 1
	if batter_runs == 4:
		batter_line.fours += 1
	if batter_runs == 6:
		batter_line.sixes += 1
	if batter_runs == 0 and completed_runs == 0 and kind != "wide" and kind != "no_ball":
		dot_balls += 1
	if kind == "wide":
		extras.wides += extra_runs
	elif kind == "no_ball":
		extras.no_balls += extra_runs
	elif kind == "bye":
		extras.byes += extra_runs
	elif kind == "leg_bye":
		extras.leg_byes += extra_runs
	total_extras += extra_runs
	if not wicket_type.is_empty():
		var dismissed_name := dismissed_batter_name if not dismissed_batter_name.is_empty() else batter_name
		if dismissed_name == batter_name:
			batter_line.dismissal = wicket_type
		else:
			var dismissed_line: Dictionary = batters.get(dismissed_name, {"runs": 0, "balls": 0, "fours": 0, "sixes": 0, "dismissal": "not out"})
			dismissed_line.dismissal = wicket_type
			batters[dismissed_name] = dismissed_line
		if wicket_type != "run_out":
			bowler_line.wickets += 1
	if legal_ball:
		bowler_line.legal_balls += 1
		current_over_legal_balls += 1
	batter_line["strike_rate"] = (float(batter_line.runs) * 100.0 / float(batter_line.balls)) if batter_line.balls > 0 else 0.0
	bowler_line["overs"] = "%d.%d" % [int(bowler_line.legal_balls / 6), bowler_line.legal_balls % 6]
	bowler_line.runs_conceded += bowler_runs
	batters[batter_name] = batter_line
	bowlers[bowler_name] = bowler_line
	if not wicket_type.is_empty():
		total_wickets += 1
		current_over_wickets += 1
	total_runs += team_runs
	current_over_runs += team_runs
	if legal_ball:
		total_legal_balls += 1
	if legal_ball and current_over_legal_balls >= 6:
		overs.append({"over": overs.size() + 1, "runs": current_over_runs, "wickets": current_over_wickets})
		current_over_runs = 0
		current_over_wickets = 0
		current_over_legal_balls = 0

func get_snapshot() -> Dictionary:
	return {"batters": batters.duplicate(true), "bowlers": bowlers.duplicate(true), "overs": overs.duplicate(true), "total_runs": total_runs, "total_wickets": total_wickets, "legal_balls": total_legal_balls, "current_over_runs": current_over_runs, "current_over_wickets": current_over_wickets, "current_over_legal_balls": current_over_legal_balls, "total_extras": total_extras, "extras": extras.duplicate(true), "dot_balls": dot_balls}

func get_batting_summary() -> String:
	var lines: Array[String] = []
	for batter_name in batters.keys():
		var line: Dictionary = batters[batter_name]
		lines.append("%s  %d (%d)  4s:%d  6s:%d  %s" % [batter_name, line.runs, line.balls, line.fours, line.sixes, line.dismissal])
	return "\n".join(lines)

func get_bowling_summary() -> String:
	var lines: Array[String] = []
	for bowler_name in bowlers.keys():
		var line: Dictionary = bowlers[bowler_name]
		lines.append("%s  %s overs  %d runs  %d wickets" % [bowler_name, line.overs, line.runs_conceded, line.wickets])
	return "\n".join(lines)
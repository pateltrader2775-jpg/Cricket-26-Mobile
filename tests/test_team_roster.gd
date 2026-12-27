extends SceneTree

const ROSTER = preload("res://scripts/team_roster.gd")

func _initialize() -> void:
	var ids := ROSTER.get_team_ids()
	assert(ids.size() == 4, "Four original teams should be available")
	var coastal := ROSTER.get_team("coastal_comets")
	assert(coastal.name == "Coastal Comets")
	assert(coastal.roster.size() == 11, "A team must contain eleven players")
	assert(coastal.roster[0].jersey_number == 1)
	assert(coastal.roster[4].role == "Wicketkeeper")
	assert(coastal.roster[0].batting_skill >= 60 and coastal.roster[0].batting_skill <= 96)
	assert(coastal.roster[0].bowling_skill >= 58 and coastal.roster[0].bowling_skill <= 96)
	assert(coastal.roster[0].fielding_skill >= 58 and coastal.roster[0].fielding_skill <= 96)
	assert(ROSTER.get_player("coastal_comets", 7).name == "Arjun Pillai")
	assert(ROSTER.get_team("missing_team").is_empty())
	var names: Array = []
	for i in range(11):
		names.append("Custom Player %d" % (i + 1))
	var custom := ROSTER.create_custom_team("My XI", names, Color.BLUE, Color.WHITE)
	assert(custom.name == "My XI" and custom.circuit == "Custom")
	assert(custom.roster.size() == 11)
	assert(ROSTER.create_custom_team("", names, Color.BLUE, Color.WHITE).is_empty())
	assert(ROSTER.create_custom_team("Bad XI", names.slice(0, 10), Color.BLUE, Color.WHITE).is_empty())
	names[10] = names[0]
	assert(ROSTER.create_custom_team("Duplicate XI", names, Color.BLUE, Color.WHITE).is_empty())
	print("PASS: fictional team rosters and custom team validation")
	quit(0)
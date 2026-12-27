extends RefCounted
class_name TeamRoster

const TEAM_DATA := {
	"coastal_comets": {"name": "Coastal Comets", "circuit": "Franchise", "primary": Color(0.08, 0.28, 0.72), "trim": Color(0.92, 0.94, 0.98), "players": ["Aarav Sen", "Kabir Rao", "Ishan Mehta", "Dev Malhotra", "Rehan D'Souza", "Nikhil Batra", "Arjun Pillai", "Vivaan Shah", "Sameer Kulkarni", "Ritvik Bose", "Yash Nair"]},
	"metro_falcons": {"name": "Metro Falcons", "circuit": "Franchise", "primary": Color(0.72, 0.12, 0.10), "trim": Color(0.95, 0.82, 0.25), "players": ["Zayan Mirza", "Aditya Khanna", "Rohan Gill", "Manav Sethi", "Farhan Qureshi", "Kunal Deshmukh", "Samar Joshi", "Neil Fernandes", "Akhil Menon", "Parth Chawla", "Dhruv Iyer"]},
	"highland_wolves": {"name": "Highland Wolves", "circuit": "National", "primary": Color(0.12, 0.42, 0.30), "trim": Color(0.92, 0.88, 0.68), "players": ["Milan Thapa", "Eshan Gurung", "Tenzin Dorje", "Aman Rawat", "Siddharth Rana", "Keshav Bhandari", "Naveen Lama", "Pranav Joshi", "Ritesh Karki", "Om Pradhan", "Sahil Negi"]},
	"desert_stallions": {"name": "Desert Stallions", "circuit": "National", "primary": Color(0.58, 0.30, 0.12), "trim": Color(0.98, 0.82, 0.52), "players": ["Ayaan Siddiqui", "Hamza Farooq", "Danish Rahman", "Ibrahim Noor", "Saad Mir", "Zubair Khan", "Bilal Ansari", "Omar Latif", "Tariq Abbas", "Rafiq Malik", "Yusuf Karim"]}
}

static func get_team_ids() -> Array[String]:
	var ids: Array[String] = []
	for team_id in TEAM_DATA.keys():
		ids.append(str(team_id))
	return ids

static func get_team(team_id: String) -> Dictionary:
	if not TEAM_DATA.has(team_id):
		return {}
	var source: Dictionary = TEAM_DATA[team_id]
	var team := source.duplicate(true)
	team["id"] = team_id
	team["roster"] = _build_players(team["players"])
	return team

static func get_player(team_id: String, jersey: int) -> Dictionary:
	var team := get_team(team_id)
	for player in team.get("roster", []):
		if player.jersey_number == jersey:
			return player
	return {}

static func create_custom_team(team_name: String, player_names: Array, primary: Color, trim: Color) -> Dictionary:
	var clean_name := team_name.strip_edges()
	if clean_name.is_empty() or player_names.size() != 11:
		return {}
	var seen := {}
	var clean_players: Array[String] = []
	for raw_name in player_names:
		var player_name := str(raw_name).strip_edges()
		if player_name.is_empty() or seen.has(player_name.to_lower()):
			return {}
		seen[player_name.to_lower()] = true
		clean_players.append(player_name)
	return {"id": "custom", "name": clean_name, "circuit": "Custom", "primary": primary, "trim": trim, "roster": _build_players(clean_players)}

static func _build_players(names: Array) -> Array[Dictionary]:
	var roster: Array[Dictionary] = []
	var roles := ["Captain / Batter", "Top-order Batter", "Top-order Batter", "All-rounder", "Wicketkeeper", "All-rounder", "Fast Bowler", "Fast Bowler", "Spin Bowler", "Spin Bowler", "Fast Bowler"]
	for i in range(names.size()):
		var batting := clampi(78 + ((i * 7) % 17) - 8, 60, 96)
		var bowling := clampi(76 + ((i * 11) % 19) - 9, 58, 96)
		var fielding := clampi(74 + ((i * 5) % 21) - 10, 58, 96)
		roster.append({"name": str(names[i]), "jersey_number": i + 1, "role": roles[i % roles.size()], "batting_skill": batting, "bowling_skill": bowling, "fielding_skill": fielding})
	return roster
extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player_model.tscn")
const BALL_SCENE: PackedScene = preload("res://scenes/cricket_ball.tscn")
const SHOT_RESOLVER = preload("res://scripts/cricket_shot.gd")
const WICKET_SCENE: PackedScene = preload("res://scenes/wicket.tscn")
const STADIUM_SCRIPT = preload("res://scripts/stadium.gd")
const BOWLING_DELIVERY = preload("res://scripts/bowling_delivery.gd")
const BATTING_SHOT = preload("res://scripts/batting_shot.gd")
const SHOT_TIMING = preload("res://scripts/shot_timing.gd")
const SHOT_PLACEMENT = preload("res://scripts/shot_placement.gd")
const BOWLING_RUNUP = preload("res://scripts/bowling_runup.gd")
const TEAM_ROSTER = preload("res://scripts/team_roster.gd")
const SCORECARD_SCRIPT = preload("res://scripts/scorecard.gd")
const BOWLING_ROTATION = preload("res://scripts/bowling_rotation.gd")
const BATTING_PAIR = preload("res://scripts/batting_pair.gd")

@onready var match_state: MatchState = $MatchState
@onready var score_label: Label = $HUD/ScoreLabel
@onready var info_label: Label = $HUD/InfoLabel
@onready var camera: Camera3D = $Camera3D

var batter: CricketPlayerModel
var non_striker: CricketPlayerModel
var bowler: CricketPlayerModel
var active_ball: CricketBall
var close_camera := false
var delivery_live := false
var hit_registered := false
var fielders: Array[CricketPlayerModel] = []
var batter_wicket: CricketWicket
var bowler_wicket: CricketWicket
var active_fielder: CricketPlayerModel
var wicketkeeper: CricketPlayerModel
var pending_shot_runs := 0
var shot_outcome_resolved := false
var run_system = preload("res://scripts/run_between_wickets.gd").new()
var run_timer := 0.0
var run_elapsed := 0.0
var run_duration := 0.8
var run_start_position := Vector3.ZERO
var run_finish_position := Vector3.ZERO
var non_striker_run_start := Vector3.ZERO
var non_striker_run_finish := Vector3.ZERO
var bowling_type_index := 0
var batting_shot_index := 0
var contact_window := 1.45
var ball_is_being_thrown := false
var throw_resolution_timer := 0.0
var throw_release_timer := 0.0
var throw_release_pending := false
var pending_throw_target_position := Vector3.ZERO
var pending_throw_release_position := Vector3.ZERO
@export var throw_release_delay := 0.24
@export var throw_resolution_timeout := 1.15
var throw_target_wicket: CricketWicket
@export var fielder_throw_speed := 24.0
@export var bowler_runup_duration := 0.58
var bowler_runup_active := false
var bowler_runup_elapsed := 0.0
var bowler_runup_start := Vector3(0.0, 0.0, -7.0)
var bowler_runup_end := Vector3(0.0, 0.0, -6.45)
var pending_bowling_profile: Dictionary = {}
var batting_team_data: Dictionary = {}
var bowling_team_data: Dictionary = {}
var batter_stats: Dictionary = {}
var bowler_stats: Dictionary = {}
var bowler_roster_indices: Array[int] = [6, 7, 8, 9, 10]
var bowler_over_counts: Dictionary = {}
var current_bowler_roster_index := 6
var batting_roster_index := 0
var non_striker_roster_index := 1
var wicket_fell_this_delivery := false
var batting_team_id := "coastal_comets"
var bowling_team_id := "metro_falcons"
var batting_team_select: OptionButton
var bowling_team_select: OptionButton
var overs_select: OptionButton
var team_ids: Array[String] = []
var custom_team_data: Dictionary = {}
var custom_team_counter := 0
var custom_team_button: Button
var custom_team_dialog: ConfirmationDialog
var custom_team_name_input: LineEdit
var custom_team_roster_input: TextEdit
var custom_team_primary_picker: ColorPickerButton
var custom_team_trim_picker: ColorPickerButton
var last_batting_selection := 0
var last_bowling_selection := 1
var first_innings_total := 0
var cleanup_pending := false
var innings_button: Button
var scorecard = SCORECARD_SCRIPT.new()
var first_innings_scorecard: Dictionary = {}
var scorecard_dialog: AcceptDialog
var delivery_batter_name := ""
var delivery_bowler_name := ""

func _ready() -> void:
	match_state.score_changed.connect(_on_score_changed)
	match_state.innings_complete.connect(_on_innings_complete)
	$HUD/Controls/RunButton.pressed.connect(_on_run_pressed)
	_add_gameplay_controls()
	scorecard_dialog = AcceptDialog.new()
	scorecard_dialog.title = "Match scorecard"
	$HUD.add_child(scorecard_dialog)
	_load_custom_teams()
	_add_team_selectors()
	_create_pitch_collision()
	_create_stadium()
	_create_wickets()
	_create_players()
	_on_score_changed(match_state.runs, match_state.wickets, match_state.legal_balls)
	info_label.text = "%s batting against %s • %d overs. Choose teams and match length before the first delivery." % [batting_team_data.name, bowling_team_data.name, match_state.overs_limit]


func _process(delta: float) -> void:
	if bowler_runup_active:
		bowler_runup_elapsed += delta
		bowler.position = BOWLING_RUNUP.get_position(bowler_runup_start, bowler_runup_end, bowler_runup_elapsed, bowler_runup_duration)
		if bowler_runup_elapsed >= bowler_runup_duration:
			bowler_runup_active = false
			bowler.position = bowler_runup_end
			_release_bowling_delivery()
	if throw_release_pending:
		throw_release_timer -= delta
		if throw_release_timer <= 0.0:
			throw_release_pending = false
			if is_instance_valid(active_ball) and is_instance_valid(throw_target_wicket):
				active_ball.global_position = pending_throw_release_position
				var release_direction := (pending_throw_target_position - active_ball.global_position).normalized()
				active_ball.freeze = false
				active_ball.linear_velocity = release_direction * fielder_throw_speed
				active_ball.angular_velocity = Vector3.ZERO
				throw_resolution_timer = throw_resolution_timeout
	if ball_is_being_thrown and run_system.running and not throw_release_pending:
		throw_resolution_timer -= delta
		if throw_resolution_timer <= 0.0:
			ball_is_being_thrown = false
			throw_target_wicket = null
			if run_system.complete_run() and is_instance_valid(batter):
				_swap_batting_pair()
				_sync_batter_pair_to_striker_end()
				batter.play_pose("batting")
			info_label.text = "Throw missed! Batter made the crease safely."
	elif run_system.running and not ball_is_being_thrown:
		run_elapsed += delta
		run_timer = maxf(run_duration - run_elapsed, 0.0)
		if is_instance_valid(batter):
			batter.position = run_system.get_run_position(run_start_position, run_finish_position, run_elapsed, run_duration)
		if is_instance_valid(non_striker):
			non_striker.position = run_system.get_run_position(non_striker_run_start, non_striker_run_finish, run_elapsed, run_duration)
		if run_timer <= 0.0:
			run_system.complete_run()
			_swap_batting_pair()
			if is_instance_valid(batter):
				batter.position = non_striker_run_finish
				batter.play_pose("batting")
			if is_instance_valid(non_striker):
				non_striker.position = run_finish_position
				non_striker.play_pose("batting")
			info_label.text = "Run completed! Total completed: %d. Tap RUN again to turn back." % run_system.completed_runs

func _create_stadium() -> void:
	var stadium := STADIUM_SCRIPT.new()
	stadium.name = "Stadium"
	add_child(stadium)

func _create_wickets() -> void:
	batter_wicket = WICKET_SCENE.instantiate() as CricketWicket
	batter_wicket.name = "BatterWicket"
	batter_wicket.position = Vector3(0, 0, 3.25)
	add_child(batter_wicket)
	batter_wicket.wicket_broken.connect(_on_wicket_broken.bind(batter_wicket))
	bowler_wicket = WICKET_SCENE.instantiate() as CricketWicket
	bowler_wicket.name = "BowlerWicket"
	bowler_wicket.position = Vector3(0, 0, -8.15)
	add_child(bowler_wicket)
	bowler_wicket.wicket_broken.connect(_on_wicket_broken.bind(bowler_wicket))

func _on_wicket_broken(wicket: CricketWicket) -> void:
	if ball_is_being_thrown and wicket == throw_target_wicket and run_system.running and not match_state.innings_over:
		ball_is_being_thrown = false
		throw_resolution_timer = 0.0
		shot_outcome_resolved = true
		pending_shot_runs = 0
		var completed_before_run_out: int = run_system.completed_runs
		run_system.finish()
		_record_scorecard_delivery(0, "none", 0, true, "run_out", completed_before_run_out, batter.name)
		wicket_fell_this_delivery = true
		match_state.record_delivery(0, MatchState.EXTRA_NONE, 0, completed_before_run_out, true, "run_out")
		throw_target_wicket = null
		info_label.text = "RUN OUT! The fielder's throw hit the stumps."
		_schedule_ball_cleanup()
		return
	if wicket != batter_wicket:
		return
	if not delivery_live or shot_outcome_resolved or match_state.innings_over:
		return
	shot_outcome_resolved = true
	delivery_live = false
	pending_shot_runs = 0
	run_system.finish()
	if is_instance_valid(active_fielder):
		active_fielder.stop_chasing()
	active_fielder = null
	_record_scorecard_delivery(0, "none", 0, true, "bowled")
	wicket_fell_this_delivery = true
	match_state.record_delivery(0, MatchState.EXTRA_NONE, 0, 0, true, "bowled")
	info_label.text = "BOWLED! The ball broke the wicket."
	_schedule_ball_cleanup()

func _create_fielders() -> void:
	var positions := [
		Vector3(-7.0, 0, -2.0),
		Vector3(7.0, 0, -2.0),
		Vector3(-11.0, 0, 6.0),
		Vector3(11.0, 0, 6.0),
		Vector3(0, 0, -13.0),
		Vector3(-16.0, 0, 1.0),
		Vector3(16.0, 0, 1.0)
	]
	var fielding_roster_indices := [0, 1, 2, 3, 5, 7, 8]
	for i in range(positions.size()):
		var fielder := PLAYER_SCENE.instantiate() as CricketPlayerModel
		var roster_player: Dictionary = bowling_team_data.roster[fielding_roster_indices[i]]
		fielder.name = roster_player.name
		fielder.show_bat = false
		fielder.jersey_number = roster_player.jersey_number
		fielder.chase_speed = 8.0 * clampf(float(roster_player.fielding_skill) / 80.0, 0.8, 1.2)
		fielder.team_color = bowling_team_data.primary
		fielder.trim_color = bowling_team_data.trim
		fielder.position = positions[i]
		fielder.rotation.y = positions[i].x * 0.04
		add_child(fielder)
		fielder.ball_collected.connect(_on_fielder_collected_ball)
		fielder.ball_caught.connect(_on_fielder_caught_ball)
		fielders.append(fielder)
	wicketkeeper = PLAYER_SCENE.instantiate() as CricketPlayerModel
	var keeper_player: Dictionary = bowling_team_data.roster[4]
	wicketkeeper.name = keeper_player.name
	wicketkeeper.show_bat = false
	wicketkeeper.jersey_number = keeper_player.jersey_number
	wicketkeeper.chase_speed = 8.0 * clampf(float(keeper_player.fielding_skill) / 80.0, 0.8, 1.2)
	wicketkeeper.is_wicketkeeper = true
	wicketkeeper.team_color = bowling_team_data.primary
	wicketkeeper.trim_color = bowling_team_data.trim
	wicketkeeper.position = Vector3(0.0, 0.0, 5.0)
	add_child(wicketkeeper)
	wicketkeeper.ball_collected.connect(_on_fielder_collected_ball)
	wicketkeeper.ball_caught.connect(_on_fielder_caught_ball)
	wicketkeeper.play_pose("keeper_ready")
	fielders.append(wicketkeeper)

func _create_pitch_collision() -> void:
	var floor_body := StaticBody3D.new()
	floor_body.name = "PitchCollision"
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(3.2, 0.3, 18.0)
	collision.shape = shape
	floor_body.position = Vector3(0, -0.15, 0)
	floor_body.add_child(collision)
	add_child(floor_body)

func _create_players() -> void:
	batting_team_data = _get_team_data(batting_team_id)
	bowling_team_data = _get_team_data(bowling_team_id)
	var batter_data: Dictionary = batting_team_data.roster[0]
	var non_striker_data: Dictionary = batting_team_data.roster[1]
	var bowler_data: Dictionary = bowling_team_data.roster[current_bowler_roster_index]
	bowler_over_counts.clear()
	batter_stats = batter_data
	bowler_stats = bowler_data
	batter = PLAYER_SCENE.instantiate() as CricketPlayerModel
	batter.name = batter_data.name
	batter.jersey_number = batter_data.jersey_number
	batter.team_color = batting_team_data.primary
	batter.trim_color = batting_team_data.trim
	batter.position = Vector3(0, 0, 2.1)
	add_child(batter)
	non_striker = PLAYER_SCENE.instantiate() as CricketPlayerModel
	non_striker.name = non_striker_data.name
	non_striker.jersey_number = non_striker_data.jersey_number
	non_striker.team_color = batting_team_data.primary
	non_striker.trim_color = batting_team_data.trim
	non_striker.position = Vector3(0, 0, -7.0)
	non_striker.rotation_degrees.y = 180.0
	add_child(non_striker)
	bowler = PLAYER_SCENE.instantiate() as CricketPlayerModel
	bowler.name = bowler_data.name
	bowler.jersey_number = bowler_data.jersey_number
	bowler.show_bat = false
	bowler.team_color = bowling_team_data.primary
	bowler.trim_color = bowling_team_data.trim
	bowler.position = Vector3(0, 0, -7.0)
	bowler.rotation_degrees.y = 180
	add_child(bowler)
	_create_fielders()
	_update_camera()

func _add_team_selectors() -> void:
	team_ids = TEAM_ROSTER.get_team_ids()
	for custom_id in custom_team_data.keys():
		team_ids.append(str(custom_id))
	var panel := HBoxContainer.new()
	panel.name = "TeamSelectors"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -790.0
	panel.offset_right = -20.0
	panel.offset_top = 18.0
	panel.offset_bottom = 62.0
	panel.alignment = BoxContainer.ALIGNMENT_END
	$HUD.add_child(panel)
	var batting_label := Label.new()
	batting_label.text = "BAT"
	panel.add_child(batting_label)
	batting_team_select = OptionButton.new()
	batting_team_select.custom_minimum_size = Vector2(180, 42)
	panel.add_child(batting_team_select)
	var bowling_label := Label.new()
	bowling_label.text = "FIELD"
	panel.add_child(bowling_label)
	bowling_team_select = OptionButton.new()
	bowling_team_select.custom_minimum_size = Vector2(180, 42)
	panel.add_child(bowling_team_select)
	var overs_label := Label.new()
	overs_label.text = "OVERS"
	panel.add_child(overs_label)
	overs_select = OptionButton.new()
	overs_select.custom_minimum_size = Vector2(90, 42)
	for overs in [2, 5, 10, 20]:
		overs_select.add_item(str(overs))
		overs_select.set_item_metadata(overs_select.item_count - 1, overs)
	panel.add_child(overs_select)
	overs_select.select(0)
	overs_select.item_selected.connect(_on_overs_selected)
	for team_id in team_ids:
		var team: Dictionary = _get_team_data(team_id)
		batting_team_select.add_item(team.name)
		bowling_team_select.add_item(team.name)
		var index := batting_team_select.item_count - 1
		batting_team_select.set_item_metadata(index, team_id)
		bowling_team_select.set_item_metadata(index, team_id)
	batting_team_select.select(team_ids.find(batting_team_id))
	bowling_team_select.select(team_ids.find(bowling_team_id))
	batting_team_select.item_selected.connect(_on_batting_team_selected)
	bowling_team_select.item_selected.connect(_on_bowling_team_selected)
	custom_team_button = Button.new()
	custom_team_button.text = "CREATE XI"
	custom_team_button.pressed.connect(_on_create_custom_team_pressed)
	panel.add_child(custom_team_button)

func _get_team_data(team_id: String) -> Dictionary:
	if custom_team_data.has(team_id):
		return custom_team_data[team_id].duplicate(true)
	return TEAM_ROSTER.get_team(team_id)

func _load_custom_teams() -> void:
	var config := ConfigFile.new()
	if config.load("user://custom_teams.cfg") != OK:
		return
	for custom_id in config.get_section_keys("teams"):
		var saved: Dictionary = config.get_value("teams", custom_id, {})
		var team := TEAM_ROSTER.create_custom_team(str(saved.get("name", "")), saved.get("players", []), saved.get("primary", Color.BLUE), saved.get("trim", Color.WHITE))
		if team.is_empty():
			continue
		team["id"] = custom_id
		custom_team_data[custom_id] = team
		custom_team_counter = maxi(custom_team_counter, int(str(custom_id).get_slice("_", 1)))

func _save_custom_team(team_id: String, team: Dictionary) -> void:
	var config := ConfigFile.new()
	config.load("user://custom_teams.cfg")
	var player_names: Array[String] = []
	for player in team.roster:
		player_names.append(str(player.name))
	config.set_value("teams", team_id, {"name": team.name, "players": player_names, "primary": team.primary, "trim": team.trim})
	config.save("user://custom_teams.cfg")

func _on_create_custom_team_pressed() -> void:
	if match_state.legal_balls > 0 or match_state.runs > 0 or match_state.wickets > 0:
		info_label.text = "Custom teams can only be created before the first delivery."
		return
	if custom_team_dialog == null:
		_build_custom_team_dialog()
	custom_team_dialog.popup_centered(Vector2i(620, 650))

func _build_custom_team_dialog() -> void:
	custom_team_dialog = ConfirmationDialog.new()
	custom_team_dialog.title = "Create a Custom XI"
	custom_team_dialog.ok_button_text = "SAVE TEAM"
	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(560, 540)
	var name_label := Label.new()
	name_label.text = "Team name"
	content.add_child(name_label)
	custom_team_name_input = LineEdit.new()
	custom_team_name_input.placeholder_text = "Enter team name"
	content.add_child(custom_team_name_input)
	var roster_label := Label.new()
	roster_label.text = "Enter 11 player names, one per line"
	content.add_child(roster_label)
	custom_team_roster_input = TextEdit.new()
	custom_team_roster_input.custom_minimum_size = Vector2(540, 360)
	custom_team_roster_input.placeholder_text = "Player 1\nPlayer 2\n...\nPlayer 11"
	content.add_child(custom_team_roster_input)
	var primary_label := Label.new()
	primary_label.text = "Primary kit color"
	content.add_child(primary_label)
	custom_team_primary_picker = ColorPickerButton.new()
	custom_team_primary_picker.color = Color(0.2, 0.45, 0.75)
	content.add_child(custom_team_primary_picker)
	var trim_label := Label.new()
	trim_label.text = "Trim color"
	content.add_child(trim_label)
	custom_team_trim_picker = ColorPickerButton.new()
	custom_team_trim_picker.color = Color(0.95, 0.85, 0.3)
	content.add_child(custom_team_trim_picker)
	custom_team_dialog.add_child(content)
	$HUD.add_child(custom_team_dialog)
	custom_team_dialog.confirmed.connect(_on_custom_team_confirmed)

func _on_custom_team_confirmed() -> void:
	var names: Array = custom_team_roster_input.text.split("\n", false)
	var team := TEAM_ROSTER.create_custom_team(custom_team_name_input.text, names, custom_team_primary_picker.color, custom_team_trim_picker.color)
	if team.is_empty():
		info_label.text = "Custom XI needs a team name and 11 unique player names."
		return
	custom_team_counter += 1
	var custom_id := "custom_%d" % custom_team_counter
	team["id"] = custom_id
	custom_team_data[custom_id] = team
	_save_custom_team(custom_id, team)
	team_ids.append(custom_id)
	var team_name := str(team.name)
	batting_team_select.add_item(team_name)
	bowling_team_select.add_item(team_name)
	var index := batting_team_select.item_count - 1
	batting_team_select.set_item_metadata(index, custom_id)
	bowling_team_select.set_item_metadata(index, custom_id)
	info_label.text = "Saved %s. Select it as batting or fielding side." % team_name

func _on_overs_selected(index: int) -> void:
	if match_state.legal_balls > 0 or match_state.runs > 0 or match_state.wickets > 0:
		return
	match_state.overs_limit = int(overs_select.get_item_metadata(index))
	info_label.text = "%s batting against %s • %d overs." % [batting_team_data.name, bowling_team_data.name, match_state.overs_limit]

func _on_batting_team_selected(index: int) -> void:
	if match_state.legal_balls > 0 or match_state.runs > 0 or match_state.wickets > 0 or match_state.innings_number > 1:
		batting_team_select.select(last_batting_selection)
		info_label.text = "Teams are locked after the first delivery."
		return
	var selected_id: String = str(batting_team_select.get_item_metadata(index))
	if selected_id == bowling_team_id:
		batting_team_select.select(last_batting_selection)
		info_label.text = "Choose two different teams."
		return
	batting_team_id = selected_id
	last_batting_selection = index
	_refresh_team_rosters()

func _on_bowling_team_selected(index: int) -> void:
	if match_state.legal_balls > 0 or match_state.runs > 0 or match_state.wickets > 0 or match_state.innings_number > 1:
		bowling_team_select.select(last_bowling_selection)
		info_label.text = "Teams are locked after the first delivery."
		return
	var selected_id: String = str(bowling_team_select.get_item_metadata(index))
	if selected_id == batting_team_id:
		bowling_team_select.select(last_bowling_selection)
		info_label.text = "Choose two different teams."
		return
	bowling_team_id = selected_id
	last_bowling_selection = index
	_refresh_team_rosters()

func _refresh_team_rosters() -> void:
	if match_state.legal_balls > 0 or match_state.runs > 0 or match_state.wickets > 0 or match_state.innings_number > 1:
		info_label.text = "Teams are locked after the first delivery."
		return
	batting_team_data = _get_team_data(batting_team_id)
	bowling_team_data = _get_team_data(bowling_team_id)
	batting_roster_index = 0
	non_striker_roster_index = 1
	_configure_player(batter, batting_team_data.roster[0], batting_team_data, true)
	_configure_player(non_striker, batting_team_data.roster[1], batting_team_data, true)
	_sync_batter_pair_to_striker_end()
	_configure_player(bowler, bowling_team_data.roster[6], bowling_team_data, false)
	var fielding_roster_indices := [0, 1, 2, 3, 5, 7, 8]
	for i in range(7):
		_configure_player(fielders[i], bowling_team_data.roster[fielding_roster_indices[i]], bowling_team_data, false)
	_configure_player(wicketkeeper, bowling_team_data.roster[4], bowling_team_data, false)
	info_label.text = "%s batting against %s." % [batting_team_data.name, bowling_team_data.name]

func _add_gameplay_controls() -> void:
	var controls: GridContainer = $HUD/Controls
	for item in controls.get_children():
		item.custom_minimum_size = Vector2(104, 56)
	_add_button(controls, "BOWL", _on_bowl_pressed)
	_add_button(controls, "SHOT TYPE", _on_shot_type_pressed)
	_add_button(controls, "SHOT", _on_shot_pressed)
	_add_button(controls, "DIVE", _on_dive_pressed)
	_add_button(controls, "CAMERA", _on_camera_pressed)
	innings_button = _add_button(controls, "NEXT INNINGS", _on_next_innings_pressed)
	innings_button.visible = false
	_add_button(controls, "SCORECARD", _on_scorecard_pressed)

func _add_button(parent: Node, label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(104, 56)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _on_shot_type_pressed() -> void:
	batting_shot_index = (batting_shot_index + 1) % BATTING_SHOT.get_profiles().size()
	var selected: Dictionary = BATTING_SHOT.get_profile(batting_shot_index)
	info_label.text = "Selected %s • %s" % [selected.name, selected.description]

func _on_bowl_pressed() -> void:
	if delivery_live or match_state.innings_over or cleanup_pending:
		return
	if match_state.legal_balls == 0 and match_state.runs == 0 and match_state.wickets == 0:
		batting_team_select.disabled = true
		bowling_team_select.disabled = true
		overs_select.disabled = true
		custom_team_button.disabled = true
	if is_instance_valid(batter_wicket):
		batter_wicket.reset_wicket()
	if active_ball != null:
		active_ball.queue_free()
	active_ball = null
	delivery_batter_name = batter.name
	delivery_bowler_name = bowler.name
	pending_bowling_profile = BOWLING_DELIVERY.get_profile(bowling_type_index)
	bowling_type_index = (bowling_type_index + 1) % BOWLING_DELIVERY.get_types().size()
	bowler_runup_start = bowler.position
	bowler_runup_elapsed = 0.0
	bowler_runup_active = true
	bowler.play_pose("running")
	batter.play_pose("batting")
	non_striker.play_pose("idle")
	delivery_live = true
	ball_is_being_thrown = false
	hit_registered = false
	info_label.text = "Bowler running in..."

func _release_bowling_delivery() -> void:
	if not delivery_live or match_state.innings_over:
		return
	active_ball = BALL_SCENE.instantiate() as CricketBall
	active_ball.name = "LiveBall"
	active_ball.boundary_crossed.connect(_on_ball_boundary_crossed)
	active_ball.position = Vector3(randf_range(-0.22, 0.22), 1.12, -6.2)
	add_child(active_ball)
	var profile: Dictionary = pending_bowling_profile
	var bowling_skill_scale := clampf(float(bowler_stats.get("bowling_skill", 80)) / 80.0, 0.8, 1.2)
	active_ball.bowl(BOWLING_DELIVERY.get_velocity(profile, randf_range(-0.12, 0.12)) * bowling_skill_scale, profile.spin, profile.swing)
	bowler.play_pose("bowling")
	info_label.text = "%s delivery — time your shot!" % profile.name

func _on_shot_pressed() -> void:
	if not delivery_live or hit_registered or active_ball == null:
		info_label.text = "Wait for the bowler to release the ball." if bowler_runup_active else "Press BOWL first, then time your shot."
		return
	var bat_root := batter.to_global(Vector3(0.48, 0.9, 0.34))
	var bat_tip := batter.to_global(Vector3(0.48, 0.28, 0.34))
	var ball_position := active_ball.global_position
	var closest_on_bat := Geometry3D.get_closest_point_to_segment(ball_position, bat_root, bat_tip)
	var distance := ball_position.distance_to(closest_on_bat)
	var speed_factor := clampf(active_ball.linear_velocity.length() / 12.0, 0.0, 1.0)
	var allowed_contact := contact_window + speed_factor * 0.12
	var timing: Dictionary = SHOT_TIMING.assess(distance, allowed_contact)
	if not timing.contact:
		info_label.text = "Missed contact — adjust timing on the next delivery."
		_finish_miss()
		return
	hit_registered = true
	var shot_profile: Dictionary = BATTING_SHOT.get_profile(batting_shot_index)
	var shot_direction: Vector3 = BATTING_SHOT.get_direction(shot_profile)
	var batting_skill_scale := clampf(float(batter_stats.get("batting_skill", 80)) / 80.0, 0.75, 1.2)
	var effective_power: float = shot_profile.power * timing.multiplier * batting_skill_scale
	var placement: Dictionary = SHOT_PLACEMENT.classify(shot_direction, shot_profile.name == "LOFTED DRIVE")
	active_ball.apply_bat_hit(shot_direction, effective_power)
	pending_shot_runs = SHOT_RESOLVER.resolve_runs(effective_power)
	shot_outcome_resolved = false
	_send_nearest_fielder_to_ball()
	batter.play_pose(shot_profile.pose)
	info_label.text = "%s timing • %s • %s zone." % [timing.grade, shot_profile.name, placement.zone]
	delivery_live = false
	_schedule_ball_cleanup()

func _on_ball_boundary_crossed(is_six: bool) -> void:
	if not hit_registered or shot_outcome_resolved or match_state.innings_over:
		return
	shot_outcome_resolved = true
	pending_shot_runs = 0
	run_system.finish()
	if is_instance_valid(active_fielder):
		active_fielder.stop_chasing()
	active_fielder = null
	if is_instance_valid(active_ball):
		active_ball.freeze = true
		active_ball.linear_velocity = Vector3.ZERO
		active_ball.angular_velocity = Vector3.ZERO
	var boundary_runs := 6 if is_six else 4
	_record_scorecard_delivery(boundary_runs)
	match_state.add_runs(boundary_runs)
	info_label.text = "SIX! Cleared the boundary." if is_six else "FOUR! Reached the boundary."

func _send_nearest_fielder_to_ball() -> void:
	if active_ball == null or fielders.is_empty():
		return
	var nearest: CricketPlayerModel = fielders[0]
	var nearest_distance := nearest.global_position.distance_squared_to(active_ball.global_position)
	for fielder in fielders:
		var distance := fielder.global_position.distance_squared_to(active_ball.global_position)
		if distance < nearest_distance:
			nearest = fielder
			nearest_distance = distance
	active_fielder = nearest
	active_fielder.chase_ball(active_ball)

func _on_fielder_collected_ball(fielder: Node3D) -> void:
	if fielder != active_fielder or shot_outcome_resolved:
		return
	active_fielder = null
	if run_system.running and is_instance_valid(active_ball):
		throw_target_wicket = batter_wicket if batter.position.z < -2.0 else bowler_wicket
		pending_throw_target_position = throw_target_wicket.global_position + Vector3(0.0, 0.85, 0.0)
		pending_throw_release_position = fielder.global_position + fielder.global_basis * Vector3(0.35, 1.45, 0.12)
		active_ball.freeze = true
		active_ball.linear_velocity = Vector3.ZERO
		active_ball.angular_velocity = Vector3.ZERO
		active_ball.global_position = pending_throw_release_position
		ball_is_being_thrown = true
		throw_release_pending = true
		throw_release_timer = throw_release_delay
		throw_resolution_timer = 0.0
		run_timer = 0.0
		fielder.play_pose("throwing")
		info_label.text = "DIRECT HIT ATTEMPT! Fielder throws at the far wicket."
		return
	shot_outcome_resolved = true
	var completed_before_pickup: int = run_system.completed_runs
	var was_diving := run_system.diving
	if run_system.resolve_fielding_pickup():
		if was_diving:
			_swap_batting_pair()
		batter.play_pose("diving")
		_record_scorecard_delivery(0, "none", 0, true, "run_out", completed_before_pickup, batter.name)
		wicket_fell_this_delivery = true
		match_state.record_delivery(0, MatchState.EXTRA_NONE, 0, completed_before_pickup, true, "run_out")
		info_label.text = "RUN OUT! Fielder collected the ball before the crease."
	else:
		var total_runs: int = max(pending_shot_runs, run_system.completed_runs)
		if (total_runs - run_system.completed_runs) % 2 == 1:
			_swap_batting_pair()
		run_system.finish()
		_record_scorecard_delivery(total_runs)
		match_state.add_runs(total_runs)
		_sync_batter_pair_to_striker_end()
		batter.play_pose("celebration" if total_runs >= 4 else "running")
		info_label.text = "Ball fielded. %d runs scored." % total_runs

func _on_fielder_caught_ball(fielder: Node3D) -> void:
	if fielder != active_fielder or shot_outcome_resolved or match_state.innings_over:
		return
	active_fielder = null
	shot_outcome_resolved = true
	pending_shot_runs = 0
	run_system.finish()
	if is_instance_valid(active_ball):
		active_ball.freeze = true
		active_ball.linear_velocity = Vector3.ZERO
		active_ball.angular_velocity = Vector3.ZERO
	_record_scorecard_delivery(0, "none", 0, true, "caught")
	wicket_fell_this_delivery = true
	match_state.record_delivery(0, MatchState.EXTRA_NONE, 0, 0, true, "caught")
	info_label.text = "CAUGHT! Fielder held the ball cleanly."

func _finish_miss() -> void:
	delivery_live = false
	bowler_runup_active = false
	batter.play_pose("idle")
	# A missed delivery is recorded as a legal dot ball in this prototype.
	_record_scorecard_delivery(0)
	match_state.record_delivery(0, MatchState.EXTRA_NONE, 0, 0, false, "")
	_schedule_ball_cleanup()

func _advance_bowler_after_over() -> void:
	if match_state.innings_over or match_state.legal_balls == 0 or match_state.legal_balls % 6 != 0:
		return
	_swap_batting_pair()
	bowler_over_counts = BOWLING_ROTATION.record_completed_over(bowler_over_counts, current_bowler_roster_index)
	var quota := BOWLING_ROTATION.get_max_overs_per_bowler(match_state.overs_limit, bowler_roster_indices.size())
	var next_index: int = BOWLING_ROTATION.select_next_bowler(bowler_roster_indices, bowler_over_counts, current_bowler_roster_index, quota)
	if next_index < 0:
		info_label.text = "Bowling quota reached — no eligible bowler remains."
		return
	current_bowler_roster_index = next_index
	_configure_player(bowler, bowling_team_data.roster[current_bowler_roster_index], bowling_team_data, false)
	bowler.position = Vector3(0.0, 0.0, -7.0)
	bowler.rotation_degrees.y = 180.0
	bowler.play_pose("idle")
	info_label.text = "Over complete. %s takes the next over." % bowler.name


func _sync_batter_pair_to_striker_end() -> void:
	# MatchState uses end 0 for the striker crease and end 1 for the far crease.
	var striker_z := -7.0 if match_state.batting_end == 1 else 2.1
	if is_instance_valid(batter):
		batter.position = Vector3(batter.position.x, 0.0, striker_z)
	if is_instance_valid(non_striker):
		non_striker.position = Vector3(non_striker.position.x, 0.0, -7.0 if match_state.batting_end == 0 else 2.1)

func _swap_batting_pair() -> void:
	var previous_striker := batter
	batter = non_striker
	non_striker = previous_striker
	var previous_index := batting_roster_index
	batting_roster_index = non_striker_roster_index
	non_striker_roster_index = previous_index
	batter_stats = batting_team_data.roster[batting_roster_index]


func _schedule_ball_cleanup() -> void:
	if cleanup_pending:
		return
	cleanup_pending = true
	await get_tree().create_timer(2.2).timeout
	if pending_shot_runs > 0 and not shot_outcome_resolved:
		run_system.finish()
		var total_runs: int = max(pending_shot_runs, run_system.completed_runs)
		if (total_runs - run_system.completed_runs) % 2 == 1:
			_swap_batting_pair()
		_record_scorecard_delivery(total_runs)
		match_state.add_runs(total_runs)
		shot_outcome_resolved = true
		info_label.text = "%d runs — ball reached the boundary area." % total_runs
	pending_shot_runs = 0
	bowler_runup_active = false
	bowler.position = Vector3(0.0, 0.0, -7.0)
	run_system.reset()
	run_timer = 0.0
	if is_instance_valid(active_fielder):
		active_fielder.stop_chasing()
	active_fielder = null
	if is_instance_valid(active_ball):
		active_ball.queue_free()
	active_ball = null
	if wicket_fell_this_delivery:
		if not match_state.innings_over and BATTING_PAIR.next_batter_index(batting_roster_index, non_striker_roster_index, batting_team_data.roster.size()) >= 0:
			batting_roster_index = BATTING_PAIR.next_batter_index(batting_roster_index, non_striker_roster_index, batting_team_data.roster.size())
			_configure_player(batter, batting_team_data.roster[batting_roster_index], batting_team_data, true)
			info_label.text = "Next batter: %s." % batter.name
		wicket_fell_this_delivery = false
	_advance_bowler_after_over()
	_sync_batter_pair_to_striker_end()
	ball_is_being_thrown = false
	throw_resolution_timer = 0.0
	throw_release_timer = 0.0
	throw_release_pending = false
	throw_target_wicket = null
	batter.play_pose("idle")
	non_striker.play_pose("idle")
	bowler.play_pose("idle")
	cleanup_pending = false

func _on_camera_pressed() -> void:
	close_camera = not close_camera
	_update_camera()

func _update_camera() -> void:
	if camera == null:
		return
	if close_camera:
		camera.position = Vector3(0, 3.1, 6.2)
		camera.rotation_degrees = Vector3(-12, 0, 0)
	else:
		camera.position = Vector3(0, 8, 13)
		camera.rotation_degrees = Vector3(-27, 0, 0)

func _on_run_pressed() -> void:
	if not hit_registered or shot_outcome_resolved or active_ball == null:
		info_label.text = "Tap RUN after a successful shot to attempt a run."
		return
	if run_system.start_run():
		run_duration = 0.8
		run_elapsed = 0.0
		run_timer = run_duration
		run_start_position = batter.position
		run_finish_position = Vector3(batter.position.x, batter.position.y, BATTING_PAIR.opposite_crease_z(batter.position.z))
		non_striker_run_start = non_striker.position
		non_striker_run_finish = Vector3(non_striker.position.x, non_striker.position.y, BATTING_PAIR.opposite_crease_z(non_striker.position.z))
		batter.play_pose("running")
		non_striker.play_pose("running")
		info_label.text = "Running between wickets..."
	else:
		info_label.text = "Finish the current run before starting another."

func _on_dive_pressed() -> void:
	if not hit_registered or shot_outcome_resolved or not run_system.attempt_dive():
		info_label.text = "Start a run before attempting a dive."
		return
	run_duration = 0.35
	run_start_position = batter.position
	run_elapsed = 0.0
	run_timer = 0.35
	run_finish_position = Vector3(batter.position.x, batter.position.y, BATTING_PAIR.opposite_crease_z(batter.position.z))
	non_striker_run_start = non_striker.position
	non_striker_run_finish = Vector3(non_striker.position.x, non_striker.position.y, BATTING_PAIR.opposite_crease_z(non_striker.position.z))
	batter.play_pose("diving")
	non_striker.play_pose("running")
	info_label.text = "DIVE! Batter stretches for the crease."

func _on_score_changed(runs: int, wickets: int, balls: int) -> void:
	var target_text := "   •   Target %d" % match_state.target_runs if match_state.innings_number == 2 else ""
	score_label.text = "%d/%d   •   %d.%d overs%s" % [runs, wickets, int(balls / 6), balls % 6, target_text]

func _on_innings_complete() -> void:
	if match_state.innings_number == 1:
		first_innings_total = match_state.runs
		first_innings_scorecard = scorecard.get_snapshot()
		innings_button.visible = true
		info_label.text = "First innings complete: %d. Tap NEXT INNINGS to chase %d." % [first_innings_total, first_innings_total + 1]
	else:
		innings_button.visible = false
		info_label.text = "MATCH OVER — %s. Final score %s." % [match_state.get_result_text(), match_state.get_score_text()]

func _record_scorecard_delivery(batter_runs: int = 0, extra_type: String = "none", extra_runs: int = 0, legal_ball: bool = true, wicket_type: String = "", completed_runs: int = 0, dismissed_batter_name: String = "") -> void:
	var batter_name := delivery_batter_name if not delivery_batter_name.is_empty() else batter.name
	var bowler_name := delivery_bowler_name if not delivery_bowler_name.is_empty() else bowler.name
	scorecard.record_delivery(batter_name, bowler_name, batter_runs, extra_type, extra_runs, legal_ball, wicket_type, completed_runs, dismissed_batter_name)

func _on_scorecard_pressed() -> void:
	var sections: Array[String] = []
	if match_state.innings_number == 2 and not first_innings_scorecard.is_empty():
		sections.append(_format_scorecard_snapshot(first_innings_scorecard, "FIRST INNINGS"))
	sections.append(_format_scorecard_snapshot(scorecard.get_snapshot(), "SECOND INNINGS" if match_state.innings_number == 2 else "INNINGS"))
	scorecard_dialog.dialog_text = "\n\n".join(sections)
	scorecard_dialog.popup_centered(Vector2i(760, 620))

func _format_scorecard_snapshot(snapshot: Dictionary, heading: String) -> String:
	var lines: Array[String] = [heading]
	var total_runs := int(snapshot.get("total_runs", 0))
	var total_wickets := int(snapshot.get("total_wickets", 0))
	var balls := int(snapshot.get("legal_balls", 0))
	lines.append("Score: %d/%d   Overs: %d.%d" % [total_runs, total_wickets, int(balls / 6), balls % 6])
	lines.append("Batting")
	var batting: Dictionary = snapshot.get("batters", {})
	for player_name in batting.keys():
		var entry: Dictionary = batting[player_name]
		lines.append("%s  %d (%d)  4s %d  6s %d  %s" % [player_name, int(entry.get("runs", 0)), int(entry.get("balls", 0)), int(entry.get("fours", 0)), int(entry.get("sixes", 0)), str(entry.get("dismissal", "not out"))])
	lines.append("Bowling")
	var bowling: Dictionary = snapshot.get("bowlers", {})
	for player_name in bowling.keys():
		var entry: Dictionary = bowling[player_name]
		lines.append("%s  %s overs  %d runs  %d wickets" % [player_name, str(entry.get("overs", "0.0")), int(entry.get("runs_conceded", 0)), int(entry.get("wickets", 0))])
	var extras: Dictionary = snapshot.get("extras", {})
	lines.append("Extras: %d  (Wd %d, NB %d, B %d, LB %d)  •  Dot balls: %d" % [int(snapshot.get("total_extras", 0)), int(extras.get("wides", 0)), int(extras.get("no_balls", 0)), int(extras.get("byes", 0)), int(extras.get("leg_byes", 0)), int(snapshot.get("dot_balls", 0))])
	return "\n".join(lines)

func _configure_player(player: CricketPlayerModel, player_data: Dictionary, team_data: Dictionary, with_bat: bool) -> void:
	if not is_instance_valid(player):
		return
	player.name = str(player_data.name)
	player.jersey_number = int(player_data.jersey_number)
	player.show_bat = with_bat
	player.chase_speed = 8.0 * clampf(float(player_data.get("fielding_skill", 80)) / 80.0, 0.8, 1.2)
	if player == batter:
		batter_stats = player_data
	elif player == bowler:
		bowler_stats = player_data
	player.set_team_colors(team_data.primary, team_data.trim)

func _reset_fielders_to_starting_positions() -> void:
	var positions := [Vector3(-7.0, 0, -2.0), Vector3(7.0, 0, -2.0), Vector3(-11.0, 0, 6.0), Vector3(11.0, 0, 6.0), Vector3(0, 0, -13.0), Vector3(-16.0, 0, 1.0), Vector3(16.0, 0, 1.0)]
	for i in range(7):
		fielders[i].position = positions[i]
		fielders[i].play_pose("idle")
	wicketkeeper.position = Vector3(0.0, 0.0, 5.0)
	wicketkeeper.play_pose("keeper_ready")

func _on_next_innings_pressed() -> void:
	if cleanup_pending or match_state.innings_number != 1 or not match_state.innings_over:
		return
	if not match_state.begin_second_innings(first_innings_total + 1):
		return
	scorecard.reset()
	batting_roster_index = 0
	non_striker_roster_index = 1
	wicket_fell_this_delivery = false
	innings_button.visible = false
	var previous_batting_team := batting_team_data
	batting_team_data = bowling_team_data
	bowling_team_data = previous_batting_team
	var previous_batting_id := batting_team_id
	batting_team_id = bowling_team_id
	bowling_team_id = previous_batting_id
	batting_team_select.select(team_ids.find(batting_team_id))
	bowling_team_select.select(team_ids.find(bowling_team_id))
	_configure_player(batter, batting_team_data.roster[0], batting_team_data, true)
	_configure_player(non_striker, batting_team_data.roster[1], batting_team_data, true)
	_sync_batter_pair_to_striker_end()
	_configure_player(bowler, bowling_team_data.roster[6], bowling_team_data, false)
	var fielding_roster_indices := [0, 1, 2, 3, 5, 7, 8]
	for i in range(7):
		_configure_player(fielders[i], bowling_team_data.roster[fielding_roster_indices[i]], bowling_team_data, false)
	_configure_player(wicketkeeper, bowling_team_data.roster[4], bowling_team_data, false)
	if is_instance_valid(active_fielder):
		active_fielder.stop_chasing()
	active_fielder = null
	for fielder in fielders:
		fielder.stop_chasing()
	if is_instance_valid(active_ball):
		active_ball.queue_free()
	active_ball = null
	delivery_live = false
	bowler_runup_active = false
	ball_is_being_thrown = false
	throw_release_pending = false
	throw_release_timer = 0.0
	throw_resolution_timer = 0.0
	throw_target_wicket = null
	hit_registered = false
	shot_outcome_resolved = false
	pending_shot_runs = 0
	run_timer = 0.0
	run_elapsed = 0.0
	run_system.reset()
	if is_instance_valid(batter_wicket):
		batter_wicket.reset_wicket()
	if is_instance_valid(bowler_wicket):
		bowler_wicket.reset_wicket()
	_reset_fielders_to_starting_positions()
	_sync_batter_pair_to_striker_end()
	bowler.position = Vector3(0.0, 0.0, -7.0)
	batter.play_pose("idle")
	bowler.play_pose("idle")
	_on_score_changed(match_state.runs, match_state.wickets, match_state.legal_balls)
	info_label.text = "Second innings — target %d. Bowl to start the chase." % match_state.target_runs

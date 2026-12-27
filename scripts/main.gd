extends Node3D

@onready var match_state: MatchState = $MatchState
@onready var score_label: Label = $HUD/ScoreLabel
@onready var info_label: Label = $HUD/InfoLabel

func _ready() -> void:
	match_state.score_changed.connect(_on_score_changed)
	match_state.innings_complete.connect(_on_innings_complete)
	$HUD/Controls/RunButton.pressed.connect(_on_run_pressed)
	$HUD/Controls/BoundaryButton.pressed.connect(_on_boundary_pressed)
	$HUD/Controls/SixButton.pressed.connect(_on_six_pressed)
	_on_score_changed(match_state.runs, match_state.wickets, match_state.legal_balls)

func _on_run_pressed() -> void:
	match_state.add_runs(1)

func _on_boundary_pressed() -> void:
	match_state.add_runs(4)

func _on_six_pressed() -> void:
	match_state.add_runs(6)

func _on_score_changed(runs: int, wickets: int, balls: int) -> void:
	score_label.text = "%d/%d   •   %d.%d overs" % [runs, wickets, int(balls / 6), balls % 6]
	info_label.text = "Tap RUN, BOUNDARY or SIX to exercise innings scoring."

func _on_innings_complete() -> void:
	info_label.text = "Innings complete. Restart the scene to play again."

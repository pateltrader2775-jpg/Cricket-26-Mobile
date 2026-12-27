extends SceneTree

const WICKET_SCRIPT = preload("res://scripts/cricket_wicket.gd")
const BALL_SCRIPT = preload("res://scripts/cricket_ball.gd")

func _initialize() -> void:
	var wicket := WICKET_SCRIPT.new()
	root.add_child(wicket)
	var non_ball := Node3D.new()
	wicket._on_part_body_entered(non_ball)
	assert(not wicket.broken, "Non-ball contacts must not break a wicket")
	var ball := BALL_SCRIPT.new()
	wicket._on_part_body_entered(ball)
	assert(wicket.broken, "A cricket-ball impact must break the wicket")
	wicket.broken = false
	wicket._on_part_body_entered(ball)
	assert(wicket.broken, "A subsequent ball impact must still register")
	wicket.reset_wicket()
	assert(not wicket.broken, "Wicket must reset for a new delivery")
	print("PASS: wicket only breaks on cricket-ball contact")
	quit(0)

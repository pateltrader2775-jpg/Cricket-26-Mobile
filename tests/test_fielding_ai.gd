extends SceneTree

const PLAYER_MODEL = preload("res://scripts/player_model.gd")
const BALL_SCRIPT = preload("res://scripts/cricket_ball.gd")

func _initialize() -> void:
	var fielder = PLAYER_MODEL.new()
	root.add_child(fielder)
	var ball = BALL_SCRIPT.new()
	root.add_child(ball)
	ball.global_position = Vector3(5.0, 0.2, 0.0)
	ball.linear_velocity = Vector3(3.0, 0.0, 0.0)
	fielder.global_position = Vector3.ZERO
	fielder.chase_speed = 8.0
	fielder.chase_ball(ball)
	fielder._update_chase(0.1)
	assert(fielder.global_position.x > 0.0, "Fielder must move toward the predicted ball position")
	assert(fielder.global_position.x <= fielder.fielding_bounds.x)
	fielder.stop_chasing()
	assert(fielder.chase_target == null)
	print("PASS: fielder interception movement and chase reset")
	quit(0)

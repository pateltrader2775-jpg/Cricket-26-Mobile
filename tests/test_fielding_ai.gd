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

	var catch_events := 0
	fielder.ball_caught.connect(func(_who: Node3D): catch_events += 1)
	fielder.global_position = Vector3(2.0, 0.0, 2.0)
	ball.global_position = Vector3(2.2, 2.1, 2.0)
	ball.linear_velocity = Vector3.ZERO
	fielder.chase_ball(ball)
	fielder._update_chase(0.016)
	assert(catch_events == 1, "Reachable high ball should trigger a clean catch")
	assert(fielder.current_pose == "catching")

	var pickup_events := 0
	fielder.ball_collected.connect(func(_who: Node3D): pickup_events += 1)
	ball.global_position = Vector3(2.2, 0.25, 2.0)
	fielder.global_position = Vector3(2.0, 0.0, 2.0)
	fielder.chase_ball(ball)
	fielder._update_chase(0.016)
	assert(pickup_events == 1, "Low ball should trigger a ground pickup")
	var keeper = PLAYER_MODEL.new()
	keeper.is_wicketkeeper = true
	root.add_child(keeper)
	var keeper_catches := 0
	keeper.ball_caught.connect(func(_who: Node3D): keeper_catches += 1)
	keeper.global_position = Vector3.ZERO
	ball.global_position = Vector3(1.45, 2.1, 0.0)
	keeper.chase_ball(ball)
	keeper._update_chase(0.016)
	assert(keeper_catches == 1, "Wicketkeeper should have extended reach for a close high catch")
	assert(keeper.is_wicketkeeper)
	keeper.queue_free()
	fielder.play_pose("throwing")
	assert(fielder.current_pose == "throwing", "Fielder must support a throw pose")
	print("PASS: fielder interception, high catches, keeper reach, ground pickup, throw pose and chase reset")
	quit(0)

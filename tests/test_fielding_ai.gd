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
	assert(fielder.chase_velocity.x > 0.0, "Fielder movement should build velocity through acceleration")
	assert(fielder.global_position.x <= fielder.fielding_bounds.x)
	fielder.stop_chasing()
	assert(fielder.chase_target == null)
	assert(fielder.chase_velocity.is_zero_approx(), "Stopping a chase should clear residual movement velocity")
	assert(fielder.get_node("RigRoot/FrontJerseyNumber").text == "7", "Player should display its default jersey number on the front")
	assert(fielder.get_node("RigRoot/BackJerseyNumber").text == "7", "Player should display its jersey number on the back")
	assert(fielder.get_node("RigRoot/ArmLeft/SleeveCuff") != null, "Player kit should include sleeve trim")
	fielder.jersey_number = 18
	fielder._rebuild()
	assert(fielder.get_node("RigRoot/FrontJerseyNumber").text == "18", "Rebuilt player should use its configured jersey number")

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
	assert(fielder.current_pose == "pickup", "Ground pickup should enter the scoop animation")
	fielder._apply_pose()
	var scoop_start: Vector3 = fielder._parts["arm_l"].rotation
	fielder.pose_elapsed = 0.42
	fielder._apply_pose()
	var scoop_finish: Vector3 = fielder._parts["arm_l"].rotation
	assert(not scoop_start.is_equal_approx(scoop_finish), "Ground scoop arms should animate into the pickup")
	assert(fielder._parts["rig"].position.y < 0.0, "Ground pickup should lower the fielder into a crouch")
	fielder.play_pose("diving")
	fielder._apply_pose()
	var dive_start: Vector3 = fielder._parts["arm_l"].rotation
	fielder.pose_elapsed = 0.3
	fielder._apply_pose()
	var dive_reach: Vector3 = fielder._parts["arm_l"].rotation
	assert(not dive_start.is_equal_approx(dive_reach), "Dive arms should animate into the reach")
	fielder.pose_elapsed = 0.62
	fielder._apply_pose()
	assert(fielder._parts["rig"].position.y < 0.0, "Dive should finish in a low landing pose")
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
	assert(keeper.get_node("RigRoot/ArmLeft/Glove").scale.x > fielder.get_node("RigRoot/ArmLeft/Glove").scale.x, "Wicketkeeper should have larger catching gloves")
	keeper.play_pose("keeper_ready")
	keeper._apply_pose()
	assert(is_equal_approx(keeper._parts["rig"].position.y, -0.12), "Keeper-ready pose should lower the body into a crouch")

	# The keeper also gets a small ground-pickup reach bonus.
	var keeper_pickups := 0
	keeper.ball_collected.connect(func(_who: Node3D): keeper_pickups += 1)
	keeper.global_position = Vector3.ZERO
	ball.global_position = Vector3(0.95, 0.25, 0.0)
	keeper.chase_ball(ball)
	keeper._update_chase(0.016)
	assert(keeper_pickups == 1, "Wicketkeeper should collect a ground ball within the extended pickup radius")

	# An ordinary fielder must not inherit the keeper-only reach bonus.
	var ordinary_pickups := 0
	fielder.ball_collected.connect(func(_who: Node3D): ordinary_pickups += 1)
	fielder.global_position = Vector3.ZERO
	ball.global_position = Vector3(0.95, 0.25, 0.0)
	fielder.chase_ball(ball)
	fielder._update_chase(0.016)
	assert(ordinary_pickups == 0, "Ordinary fielder must not use the wicketkeeper pickup bonus")
	keeper.queue_free()
	fielder.play_pose("front_foot")
	assert(fielder.pose_elapsed == 0.0, "A batting shot must reset its animation timer")
	fielder._apply_pose()
	var drive_start: Vector3 = fielder._parts["arm_l"].rotation
	fielder.pose_elapsed = 0.62
	fielder._apply_pose()
	var drive_finish: Vector3 = fielder._parts["arm_l"].rotation
	assert(not drive_start.is_equal_approx(drive_finish), "Front-foot drive must animate into its follow-through")
	assert(not is_zero_approx(fielder._parts["rig"].rotation.y), "Front-foot drive should rotate the torso through the shot")
	fielder.play_pose("bowling")
	assert(fielder.pose_elapsed == 0.0, "Bowling action must reset its animation timer")
	fielder._apply_pose()
	var bowling_gather: Vector3 = fielder._parts["arm_r"].rotation
	fielder.pose_elapsed = 0.52
	fielder._apply_pose()
	var bowling_release: Vector3 = fielder._parts["arm_r"].rotation
	assert(not bowling_gather.is_equal_approx(bowling_release), "Bowler arm must move from gather into release")
	assert(not is_zero_approx(fielder._parts["rig"].rotation.y), "Bowling delivery should rotate the torso")
	fielder.pose_elapsed = 1.2
	fielder._apply_pose()
	var bowling_finish: Vector3 = fielder._parts["arm_r"].rotation
	assert(not bowling_release.is_equal_approx(bowling_finish), "Bowling arm must continue into follow-through")

	fielder.play_pose("throwing")
	assert(fielder.current_pose == "throwing", "Fielder must support a throw pose")
	assert(fielder.pose_elapsed == 0.0, "A new pose must reset its animation timer")
	fielder._apply_pose()
	var throw_windup: Vector3 = fielder._parts["arm_r"].rotation
	fielder.pose_elapsed = 0.42
	fielder._apply_pose()
	var throw_followthrough: Vector3 = fielder._parts["arm_r"].rotation
	assert(not throw_windup.is_equal_approx(throw_followthrough), "Throw animation must progress from wind-up to follow-through")
	print("PASS: fielder interception, high catches, keeper catch/pickup reach, ground pickup, animated throw pose and chase reset")
	quit(0)

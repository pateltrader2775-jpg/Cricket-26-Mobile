extends SceneTree

const BALL_SCRIPT = preload("res://scripts/cricket_ball.gd")

func _initialize() -> void:
	var ground_ball = BALL_SCRIPT.new()
	root.add_child(ground_ball)
	ground_ball.boundary_radius_x = 10.0
	ground_ball.boundary_radius_z = 12.0
	ground_ball.global_position = Vector3(10.1, 0.4, 0.0)
	var ground_result: Array[bool] = []
	ground_ball.boundary_crossed.connect(func(is_six: bool): ground_result.append(is_six))
	ground_ball._physics_process(0.016)
	assert(ground_result.size() == 1 and not ground_result[0], "Ground boundary must be four")
	ground_ball._physics_process(0.016)
	assert(ground_result.size() == 1, "Boundary event must emit only once")

	var aerial_ball = BALL_SCRIPT.new()
	root.add_child(aerial_ball)
	aerial_ball.boundary_radius_x = 10.0
	aerial_ball.boundary_radius_z = 12.0
	aerial_ball.global_position = Vector3(10.1, 2.0, 0.0)
	var aerial_result: Array[bool] = []
	aerial_ball.boundary_crossed.connect(func(is_six: bool): aerial_result.append(is_six))
	aerial_ball._physics_process(0.016)
	assert(aerial_result.size() == 1 and aerial_result[0], "Aerial boundary must be six")
	var bounced_ball = BALL_SCRIPT.new()
	root.add_child(bounced_ball)
	bounced_ball.boundary_radius_x = 10.0
	bounced_ball.boundary_radius_z = 12.0
	bounced_ball.global_position = Vector3(10.1, 2.0, 0.0)
	bounced_ball.has_bounced = true
	var bounced_result: Array[bool] = []
	bounced_ball.boundary_crossed.connect(func(is_six: bool): bounced_result.append(is_six))
	bounced_ball._physics_process(0.016)
	assert(bounced_result.size() == 1 and not bounced_result[0], "Ball that bounced before crossing must be four")
	print("PASS: boundary classification, prior bounce and one-shot signal")
	quit(0)

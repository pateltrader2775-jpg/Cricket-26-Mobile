extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var player_scene: PackedScene = load("res://scenes/player_model.tscn")
	assert(player_scene != null)
	var player = player_scene.instantiate()
	root.add_child(player)
	await process_frame
	assert(player.get_node_or_null("RigRoot") != null)
	assert(player.get_node_or_null("RigRoot/Head") != null)
	assert(player.get_node_or_null("RigRoot/Helmet") != null)
	assert(player.get_node_or_null("RigRoot/Bat") != null)
	player.play_pose("batting")
	assert(player.current_pose == "batting")
	player.play_pose("running")
	assert(player.current_pose == "running")
	var target := Node3D.new()
	target.position = Vector3(0, 0, 2)
	root.add_child(target)
	player.chase_ball(target)
	var start_position: Vector3 = player.position
	player._update_chase(0.1)
	assert(player.position.z > start_position.z)
	player.stop_chasing()

	var ball_scene: PackedScene = load("res://scenes/cricket_ball.tscn")
	assert(ball_scene != null)
	var ball = ball_scene.instantiate()
	root.add_child(ball)
	assert(ball is RigidBody3D)
	assert(ball.get_node_or_null("Visual") != null)
	assert(ball.get_node_or_null("CollisionShape3D") != null)
	ball.bowl(Vector3(0, 0, -18))
	assert(ball.linear_velocity.z < 0.0)
	ball.linear_velocity = Vector3.ZERO
	ball.apply_bat_hit(Vector3.FORWARD, 22.0)
	assert(ball.linear_velocity.length() > 20.0 and ball.linear_velocity.length() < 24.0)

	print("PASS: player model and ball scene tests")
	quit(0)

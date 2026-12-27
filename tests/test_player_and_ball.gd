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
	assert(player.get_node_or_null("RigRoot/Neck") != null)
	assert(player.get_node_or_null("RigRoot/HelmetGrillVertical0") != null)
	assert(player.get_node_or_null("RigRoot/HelmetGrillHorizontal2") != null)
	assert(player.get_node_or_null("RigRoot/LegLeft/PadStrapUpper") != null)
	assert(player.get_node_or_null("RigRoot/LegRight/ShoeSole") != null)
	assert(player.get_node_or_null("RigRoot/ArmRight/Bat") != null)
	player.play_pose("batting")
	assert(player.current_pose == "batting")
	player.play_pose("running")
	assert(player.current_pose == "running")
	player.play_pose("catching")
	assert(player.current_pose == "catching")

	var ball_scene: PackedScene = load("res://scenes/cricket_ball.tscn")
	assert(ball_scene != null)
	var ball = ball_scene.instantiate()
	root.add_child(ball)
	assert(ball is RigidBody3D)
	assert(ball.get_node_or_null("Visual") != null)
	assert(ball.get_node_or_null("CollisionShape3D") != null)
	ball.bowl(Vector3(0, 0, -18))
	assert(ball.linear_velocity.z < 0.0)

	print("PASS: player model and ball scene tests")
	quit(0)

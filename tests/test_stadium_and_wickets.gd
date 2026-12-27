extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var stadium_script = load("res://scripts/stadium.gd")
	assert(stadium_script != null)
	var stadium = stadium_script.new()
	root.add_child(stadium)
	await process_frame
	assert(stadium.get_child_count() >= 120)

	var wicket_scene: PackedScene = load("res://scenes/wicket.tscn")
	assert(wicket_scene != null)
	var wicket = wicket_scene.instantiate()
	root.add_child(wicket)
	await process_frame
	assert(wicket.get_child_count() == 5)
	var rigid_stumps := 0
	for child in wicket.get_children():
		assert(child is RigidBody3D)
		assert(child.get_node_or_null("CollisionShape3D") != null)
		rigid_stumps += 1
	assert(rigid_stumps == 5)

	print("PASS: stadium and wicket physics tests")
	quit(0)

extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var stadium_script = load("res://scripts/stadium.gd")
	assert(stadium_script != null)
	var stadium = stadium_script.new()
	stadium._build_stadium()
	assert(stadium.get_child_count() >= 121)
	var crowd_node = stadium.get_node_or_null("Crowd")
	assert(crowd_node != null)
	assert(crowd_node.multimesh.instance_count == 640)
	assert(crowd_node.multimesh.use_colors)

	var wicket_script = load("res://scripts/cricket_wicket.gd")
	assert(wicket_script != null)
	var wicket = wicket_script.new()
	wicket._build_wicket()
	assert(wicket.get_child_count() == 5)
	for child in wicket.get_children():
		assert(child is RigidBody3D)
		assert(child.get_node_or_null("CollisionShape3D") != null)

	print("PASS: stadium and wicket construction tests")
	quit(0)

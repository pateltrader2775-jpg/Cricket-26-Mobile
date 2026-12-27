extends SceneTree

func _initialize() -> void:
	var wicket := CricketWicket.new()
	root.add_child(wicket)
	var non_ball := Node3D.new()
	wicket._on_part_body_entered(non_ball)
	assert(not wicket.broken, "Non-ball contacts must not break a wicket")
	var ball := CricketBall.new()
	wicket._on_part_body_entered(ball)
	assert(wicket.broken, "A cricket-ball impact must break the wicket")
	wicket.broken = false
	wicket._on_part_body_entered(ball)
	assert(wicket.broken, "A subsequent ball impact must still register")
	print("PASS: wicket only breaks on cricket-ball contact")
	quit(0)

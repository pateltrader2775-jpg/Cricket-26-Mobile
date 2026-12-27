extends SceneTree

const SHOT_PLACEMENT = preload("res://scripts/shot_placement.gd")

func _initialize() -> void:
	var straight := SHOT_PLACEMENT.classify(Vector3(0.05, 0.2, -1.0))
	var point := SHOT_PLACEMENT.classify(Vector3(1.0, 0.1, -0.1))
	var leg := SHOT_PLACEMENT.classify(Vector3(-1.0, 0.2, 0.1))
	var loft := SHOT_PLACEMENT.classify(Vector3(0.1, 0.8, -1.0), true)
	assert(straight.zone == "STRAIGHT")
	assert(point.zone == "POINT" and point.side == "OFF SIDE")
	assert(leg.zone == "SQUARE LEG" and leg.side == "LEG SIDE")
	assert(loft.lofted)
	print("PASS: shot placement zones and loft flag")
	quit(0)

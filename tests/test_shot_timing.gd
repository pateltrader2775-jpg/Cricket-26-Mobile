extends SceneTree

func _initialize() -> void:
	var perfect := ShotTiming.assess(0.1)
	var good := ShotTiming.assess(0.5)
	var rushed := ShotTiming.assess(1.0)
	var missed := ShotTiming.assess(1.6)
	assert(perfect.grade == "PERFECT" and is_equal_approx(perfect.multiplier, 1.15))
	assert(good.grade == "GOOD" and is_equal_approx(good.multiplier, 1.0))
	assert(rushed.grade == "RUSHED" and is_equal_approx(rushed.multiplier, 0.72))
	assert(not missed.contact and missed.grade == "MISS")
	assert(ShotTiming.assess(0.7).contact)
	print("PASS: batting timing grades and power multipliers")
	quit(0)

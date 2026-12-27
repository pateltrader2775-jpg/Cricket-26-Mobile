extends SceneTree

func _initialize() -> void:
	var profiles := BattingShot.get_profiles()
	assert(profiles.size() == 5)
	assert(BattingShot.get_profile(0).name == "FRONT-FOOT DRIVE")
	assert(BattingShot.get_profile(2).name == "DEFENSIVE BLOCK")
	assert(BattingShot.get_profile(3).name == "LOFTED DRIVE")
	assert(BattingShot.get_profile(5).name == "FRONT-FOOT DRIVE")
	var cut := BattingShot.get_direction(BattingShot.get_profile(1))
	var pull := BattingShot.get_direction(BattingShot.get_profile(4))
	var loft := BattingShot.get_direction(BattingShot.get_profile(3))
	assert(cut.x > 0.5)
	assert(pull.x < -0.5)
	assert(loft.y > 0.5)
	assert(BattingShot.get_profile(2).power < BattingShot.get_profile(0).power)
	print("PASS: batting profiles, directions, loft and defensive power")
	quit(0)

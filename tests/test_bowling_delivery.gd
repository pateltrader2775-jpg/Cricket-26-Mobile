extends SceneTree

const Delivery = preload("res://scripts/bowling_delivery.gd")

func _initialize() -> void:
	var types := Delivery.get_types()
	assert(types.size() == 4)
	var speeds: Array[float] = []
	for i in range(types.size()):
		var profile: Dictionary = Delivery.get_profile(i)
		assert(profile.name == types[i])
		assert(float(profile.speed) > 0.0)
		var velocity: Vector3 = Delivery.get_velocity(profile)
		assert(velocity.z > 0.0)
		speeds.append(float(profile.speed))
	assert(speeds[0] > speeds[1])
	assert(speeds[1] > speeds[3])
	assert(Delivery.get_profile(4).name == "FAST")
	assert(float(Delivery.get_profile(1).swing) < 0.0)
	assert(float(Delivery.get_profile(2).swing) > 0.0)
	print("PASS: bowling variation profile tests")
	quit(0)

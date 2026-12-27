extends RefCounted
class_name BattingShot

const PROFILES: Array[Dictionary] = [
	{"name":"FRONT-FOOT DRIVE","direction":"STRAIGHT","description":"Balanced ground drive","power":22.0,"vector":Vector3(0.05,0.22,-1.0),"pose":"front_foot"},
	{"name":"BACK-FOOT CUT","direction":"OFF SIDE","description":"Square cut along the ground","power":18.0,"vector":Vector3(1.0,0.12,-0.25),"pose":"back_foot"},
	{"name":"DEFENSIVE BLOCK","direction":"STRAIGHT","description":"Soft hands, low-power block","power":5.0,"vector":Vector3(0.0,0.05,-1.0),"pose":"defensive"},
	{"name":"LOFTED DRIVE","direction":"STRAIGHT","description":"High-risk aerial attacking shot","power":30.0,"vector":Vector3(-0.12,0.78,-1.0),"pose":"lofted"},
	{"name":"BACK-FOOT PULL","direction":"LEG SIDE","description":"Square leg-side attacking shot","power":24.0,"vector":Vector3(-1.0,0.25,0.18),"pose":"back_foot"}
]

static func get_profiles() -> Array[Dictionary]:
	return PROFILES.duplicate(true)

static func get_profile(index: int) -> Dictionary:
	return PROFILES[posmod(index, PROFILES.size())].duplicate(true)

static func get_direction(profile: Dictionary) -> Vector3:
	var direction: Vector3 = profile.get("vector", Vector3(0, 0.2, -1))
	return direction.normalized()

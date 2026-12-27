extends Node3D
class_name CricketWicket

signal wicket_broken

@export var stump_height := 0.72
@export var stump_radius := 0.035
@export var stump_spacing := 0.12

var broken := false

func _ready() -> void:
	_build_wicket()

func _build_wicket() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.91, 0.84, 0.64)
	wood.roughness = 0.7
	var stump_mesh := CylinderMesh.new()
	stump_mesh.top_radius = stump_radius
	stump_mesh.bottom_radius = stump_radius
	stump_mesh.height = stump_height
	var stump_shape := CylinderShape3D.new()
	stump_shape.radius = stump_radius
	stump_shape.height = stump_height
	for i in range(3):
		var body := RigidBody3D.new()
		body.name = "Stump%d" % (i + 1)
		body.mass = 0.18
		body.position = Vector3((i - 1) * stump_spacing, stump_height * 0.5, 0)
		body.linear_damp = 0.4
		body.angular_damp = 0.35
		_enable_hit_detection(body)
		var visual := MeshInstance3D.new()
		visual.mesh = stump_mesh
		visual.material_override = wood
		body.add_child(visual)
		var collision := CollisionShape3D.new()
		collision.shape = stump_shape
		body.add_child(collision)
		add_child(body)

	var bail_mesh := BoxMesh.new()
	bail_mesh.size = Vector3(0.13, 0.025, 0.035)
	var bail_shape := BoxShape3D.new()
	bail_shape.size = bail_mesh.size
	for i in range(2):
		var bail := RigidBody3D.new()
		bail.name = "Bail%d" % (i + 1)
		bail.mass = 0.04
		bail.position = Vector3((i - 0.5) * stump_spacing, stump_height + 0.015, 0)
		bail.linear_damp = 0.35
		_enable_hit_detection(bail)
		var visual := MeshInstance3D.new()
		visual.mesh = bail_mesh
		visual.material_override = wood
		bail.add_child(visual)
		var collision := CollisionShape3D.new()
		collision.shape = bail_shape
		bail.add_child(collision)
		add_child(bail)

func _enable_hit_detection(part: RigidBody3D) -> void:
	part.contact_monitor = true
	part.max_contacts_reported = 4
	part.body_entered.connect(_on_part_body_entered)

func _on_part_body_entered(other: Node3D) -> void:
	if broken or not (other is CricketBall):
		return
	broken = true
	wicket_broken.emit()

func reset_wicket() -> void:
	broken = false
	for part in get_children():
		if part is RigidBody3D:
			var body := part as RigidBody3D
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			body.sleeping = false
			if body.name.begins_with("Stump"):
				var index := int(body.name.trim_prefix("Stump")) - 1
				body.position = Vector3((index - 1) * stump_spacing, stump_height * 0.5, 0)
			else:
				var index := int(body.name.trim_prefix("Bail"))
				body.position = Vector3((index - 0.5) * stump_spacing, stump_height + 0.015, 0)
			body.rotation = Vector3.ZERO

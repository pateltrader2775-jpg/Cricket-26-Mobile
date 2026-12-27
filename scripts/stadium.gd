extends Node3D
class_name CricketStadium

@export_range(16, 64, 1) var segment_count := 40
@export var radius_x := 25.0
@export var radius_z := 31.0

func _ready() -> void:
	_build_stadium()

func _build_stadium() -> void:
	var boundary_mesh := BoxMesh.new()
	boundary_mesh.size = Vector3(0.32, 0.12, 1.1)
	var stand_mesh := BoxMesh.new()
	stand_mesh.size = Vector3(1.25, 0.85, 2.2)
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(0.75, 0.18, 1.3)
	var rope_material := _material(Color(0.92, 0.88, 0.68), 0.85)
	var stand_material := _material(Color(0.13, 0.18, 0.23), 0.9)
	var seat_materials := [
		_material(Color(0.72, 0.12, 0.1), 0.8),
		_material(Color(0.08, 0.28, 0.72), 0.8),
		_material(Color(0.9, 0.78, 0.2), 0.8),
		_material(Color(0.86, 0.88, 0.9), 0.8)
	]
	for i in range(segment_count):
		var angle := TAU * float(i) / float(segment_count)
		var direction := Vector3(cos(angle), 0, sin(angle))
		var rope := MeshInstance3D.new()
		rope.mesh = boundary_mesh
		rope.material_override = rope_material
		rope.position = Vector3(direction.x * radius_x, -0.28, direction.z * radius_z)
		rope.rotation.y = -angle
		add_child(rope)

		var stand := MeshInstance3D.new()
		stand.mesh = stand_mesh
		stand.material_override = stand_material
		stand.position = Vector3(direction.x * (radius_x + 4.0), 0.25, direction.z * (radius_z + 4.0))
		stand.rotation.y = -angle
		add_child(stand)

		for row in range(2):
			var seat := MeshInstance3D.new()
			seat.mesh = seat_mesh
			seat.material_override = seat_materials[(i + row) % seat_materials.size()]
			seat.position = Vector3(direction.x * (radius_x + 3.2 + row * 1.05), 0.78 + row * 0.38, direction.z * (radius_z + 3.2 + row * 1.05))
			seat.rotation.y = -angle
			add_child(seat)

func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

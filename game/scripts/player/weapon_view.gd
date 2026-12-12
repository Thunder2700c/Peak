extends Node3D
class_name PeakWeaponView

var _weapon_parts: Node3D
var _muzzle: MeshInstance3D
var _recoil: float = 0.0
var _base_position := Vector3(0.32, -0.27, -0.58)

func _ready() -> void:
	position = _base_position
	_weapon_parts = Node3D.new()
	_weapon_parts.name = "WeaponGeometry"
	add_child(_weapon_parts)
	var dark := _mat(Color("#202a30"), 0.34, 0.72)
	var steel := _mat(Color("#68747b"), 0.28, 0.82)
	var grip := _mat(Color("#4a3328"), 0.9, 0.0)
	_add_box("Receiver", Vector3(0.17, 0.19, 0.48), Vector3(0, 0, 0), dark)
	_add_box("UpperRail", Vector3(0.12, 0.045, 0.34), Vector3(0, 0.12, -0.06), steel)
	_add_box("Barrel", Vector3(0.075, 0.075, 0.48), Vector3(0, 0.015, -0.43), steel)
	_add_box("Muzzle", Vector3(0.105, 0.105, 0.09), Vector3(0, 0.015, -0.69), dark)
	_add_box("HandGuard", Vector3(0.14, 0.12, 0.28), Vector3(0, 0.01, -0.31), dark)
	_add_box("Grip", Vector3(0.12, 0.23, 0.14), Vector3(0, -0.19, 0.12), grip, Vector3(-12, 0, 0))
	_add_box("Stock", Vector3(0.15, 0.13, 0.2), Vector3(0, 0.015, 0.31), grip)
	_add_box("SightRear", Vector3(0.035, 0.07, 0.045), Vector3(0, 0.17, 0.08), steel)
	_add_box("SightFront", Vector3(0.03, 0.06, 0.04), Vector3(0, 0.15, -0.52), steel)
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.11
	flash_mesh.height = 0.22
	_muzzle = MeshInstance3D.new()
	_muzzle.mesh = flash_mesh
	_muzzle.material_override = _mat(Color("#ffcf65"), 0.25, 0.0, true)
	_muzzle.position = Vector3(0, 0.015, -0.77)
	_muzzle.visible = false
	_weapon_parts.add_child(_muzzle)

func _process(delta: float) -> void:
	_recoil = move_toward(_recoil, 0.0, delta * 2.8)
	position = _base_position + Vector3(0, sin(Time.get_ticks_msec() * 0.004) * 0.006, _recoil)
	if _muzzle.visible and _recoil < 0.015:
		_muzzle.visible = false

func play_fire() -> void:
	_recoil = 0.075
	_muzzle.visible = true

func _mat(color: Color, roughness_value: float, metallic_value: float, emission: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = metallic_value
	if emission:
		material.emission_enabled = true
		material.emission = color
	return material

func _add_box(part_name: String, size: Vector3, at: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> void:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = at
	part.rotation_degrees = rotation_degrees
	part.material_override = material
	_weapon_parts.add_child(part)

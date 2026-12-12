extends Node3D
class_name PeakWorldBuilder

@export_range(1, 5, 1) var block_count: int = 3
@export var block_spacing: float = 34.0
@export var seed_value: int = 2700

var _rng := RandomNumberGenerator.new()
var _ground_material: StandardMaterial3D
var _road_material: StandardMaterial3D
var _window_material: StandardMaterial3D
var _building_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
	_rng.seed = seed_value
	_create_materials()
	_create_environment()
	_create_ground()
	_create_city_blocks()
	_create_parked_cars()

func _create_materials() -> void:
	_ground_material = _textured_material("res://assets/ground_textures/dry_river_pebbles_diff_2k.jpg", "res://assets/ground_textures/dry_river_pebbles_nor_gl_2k.jpg", Color("#9b988b"))
	_road_material = _material(Color("#30343a"), 0.94)
	_window_material = _material(Color("#526875"), 0.28)
	var concrete := _textured_material("res://assets/wall_textures/rebar_reinforced_concrete_diff_2k.jpg", "res://assets/wall_textures/rebar_reinforced_concrete_nor_gl_2k.jpg", Color("#b5b0a5"))
	var grass := _textured_material("res://assets/ground_textures/sparse_grass_diff_2k.jpg", "res://assets/ground_textures/sparse_grass_nor_gl_2k.jpg", Color("#a0a18a"))
	var metal := _textured_material("res://assets/metal_box_texture/metal_plate_02_diff_2k.png", "res://assets/metal_box_texture/metal_plate_02_nor_gl_2k.png", Color("#8a9295"))
	_building_materials = [concrete, grass, metal, _material(Color("#697985"), 0.82)]

func _textured_material(albedo_path: String, normal_path: String, tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	var albedo := load(albedo_path) as Texture2D
	var normal := load(normal_path) as Texture2D
	if albedo != null:
		material.albedo_texture = albedo
	material.albedo_color = tint
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
	material.roughness = 0.9
	material.uv1_scale = Vector3(28, 28, 1) if "ground_textures" in albedo_path else Vector3(3, 3, 1)
	return material

func _material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	return material

func _create_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#26394b")
	sky_material.sky_horizon_color = Color("#b6a18b")
	sky_material.ground_bottom_color = Color("#343b3c")
	sky_material.ground_horizon_color = Color("#8e8273")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#8b9aa3")
	environment.ambient_light_energy = 0.55
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color("#f1d9b7")
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	add_child(sun)

func _create_ground() -> void:
	_add_box("Terrain", Vector3(260.0, 1.0, 260.0), Vector3(0.0, -0.55, 0.0), _ground_material, true)
	_add_box("MainRoad", Vector3(12.0, 0.12, 260.0), Vector3.ZERO, _road_material, true)
	_add_box("CrossRoad", Vector3(260.0, 0.12, 12.0), Vector3(0.0, 0.02, 0.0), _road_material, true)
	for side in [-1.0, 1.0]:
		_add_box("Sidewalk", Vector3(3.0, 0.22, 260.0), Vector3(side * 7.5, 0.05, 0.0), _material(Color("#9b9a8d"), 0.95), true)

func _create_city_blocks() -> void:
	for x in range(-block_count, block_count + 1):
		for z in range(-block_count, block_count + 1):
			if x == 0 or z == 0:
				continue
			var center := Vector3(float(x) * block_spacing, 0.0, float(z) * block_spacing)
			var width := _rng.randf_range(8.0, 13.0)
			var depth := _rng.randf_range(8.0, 13.0)
			var height := _rng.randf_range(7.0, 23.0)
			var material := _building_materials[_rng.randi_range(0, _building_materials.size() - 1)]
			_add_building(center, Vector3(width, height, depth), material)

func _add_building(center: Vector3, size: Vector3, material: StandardMaterial3D) -> void:
	var building := Node3D.new()
	building.name = "Building"
	building.position = center
	add_child(building)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position.y = size.y * 0.5
	mesh_instance.material_override = material
	building.add_child(mesh_instance)
	var body := StaticBody3D.new()
	body.position.y = size.y * 0.5
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	building.add_child(body)
	_add_windows(building, size)

func _add_windows(parent: Node3D, size: Vector3) -> void:
	var floors := maxi(1, int(size.y / 3.2))
	var transforms: Array[Transform3D] = []
	for floor_index in range(floors):
		var y := 1.6 + float(floor_index) * 3.0
		for side in [-1.0, 1.0]:
			transforms.append(Transform3D(Basis(), Vector3(side * (size.x * 0.5 + 0.045), y, 0.0)))
	var window_mesh := BoxMesh.new()
	window_mesh.size = Vector3(0.08, 1.05, 1.35)
	window_mesh.material = _window_material
	var multi_mesh := MultiMesh.new()
	multi_mesh.transform_format = MultiMesh.TRANSFORM_3D
	multi_mesh.mesh = window_mesh
	multi_mesh.instance_count = transforms.size()
	for index in range(transforms.size()):
		multi_mesh.set_instance_transform(index, transforms[index])
	var windows := MultiMeshInstance3D.new()
	windows.multimesh = multi_mesh
	parent.add_child(windows)

func _add_box(node_name: String, size: Vector3, at: Vector3, material: Material, collision_enabled: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = material
	add_child(mesh_instance)
	if collision_enabled:
		var body := StaticBody3D.new()
		body.name = node_name + "Collision"
		body.position = at
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)


func _create_parked_cars() -> void:
	var body_materials := [
		_material(Color("#465b68"), 0.48),
		_material(Color("#6c5145"), 0.5),
		_material(Color("#a9a9a0"), 0.42)
	]
	var glass := _material(Color("#172a35"), 0.18)
	var rubber := _material(Color("#17191b"), 0.95)
	for index in range(4):
		var car := Node3D.new()
		car.name = "ParkedCar_%02d" % index
		car.position = Vector3(9.4 if index % 2 == 0 else -9.4, 0.0, -42.0 + float(index) * 27.0)
		car.rotation.y = PI if index % 2 == 0 else 0.0
		add_child(car)
		var car_body := StaticBody3D.new()
		var car_collision := CollisionShape3D.new()
		var car_shape := BoxShape3D.new()
		car_shape.size = Vector3(2.0, 1.15, 4.0)
		car_collision.shape = car_shape
		car_collision.position.y = 0.72
		car_body.add_child(car_collision)
		car.add_child(car_body)
		_add_car_box(car, Vector3(2.0, 0.62, 4.0), Vector3(0, 0.68, 0), body_materials[index % body_materials.size()])
		_add_car_box(car, Vector3(1.58, 0.72, 1.9), Vector3(0, 1.28, -0.15), glass)
		for side in [-1.0, 1.0]:
			for axle in [-1.25, 1.25]:
				var wheel := MeshInstance3D.new()
				var wheel_mesh := CylinderMesh.new()
				wheel_mesh.top_radius = 0.36
				wheel_mesh.bottom_radius = 0.36
				wheel_mesh.height = 0.22
				wheel.mesh = wheel_mesh
				wheel.material_override = rubber
				wheel.position = Vector3(side * 1.02, 0.38, axle)
				wheel.rotation.z = PI * 0.5
				car.add_child(wheel)

func _add_car_box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

extends Node3D
class_name PeakWorldBuilder

@export_range(1, 5, 1) var block_count: int = 3
@export var block_spacing: float = 24.0
@export var seed_value: int = 2700
@export_enum("Performance:0", "Balanced:1", "High:2") var visual_quality: int = 1

var _rng := RandomNumberGenerator.new()
var _ground_material: StandardMaterial3D
var _road_material: StandardMaterial3D
var _window_material: StandardMaterial3D
var _building_materials: Array[StandardMaterial3D] = []
var _trim_material: StandardMaterial3D
var _grass_material: StandardMaterial3D
var _neon_materials: Array[StandardMaterial3D] = []

func _ready() -> void:
	_rng.seed = seed_value
	_create_materials()
	_create_environment()
	_create_ground()
	_create_road_details()
	_create_city_blocks()
	_create_parked_cars()
	_create_street_life()
	_create_distant_skyline()

func _create_materials() -> void:
	_ground_material = _textured_material("res://assets/ground_textures/dry_river_pebbles_diff_2k.jpg", "res://assets/ground_textures/dry_river_pebbles_nor_gl_2k.jpg", Color("#b4b0a0"), "res://assets/ground_textures/dry_river_pebbles_arm_2k.jpg")
	_grass_material = _textured_material("res://assets/ground_textures/sparse_grass_diff_2k.jpg", "res://assets/ground_textures/sparse_grass_nor_gl_2k.jpg", Color("#9aa18b"), "res://assets/ground_textures/sparse_grass_arm_2k.jpg")
	_road_material = _material(Color("#202b35"), 0.48, 0.12)
	_window_material = _material(Color("#6e9bad"), 0.2, 0.48)
	_trim_material = _material(Color("#202b33"), 0.58, 0.35)
	var concrete := _textured_material("res://assets/wall_textures/rebar_reinforced_concrete_diff_2k.jpg", "res://assets/wall_textures/rebar_reinforced_concrete_nor_gl_2k.jpg", Color("#b8b7b1"), "res://assets/wall_textures/rebar_reinforced_concrete_arm_2k.jpg")
	var metal := _textured_material("res://assets/metal_box_texture/metal_plate_02_diff_2k.png", "res://assets/metal_box_texture/metal_plate_02_nor_gl_2k.png", Color("#8d9da2"), "", "res://assets/metal_box_texture/metal_plate_02_rough_2k.png", "res://assets/metal_box_texture/metal_plate_02_metal_2k.png", "res://assets/metal_box_texture/metal_plate_02_ao_2k.png")
	var glass_tower := _material(Color("#31566c"), 0.2, 0.62)
	var warm_stone := _material(Color("#a99b89"), 0.86, 0.0)
	_building_materials = [concrete, metal, glass_tower, warm_stone]
	_neon_materials = [
		_material(Color("#16cbd1"), 0.28, 0.12, true),
		_material(Color("#ffb35e"), 0.28, 0.08, true),
		_material(Color("#f070a8"), 0.28, 0.08, true),
		_material(Color("#90a9ff"), 0.28, 0.08, true)
	]

func _textured_material(albedo_path: String, normal_path: String, tint: Color, arm_path: String = "", roughness_path: String = "", metallic_path: String = "", ao_path: String = "") -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	var albedo := load(albedo_path) as Texture2D
	var normal := load(normal_path) as Texture2D
	if albedo != null:
		material.albedo_texture = albedo
	material.albedo_color = tint
	if normal != null:
		material.normal_enabled = true
		material.normal_texture = normal
	if not arm_path.is_empty():
		var arm := load(arm_path) as Texture2D
		if arm != null:
			material.metallic = 1.0
			material.ao_enabled = true
			material.ao_texture = arm
			material.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			material.roughness_texture = arm
			material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
			material.metallic_texture = arm
			material.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	if not roughness_path.is_empty():
		material.roughness_texture = load(roughness_path) as Texture2D
	if not metallic_path.is_empty():
		material.metallic = 1.0
		material.metallic_texture = load(metallic_path) as Texture2D
	if not ao_path.is_empty():
		material.ao_enabled = true
		material.ao_texture = load(ao_path) as Texture2D
	material.roughness = 1.0 if not arm_path.is_empty() or not roughness_path.is_empty() else (0.9 if "ground_textures" in albedo_path else 0.72)
	material.uv1_scale = Vector3(8, 8, 1) if "ground_textures" in albedo_path else Vector3(2.5, 2.5, 1)
	return material

func _material(color: Color, roughness_value: float, metallic_value: float = 0.0, emissive: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = metallic_value
	if emissive:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 2.2
	return material

func _create_environment() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_shader := load("res://game/shaders/peak_sky.gdshader") as Shader
	var sky_material := ShaderMaterial.new()
	sky_material.shader = sky_shader
	sky_material.set_shader_parameter("zenith_color", Color("#284d78"))
	sky_material.set_shader_parameter("horizon_color", Color("#d5e2e8"))
	sky_material.set_shader_parameter("lower_horizon_color", Color("#91a7b4"))
	sky_material.set_shader_parameter("cloud_color", Color("#f4f5f3"))
	sky_material.set_shader_parameter("cloud_coverage", 0.46)
	sky_material.set_shader_parameter("cloud_opacity", 0.38)
	sky_material.set_shader_parameter("sun_glow", 0.62)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.92
	environment.ambient_light_sky_contribution = 0.88
	environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	environment.tonemap_agx_contrast = 1.18
	environment.tonemap_exposure = 1.0

	# A restrained bloom keeps emissive lights luminous without washing out the frame.
	environment.glow_enabled = true
	environment.glow_intensity = 0.58
	environment.glow_bloom = 0.08
	environment.glow_hdr_threshold = 1.15
	environment.glow_hdr_luminance_cap = 8.0

	# Depth fog gives the skyline and far streets a soft atmospheric falloff.
	environment.fog_enabled = true
	environment.fog_light_color = Color("#a9c1d0")
	environment.fog_light_energy = 0.82
	environment.fog_density = 0.00135
	environment.fog_depth_begin = 28.0
	environment.fog_depth_end = 170.0
	environment.fog_depth_curve = 1.35
	environment.fog_sun_scatter = 0.18
	environment.fog_aerial_perspective = 0.62

	# Balanced is the Android default; High adds screen-space reflections.
	environment.ssao_enabled = visual_quality >= 1
	environment.ssao_radius = 0.85
	environment.ssao_intensity = 1.15
	environment.ssao_power = 1.32
	environment.ssao_detail = 0.28
	environment.ssao_horizon = 0.055
	environment.ssao_sharpness = 0.92
	environment.ssr_enabled = visual_quality >= 2
	environment.ssr_max_steps = 32
	environment.ssr_fade_in = 0.12
	environment.ssr_fade_out = 1.4

	# Gentle anime-inspired grading: richer colour, lifted daylight and controlled contrast.
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.025
	environment.adjustment_contrast = 1.055
	environment.adjustment_saturation = 1.12

	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	_create_screen_grade()

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color("#fff0df")
	sun.light_energy = 1.18
	sun.light_angular_distance = 0.42
	sun.directional_shadow_max_distance = 82.0
	sun.shadow_blur = 1.2
	sun.shadow_enabled = true
	add_child(sun)

func _create_screen_grade() -> void:
	var grade_shader := load("res://game/shaders/cinematic_grade.gdshader") as Shader
	if grade_shader == null:
		push_warning("PEAK visual grade shader could not be loaded.")
		return
	var canvas_layer := CanvasLayer.new()
	canvas_layer.name = "CinematicGrade"
	canvas_layer.layer = 0
	var overlay := ColorRect.new()
	overlay.name = "GradeOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = grade_shader
	overlay.material = material
	canvas_layer.add_child(overlay)
	add_child(canvas_layer)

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
	_add_detail_box(building, "FacadePlinth", Vector3(size.x + 0.2, 0.24, size.z + 0.2), Vector3(0, 0.12, 0), _trim_material)
	_add_detail_box(building, "RoofCap", Vector3(size.x + 0.18, 0.18, size.z + 0.18), Vector3(0, size.y + 0.06, 0), _trim_material)
	for side in [-1.0, 1.0]:
		_add_detail_box(building, "FacadeFin", Vector3(0.12, size.y, 0.16), Vector3(side * (size.x * 0.5 + 0.045), size.y * 0.5, size.z * 0.5 + 0.045), _trim_material)
	_add_windows(building, size)
	if size.x > 9.5:
		var sign_index := _rng.randi_range(0, _neon_materials.size() - 1)
		_add_detail_box(building, "ShopSignBacking", Vector3(minf(size.x * 0.62, 5.5), 0.72, 0.12), Vector3(0, minf(3.2, size.y * 0.42), size.z * 0.5 + 0.1), _trim_material)
		_add_detail_box(building, "ShopSignNeon", Vector3(minf(size.x * 0.48, 4.3), 0.11, 0.035), Vector3(0, minf(3.2, size.y * 0.42), size.z * 0.5 + 0.18), _neon_materials[sign_index])

func _add_windows(parent: Node3D, size: Vector3) -> void:
	var floors := maxi(1, int(size.y / 3.2))
	var transforms: Array[Transform3D] = []
	var columns_x := maxi(2, int(size.x / 2.8))
	var columns_z := maxi(2, int(size.z / 2.8))
	for floor_index in range(floors):
		var y := 1.6 + float(floor_index) * 3.0
		for side in [-1.0, 1.0]:
			for column in range(columns_z):
				var z := (float(column) - float(columns_z - 1) * 0.5) * 2.6
				transforms.append(Transform3D(Basis(), Vector3(side * (size.x * 0.5 + 0.045), y, z)))
		for side in [-1.0, 1.0]:
			for column in range(columns_x):
				var x := (float(column) - float(columns_x - 1) * 0.5) * 2.6
				transforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, y, side * (size.z * 0.5 + 0.045))))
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

func _add_detail_box(parent: Node3D, part_name: String, size: Vector3, at: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)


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



func _create_road_details() -> void:
	var road_edge := _material(Color("#d4d9d4"), 0.82)
	var lane_mark := _material(Color("#e9c178"), 0.72, 0.0, true)
	for z in range(-120, 121, 14):
		_add_box("CentreLaneDash", Vector3(0.12, 0.025, 4.2), Vector3(0, 0.075, float(z)), lane_mark, false)
	for side in [-1.0, 1.0]:
		_add_box("RoadEdgeLine", Vector3(0.1, 0.025, 250), Vector3(side * 5.55, 0.075, 0), road_edge, false)
		for stripe in range(12):
			var stripe_z: float = float(side) * 8.0 + (float(stripe) - 5.5) * 0.74
			_add_box("CrosswalkStripe", Vector3(9.5, 0.025, 0.38), Vector3(0, 0.085, stripe_z), road_edge, false)
	for z in range(-112, 113, 16):
		for side in [-1.0, 1.0]:
			_add_box("SidewalkJoint", Vector3(2.8, 0.012, 0.035), Vector3(side * 7.5, 0.166, float(z)), road_edge, false)

func _create_street_life() -> void:
	for side in [-1.0, 1.0]:
		for z in [-72.0, -24.0, 24.0, 72.0]:
			_create_street_lamp(Vector3(side * 8.65, 0, z), side)
		for z in [-48.0, 0.0, 48.0]:
			_create_tree_planter(Vector3(side * 7.65, 0, z))

func _create_street_lamp(at: Vector3, side: float) -> void:
	var lamp := Node3D.new()
	lamp.name = "StreetLamp"
	lamp.position = at
	add_child(lamp)
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.055
	pole_mesh.bottom_radius = 0.09
	pole_mesh.height = 4.1
	var pole := MeshInstance3D.new()
	pole.mesh = pole_mesh
	pole.position.y = 2.05
	pole.material_override = _trim_material
	lamp.add_child(pole)
	_add_detail_box(lamp, "LampArm", Vector3(0.8, 0.07, 0.07), Vector3(-side * 0.34, 4.0, 0), _trim_material)
	_add_detail_box(lamp, "LampHousing", Vector3(0.52, 0.14, 0.32), Vector3(-side * 0.64, 3.92, 0), _neon_materials[0])
	if absf(at.z) < 30.0:
		var light := OmniLight3D.new()
		light.position = Vector3(-side * 0.64, 3.75, 0)
		light.light_color = Color("#9be6ff")
		light.light_energy = 0.48
		light.omni_range = 7.5
		light.shadow_enabled = false
		lamp.add_child(light)

func _create_tree_planter(at: Vector3) -> void:
	var tree := Node3D.new()
	tree.name = "StreetTree"
	tree.position = at
	add_child(tree)
	_add_detail_box(tree, "Planter", Vector3(1.6, 0.34, 1.6), Vector3(0, 0.17, 0), _trim_material)
	var grass_top := MeshInstance3D.new()
	var grass_mesh := BoxMesh.new()
	grass_mesh.size = Vector3(1.42, 0.04, 1.42)
	grass_top.mesh = grass_mesh
	grass_top.position.y = 0.36
	grass_top.material_override = _grass_material
	tree.add_child(grass_top)
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.17
	trunk_mesh.height = 2.0
	var trunk := MeshInstance3D.new()
	trunk.mesh = trunk_mesh
	trunk.position.y = 1.45
	trunk.material_override = _material(Color("#574539"), 0.96)
	tree.add_child(trunk)
	var foliage_mesh := SphereMesh.new()
	foliage_mesh.radius = 1.05
	foliage_mesh.height = 1.8
	foliage_mesh.radial_segments = 8
	foliage_mesh.rings = 5
	var foliage := MeshInstance3D.new()
	foliage.mesh = foliage_mesh
	foliage.position.y = 2.7
	foliage.material_override = _material(Color("#3f765e"), 0.94)
	tree.add_child(foliage)

func _create_distant_skyline() -> void:
	var skyline_material := _material(Color("#547385"), 0.32, 0.48)
	for index in range(10):
		var side := -1.0 if index % 2 == 0 else 1.0
		var lane := float(index) * 0.5
		var height := 28.0 + float((index * 7) % 23)
		var width := 10.0 + float(index % 3) * 2.0
		var depth := 10.0 + float((index + 1) % 3) * 2.0
		var tower := MeshInstance3D.new()
		var tower_mesh := BoxMesh.new()
		tower_mesh.size = Vector3(width, height, depth)
		tower.mesh = tower_mesh
		tower.position = Vector3(side * (98.0 + lane * 3.5), height * 0.5 - 0.05, -92.0 + lane * 34.0)
		tower.material_override = skyline_material
		add_child(tower)
		var cap := MeshInstance3D.new()
		var cap_mesh := BoxMesh.new()
		cap_mesh.size = Vector3(width + 0.5, 0.35, depth + 0.5)
		cap.mesh = cap_mesh
		cap.position = tower.position + Vector3(0, height * 0.5, 0)
		cap.material_override = _trim_material
		add_child(cap)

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
		car_shape.size = Vector3(2.0, 1.6, 4.0)
		car_collision.shape = car_shape
		car_collision.position.y = 0.85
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

extends Node3D

var player_ref: Node3D
var sway_nodes: Array[Node3D] = []
var glow_lights: Array[OmniLight3D] = []
var elapsed := 0.0

const PLANT_OFFSETS := [
    Vector2(-24, -20), Vector2(-13, -27), Vector2(3, -30), Vector2(19, -24),
    Vector2(29, -10), Vector2(25, 12), Vector2(13, 27), Vector2(-5, 30),
    Vector2(-22, 22), Vector2(-31, 5), Vector2(-18, -2), Vector2(8, 8),
    Vector2(2, 19), Vector2(-9, 9), Vector2(20, 3), Vector2(-28, -29),
    Vector2(31, 27), Vector2(0, -15)
]

const FLORA_COLORS := [
    Color(0.15, 1.0, 0.78), Color(0.32, 0.62, 1.0),
    Color(0.72, 0.38, 1.0), Color(0.45, 1.0, 0.35)
]

func setup(target: Node3D) -> void:
    player_ref = target
    _create_forest_patch()

func _process(delta: float) -> void:
    elapsed += delta
    for i in range(sway_nodes.size()):
        var plant := sway_nodes[i]
        if is_instance_valid(plant):
            plant.rotation.z = sin(elapsed * 0.8 + float(i) * 1.7) * 0.045
            plant.rotation.x = cos(elapsed * 0.65 + float(i)) * 0.035
    for i in range(glow_lights.size()):
        var light := glow_lights[i]
        if is_instance_valid(light):
            light.light_energy = 0.65 + 0.22 * sin(elapsed * 1.4 + float(i) * 1.3)

func _create_forest_patch() -> void:
    if not is_instance_valid(player_ref):
        return
    var world := get_parent()
    var dimension := 0
    if world != null and "dimension_index" in world:
        dimension = int(world.dimension_index)
    var terrain_noise := FastNoiseLite.new()
    terrain_noise.seed = 73129 + dimension * 9187
    terrain_noise.frequency = 0.018
    terrain_noise.fractal_octaves = 4
    for i in range(PLANT_OFFSETS.size()):
        var offset: Vector2 = PLANT_OFFSETS[i]
        var world_x := player_ref.global_position.x + offset.x
        var world_z := player_ref.global_position.z + offset.y
        var ground_y := terrain_noise.get_noise_2d(world_x, world_z) * 3.2
        var plant := Node3D.new()
        plant.name = "LuminousAlienPlant_%02d" % i
        plant.position = Vector3(world_x, ground_y + 0.08, world_z)
        add_child(plant)
        _build_plant(plant, i)
        sway_nodes.append(plant)

func _build_plant(root: Node3D, index: int) -> void:
    var tint: Color = FLORA_COLORS[index % FLORA_COLORS.size()]
    var height := 1.15 + float((index * 7) % 6) * 0.22

    var stem := MeshInstance3D.new()
    var stem_mesh := CylinderMesh.new()
    stem_mesh.top_radius = 0.045
    stem_mesh.bottom_radius = 0.11
    stem_mesh.height = height
    stem.mesh = stem_mesh
    stem.position.y = height * 0.5
    var stem_mat := StandardMaterial3D.new()
    stem_mat.albedo_color = tint.darkened(0.42)
    stem_mat.emission_enabled = true
    stem_mat.emission = tint.darkened(0.55)
    stem_mat.roughness = 0.55
    stem.material_override = stem_mat
    root.add_child(stem)

    var petal_count := 3 + (index % 3)
    for petal_index in range(petal_count):
        var angle := TAU * float(petal_index) / float(petal_count) + float(index) * 0.31
        var petal := MeshInstance3D.new()
        var petal_mesh := SphereMesh.new()
        petal_mesh.radius = 0.23
        petal_mesh.height = 0.48
        petal.mesh = petal_mesh
        petal.position = Vector3(cos(angle) * 0.29, height * 0.78, sin(angle) * 0.29)
        petal.scale = Vector3(0.72, 1.15, 0.72)
        petal.look_at(root.global_position + Vector3(cos(angle), height, sin(angle)), Vector3.UP)
        var petal_mat := StandardMaterial3D.new()
        petal_mat.albedo_color = tint
        petal_mat.emission_enabled = true
        petal_mat.emission = tint * 0.72
        petal_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
        petal.material_override = petal_mat
        root.add_child(petal)

    var heart := MeshInstance3D.new()
    var heart_mesh := SphereMesh.new()
    heart_mesh.radius = 0.19
    heart_mesh.height = 0.38
    heart.mesh = heart_mesh
    heart.position.y = height * 0.88
    var heart_mat := StandardMaterial3D.new()
    heart_mat.albedo_color = Color(0.82, 1.0, 0.95)
    heart_mat.emission_enabled = true
    heart_mat.emission = tint
    heart_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    heart.material_override = heart_mat
    root.add_child(heart)

    if index % 3 == 0:
        var glow := OmniLight3D.new()
        glow.light_color = tint
        glow.light_energy = 0.8
        glow.omni_range = 4.5
        glow.position.y = height * 0.8
        root.add_child(glow)
        glow_lights.append(glow)

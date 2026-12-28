extends Node3D

var player_ref: Node3D
var floating_islands: Array[Node3D] = []
var island_base_heights: Array[float] = []
var crystal_trees: Array[Node3D] = []
var elapsed := 0.0

const TREE_OFFSETS := [
    Vector2(-37, -12), Vector2(-30, 18), Vector2(-16, -39),
    Vector2(17, -38), Vector2(35, -17), Vector2(38, 22),
    Vector2(16, 39), Vector2(-20, 37)
]

const ISLAND_OFFSETS := [
    Vector3(-30, 15, -28),
    Vector3(32, 21, 4),
    Vector3(-12, 18, 34)
]

const CRYSTAL_COLORS := [
    Color(0.18, 0.88, 1.0),
    Color(0.68, 0.42, 1.0),
    Color(0.35, 1.0, 0.68)
]

func setup(target: Node3D) -> void:
    player_ref = target
    _spawn_crystal_grove()
    _spawn_floating_islands()

func _process(delta: float) -> void:
    elapsed += delta
    for i in range(floating_islands.size()):
        var island := floating_islands[i]
        if is_instance_valid(island):
            island.position.y = island_base_heights[i] + sin(elapsed * 0.55 + float(i) * 2.1) * 0.55
            island.rotation.y += delta * (0.035 + float(i) * 0.012)
    for i in range(crystal_trees.size()):
        var tree := crystal_trees[i]
        if is_instance_valid(tree):
            tree.rotation.z = sin(elapsed * 0.35 + float(i)) * 0.018

func _get_terrain_height(x: float, z: float) -> float:
    var world := get_parent()
    var dimension := 0
    if world != null and "dimension_index" in world:
        dimension = int(world.dimension_index)
    var terrain_noise := FastNoiseLite.new()
    terrain_noise.seed = 73129 + dimension * 9187
    terrain_noise.frequency = 0.018
    terrain_noise.fractal_octaves = 4
    return terrain_noise.get_noise_2d(x, z) * 3.2

func _spawn_crystal_grove() -> void:
    if not is_instance_valid(player_ref):
        return
    for i in range(TREE_OFFSETS.size()):
        var offset: Vector2 = TREE_OFFSETS[i]
        var x := player_ref.global_position.x + offset.x
        var z := player_ref.global_position.z + offset.y
        var tree := Node3D.new()
        tree.name = "CrystalTree_%02d" % i
        tree.position = Vector3(x, _get_terrain_height(x, z), z)
        add_child(tree)
        _build_crystal_tree(tree, i)
        crystal_trees.append(tree)

func _build_crystal_tree(root: Node3D, index: int) -> void:
    var tint: Color = CRYSTAL_COLORS[index % CRYSTAL_COLORS.size()]
    var trunk_height := 3.8 + float(index % 3) * 0.65

    var trunk := MeshInstance3D.new()
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.16
    trunk_mesh.bottom_radius = 0.42
    trunk_mesh.height = trunk_height
    trunk.mesh = trunk_mesh
    trunk.position.y = trunk_height * 0.5
    var trunk_mat := StandardMaterial3D.new()
    trunk_mat.albedo_color = Color(0.035, 0.16, 0.19)
    trunk_mat.emission_enabled = true
    trunk_mat.emission = tint * 0.12
    trunk.material_override = trunk_mat
    root.add_child(trunk)

    for branch_index in range(3):
        var branch := MeshInstance3D.new()
        var branch_mesh := CylinderMesh.new()
        branch_mesh.top_radius = 0.035
        branch_mesh.bottom_radius = 0.12
        branch_mesh.height = 1.7
        branch.mesh = branch_mesh
        var angle := TAU * float(branch_index) / 3.0 + float(index) * 0.4
        branch.position = Vector3(cos(angle) * 0.58, trunk_height * (0.56 + float(branch_index) * 0.08), sin(angle) * 0.58)
        branch.rotation.z = cos(angle) * 0.65
        branch.rotation.x = sin(angle) * 0.65
        branch.material_override = trunk_mat
        root.add_child(branch)

    for crown_index in range(3):
        var crown := MeshInstance3D.new()
        var crystal := PrismMesh.new()
        crystal.size = Vector3(1.45, 2.15, 1.35)
        crown.mesh = crystal
        var angle := TAU * float(crown_index) / 3.0 + float(index) * 0.28
        crown.position = Vector3(cos(angle) * 0.52, trunk_height + 0.25 + float(crown_index % 2) * 0.35, sin(angle) * 0.52)
        crown.rotation = Vector3(0.12, angle, 0.16)
        var crystal_mat := StandardMaterial3D.new()
        crystal_mat.albedo_color = tint
        crystal_mat.emission_enabled = true
        crystal_mat.emission = tint * 0.58
        crystal_mat.metallic = 0.18
        crystal_mat.roughness = 0.28
        crown.material_override = crystal_mat
        root.add_child(crown)

    if index % 2 == 0:
        var glow := OmniLight3D.new()
        glow.light_color = tint
        glow.light_energy = 0.9
        glow.omni_range = 7.0
        glow.position.y = trunk_height
        root.add_child(glow)

func _spawn_floating_islands() -> void:
    if not is_instance_valid(player_ref):
        return
    for i in range(ISLAND_OFFSETS.size()):
        var island := Node3D.new()
        island.name = "FloatingNatureIsland_%02d" % i
        island.position = player_ref.global_position + ISLAND_OFFSETS[i]
        add_child(island)
        _build_floating_island(island, i)
        floating_islands.append(island)
        island_base_heights.append(island.position.y)

func _build_floating_island(root: Node3D, index: int) -> void:
    var base := MeshInstance3D.new()
    var rock := SphereMesh.new()
    rock.radius = 1.0
    rock.height = 1.4
    base.mesh = rock
    base.scale = Vector3(5.5, 1.25, 4.2)
    base.position.y = -0.5
    var rock_mat := StandardMaterial3D.new()
    rock_mat.albedo_color = Color(0.045, 0.14, 0.19)
    rock_mat.roughness = 0.92
    base.material_override = rock_mat
    root.add_child(base)

    var top := MeshInstance3D.new()
    var mound := SphereMesh.new()
    mound.radius = 1.0
    mound.height = 0.65
    top.mesh = mound
    top.scale = Vector3(4.9, 0.48, 3.8)
    top.position.y = 0.28
    var grass_mat := StandardMaterial3D.new()
    grass_mat.albedo_color = Color(0.06, 0.32, 0.25)
    grass_mat.emission_enabled = true
    grass_mat.emission = Color(0.015, 0.11, 0.08)
    top.material_override = grass_mat
    root.add_child(top)

    var crystal := MeshInstance3D.new()
    var crystal_mesh := PrismMesh.new()
    crystal_mesh.size = Vector3(1.5, 3.0, 1.4)
    crystal.mesh = crystal_mesh
    crystal.position = Vector3(0, 1.65, 0)
    crystal.rotation.y = float(index) * 0.8
    var crystal_mat := StandardMaterial3D.new()
    var tint: Color = CRYSTAL_COLORS[index % CRYSTAL_COLORS.size()]
    crystal_mat.albedo_color = tint
    crystal_mat.emission_enabled = true
    crystal_mat.emission = tint * 0.65
    crystal_mat.metallic = 0.22
    crystal_mat.roughness = 0.25
    crystal.material_override = crystal_mat
    root.add_child(crystal)

    for plant_index in range(4):
        var sprout := MeshInstance3D.new()
        var sprout_mesh := SphereMesh.new()
        sprout_mesh.radius = 0.42
        sprout_mesh.height = 0.85
        sprout.mesh = sprout_mesh
        var angle := TAU * float(plant_index) / 4.0
        sprout.position = Vector3(cos(angle) * 2.1, 0.68, sin(angle) * 1.55)
        sprout.scale = Vector3(0.8, 1.3, 0.8)
        var sprout_mat := StandardMaterial3D.new()
        sprout_mat.albedo_color = Color(0.15, 0.75, 0.48)
        sprout_mat.emission_enabled = true
        sprout_mat.emission = Color(0.025, 0.2, 0.1)
        sprout.material_override = sprout_mat
        root.add_child(sprout)

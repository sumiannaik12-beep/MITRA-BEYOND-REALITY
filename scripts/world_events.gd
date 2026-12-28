extends Node3D

var elapsed := 0.0
var player_ref: Node3D
var island_roots: Array[Node3D] = []
var landmark_roots: Array[Node3D] = []

func setup(target: Node3D) -> void:
    player_ref = target
    _build_scene()

func _process(delta: float) -> void:
    elapsed += delta
    for i in range(island_roots.size()):
        var island := island_roots[i]
        if is_instance_valid(island):
            island.position.y += sin(elapsed * 0.55 + float(i) * 1.7) * delta * 0.32
            island.rotate_y(delta * (0.035 + float(i) * 0.012))
    for i in range(landmark_roots.size()):
        var landmark := landmark_roots[i]
        if is_instance_valid(landmark):
            landmark.rotate_y(delta * (0.12 + float(i) * 0.04))

func _build_scene() -> void:
    var offsets := [
        Vector3(-34, 17, 34),
        Vector3(42, 23, 68),
        Vector3(-52, 20, 92)
    ]
    for i in range(offsets.size()):
        var island := Node3D.new()
        island.name = "FloatingIsland_%02d" % (i + 1)
        island.position = player_ref.global_position + offsets[i]
        add_child(island)
        _make_island_mesh(island, i)
        island_roots.append(island)

    var tower_offsets := [Vector3(0, 0, 82), Vector3(58, 0, 18)]
    for i in range(tower_offsets.size()):
        var landmark := Node3D.new()
        landmark.name = "SkyAnchor_%02d" % (i + 1)
        landmark.position = player_ref.global_position + tower_offsets[i]
        add_child(landmark)
        _make_sky_anchor(landmark)
        landmark_roots.append(landmark)

func _make_island_mesh(root: Node3D, variant: int) -> void:
    var top := MeshInstance3D.new()
    var top_mesh := SphereMesh.new()
    top_mesh.radius = 5.0 + float(variant)
    top_mesh.height = 2.8
    top.mesh = top_mesh
    top.scale = Vector3(1.45, 0.42, 1.2)
    top.position.y = 0.0
    top.material_override = _material(Color(0.08, 0.28, 0.34), Color(0.02, 0.22, 0.3))
    root.add_child(top)

    var crystal := MeshInstance3D.new()
    var crystal_mesh := PrismMesh.new()
    crystal_mesh.size = Vector3(2.0, 4.8, 2.0)
    crystal.mesh = crystal_mesh
    crystal.position = Vector3(0, 2.6, 0)
    crystal.rotation_degrees = Vector3(0, float(variant) * 37.0, 0)
    crystal.material_override = _material(Color(0.12, 0.62, 0.78), Color(0.04, 0.38, 0.8))
    root.add_child(crystal)

    for j in range(3):
        var shard := MeshInstance3D.new()
        var shard_mesh := SphereMesh.new()
        shard_mesh.radius = 1.2
        shard_mesh.height = 2.8
        shard.mesh = shard_mesh
        shard.scale = Vector3(0.55, 1.2, 0.55)
        shard.position = Vector3(cos(float(j) * TAU / 3.0) * 4.0, -2.0, sin(float(j) * TAU / 3.0) * 4.0)
        shard.material_override = _material(Color(0.035, 0.12, 0.22), Color(0.01, 0.08, 0.16))
        root.add_child(shard)

func _make_sky_anchor(root: Node3D) -> void:
    var pillar := MeshInstance3D.new()
    var pillar_mesh := CylinderMesh.new()
    pillar_mesh.top_radius = 0.55
    pillar_mesh.bottom_radius = 1.1
    pillar_mesh.height = 9.0
    pillar.mesh = pillar_mesh
    pillar.position.y = 4.5
    pillar.material_override = _material(Color(0.12, 0.2, 0.34), Color(0.02, 0.16, 0.32))
    root.add_child(pillar)

    var ring := MeshInstance3D.new()
    var ring_mesh := TorusMesh.new()
    ring_mesh.inner_radius = 2.2
    ring_mesh.outer_radius = 2.55
    ring.mesh = ring_mesh
    ring.position.y = 5.0
    ring.rotation_degrees.x = 90.0
    ring.material_override = _material(Color(0.1, 0.72, 1.0), Color(0.04, 0.55, 1.0))
    root.add_child(ring)

func _material(base: Color, glow: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = base
    mat.emission_enabled = true
    mat.emission = glow
    mat.roughness = 0.42
    return mat

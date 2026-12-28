extends Node3D

var player_ref: Node3D
var sites: Array[Node3D] = []
var discovered: Array[bool] = [false, false, false]
var elapsed := 0.0
var vault_room: Node3D
var inside_vault := false
var vault_site: Node3D
var vault_entry_cooldown := 0.0

const OFFSETS := [
    Vector3(-24, 0, 42),
    Vector3(30, 0, 88),
    Vector3(-8, 0, 138)
]
const SITE_NAMES := [
    "THE FIRST ARCHIVE",
    "THE LOST TEMPLE",
    "THE SEALED UNDERWORLD"
]
const MESSAGES := [
    "ANCIENT ARCHIVE FOUND — A CIVILIZATION ONCE LIVED HERE.",
    "LOST TEMPLE DISCOVERED — ITS STARS ALIGN WITH THIS DIMENSION.",
    "UNDERGROUND VAULT REVEALED — THE OLD WORLD IS STILL BENEATH YOU."
]

func setup(target: Node3D) -> void:
    player_ref = target
    _spawn_sites()
    _build_underground_vault()

func _process(delta: float) -> void:
    elapsed += delta
    vault_entry_cooldown = maxf(0.0, vault_entry_cooldown - delta)
    _check_vault_transition()
    for i in range(sites.size()):
        var site := sites[i]
        if not is_instance_valid(site):
            continue
        var ring := site.get_node_or_null("OrbitRing")
        if ring != null:
            ring.rotate_y(delta * (0.22 + float(i) * 0.06))
        var core := site.get_node_or_null("Core")
        if core != null:
            core.rotation.y = sin(elapsed * 0.45 + float(i)) * 0.18
        if not discovered[i] and is_instance_valid(player_ref):
            if player_ref.global_position.distance_to(site.global_position) < 8.0:
                discovered[i] = true
                _reveal_site(site, i)

func _terrain_height(x: float, z: float) -> float:
    var world := get_parent()
    var dimension := 0
    if world != null and "dimension_index" in world:
        dimension = int(world.dimension_index)
    var terrain := FastNoiseLite.new()
    terrain.seed = 73129 + dimension * 9187
    terrain.frequency = 0.018
    terrain.fractal_octaves = 4
    return terrain.get_noise_2d(x, z) * 3.2

func _spawn_sites() -> void:
    if not is_instance_valid(player_ref):
        return
    for i in range(OFFSETS.size()):
        var site := Node3D.new()
        site.name = "CivilizationSite_%02d" % (i + 1)
        var world_pos: Vector3 = player_ref.global_position + OFFSETS[i]
        site.position = Vector3(world_pos.x, _terrain_height(world_pos.x, world_pos.z), world_pos.z)
        add_child(site)
        sites.append(site)
        match i:
            0: _build_archive(site)
            1: _build_temple(site)
            2: _build_vault(site)

func _build_archive(root: Node3D) -> void:
    _pillar(root, Vector3(-3, 2.0, 0), Vector3(0.7, 4.0, 0.7), 0)
    _pillar(root, Vector3(3, 2.0, 0), Vector3(0.7, 4.0, 0.7), 0)
    _pillar(root, Vector3(0, 3.7, 0), Vector3(6.6, 0.55, 0.7), 1)
    _core(root, Vector3(0, 1.4, -1.2), 0)

func _build_temple(root: Node3D) -> void:
    var base := MeshInstance3D.new()
    var disk := CylinderMesh.new()
    disk.top_radius = 6.0
    disk.bottom_radius = 6.6
    disk.height = 0.8
    base.mesh = disk
    base.position.y = 0.4
    base.material_override = _mat(Color(0.055, 0.12, 0.2), Color(0.015, 0.12, 0.28))
    root.add_child(base)
    for i in range(6):
        var angle := TAU * float(i) / 6.0
        _pillar(root, Vector3(cos(angle) * 4.2, 2.2, sin(angle) * 4.2), Vector3(0.85, 4.4, 0.85), i % 2)
    _core(root, Vector3(0, 2.0, 0), 1)
    var ring := MeshInstance3D.new()
    ring.name = "OrbitRing"
    var ring_mesh := TorusMesh.new()
    ring_mesh.inner_radius = 2.8
    ring_mesh.outer_radius = 3.05
    ring.mesh = ring_mesh
    ring.position.y = 4.2
    ring.rotation_degrees.x = 72
    ring.material_override = _mat(Color(0.1, 0.7, 1.0), Color(0.03, 0.42, 1.0))
    root.add_child(ring)

func _build_vault(root: Node3D) -> void:
    var hatch := MeshInstance3D.new()
    var hatch_mesh := CylinderMesh.new()
    hatch_mesh.top_radius = 4.3
    hatch_mesh.bottom_radius = 4.3
    hatch_mesh.height = 0.35
    hatch.mesh = hatch_mesh
    hatch.position.y = 0.18
    hatch.material_override = _mat(Color(0.035, 0.09, 0.15), Color(0.01, 0.12, 0.25))
    root.add_child(hatch)
    for i in range(8):
        var angle := TAU * float(i) / 8.0
        _pillar(root, Vector3(cos(angle) * 3.7, 0.55, sin(angle) * 3.7), Vector3(0.28, 1.1, 0.28), 1)
    var seal := MeshInstance3D.new()
    seal.name = "VaultSeal"
    var seal_mesh := TorusMesh.new()
    seal_mesh.inner_radius = 1.45
    seal_mesh.outer_radius = 1.72
    seal.mesh = seal_mesh
    seal.position.y = 0.55
    seal.rotation_degrees.x = 90
    seal.material_override = _mat(Color(0.08, 0.55, 0.8), Color(0.02, 0.35, 0.9))
    root.add_child(seal)
    _core(root, Vector3(0, 1.0, 0), 2)

func _reveal_site(site: Node3D, index: int) -> void:
    var core := site.get_node_or_null("Core")
    if core != null:
        core.scale = Vector3.ONE * 1.45
    var light := site.get_node_or_null("DiscoveryGlow")
    if light != null:
        light.light_energy = 3.0
        light.omni_range = 18.0
    if is_instance_valid(player_ref) and player_ref.has_method("set_mission_text"):
        player_ref.set_mission_text(MESSAGES[index])

func _pillar(root: Node3D, pos: Vector3, dimensions: Vector3, variant: int) -> void:
    var piece := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    piece.mesh = mesh
    piece.position = pos
    piece.rotation.y = float(variant) * 0.18
    piece.material_override = _mat(Color(0.07, 0.16, 0.24), Color(0.015, 0.18, 0.36))
    root.add_child(piece)

func _core(root: Node3D, pos: Vector3, variant: int) -> void:
    var core := MeshInstance3D.new()
    core.name = "Core"
    var mesh := PrismMesh.new()
    mesh.size = Vector3(1.8 + float(variant) * 0.3, 2.6 + float(variant) * 0.4, 1.8)
    core.mesh = mesh
    core.position = pos
    core.material_override = _mat(Color(0.12, 0.72, 1.0), Color(0.04, 0.55, 1.0))
    root.add_child(core)
    var glow := OmniLight3D.new()
    glow.name = "DiscoveryGlow"
    glow.position = pos
    glow.light_color = Color(0.08, 0.58, 1.0)
    glow.light_energy = 1.2
    glow.omni_range = 10.0
    root.add_child(glow)

func _mat(base: Color, emission: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = base
    material.emission_enabled = true
    material.emission = emission
    material.metallic = 0.28
    material.roughness = 0.36
    return material


func _build_underground_vault() -> void:
    if sites.size() < 3:
        return
    vault_site = sites[2]
    vault_room = Node3D.new()
    vault_room.name = "UndergroundVaultInterior"
    vault_room.position = Vector3(vault_site.position.x, -25.0, vault_site.position.z)
    add_child(vault_room)

    var floor_piece := MeshInstance3D.new()
    var floor_mesh := BoxMesh.new()
    floor_mesh.size = Vector3(34, 1.0, 34)
    floor_piece.mesh = floor_mesh
    floor_piece.position.y = -0.5
    floor_piece.material_override = _mat(Color(0.025, 0.055, 0.095), Color(0.008, 0.06, 0.14))
    vault_room.add_child(floor_piece)
    _add_cave_collision(vault_room, Vector3(0, -0.5, 0), Vector3(34, 1.0, 34))

    for i in range(4):
        var wall := MeshInstance3D.new()
        var wall_mesh := BoxMesh.new()
        wall_mesh.size = Vector3(34, 12, 1.0) if i < 2 else Vector3(1.0, 12, 34)
        wall.mesh = wall_mesh
        match i:
            0: wall.position = Vector3(0, 5.5, -17)
            1: wall.position = Vector3(0, 5.5, 17)
            2: wall.position = Vector3(-17, 5.5, 0)
            3: wall.position = Vector3(17, 5.5, 0)
        wall.material_override = _mat(Color(0.035, 0.09, 0.15), Color(0.01, 0.08, 0.18))
        vault_room.add_child(wall)
        _add_cave_collision(vault_room, wall.position, wall_mesh.size)

    var roof := MeshInstance3D.new()
    var roof_mesh := BoxMesh.new()
    roof_mesh.size = Vector3(34, 1.0, 34)
    roof.mesh = roof_mesh
    roof.position.y = 11.5
    roof.material_override = _mat(Color(0.025, 0.06, 0.11), Color(0.005, 0.035, 0.08))
    vault_room.add_child(roof)

    for i in range(8):
        var angle := TAU * float(i) / 8.0
        var crystal := MeshInstance3D.new()
        var crystal_mesh := PrismMesh.new()
        crystal_mesh.size = Vector3(1.4, 4.5 + float(i % 3), 1.4)
        crystal.mesh = crystal_mesh
        crystal.position = Vector3(cos(angle) * 10.5, 1.8, sin(angle) * 10.5)
        crystal.rotation = Vector3(0.12, angle, 0.08)
        crystal.material_override = _mat(Color(0.08, 0.48, 0.72), Color(0.025, 0.42, 0.85))
        vault_room.add_child(crystal)
        var glow := OmniLight3D.new()
        glow.position = crystal.position
        glow.light_color = Color(0.08, 0.55, 1.0)
        glow.light_energy = 1.1
        glow.omni_range = 8.0
        vault_room.add_child(glow)

    var central := MeshInstance3D.new()
    var central_mesh := PrismMesh.new()
    central_mesh.size = Vector3(2.8, 5.5, 2.8)
    central.mesh = central_mesh
    central.name = "VaultHeart"
    central.position.y = 2.8
    central.material_override = _mat(Color(0.12, 0.72, 1.0), Color(0.05, 0.6, 1.0))
    vault_room.add_child(central)

    var exit_ring := MeshInstance3D.new()
    var exit_mesh := TorusMesh.new()
    exit_mesh.inner_radius = 1.35
    exit_mesh.outer_radius = 1.65
    exit_ring.mesh = exit_mesh
    exit_ring.name = "VaultExit"
    exit_ring.position = Vector3(0, 2.0, 12.5)
    exit_ring.rotation_degrees.x = 90
    exit_ring.material_override = _mat(Color(0.12, 0.72, 1.0), Color(0.04, 0.5, 1.0))
    vault_room.add_child(exit_ring)

func _add_cave_collision(parent: Node3D, pos: Vector3, dimensions: Vector3) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    shape_node.shape = shape
    body.add_child(shape_node)
    parent.add_child(body)

func _check_vault_transition() -> void:
    if not is_instance_valid(player_ref) or vault_entry_cooldown > 0.0:
        return
    var touch_pressed := false
    if "touch_interact" in player_ref:
        touch_pressed = bool(player_ref.touch_interact)
    var pressed := touch_pressed or Input.is_key_pressed(KEY_E)
    if not pressed:
        return
    if not inside_vault and player_ref.global_position.distance_to(vault_site.global_position) < 7.0:
        inside_vault = true
        vault_entry_cooldown = 1.0
        player_ref.global_position = vault_room.global_position + Vector3(0, 1.2, 8)
        if player_ref.has_method("set_mission_text"):
            player_ref.set_mission_text("UNDERWORLD ENTERED — EXPLORE THE ANCIENT VAULT")
        if "touch_interact" in player_ref:
            player_ref.touch_interact = false
    elif inside_vault:
        var exit_pos := vault_room.to_global(Vector3(0, 2.0, 12.5))
        if player_ref.global_position.distance_to(exit_pos) < 5.0:
            inside_vault = false
            vault_entry_cooldown = 1.0
            player_ref.global_position = vault_site.global_position + Vector3(0, 1.5, 8)
            if player_ref.has_method("set_mission_text"):
                player_ref.set_mission_text("SURFACE REACHED — THE VAULT REMAINS BEHIND YOU")
            if "touch_interact" in player_ref:
                player_ref.touch_interact = false

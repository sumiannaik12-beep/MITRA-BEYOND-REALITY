extends Node3D

var player_ref: Node3D
var elapsed := 0.0
var creatures: Array[Node3D] = []
var home_positions: Array[Vector3] = []
var discovered: Array[bool] = []

func setup(target: Node3D) -> void:
    player_ref = target
    _spawn_ecosystem()

func _process(delta: float) -> void:
    elapsed += delta
    if not is_instance_valid(player_ref):
        return
    for i in range(creatures.size()):
        var creature := creatures[i]
        if not is_instance_valid(creature):
            continue
        var home := home_positions[i]
        var phase := elapsed * (0.32 + float(i) * 0.035) + float(i) * 1.9
        var radius := 2.0 if i % 2 == 0 else 3.4
        var hover := 1.0 if i % 2 == 0 else 3.2
        var desired := home + Vector3(cos(phase) * radius, hover + sin(phase * 1.7) * 0.45, sin(phase) * radius)
        creature.global_position = creature.global_position.lerp(desired, minf(delta * 1.4, 1.0))
        creature.rotate_y(delta * (0.22 if i % 2 == 0 else -0.18))
        if creature.global_position.distance_to(player_ref.global_position) < 7.0:
            creature.scale = creature.scale.lerp(Vector3.ONE * 1.12, minf(delta * 2.0, 1.0))
        else:
            creature.scale = creature.scale.lerp(Vector3.ONE, minf(delta * 1.2, 1.0))

func _spawn_ecosystem() -> void:
    var offsets := [
        Vector3(-12, 0, -8),
        Vector3(13, 0, -3),
        Vector3(-18, 0, 16),
        Vector3(20, 0, 19),
        Vector3(-7, 0, 27),
        Vector3(8, 0, -24)
    ]
    for i in range(offsets.size()):
        var creature := Node3D.new()
        creature.name = "LumenWildlife_%02d" % (i + 1)
        var flying := i % 2 == 1
        var height := 2.0 if flying else 0.0
        creature.global_position = player_ref.global_position + offsets[i] + Vector3.UP * height
        add_child(creature)
        _build_creature(creature, i, flying)
        creatures.append(creature)
        home_positions.append(creature.global_position)
        discovered.append(false)

func _build_creature(root: Node3D, variant: int, flying: bool) -> void:
    var palette := [
        Color(0.12, 0.95, 0.72),
        Color(0.35, 0.62, 1.0),
        Color(0.82, 0.48, 1.0),
        Color(1.0, 0.72, 0.28),
        Color(0.28, 0.92, 1.0),
        Color(0.72, 1.0, 0.42)
    ]
    var glow: Color = palette[variant]
    var body := MeshInstance3D.new()
    var body_mesh := SphereMesh.new()
    body_mesh.radius = 0.58 if flying else 0.72
    body_mesh.height = 1.15 if flying else 1.35
    body.mesh = body_mesh
    body.scale = Vector3(1.0, 0.82, 1.25) if not flying else Vector3.ONE
    body.material_override = _make_material(glow)
    root.add_child(body)

    var eye := MeshInstance3D.new()
    var eye_mesh := SphereMesh.new()
    eye_mesh.radius = 0.14
    eye_mesh.height = 0.28
    eye.mesh = eye_mesh
    eye.position = Vector3(0, 0.12, -0.48)
    eye.material_override = _make_material(Color(0.8, 1.0, 1.0))
    root.add_child(eye)

    var halo := MeshInstance3D.new()
    var halo_mesh := TorusMesh.new()
    halo_mesh.inner_radius = 0.82
    halo_mesh.outer_radius = 0.94
    halo.mesh = halo_mesh
    halo.rotation_degrees.x = 90.0
    halo.material_override = _make_material(glow)
    root.add_child(halo)

    if flying:
        halo.position.y = -0.55
    var light := OmniLight3D.new()
    light.light_color = glow
    light.light_energy = 0.65
    light.omni_range = 4.5
    root.add_child(light)

func _make_material(glow: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = glow.darkened(0.18)
    material.emission_enabled = true
    material.emission = glow
    material.roughness = 0.38
    return material


func try_interact(target: Node3D) -> bool:
    if not is_instance_valid(target):
        return false
    var nearest_index := -1
    var nearest_distance := 4.5
    for i in range(creatures.size()):
        if discovered[i] or not is_instance_valid(creatures[i]):
            continue
        var distance := target.global_position.distance_to(creatures[i].global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_index = i
    if nearest_index == -1:
        return false
    discovered[nearest_index] = true
    var creature := creatures[nearest_index]
    creature.scale = Vector3.ONE * 1.35
    var light := creature.get_node_or_null("OmniLight3D") as OmniLight3D
    if is_instance_valid(light):
        light.light_energy = 2.0
        light.omni_range = 8.0
    if target.has_method("set_mission_text"):
        target.set_mission_text("LIFEFORM LINK ESTABLISHED — CREATURE %02d" % (nearest_index + 1))
    return true

extends Node3D

var player_ref: CharacterBody3D
var discoveries: Array[Node3D] = []
var found: Array[bool] = [false, false, false]
var scan_cooldown := 0.0

const TITLES := [
    "ANCIENT MEMORY FRAGMENT",
    "THE SILENT OBSERVATORY",
    "LOST STAR MAP"
]
const CLUES := [
    "MEMORY FRAGMENT RECOVERED — THIS WORLD REMEMBERS YOU.",
    "OBSERVATORY DISCOVERED — THE SKY IS HIDING A PATH.",
    "STAR MAP RECOVERED — A NEW ROUTE HAS BEEN REVEALED."
]

func setup(target: CharacterBody3D) -> void:
    player_ref = target
    _build_discoveries()

func _process(delta: float) -> void:
    scan_cooldown = maxf(0.0, scan_cooldown - delta)
    for i in range(discoveries.size()):
        var site := discoveries[i]
        if found[i] or not is_instance_valid(site):
            continue
        site.rotate_y(delta * 0.16)
        if player_ref.global_position.distance_to(site.global_position) < 5.0 and scan_cooldown <= 0.0:
            found[i] = true
            scan_cooldown = 2.0
            _announce(i)

func _build_discoveries() -> void:
    var offsets := [
        Vector3(27, 0, 28),
        Vector3(-31, 0, 62),
        Vector3(22, 0, 104)
    ]
    for i in range(offsets.size()):
        var site := Node3D.new()
        site.name = "Discovery_%02d" % (i + 1)
        site.position = player_ref.global_position + offsets[i]
        add_child(site)
        _build_site(site, i)
        discoveries.append(site)

func _build_site(root: Node3D, variant: int) -> void:
    var base := MeshInstance3D.new()
    var base_mesh := CylinderMesh.new()
    base_mesh.top_radius = 3.0
    base_mesh.bottom_radius = 3.8
    base_mesh.height = 0.8
    base.mesh = base_mesh
    base.position.y = 0.4
    base.material_override = _mat(Color(0.07, 0.12, 0.2), Color(0.02, 0.12, 0.28))
    root.add_child(base)

    var pillar := MeshInstance3D.new()
    var pillar_mesh := BoxMesh.new()
    pillar_mesh.size = Vector3(1.0, 4.2, 1.0)
    pillar.mesh = pillar_mesh
    pillar.position.y = 2.8
    pillar.rotation_degrees.y = float(variant) * 24.0
    pillar.material_override = _mat(Color(0.12, 0.28, 0.42), Color(0.02, 0.28, 0.62))
    root.add_child(pillar)

    var relic := MeshInstance3D.new()
    var relic_mesh := PrismMesh.new()
    relic_mesh.size = Vector3(1.5, 2.3, 1.5)
    relic.name = "Relic"
    relic.mesh = relic_mesh
    relic.position.y = 5.2
    relic.rotation_degrees = Vector3(0, 45, 0)
    relic.material_override = _mat(Color(0.18, 0.85, 1.0), Color(0.04, 0.72, 1.0))
    root.add_child(relic)

    var glow := OmniLight3D.new()
    glow.position.y = 3.0
    glow.light_color = Color(0.08, 0.65, 1.0)
    glow.light_energy = 1.5
    glow.omni_range = 9.0
    root.add_child(glow)

func _announce(index: int) -> void:
    if is_instance_valid(player_ref):
        player_ref.set_mission_text(CLUES[index])
    var relic := discoveries[index].get_node_or_null("Relic")
    if relic != null:
        relic.visible = false

func _mat(base: Color, glow: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = base
    material.emission_enabled = true
    material.emission = glow
    material.roughness = 0.38
    return material

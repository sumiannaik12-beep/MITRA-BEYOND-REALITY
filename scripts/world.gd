extends Node3D

const CHUNK_SIZE := 48.0
const CHUNK_RES := 24
const VIEW_RADIUS := 2
const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const GUARDIAN_SCRIPT = preload("res://scripts/guardian_drone.gd")
const STORY_SCRIPT = preload("res://scripts/story_director.gd")
const WORLD_EVENTS_SCRIPT = preload("res://scripts/world_events.gd")
const DISCOVERY_SCRIPT = preload("res://scripts/discoveries.gd")
const CLIMATE_SCRIPT = preload("res://scripts/climate_director.gd")
const WILDLIFE_SCRIPT = preload("res://scripts/alien_wildlife.gd")
const FLORA_SCRIPT = preload("res://scripts/alien_flora.gd")
const NATURE_SCRIPT = preload("res://scripts/alien_nature.gd")
const CIVILIZATION_SCRIPT = preload("res://scripts/ancient_civilization.gd")

var noise := FastNoiseLite.new()
var chunks: Dictionary = {}
var player: CharacterBody3D
var chunk_root: Node3D
var portal: Node3D
var dimension_index := 0
var beacon: Node3D
var guardian: Node3D
var story_director: CanvasLayer
var world_events: Node3D
var discoveries: Node3D
var climate_director: Node3D
var wildlife: Node3D
var alien_flora: Node3D
var alien_nature: Node3D
var ancient_civilization: Node3D
var world_environment: WorldEnvironment
var sun_light: DirectionalLight3D

func _ready() -> void:
    noise.seed = 73129
    noise.frequency = 0.018
    noise.fractal_octaves = 4
    chunk_root = Node3D.new()
    chunk_root.name = "ProceduralWorld"
    add_child(chunk_root)
    _make_lighting()
    story_director = CanvasLayer.new()
    story_director.set_script(STORY_SCRIPT)
    story_director.name = "StoryDirector"
    add_child(story_director)
    _make_first_portal()
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.name = "Player"
    add_child(player)
    player.position = Vector3(0, 8, 8)
    _refresh_chunks()
    _make_signal_beacon()
    _spawn_guardian()
    _spawn_world_events()
    _spawn_discoveries()
    _spawn_climate()
    _spawn_wildlife()
    _spawn_alien_flora()
    _spawn_alien_nature()
    _spawn_ancient_civilization()
    story_director.call_deferred("play_intro")

func _process(delta: float) -> void:
    _refresh_chunks()
    if is_instance_valid(portal):
        portal.rotate_y(delta * 0.18)
    if is_instance_valid(beacon):
        beacon.rotate_y(delta * 0.55)

func _make_lighting() -> void:
    sun_light = DirectionalLight3D.new()
    var sun := sun_light
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    add_child(sun)
    world_environment = WorldEnvironment.new()
    var world_env := world_environment
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.015, 0.035, 0.12)
    sky_mat.sky_horizon_color = Color(0.12, 0.22, 0.38)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

func _make_first_portal() -> void:
    portal = Node3D.new()
    portal.name = "FirstDimensionalGate"
    portal.add_to_group("dimensional_portal")
    portal.position = Vector3(0, 3.2, -15)
    add_child(portal)
    var ring_mesh := TorusMesh.new()
    ring_mesh.inner_radius = 1.65
    ring_mesh.outer_radius = 2.05
    var ring := MeshInstance3D.new()
    ring.mesh = ring_mesh
    ring.rotation_degrees.x = 90
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color(0.05, 0.55, 1.0)
    glow.emission_enabled = true
    glow.emission = Color(0.02, 0.45, 1.0)
    glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    ring.material_override = glow
    portal.add_child(ring)
    var core := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.62
    sphere.height = 3.24
    core.mesh = sphere
    var core_mat := StandardMaterial3D.new()
    core_mat.albedo_color = Color(0.025, 0.08, 0.22, 0.72)
    core_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    core_mat.emission_enabled = true
    core_mat.emission = Color(0.01, 0.08, 0.22)
    core.material_override = core_mat
    portal.add_child(core)
    var light := OmniLight3D.new()
    light.light_color = Color(0.05, 0.45, 1.0)
    light.light_energy = 3.0
    light.omni_range = 13.0
    portal.add_child(light)

func _refresh_chunks() -> void:
    if player == null:
        return
    var center := Vector2i(
        floori(player.global_position.x / CHUNK_SIZE),
        floori(player.global_position.z / CHUNK_SIZE)
    )
    for x in range(center.x - VIEW_RADIUS, center.x + VIEW_RADIUS + 1):
        for z in range(center.y - VIEW_RADIUS, center.y + VIEW_RADIUS + 1):
            var key := Vector2i(x, z)
            if not chunks.has(key):
                chunks[key] = _create_chunk(key)
    for key in chunks.keys():
        if abs(key.x - center.x) > VIEW_RADIUS + 1 or abs(key.y - center.y) > VIEW_RADIUS + 1:
            chunks[key].queue_free()
            chunks.erase(key)

func _create_chunk(coord: Vector2i) -> Node3D:
    var root := Node3D.new()
    root.position = Vector3(coord.x * CHUNK_SIZE, 0, coord.y * CHUNK_SIZE)
    chunk_root.add_child(root)
    var mesh_instance := MeshInstance3D.new()
    var arrays := []
    arrays.resize(Mesh.ARRAY_MAX)
    var vertices := PackedVector3Array()
    var indices := PackedInt32Array()
    for z in range(CHUNK_RES + 1):
        for x in range(CHUNK_RES + 1):
            var wx := root.position.x + float(x) / CHUNK_RES * CHUNK_SIZE
            var wz := root.position.z + float(z) / CHUNK_RES * CHUNK_SIZE
            var h := noise.get_noise_2d(wx, wz) * 3.2
            vertices.append(Vector3(float(x) / CHUNK_RES * CHUNK_SIZE, h, float(z) / CHUNK_RES * CHUNK_SIZE))
    for z in range(CHUNK_RES):
        for x in range(CHUNK_RES):
            var a := z * (CHUNK_RES + 1) + x
            var b := a + 1
            var c := a + CHUNK_RES + 1
            var d := c + 1
            indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
    arrays[Mesh.ARRAY_VERTEX] = vertices
    arrays[Mesh.ARRAY_INDEX] = indices
    var mesh := ArrayMesh.new()
    mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
    mesh_instance.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.035, 0.13, 0.18)
    mat.roughness = 0.82
    mesh_instance.material_override = mat
    root.add_child(mesh_instance)
    var body := StaticBody3D.new()
    var collision := CollisionShape3D.new()
    var shape := ConcavePolygonShape3D.new()
    shape.set_faces(mesh.get_faces())
    collision.shape = shape
    body.add_child(collision)
    root.add_child(body)
    return root


func enter_dimension(player_ref: CharacterBody3D) -> void:
    dimension_index += 1
    noise.seed = 73129 + dimension_index * 9187
    _rebuild_dimension_world(Vector3(0, 9, 160.0 * dimension_index))
    if is_instance_valid(story_director):
        story_director.dimension_changed(dimension_index)


func _rebuild_dimension_world(spawn_position: Vector3) -> void:
    for key in chunks.keys():
        chunks[key].queue_free()
    chunks.clear()
    player.global_position = spawn_position
    if is_instance_valid(portal):
        portal.queue_free()
    portal = null
    _make_first_portal()
    portal.position = Vector3(0, 3.2, player.global_position.z - 23.0)
    _refresh_chunks()
    _make_signal_beacon()
    _spawn_guardian()
    _spawn_world_events()
    _spawn_discoveries()
    _spawn_climate()
    _spawn_wildlife()
    _spawn_alien_flora()
    _spawn_alien_nature()
    _spawn_ancient_civilization()


func save_game() -> void:
    if not is_instance_valid(player):
        return
    var save_data := {
        "version": 1,
        "dimension_index": dimension_index,
        "player_position": [player.global_position.x, player.global_position.y, player.global_position.z]
    }
    var file := FileAccess.open("user://mitra_save.json", FileAccess.WRITE)
    if file == null:
        player.set_mission_text("SAVE FAILED — STORAGE UNAVAILABLE")
        return
    file.store_string(JSON.stringify(save_data))
    file.close()
    player.set_mission_text("GAME SAVED — YOUR JOURNEY IS SAFE")


func load_game() -> void:
    if not is_instance_valid(player) or not FileAccess.file_exists("user://mitra_save.json"):
        if is_instance_valid(player):
            player.set_mission_text("NO SAVE FOUND — SAVE YOUR JOURNEY FIRST")
        return
    var file := FileAccess.open("user://mitra_save.json", FileAccess.READ)
    if file == null:
        player.set_mission_text("LOAD FAILED — SAVE COULD NOT BE OPENED")
        return
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("dimension_index") or not parsed.has("player_position"):
        player.set_mission_text("LOAD FAILED — SAVE FILE IS INVALID")
        return
    var saved_position = parsed["player_position"]
    if typeof(saved_position) != TYPE_ARRAY or saved_position.size() != 3:
        player.set_mission_text("LOAD FAILED — POSITION DATA IS INVALID")
        return
    dimension_index = maxi(0, int(parsed["dimension_index"]))
    noise.seed = 73129 + dimension_index * 9187
    var destination := Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
    _rebuild_dimension_world(destination)
    player.set_mission_text("SAVE LOADED — WELCOME BACK TO DIMENSION %02d" % dimension_index)


func _spawn_guardian() -> void:
    if is_instance_valid(guardian):
        guardian.queue_free()
    guardian = Node3D.new()
    guardian.set_script(GUARDIAN_SCRIPT)
    add_child(guardian)
    guardian.global_position = player.global_position + Vector3(5, 3, 5)
    guardian.set_target(player)


func _make_signal_beacon() -> void:
    if is_instance_valid(beacon):
        beacon.queue_free()
    beacon = Node3D.new()
    beacon.name = "SignalBeacon"
    beacon.position = Vector3(18, 2.8, player.global_position.z + 58.0)
    add_child(beacon)
    var orb := MeshInstance3D.new()
    var orb_mesh := SphereMesh.new()
    orb_mesh.radius = 0.85
    orb_mesh.height = 1.7
    orb.mesh = orb_mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.2, 1.0, 0.72)
    mat.emission_enabled = true
    mat.emission = Color(0.05, 0.9, 0.55)
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    orb.material_override = mat
    beacon.add_child(orb)
    var beacon_light := OmniLight3D.new()
    beacon_light.light_color = Color(0.1, 1.0, 0.65)
    beacon_light.light_energy = 2.2
    beacon_light.omni_range = 10.0
    beacon.add_child(beacon_light)


func collect_signal_beacon() -> void:
    if is_instance_valid(beacon):
        beacon.queue_free()
    beacon = null
    if player.has_method("set_mission_text"):
        player.set_mission_text("MISSION COMPLETE — SIGNAL RECOVERED")
    if is_instance_valid(story_director):
        story_director.beacon_recovered()


func _spawn_world_events() -> void:
    if is_instance_valid(world_events):
        world_events.queue_free()
    world_events = Node3D.new()
    world_events.set_script(WORLD_EVENTS_SCRIPT)
    world_events.name = "LivingWorldEvents"
    add_child(world_events)
    world_events.setup(player)


func _spawn_discoveries() -> void:
    if is_instance_valid(discoveries):
        discoveries.queue_free()
    discoveries = Node3D.new()
    discoveries.set_script(DISCOVERY_SCRIPT)
    discoveries.name = "AncientDiscoveries"
    add_child(discoveries)
    discoveries.setup(player)


func _spawn_climate() -> void:
    if is_instance_valid(climate_director):
        climate_director.queue_free()
    climate_director = Node3D.new()
    climate_director.set_script(CLIMATE_SCRIPT)
    climate_director.name = "ClimateDirector"
    add_child(climate_director)
    climate_director.setup(player, world_environment, sun_light)


func _spawn_wildlife() -> void:
    if is_instance_valid(wildlife):
        wildlife.queue_free()
    wildlife = Node3D.new()
    wildlife.set_script(WILDLIFE_SCRIPT)
    wildlife.name = "AlienWildlifeEcosystem"
    add_child(wildlife)
    wildlife.setup(player)


func _spawn_alien_flora() -> void:
    if is_instance_valid(alien_flora):
        alien_flora.queue_free()
    alien_flora = Node3D.new()
    alien_flora.set_script(FLORA_SCRIPT)
    alien_flora.name = "BioluminescentAlienFlora"
    add_child(alien_flora)
    alien_flora.setup(player)


func _spawn_alien_nature() -> void:
    if is_instance_valid(alien_nature):
        alien_nature.queue_free()
    alien_nature = Node3D.new()
    alien_nature.set_script(NATURE_SCRIPT)
    alien_nature.name = "CrystalForestAndFloatingIslands"
    add_child(alien_nature)
    alien_nature.setup(player)


func _spawn_ancient_civilization() -> void:
    if is_instance_valid(ancient_civilization):
        ancient_civilization.queue_free()
    ancient_civilization = Node3D.new()
    ancient_civilization.set_script(CIVILIZATION_SCRIPT)
    ancient_civilization.name = "AncientAlienCivilization"
    add_child(ancient_civilization)
    ancient_civilization.setup(player)

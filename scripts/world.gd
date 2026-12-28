extends Node3D

const CHUNK_SIZE := 48.0
const CHUNK_RES := 24
const VIEW_RADIUS := 2
const PLAYER_SCRIPT = preload("res://scripts/player.gd")

var noise := FastNoiseLite.new()
var chunks: Dictionary = {}
var player: CharacterBody3D
var chunk_root: Node3D

func _ready() -> void:
    noise.seed = 73129
    noise.frequency = 0.018
    noise.fractal_octaves = 4
    chunk_root = Node3D.new()
    chunk_root.name = "ProceduralWorld"
    add_child(chunk_root)
    _make_lighting()
    player = CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.name = "Player"
    add_child(player)
    player.position = Vector3(0, 8, 0)
    _refresh_chunks()

func _process(_delta: float) -> void:
    _refresh_chunks()

func _make_lighting() -> void:
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    add_child(sun)
    var world_env := WorldEnvironment.new()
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

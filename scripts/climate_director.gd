extends Node3D

var elapsed := 0.0
var cycle_seconds := 240.0
var world_environment: WorldEnvironment
var sun: DirectionalLight3D
var rain_root: Node3D
var rain_particles: GPUParticles3D
var storm_timer := 0.0
var storm_active := false
var player_ref: Node3D
var base_sky := Color(0.018, 0.045, 0.13)
var day_sky := Color(0.28, 0.52, 0.78)
var night_sky := Color(0.006, 0.012, 0.045)

func setup(target: Node3D, environment_node: WorldEnvironment, sunlight: DirectionalLight3D) -> void:
    player_ref = target
    world_environment = environment_node
    sun = sunlight
    _create_weather()

func _process(delta: float) -> void:
    elapsed += delta
    var phase := fposmod(elapsed / cycle_seconds, 1.0)
    var daylight := maxf(0.0, sin(phase * TAU - PI * 0.5) * 0.5 + 0.5)
    var sky_color := night_sky.lerp(day_sky, daylight)
    if is_instance_valid(world_environment) and world_environment.environment != null:
        var env := world_environment.environment
        env.background_mode = Environment.BG_SKY
        if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
            var sky_mat := env.sky.sky_material as ProceduralSkyMaterial
            sky_mat.sky_top_color = sky_color
            sky_mat.sky_horizon_color = sky_color.lightened(0.28)
        env.ambient_light_energy = lerpf(0.22, 0.9, daylight)
    if is_instance_valid(sun):
        sun.rotation_degrees = Vector3(-90.0 + phase * 360.0, -32.0, 0.0)
        sun.light_energy = lerpf(0.08, 1.25, daylight)
        sun.light_color = Color(0.48, 0.62, 1.0).lerp(Color(1.0, 0.84, 0.62), daylight)
    if is_instance_valid(rain_root) and is_instance_valid(player_ref):
        rain_root.global_position = player_ref.global_position + Vector3(0, 13, 0)
    storm_timer -= delta
    if storm_timer <= 0.0:
        storm_timer = 95.0
        storm_active = not storm_active
        if is_instance_valid(rain_particles):
            rain_particles.emitting = storm_active

func _create_weather() -> void:
    rain_root = Node3D.new()
    rain_root.name = "WeatherEffects"
    add_child(rain_root)
    rain_particles = GPUParticles3D.new()
    rain_particles.name = "Rain"
    rain_particles.amount = 180
    rain_particles.lifetime = 1.8
    rain_particles.emitting = false
    var mesh := BoxMesh.new()
    mesh.size = Vector3(0.025, 0.65, 0.025)
    var visual := MeshInstance3D.new()
    visual.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.35, 0.72, 1.0, 0.62)
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    visual.material_override = material
    rain_particles.draw_passes = 1
    rain_particles.draw_pass_1 = mesh
    var process := ParticleProcessMaterial.new()
    process.direction = Vector3(0.08, -1.0, 0.03)
    process.initial_velocity_min = 12.0
    process.initial_velocity_max = 18.0
    process.gravity = Vector3(0, -2.0, 0)
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    process.emission_box_extents = Vector3(22, 8, 22)
    rain_particles.process_material = process
    rain_root.add_child(rain_particles)

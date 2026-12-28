extends Node3D

var target: Node3D
var orbit_angle := 0.0
var alert_label: Label

func _ready() -> void:
    name = "GuardianDrone"
    _build_visual()
    _build_alert()

func set_target(value: Node3D) -> void:
    target = value

func _build_visual() -> void:
    var body := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.72
    mesh.height = 1.44
    body.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.08, 0.18, 0.28)
    mat.metallic = 0.82
    mat.roughness = 0.24
    mat.emission_enabled = true
    mat.emission = Color(0.0, 0.35, 0.9)
    body.material_override = mat
    add_child(body)

    var eye := MeshInstance3D.new()
    var eye_mesh := SphereMesh.new()
    eye_mesh.radius = 0.22
    eye_mesh.height = 0.44
    eye.mesh = eye_mesh
    eye.position = Vector3(0, 0, -0.62)
    var eye_mat := StandardMaterial3D.new()
    eye_mat.albedo_color = Color(0.15, 0.9, 1.0)
    eye_mat.emission_enabled = true
    eye_mat.emission = Color(0.05, 0.8, 1.0)
    eye.material_override = eye_mat
    add_child(eye)

    var ring := MeshInstance3D.new()
    var ring_mesh := TorusMesh.new()
    ring_mesh.inner_radius = 0.82
    ring_mesh.outer_radius = 0.94
    ring.mesh = ring_mesh
    ring.rotation_degrees.x = 90
    var ring_mat := StandardMaterial3D.new()
    ring_mat.albedo_color = Color(0.05, 0.65, 1.0)
    ring_mat.emission_enabled = true
    ring_mat.emission = Color(0.02, 0.45, 1.0)
    ring.material_override = ring_mat
    add_child(ring)

    var light := OmniLight3D.new()
    light.light_color = Color(0.05, 0.55, 1.0)
    light.light_energy = 1.4
    light.omni_range = 8.0
    add_child(light)

func _build_alert() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    alert_label = Label.new()
    alert_label.text = "UNKNOWN SIGNAL — GUARDIAN DRONE NEARBY"
    alert_label.position = Vector2(28, 130)
    alert_label.add_theme_font_size_override("font_size", 18)
    alert_label.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
    alert_label.visible = false
    layer.add_child(alert_label)

func _process(delta: float) -> void:
    orbit_angle += delta * 0.7
    rotate_y(delta * 0.35)
    if not is_instance_valid(target):
        return
    var offset := Vector3(cos(orbit_angle) * 5.0, 3.0 + sin(orbit_angle * 1.7) * 0.7, sin(orbit_angle) * 5.0)
    var desired := target.global_position + offset
    global_position = global_position.lerp(desired, min(delta * 1.8, 1.0))
    look_at(target.global_position + Vector3.UP * 1.2, Vector3.UP)
    alert_label.visible = global_position.distance_to(target.global_position) < 11.0

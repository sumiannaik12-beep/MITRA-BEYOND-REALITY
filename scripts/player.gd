extends CharacterBody3D

const SPEED := 8.0
const JUMP_VELOCITY := 5.5
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var touch_left := false
var touch_right := false
var touch_forward := false
var touch_back := false
var touch_jump := false
var touch_interact := false
var portal_hint: Label
var mission_label: Label

func _ready() -> void:
    _create_character()
    _create_camera()
    _create_touch_hud()

func _create_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    var visual := MeshInstance3D.new()
    visual.mesh = capsule
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.1, 0.8, 1.0)
    material.emission_enabled = true
    material.emission = Color(0.02, 0.35, 0.65)
    visual.material_override = material
    visual.position.y = 0.9
    add_child(visual)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _create_camera() -> void:
    var camera_pivot := Node3D.new()
    camera_pivot.position = Vector3(0, 1.5, 0)
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 4.2, 8.5)
    camera.rotation_degrees = Vector3(-18, 0, 0)
    camera.current = true
    camera_pivot.add_child(camera)

func _create_touch_hud() -> void:
    var layer := CanvasLayer.new()
    layer.name = "TouchControls"
    add_child(layer)
    var hud := Control.new()
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.mouse_filter = Control.MOUSE_FILTER_PASS
    layer.add_child(hud)
    var title := Label.new()
    title.text = "MITRA // BEYOND REALITY     •     EXPLORE THE UNKNOWN"
    title.position = Vector2(28, 22)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.45, 0.88, 1.0))
    hud.add_child(title)
    _add_hold_button(hud, "◀", Vector2(34, 548), "left")
    _add_hold_button(hud, "▶", Vector2(174, 548), "right")
    _add_hold_button(hud, "▲", Vector2(104, 478), "forward")
    _add_hold_button(hud, "▼", Vector2(104, 618), "back")
    _add_hold_button(hud, "JUMP", Vector2(1080, 560), "jump", Vector2(150, 90))
    _add_hold_button(hud, "ENTER", Vector2(1080, 455), "interact", Vector2(150, 76))
    portal_hint = Label.new()
    portal_hint.text = "GATE DETECTED — PRESS E / ENTER"
    portal_hint.position = Vector2(28, 64)
    portal_hint.add_theme_font_size_override("font_size", 20)
    portal_hint.add_theme_color_override("font_color", Color(0.5, 0.95, 1.0))
    portal_hint.visible = false
    hud.add_child(portal_hint)
    mission_label = Label.new()
    mission_label.text = "MISSION 01  //  FIND THE DIMENSIONAL GATE"
    mission_label.position = Vector2(28, 94)
    mission_label.add_theme_font_size_override("font_size", 18)
    mission_label.add_theme_color_override("font_color", Color(0.75, 1.0, 0.86))
    hud.add_child(mission_label)

func _add_hold_button(parent: Control, caption: String, pos: Vector2, action: String, button_size: Vector2 = Vector2(66, 66)) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = button_size
    button.add_theme_font_size_override("font_size", 22)
    button.modulate = Color(0.55, 0.9, 1.0, 0.82)
    button.focus_mode = Control.FOCUS_NONE
    parent.add_child(button)
    button.button_down.connect(_set_touch_action.bind(action, true))
    button.button_up.connect(_set_touch_action.bind(action, false))

func _set_touch_action(action: String, pressed: bool) -> void:
    match action:
        "left": touch_left = pressed
        "right": touch_right = pressed
        "forward": touch_forward = pressed
        "back": touch_back = pressed
        "jump": touch_jump = pressed
        "interact": touch_interact = pressed

func _physics_process(delta: float) -> void:
    _check_portal_interaction()
    _check_signal_beacon()
    if not is_on_floor():
        velocity.y -= gravity * delta
    if (touch_jump or Input.is_key_pressed(KEY_SPACE)) and is_on_floor():
        velocity.y = JUMP_VELOCITY
    var input_dir := Vector2.ZERO
    if touch_left or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        input_dir.x -= 1.0
    if touch_right or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        input_dir.x += 1.0
    if touch_forward or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        input_dir.y -= 1.0
    if touch_back or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        input_dir.y += 1.0
    input_dir = input_dir.normalized()
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if direction:
        velocity.x = direction.x * SPEED
        velocity.z = direction.z * SPEED
    else:
        velocity.x = move_toward(velocity.x, 0, SPEED)
        velocity.z = move_toward(velocity.z, 0, SPEED)
    move_and_slide()


func _check_portal_interaction() -> void:
    var world := get_parent()
    if not is_instance_valid(world) or not world.has_method("enter_dimension"):
        return
    var gate = world.get_node_or_null("FirstDimensionalGate")
    if gate == null:
        if portal_hint != null:
            portal_hint.visible = false
        return
    var near_gate := global_position.distance_to(gate.global_position) < 5.5
    if portal_hint != null:
        portal_hint.visible = near_gate
    if near_gate and (touch_interact or Input.is_key_pressed(KEY_E)):
        touch_interact = false
        world.enter_dimension(self)


func set_mission_text(message: String) -> void:
    if mission_label != null:
        mission_label.text = message


func _check_signal_beacon() -> void:
    var world := get_parent()
    if not is_instance_valid(world):
        return
    var target = world.get_node_or_null("SignalBeacon")
    if target == null:
        return
    var distance := global_position.distance_to(target.global_position)
    if distance < 5.0:
        world.collect_signal_beacon()
    elif distance < 24.0:
        set_mission_text("MISSION 01  //  SIGNAL BEACON NEARBY")
    else:
        set_mission_text("MISSION 01  //  FOLLOW THE GREEN SIGNAL")

extends CanvasLayer

var shade: ColorRect
var title_label: Label
var message_label: Label
var sequence_id := 0

func _ready() -> void:
    layer = 20
    _build_overlay()

func _build_overlay() -> void:
    shade = ColorRect.new()
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.color = Color(0.005, 0.015, 0.04, 0.0)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(shade)

    var panel := VBoxContainer.new()
    panel.anchor_left = 0.12
    panel.anchor_top = 0.31
    panel.anchor_right = 0.88
    panel.anchor_bottom = 0.68
    panel.alignment = BoxContainer.ALIGNMENT_CENTER
    panel.add_theme_constant_override("separation", 14)
    shade.add_child(panel)

    title_label = Label.new()
    title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_label.add_theme_font_size_override("font_size", 30)
    title_label.add_theme_color_override("font_color", Color(0.35, 0.9, 1.0))
    panel.add_child(title_label)

    message_label = Label.new()
    message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    message_label.add_theme_font_size_override("font_size", 19)
    message_label.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
    panel.add_child(message_label)

func play_transmission(title: String, message: String, hold_seconds: float = 3.5) -> void:
    sequence_id += 1
    var this_sequence := sequence_id
    title_label.text = title
    message_label.text = message
    shade.visible = true
    shade.color.a = 0.0
    var fade_in := create_tween()
    fade_in.tween_property(shade, "color:a", 0.82, 0.55)
    await fade_in.finished
    if this_sequence != sequence_id:
        return
    await get_tree().create_timer(hold_seconds).timeout
    if this_sequence != sequence_id:
        return
    var fade_out := create_tween()
    fade_out.tween_property(shade, "color:a", 0.0, 0.65)
    await fade_out.finished
    if this_sequence == sequence_id:
        shade.visible = false

func play_intro() -> void:
    play_transmission("MITRA // BEYOND REALITY", "A signal has crossed the edge of known space.\nYou are the first explorer to answer.", 4.0)
    await get_tree().create_timer(4.8).timeout
    play_transmission("MISSION 01 — UNKNOWN SIGNAL", "Locate the green beacon. Recover its signal.\nYour guardian drone is waiting nearby.", 4.0)

func dimension_changed(dimension_number: int) -> void:
    play_transmission("DIMENSION SHIFT // %02d" % dimension_number, "The landscape has changed. The signal remains.\nExplore this reality and find its beacon.", 4.0)

func beacon_recovered() -> void:
    play_transmission("SIGNAL RECOVERED", "A fragment of the transmission is now yours.\nA new path has appeared beyond the gate.", 4.0)

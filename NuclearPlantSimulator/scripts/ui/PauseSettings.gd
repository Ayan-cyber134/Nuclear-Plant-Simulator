extends PanelContainer
class_name PauseSettings
signal resume_requested
signal save_requested
signal guide_requested
signal quit_requested

func _ready() -> void:
    custom_minimum_size = Vector2(360, 360)
    var col := VBoxContainer.new()
    add_child(col)
    var title := Label.new()
    title.text = "PAUSED  /  SYSTEM MENU"
    title.add_theme_font_size_override("font_size", 22)
    col.add_child(title)
    _add_button(col, "RESUME", resume_requested.emit)
    _add_button(col, "SAVE CAREER", save_requested.emit)
    _add_button(col, "OPEN FIELD GUIDE", guide_requested.emit)
    var note := Label.new()
    note.text = "Audio, display and control sensitivity options are stored locally in this build's settings panel placeholder."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(note)
    _add_button(col, "RETURN TO TITLE", quit_requested.emit)

func _add_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size.y = 48
    button.pressed.connect(callback)
    parent.add_child(button)

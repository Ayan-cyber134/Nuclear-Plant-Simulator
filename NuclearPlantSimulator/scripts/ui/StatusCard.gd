extends PanelContainer
class_name StatusCard
@export var caption := "SYSTEM"
@export var units := "%"
var value_label: Label

func _ready() -> void:
    var col := VBoxContainer.new()
    add_child(col)
    var title := Label.new()
    title.text = caption
    col.add_child(title)
    value_label = Label.new()
    value_label.text = "--"
    value_label.add_theme_font_size_override("font_size", 24)
    col.add_child(value_label)

func set_reading(value: float) -> void:
    if is_instance_valid(value_label):
        value_label.text = "%.1f %s" % [value, units]

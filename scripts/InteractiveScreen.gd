extends Area3D
class_name InteractiveScreen

@export var station_id := "overview"
@export var screen_title := "UNIT OVERVIEW"
@export_multiline var screen_description := "Fictional simulation display."
@export var accent := Color(0.1, 0.9, 0.65)

func _ready() -> void:
    collision_layer = 2
    collision_mask = 0
    input_ray_pickable = true
    set_meta("station_id", station_id)
    set_meta("screen_title", screen_title)
    set_meta("screen_description", screen_description)
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(1.35, 0.9, 0.22)
    shape_node.shape = shape
    add_child(shape_node)

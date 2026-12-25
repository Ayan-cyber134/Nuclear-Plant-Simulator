extends CharacterBody3D

@export var move_speed := 6.0
@export var look_sensitivity := 0.0025
var gravity := 18.0
var controls_locked := false
var camera: Camera3D
var mobile_move := Vector2.ZERO
var look_touch_id := -1
var joystick_touch_id := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var interaction_ray: RayCast3D

signal interact_requested(target: Object)

func _ready() -> void:
    camera = Camera3D.new()
    camera.position = Vector3(0,1.55,0)
    camera.current = true
    add_child(camera)
    interaction_ray = RayCast3D.new()
    interaction_ray.target_position = Vector3(0,0,-3.2)
    interaction_ray.collide_with_areas = true
    interaction_ray.collision_mask = 2
    camera.add_child(interaction_ray)
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if controls_locked:
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * look_sensitivity)
        camera.rotate_x(-event.relative.y * look_sensitivity)
        camera.rotation.x = clamp(camera.rotation.x,-1.35,1.35)
    elif event is InputEventKey and event.pressed:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        elif event.keycode == KEY_E:
            interact()
    elif event is InputEventScreenTouch:
        var width := get_viewport().get_visible_rect().size.x
        if event.pressed:
            if event.position.x < width * 0.42 and joystick_touch_id == -1:
                joystick_touch_id = event.index
                joystick_origin = event.position
                joystick_vector = Vector2.ZERO
            elif event.position.x >= width * 0.42 and look_touch_id == -1:
                look_touch_id = event.index
        else:
            if event.index == joystick_touch_id:
                joystick_touch_id = -1
                joystick_vector = Vector2.ZERO
            if event.index == look_touch_id:
                look_touch_id = -1
    elif event is InputEventScreenDrag:
        if event.index == joystick_touch_id:
            joystick_vector = ((event.position - joystick_origin) / 68.0).limit_length(1.0)
        elif event.index == look_touch_id:
            rotate_y(-event.relative.x * 0.004)
            camera.rotate_x(-event.relative.y * 0.004)
            camera.rotation.x = clamp(camera.rotation.x,-1.35,1.35)

func _physics_process(delta: float) -> void:
    if controls_locked:
        velocity = Vector3.ZERO
        move_and_slide()
        return
    var input_dir := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    if OS.has_feature("mobile"):
        input_dir = joystick_vector
    var direction := (transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.1
    move_and_slide()

func interact() -> void:
    interaction_ray.force_raycast_update()
    if interaction_ray.is_colliding():
        var hit = interaction_ray.get_collider()
        if hit is Area3D and hit.has_meta("station_id"):
            interact_requested.emit(hit)
        else:
            interact_requested.emit(hit)
    else:
        interact_requested.emit(null)

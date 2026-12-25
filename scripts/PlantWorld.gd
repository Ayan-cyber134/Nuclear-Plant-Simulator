extends Node3D
class_name PlantWorld

## Procedurally generated, fictional nuclear-facility game environment.
## All plant values and equipment interactions are abstract gameplay props.
signal monitor_requested(topic: String, title: String, description: String)

var turbine_rotors: Array[Node3D] = []
var steam_emitters: Array[GPUParticles3D] = []
var status_lights: Array[OmniLight3D] = []
var _time := 0.0
var _monitor_material: StandardMaterial3D

func _ready() -> void:
    _build_world()

func _process(delta: float) -> void:
    _time += delta
    for rotor in turbine_rotors:
        if is_instance_valid(rotor):
            rotor.rotate_y(delta * 2.2)
    for i in range(status_lights.size()):
        var lamp := status_lights[i]
        if is_instance_valid(lamp):
            lamp.light_energy = 0.65 + 0.45 * (0.5 + 0.5 * sin(_time * 2.4 + float(i)))

func _mat(color: Color, metallic := 0.0, roughness := 0.7, emission := Color.BLACK) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.metallic = metallic
    m.roughness = roughness
    if emission != Color.BLACK:
        m.emission_enabled = true
        m.emission = emission
        m.emission_energy_multiplier = 1.5
    return m

func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, material: Material, collision := false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = node_name
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    if collision:
        var body := StaticBody3D.new()
        body.name = node_name + "_Collision"
        body.position = pos
        var shape_node := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        shape_node.shape = shape
        body.add_child(shape_node)
        parent.add_child(body)
    return node

func _cylinder(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, material: Material, collision := false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = node_name
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    if collision:
        var body := StaticBody3D.new()
        body.name = node_name + "_Collision"
        body.position = pos
        var shape_node := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = radius
        shape.height = height
        shape_node.shape = shape
        body.add_child(shape_node)
        parent.add_child(body)
    return node

func _pipe_between(parent: Node3D, node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> MeshInstance3D:
    var direction := finish - start
    var length := direction.length()
    if length < 0.001:
        return _cylinder(parent, node_name, start, radius, 0.02, material)
    var pipe := _cylinder(parent, node_name, (start + finish) * 0.5, radius, length, material)
    pipe.transform = Transform3D(Basis(Quaternion(Vector3.UP, direction.normalized())), (start + finish) * 0.5)
    return pipe

func _add_interactive_monitor(pos: Vector3, topic: String, title_text: String, description: String, screen_material: Material) -> void:
    var root := Node3D.new()
    root.name = "Monitor_" + topic + "_" + str(get_child_count())
    root.position = pos
    add_child(root)

    var panel := _box(root, "Display", Vector3.ZERO, Vector3(1.55, 0.92, 0.10), screen_material)
    panel.rotation.x = deg_to_rad(-8.0)
    var bezel := _box(root, "Bezel", Vector3(0, 0, 0.065), Vector3(1.68, 1.05, 0.06), _mat(Color(0.025, 0.04, 0.05), 0.35, 0.3))
    bezel.rotation.x = deg_to_rad(-8.0)
    var title := Label3D.new()
    title.name = "MonitorTitle"
    title.text = title_text
    title.font_size =  thirty_two()
    title.pixel_size = 0.004
    title.position = Vector3(0, 0.28, 0.11)
    title.modulate = Color(0.55, 1.0, 0.82)
    root.add_child(title)

    var hint := Label3D.new()
    hint.name = "InteractionHint"
    hint.text = "INTERACT"
    hint.font_size =  twenty_four()
    hint.pixel_size = 0.004
    hint.position = Vector3(0, -0.30, 0.11)
    hint.modulate = Color(0.95, 0.78, 0.28)
    root.add_child(hint)

    var area := Area3D.new()
    area.name = "InteractionArea"
    area.position = Vector3(0, 0, 0.35)
    area.set_meta("topic", topic)
    area.set_meta("title", title_text)
    area.set_meta("description", description)
    area.add_to_group("interactive_monitors")
    var shape_node := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.0, 1.5, 1.6)
    shape_node.shape = shape
    area.add_child(shape_node)
    area.input_ray_pickable = true
    area.input_event.connect(_on_monitor_input.bind(area))
    root.add_child(area)

func _on_monitor_input(_camera: Node, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_idx: int, area: Area3D) -> void:
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        _emit_monitor(area)
    elif event is InputEventScreenTouch and event.pressed:
        _emit_monitor(area)

func _emit_monitor(area: Area3D) -> void:
    monitor_requested.emit(
        str(area.get_meta("topic", "overview")),
        str(area.get_meta("title", "PLANT TERMINAL")),
        str(area.get_meta("description", "Fictional facility information."))
    )

func _add_steam(pos: Vector3) -> void:
    var particles := GPUParticles3D.new()
    particles.name = "CoolingTowerSteam"
    particles.position = pos
    particles.amount = 48
    particles.lifetime = 5.0
    particles.preprocess = 2.0
    particles.emitting = true
    particles.visibility_aabb = AABB(Vector3(-5, -1, -5), Vector3(10, 12, 10))

    var mesh := SphereMesh.new()
    mesh.radius = 0.32
    mesh.height = 0.64
    var particle_mesh := MeshInstance3D.new()
    particle_mesh.mesh = mesh
    var particle_mat := StandardMaterial3D.new()
    particle_mat.albedo_color = Color(0.78, 0.84, 0.88, 0.28)
    particle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    particle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    particle_mesh.material_override = particle_mat
    particles.draw_pass_1 = particle_mesh

    var process := ParticleProcessMaterial.new()
    process.direction = Vector3(0.0, 1.0, 0.0)
    process.spread = 18.0
    process.initial_velocity_min = 0.45
    process.initial_velocity_max = 1.15
    process.gravity = Vector3(0.0, 0.12, 0.0)
    process.scale_min = 0.5
    process.scale_max = 1.8
    process.color = Color(0.82, 0.88, 0.92, 0.32)
    particles.process_material = process
    add_child(particles)
    steam_emitters.append(particles)

func _build_world() -> void:
    var concrete := _mat(Color(0.48, 0.52, 0.54), 0.1)
    var dark := _mat(Color(0.055, 0.085, 0.105), 0.35)
    var steel := _mat(Color(0.35, 0.42, 0.46), 0.8, 0.28)
    var floor_mat := _mat(Color(0.18, 0.22, 0.23), 0.25, 0.48)
    var grass := _mat(Color(0.10, 0.19, 0.13))
    var glass := _mat(Color(0.08, 0.26, 0.34), 0.45, 0.16)
    var yellow := _mat(Color(0.95, 0.62, 0.08), 0.35, 0.35)
    var screen := _mat(Color(0.03, 0.18, 0.17), 0.1, 0.22, Color(0.02, 0.5, 0.36))
    var red := _mat(Color(0.55, 0.04, 0.025), 0.2, 0.3, Color(0.8, 0.02, 0.01))
    var white := _mat(Color(0.8, 0.84, 0.82), 0.15, 0.45)

    _box(self, "Terrain", Vector3(0, -0.65, 0), Vector3(180, 1, 180), grass, true)

    # Main fictional reactor building shell.
    _box(self, "ReactorBuildingRoof", Vector3(0, 10.2, 0), Vector3(28, 0.4, 22), concrete)
    _box(self, "ReactorBuildingLeftWall", Vector3(-13.8, 5, 0), Vector3(0.4, 10, 22), concrete, true)
    _box(self, "ReactorBuildingRightWall", Vector3(13.8, 5, 0), Vector3(0.4, 10, 22), concrete, true)
    _box(self, "ReactorBuildingRearWall", Vector3(0, 5, -10.8), Vector3(28, 10, 0.4), concrete, true)
    _box(self, "ReactorBuildingFrontLeft", Vector3(-9, 5, 10.8), Vector3(10, 10, 0.4), concrete, true)
    _box(self, "ReactorBuildingFrontRight", Vector3(9, 5, 10.8), Vector3(10, 10, 0.4), concrete, true)
    _box(self, "ReactorBuildingFrontLintel", Vector3(0, 9, 10.8), Vector3(8, 2, 0.4), concrete, true)
    _box(self, "ReactorGalleryFloor", Vector3(0, 0.1, 0), Vector3(27.5, 0.3, 21.5), floor_mat)

    # Control wing and control room.
    _box(self, "ControlWingRoof", Vector3(-20, 6.2, 4), Vector3(12, 0.3, 15), dark)
    _box(self, "ControlRoomFloor", Vector3(-20, 0.2, 4), Vector3(11.6, 0.3, 14.5), floor_mat)
    _box(self, "ControlRoomRearWall", Vector3(-20, 3, 11.1), Vector3(11.8, 6, 0.25), dark, true)
    _box(self, "ControlRoomLeftWall", Vector3(-25.8, 3, 4), Vector3(0.25, 6, 14), dark, true)
    _box(self, "ControlRoomRightWall", Vector3(-14.2, 3, 4), Vector3(0.25, 6, 14), dark, true)
    _box(self, "ControlRoomFrontGlazing", Vector3(-20, 3, -3.0), Vector3(11.6, 3.4, 0.15), glass)
    _box(self, "ControlRoomCeiling", Vector3(-20, 6, 4), Vector3(11.8, 0.2, 14.5), dark)

    # Console banks with luminous panels and non-functional decorative controls.
    for row in range(3):
        var z := 1.0 + float(row) * 3.0
        _box(self, "ConsoleDesk_%d" % row, Vector3(-20, 1.15, z), Vector3(9.4, 0.55, 1.1), steel)
        _box(self, "ConsoleFascia_%d" % row, Vector3(-20, 1.75, z - 0.15), Vector3(9.0, 0.9, 0.12), dark)
        for col in range(7):
            var x := -24.0 + float(col) * 1.33
            _box(self, "InstrumentScreen_%d_%d" % [row, col], Vector3(x, 2.0, z - 0.23), Vector3(0.72, 0.45, 0.06), screen)
            _cylinder(self, "ControlKnob_%d_%d" % [row, col], Vector3(x, 1.65, z - 0.3), 0.11, 0.16, yellow)
    for i in range(5):
        _box(self, "OverheadStatusDisplay_%d" % i, Vector3(-24 + float(i) * 2, 4.7, 10.8), Vector3(1.7, 1.0, 0.08), screen)

    _add_interactive_monitor(Vector3(-23.7, 2.35, 0.65), "overview", "UNIT OVERVIEW", "Live overview of the fictional unit, simulated output, and mission state.", screen)
    _add_interactive_monitor(Vector3(-20.0, 2.35, 0.65), "cooling", "COOLING SYSTEM", "Inspect the abstract cooling loop, pump condition, and emergency cooling game state.", screen)
    _add_interactive_monitor(Vector3(-16.3, 2.35, 0.65), "turbine", "TURBINE & GRID", "Inspect simulated turbine speed, condenser condition, and grid export.", screen)
    _add_interactive_monitor(Vector3(-23.7, 2.35, 3.65), "diagnostics", "PLANT DIAGNOSTICS", "Review fictional equipment health and simulation alerts.", screen)
    _add_interactive_monitor(Vector3(-20.0, 2.35, 3.65), "maintenance", "MAINTENANCE", "Open service actions for simulated equipment.", screen)
    _add_interactive_monitor(Vector3(-16.3, 2.35, 3.65), "career", "CAREER TERMINAL", "Review career objectives, rewards, and shift progress.", screen)
    _box(self, "ObservationWindow", Vector3(-20, 3.4, -2.88), Vector3(10.5, 2.3, 0.04), glass)

    # Abstract reactor-vessel gallery set piece.
    _cylinder(self, "ReactorVessel", Vector3(0, 3.0, 0), 3.2, 6.0, steel, true)
    _cylinder(self, "ReactorVesselLid", Vector3(0, 6.1, 0), 3.35, 0.45, yellow)
    for i in range(8):
        var a := TAU * float(i) / 8.0
        _cylinder(self, "VesselSupport_%d" % i, Vector3(cos(a) * 4.0, 3.2, sin(a) * 4.0), 0.22, 3.8, dark)
    _box(self, "GalleryPlatform", Vector3(0, 4.4, 5.8), Vector3(11, 0.25, 1.2), steel)
    for i in range(12):
        _box(self, "PlatformRailing_%d" % i, Vector3(-5.3 + float(i) * 0.96, 4.9, 5.8), Vector3(0.08, 0.9, 0.08), yellow)

    # Turbine hall.
    _box(self, "TurbineHallLeftWall", Vector3(13.1, 4, -2), Vector3(0.3, 8, 24), steel, true)
    _box(self, "TurbineHallRightWall", Vector3(30.9, 4, -2), Vector3(0.3, 8, 24), steel, true)
    _box(self, "TurbineHallRearWall", Vector3(22, 4, -14), Vector3(18, 8, 0.3), steel, true)
    _box(self, "TurbineHallFrontWall", Vector3(22, 4, 10), Vector3(18, 8, 0.3), steel, true)
    _box(self, "TurbineHallRoof", Vector3(22, 8.2, -2), Vector3(19, 0.5, 25), dark)
    _box(self, "TurbineHallFloor", Vector3(22, 0.2, -2), Vector3(17.6, 0.3, 23.5), floor_mat)
    _cylinder(self, "TurbineCasing", Vector3(20, 2.0, -2), 2.0, 7.0, steel)
    var rotor := Node3D.new()
    rotor.name = "AnimatedTurbineRotor"
    rotor.position = Vector3(20, 2.0, -2)
    add_child(rotor)
    _cylinder(rotor, "RotorShaft", Vector3.ZERO, 0.38, 8.0, yellow)
    for i in range(12):
        var blade := _box(rotor, "RotorBlade_%d" % i, Vector3.ZERO, Vector3(0.16, 3.1, 0.55), steel)
        blade.rotation.z = TAU * float(i) / 12.0
    turbine_rotors.append(rotor)
    _cylinder(self, "Generator", Vector3(26, 2.0, -2), 1.6, 5.0, dark)
    _box(self, "GeneratorBase", Vector3(23, 0.65, -2), Vector3(12, 0.7, 5), steel)

    # Cooling towers: use a hyperboloid shell rather than stacked cylinders.
    var tower_profile: Array[Vector2] = [
        Vector2(6.6, 0.0), Vector2(6.25, 2.0), Vector2(5.55, 5.0),
        Vector2(4.65, 8.0), Vector2(4.35, 10.0), Vector2(4.55, 12.0),
        Vector2(4.95, 14.0), Vector2(5.15, 15.2)
    ]
    for i in range(3):
        var x := -24.0 + float(i) * 24.0
        _lathe_mesh(self, "CoolingTowerShell_%d" % i, Vector3(x, 0, -32), tower_profile, concrete, 64)
        _cylinder(self, "CoolingTowerTopRim_%d" % i, Vector3(x, 15.25, -32), 5.15, 0.22, steel)
        _cylinder(self, "CoolingTowerOpening_%d" % i, Vector3(x, 15.38, -32), 4.4, 0.05, dark)
        for rib in range(12):
            var angle := TAU * float(rib) / 12.0
            var rib_pos := Vector3(x + cos(angle) * 5.0, 7.5, -32 + sin(angle) * 5.0)
            var rib_node := _cylinder(self, "TowerRib_%d_%d" % [i, rib], rib_pos, 0.075, 13.0, steel)
            rib_node.rotation.z = 0.0
        for marker_index in range(4):
            var a := TAU * float(marker_index) / 4.0
            var marker := _box(self, "TowerMarker_%d_%d" % [i, marker_index], Vector3(x + cos(a) * 5.0, 13.8, -32 + sin(a) * 5.0), Vector3(0.32, 0.55, 0.12), red)
            marker.look_at(Vector3(x, 13.8, -32))
        _add_steam(Vector3(x, 15.5, -32))

    # Vessel flanges, decorative bolts and external nozzle props.
    for level in [1.0, 2.0, 4.8, 5.7]:
        _cylinder(self, "VesselFlange_%.1f" % level, Vector3(0, level, 0), 3.34 if level > 5.0 else 3.28, 0.18, yellow)
    for ring in range(2):
        var y := 1.15 + float(ring) * 4.4
        for bolt in range(20):
            var a := TAU * float(bolt) / 20.0
            var bolt_node := _cylinder(self, "VesselBolt_%d_%d" % [ring, bolt], Vector3(cos(a) * 3.38, y, sin(a) * 3.38), 0.085, 0.22, dark)
            bolt_node.rotation.x = PI * 0.5
    for port in range(8):
        var a := TAU * float(port) / 8.0
        var start := Vector3(cos(a) * 3.0, 3.5, sin(a) * 3.0)
        var finish := Vector3(cos(a) * 4.5, 3.5, sin(a) * 4.5)
        _pipe_between(self, "VesselNozzle_%d" % port, start, finish, 0.22, steel)
        _cylinder(self, "NozzleFlange_%d" % port, finish, 0.34, 0.16, yellow)

    # Pipe rack and valve-wheel environmental props.
    for rack in range(3):
        var z := 7.0 + float(rack) * 1.05
        _pipe_between(self, "PipeRackRun_%d" % rack, Vector3(-11, 1.0 + rack * 0.48, z), Vector3(11, 1.0 + rack * 0.48, z), 0.13 + rack * 0.025, yellow if rack == 0 else steel)
        for support in range(12):
            var x := -10.5 + float(support) * 1.9
            _box(self, "PipeRackSupport_%d_%d" % [rack, support], Vector3(x, 0.85 + rack * 0.48, z), Vector3(0.12, 1.1 + rack * 0.48, 0.12), dark)
    for valve in range(6):
        var x := -8.0 + float(valve) * 3.2
        var valve_body := _cylinder(self, "ValveBody_%d" % valve, Vector3(x, 2.1, 9.2), 0.38, 0.55, red)
        valve_body.rotation.z = PI * 0.5
        var wheel := Node3D.new()
        wheel.name = "ValveWheel_%d" % valve
        wheel.position = Vector3(x, 2.65, 9.2)
        add_child(wheel)
        _cylinder(wheel, "WheelHub", Vector3.ZERO, 0.13, 0.22, yellow)
        for spoke in range(6):
            var arm := _box(wheel, "WheelSpoke_%d" % spoke, Vector3(0, 0.48, 0), Vector3(0.09, 0.95, 0.09), yellow)
            arm.rotation.z = TAU * float(spoke) / 6.0

    # Turbine hall auxiliaries, service stairs, trays and transformers.
    for unit in range(4):
        var x := 14.0 + float(unit) * 5.0
        _box(self, "AuxiliarySkid_%d" % unit, Vector3(x, 0.65, -9), Vector3(3.8, 0.5, 2.4), dark)
        _cylinder(self, "AuxiliaryMotor_%d" % unit, Vector3(x, 1.65, -9), 0.72, 1.8, steel)
        _cylinder(self, "AuxiliaryMotorCap_%d" % unit, Vector3(x, 1.65, -9.95), 0.76, 0.12, yellow)
        for fin in range(8):
            var fin_node := _box(self, "MotorCoolingFin_%d_%d" % [unit, fin], Vector3(x, 1.65, -9), Vector3(0.08, 1.1, 1.35), dark)
            fin_node.rotation.y = TAU * float(fin) / 8.0
    for side in range(2):
        var x := 11.8 + float(side) * 20.4
        for step in range(12):
            _box(self, "ServiceStair_%d_%d" % [side, step], Vector3(x, 0.25 + float(step) * 0.22, -11 + float(step) * 0.72), Vector3(1, 0.12, 0.8), yellow)
    for tray in range(4):
        _pipe_between(self, "OverheadCableTray_%d" % tray, Vector3(13.5, 6.0 + float(tray) * 0.38, -12), Vector3(30.5, 6.0 + float(tray) * 0.38, -12), 0.09, dark)

    for i in range(3):
        var x := 34.0 + float(i) * 5.0
        _box(self, "TransformerBase_%d" % i, Vector3(x, 0.45, 4), Vector3(3.8, 0.8, 3), dark)
        _box(self, "TransformerCore_%d" % i, Vector3(x, 2, 4), Vector3(2.8, 2.5, 2.2), yellow)
        for fin in range(8):
            _box(self, "TransformerFin_%d_%d" % [i, fin], Vector3(x - 1.5 + float(fin) * 0.43, 2, 4), Vector3(0.12, 2.1, 2.5), steel)
        for insulator in range(3):
            _cylinder(self, "TransformerInsulator_%d_%d" % [i, insulator], Vector3(x - 0.8 + float(insulator) * 0.8, 3.65, 4), 0.16, 0.75, white)

    _build_site_support_complex(steel, concrete, dark, yellow, red, white, screen)

    # Exterior service road, markings and perimeter lamps.
    _box(self, "ServiceRoad", Vector3(0, -0.02, 28), Vector3(110, 0.12, 8), dark)
    for i in range(14):
        _box(self, "RoadMarking_%d" % i, Vector3(-50 + float(i) * 7.5, 0.06, 28), Vector3(3, 0.025, 0.16), white)
    for i in range(10):
        var x := -40.0 + float(i) * 9.0
        _cylinder(self, "FloodlightMast_%d" % i, Vector3(x, 4, 22), 0.12, 8, steel)
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x, 8, 22)
        lamp.light_color = Color(1.0, 0.82, 0.58)
        lamp.light_energy = 1.1
        lamp.omni_range = 12
        add_child(lamp)
    var beacon := OmniLight3D.new()
    beacon.name = "StatusBeacon"
    beacon.position = Vector3(-20, 5, 4)
    beacon.light_color = Color(1.0, 0.04, 0.02)
    beacon.light_energy = 0.0
    beacon.omni_range = 9
    add_child(beacon)
    status_lights.append(beacon)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    var world_env := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.42, 0.49, 0.58)
    env.ambient_light_energy = 0.7
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_light_color = Color(0.52, 0.62, 0.68)
    env.fog_density = 0.0018
    world_env.environment = env
    add_child(world_env)

func _lathe_mesh(parent: Node3D, node_name: String, center: Vector3, profile: Array[Vector2], material: Material, segments := 48) -> MeshInstance3D:
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for ring in range(profile.size() - 1):
        var r0 := profile[ring].x
        var y0 := profile[ring].y
        var r1 := profile[ring + 1].x
        var y1 := profile[ring + 1].y
        for step in range(segments):
            var a0 := TAU * float(step) / float(segments)
            var a1 := TAU * float(step + 1) / float(segments)
            var p00 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
            var p01 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
            var p10 := Vector3(cos(a0) * r1, y1, sin(a0) * r1)
            var p11 := Vector3(cos(a1) * r1, y1, sin(a1) * r1)
            st.add_vertex(p00)
            st.add_vertex(p10)
            st.add_vertex(p01)
            st.add_vertex(p01)
            st.add_vertex(p10)
            st.add_vertex(p11)
    st.generate_normals()
    var mesh := st.commit()
    var instance := MeshInstance3D.new()
    instance.name = node_name
    instance.mesh = mesh
    instance.position = center
    instance.material_override = material
    parent.add_child(instance)
    return instance

func _build_site_support_complex(steel: Material, concrete: Material, dark: Material, yellow: Material, red: Material, white: Material, screen: Material) -> void:
    var blue := _mat(Color(0.12, 0.28, 0.42), 0.35, 0.4)
    var orange := _mat(Color(0.92, 0.34, 0.06), 0.25, 0.42)

    # Fictional standby power building.
    _box(self, "BackupPowerFoundation", Vector3(43, 0.25, -14), Vector3(18, 0.5, 13), dark, true)
    _box(self, "BackupPowerLeftWall", Vector3(34.2, 3, -14), Vector3(0.35, 5.5, 13), concrete, true)
    _box(self, "BackupPowerRightWall", Vector3(51.8, 3, -14), Vector3(0.35, 5.5, 13), concrete, true)
    _box(self, "BackupPowerRearWall", Vector3(43, 3, -20.4), Vector3(18, 5.5, 0.35), concrete, true)
    _box(self, "BackupPowerRoof", Vector3(43, 5.9, -14), Vector3(18.5, 0.35, 13.5), dark)
    for i in range(3):
        var x := 37.0 + float(i) * 6.0
        _box(self, "StandbyGeneratorSkid_%d" % i, Vector3(x, 0.8, -12), Vector3(4.2, 0.65, 3.4), steel)
        _box(self, "StandbyGeneratorBody_%d" % i, Vector3(x, 2.1, -12), Vector3(3.4, 2.1, 2.4), blue)
        for fin in range(7):
            _box(self, "GeneratorVent_%d_%d" % [i, fin], Vector3(x - 1.3 + float(fin) * 0.43, 2.1, -10.75), Vector3(0.16, 1.55, 0.08), yellow)
        _cylinder(self, "GeneratorExhaust_%d" % i, Vector3(x, 4, -13.2), 0.22, 2, steel)
    _add_interactive_monitor(Vector3(43, 2.6, -7.25), "services", "BACKUP POWER STATUS", "Fictional standby power equipment overview.", screen)

    # Water services yard.
    _box(self, "WaterServicesSlab", Vector3(-48, 0.1, -10), Vector3(24, 0.25, 18), dark)
    _box(self, "WaterPumpHouse", Vector3(-48, 2.2, -16), Vector3(12, 4.2, 7), blue, true)
    _box(self, "WaterPumpHouseRoof", Vector3(-48, 4.4, -16), Vector3(12.5, 0.3, 7.5), steel)
    for i in range(4):
        var x := -56.0 + float(i) * 5.3
        _cylinder(self, "WaterTreatmentTank_%d" % i, Vector3(x, 2.6, -4), 1.55, 5, white)
        _cylinder(self, "WaterTreatmentTankTop_%d" % i, Vector3(x, 5.15, -4), 1.62, 0.18, steel)
        _pipe_between(self, "WaterTankHeader_%d" % i, Vector3(x, 4.8, -4), Vector3(x, 5.8, -13), 0.12, blue)
    for i in range(3):
        var x := -51.0 + float(i) * 3.0
        _cylinder(self, "CoolingWaterPump_%d" % i, Vector3(x, 1.1, -15), 0.62, 1.5, steel)
        _cylinder(self, "CoolingWaterPumpMotor_%d" % i, Vector3(x, 1.1, -16.2), 0.48, 1.1, yellow)
    _pipe_between(self, "WaterPipeBridgeMain", Vector3(-60, 5.8, -13), Vector3(-36, 5.8, -13), 0.22, blue)
    _add_interactive_monitor(Vector3(-48, 2.6, -12.25), "services", "WATER SERVICES TERMINAL", "Cooling-water and water-services game overview.", screen)

    # Non-operational waste-services scenery.
    _box(self, "WasteServicesBase", Vector3(53, 0.15, 17), Vector3(18, 0.3, 13), dark, true)
    _box(self, "WasteServicesBuilding", Vector3(53, 2.4, 17), Vector3(16, 4.5, 11), concrete, true)
    _box(self, "WasteServicesRoof", Vector3(53, 4.8, 17), Vector3(16.5, 0.3, 11.5), dark)
    for i in range(5):
        var x := 47.0 + float(i) * 3.0
        _box(self, "ShieldedPackageProp_%d" % i, Vector3(x, 1, 14), Vector3(1.5, 1.8, 1.5), steel)
        _box(self, "PackageWarningBand_%d" % i, Vector3(x, 1.25, 13.22), Vector3(1.52, 0.22, 0.04), yellow)
    _add_interactive_monitor(Vector3(53, 2.4, 22.55), "diagnostics", "WASTE SERVICES INFORMATION", "Non-operational environmental prop information.", screen)

    # Emergency response station and parked response vehicles.
    _box(self, "EmergencyStationFloor", Vector3(-48, 0.12, 17), Vector3(18, 0.25, 12), dark, true)
    _box(self, "EmergencyStationBuilding", Vector3(-48, 2.2, 17), Vector3(16, 4.2, 10), orange, true)
    _box(self, "EmergencyStationRoof", Vector3(-48, 4.45, 17), Vector3(16.5, 0.3, 10.5), dark)
    for bay in range(2):
        var vehicle_x := -52.0 + float(bay) * 8.0
        _box(self, "ResponseBayDoor_%d" % bay, Vector3(vehicle_x, 1.7, 11.92), Vector3(5.2, 3.2, 0.12), blue)
        _box(self, "ResponseVehicle_%d" % bay, Vector3(vehicle_x, 0.9, 15), Vector3(3.5, 1.3, 5.0), red)
        for wheel in range(4):
            var wheel_x := vehicle_x + (1.0 if wheel % 2 == 0 else -1.0)
            var wheel_z := 13.3 if wheel < 2 else 16.7
            var response_wheel := _cylinder(self, "ResponseWheel_%d_%d" % [bay, wheel], Vector3(wheel_x, 0.55, wheel_z), 0.42, 0.22, dark)
            response_wheel.rotation.z = PI * 0.5
        _box(self, "ResponseWindshield_%d" % bay, Vector3(vehicle_x, 1.45, 12.48), Vector3(2.8, 0.65, 0.08), glass)
        _box(self, "ResponseLightbar_%d" % bay, Vector3(vehicle_x, 1.72, 14.1), Vector3(1.6, 0.12, 0.25), yellow)
    _add_interactive_monitor(Vector3(-48, 2.5, 22.15), "services", "SITE SERVICES", "Fictional site support and response-service information.", screen)

    # A few site props, barriers and storage containers for scale.
    for i in range(5):
        var x := 31.0 + float(i) * 4.2
        _box(self, "UtilityContainer_%d" % i, Vector3(x, 1.2, 24), Vector3(3.6, 2.4, 2.5), blue)
        for rib in range(8):
            _box(self, "ContainerRib_%d_%d" % [i, rib], Vector3(x - 1.55 + float(rib) * 0.44, 1.2, 22.72), Vector3(0.08, 2.15, 0.06), steel)
    for i in range(8):
        _box(self, "SafetyBarrier_%d" % i, Vector3(-32 + float(i) * 2.2, 0.55, 31), Vector3(1.8, 1.1, 0.25), yellow)

func thirty_two() -> int:
    return 32

func twenty_four() -> int:
    return 24

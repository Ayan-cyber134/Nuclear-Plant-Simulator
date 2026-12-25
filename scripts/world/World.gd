extends Node3D
class_name PlantWorld

var turbine_rotors: Array[Node3D] = []
var steam_emitters: Array[GPUParticles3D] = []
var status_lights: Array[OmniLight3D] = []

func _ready() -> void:
    _build_world()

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

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material, collision := false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    if collision:
        var body := StaticBody3D.new()
        body.name = name + "_Collision"
        body.position = pos
        var shape_node := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        shape_node.shape = shape
        body.add_child(shape_node)
        parent.add_child(body)
    return node

func _cylinder(parent: Node3D, name: String, pos: Vector3, radius: float, height: float, material: Material, collision := false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = name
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
        body.position = pos
        var shape_node := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = radius
        shape.height = height
        shape_node.shape = shape
        body.add_child(shape_node)
        parent.add_child(body)
    return node

func _build_world() -> void:
    var concrete := _mat(Color(0.48,0.52,0.54),0.1)
    var dark := _mat(Color(0.055,0.085,0.105),0.35)
    var steel := _mat(Color(0.35,0.42,0.46),0.8,0.28)
    var floor_mat := _mat(Color(0.18,0.22,0.23),0.25,0.48)
    var grass := _mat(Color(0.10,0.19,0.13))
    var glass := _mat(Color(0.08,0.26,0.34),0.45,0.16)
    var yellow := _mat(Color(0.95,0.62,0.08),0.35,0.35)
    var screen := _mat(Color(0.03,0.18,0.17),0.1,0.22,Color(0.02,0.5,0.36))
    var red := _mat(Color(0.55,0.04,0.025),0.2,0.3,Color(0.8,0.02,0.01))
    var white := _mat(Color(0.8,0.84,0.82),0.15,0.45)

    _box(self,"Terrain",Vector3(0,-0.65,0),Vector3(180,1,180),grass,true)
    _box(self,"Reactor building roof",Vector3(0,10.2,0),Vector3(28,0.4,22),concrete)
    _box(self,"Reactor building left wall",Vector3(-13.8,5,0),Vector3(0.4,10,22),concrete,true)
    _box(self,"Reactor building right wall",Vector3(13.8,5,0),Vector3(0.4,10,22),concrete,true)
    _box(self,"Reactor building rear wall",Vector3(0,5,-10.8),Vector3(28,10,0.4),concrete,true)
    _box(self,"Reactor building front wall left",Vector3(-9,5,10.8),Vector3(10,10,0.4),concrete,true)
    _box(self,"Reactor building front wall right",Vector3(9,5,10.8),Vector3(10,10,0.4),concrete,true)
    _box(self,"Reactor building front lintel",Vector3(0,9,10.8),Vector3(8,2,0.4),concrete,true)
    _box(self,"Reactor gallery floor",Vector3(0,0.1,0),Vector3(27.5,0.3,21.5),floor_mat)
    _box(self,"Control wing roof",Vector3(-20,6.2,4),Vector3(12,0.3,15),dark)
    _box(self,"Turbine hall left wall",Vector3(13.1,4,-2),Vector3(0.3,8,24),steel,true)
    _box(self,"Turbine hall right wall",Vector3(30.9,4,-2),Vector3(0.3,8,24),steel,true)
    _box(self,"Turbine hall rear wall",Vector3(22,4,-14),Vector3(18,8,0.3),steel,true)
    _box(self,"Turbine hall front wall",Vector3(22,4,10),Vector3(18,8,0.3),steel,true)
    _box(self,"Turbine hall roof",Vector3(22,8.2,-2),Vector3(19,0.5,25),dark)
    _box(self,"Control room floor",Vector3(-20,0.2,4),Vector3(11.6,0.3,14.5),floor_mat)
    _box(self,"Control room rear wall",Vector3(-20,3,11.1),Vector3(11.8,6,0.25),dark,true)
    _box(self,"Control room left wall",Vector3(-25.8,3,4),Vector3(0.25,6,14),dark,true)
    _box(self,"Control room right wall",Vector3(-14.2,3,4),Vector3(0.25,6,14),dark,true)
    _box(self,"Control room front glazing",Vector3(-20,3, -3.0),Vector3(11.6,3.4,0.15),glass)
    _box(self,"Control room ceiling",Vector3(-20,6,4),Vector3(11.8,0.2,14.5),dark)

    # Console banks with luminous instrument panels and physical controls.
    for row in range(3):
        var z := 1.0 + row * 3.0
        _box(self,"Console desk %d" % row,Vector3(-20,1.15,z),Vector3(9.4,0.55,1.1),steel)
        _box(self,"Console fascia %d" % row,Vector3(-20,1.75,z-0.15),Vector3(9.0,0.9,0.12),dark)
        for col in range(7):
            var x := -24.0 + col * 1.33
            _box(self,"Instrument screen %d-%d" % [row,col],Vector3(x,2.0,z-0.23),Vector3(0.72,0.45,0.06),screen)
            _cylinder(self,"Control knob %d-%d" % [row,col],Vector3(x,1.65,z-0.3),0.11,0.16,yellow)
    for i in range(5):
        _box(self,"Overhead status display %d" % i,Vector3(-24+i*2,4.7,10.8),Vector3(1.7,1.0,0.08),screen)
    _add_interactive_monitor(Vector3(-23.7,2.35,0.65), "overview", "UNIT OVERVIEW", "Live overview of the fictional unit, simulated output, and mission state.", screen)
    _add_interactive_monitor(Vector3(-20.0,2.35,0.65), "cooling", "COOLING SYSTEM", "Inspect the abstract cooling loop, pump condition, and emergency cooling state.", screen)
    _add_interactive_monitor(Vector3(-16.3,2.35,0.65), "turbine", "TURBINE & GRID", "Inspect simulated turbine speed, condenser condition, and grid export.", screen)
    _add_interactive_monitor(Vector3(-23.7,2.35,3.65), "diagnostics", "PLANT DIAGNOSTICS", "Review fictional equipment health and simulation alerts.", screen)
    _add_interactive_monitor(Vector3(-20.0,2.35,3.65), "maintenance", "MAINTENANCE", "Open service actions for the simulated equipment.", screen)
    _add_interactive_monitor(Vector3(-16.3,2.35,3.65), "career", "CAREER TERMINAL", "Review career objectives, rewards, and shift progress.", screen)
    _box(self,"Observation window",Vector3(-20,3.4,-2.88),Vector3(10.5,2.3,0.04),glass)

    # Abstract reactor vessel gallery, clearly a fictional set piece.
    _cylinder(self,"Reactor vessel",Vector3(0,3.0,0),3.2,6.0,steel,true)
    _cylinder(self,"Reactor vessel lid",Vector3(0,6.1,0),3.35,0.45,yellow)
    for i in range(8):
        var a := TAU * float(i) / 8.0
        var p := Vector3(cos(a)*4.0,3.2,sin(a)*4.0)
        _cylinder(self,"Vessel support %d" % i,p,0.22,3.8,dark)
    _box(self,"Reactor gallery floor",Vector3(0,0.2,0),Vector3(13,0.35,13),floor_mat)
    for i in range(4):
        _cylinder(self,"Primary loop pipe %d" % i,Vector3(-4.8+i*3.2,2.2,5.0),0.32,9.0,yellow)
    _box(self,"Gallery access platform",Vector3(0,4.4,5.8),Vector3(11,0.25,1.2),steel)
    for i in range(12):
        _box(self,"Platform railing %d" % i,Vector3(-5.3+i*0.96,4.9,5.8),Vector3(0.08,0.9,0.08),yellow)

    # Turbine hall floor, generator body and animated rotor assembly.
    _box(self,"Turbine hall floor",Vector3(22,0.2,-2),Vector3(17.6,0.3,23.5),floor_mat)
    _cylinder(self,"Turbine casing",Vector3(20,2.0,-2),2.0,7.0,steel)
    var rotor := Node3D.new()
    rotor.name = "AnimatedTurbineRotor"
    rotor.position = Vector3(20,2.0,-2)
    add_child(rotor)
    _cylinder(rotor,"Rotor shaft",Vector3.ZERO,0.38,8.0,yellow)
    for i in range(12):
        var blade := _box(rotor,"Rotor blade %d" % i,Vector3(0,0,0),Vector3(0.16,3.1,0.55),steel)
        blade.rotation.z = TAU * float(i) / 12.0
    turbine_rotors.append(rotor)
    _cylinder(self,"Generator",Vector3(26,2.0,-2),1.6,5.0,dark)
    _box(self,"Generator base",Vector3(23,0.65,-2),Vector3(12,0.7,5),steel)

    # Cooling towers and exterior pipework.
    for i in range(3):
        var x := -24.0 + i * 24.0
        _cylinder(self,"Cooling tower lower %d" % i,Vector3(x,5,-32),7,10,concrete)
        _cylinder(self,"Cooling tower neck %d" % i,Vector3(x,12, -32),4.8,5,concrete)
        _cylinder(self,"Cooling tower rim %d" % i,Vector3(x,15,-32),5.2,1,concrete)
        _cylinder(self,"Cooling tower opening %d" % i,Vector3(x,15.55,-32),4.4,0.08,dark)
        _add_steam(Vector3(x,16,-32))
    for i in range(6):
        _cylinder(self,"External pipe %d" % i,Vector3(-7+i*3,1.4,14),0.28,18, yellow)
    _box(self,"Service road",Vector3(0,-0.02,28),Vector3(110,0.12,8),dark)
    for i in range(14):
        _box(self,"Road marking %d" % i,Vector3(-50+i*7.5,0.06,28),Vector3(3,0.025,0.16),white)

    # Automatically generated industrial detail meshes (no external modeling tools).
    _build_procedural_details(steel, concrete, dark, yellow, red, white)
    _build_site_support_complex(steel, concrete, dark, yellow, red, white, screen)

    # Perimeter lamps and status beacon.
    for i in range(10):
        var x := -40.0 + i * 9.0
        _cylinder(self,"Floodlight mast %d" % i,Vector3(x,4,22),0.12,8,steel)
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(x,8,22)
        lamp.light_color = Color(1.0,0.82,0.58)
        lamp.light_energy = 1.1
        lamp.omni_range = 12
        add_child(lamp)
    var beacon := OmniLight3D.new()
    beacon.position = Vector3(-20,5,4)
    beacon.light_color = Color(1.0,0.04,0.02)
    beacon.light_energy = 0.0
    beacon.omni_range = 9
    add_child(beacon)
    status_lights.append(beacon)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48,-32,0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.sky = Sky.new()
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.42,0.49,0.58)
    e.ambient_light_energy = 0.7
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.fog_enabled = true
    e.fog_light_color = Color(0.52,0.62,0.68)
    e.fog_density = 0.0018
    env.environment = e
    add_child(env)


func _lathe_mesh(parent: Node3D, node_name: String, center: Vector3, profile: Array[Vector2], material: Material, segments := 48) -> MeshInstance3D:
    # Revolves a radius/height profile into a smooth procedural industrial shell.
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

func _pipe_between(parent: Node3D, node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> MeshInstance3D:
    var direction := finish - start
    var length := direction.length()
    var pipe := _cylinder(parent, node_name, (start + finish) * 0.5, radius, length, material)
    pipe.transform = Transform3D(Basis(Vector3.UP, direction.normalized()), (start + finish) * 0.5)
    return pipe

func _build_procedural_details(steel: Material, concrete: Material, dark: Material, yellow: Material, red: Material, white: Material) -> void:
    # Hyperboloid cooling-tower shells replace the crude stacked-cylinder silhouette visually.
    var tower_profile: Array[Vector2] = [
        Vector2(6.6, 0.0), Vector2(6.25, 2.0), Vector2(5.55, 5.0),
        Vector2(4.65, 8.0), Vector2(4.35, 10.0), Vector2(4.55, 12.0),
        Vector2(4.95, 14.0), Vector2(5.15, 15.2)
    ]
    for i in range(3):
        var x := -24.0 + i * 24.0
        _lathe_mesh(self, "ProceduralCoolingTowerShell_%d" % i, Vector3(x, 0.0, -32.0), tower_profile, concrete, 64)
        # Repeated shell ribs, rim plates and access lights add scale cues.
        for rib in range(12):
            var angle := TAU * float(rib) / 12.0
            var radius := 5.0
            var rib_pos := Vector3(x + cos(angle) * radius, 7.5, -32.0 + sin(angle) * radius)
            var rib_node := _cylinder(self, "TowerRib_%d_%d" % [i, rib], rib_pos, 0.075, 13.0, steel)
            rib_node.rotation.z = 0.0
        _cylinder(self, "TowerTopRim_%d" % i, Vector3(x, 15.25, -32.0), 5.15, 0.22, steel)
        for lamp_index in range(4):
            var a := TAU * float(lamp_index) / 4.0
            var marker := _box(self, "TowerMarker_%d_%d" % [i, lamp_index], Vector3(x + cos(a) * 5.0, 13.8, -32.0 + sin(a) * 5.0), Vector3(0.32, 0.55, 0.12), red)
            marker.look_at(Vector3(x, 13.8, -32.0))

    # Reactor vessel: stacked forged-steel flanges, bolts, instrument ports and service piping.
    for level in [1.0, 2.0, 4.8, 5.7]:
        _cylinder(self, "VesselFlange_%.1f" % level, Vector3(0, level, 0), 3.34 if level > 5.0 else 3.28, 0.18, yellow)
    for ring in range(2):
        var y := 1.15 + ring * 4.4
        for bolt in range(20):
            var a := TAU * float(bolt) / 20.0
            var bolt_node := _cylinder(self, "VesselBolt_%d_%d" % [ring, bolt], Vector3(cos(a) * 3.38, y, sin(a) * 3.38), 0.085, 0.22, dark)
            bolt_node.rotation.x = PI * 0.5
    for port in range(8):
        var a := TAU * float(port) / 8.0
        var start := Vector3(cos(a) * 3.0, 3.5, sin(a) * 3.0)
        var end := Vector3(cos(a) * 4.5, 3.5, sin(a) * 4.5)
        _pipe_between(self, "VesselNozzle_%d" % port, start, end, 0.22, steel)
        _cylinder(self, "NozzleFlange_%d" % port, end, 0.34, 0.16, yellow)

    # Dense service pipe rack and color-coded valve wheels around the gallery.
    for rack in range(3):
        var z := 7.0 + rack * 1.05
        _pipe_between(self, "PipeRackRun_%d" % rack, Vector3(-11.0, 1.0 + rack * 0.48, z), Vector3(11.0, 1.0 + rack * 0.48, z), 0.13 + rack * 0.025, yellow if rack == 0 else steel)
        for support in range(12):
            var x := -10.5 + support * 1.9
            _box(self, "PipeRackSupport_%d_%d" % [rack, support], Vector3(x, 0.85 + rack * 0.48, z), Vector3(0.12, 1.1 + rack * 0.48, 0.12), dark)
    for valve in range(6):
        var x := -8.0 + valve * 3.2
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

    # Turbine hall auxiliary skids, service stairs, cable trays and warning stripes.
    for unit in range(4):
        var x := 14.0 + unit * 5.0
        _box(self, "AuxiliarySkid_%d" % unit, Vector3(x, 0.65, -9.0), Vector3(3.8, 0.5, 2.4), dark)
        _cylinder(self, "AuxiliaryMotor_%d" % unit, Vector3(x, 1.65, -9.0), 0.72, 1.8, steel)
        _cylinder(self, "AuxiliaryMotorCap_%d" % unit, Vector3(x, 1.65, -9.95), 0.76, 0.12, yellow)
        for fin in range(8):
            var fin_node := _box(self, "MotorCoolingFin_%d_%d" % [unit, fin], Vector3(x, 1.65, -9.0), Vector3(0.08, 1.1, 1.35), dark)
            fin_node.rotation.y = TAU * float(fin) / 8.0
    for side in range(2):
        var x := 11.8 + side * 20.4
        for step in range(12):
            _box(self, "ServiceStair_%d_%d" % [side, step], Vector3(x, 0.25 + step * 0.22, -11.0 + step * 0.72), Vector3(1.0, 0.12, 0.8), yellow)
    for tray in range(4):
        _pipe_between(self, "OverheadCableTray_%d" % tray, Vector3(13.5, 6.0 + tray * 0.38, -12.0), Vector3(30.5, 6.0 + tray * 0.38, -12.0), 0.09, dark)

    # Exterior transformers and cooling-water pumps make the site feel populated.
    for i in range(3):
        var x := 34.0 + i * 5.0
        _box(self, "TransformerBase_%d" % i, Vector3(x, 0.45, 4.0), Vector3(3.8, 0.8, 3.0), dark)
        _box(self, "TransformerCore_%d" % i, Vector3(x, 2.0, 4.0), Vector3(2.8, 2.5, 2.2), yellow)
        for fin in range(8):
            _box(self, "TransformerFin_%d_%d" % [i, fin], Vector3(x - 1.5 + fin * 0.43, 2.0, 4.0), Vector3(0.12, 2.1, 2.5), steel)
        for insulator in range(3):
            _cylinder(self, "TransformerInsulator_%d_%d" % [i, insulator], Vector3(x - 0.8 + insulator * 0.8, 3.65, 4.0), 0.16, 0.75, white)



func _build_site_support_complex(steel: Material, concrete: Material, dark: Material, yellow: Material, red: Material, white: Material, screen: Material) -> void:
    # The following site areas are fictional environmental set dressing with
    # simplified interactive terminals; none represents real plant procedures.
    var blue := _mat(Color(0.12, 0.28, 0.42), 0.35, 0.4)
    var green := _mat(Color(0.18, 0.38, 0.28), 0.2, 0.6)
    var orange := _mat(Color(0.92, 0.34, 0.06), 0.25, 0.42)

    # Standby generation building and ventilation banks.
    _box(self, "BackupPowerBuilding_Foundation", Vector3(43, 0.25, -14), Vector3(18, 0.5, 13), dark, true)
    _box(self, "BackupPowerBuilding_Left", Vector3(34.2, 3.0, -14), Vector3(0.35, 5.5, 13), concrete, true)
    _box(self, "BackupPowerBuilding_Right", Vector3(51.8, 3.0, -14), Vector3(0.35, 5.5, 13), concrete, true)
    _box(self, "BackupPowerBuilding_Rear", Vector3(43, 3.0, -20.4), Vector3(18, 5.5, 0.35), concrete, true)
    _box(self, "BackupPowerBuilding_Roof", Vector3(43, 5.9, -14), Vector3(18.5, 0.35, 13.5), dark)
    for i in range(3):
        var x := 37.0 + i * 6.0
        _box(self, "StandbyGeneratorSkid_%d" % i, Vector3(x, 0.8, -12), Vector3(4.2, 0.65, 3.4), steel)
        _box(self, "StandbyGeneratorBody_%d" % i, Vector3(x, 2.1, -12), Vector3(3.4, 2.1, 2.4), blue)
        for fin in range(7):
            _box(self, "GeneratorVent_%d_%d" % [i, fin], Vector3(x - 1.3 + fin * 0.43, 2.1, -10.75), Vector3(0.16, 1.55, 0.08), yellow)
        _cylinder(self, "GeneratorExhaust_%d" % i, Vector3(x, 4.0, -13.2), 0.22, 2.0, steel)
    _add_interactive_monitor(Vector3(43, 2.6, -7.25), "services", "BACKUP POWER STATUS", "Fictional standby power equipment overview.", screen)

    # Water treatment and pump house: tanks, filter vessels and pipe bridge.
    _box(self, "WaterServicesSlab", Vector3(-48, 0.1, -10), Vector3(24, 0.25, 18), dark)
    _box(self, "WaterPumpHouse", Vector3(-48, 2.2, -16), Vector3(12, 4.2, 7), blue, true)
    _box(self, "WaterPumpHouseRoof", Vector3(-48, 4.4, -16), Vector3(12.5, 0.3, 7.5), steel)
    for i in range(4):
        var x := -56.0 + i * 5.3
        _cylinder(self, "WaterTreatmentTank_%d" % i, Vector3(x, 2.6, -4), 1.55, 5.0, white)
        _cylinder(self, "WaterTreatmentTankTop_%d" % i, Vector3(x, 5.15, -4), 1.62, 0.18, steel)
        _pipe_between(self, "WaterTankHeader_%d" % i, Vector3(x, 4.8, -4), Vector3(x, 5.8, -13), 0.12, blue)
    for i in range(3):
        var x := -51.0 + i * 3.0
        _cylinder(self, "CoolingWaterPump_%d" % i, Vector3(x, 1.1, -15), 0.62, 1.5, steel)
        _cylinder(self, "CoolingWaterPumpMotor_%d" % i, Vector3(x, 1.1, -16.2), 0.48, 1.1, yellow)
    _pipe_between(self, "WaterPipeBridge_Main", Vector3(-60, 5.8, -13), Vector3(-36, 5.8, -13), 0.22, blue)
    _add_interactive_monitor(Vector3(-48, 2.6, -12.25), "services", "WATER SERVICES TERMINAL", "Cooling-water and water-services game overview.", screen)

    # Waste-services building is deliberately non-specific and non-operational.
    _box(self, "WasteServicesBase", Vector3(53, 0.15, 17), Vector3(18, 0.3, 13), dark, true)
    _box(self, "WasteServicesBuilding", Vector3(53, 2.4, 17), Vector3(16, 4.5, 11), concrete, true)
    _box(self, "WasteServicesRoof", Vector3(53, 4.8, 17), Vector3(16.5, 0.3, 11.5), dark)
    for i in range(5):
        var x := 47.0 + i * 3.0
        _box(self, "ShieldedPackageProp_%d" % i, Vector3(x, 1.0, 14), Vector3(1.5, 1.8, 1.5), steel)
        _box(self, "PackageWarningBand_%d" % i, Vector3(x, 1.25, 13.22), Vector3(1.52, 0.22, 0.04), yellow)
    _add_interactive_monitor(Vector3(53, 2.4, 22.55), "diagnostics", "WASTE SERVICES INFORMATION", "Non-operational environmental prop information.", screen)

    # Fire and emergency response station.
    _box(self, "EmergencyStationFloor", Vector3(-48, 0.12, 17), Vector3(18, 0.25, 12), dark, true)
    _box(self, "EmergencyStationBuilding", Vector3(-48, 2.2, 17), Vector3(16, 4.2, 10), orange, true)
    _box(self, "EmergencyStationRoof", Vector3(-48, 4.45, 17), Vector3(16.5, 0.3, 10.5), dark)
    for bay in range(2):
        _box(self, "ResponseBayDoor_%d" % bay, Vector3(-52 + bay * 8, 1.7, 11.92), Vector3(5.2, 3.2, 0.12), blue)
        _box(self, "ResponseVehicle_%d" % bay, Vector3(-52 + bay * 8, 0.9, 15), Vector3(3.5, 1.3, 5.0), red)
        for wheel in range(4):
            _cylinder(self, "ResponseWheel_%d_%d" % [bay, wheel], Vector3(-53.3 + bay * 8 + (1.0 if wheel % 2 == 0 else -1.0), 0.55, 13.3 + (1.2 if wheel < 2 else -1.2)), 0.42, 0.25, dark)
    _cylinder(self, "EmergencyAlarmMast", Vector3(-38, 6.0, 17), 0.12, 11.0, steel)
    _cylinder(self, "EmergencyAlarmBeacon", Vector3(-38, 11.6, 17), 0.38, 0.55, red)
    _add_interactive_monitor(Vector3(-48, 2.4, 22.05), "services", "EMERGENCY SERVICES INFO", "Fictional emergency-services site directory.", screen)

    # Security gate, barriers, perimeter fence and observation posts.
    _box(self, "Gatehouse", Vector3(0, 1.8, 43), Vector3(7, 3.6, 5), blue, true)
    _box(self, "GatehouseRoof", Vector3(0, 3.7, 43), Vector3(7.5, 0.3, 5.5), dark)
    for side in [-1, 1]:
        _cylinder(self, "GateBarrierPost_%d" % side, Vector3(side * 5.0, 1.0, 39), 0.22, 2.0, yellow)
        var arm := _box(self, "GateBarrierArm_%d" % side, Vector3(side * 5.0 + side * 2.2, 1.8, 39), Vector3(4.6, 0.15, 0.18), red)
        arm.rotation.y = side * -0.06
    for i in range(19):
        var x := -55.0 + i * 6.0
        _cylinder(self, "PerimeterFencePost_%d" % i, Vector3(x, 1.6, 49), 0.08, 3.2, steel)
        if i < 18:
            _pipe_between(self, "PerimeterFenceRail_%d" % i, Vector3(x, 0.7, 49), Vector3(x + 6.0, 0.7, 49), 0.045, steel)
            _pipe_between(self, "PerimeterFenceTop_%d" % i, Vector3(x, 2.9, 49), Vector3(x + 6.0, 2.9, 49), 0.045, steel)
    _box(self, "SiteWarningSign", Vector3(0, 3.0, 46.2), Vector3(3.8, 1.5, 0.12), yellow)

    # Workshop, stores, service crane and spare-part racks.
    _box(self, "WorkshopFloor", Vector3(39, 0.12, 28), Vector3(20, 0.25, 12), dark, true)
    _box(self, "WorkshopBuilding", Vector3(39, 2.6, 28), Vector3(18, 5.0, 10), green, true)
    _box(self, "WorkshopRoof", Vector3(39, 5.25, 28), Vector3(18.5, 0.3, 10.5), steel)
    for rack in range(3):
        var x := 33.0 + rack * 5.5
        for shelf in range(3):
            _box(self, "PartsShelf_%d_%d" % [rack, shelf], Vector3(x, 0.9 + shelf * 1.0, 25), Vector3(4.5, 0.12, 1.1), yellow)
        for support in [-1, 1]:
            _box(self, "PartsRackSupport_%d_%d" % [rack, support], Vector3(x + support * 2.1, 2.0, 25), Vector3(0.12, 4.2, 0.12), steel)
    _pipe_between(self, "WorkshopCraneBeam", Vector3(31, 5.0, 29), Vector3(47, 5.0, 29), 0.16, yellow)
    _cylinder(self, "WorkshopCraneHoist", Vector3(39, 4.3, 29), 0.25, 1.2, dark)
    _add_interactive_monitor(Vector3(39, 2.6, 33.05), "maintenance", "WORKSHOP MAINTENANCE TERMINAL", "Open repair orders and service fictional equipment.", screen)
    _add_interactive_monitor(Vector3(62, 2.6, 28.1), "services", "BUILDING SERVICES TERMINAL", "Fictional HVAC and support-services status.", screen)

    # Electrical switchyard: transformer bays, busbars, gantries and breaker cabinets.
    for bay in range(4):
        var x := 35.0 + bay * 6.0
        _box(self, "SwitchyardBayBase_%d" % bay, Vector3(x, 0.18, -31), Vector3(4.6, 0.35, 8), concrete)
        for ins in range(3):
            _cylinder(self, "SwitchyardInsulator_%d_%d" % [bay, ins], Vector3(x - 1.2 + ins * 1.2, 2.1, -31), 0.22, 2.4, white)
        _box(self, "SwitchyardBreakerCabinet_%d" % bay, Vector3(x, 1.2, -27.8), Vector3(2.8, 2.0, 1.2), blue)
        _box(self, "SwitchyardCabinetDoor_%d" % bay, Vector3(x, 1.2, -27.15), Vector3(2.5, 1.7, 0.08), steel)
    for x in [34.0, 43.0, 52.0]:
        _box(self, "SwitchyardGantryLegA_%.0f" % x, Vector3(x, 5.0, -36), Vector3(0.18, 10, 0.18), steel)
        _box(self, "SwitchyardGantryLegB_%.0f" % x, Vector3(x, 5.0, -26), Vector3(0.18, 10, 0.18), steel)
        _box(self, "SwitchyardGantryBeam_%.0f" % x, Vector3(x, 10.0, -31), Vector3(0.18, 0.18, 10), yellow)
    _add_interactive_monitor(Vector3(43, 2.5, -22.0), "turbine", "SWITCHYARD GRID TERMINAL", "Fictional electrical export and breaker status.", screen)

    # Environmental monitoring huts and weather mast at the site boundary.
    for i in range(3):
        var x := -34.0 + i * 34.0
        _box(self, "MonitoringKiosk_%d" % i, Vector3(x, 1.2, 39), Vector3(2.2, 2.4, 2.0), white)
        _box(self, "MonitoringKioskWindow_%d" % i, Vector3(x, 1.35, 37.97), Vector3(1.1, 0.8, 0.04), blue)
    _cylinder(self, "WeatherMast", Vector3(60, 8.0, 36), 0.12, 16.0, steel)
    for level in range(4):
        _box(self, "WeatherMastSensor_%d" % level, Vector3(60, 3.0 + level * 3.2, 36), Vector3(1.3, 0.12, 0.12), yellow)

    # Raw-water intake channel, screened headworks and outfall basin.
    _box(self, "IntakeChannelWater", Vector3(-67, -0.12, -31), Vector3(12, 0.18, 36), blue)
    _box(self, "IntakeChannelWallA", Vector3(-73.2, 0.8, -31), Vector3(0.35, 1.8, 36), concrete)
    _box(self, "IntakeChannelWallB", Vector3(-60.8, 0.8, -31), Vector3(0.35, 1.8, 36), concrete)
    _box(self, "IntakeHeadworks", Vector3(-67, 1.7, -12), Vector3(11, 3.4, 5), steel, true)
    for bar in range(13):
        _box(self, "IntakeScreenBar_%d" % bar, Vector3(-72.0 + bar * 0.83, 1.8, -9.35), Vector3(0.07, 2.8, 0.08), dark)
    _box(self, "OutfallBasinWater", Vector3(66, -0.1, -5), Vector3(12, 0.16, 34), blue)
    _box(self, "OutfallWallA", Vector3(59.8, 0.7, -5), Vector3(0.35, 1.5, 34), concrete)
    _box(self, "OutfallWallB", Vector3(72.2, 0.7, -5), Vector3(0.35, 1.5, 34), concrete)
    _pipe_between(self, "OutfallHeader", Vector3(50, 2.8, 5), Vector3(66, 2.8, 5), 0.42, blue)

    # Firewater storage and pump compound.
    _box(self, "FirewaterCompoundSlab", Vector3(-67, 0.1, 15), Vector3(14, 0.25, 13), dark, true)
    for tank in range(2):
        var tx := -70.5 + tank * 7.0
        _cylinder(self, "FirewaterTank_%d" % tank, Vector3(tx, 3.2, 14), 2.5, 6.2, red)
        _cylinder(self, "FirewaterTankRoof_%d" % tank, Vector3(tx, 6.4, 14), 2.55, 0.2, steel)
    _box(self, "FirewaterPumpShelter", Vector3(-67, 1.5, 23), Vector3(9, 3, 4), blue, true)
    for pump in range(2):
        _cylinder(self, "FirewaterPump_%d" % pump, Vector3(-69 + pump * 4, 1.0, 22), 0.55, 1.4, yellow)

    # HVAC plant, chillers, air receivers and service manifolds.
    _box(self, "HVACYardSlab", Vector3(62, 0.1, 22), Vector3(18, 0.25, 12), dark, true)
    for chiller in range(3):
        var cx := 56.0 + chiller * 6.0
        _box(self, "HVACChiller_%d" % chiller, Vector3(cx, 1.5, 20), Vector3(4.4, 2.8, 4.0), blue)
        for fan in range(2):
            _cylinder(self, "HVACFan_%d_%d" % [chiller, fan], Vector3(cx - 0.9 + fan * 1.8, 3.0, 20), 0.62, 0.18, steel)
    for receiver in range(2):
        _cylinder(self, "CompressedAirReceiver_%d" % receiver, Vector3(56 + receiver * 5, 2.0, 31), 0.9, 3.8, white)
        _cylinder(self, "AirReceiverTop_%d" % receiver, Vector3(56 + receiver * 5, 4.0, 31), 0.95, 0.18, yellow)

    # Administration, training, canteen and parking facilities.
    _box(self, "AdministrationBuilding", Vector3(-27, 2.6, 39), Vector3(20, 5.0, 12), blue, true)
    _box(self, "AdministrationRoof", Vector3(-27, 5.2, 39), Vector3(20.5, 0.3, 12.5), dark)
    for window in range(6):
        _box(self, "AdministrationWindow_%d" % window, Vector3(-35 + window * 3.2, 3.2, 32.92), Vector3(2.0, 1.4, 0.06), white)
    _box(self, "TrainingCenter", Vector3(26, 2.2, 43), Vector3(14, 4.2, 9), green, true)
    _box(self, "TrainingCenterRoof", Vector3(26, 4.4, 43), Vector3(14.5, 0.3, 9.5), dark)
    _box(self, "CanteenBuilding", Vector3(46, 2.0, 43), Vector3(13, 3.8, 8), orange, true)
    _box(self, "CanteenRoof", Vector3(46, 4.0, 43), Vector3(13.5, 0.3, 8.5), dark)
    _box(self, "StaffParking", Vector3(-29, 0.02, 54), Vector3(34, 0.12, 10), dark)
    for slot in range(8):
        var sx := -44.0 + slot * 4.1
        _box(self, "ParkingLine_%d" % slot, Vector3(sx, 0.1, 54), Vector3(0.08, 0.025, 8.5), white)
        if slot % 2 == 0:
            _box(self, "ParkedServiceVehicle_%d" % slot, Vector3(sx + 1.6, 0.7, 54), Vector3(2.4, 1.2, 4.2), blue)

    # Internal service road spur and rail-side freight platform.
    _box(self, "FreightPlatform", Vector3(65, 0.15, 42), Vector3(22, 0.3, 7), concrete)
    for rail in range(2):
        _pipe_between(self, "FreightRail_%d" % rail, Vector3(54, 0.3, 39 + rail * 5), Vector3(76, 0.3, 39 + rail * 5), 0.09, steel)
    for sleeper in range(12):
        _box(self, "RailSleeper_%d" % sleeper, Vector3(54 + sleeper * 2, 0.15, 41), Vector3(0.25, 0.16, 7), dark)

    # Road markings and labeled directory pylons help players navigate.
    var directory := Label3D.new()
    directory.name = "SiteDirectoryLabel"
    directory.text = "NORTHSTAR STATION\nREACTOR ISLAND  •  TURBINE HALL\nWATER SERVICES  •  SWITCHYARD\nWORKSHOPS  •  EMERGENCY SERVICES"
    directory.position = Vector3(0, 4.5, 35)
    directory.font_size = 32
    directory.pixel_size = 0.012
    directory.modulate = Color(0.85, 0.95, 1.0)
    add_child(directory)


func _add_interactive_monitor(pos: Vector3, station: String, title: String, description: String, screen_material: Material) -> void:
    var monitor := Node3D.new()
    monitor.name = "InteractiveMonitor_" + station
    monitor.position = pos
    add_child(monitor)
    var bezel := _box(monitor, "MonitorBezel", Vector3.ZERO, Vector3(1.48,1.02,0.18), _mat(Color(0.025,0.035,0.04),0.55,0.25))
    var display := _box(monitor, "Display", Vector3(0,0,-0.105), Vector3(1.32,0.84,0.025), screen_material)
    var stand := _box(monitor, "MonitorStand", Vector3(0,-0.62,0.04), Vector3(0.18,0.28,0.18), steel)
    var screen_script = load("res://scripts/ui/InteractiveScreen.gd")
    var area := Area3D.new()
    area.set_script(screen_script)
    area.position = Vector3(0,0,-0.02)
    area.set("station_id", station)
    area.set("screen_title", title)
    area.set("screen_description", description)
    monitor.add_child(area)

func _add_steam(pos: Vector3) -> void:
    var particles := GPUParticles3D.new()
    particles.position = pos
    particles.amount = 36
    particles.lifetime = 5.0
    particles.emitting = true
    var process := ParticleProcessMaterial.new()
    process.direction = Vector3(0,1,0)
    process.initial_velocity_min = 0.35
    process.initial_velocity_max = 1.1
    process.gravity = Vector3(0,0.12,0)
    process.scale_min = 0.25
    process.scale_max = 0.75
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
    process.emission_sphere_radius = 1.8
    particles.process_material = process
    var mesh := SphereMesh.new()
    mesh.radius = 0.42
    mesh.height = 0.84
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.82,0.88,0.9,0.16)
    mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    mesh.material = mat
    particles.draw_pass_1 = mesh
    add_child(particles)
    steam_emitters.append(particles)

func _process(delta: float) -> void:
    for rotor in turbine_rotors:
        rotor.rotate_y(delta * 4.0)

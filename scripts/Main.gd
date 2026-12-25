extends Node3D

const SIM_SCRIPT = preload("res://scripts/systems/PlantSimulation.gd")
const WORLD_SCRIPT = preload("res://scripts/world/World.gd")
const PLAYER_SCRIPT = preload("res://scripts/player/Player.gd")
const GUIDEBOOK_DATA = preload("res://scripts/data/GuidebookData.gd")

var sim: PlantSimulation
var player: CharacterBody3D
var hud: CanvasLayer
var stats_label: Label
var log_label: RichTextLabel
var mission_label: Label
var alert_panel: PanelContainer
var power_slider: HSlider
var mobile_controls: HBoxContainer
var is_panel_open := false
var station_panel: PanelContainer
var station_content: VBoxContainer
var station_title: Label
var station_status: Label
var station_page := "OVERVIEW"
var station_pages := ["OVERVIEW", "REACTOR", "COOLING", "GRID", "SERVICES", "DIAGNOSTICS", "MAINTENANCE", "CAREER"]
var guidebook_panel: PanelContainer
var guidebook_body: RichTextLabel
var guidebook_chapters: Array = []
var guidebook_open := false

func _ready() -> void:
    sim = SIM_SCRIPT.new()
    sim.name = "PlantSimulation"
    add_child(sim)
    var world = WORLD_SCRIPT.new()
    world.name = "PlantWorld"
    add_child(world)
    _make_player()
    _build_ui()
    sim.state_changed.connect(_refresh_ui)
    sim.event_logged.connect(_refresh_log)
    sim.mission_changed.connect(_refresh_ui)
    _refresh_ui()

func _make_player() -> void:
    player = PLAYER_SCRIPT.new()
    player.position = Vector3(-20,1,8)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.height = 1.8
    shape.radius = 0.35
    collision.shape = shape
    player.add_child(collision)
    add_child(player)
    player.interact_requested.connect(_on_player_interact)

func _button(text: String, callback: Callable, parent: Container, wide := false) -> Button:
    var b := Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(150 if wide else 120,48)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.pressed.connect(callback)
    parent.add_child(b)
    return b

func _build_ui() -> void:
    hud = CanvasLayer.new()
    hud.layer = 5
    add_child(hud)
    var root := Control.new()
    root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.add_child(root)

    var top := PanelContainer.new()
    top.set_anchors_preset(Control.PRESET_TOP_WIDE)
    top.offset_bottom = 112
    root.add_child(top)
    var top_row := HBoxContainer.new()
    top_row.add_theme_constant_override("separation",18)
    top.add_child(top_row)
    var title := Label.new()
    title.text = "NORTHSTAR  |  NUCLEAR GENERATION SIMULATOR"
    title.add_theme_font_size_override("font_size",20)
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top_row.add_child(title)
    var guide_button := Button.new()
    guide_button.text = "FIELD GUIDE  [?]"
    guide_button.custom_minimum_size = Vector2(150, 48)
    guide_button.pressed.connect(_toggle_guidebook)
    top_row.add_child(guide_button)
    stats_label = Label.new()
    stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    top_row.add_child(stats_label)

    var left := PanelContainer.new()
    left.position = Vector2(18,132)
    left.custom_minimum_size = Vector2(330,300)
    root.add_child(left)
    var left_col := VBoxContainer.new()
    left.add_child(left_col)
    var heading := Label.new()
    heading.text = "UNIT CONTROL"
    heading.add_theme_font_size_override("font_size",20)
    left_col.add_child(heading)
    var p_label := Label.new()
    p_label.text = "Reactor demand"
    left_col.add_child(p_label)
    power_slider = HSlider.new()
    power_slider.min_value = 0
    power_slider.max_value = 1
    power_slider.step = 0.01
    power_slider.value = sim.reactor_power
    power_slider.value_changed.connect(func(v): sim.set_reactor_power(v))
    left_col.add_child(power_slider)
    _button("ENGAGE EMERGENCY COOLING",sim.toggle_emergency_cooling,left_col,true)
    _button("REACTOR SCRAM",sim.trip_reactor,left_col,true)
    _button("RESET TRIP",sim.reset_trip,left_col,true)
    _button("ACKNOWLEDGE INCIDENT",sim.acknowledge_incident,left_col,true)

    var right := PanelContainer.new()
    right.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
    right.position.y = 132
    right.offset_left = -340
    right.offset_bottom = -145
    root.add_child(right)
    var right_col := VBoxContainer.new()
    right.add_child(right_col)
    var systems := Label.new()
    systems.text = "SYSTEMS & MAINTENANCE"
    systems.add_theme_font_size_override("font_size",18)
    right_col.add_child(systems)
    _button("Repair cooling pump  -250",func(): sim.repair_system("pump"),right_col,true)
    _button("Repair turbine  -250",func(): sim.repair_system("turbine"),right_col,true)
    _button("Service condenser  -250",func(): sim.repair_system("condenser"),right_col,true)
    _button("Restore grid connection",sim.restore_grid,right_col,true)
    _button("Toggle grid breaker",func(): sim.grid_connected = not sim.grid_connected; sim.log_event("Grid breaker toggled."),right_col,true)

    var bottom := PanelContainer.new()
    bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    bottom.offset_top = -132
    root.add_child(bottom)
    var bottom_col := VBoxContainer.new()
    bottom.add_child(bottom_col)
    mission_label = Label.new()
    mission_label.text = "MISSION"
    bottom_col.add_child(mission_label)
    log_label = RichTextLabel.new()
    log_label.fit_content = false
    log_label.custom_minimum_size.y = 72
    log_label.scroll_following = true
    bottom_col.add_child(log_label)

    alert_panel = PanelContainer.new()
    alert_panel.set_anchors_preset(Control.PRESET_CENTER)
    alert_panel.position = Vector2(-190,-85)
    alert_panel.custom_minimum_size = Vector2(380,170)
    alert_panel.visible = false
    root.add_child(alert_panel)
    var alert_col := VBoxContainer.new()
    alert_panel.add_child(alert_col)
    var alert_title := Label.new()
    alert_title.text = "SIMULATED PLANT EVENT"
    alert_col.add_child(alert_title)
    var alert_text := Label.new()
    alert_text.name = "AlertText"
    alert_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    alert_col.add_child(alert_text)
    _button("ACKNOWLEDGE",func(): sim.acknowledge_incident(); alert_panel.visible=false,alert_col,true)

    # Interactive in-world station display. Every tab and control is a real
    # Godot UI control and updates the shared simulation state.
    station_panel = PanelContainer.new()
    station_panel.set_anchors_preset(Control.PRESET_CENTER)
    station_panel.position = Vector2(-360,-260)
    station_panel.custom_minimum_size = Vector2(720,520)
    station_panel.visible = false
    station_panel.z_index = 20
    root.add_child(station_panel)
    var station_outer := VBoxContainer.new()
    station_outer.add_theme_constant_override("separation",10)
    station_panel.add_child(station_outer)
    var station_header := HBoxContainer.new()
    station_outer.add_child(station_header)
    station_title = Label.new()
    station_title.text = "NORTHSTAR / INTERACTIVE OPERATOR TERMINAL"
    station_title.add_theme_font_size_override("font_size",20)
    station_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    station_header.add_child(station_title)
    var close_station := Button.new()
    close_station.text = "CLOSE  ✕"
    close_station.pressed.connect(_close_station)
    station_header.add_child(close_station)
    var tabs := HBoxContainer.new()
    station_outer.add_child(tabs)
    for page in station_pages:
        var tab := Button.new()
        tab.text = page
        tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        tab.pressed.connect(func(): _show_station_page(page))
        tabs.add_child(tab)
    station_status = Label.new()
    station_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    station_outer.add_child(station_status)
    var separator := HSeparator.new()
    station_outer.add_child(separator)
    station_content = VBoxContainer.new()
    station_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    station_outer.add_child(station_content)
    _show_station_page("OVERVIEW")
    _build_guidebook(root)

    # Touch-friendly controls are intentionally simple; touch-drag on the right
    # side of the screen rotates the view.
    if OS.has_feature("mobile"):
        var touch_row := HBoxContainer.new()
        touch_row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
        touch_row.position = Vector2(18,-190)
        touch_row.size = Vector2(330,54)
        root.add_child(touch_row)
        _touch_button("◀", "move_left", touch_row)
        _touch_button("▲", "move_forward", touch_row)
        _touch_button("▼", "move_back", touch_row)
        _touch_button("▶", "move_right", touch_row)

    var interact_button := Button.new()
    interact_button.text = "INTERACT  [E]"
    interact_button.custom_minimum_size = Vector2(160,54)
    interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    interact_button.position = Vector2(-180,-225)
    interact_button.pressed.connect(player.interact)
    root.add_child(interact_button)

    var hint := Label.new()
    hint.text = "WASD / left touch joystick: Move  |  Mouse / right drag: Look  |  E: Interact"
    hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
    hint.position = Vector2(-410,-160)
    hint.size = Vector2(400,24)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    root.add_child(hint)

func _touch_button(caption: String, action: String, parent: Container) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(68,52)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.button_down.connect(func(): Input.action_press(action))
    b.button_up.connect(func(): Input.action_release(action))
    parent.add_child(b)

func _refresh_ui() -> void:
    if not is_instance_valid(stats_label):
        return
    stats_label.text = "OUTPUT %d%% | CORE %.0f K | COOLANT %d%% | PRESSURE %.1f | CREDITS %d" % [roundi(sim.grid_output*100),sim.core_temperature,roundi(sim.coolant_flow*100),sim.primary_pressure,sim.credits]
    var m := "All career missions completed."
    if sim.selected_mission < sim.missions.size():
        var data: Dictionary = sim.missions[sim.selected_mission]
        m = "%s — %s  (target %d%% output)" % [data.title,data.brief,roundi(data.target*100)]
    mission_label.text = "CAREER: " + m
    power_slider.set_value_no_signal(sim.reactor_power)
    if sim.incident_active:
        alert_panel.visible = true
        alert_panel.get_node("VBoxContainer/AlertText").text = sim.incident_name + " requires operator attention."
    elif alert_panel.visible and not sim.incident_active:
        alert_panel.visible = false

func _refresh_log(_message: String) -> void:
    var out := ""
    for line in sim.log_lines:
        out += line + "\n"
    log_label.text = out


func _on_player_interact(_target: Object) -> void:
    if is_panel_open:
        _close_station()
        return
    if _target is Area3D and _target.has_meta("station_id"):
        var station := str(_target.get_meta("station_id"))
        var page := "OVERVIEW"
        match station:
            "overview": page = "OVERVIEW"
            "cooling": page = "COOLING"
            "turbine": page = "GRID"
            "diagnostics": page = "DIAGNOSTICS"
            "maintenance": page = "MAINTENANCE"
            "career": page = "CAREER"
            "services": page = "SERVICES"
        _open_station("NORTHSTAR / " + str(_target.get_meta("screen_title")))
        _show_station_page(page)
        sim.log_event("Interactive terminal opened: " + str(_target.get_meta("screen_title")))
        return
    sim.log_event("Aim at a lit control-room monitor and press INTERACT / E to open its interactive terminal.")

func _open_station(title_text: String) -> void:
    is_panel_open = true
    player.set("controls_locked", true)
    station_title.text = title_text
    station_panel.visible = true
    _show_station_page(station_page)
    if OS.has_feature("mobile"):
        # Keep touch input available for the operator terminal.
        pass
    else:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _close_station() -> void:
    is_panel_open = false
    player.set("controls_locked", false)
    guidebook_open = false
    if is_instance_valid(guidebook_panel):
        guidebook_panel.visible = false
    station_panel.visible = false
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _clear_station_content() -> void:
    for child in station_content.get_children():
        child.queue_free()

func _station_label(text_value: String, large := false) -> Label:
    var label := Label.new()
    label.text = text_value
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    if large:
        label.add_theme_font_size_override("font_size",18)
    station_content.add_child(label)
    return label

func _station_button(caption: String, action: Callable) -> Button:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size.y = 44
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.pressed.connect(func():
        action.call()
        _show_station_page(station_page)
    )
    station_content.add_child(button)
    return button

func _show_station_page(page: String) -> void:
    station_page = page
    if not is_instance_valid(station_content):
        return
    _clear_station_content()
    station_status.text = "LIVE SIMULATION  •  %s  •  CREDITS %d" % [
        "TRIP LATCHED" if sim.reactor_tripped else "UNIT AVAILABLE",
        sim.credits
    ]
    match page:
        "OVERVIEW":
            _station_label("UNIT SYNOPTIC",true)
            _station_label("Electrical export: %d%%" % roundi(sim.grid_output*100))
            _station_label("Reactor demand: %d%%" % roundi(sim.reactor_power*100))
            _station_label("Core temperature: %.1f K" % sim.core_temperature)
            _station_label("Primary pressure: %.2f (game units)" % sim.primary_pressure)
            _station_label("Coolant circulation: %d%%" % roundi(sim.coolant_flow*100))
            _station_label("Turbine condition: %d%%" % roundi(sim.turbine_health*100))
            _station_label("Containment condition: %d%%" % roundi(sim.containment_integrity*100))
            _station_button("OPEN REACTOR DISPLAY",func(): _show_station_page("REACTOR"))
            _station_button("OPEN COOLING DISPLAY",func(): _show_station_page("COOLING"))
        "REACTOR":
            _station_label("REACTOR SIMULATION DISPLAY",true)
            _station_label("Demand control is a fictional gameplay variable, not a real operating setpoint.")
            _station_label("Current demand: %d%%" % roundi(sim.reactor_power*100))
            var slider := HSlider.new()
            slider.min_value = 0.0
            slider.max_value = 1.0
            slider.step = 0.01
            slider.value = sim.reactor_power
            slider.value_changed.connect(func(value): sim.set_reactor_power(value))
            station_content.add_child(slider)
            _station_button("SIMULATED REACTOR TRIP",sim.trip_reactor)
            _station_button("RESET GAME TRIP",sim.reset_trip)
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))
        "COOLING":
            _station_label("COOLING SYSTEM STATUS",true)
            _station_label("Circulation: %d%%" % roundi(sim.coolant_flow*100))
            _station_label("Pump condition: %d%%" % roundi(sim.pump_health*100))
            _station_label("Emergency cooling: %s" % ("ACTIVE" if sim.emergency_cooling else "STANDBY"))
            _station_button("TOGGLE SIMULATED EMERGENCY COOLING",sim.toggle_emergency_cooling)
            _station_button("MAINTENANCE: COOLING PUMP  (-250)",func(): sim.repair_system("pump"))
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))
        "GRID":
            _station_label("ELECTRICAL GRID DISPLAY",true)
            _station_label("Generator output: %d%%" % roundi(sim.grid_output*100))
            _station_label("Grid connection: %s" % ("CONNECTED" if sim.grid_connected else "DISCONNECTED"))
            _station_label("Condenser performance: %d%%" % roundi(sim.condenser_vacuum*100))
            _station_button("TOGGLE GRID BREAKER",func():
                sim.grid_connected = not sim.grid_connected
                sim.log_event("Grid breaker toggled from interactive terminal.")
                _show_station_page("GRID"))
            _station_button("RESTORE GRID CONNECTION",sim.restore_grid)
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))
        "SERVICES":
            _station_label("SITE SERVICES OVERVIEW",true)
            _station_label("Standby power: %s" % ("AVAILABLE" if sim.backup_power_available else "UNAVAILABLE"))
            _station_label("Water services: %s" % ("ONLINE" if sim.water_services_online else "OFFLINE"))
            _station_label("Building HVAC: %s" % ("ONLINE" if sim.hvac_online else "OFFLINE"))
            _station_label("Firewater service: %s" % ("AVAILABLE" if sim.firewater_available else "UNAVAILABLE"))
            _station_button("TOGGLE STANDBY POWER STATUS",func(): sim.toggle_site_service("backup"))
            _station_button("TOGGLE WATER SERVICES",func(): sim.toggle_site_service("water"))
            _station_button("TOGGLE BUILDING HVAC",func(): sim.toggle_site_service("hvac"))
            _station_button("TOGGLE FIREWATER SERVICE",func(): sim.toggle_site_service("firewater"))
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))
        "MAINTENANCE":
            _station_label("MAINTENANCE WORK ORDERS",true)
            _station_label("Available credits: %d" % sim.credits)
            _station_label("Cooling pump health: %d%%" % roundi(sim.pump_health*100))
            _station_label("Turbine health: %d%%" % roundi(sim.turbine_health*100))
            _station_label("Condenser performance: %d%%" % roundi(sim.condenser_vacuum*100))
            _station_button("SERVICE COOLING PUMP  (-250)",func(): sim.repair_system("pump"))
            _station_button("SERVICE TURBINE  (-250)",func(): sim.repair_system("turbine"))
            _station_button("SERVICE CONDENSER  (-250)",func(): sim.repair_system("condenser"))
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))
        "DIAGNOSTICS":
            _station_label("LIVE PLANT DIAGNOSTICS",true)
            _station_label("Pump condition: %d%%" % roundi(sim.pump_health*100))
            _station_label("Turbine condition: %d%%" % roundi(sim.turbine_health*100))
            _station_label("Condenser performance: %d%%" % roundi(sim.condenser_vacuum*100))
            _station_label("Containment condition: %d%%" % roundi(sim.containment_integrity*100))
            _station_label("Active event: %s" % (sim.incident_name if sim.incident_active else "NONE"))
            _station_button("ACKNOWLEDGE SIMULATED EVENT",sim.acknowledge_incident)
            _station_button("VIEW EVENT LOG",func():
                _station_label("RECENT EVENT LOG",true)
                for entry in sim.log_lines:
                    _station_label(entry))
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))
        "CAREER":
            _station_label("CAREER / SHIFT OBJECTIVES",true)
            _station_label("Shift duration: %02d:%02d" % [int(sim.elapsed/60),int(sim.elapsed)%60])
            _station_label("Credits: %d" % sim.credits)
            _station_label("Reputation: %d / 100" % sim.reputation)
            if sim.selected_mission < sim.missions.size():
                var objective: Dictionary = sim.missions[sim.selected_mission]
                _station_label("Current mission: %s" % objective.title)
                _station_label(objective.brief)
                _station_label("Target output: %d%%" % roundi(objective.target*100))
                _station_label("Reward: %d credits" % objective.reward)
            else:
                _station_label("All career objectives completed.")
            _station_button("BACK TO OVERVIEW",func(): _show_station_page("OVERVIEW"))

func _build_guidebook(root: Control) -> void:
    guidebook_chapters = GUIDEBOOK_DATA.chapters()
    guidebook_panel = PanelContainer.new()
    guidebook_panel.name = "InGameFieldGuide"
    guidebook_panel.set_anchors_preset(Control.PRESET_CENTER)
    guidebook_panel.position = Vector2(-470, -310)
    guidebook_panel.custom_minimum_size = Vector2(940, 620)
    guidebook_panel.visible = false
    guidebook_panel.z_index = 30
    root.add_child(guidebook_panel)

    var outer := VBoxContainer.new()
    outer.add_theme_constant_override("separation", 10)
    guidebook_panel.add_child(outer)
    var header := HBoxContainer.new()
    outer.add_child(header)
    var heading := Label.new()
    heading.text = "NORTHSTAR FIELD GUIDE  |  FACILITY ENCYCLOPEDIA"
    heading.add_theme_font_size_override("font_size", 20)
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(heading)
    var close := Button.new()
    close.text = "CLOSE  ✕"
    close.pressed.connect(_toggle_guidebook)
    header.add_child(close)

    var split := HBoxContainer.new()
    split.size_flags_vertical = Control.SIZE_EXPAND_FILL
    outer.add_child(split)
    var nav_scroll := ScrollContainer.new()
    nav_scroll.custom_minimum_size.x = 285
    nav_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    split.add_child(nav_scroll)
    var nav := VBoxContainer.new()
    nav.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    nav_scroll.add_child(nav)
    for chapter in guidebook_chapters:
        var chapter_button := Button.new()
        chapter_button.text = str(chapter.title)
        chapter_button.custom_minimum_size.y = 42
        chapter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        chapter_button.pressed.connect(func(): _show_guidebook_chapter(str(chapter.id)))
        nav.add_child(chapter_button)

    var content_col := VBoxContainer.new()
    content_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
    split.add_child(content_col)
    guidebook_body = RichTextLabel.new()
    guidebook_body.bbcode_enabled = true
    guidebook_body.fit_content = false
    guidebook_body.scroll_active = true
    guidebook_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    guidebook_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content_col.add_child(guidebook_body)
    var actions := HBoxContainer.new()
    content_col.add_child(actions)
    var open_terminal := Button.new()
    open_terminal.text = "OPEN RELATED INTERACTIVE TERMINAL"
    open_terminal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    open_terminal.pressed.connect(_open_guidebook_terminal)
    actions.add_child(open_terminal)
    var start_hint := Label.new()
    start_hint.text = "Tip: Explore the site and use INTERACT / E at highlighted screens."
    start_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    content_col.add_child(start_hint)
    _show_guidebook_chapter("site")

func _show_guidebook_chapter(chapter_id: String) -> void:
    for chapter in guidebook_chapters:
        if str(chapter.id) == chapter_id:
            guidebook_body.clear()
            guidebook_body.append_text("[font_size=22][b]%s[/b][/font_size]\n\n" % str(chapter.title))
            guidebook_body.append_text("[color=#8bc6d9]AREA: %s[/color]\n\n" % str(chapter.area))
            guidebook_body.append_text(str(chapter.body))
            guidebook_body.append_text("\n\n[color=#d7b66a]RELATED TERMINAL: %s[/color]" % str(chapter.terminal))
            guidebook_body.set_meta("terminal_page", str(chapter.terminal))
            return

func _open_guidebook_terminal() -> void:
    var target_page := str(guidebook_body.get_meta("terminal_page", "OVERVIEW"))
    guidebook_panel.visible = false
    guidebook_open = false
    station_panel.visible = true
    is_panel_open = true
    _show_station_page(target_page)
    station_title.text = "NORTHSTAR / %s" % target_page

func _toggle_guidebook() -> void:
    if guidebook_open:
        guidebook_panel.visible = false
        guidebook_open = false
        is_panel_open = false
        player.set("controls_locked", false)
        if not OS.has_feature("mobile"):
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        return
    station_panel.visible = false
    guidebook_panel.visible = true
    guidebook_open = true
    is_panel_open = true
    player.set("controls_locked", true)
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(_delta: float) -> void:
    if is_panel_open and is_instance_valid(station_status):
        station_status.text = "LIVE SIMULATION  •  %s  •  OUTPUT %d%%  •  CREDITS %d" % [
            "TRIP LATCHED" if sim.reactor_tripped else "UNIT AVAILABLE",
            roundi(sim.grid_output*100),
            sim.credits
        ]

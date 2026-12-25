extends Node
class_name PlantSimulation

signal state_changed
signal event_logged(message: String)
signal mission_changed

# Fictional, game-only plant model. Values are abstracted gameplay variables,
# not engineering guidance or real-world operating setpoints.
var elapsed := 0.0
var reactor_power := 0.18
var core_temperature := 310.0
var primary_pressure := 15.2
var coolant_flow := 0.82
var turbine_speed := 0.0
var grid_output := 0.0
var condenser_vacuum := 0.92
var containment_integrity := 1.0
var emergency_cooling := false
var reactor_tripped := false
var grid_connected := true
var backup_power_available := true
var water_services_online := true
var hvac_online := true
var firewater_available := true
var pump_health := 1.0
var turbine_health := 1.0
var credits := 2500
var reputation := 50
var selected_mission := 0
var mission_progress := 0.0
var incident_timer := 0.0
var incident_active := false
var incident_name := ""
var log_lines: Array[String] = []
var speed_multiplier := 1.0

var missions := [
    {"title":"First Synchronization", "brief":"Bring the simulated unit online and establish stable grid output.", "target":0.55, "reward":500},
    {"title":"Stable Operations", "brief":"Maintain steady generation while keeping plant systems healthy.", "target":0.80, "reward":850},
    {"title":"Storm Response", "brief":"Respond to a simulated grid disturbance and restore stable export.", "target":0.65, "reward":1200},
    {"title":"Reliability Challenge", "brief":"Complete a shift without allowing equipment condition to deteriorate.", "target":0.90, "reward":1800}
]

func _ready() -> void:
    log_event("Shift started. Unit status: OFFLINE / SIMULATION.")
    log_event("Training reminder: all plant values are fictional gameplay abstractions.")

func _process(delta: float) -> void:
    var dt := delta * speed_multiplier
    elapsed += dt
    _simulate(dt)
    _check_incidents(dt)
    _check_mission()
    state_changed.emit()

func _simulate(dt: float) -> void:
    var desired_power := 0.0 if reactor_tripped else reactor_power
    var cooling_effect := coolant_flow * (1.0 if emergency_cooling else 0.72)
    core_temperature += (desired_power * 18.0 - cooling_effect * 8.5) * dt
    core_temperature = clamp(core_temperature, 285.0, 900.0)
    primary_pressure = clamp(14.0 + reactor_power * 2.5 - (core_temperature - 310.0) * 0.003, 8.0, 22.0)
    var turbine_target := desired_power * condenser_vacuum * turbine_health
    turbine_speed = move_toward(turbine_speed, turbine_target, dt * 0.12)
    grid_output = turbine_speed * (1.0 if grid_connected else 0.0)
    if not reactor_tripped and core_temperature > 520.0:
        containment_integrity = max(0.0, containment_integrity - dt * 0.0008)
    if pump_health < 0.45:
        coolant_flow = min(coolant_flow, pump_health + 0.15)
    if reactor_tripped:
        reactor_power = move_toward(reactor_power, 0.0, dt * 0.035)
    mission_progress = max(mission_progress, grid_output)

func _check_incidents(dt: float) -> void:
    if incident_active:
        incident_timer += dt
        return
    # Random equipment events are deliberately rare and clearly signposted.
    if elapsed > 90.0 and randf() < dt * 0.0012:
        incident_active = true
        incident_timer = 0.0
        incident_name = ["Cooling pump vibration","Grid frequency disturbance","Condenser performance drop"].pick_random()
        log_event("ALERT: %s detected. Review the systems panel." % incident_name)

func _check_mission() -> void:
    if selected_mission >= missions.size():
        return
    var target: float = missions[selected_mission]["target"]
    if grid_output >= target and elapsed > 30.0:
        var reward: int = missions[selected_mission]["reward"]
        credits += reward
        reputation = min(100, reputation + 4)
        log_event("MISSION COMPLETE: %s (+%d credits)." % [missions[selected_mission]["title"], reward])
        selected_mission += 1
        mission_changed.emit()

func set_reactor_power(value: float) -> void:
    if reactor_tripped:
        log_event("Power command rejected: reactor trip is latched.")
        return
    reactor_power = clamp(value, 0.0, 1.0)
    log_event("Reactor demand adjusted to %d%%." % roundi(reactor_power * 100.0))

func toggle_emergency_cooling() -> void:
    emergency_cooling = not emergency_cooling
    log_event("Emergency cooling %s." % ("ENGAGED" if emergency_cooling else "STANDBY"))

func trip_reactor() -> void:
    reactor_tripped = true
    reactor_power = 0.0
    log_event("SCRAM initiated. Simulated reactor shutdown sequence active.")

func reset_trip() -> void:
    if core_temperature < 380.0 and not incident_active:
        reactor_tripped = false
        log_event("Trip reset accepted. Unit remains at low demand.")
    else:
        log_event("Trip reset unavailable: simulation conditions not satisfied.")

func repair_system(system: String) -> void:
    if credits < 250:
        log_event("Maintenance denied: insufficient credits.")
        return
    credits -= 250
    match system:
        "pump":
            pump_health = min(1.0, pump_health + 0.25)
            coolant_flow = min(1.0, coolant_flow + 0.2)
        "turbine":
            turbine_health = min(1.0, turbine_health + 0.25)
        "condenser":
            condenser_vacuum = min(1.0, condenser_vacuum + 0.2)
    log_event("%s maintenance completed (-250 credits)." % system.capitalize())

func acknowledge_incident() -> void:
    if not incident_active:
        return
    match incident_name:
        "Cooling pump vibration":
            pump_health = max(0.25, pump_health - 0.08)
        "Grid frequency disturbance":
            grid_connected = false
        "Condenser performance drop":
            condenser_vacuum = max(0.35, condenser_vacuum - 0.18)
    incident_active = false
    incident_timer = 0.0
    log_event("Incident acknowledged. Follow-up maintenance may be required.")

func restore_grid() -> void:
    grid_connected = true
    log_event("Grid connection restored in simulation.")

func toggle_site_service(service: String) -> void:
    match service:
        "backup":
            backup_power_available = not backup_power_available
            log_event("Standby power service %s." % ("AVAILABLE" if backup_power_available else "UNAVAILABLE"))
        "water":
            water_services_online = not water_services_online
            log_event("Water services %s." % ("ONLINE" if water_services_online else "OFFLINE"))
        "hvac":
            hvac_online = not hvac_online
            log_event("Building services / HVAC %s." % ("ONLINE" if hvac_online else "OFFLINE"))
        "firewater":
            firewater_available = not firewater_available
            log_event("Firewater service %s." % ("AVAILABLE" if firewater_available else "UNAVAILABLE"))
    state_changed.emit()

func log_event(message: String) -> void:
    var stamp := "%02d:%02d" % [int(elapsed / 60.0), int(elapsed) % 60]
    log_lines.push_front("[%s] %s" % [stamp, message])
    if log_lines.size() > 30:
        log_lines.pop_back()
    event_logged.emit(message)

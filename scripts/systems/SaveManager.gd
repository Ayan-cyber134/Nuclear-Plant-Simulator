extends Node
class_name SaveManager
const SAVE_PATH := "user://northstar_save.json"
signal save_loaded
signal save_written

func write_save(simulation: Node) -> bool:
    var data := {
        "version": 1,
        "credits": simulation.credits,
        "reputation": simulation.reputation,
        "selected_mission": simulation.selected_mission,
        "elapsed": simulation.elapsed,
        "reactor_power": simulation.reactor_power,
        "pump_health": simulation.pump_health,
        "turbine_health": simulation.turbine_health,
        "condenser_vacuum": simulation.condenser_vacuum,
        "grid_connected": simulation.grid_connected
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_warning("Could not open save file for writing.")
        return false
    file.store_string(JSON.stringify(data, "\t"))
    file.close()
    save_written.emit()
    return true

func read_save(simulation: Node) -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if file == null:
        return false
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("version", 0)) != 1:
        return false
    simulation.credits = int(parsed.get("credits", simulation.credits))
    simulation.reputation = int(parsed.get("reputation", simulation.reputation))
    simulation.selected_mission = clampi(int(parsed.get("selected_mission", 0)), 0, simulation.missions.size())
    simulation.elapsed = maxf(0.0, float(parsed.get("elapsed", 0.0)))
    simulation.reactor_power = clampf(float(parsed.get("reactor_power", 0.18)), 0.0, 1.0)
    simulation.pump_health = clampf(float(parsed.get("pump_health", 1.0)), 0.0, 1.0)
    simulation.turbine_health = clampf(float(parsed.get("turbine_health", 1.0)), 0.0, 1.0)
    simulation.condenser_vacuum = clampf(float(parsed.get("condenser_vacuum", 0.92)), 0.0, 1.0)
    simulation.grid_connected = bool(parsed.get("grid_connected", true))
    save_loaded.emit()
    return true

extends RefCounted
class_name FacilityCatalog

static func entries() -> Array[Dictionary]:
    return [
        {"id":"reactor_island","name":"Reactor island","zone":"Restricted core campus","systems":["Containment building","Reactor gallery","Service platforms","Instrument gallery"],"terminal":"REACTOR","description":"Central landmark containing stylized reactor-island scenery and training displays."},
        {"id":"control","name":"Main control centre","zone":"Operations campus","systems":["Operator consoles","Overview wall","Event log","Training terminal"],"terminal":"DIAGNOSTICS","description":"Central game interface for reviewing abstract simulation status and career objectives."},
        {"id":"turbine","name":"Turbine and generator hall","zone":"Power conversion campus","systems":["Turbine casing","Generator hall","Condenser gallery","Cable bridge"],"terminal":"GRID","description":"Visual representation of the power-conversion area. Rotating equipment is decorative."},
        {"id":"cooling","name":"Cooling-water campus","zone":"Cooling island","systems":["Cooling towers","Pump house","Water headers","Intake basin","Outfall channel"],"terminal":"COOLING","description":"Contains cooling-system scenery and fictional equipment-condition indicators."},
        {"id":"switchyard","name":"Electrical switchyard","zone":"Grid campus","systems":["Transformer bays","Bus structures","Breaker cabinets","Transmission gantries"],"terminal":"GRID","description":"Decorative electrical infrastructure linked to the game's grid-connection variable."},
        {"id":"backup","name":"Standby services building","zone":"Auxiliary campus","systems":["Generator room","Battery-room props","Fuel tank props","Distribution cabinets"],"terminal":"SERVICES","description":"Represents backup services through non-operational scenery and a simple availability flag."},
        {"id":"water","name":"Water services","zone":"Utilities campus","systems":["Filter vessels","Storage tanks","Pump shelter","Pipe bridges"],"terminal":"SERVICES","description":"A visual utility area with a simplified online/offline game state."},
        {"id":"fire","name":"Emergency response station","zone":"Support campus","systems":["Response bay","Alarm mast","Firewater tank","Service lockers"],"terminal":"SERVICES","description":"A fictional support building. It is not a real emergency-response training facility."},
        {"id":"waste","name":"Waste services","zone":"Support campus","systems":["Shielded-package props","Monitoring kiosk","Service bay","Fenced yard"],"terminal":"DIAGNOSTICS","description":"Non-operational scenery only; no radioactive material or waste process is simulated."},
        {"id":"maintenance","name":"Maintenance and stores","zone":"Industrial services","systems":["Workshop","Tool cabinets","Spare-part racks","Crane props","Warehouse"],"terminal":"MAINTENANCE","description":"Career-mode repair hub for abstract equipment condition and credits."},
        {"id":"environment","name":"Environmental monitoring","zone":"Perimeter campus","systems":["Weather mast","Sample kiosk","Boundary lights","Monitoring hut"],"terminal":"SERVICES","description":"Decorative monitoring props; no radiation, dose or release calculations are performed."},
        {"id":"security","name":"Gatehouse and perimeter","zone":"Site boundary","systems":["Gatehouse","Vehicle barrier","Fence line","Lighting"],"terminal":"OVERVIEW","description":"Atmospheric site scenery only; no real security layout or procedures are modeled."}
    ]

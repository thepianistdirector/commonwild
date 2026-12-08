class_name CommonwildVersion
extends RefCounted

const PROJECT_ID: String = "commonwild"
const ENGINE_TARGET: String = "4.7.2"
const SAVE_SCHEMA_VERSION: int = 1
const SIMULATION_TICK_HZ: int = 20


static func summary() -> Dictionary:
	return {
		"project_id": PROJECT_ID,
		"engine_target": ENGINE_TARGET,
		"save_schema_version": SAVE_SCHEMA_VERSION,
		"simulation_tick_hz": SIMULATION_TICK_HZ,
	}

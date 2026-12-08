extends "res://tests/test_case.gd"

const VersionScript = preload("res://sim/version.gd")
const TestCaseScript = preload("res://tests/test_case.gd")


func test_project_version_constants() -> void:
	var info: Dictionary = VersionScript.summary()
	assert_eq(info.get("project_id", ""), "commonwild", "project_id")
	assert_eq(info.get("engine_target", ""), "4.7.2", "engine_target")
	assert_eq(info.get("save_schema_version", 0), 1, "save_schema_version")
	assert_eq(info.get("simulation_tick_hz", 0), 20, "simulation_tick_hz")


func test_assertion_helper_records_failures() -> void:
	var probe = TestCaseScript.new()
	probe.assert_eq(1, 2, "intentional mismatch")
	assert_true(probe.has_failures(), "probe must record mismatch failure")
	assert_eq(probe.get_failures().size(), 1, "exactly one failure recorded")

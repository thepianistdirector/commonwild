extends "res://tests/test_case.gd"

## CI fixture, outside default discovery: a runtime error must fail the run.


func test_null_dereference_fails_the_run() -> void:
	var missing: Object = null
	missing.call("anything")

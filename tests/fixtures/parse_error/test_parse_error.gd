extends "res://tests/test_case.gd"

## CI fixture, outside default discovery: a suite that does not parse must
## fail the run with exit code 1, not hang the runner.


func test_never_runs() -> void
	assert_true(true)

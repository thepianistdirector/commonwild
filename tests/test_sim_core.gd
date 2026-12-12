extends "res://tests/test_case.gd"

const SettlementScript = preload("res://sim/settlement.gd")
const ProcessorScript = preload("res://sim/command_processor.gd")
const Reasons = preload("res://sim/reasons.gd")


func _cmd(player: String, seq: int, action: String, extra: Dictionary = {}) -> Dictionary:
	var c: Dictionary = {"player": player, "seq": seq, "action": action}
	c.merge(extra)
	return c


func _first_source_cell(state, kind: String) -> Vector2i:
	var keys: Array = state.sources.keys()
	keys.sort()
	for key in keys:
		if state.sources[key]["kind"] == kind:
			return SettlementScript.cell_from_key(key)
	return Vector2i(-1, -1)


func _first_free_cell(state) -> Vector2i:
	for y in range(SettlementScript.HEIGHT):
		for x in range(SettlementScript.WIDTH):
			var cell := Vector2i(x, y)
			if state.is_free(cell):
				return cell
	return Vector2i(-1, -1)


func _scripted_session(seed_value: int) -> Array:
	var state = SettlementScript.new(seed_value)
	var results: Array = []
	results.append(ProcessorScript.apply(state, _cmd("ada", 1, "join")))
	results.append(ProcessorScript.apply(state, _cmd("bo", 1, "join")))
	var clay: Vector2i = _first_source_cell(state, "clay")
	var stone: Vector2i = _first_source_cell(state, "stone")
	results.append(ProcessorScript.apply(state, _cmd("ada", 2, "gather", {"x": clay.x, "y": clay.y})))
	results.append(ProcessorScript.apply(state, _cmd("bo", 2, "gather", {"x": stone.x, "y": stone.y})))
	var free: Vector2i = _first_free_cell(state)
	results.append(ProcessorScript.apply(state, _cmd("ada", 3, "place", {"x": free.x, "y": free.y, "structure": "channel"})))
	var free2: Vector2i = _first_free_cell(state)
	results.append(ProcessorScript.apply(state, _cmd("bo", 3, "place", {"x": free2.x, "y": free2.y, "structure": "marker"})))
	results.append(ProcessorScript.apply(state, _cmd("bo", 4, "name", {"x": free2.x, "y": free2.y, "name": "Old Mill Stone"})))
	return [state, results]


func test_world_generation_is_seeded_and_bounded() -> void:
	var a = SettlementScript.new(7)
	var b = SettlementScript.new(7)
	var c = SettlementScript.new(8)
	assert_eq(a.state_hash(), b.state_hash(), "same seed, same initial world")
	assert_eq(a.sources, b.sources, "same seed, same source map")
	assert_ne(a.sources, c.sources, "different seeds change the actual map")
	assert_ne(a.state_hash(), c.state_hash(), "different seed, different initial world")
	assert_eq(a.sources.size(), SettlementScript.RESOURCE_KINDS.size() * SettlementScript.SOURCES_PER_KIND, "source count")
	assert_false(a.sources.has(SettlementScript.cell_key(SettlementScript.SPRING_CELL)), "no source on the spring")
	for key in a.sources.keys():
		assert_true(a.in_bounds(SettlementScript.cell_from_key(key)), "source %s in bounds" % key)


func test_same_seed_and_commands_give_identical_snapshot() -> void:
	var run_a: Array = _scripted_session(2026)
	var run_b: Array = _scripted_session(2026)
	for i in range(run_a[1].size()):
		assert_eq(run_a[1][i], run_b[1][i], "result %d" % i)
		assert_true(run_a[1][i]["ok"], "scripted command %d accepted: %s" % [i, str(run_a[1][i])])
	assert_eq(run_a[0].state_hash(), run_b[0].state_hash(), "replayed snapshot hash")
	assert_eq(run_a[0].snapshot(), run_b[0].snapshot(), "replayed snapshot")


func test_happy_path_mutates_state() -> void:
	var run: Array = _scripted_session(11)
	var state = run[0]
	assert_eq(state.players.size(), 2, "two players joined")
	assert_eq(state.structures.size(), 2, "channel and marker placed")
	assert_eq(state.applied_commands, 7, "applied command counter")
	assert_eq(state.landmark_names.keys(), ["old mill stone"], "landmark name index")
	assert_eq(state.players["ada"]["carry"], {}, "clay spent on channel")


func test_rejections_return_reason_and_leave_state_untouched() -> void:
	var state = SettlementScript.new(99)
	ProcessorScript.apply(state, _cmd("ada", 1, "join"))
	var stone: Vector2i = _first_source_cell(state, "stone")
	var free: Vector2i = _first_free_cell(state)
	var spring: Vector2i = SettlementScript.SPRING_CELL
	var cases: Array = [
		[{"seq": 2, "action": "gather"}, Reasons.MALFORMED_COMMAND],
		[_cmd("ada", 2, "dance"), Reasons.UNKNOWN_ACTION],
		[_cmd("ghost", 1, "gather", {"x": stone.x, "y": stone.y}), Reasons.UNKNOWN_PLAYER],
		[_cmd("ada", 1, "join"), Reasons.PLAYER_ALREADY_JOINED],
		[_cmd("ada", 1, "gather", {"x": stone.x, "y": stone.y}), Reasons.STALE_OR_DUPLICATE_SEQ],
		[_cmd("ada", 2, "gather", {"x": -1, "y": 0}), Reasons.OUT_OF_BOUNDS],
		[_cmd("ada", 2, "gather", {"x": SettlementScript.WIDTH, "y": 0}), Reasons.OUT_OF_BOUNDS],
		[_cmd("ada", 2, "gather", {"x": 0, "y": SettlementScript.HEIGHT}), Reasons.OUT_OF_BOUNDS],
		[_cmd("ada", 2, "gather", {"x": "1", "y": 0}), Reasons.MALFORMED_COMMAND],
		[_cmd("ada", 2, "gather", {"x": free.x, "y": free.y}), Reasons.NO_SOURCE_HERE],
		[_cmd("ada", 2, "place", {"x": free.x, "y": free.y, "structure": "castle"}), Reasons.UNKNOWN_STRUCTURE],
		[_cmd("ada", 2, "place", {"x": free.x, "y": free.y, "structure": "channel"}), Reasons.MISSING_MATERIAL],
		[_cmd("ada", 2, "place", {"x": spring.x, "y": spring.y, "structure": "marker"}), Reasons.TILE_OCCUPIED],
		[_cmd("ada", 2, "place", {"x": stone.x, "y": stone.y, "structure": "marker"}), Reasons.TILE_OCCUPIED],
		[_cmd("ada", 2, "name", {"x": free.x, "y": free.y, "name": "Bell Rock"}), Reasons.NOT_A_MARKER],
	]
	for i in range(cases.size()):
		var before: String = state.state_hash()
		var result: Dictionary = ProcessorScript.apply(state, cases[i][0])
		assert_false(result["ok"], "case %d must be rejected" % i)
		assert_eq(result["reason"], cases[i][1], "case %d reason" % i)
		assert_eq(state.state_hash(), before, "case %d must not mutate state" % i)


func test_extreme_or_non_integer_sequence_cannot_strand_a_seat() -> void:
	var state = SettlementScript.new(5)
	for seq in [1.0, 1.5, -1, 2147483648, 9223372036854775807]:
		_expect_refusal(state, {"player": "ada", "seq": seq, "action": "join"},
			Reasons.MALFORMED_COMMAND, "invalid join sequence %s" % seq)
	assert_true(ProcessorScript.apply(state, _cmd("ada", 2147483647, "join"))["ok"])
	var stone := _first_source_cell(state, "stone")
	var cell := {"x": stone.x, "y": stone.y}
	for seq in [4294967295, 9007199254740991, 9223372036854775807]:
		_expect_refusal(state, _cmd("ada", seq, "gather", cell),
			Reasons.MALFORMED_COMMAND, "invalid sequence jump %s" % seq)
	assert_true(ProcessorScript.apply(state, _cmd("ada", 2147483648, "gather", cell))["ok"])


func test_duplicate_command_is_not_applied_twice() -> void:
	var state = SettlementScript.new(5)
	ProcessorScript.apply(state, _cmd("ada", 1, "join"))
	var stone: Vector2i = _first_source_cell(state, "stone")
	var key: String = SettlementScript.cell_key(stone)
	var amount_before: int = state.sources[key]["amount"]
	var gather: Dictionary = _cmd("ada", 2, "gather", {"x": stone.x, "y": stone.y})
	assert_true(ProcessorScript.apply(state, gather)["ok"], "first gather accepted")
	var after_gather: String = state.state_hash()
	var duplicate: Dictionary = ProcessorScript.apply(state, gather.duplicate(true))
	assert_eq(state.state_hash(), after_gather, "duplicate leaves the entire village unchanged")
	assert_false(duplicate["ok"], "replayed gather rejected")
	assert_eq(duplicate["reason"], Reasons.STALE_OR_DUPLICATE_SEQ, "replay reason")
	assert_eq(state.players["ada"]["carry"], {"stone": 1}, "carried exactly one stone")
	assert_eq(state.sources[key]["amount"], amount_before - 1, "source decremented once")


func test_carry_limit_and_source_depletion() -> void:
	var state = SettlementScript.new(3)
	ProcessorScript.apply(state, _cmd("ada", 1, "join"))
	ProcessorScript.apply(state, _cmd("bo", 1, "join"))
	var stone: Vector2i = _first_source_cell(state, "stone")
	var key: String = SettlementScript.cell_key(stone)
	var seq: int = 1
	for _i in range(SettlementScript.CARRY_LIMIT):
		seq += 1
		assert_true(ProcessorScript.apply(state, _cmd("ada", seq, "gather", {"x": stone.x, "y": stone.y}))["ok"], "gather within limit")
	var before: String = state.state_hash()
	var full: Dictionary = ProcessorScript.apply(state, _cmd("ada", seq + 1, "gather", {"x": stone.x, "y": stone.y}))
	assert_eq(full["reason"], Reasons.CARRY_FULL, "carry limit")
	assert_eq(state.state_hash(), before)
	var bo_seq: int = 1
	while state.sources.has(key):
		bo_seq += 1
		var r: Dictionary = ProcessorScript.apply(state, _cmd("bo", bo_seq, "gather", {"x": stone.x, "y": stone.y}))
		if not r["ok"]:
			break
	assert_false(state.sources.has(key), "depleted source removed")
	var empty: Dictionary = ProcessorScript.apply(state, _cmd("bo", bo_seq + 1, "gather", {"x": stone.x, "y": stone.y}))
	assert_eq(empty["reason"], Reasons.NO_SOURCE_HERE, "depleted source reason")


func test_session_full_and_landmark_naming_rules() -> void:
	var state = SettlementScript.new(21)
	for p in ["p1", "p2", "p3", "p4"]:
		assert_true(ProcessorScript.apply(state, _cmd(p, 1, "join"))["ok"], "%s joins" % p)
	_expect_refusal(state, _cmd("p5", 1, "join"), Reasons.SESSION_FULL, "fifth player")
	_expect_refusal(state, _cmd("", 1, "join"), Reasons.MALFORMED_COMMAND, "empty player id")

	var stone: Vector2i = _first_source_cell(state, "stone")
	var seq: int = 1
	for _i in range(2):
		seq += 1
		ProcessorScript.apply(state, _cmd("p1", seq, "gather", {"x": stone.x, "y": stone.y}))
	var m1: Vector2i = _first_free_cell(state)
	seq += 1
	assert_true(ProcessorScript.apply(state, _cmd("p1", seq, "place", {"x": m1.x, "y": m1.y, "structure": "marker"}))["ok"], "marker 1")
	var m2: Vector2i = _first_free_cell(state)
	seq += 1
	assert_true(ProcessorScript.apply(state, _cmd("p1", seq, "place", {"x": m2.x, "y": m2.y, "structure": "marker"}))["ok"], "marker 2")

	_expect_refusal(state, _cmd("p2", 2, "name", {"x": m1.x, "y": m1.y, "name": "   "}), Reasons.INVALID_NAME, "blank name")
	_expect_refusal(state, _cmd("p2", 2, "name", {"x": m1.x, "y": m1.y, "name": "x".repeat(33)}), Reasons.INVALID_NAME, "long name")
	for invalid in ["A\nB", "A\tB", "A" + String.chr(127) + "B", "A" + String.chr(133) + "B"]:
		_expect_refusal(state, _cmd("p2", 2, "name", {"x": m1.x, "y": m1.y, "name": invalid}),
			Reasons.INVALID_NAME, "control characters cannot enter the Chronicle")
	assert_true(ProcessorScript.apply(state, _cmd("p2", 2, "name", {"x": m1.x, "y": m1.y, "name": "Dusk Bell"}))["ok"], "name marker 1")
	_expect_refusal(state, _cmd("p2", 3, "name", {"x": m1.x, "y": m1.y, "name": "Other"}), Reasons.ALREADY_NAMED, "rename")
	_expect_refusal(state, _cmd("p3", 2, "name", {"x": m2.x, "y": m2.y, "name": "dusk bell"}), Reasons.NAME_TAKEN, "case-insensitive duplicate")


func test_wide_coordinates_cannot_wrap_into_a_source() -> void:
	var state = SettlementScript.new(7)
	ProcessorScript.apply(state, _cmd("ada", 1, "join"))
	var cell := _first_source_cell(state, "clay")
	var before: String = state.state_hash()
	var cmd := _cmd("ada", 2, "gather", {"x": cell.x + 4294967296, "y": cell.y})
	assert_eq(ProcessorScript.apply(state, cmd)["reason"], Reasons.OUT_OF_BOUNDS)
	assert_eq(state.state_hash(), before)


func test_race_for_last_seed_and_snapshot_isolation() -> void:
	var state = SettlementScript.new(29)
	var cell := _first_source_cell(state, "seed")
	var fields := {"x": cell.x, "y": cell.y}
	for pid in ["ada", "bo", "kit", "pip"]:
		ProcessorScript.apply(state, _cmd(pid, 1, "join"))
		assert_true(ProcessorScript.apply(state, _cmd(pid, 2, "gather", fields))["ok"])
	var before: String = state.state_hash()
	_expect_refusal(state, _cmd("ada", 3, "gather", fields), Reasons.NO_SOURCE_HERE)
	var copy: Dictionary = state.snapshot()
	copy.players.ada.carry.seed = 100
	assert_eq(state.state_hash(), before)


func _expect_refusal(state, command: Dictionary, reason: String, message: String = "") -> void:
	var before: String = state.state_hash()
	var result: Dictionary = ProcessorScript.apply(state, command)
	assert_eq(result, {"ok": false, "reason": reason}, message)
	assert_eq(state.state_hash(), before, message)

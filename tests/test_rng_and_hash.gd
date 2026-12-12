extends "res://tests/test_case.gd"

const RngScript = preload("res://sim/rng.gd")
const HashScript = preload("res://sim/snapshot_hash.gd")


func test_same_seed_produces_identical_sequence_over_1000_draws() -> void:
	var a = RngScript.new(123456789)
	var b = RngScript.new(123456789)
	for i in range(1000):
		assert_eq(a.next_int(), b.next_int(), "draw %d mismatch" % i)
		assert_eq(a.range(1, 20), b.range(1, 20), "range %d mismatch" % i)


func test_different_seeds_diverge() -> void:
	var a = RngScript.new(42)
	var b = RngScript.new(43)
	var same_count: int = 0
	for _i in range(32):
		if a.next_int() == b.next_int():
			same_count += 1
	assert_true(same_count < 32, "distinct seeds must produce divergent streams")


func test_zero_and_negative_seeds_stay_valid_and_deterministic() -> void:
	var z1 = RngScript.new(0)
	var z2 = RngScript.new(0)
	var n1 = RngScript.new(-77)
	var n2 = RngScript.new(-77)
	for _i in range(25):
		var zv: int = z1.next_int()
		assert_ne(zv, 0, "xorshift32 state must never collapse to zero")
		assert_eq(zv, z2.next_int(), "zero-seed streams must match")
		assert_eq(n1.next_int(), n2.next_int(), "negative-seed streams must match")


func test_state_roundtrip_resumes_exact_stream() -> void:
	var original = RngScript.new(9001)
	for _i in range(50):
		original.next_int()
	var saved_state: int = original.get_state()

	var restored = RngScript.new(1)
	restored.set_state(saved_state)

	for i in range(100):
		assert_eq(original.next_int(), restored.next_int(), "resumed draw %d mismatch" % i)


func test_int_range_bounds_and_pick_index() -> void:
	var rng = RngScript.new(2026)
	assert_eq(rng.range(5, 5), 5, "singleton range")
	assert_eq(rng.range(7, 3), 7, "inverted range returns min")
	assert_eq(rng.pick_index(0), -1, "empty pick_index returns -1")

	for _i in range(200):
		var v: int = rng.range(-3, 4)
		assert_true(v >= -3 and v <= 4, "value %d out of [-3, 4]" % v)
		var idx: int = rng.pick_index(6)
		assert_true(idx >= 0 and idx < 6, "index %d out of [0, 5]" % idx)


func test_snapshot_hash_is_order_independent_for_nested_dicts() -> void:
	var snap_a: Dictionary = {
		"day": 2,
		"seed": 42,
		"tiles": {
			"1,2": {"moisture": 3, "channel": true},
			"0,0": {"channel": false, "moisture": 0},
		},
		"chronicle": ["spring_opened", "orchard_planted"],
		"landmark": Vector2i(4, 5),
	}
	var snap_b: Dictionary = {
		"landmark": Vector2i(4, 5),
		"chronicle": ["spring_opened", "orchard_planted"],
		"tiles": {
			"0,0": {"moisture": 0, "channel": false},
			"1,2": {"channel": true, "moisture": 3},
		},
		"seed": 42,
		"day": 2,
	}

	var hash_a: String = HashScript.hash_snapshot(snap_a)
	var hash_b: String = HashScript.hash_snapshot(snap_b)
	assert_eq(hash_a.length(), 64, "SHA-256 hex digest must be 64 characters")
	assert_eq(hash_a, hash_b, "key insertion order must not change snapshot hash")


func test_snapshot_hash_changes_on_single_field_or_type_mutation() -> void:
	var base: Dictionary = {
		"day": 1,
		"tiles": {"0,0": {"moisture": 2}},
		"players": ["p1", "p2"],
	}
	var mutated_value: Dictionary = {
		"day": 1,
		"tiles": {"0,0": {"moisture": 3}},
		"players": ["p1", "p2"],
	}
	var mutated_type: Dictionary = {
		"day": "1",
		"tiles": {"0,0": {"moisture": 2}},
		"players": ["p1", "p2"],
	}
	var base_hash: String = HashScript.hash_snapshot(base)
	assert_ne(base_hash, HashScript.hash_snapshot(mutated_value), "nested value change must change hash")
	assert_ne(base_hash, HashScript.hash_snapshot(mutated_type), "int vs string type change must change hash")


func test_xorshift32_known_answer_vector() -> void:
	# Reference xorshift32 (13, 17, 5): seed 1 -> 270369, 67634689, 2647435461.
	var rng = RngScript.new(1)
	assert_eq(rng.next_int(), 270369, "draw 1")
	assert_eq(rng.next_int(), 67634689, "draw 2")
	assert_eq(rng.next_int(), 2647435461, "draw 3")


func test_canonical_serialization_is_pinned_and_type_tagged() -> void:
	var value: Dictionary = {"b": 1, "a": [true, null, Vector2i(1, -2)]}
	assert_eq(HashScript.canonical_serialize(value), '{"04:a":[true,null,{"$v2i":[1,-2]}],"04:b":1}', "canonical form")
	# A string key that spells another key's type tag must not collide with it.
	assert_ne(HashScript.hash_snapshot({"02:1": 0}), HashScript.hash_snapshot({1: 0}), "string vs int key")
	assert_ne(HashScript.hash_snapshot({"a": 0.1}), HashScript.hash_snapshot({"a": 0.10000000000000002}), "full float precision")


func test_public_rng_and_digest_contract() -> void:
	var rng = RngScript.new(1)
	assert_eq(rng.next_int(), 270369)
	assert_eq(rng.range(2, 2), 2)
	assert_eq(rng.choose(["seed"]), "seed")
	assert_eq(rng.choose([]), null)
	assert_eq(HashScript.hash_snapshot({"b": 1, "a": [true, null, Vector2i(1, -2)]}),
		"6e10c5cb0c31e2d531f2c829c5a19bf7b7c1f72f97e6d99aae544432f71e888b")

extends RefCounted

## Pure 32-bit xorshift deterministic PRNG with serializable integer state.
## Platform-independent across OS/architectures using masked 32-bit unsigned arithmetic.

const MASK_U32: int = 0xFFFFFFFF
const DEFAULT_NONZERO_SEED: int = 0x6D2B79F5

var _state: int = DEFAULT_NONZERO_SEED


func _init(seed_value: int = DEFAULT_NONZERO_SEED) -> void:
	set_seed(seed_value)


func set_seed(seed_value: int) -> void:
	var normalized: int = seed_value & MASK_U32
	_state = normalized if normalized != 0 else DEFAULT_NONZERO_SEED


func get_state() -> int:
	return _state


func set_state(state_value: int) -> void:
	set_seed(state_value)


func next_int() -> int:
	var x: int = _state & MASK_U32
	if x == 0:
		x = DEFAULT_NONZERO_SEED
	x = (x ^ ((x << 13) & MASK_U32)) & MASK_U32
	x = (x ^ (x >> 17)) & MASK_U32
	x = (x ^ ((x << 5) & MASK_U32)) & MASK_U32
	_state = x
	return x


func range(min_val: int, max_val: int) -> int:
	if max_val <= min_val:
		return min_val
	if min_val <= 9223372036854775807 - MASK_U32 and max_val >= min_val + MASK_U32:
		push_error("DeterministicRng.range span exceeds 32 bits")
		return min_val
	# Rejection sampling over [1, 0xFFFFFFFF] (xorshift32 never emits 0)
	# so all outcomes in [min_val, max_val] are unbiased.
	var span: int = max_val - min_val + 1
	var range_max: int = MASK_U32
	var limit: int = range_max - (range_max % span)
	while true:
		var sample: int = next_int() - 1
		if sample < limit:
			return min_val + (sample % span)
	return min_val


func pick_index(count: int) -> int:
	if count <= 0:
		return -1
	return self.range(0, count - 1)


func choose(values: Array) -> Variant:
	return null if values.is_empty() else values[pick_index(values.size())]

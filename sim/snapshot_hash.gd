extends RefCounted

## Canonical deterministic serializer and SHA-256 hasher for settlement snapshots.
## Settlement keys are strings or integers, tagged and sorted so insertion order never
## changes the digest and keys of different types never collide. Snapshots should hold
## ints, strings, bools, Vector2i and containers; floats serialize at full precision.


static func canonical_serialize(value: Variant) -> String:
	match typeof(value):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if value else "false"
		TYPE_INT:
			return str(value)
		TYPE_FLOAT:
			var f: float = value
			if is_nan(f):
				return "float:nan"
			if is_inf(f):
				return "float:+inf" if f > 0.0 else "float:-inf"
			return "float:" + JSON.stringify(f, "", true, true)
		TYPE_STRING:
			return JSON.stringify(value)
		TYPE_VECTOR2I:
			var v: Vector2i = value
			return "{\"$v2i\":[%d,%d]}" % [v.x, v.y]
		TYPE_ARRAY:
			return _serialize_array(value as Array)
		TYPE_PACKED_STRING_ARRAY:
			return _serialize_array(Array(value as PackedStringArray))
		TYPE_PACKED_INT32_ARRAY:
			return _serialize_array(Array(value as PackedInt32Array))
		TYPE_PACKED_INT64_ARRAY:
			return _serialize_array(Array(value as PackedInt64Array))
		TYPE_DICTIONARY:
			return _serialize_dict(value as Dictionary)
		_:
			push_error("SnapshotHash: unsupported Variant type %d" % typeof(value))
			return JSON.stringify("$unsupported:%d" % typeof(value))


static func hash_snapshot(value: Variant) -> String:
	var canonical: String = canonical_serialize(value)
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(canonical.to_utf8_buffer())
	return ctx.finish().hex_encode()


static func _serialize_array(arr: Array) -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.resize(arr.size())
	for i in range(arr.size()):
		parts[i] = canonical_serialize(arr[i])
	return "[" + ",".join(parts) + "]"


static func _serialize_dict(dict: Dictionary) -> String:
	var entries: Array[Dictionary] = []
	for key in dict.keys():
		var sort_key: String = "%02d:%s" % [typeof(key), canonical_serialize(key) if typeof(key) != TYPE_STRING else key]
		entries.append({
			"sort_key": sort_key,
			"rendered_key": JSON.stringify(sort_key),
			"value": dict[key],
		})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["sort_key"]) < str(b["sort_key"])
	)
	var parts: PackedStringArray = PackedStringArray()
	parts.resize(entries.size())
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		parts[i] = "%s:%s" % [str(entry["rendered_key"]), canonical_serialize(entry["value"])]
	return "{" + ",".join(parts) + "}"

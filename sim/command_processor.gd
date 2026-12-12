extends RefCounted

## Applies one command intent to a settlement. A command is a Dictionary:
##   {"player": String, "seq": int, "action": String, ...action fields}
## Actions: join | gather {x, y} | place {x, y, structure} | name {x, y, name}.
## Returns {"ok": bool, "reason": String}. A rejected command never mutates state;
## an accepted command advances the player's seq so a replayed command is rejected.

const Reasons = preload("res://sim/reasons.gd")
const SettlementScript = preload("res://sim/settlement.gd")

## Sequence numbers are native nonnegative integers. A transport must validate
## and restore integer fields before calling apply(). Allow gaps, but limit
## each advance (including the initial join) to a signed 32-bit positive step.
## A caller cannot jump straight to the end of the 64-bit counter.
const MAX_SEQUENCE_STEP: int = 2147483647
const MAX_PLAYER_ID_LENGTH: int = 24
const MAX_NAME_LENGTH: int = 32


static func apply(state, command: Dictionary) -> Dictionary:
	var player_id: Variant = command.get("player")
	var seq: Variant = command.get("seq")
	var action: Variant = command.get("action")
	if typeof(player_id) != TYPE_STRING or typeof(seq) != TYPE_INT or typeof(action) != TYPE_STRING:
		return _reject(Reasons.MALFORMED_COMMAND)
	var pid: String = player_id
	if seq < 0 or pid.strip_edges() != pid or pid.is_empty() or pid.length() > MAX_PLAYER_ID_LENGTH:
		return _reject(Reasons.MALFORMED_COMMAND)

	if action == "join":
		if seq > MAX_SEQUENCE_STEP:
			return _reject(Reasons.MALFORMED_COMMAND)
		return _join(state, pid, seq)
	if not (action in ["gather", "place", "name"]):
		return _reject(Reasons.UNKNOWN_ACTION)
	if not state.players.has(pid):
		return _reject(Reasons.UNKNOWN_PLAYER)
	var previous := int(state.players[pid]["seq"])
	if seq <= previous:
		return _reject(Reasons.STALE_OR_DUPLICATE_SEQ)
	if seq - previous > MAX_SEQUENCE_STEP:
		return _reject(Reasons.MALFORMED_COMMAND)

	var x: Variant = command.get("x")
	var y: Variant = command.get("y")
	if typeof(x) != TYPE_INT or typeof(y) != TYPE_INT:
		return _reject(Reasons.MALFORMED_COMMAND)
	# Validate full-width coordinates before Vector2i narrows them.
	if x < 0 or x >= SettlementScript.WIDTH or y < 0 or y >= SettlementScript.HEIGHT:
		return _reject(Reasons.OUT_OF_BOUNDS)

	var cell := Vector2i(x, y)
	var result: Dictionary
	match action:
		"gather":
			result = _gather(state, pid, cell)
		"place":
			result = _place(state, pid, cell, command.get("structure"))
		_:
			result = _name(state, cell, command.get("name"))
	if result["ok"]:
		state.players[pid]["seq"] = seq
		state.applied_commands += 1
	return result


static func _join(state, pid: String, seq: int) -> Dictionary:
	if state.players.has(pid):
		return _reject(Reasons.PLAYER_ALREADY_JOINED)
	if state.players.size() >= SettlementScript.MAX_PLAYERS:
		return _reject(Reasons.SESSION_FULL)
	state.players[pid] = {"seq": seq, "carry": {}}
	state.applied_commands += 1
	return _accept()


static func _gather(state, pid: String, cell: Vector2i) -> Dictionary:
	var key: String = SettlementScript.cell_key(cell)
	if not state.sources.has(key):
		return _reject(Reasons.NO_SOURCE_HERE)
	if state.carried_total(pid) >= SettlementScript.CARRY_LIMIT:
		return _reject(Reasons.CARRY_FULL)
	var source: Dictionary = state.sources[key]
	var kind: String = source["kind"]
	var carry: Dictionary = state.players[pid]["carry"]
	carry[kind] = int(carry.get(kind, 0)) + 1
	source["amount"] = int(source["amount"]) - 1
	if int(source["amount"]) <= 0:
		state.sources.erase(key)
	return _accept()


static func _place(state, pid: String, cell: Vector2i, structure: Variant) -> Dictionary:
	if typeof(structure) != TYPE_STRING or not SettlementScript.STRUCTURE_COSTS.has(structure):
		return _reject(Reasons.UNKNOWN_STRUCTURE)
	if not state.is_free(cell):
		return _reject(Reasons.TILE_OCCUPIED)
	var cost: Dictionary = SettlementScript.STRUCTURE_COSTS[structure]
	var carry: Dictionary = state.players[pid]["carry"]
	for kind in cost.keys():
		if int(carry.get(kind, 0)) < int(cost[kind]):
			return _reject(Reasons.MISSING_MATERIAL)
	for kind in cost.keys():
		var left: int = int(carry[kind]) - int(cost[kind])
		if left > 0:
			carry[kind] = left
		else:
			carry.erase(kind)
	state.structures[SettlementScript.cell_key(cell)] = {"kind": structure, "owner": pid, "name": ""}
	return _accept()


static func _name(state, cell: Vector2i, raw_name: Variant) -> Dictionary:
	var key: String = SettlementScript.cell_key(cell)
	if not state.structures.has(key) or state.structures[key]["kind"] != "marker":
		return _reject(Reasons.NOT_A_MARKER)
	if typeof(raw_name) != TYPE_STRING:
		return _reject(Reasons.INVALID_NAME)
	var text: String = raw_name
	for i in text.length():
		var code := text.unicode_at(i)
		if code < 32 or (code >= 127 and code <= 159):
			return _reject(Reasons.INVALID_NAME)
	var landmark_name := text.strip_edges()
	if landmark_name.is_empty() or landmark_name.length() > MAX_NAME_LENGTH:
		return _reject(Reasons.INVALID_NAME)
	if not str(state.structures[key]["name"]).is_empty():
		return _reject(Reasons.ALREADY_NAMED)
	var index_key: String = landmark_name.to_lower()
	if state.landmark_names.has(index_key):
		return _reject(Reasons.NAME_TAKEN)
	state.structures[key]["name"] = landmark_name
	state.landmark_names[index_key] = key
	return _accept()


static func _accept() -> Dictionary:
	return {"ok": true, "reason": Reasons.OK}


static func _reject(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}

extends RefCounted

## Pure, engine-presentation-free state of one Mosslight Hollow settlement.
## Mutated only through res://sim/command_processor.gd.

const RngScript = preload("res://sim/rng.gd")
const HashScript = preload("res://sim/snapshot_hash.gd")

const WIDTH: int = 16
const HEIGHT: int = 12
const MAX_PLAYERS: int = 4
const CARRY_LIMIT: int = 3
const SPRING_CELL: Vector2i = Vector2i(2, 2)
const RESOURCE_KINDS: Array = ["clay", "seed", "stone"]
const SOURCES_PER_KIND: int = 6
const SOURCE_AMOUNT: int = 4
## Structure -> materials consumed when placed.
const STRUCTURE_COSTS: Dictionary = {
	"channel": {"clay": 1},
	"marker": {"stone": 1},
	"sapling": {"seed": 1},
}

var seed_value: int = 0
var rng = null
var day: int = 1
var applied_commands: int = 0
## "x,y" -> {"kind": String, "amount": int}
var sources: Dictionary = {}
## "x,y" -> {"kind": String, "owner": String, "name": String}
var structures: Dictionary = {}
## player id -> {"seq": int, "carry": {kind: count}}
var players: Dictionary = {}
## lowercase landmark name -> "x,y"
var landmark_names: Dictionary = {}


func _init(world_seed: int) -> void:
	seed_value = world_seed
	rng = RngScript.new(world_seed)
	_generate_sources()


static func cell_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


static func cell_from_key(key: String) -> Vector2i:
	var parts: PackedStringArray = key.split(",")
	return Vector2i(int(parts[0]), int(parts[1]))


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < WIDTH and cell.y < HEIGHT


func is_free(cell: Vector2i) -> bool:
	var key: String = cell_key(cell)
	return in_bounds(cell) and cell != SPRING_CELL and not sources.has(key) and not structures.has(key)


func carried_total(player_id: String) -> int:
	var total: int = 0
	var carry: Dictionary = players[player_id]["carry"]
	for kind in carry.keys():
		total += int(carry[kind])
	return total


func snapshot() -> Dictionary:
	return {
		"seed": seed_value,
		"rng_state": rng.get_state(),
		"day": day,
		"applied_commands": applied_commands,
		"sources": sources.duplicate(true),
		"structures": structures.duplicate(true),
		"players": players.duplicate(true),
		"landmark_names": landmark_names.duplicate(true),
	}


func state_hash() -> String:
	return HashScript.hash_snapshot(snapshot())


func _generate_sources() -> void:
	var cell_count: int = WIDTH * HEIGHT
	for kind in RESOURCE_KINDS:
		var placed: int = 0
		while placed < SOURCES_PER_KIND:
			var index: int = rng.pick_index(cell_count)
			var cell: Vector2i = Vector2i(index % WIDTH, index / WIDTH)
			if not is_free(cell):
				continue
			sources[cell_key(cell)] = {"kind": kind, "amount": SOURCE_AMOUNT}
			placed += 1

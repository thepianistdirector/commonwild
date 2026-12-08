extends RefCounted

## Stable reason codes returned by the command processor. Every command either
## changes the settlement (OK) or returns exactly one of these codes.

const OK: String = "ok"
const MALFORMED_COMMAND: String = "malformed_command"
const UNKNOWN_ACTION: String = "unknown_action"
const UNKNOWN_PLAYER: String = "unknown_player"
const PLAYER_ALREADY_JOINED: String = "player_already_joined"
const SESSION_FULL: String = "session_full"
const STALE_OR_DUPLICATE_SEQ: String = "stale_or_duplicate_seq"
const OUT_OF_BOUNDS: String = "out_of_bounds"
const NO_SOURCE_HERE: String = "no_source_here"
const CARRY_FULL: String = "carry_full"
const UNKNOWN_STRUCTURE: String = "unknown_structure"
const TILE_OCCUPIED: String = "tile_occupied"
const MISSING_MATERIAL: String = "missing_material"
const NOT_A_MARKER: String = "not_a_marker"
const INVALID_NAME: String = "invalid_name"
const ALREADY_NAMED: String = "already_named"
const NAME_TAKEN: String = "name_taken"

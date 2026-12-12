extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Memory = preload("res://prototype/memory.gd")


func test_local_draft_correction_and_stale_agent_return() -> void:
	var v = Valley.read_page("C22-112-1")
	var book := Memory.new(v)
	assert_eq(book.suggest("who carried the stone"), "stone")
	assert_eq(book.suggest("pear fruit harvest"), "orchard")
	assert_eq(book.suggest(""), "")
	var proposal := book.propose("stone")
	assert_eq(book.focus, "water", "a suggestion cannot edit")
	assert_true(book.select("orchard"))
	assert_eq(book.preview(proposal), "stale")
	assert_eq(book.accept(proposal), "stale")
	assert_eq(book.focus, "orchard")
	assert_true(book.undo())
	assert_eq(book.focus, "water")
	assert_eq(book.accept(proposal), "stale", "undo must not resurrect an earlier revision")
	assert_eq(book.accept(book.propose("invented")), "unknown")
	assert_eq(book.accept(book.propose("stone")), "ok")
	assert_eq(book.focus, "stone")
	assert_eq(v.page(), "C22-112-1")


func test_disclosure_is_opt_in_and_only_completed_events_can_be_selected() -> void:
	var early := Memory.new(Valley.read_page("C22-1-1"))
	assert_eq(early.suggest("festival"), "")
	assert_false(early.select("stone"))
	assert_eq(early.accept({"focus":"water"}), "invalid")
	var book := Memory.new(Valley.read_page("C22-112-1"))
	var card := book.card()
	assert_false(card.has("notes"))
	assert_false(JSON.stringify(card).contains("Pip"))
	assert_false(JSON.stringify(card).contains("Amberfold"))
	assert_false(JSON.stringify(card).contains("C22"))
	assert_true("west" in card.text)
	book.toggle_notes()
	assert_eq(book.card().notes, [294, 370])
	var preview := book.propose("orchard")
	book.toggle_notes()
	assert_eq(book.accept(preview), "stale")


func test_explicitly_keeping_water_rejects_a_conflicting_suggestion() -> void:
	var desk = preload("res://prototype/keepsake.gd").new(Valley.read_page("C22-112-1"))
	desk.key(KEY_Q)
	for letter in "FRUIT":
		desk.key(letter.unicode_at(0))
	desk.key(KEY_ENTER)
	assert_eq(desk.proposal.focus, "orchard")
	var reply: Dictionary = desk.proposal.duplicate()
	desk.key(KEY_1)
	desk.key(KEY_ENTER)
	assert_eq(desk.memory.focus, "water")
	assert_eq(desk.memory.preview(reply), "stale")
	assert_false(desk.memory.undo())

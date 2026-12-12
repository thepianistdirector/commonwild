extends "res://tests/test_case.gd"

const Valley = preload("res://prototype/valley.gd")
const Echo = preload("res://prototype/echo.gd")


func test_every_full_history_has_one_match_and_three_distinct_alternatives() -> void:
	for people in [2, 3, 4]:
		for path in ["111","112","121","122","211","212","221","222"]:
			var v = Valley.read_page("C2%d-%s-1" % [people, path])
			var game := Echo.new(v)
			var heard := []
			for index in 4:
				var phrase := game.hear(index)
				assert_false(heard.has(phrase))
				heard.append(phrase)
				assert_eq(phrase.back(), v.notes().back())
			assert_eq(heard.count(v.notes()), 1)
			assert_eq(v.page(), "C2%d-%s-1" % [people, path])


func test_replay_changes_nothing_but_switching_or_declining_resets_votes() -> void:
	var v = Valley.read_page("C24-121-1")
	var game := Echo.new(v)
	assert_eq(game.vote(0, true), "listen")
	game.hear(0)
	assert_eq(game.vote(0, true), "waiting")
	game.hear(0)
	assert_eq(game.votes.size(), 1)
	game.hear(1)
	assert_true(game.votes.is_empty())
	game.hear(game.tunes.find(v.notes()))
	assert_eq(game.vote(0, true), "waiting")
	assert_eq(game.vote(0, true), "waiting")
	assert_eq(game.vote(3, false), "declined")
	assert_true(game.votes.is_empty())
	for seat in 3:
		assert_eq(game.vote(seat, true), "waiting")
	assert_eq(game.vote(3, true), "home")

extends SceneTree

const Operations = preload("res://prototype/operations.gd")


func _initialize() -> void:
	var input := OS.read_string_from_stdin()
	var json := JSON.new()
	if input.length() <= 8192 and json.parse(input) == OK and json.data is Dictionary:
		var request: Dictionary = json.data
		if request.get("name") is String and request.get("data") is Dictionary and request.get("query") is String:
			print(JSON.stringify(Operations.run(request.name, request.data, request.query)))
			quit()
			return
	print('{"error":"invalid_request"}')
	quit()

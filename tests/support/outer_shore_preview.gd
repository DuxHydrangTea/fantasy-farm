extends Node2D
var world: FarmWorld

func _ready() -> void:
	get_tree().root.size = Vector2i(1280, 720)
	get_tree().root.title = "Outer shore wildlife playtest"
	Engine.max_fps = 60
	_capture.call_deferred()

func _capture() -> void:
	DirAccess.make_dir_recursive_absolute("res://output/outer_shore")
	world = load("res://world/main_world.tscn").instantiate() as FarmWorld
	add_child(world)
	world.weather.set_debug_hour(12)
	world.weather.set_weather(WeatherSchedule.Weather.SUNNY)
	world.tool_upgrades.profile_ready = true
	world.player.state.set_physics_process(false)
	world.player.camera.enabled = false
	var camera: Camera2D = Camera2D.new()
	camera.zoom = Vector2(3, 3)
	add_child(camera)
	camera.make_current()
	var wildlife: Node2D = world.get_node("OuterShoreWildlife") as Node2D
	var starts: Dictionary = {}
	for critter: Node2D in wildlife.get_children():
		starts[critter] = critter.position
	var positions: Dictionary = {"west-upper": Vector2(176, 208), "west-lower": Vector2(176, 1200), "south-west": Vector2(320, 1592), "south-east": Vector2(2160, 1592)}
	for label: String in positions:
		camera.position = positions[label]
		for frame: int in range(100):
			await get_tree().physics_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://output/outer_shore/" + label + ".png")
	var moving: int = 0
	var counts: Dictionary = {"capybara": 0, "frog": 0, "swan": 0}
	for critter: Node2D in wildlife.get_children():
		if critter.get_meta(&"habitat", &"water") == &"land":
			assert(wildlife.is_walkable_bank(critter.global_position), String(critter.name) + " left dry bank")
		else:
			assert(wildlife.is_open_water(critter.global_position), String(critter.name) + " left open water")
		counts[String(critter.get_meta(&"species"))] += 1
		if critter.position.distance_to(starts[critter]) > 1.0:
			moving += 1
	assert(moving >= 12, "Swimming wildlife must move")
	print("OUTER_SHORE_PLAYTEST ", JSON.stringify({"animals": counts, "moving": moving, "runtime_ok": true, "personal_save_used": false}))
	get_tree().quit()

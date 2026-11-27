extends GutTest
const WORLD: PackedScene = preload("res://world/main_world.tscn")
var world: FarmWorld
var wildlife: Node2D

func before_each() -> void:
	world = WORLD.instantiate() as FarmWorld
	world.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(world)
	wildlife = world.get_node("OuterShoreWildlife") as Node2D

func test_both_shores_have_capybaras_frogs_and_swans() -> void:
	for shore: String in ["West", "South"]:
		var count: Dictionary = {&"capybara": 0, &"frog": 0, &"swan": 0}
		for critter: Node2D in wildlife.get_children():
			if critter.get_meta(&"shore") == shore:
				count[critter.get_meta(&"species")] += 1
		for species: StringName in count:
			assert_gte(int(count[species]), 3, shore + " " + String(species))

func test_whole_spawn_and_swimming_route_stay_on_visible_open_water() -> void:
	for critter: Node2D in wildlife.get_children():
		if critter.get_meta(&"habitat", &"water") == &"land":
			continue
		var offset: Vector2 = critter.roam_offset
		var steps: int = maxi(1, ceili(offset.length() / 4.0))
		for step: int in range(steps + 1):
			var point: Vector2 = critter.global_position + offset * float(step) / steps
			assert_true(wildlife.is_open_water(point), String(critter.name) + " " + str(point))

func test_swans_have_swimming_animation_and_valid_routes() -> void:
	var frames: Dictionary = {}
	for critter: Node2D in wildlife.get_children():
		if critter.get_meta(&"species") != &"swan" or critter.get_meta(&"habitat", &"water") == &"land":
			continue
		assert_true(critter.frames.has_animation(critter.swim_animation))
		assert_true(critter.frames.has_animation(critter.idle_animation))
		assert_gt(critter.roam_offset.length(), 0.0, String(critter.name))
		frames[critter.frames.resource_path] = true
	assert_eq(frames.size(), 3, "All three existing swan variants are used")

func test_decorative_wildlife_does_not_add_colliders_or_farm_animals() -> void:
	assert_gte(wildlife.z_index, (world.get_node("Water") as TileMapLayer).z_index, "Wildlife renders above the water")
	assert_true(wildlife.find_children("*", "CollisionObject2D", true, false).is_empty())
	assert_true(wildlife.find_children("*", "AnimalActor", true, false).is_empty())
	for critter: Node2D in wildlife.get_children():
		if critter.get_meta(&"species") == &"capybara" and critter.get_meta(&"habitat", &"water") == &"water":
			assert_true(critter.sprite.use_parent_material)
			assert_not_null(critter.material)
		if critter.get_meta(&"species") == &"frog" and critter.get_meta(&"habitat", &"water") == &"water":
			assert_true(critter.has_node("LilyPad"))
	assert_eq(world.get_node("MeadowPond/Wildlife").get_child_count(), 8)

func test_both_banks_have_land_capybaras_and_hopping_frogs() -> void:
	for shore: String in ["West", "South"]:
		var counts: Dictionary = {&"capybara": 0, &"frog": 0, &"swan": 0}
		for critter: Node2D in wildlife.get_children():
			if critter.get_meta(&"habitat", &"water") != &"land" or critter.get_meta(&"shore") != shore:
				continue
			counts[critter.get_meta(&"species")] += 1
			for step: int in range(9):
				assert_true(wildlife.is_walkable_bank(critter.global_position + critter.roam_offset * float(step) / 8.0), String(critter.name))
			assert_null(critter.material, "Land animals do not use the water key shader")
			assert_false(critter.has_node("LilyPad"))
		for species: StringName in counts:
			assert_gte(int(counts[species]), 2 if species == &"swan" else 3, shore + " bank " + String(species))

func test_frogs_animate_and_swans_move_over_time() -> void:
	world.process_mode = Node.PROCESS_MODE_INHERIT
	world.player.state.set_physics_process(false)
	var swan: Node2D = wildlife.get_node("SouthSwan1") as Node2D
	var start: Vector2 = swan.position
	var land_starts: Dictionary = {}
	for critter: Node2D in wildlife.get_children():
		if critter.get_meta(&"habitat", &"water") == &"land":
			land_starts[critter] = critter.position
	await wait_seconds(1.5)
	assert_gt(swan.position.distance_to(start), 2.0)
	assert_eq(swan.sprite.animation, &"swim_down")
	var land_moving: Dictionary = {&"capybara": false, &"frog": false, &"swan": false}
	for critter: Node2D in land_starts:
		if critter.position.distance_to(land_starts[critter]) > 1.0:
			land_moving[critter.get_meta(&"species")] = true
	for species: StringName in land_moving:
		assert_true(bool(land_moving[species]), "Land " + String(species) + " actually moves")
	for critter: Node2D in wildlife.get_children():
		if critter.get_meta(&"species") == &"frog":
			assert_true((critter.get_node("Sprite") as AnimatedSprite2D).is_playing())

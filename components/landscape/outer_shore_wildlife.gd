extends Node2D
## Các cụm động vật hoang dã dọc sông phía tây và hồ phía nam.
## Tuyến bơi nằm trên nước; capybara, ếch và thiên nga trên bờ dùng tuyến đất khô.
const Swimmer = preload("res://components/landscape/shore_swimmer.gd")
const Frog = preload("res://components/animals/pond_critter.gd")
const GroundCritter = preload("res://components/landscape/ambient_ground_critter.gd")
const LAND_CAPY: SpriteFrames = preload("res://sprite_frames/animals/kapybara_land_frames.tres")
const CAPY: SpriteFrames = preload("res://sprite_frames/animals/kapybara_frames.tres")
const ALBINO: SpriteFrames = preload("res://sprite_frames/animals/albino_kapybara_frames.tres")
const SWANS: Array[SpriteFrames] = [preload("res://sprite_frames/animals/swan_01_frames.tres"), preload("res://sprite_frames/animals/swan_02_frames.tres"), preload("res://sprite_frames/animals/swan_03_frames.tres")]
const FROGS: Array[SpriteFrames] = [preload("res://sprite_frames/animals/frog_01_frames.tres"), preload("res://sprite_frames/animals/frog_02_frames.tres")]
const PAD: Texture2D = preload("res://assets/Outdoor decoration/Outdoor_Decor_Animations/Water_Decor_Animations/Water_Plants/Lillypad_Green_2_Anim.png")
var water: TileMapLayer
var _capy_material: ShaderMaterial
var _occupied: Array[Vector2] = []
var _ground: TileMapLayer
var _land_exclusions: Array[TileMapLayer] = []
var _land_obstacles: Array[Rect2] = []

func _ready() -> void:
	water = get_parent().get_node("Water") as TileMapLayer
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_capy_material = ShaderMaterial.new()
	_capy_material.shader = preload("res://shaders/kapybara_water_key.gdshader")
	# Spread groups over the visible west/south shoreline, leaving the farm's
	# productive pond and the eastern meadow wildlife unchanged.
	for index: int in range(6):
		var point: Vector2 = _find_water(Vector2(24, 144 + index * 248), true)
		if point.is_finite():
			_add_swimmer(point, true, index, "West")
			_add_frog(point + Vector2(0, 48), index, "West")
		var bird: Vector2 = _find_water(Vector2(32, 240 + index * 248), true)
		if bird.is_finite():
			_add_swimmer(bird, false, index, "West")
	for index: int in range(6):
		var point: Vector2 = _find_water(Vector2(192 + index * 432, 1632), false)
		if point.is_finite():
			_add_swimmer(point, true, index, "South")
			_add_frog(point + Vector2(72, -8), index, "South")
		var bird: Vector2 = _find_water(Vector2(320 + index * 432, 1632), false)
		if bird.is_finite():
			_add_swimmer(bird, false, index, "South")
	_prepare_bank()
	for index: int in range(5):
		_add_bank_group(Vector2(80, 176 + index * 288), index, "West")
		_add_bank_group(Vector2(240 + index * 480, 1544), index, "South")

func _prepare_bank() -> void:
	var world: Node = get_parent()
	_ground = world.get_node("Ground") as TileMapLayer
	for node: Node in world.find_children("*", "TileMapLayer", true, false):
		var layer: TileMapLayer = node as TileMapLayer
		var label: String = String(layer.name)
		if label in ["Road", "FarmLand", "DrySoil", "WetSoil", "FieldBoundaries", "Fence", "GreenFence", "Tree", "Trees"] or label.contains("Trail") or label.contains("Path") or label.contains("Forecourt"):
			_land_exclusions.append(layer)
	for node: Node in world.find_children("*", "CollisionShape2D", true, false):
		var collision: CollisionShape2D = node as CollisionShape2D
		var body: PhysicsBody2D = collision.get_parent() as PhysicsBody2D
		if body != null and (body.collision_layer & 17) != 0 and not collision.disabled and collision.shape != null:
			_land_obstacles.append(collision.global_transform * collision.shape.get_rect())

## Chân và toàn tuyến đi phải ở đất khô, ngoài đường, ruộng, hàng rào và nhà.
func is_walkable_bank(point: Vector2) -> bool:
	if not Rect2(16, 32, 2512, 1632).has_point(point):
		return false
	for offset: Vector2 in [Vector2.ZERO, Vector2(-10, -6), Vector2(10, -6), Vector2(-10, 6), Vector2(10, 6)]:
		var sample: Vector2 = point + offset
		if _ground.get_cell_source_id(_ground.local_to_map(_ground.to_local(sample))) < 0 or water.get_cell_source_id(water.local_to_map(water.to_local(sample))) >= 0:
			return false
		for layer: TileMapLayer in _land_exclusions:
			if layer.get_cell_source_id(layer.local_to_map(layer.to_local(sample))) >= 0:
				return false
	for bounds: Rect2 in _land_obstacles:
		if bounds.grow(10.0).has_point(point):
			return false
	return true

func _find_bank(desired: Vector2) -> Vector2:
	var best: Vector2 = Vector2.INF
	var distance: float = INF
	for y: int in range(-64, 65, 16):
		for x: int in range(-64, 65, 16):
			var point: Vector2 = desired + Vector2(x, y)
			var score: float = point.distance_squared_to(desired)
			if score >= distance or not is_walkable_bank(point):
				continue
			var crowded: bool = false
			for occupied: Vector2 in _occupied:
				if occupied.distance_to(point) < 36.0:
					crowded = true
					break
			if not crowded:
				best = point
				distance = score
	return best

func _bank_route_clear(start: Vector2, finish: Vector2) -> bool:
	for step: int in range(9):
		if not is_walkable_bank(start.lerp(finish, float(step) / 8.0)):
			return false
	return true

func _add_bank_group(desired: Vector2, index: int, shore: String) -> void:
	for species: StringName in [&"capybara", &"frog", &"swan"]:
		var spread: Vector2 = Vector2(40, 32) if species == &"frog" else Vector2(-48, 32) if species == &"swan" else Vector2.ZERO
		var point: Vector2 = _find_bank(desired + spread)
		if not point.is_finite():
			continue
		var offset: Vector2 = Vector2.ZERO
		for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]:
			var candidate: Vector2 = direction * (12.0 if species == &"frog" else 24.0)
			if _bank_route_clear(point, point + candidate):
				offset = candidate
				break
		var critter: Node2D
		if species == &"frog":
			critter = Frog.new()
		else:
			critter = GroundCritter.new()
		critter.name = shore + "Bank" + String(species).capitalize() + str(index + 1)
		critter.position = point
		critter.set_meta(&"species", species)
		critter.set_meta(&"shore", shore)
		critter.set_meta(&"habitat", &"land")
		critter.roam_offset = offset
		critter.initial_delay = 0.5 + index * 0.4
		critter.rest_seconds = 3.0 + index * 0.3
		if species == &"swan":
			critter.idle_animation = &"idle_down"
			critter.walk_animation = &"walk_down"
			critter.shadow_radius = 5.0
			critter.walk_speed = 9.0
		var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
		sprite.name = "Sprite"
		sprite.sprite_frames = LAND_CAPY if species == &"capybara" else SWANS[index % SWANS.size()] if species == &"swan" else FROGS[index % FROGS.size()]
		sprite.offset.y = -10.0 if species == &"capybara" else -7.0 if species == &"swan" else -5.0
		critter.add_child(sprite)
		_occupied.append(point)
		add_child(critter)

## Dùng cả góc và tâm để không đặt nửa sprite lên bờ/cạnh màn hình.
func is_open_water(point: Vector2, margin: float = 12.0) -> bool:
	if point.x < margin or point.y < margin or point.x > 2544.0 - margin or point.y > 1696.0 - margin:
		return false
	for offset: Vector2 in [Vector2.ZERO, Vector2(-margin, -margin), Vector2(margin, -margin), Vector2(-margin, margin), Vector2(margin, margin)]:
		if water.get_cell_atlas_coords(water.local_to_map(water.to_local(point + offset))) != Vector2i(1, 1):
			return false
	return true

func _find_water(desired: Vector2, west: bool) -> Vector2:
	var best: Vector2 = Vector2.INF
	var distance: float = INF
	for along: int in range(-96, 97, 8):
		for across: int in range(-16, 25, 8):
			var candidate: Vector2 = desired + (Vector2(across, along) if west else Vector2(along, across))
			if not is_open_water(candidate):
				continue
			var crowded: bool = false
			for point: Vector2 in _occupied:
				if point.distance_squared_to(candidate) < 32.0 * 32.0:
					crowded = true
					break
			if crowded:
				continue
			var score: float = candidate.distance_squared_to(desired)
			if score < distance:
				best = candidate
				distance = score
	return best

func _route_clear(start: Vector2, finish: Vector2) -> bool:
	var samples: int = ceili(start.distance_to(finish) / 8.0)
	for step: int in range(samples + 1):
		if not is_open_water(start.lerp(finish, float(step) / maxi(1, samples))):
			return false
	return true

func _add_swimmer(point: Vector2, capybara: bool, index: int, shore: String) -> void:
	var swimmer: Swimmer = Swimmer.new()
	_occupied.append(point)
	swimmer.name = shore + ("Capybara" if capybara else "Swan") + str(index + 1)
	swimmer.position = point
	swimmer.set_meta(&"species", &"capybara" if capybara else &"swan")
	swimmer.set_meta(&"shore", shore)
	swimmer.frames = (CAPY if index % 2 == 0 else ALBINO) if capybara else SWANS[index % SWANS.size()]
	swimmer.initial_delay = 0.5 + float(index % 4) * 0.65
	swimmer.swim_speed = 5.0 if capybara else 10.0
	if capybara:
		swimmer.material = _capy_material
		swimmer.swim_animation = &"idle"
		swimmer.idle_animation = &"idle"
	var offset: Vector2 = Vector2.ZERO
	var directions: Array = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT] if shore == "West" else [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]
	for direction: Vector2 in directions:
		for length: float in [80.0, 48.0, 24.0, 16.0]:
			if _route_clear(point, point + direction * length):
				offset = direction * length
				break
		if not offset.is_zero_approx():
			break
	swimmer.roam_offset = offset
	if offset.is_zero_approx():
		# Isolated pockets still have animated wildlife, without a zero-time loop.
		swimmer.swim_speed = 5.0
	add_child(swimmer)

func _add_frog(desired: Vector2, index: int, shore: String) -> void:
	var point: Vector2 = _find_water(desired, shore == "West")
	if not point.is_finite():
		return
	var frog: Frog = Frog.new()
	_occupied.append(point)
	frog.name = shore + "LilyFrog" + str(index + 1)
	frog.position = point
	frog.set_meta(&"species", &"frog")
	frog.set_meta(&"shore", shore)
	frog.initial_delay = 0.7 + float(index % 4) * 0.6
	frog.rest_seconds = 3.0 + float(index % 3)
	var pad: Sprite2D = Sprite2D.new()
	pad.name = "LilyPad"
	pad.texture = PAD
	pad.region_enabled = true
	pad.region_rect = Rect2(0, 0, 16, 16)
	pad.position.y = -2.0
	frog.add_child(pad)
	var sprite: AnimatedSprite2D = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = FROGS[index % FROGS.size()]
	sprite.offset.y = -5.0
	frog.add_child(sprite)
	add_child(frog)

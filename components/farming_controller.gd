class_name FarmingController
extends Node
## Điều phối đất canh tác, cây trồng, độ ẩm và các thao tác gieo, tưới, chăm sóc, thu hoạch.
## Đồng bộ thay đổi với lịch sinh trưởng, thời tiết, đất mở khóa và hệ thống lưu.

@export var ground: TileMapLayer

const CROP_SCENE: PackedScene = preload("res://scenes/crops/crop.tscn")

signal soil_changed(cell: Vector2i, previous: int, current: int)
signal action_committed(condition: StringName, amount: int)
signal crop_planted(cell: Vector2i, crop: Node2D)
signal crop_harvested(cell: Vector2i)
signal crop_treated(cell: Vector2i)
signal quality_harvest_yielded(item: ItemDefinition, amount: int, at: Vector2, inventory: InventoryComponent, tier: int)
signal crop_lost(inventory: InventoryComponent)
signal harvest_yielded(item: ItemDefinition, amount: int, at: Vector2, inventory: InventoryComponent)

enum Soil { UNTILLED, DRY, WET }

@export var farmland: TileMapLayer
@export var dry_soil: TileMapLayer
@export var wet_soil: TileMapLayer
@export var dry_terrain_set: int = 0
@export var dry_terrain: int = 0
@export var wet_terrain_set: int = 0
@export var wet_terrain: int = 0
@export_flags_2d_physics var obstacle_mask: int = 1
@export var time_manager: FarmClock
var fertility: FertileSoil = FertileSoil.new()
var apiary: ApiarySystem
var weather: WeatherSchedule
var sync_weather: Callable
var trees: TreePlantation
const SOIL_MOISTURE_SECONDS: float = 21600.0
var defer_soil_edges: bool = false
var _soil_edges_dirty: bool = false
var _moisture: Dictionary[Vector2i, float] = {}
var land: LandExpansionState
var _crops: Dictionary[Vector2i, Crop] = {}
var _growth: GrowthSchedule = GrowthSchedule.new()
var _harvesting: bool = false
var _area_busy: bool = false
var _layers_dirty: bool = true
var _farming_layers: Array[TileMapLayer] = []

## Cho biết có cây trồng được quản lý trên đồng.
func has_planted_crops() -> bool:
	return not _crops.is_empty()

# Runtime occupation, for future crops/placed objects without a physics body.
var _occupied: Dictionary[Vector2i, bool] = {}

func _ready() -> void:
	add_to_group("farming_controller")
	get_parent().child_entered_tree.connect(_farming_layer_changed)
	get_parent().child_exiting_tree.connect(_farming_layer_changed)
	if time_manager == null:
		time_manager = TimeManager
	if time_manager != null:
		time_manager.tick.connect(_refresh_crops)

## Đổi tọa độ thế giới sang ô của lớp đất canh tác.
func world_to_cell(world_position: Vector2) -> Vector2i:
	return farmland.local_to_map(farmland.to_local(world_position))

## Trả trạng thái đất ướt, đất khô hoặc chưa cày tại ô.
func get_soil_state(cell: Vector2i) -> Soil:
	if _has_terrain(wet_soil, cell, wet_terrain_set, wet_terrain):
		return Soil.WET
	if _has_terrain(dry_soil, cell, dry_terrain_set, dry_terrain):
		return Soil.DRY
	return Soil.UNTILLED

## Kiểm tra ô chưa cày và các ràng buộc canh tác cho nhân vật.
func can_till(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	return get_soil_state(cell) == Soil.UNTILLED and _allowed(cell, &"can_till", actor)

## Kiểm tra ô đất khô có thể được tưới.
func can_water(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	return get_soil_state(cell) == Soil.DRY and _allowed(cell, &"can_water", actor)

## Kiểm tra ô đã cày, chưa có cây và được phép trồng.
func can_plant(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	return get_crop(cell) == null and get_soil_state(cell) != Soil.UNTILLED and _allowed(cell, &"can_plant", actor)

## Lấy cây tại ô, hoặc null nếu không có node hợp lệ.
func get_crop(cell: Vector2i) -> Crop:
	var crop: Crop = _crops.get(cell) as Crop
	return crop if is_instance_valid(crop) else null

## Trồng hạt từ ô túi sau khi kiểm tra điều kiện và số lượng; trả kết quả.
func plant(cell: Vector2i, inventory: InventoryComponent, slot_index: int, actor: PhysicsBody2D = null) -> bool:
	if _area_busy or inventory == null or time_manager == null or not can_plant(cell, actor):
		return false
	var stack: Dictionary = inventory.slot(slot_index)
	var seed: ItemDefinition = stack.item as ItemDefinition
	if seed == null or stack.count < 1 or seed.item_type != ItemDefinition.ItemType.SEED:
		return false
	var definition: CropDefinition = seed.crop as CropDefinition
	if definition == null or not definition.is_valid():
		return false
	if apiary != null:
		apiary.sync()
	var crop: Crop = CROP_SCENE.instantiate() as Crop
	crop.time_manager = time_manager
	get_parent().add_child(crop)
	# The sprite frame is 16x32; anchor its bottom at the bottom of the soil cell.
	var center: Vector2 = farmland.map_to_local(cell) + Vector2(0, farmland.tile_set.tile_size.y * 0.5)
	crop.global_transform = farmland.global_transform * Transform2D(0.0, center)
	crop.configure(definition, time_manager.now())
	_initialize_quality(cell, crop)
	crop.play_sprout()
	_schedule_crop(crop)
	_crops[cell] = crop
	inventory.remove_from_slot(slot_index, 1)
	crop_planted.emit(cell, crop)
	action_committed.emit(&"plant", 1)
	return true

## Tính số lượng thu hoạch theo cây, độ màu mỡ và tình trạng.
func harvest_amount(cell: Vector2i) -> int:
	var crop: Crop = get_crop(cell)
	return crop.conditions.amount(fertility.amount(cell,crop.definition.harvest_amount)) if crop != null else 0

## Đồng bộ cây rồi kiểm tra độ chín, vùng đất và sản phẩm hợp lệ.
func can_harvest(cell: Vector2i) -> bool:
	var crop: Crop = get_crop(cell)
	if crop == null or time_manager == null or (land != null and not land.is_unlocked(cell)):
		return false
	if apiary != null:
		apiary.sync()
	crop.refresh(time_manager.now())
	return crop.is_mature() and crop.definition.has_valid_harvest()

# THỨ TỰ THU HOẠCH — phần bảo toàn dữ liệu, cần giữ dù thay hiệu ứng hay UI.
# 1) Xác nhận cây chín và túi đủ chỗ cho toàn bộ yield trước khi xóa cây.
# 2) Khóa _harvesting trước inventory.add, vì changed có thể gọi lại harvest ngay trong lệnh add.
# 3) Cộng đồ đúng một lần, gỡ cây khỏi dữ liệu/lịch lớn, rồi phát sự kiện cho phần hình ảnh.
# Nếu bỏ kiểm tra sức chứa, có thể mất cây khi chưa nhận đủ nông sản; nếu bỏ khóa, có thể nhân đôi.
# Cây mờ đi và icon bay về sau đó chỉ là trình bày, không được cộng thêm phần thưởng ở cuối hiệu ứng.
## Thu hoạch vào kho khi cây chín và kho đủ sức chứa; trả kết quả.
func harvest(cell: Vector2i, inventory: InventoryComponent) -> bool:
	if _harvesting or inventory == null or not can_harvest(cell):
		return false
	var crop: Crop = get_crop(cell)
	var produce: ItemDefinition = crop.definition.harvest_item as ItemDefinition
	var requested: int = harvest_amount(cell)
	if inventory.capacity_for(produce, crop.harvest_tier()) < requested:
		inventory.report_capacity_blocked(produce, requested, crop.harvest_tier())
		return false
	var origin: Vector2 = farmland.to_global(farmland.map_to_local(cell))
	_harvesting = true
	var accepted: int = inventory.add(produce, requested, crop.harvest_tier()) if requested > 0 else 0
	if accepted == 0 and requested > 0:
		_harvesting = false
		return false
	_crops.erase(cell)
	_growth.cancel(crop)
	crop.retire_after_harvest()
	crop_harvested.emit(cell)
	if requested == 0:
		crop_lost.emit(inventory)
	if accepted > 0:
		harvest_yielded.emit(produce, accepted, origin, inventory)
		quality_harvest_yielded.emit(produce, accepted, origin, inventory, crop.harvest_tier())
	action_committed.emit(&"harvest", 1)
	_harvesting = false
	return true

func _refresh_crops(timestamp: float) -> void:
	if apiary != null:
		apiary.advance(timestamp)
	for crop: Crop in _growth.take_due(timestamp):
		crop.refresh(timestamp)
		_schedule_crop(crop)

# 4 hình tương ứng stage 0..3, nên các mốc chuyển là 1/3, 2/3 và 3/3 thời gian lớn.
# Deadline kế tiếp = planted_at + (stage + 1)/3 * tổng thời gian; sau mỗi mốc mới đặt lịch tiếp.
# Không cần chạy refresh trên mọi cây mỗi tick. Nếu đổi số stage, phải đổi cả công thức này
# và cách tính stage trong Crop.refresh, nếu không lịch và hình ảnh sẽ lệch nhau.
func _schedule_crop(crop: Crop) -> void:
	if not crop.is_mature():
		_growth.schedule(crop, crop.planted_at + float(crop.stage + 1) / 3.0 * (crop.matures_at - crop.planted_at))

## Hủy sự kiện sinh trưởng đã lên lịch của cây.
func unschedule_crop(crop: Crop) -> void:
	_growth.cancel(crop)

## Hủy lịch cũ và lập lại sự kiện sinh trưởng theo trạng thái cây.
func reschedule_crop(crop: Crop) -> void:
	_growth.cancel(crop)
	_schedule_crop(crop)

## Trả các ô đang có cây được quản lý.
func crop_cells() -> Array[Vector2i]:
	return _crops.keys()

## Ghi trạng thái đất và độ ẩm thành danh sách phục vụ lưu game.
func capture_soil() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if farmland == null or farmland.tile_set == null:
		return result
	var wet_cells: Dictionary[Vector2i, bool] = {}
	if wet_soil != null and wet_soil.tile_set != null:
		for point: Vector2i in wet_soil.get_used_cells():
			var data: TileData = wet_soil.get_cell_tile_data(point)
			if data != null and data.terrain_set == wet_terrain_set and data.terrain == wet_terrain:
				var cell: Vector2i = world_to_cell(wet_soil.to_global(wet_soil.map_to_local(point)))
				if not wet_cells.has(cell):
					wet_cells[cell] = true
					result.append({"cell": [cell.x, cell.y], "state": Soil.WET, "moisture": _moisture.get(cell, SOIL_MOISTURE_SECONDS)})
	if dry_soil != null and dry_soil.tile_set != null:
		var dry_cells: Dictionary[Vector2i, bool] = {}
		for point: Vector2i in dry_soil.get_used_cells():
			var data: TileData = dry_soil.get_cell_tile_data(point)
			if data != null and data.terrain_set == dry_terrain_set and data.terrain == dry_terrain:
				var cell: Vector2i = world_to_cell(dry_soil.to_global(dry_soil.map_to_local(point)))
				if not wet_cells.has(cell) and not dry_cells.has(cell):
					dry_cells[cell] = true
					result.append({"cell": [cell.x, cell.y], "state": Soil.DRY, "moisture": 0.0})
	return result

## Kiểm tra terrain đất khô và ướt hợp lệ trước khi khôi phục.
func can_restore_soil() -> bool:
	return _valid_terrain(dry_soil, dry_terrain_set, dry_terrain) and _valid_terrain(wet_soil, wet_terrain_set, wet_terrain)

## Xóa trạng thái cây và lịch cũ, sau đó khôi phục dữ liệu đất.
func restore_soil(records: Array, planted_cells: Dictionary[Vector2i, bool] = {}) -> void:
	# Retiring visuals have already left the logical crop dictionary.
	for child: Node in get_parent().get_children():
		if child is Crop and child.is_retiring():
			child.free()
	_growth.clear()
	for crop: Crop in _crops.values():
		if is_instance_valid(crop):
			crop.free()
	_crops.clear()
	if apiary != null:
		apiary.invalidate_sources()
	dry_soil.clear()
	wet_soil.clear()
	_moisture.clear()
	var dry: Array[Vector2i] = []
	var wet: Array[Vector2i] = []
	for record: Dictionary in records:
		var cell: Vector2i = Vector2i(int(record.cell[0]), int(record.cell[1]))
		# Keep soil for crops planted before a map update blocked the plot.
		if not planted_cells.has(cell) and is_farming_blocked_by_overlay(cell):
			continue
		dry.append(_layer_cell(dry_soil, cell))
		if int(record.state) == Soil.WET:
			_moisture[cell] = float(record.get("moisture", SOIL_MOISTURE_SECONDS))
			wet.append(_layer_cell(wet_soil, cell))
	if not dry.is_empty():
		dry_soil.set_cells_terrain_connect(dry, dry_terrain_set, dry_terrain, false)
	if not wet.is_empty():
		wet_soil.set_cells_terrain_connect(wet, wet_terrain_set, wet_terrain, false)

## Tạo lại cây tại ô từ định nghĩa, thời gian sinh trưởng và trạng thái chăm sóc đã lưu.
func restore_crop(cell: Vector2i, definition: CropDefinition, planted: float, deadline: float, progress: float, now: float, fertilized: bool = false, pollination_reduction: float = 0.0, watered: bool = false, root_boost: bool = false, condition_data: Dictionary = {}) -> void:
	var crop: Crop = CROP_SCENE.instantiate() as Crop
	crop.time_manager = time_manager
	get_parent().add_child(crop)
	var center: Vector2 = farmland.map_to_local(cell) + Vector2(0, farmland.tile_set.tile_size.y * 0.5)
	crop.global_transform = farmland.global_transform * Transform2D(0.0, center)
	crop.restore_progress(definition, planted, deadline, progress, now, fertilized, pollination_reduction, watered, root_boost, condition_data)
	_schedule_crop(crop)
	_crops[cell] = crop
	if apiary != null:
		apiary.invalidate_sources()

## Kiểm tra ô có được đánh dấu bị đối tượng chiếm dụng.
func cell_is_occupied(cell: Vector2i) -> bool:
	return _occupied.has(cell)

## Đánh dấu hoặc giải phóng ô bị đối tượng chiếm dụng.
func set_cell_occupied(cell: Vector2i, occupied: bool) -> void:
	if occupied:
		_occupied[cell] = true
	else:
		_occupied.erase(cell)

## Cày một ô hợp lệ thành đất khô và phát sự kiện thay đổi.
func till(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	if _area_busy or not _valid_terrain(dry_soil, dry_terrain_set, dry_terrain) or not can_till(cell, actor):
		return false
	dry_soil.set_cells_terrain_connect([_layer_cell(dry_soil, cell)], dry_terrain_set, dry_terrain, false)
	if get_soil_state(cell) != Soil.DRY:
		return false
	soil_changed.emit(cell, Soil.UNTILLED, Soil.DRY)
	action_committed.emit(&"till", 1)
	return true

## Tưới một ô đất khô hợp lệ, đồng bộ thời tiết và cập nhật độ ẩm.
func water(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	if _area_busy:
		return false
	if sync_weather.is_valid():
		sync_weather.call(time_manager.now())
	if not _valid_terrain(wet_soil, wet_terrain_set, wet_terrain) or not can_water(cell, actor):
		return false
	# Keep the continuous tilled bed below wet patches, avoiding gaps at dry/wet seams.
	wet_soil.set_cells_terrain_connect([_layer_cell(wet_soil, cell)], wet_terrain_set, wet_terrain, false)
	if get_soil_state(cell) != Soil.WET:
		return false
	var crop: Crop = get_crop(cell)
	if crop != null:
		crop.mark_watered()
		crop.react(4.0)
	_moisture[cell] = SOIL_MOISTURE_SECONDS
	soil_changed.emit(cell, Soil.DRY, Soil.WET)
	if crop != null:
		action_committed.emit(&"water_crop", 1)
	return true

func _layer_cell(layer: TileMapLayer, cell: Vector2i) -> Vector2i:
	return layer.local_to_map(layer.to_local(farmland.to_global(farmland.map_to_local(cell))))

## Cho biết một thao tác theo vùng đang được áp dụng.
func is_area_busy() -> bool:
	return _area_busy

## Áp dụng thao tác công cụ trên nhiều ô; trả số ô thay đổi và số hạt tiêu thụ.
func apply_area(action: StringName, targets: Array[Vector2i], inventory: InventoryComponent = null, slot: int = -1, seed: ItemDefinition = null, actor: PhysicsBody2D = null, shared: bool = false) -> Dictionary:
	var result: Dictionary = {"changed": 0, "seed_spent": 0}
	if _area_busy or targets.is_empty() or targets.size() > ToolUpgradeState.MAX_LEVEL * ToolUpgradeState.MAX_LEVEL or FarmingAreaPolicy.tool_for(action).is_empty() or time_manager == null:
		return result
	if (action == &"tool" and not _valid_terrain(dry_soil, dry_terrain_set, dry_terrain)) or (action == &"water" and not _valid_terrain(wet_soil, wet_terrain_set, wet_terrain)):
		return result
	if action == &"plant" and (inventory == null or seed == null or seed.item_type != ItemDefinition.ItemType.SEED or not seed.crop is CropDefinition or not seed.crop.is_valid() or (not shared and inventory.slot(slot).item != seed)):
		return result
	_area_busy = true
	if action == &"water" and sync_weather.is_valid():
		sync_weather.call(time_manager.now())
	if action == &"plant" and apiary != null:
		apiary.sync()
	var selected: Array[Vector2i] = []
	var unique: Array[Vector2i] = []
	for cell: Vector2i in targets:
		if not unique.has(cell):
			unique.append(cell)
	for row: Dictionary in FarmingAreaPolicy.evaluate(self, action, unique, inventory, slot, actor, seed, shared):
		if row.ready and not selected.has(row.cell):
			selected.append(row.cell)
	if selected.is_empty():
		_area_busy = false
		return result
	var tree_changes: int = 0
	if action == &"tool" and actor is FarmPlayer and trees != null:
		for i: int in range(selected.size() - 1, -1, -1):
			var cell: Vector2i = selected[i]
			var tree: TimberTree = trees.tool_target(cell)
			if tree != null:
				if trees.can_dig(cell, inventory) and tree.dig(inventory):
					tree_changes += 1
				selected.remove_at(i)
	var committed: Array[Vector2i] = []
	var crops: Array[Crop] = []
	var watered_crops: int = 0
	var timestamp: float = time_manager.now()
	if action == &"plant":
		# No observer sees spent seeds without the complete crop batch in the model.
		for cell: Vector2i in selected:
			var crop: Crop = CROP_SCENE.instantiate() as Crop
			crop.time_manager = time_manager
			get_parent().add_child(crop)
			var center: Vector2 = farmland.map_to_local(cell) + Vector2(0, farmland.tile_set.tile_size.y * 0.5)
			crop.global_transform = farmland.global_transform * Transform2D(0.0, center)
			crop.configure(seed.crop as CropDefinition, timestamp)
			_initialize_quality(cell, crop)
			_schedule_crop(crop)
			_crops[cell] = crop
			crop.play_sprout()
			crops.append(crop)
			committed.append(cell)
		result.seed_spent = inventory.remove(seed.item_id, committed.size(), false) if shared else inventory.remove_from_slot(slot, committed.size(), false)
	else:
		var layer: TileMapLayer = dry_soil if action == &"tool" else wet_soil
		var layer_cells: Array[Vector2i] = []
		for cell: Vector2i in selected:
			layer_cells.append(_layer_cell(layer, cell))
		layer.set_cells_terrain_connect(layer_cells, dry_terrain_set if action == &"tool" else wet_terrain_set, dry_terrain if action == &"tool" else wet_terrain, false)
		for cell: Vector2i in selected:
			if get_soil_state(cell) != (Soil.DRY if action == &"tool" else Soil.WET):
				continue
			committed.append(cell)
			if action == &"water":
				_moisture[cell] = SOIL_MOISTURE_SECONDS
				var crop: Crop = get_crop(cell)
				if crop != null:
					crop.mark_watered()
					crop.react(4.0)
					watered_crops += 1
	result.changed = committed.size() + tree_changes
	if action == &"plant":
		inventory.changed.emit()
		for i: int in range(committed.size()):
			crop_planted.emit(committed[i], crops[i])
	elif not committed.is_empty():
		for cell: Vector2i in committed:
			soil_changed.emit(cell, Soil.UNTILLED if action == &"tool" else Soil.DRY, Soil.DRY if action == &"tool" else Soil.WET)
	if not committed.is_empty() and action != &"water":
		action_committed.emit(&"till" if action == &"tool" else &"plant", committed.size())
	if watered_crops > 0:
		action_committed.emit(&"water_crop", watered_crops)
	_area_busy = false
	return result

func _has_terrain(layer: TileMapLayer, cell: Vector2i, set_id: int, terrain_id: int) -> bool:
	if farmland == null or farmland.tile_set == null or layer == null or layer.tile_set == null:
		return false
	var data: TileData = layer.get_cell_tile_data(_layer_cell(layer, cell))
	return data != null and data.terrain_set == set_id and data.terrain == terrain_id

func _valid_terrain(layer: TileMapLayer, set_id: int, terrain_id: int) -> bool:
	return layer != null and layer.tile_set != null and set_id >= 0 and set_id < layer.tile_set.get_terrain_sets_count() and terrain_id >= 0 and terrain_id < layer.tile_set.get_terrains_count(set_id)

# Quyền can_till/can_water/can_plant là ba quyền độc lập; thiếu dữ liệu mặc định là không được.
# Kiểm tra thêm overlay có blocks_farming và vật cản physics để ô cỏ hợp lệ không cho trồng
# xuyên qua công trình/cây cối ở lớp khác. Nếu chỉ xét tile nền, có thể cuốc dưới nhà/hàng rào.
# query.exclude bỏ chính player khi kiểm tra, nếu không chân player cũng có thể chặn thao tác.
func _farming_layer_changed(node: Node) -> void:
	if node is TileMapLayer:
		_layers_dirty = true

func _allowed(cell: Vector2i, permission: StringName, actor: PhysicsBody2D) -> bool:
	if farmland == null or farmland.tile_set == null or _occupied.has(cell) or (land != null and not land.is_unlocked(cell)):
		return false
	var data: TileData = farmland.get_cell_tile_data(cell)
	# Missing permission is deliberately denied; borders/unmarked grass stay protected.
	if data == null or not data.has_custom_data(permission) or data.get_custom_data(permission) != true:
		return false
	if is_farming_blocked_by_overlay(cell):
		return false
	var center: Vector2 = farmland.to_global(farmland.map_to_local(cell))
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(farmland.tile_set.tile_size) * 0.8
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(farmland.global_transform.x, farmland.global_transform.y, center)
	query.collision_mask = obstacle_mask
	query.collide_with_areas = false
	if actor != null:
		query.exclude = [actor.get_rid()]
	return farmland.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

## Kiểm tra lớp bản đồ phủ có cản canh tác tại ô.
func is_farming_blocked_by_overlay(cell: Vector2i) -> bool:
	var center: Vector2 = farmland.to_global(farmland.map_to_local(cell))
	if _layers_dirty:
		_farming_layers.clear()
		for child: Node in get_parent().get_children():
			if child is TileMapLayer:
				_farming_layers.append(child as TileMapLayer)
		_layers_dirty = false
	for layer: TileMapLayer in _farming_layers:
		if not is_instance_valid(layer) or layer.tile_set == null:
			continue
		var tile: TileData = layer.get_cell_tile_data(layer.local_to_map(layer.to_local(center)))
		if tile != null and tile.has_custom_data("blocks_farming") and tile.get_custom_data("blocks_farming") == true:
			return true
	return false

## Trả lý do không thể bón phân tại ô, hoặc chuỗi rỗng khi hợp lệ.
func fertilizer_error(cell: Vector2i, actor: PhysicsBody2D = null, sync_apiary: bool = true) -> String:
	var crop: Crop = get_crop(cell)
	if crop == null or time_manager == null:
		return "No crop to fertilize."
	if not _allowed(cell, &"can_plant", actor):
		return "This plot is unavailable."
	if sync_apiary and apiary != null:
		apiary.sync()
	return crop.fertilizer_error(time_manager.now())

## Bón phân cho cây hợp lệ và cập nhật lịch sinh trưởng.
func fertilize(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	if not fertilizer_error(cell, actor).is_empty():
		return false
	var crop: Crop = get_crop(cell)
	if not crop.apply_fertilizer(time_manager.now()):
		return false
	_schedule_crop(crop)
	return true

## Tưới theo lô các ô canh tác đã mở; mưa không tác động vùng cỏ và biên còn khóa.
func rain_water() -> void:
	var dry: Array[Vector2i] = []
	var wet: Array[Vector2i] = []
	var changed: Array[Vector2i] = []
	for y: int in range(LandExpansionState.REGION.position.y, LandExpansionState.REGION.end.y):
		for x: int in range(LandExpansionState.REGION.position.x, LandExpansionState.REGION.end.x):
			var cell: Vector2i = Vector2i(x, y)
			if land != null and not land.is_unlocked(cell):
				continue
			if is_farming_blocked_by_overlay(cell):
				continue
			var tile: TileData = farmland.get_cell_tile_data(cell)
			if tile == null or not tile.get_custom_data("can_water"):
				continue
			if get_soil_state(cell) != Soil.WET:
				changed.append(cell)
			dry.append(_layer_cell(dry_soil, cell))
			wet.append(_layer_cell(wet_soil, cell))
			_moisture[cell] = SOIL_MOISTURE_SECONDS
			var crop: Crop = get_crop(cell)
			if crop != null:
				crop.mark_watered()
	if not dry.is_empty():
		dry_soil.set_cells_terrain_connect(dry, dry_terrain_set, dry_terrain, false)
		wet_soil.set_cells_terrain_connect(wet, wet_terrain_set, wet_terrain, false)
	for cell: Vector2i in changed:
		soil_changed.emit(cell, Soil.DRY, Soil.WET)

## Giảm thời gian ẩm và làm khô các ô đã hết độ ẩm.
func evaporate_soil(seconds: float) -> void:
	if seconds <= 0.0:
		return
	var expired: Array[Vector2i] = []
	for cell: Vector2i in _moisture.keys():
		_moisture[cell] = maxf(0.0, _moisture[cell] - seconds)
		if _moisture[cell] <= 0.0:
			expired.append(cell)
	for cell: Vector2i in expired:
		_moisture.erase(cell)
		wet_soil.erase_cell(_layer_cell(wet_soil, cell))
		soil_changed.emit(cell, Soil.WET, Soil.DRY)
	# Rebuild wet edges once, not for every dried tile.
	if not expired.is_empty():
		_soil_edges_dirty = true
		if not defer_soil_edges:
			flush_soil_edges()

## Cập nhật lại đường nối terrain của các ô ướt đang chờ.
func flush_soil_edges() -> void:
	if not _soil_edges_dirty:
		return
	_soil_edges_dirty = false
	var remaining: Array[Vector2i] = wet_soil.get_used_cells()
	if not remaining.is_empty():
		wet_soil.set_cells_terrain_connect(remaining, wet_terrain_set, wet_terrain, false)

func _initialize_quality(cell: Vector2i, crop: Crop) -> void:
	if float(_moisture.get(cell, 0)) > 0.0 or (weather != null and weather.weather_at(time_manager.now()) == WeatherSchedule.Weather.RAIN):
		crop.mark_watered()

## Trả lý do không thể dùng thuốc kích rễ hoặc chuỗi rỗng.
func root_error(cell: Vector2i, actor: PhysicsBody2D = null) -> String:
	var crop: Crop = get_crop(cell)
	if crop == null or time_manager == null:
		return "No crop to fertilize."
	if not _allowed(cell, &"can_plant", actor):
		return "This plot is unavailable."
	return crop.root_error()

## Dùng thuốc kích rễ khi cây và ô hợp lệ.
func apply_root(cell: Vector2i, actor: PhysicsBody2D = null) -> bool:
	return root_error(cell, actor).is_empty() and get_crop(cell).apply_root()

## Cho biết ô có mục tiêu cây lâu năm dùng được bằng công cụ.
func has_tree_tool_target(cell: Vector2i) -> bool:
	return trees != null and trees.tool_target(cell) != null

## Kiểm tra có thể cày đất hoặc đào cây tại ô.
func can_tool(cell: Vector2i, actor: PhysicsBody2D = null, inventory: InventoryComponent = null) -> bool:
	if can_till(cell, actor):
		return true
	return actor is FarmPlayer and trees != null and trees.can_dig(cell, inventory)

## Trả lý do không thể xử lý sâu hoặc cỏ, hoặc chuỗi rỗng.
func care_error(cell: Vector2i, pests: bool, actor: PhysicsBody2D = null) -> String:
	var crop: Crop = get_crop(cell)
	if crop == null or time_manager == null or not _allowed(cell, &"can_plant", actor):
		return "This plot is unavailable."
	if actor != null:
		var customer: FarmPlayer = actor as FarmPlayer
		if customer == null or not InteractionTarget.new(crop, InteractionTarget.Kind.CROP, customer).reachable_from(actor.global_position):
			return "Move closer to the crop."
	crop.refresh(time_manager.now())
	return "" if (crop.conditions.pests if pests else crop.conditions.weeds) else "This crop does not need that treatment."

## Xử lý sâu hoặc cỏ của cây hợp lệ và tùy chọn hiển thị hiệu ứng.
func treat_crop(cell: Vector2i, pests: bool, actor: PhysicsBody2D = null, show_effect: bool = true) -> bool:
	if not care_error(cell, pests, actor).is_empty():
		return false
	var crop: Crop = get_crop(cell)
	if show_effect and crop.condition_badges != null:
		var statuses: Array[StringName] = crop.condition_badges.active_statuses
		var index: int = statuses.find(&"pests" if pests else &"weeds")
		if index >= 0:
			var effect: Node2D = preload("res://components/interaction/crop_care_effect.gd").new()
			effect.pests = pests
			var width: float = 12.0 + statuses.size() * 16.0 + (statuses.size() - 1) * 4.0
			effect.start_position = crop.condition_badges.position + Vector2(-width * 0.5 + 14.0 + index * 20.0, -16.0)
			crop.add_child(effect)
	if pests:
		crop.conditions.pests = false
	else:
		crop.conditions.weeds = false
	crop._update_condition_visuals()
	crop.conditions_changed.emit()
	crop_treated.emit(cell)
	crop.react(7.0)
	action_committed.emit(&"treat_pests" if pests else &"clear_weeds", 1)
	return true

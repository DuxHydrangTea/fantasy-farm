extends Node2D
## Chạy thế giới thật, chuyển động vật lý và input tương tác, không dùng save cá nhân.
const WORLD: PackedScene = preload("res://world/main_world.tscn")
var world: FarmWorld
var checks: int = 0
var failures: Array[String] = []
var output: String = "res://output/npc_ambient"

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	get_tree().root.size = Vector2i(1280, 720)
	get_tree().root.title = "NPC ambient playtest"
	Engine.max_fps = 60
	_run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures.append(message)
		push_error(message)

func _frames(count: int) -> void:
	for frame: int in range(count):
		await get_tree().physics_frame

func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(output.path_join(label + ".png"))

func _run() -> void:
	world = WORLD.instantiate() as FarmWorld
	add_child(world)
	world.tool_upgrades.profile_ready = true
	world.land.state.restore_blocks(12, 4)
	world.weather.set_debug_hour(12)
	world.weather.set_weather(WeatherSchedule.Weather.SUNNY)
	world.player.wallet.set_balance(1000000)
	var merchants: Array[ShopMerchant] = []
	var starts: Dictionary = {}
	var travelled: Dictionary = {}
	for candidate: Node in get_tree().get_nodes_in_group(&"shop_merchants"):
		var npc: ShopMerchant = candidate as ShopMerchant
		if npc.ambient != null:
			merchants.append(npc)
			starts[npc] = npc.global_position
			travelled[npc] = 0.0
	world.player.global_position = Vector2(800, 900)
	world.player.state.set_physics_process(false)
	world.player.camera.position_smoothing_enabled = false
	world.player.camera.global_position = merchants[0].global_position
	for frame: int in range(600):
		await _frames(1)
		for npc: ShopMerchant in merchants:
			travelled[npc] = maxf(float(travelled[npc]), npc.global_position.distance_to(starts[npc]))
			if npc.global_position.distance_to(starts[npc]) > npc.ambient.roam_radius + 0.5:
				_check(false, "Roam escaped home: " + String(npc.name))
	for npc: ShopMerchant in merchants:
		_check(float(travelled[npc]) > 4.0, "Merchant actually walks: " + String(npc.name))
		print("NPC_MOVEMENT ", npc.name, " distance=", travelled[npc], " radius=", npc.ambient.roam_radius)
	await _capture("01-roaming")
	var merchant: ShopMerchant = world.get_node("LaiBuon") as ShopMerchant
	world.player.camera.global_position = merchant.global_position
	for direction: StringName in AnimationComponent.DIR_VECTORS:
		world.player.global_position = merchant.global_position + AnimationComponent.DIR_VECTORS[direction] * 32.0
		var stopped: Vector2 = merchant.global_position
		await _frames(12)
		_check(merchant.global_position.is_equal_approx(stopped), "Proximity stops movement: " + String(direction))
		_check(merchant.ambient.animation.facing_direction == direction, "Turns towards player: " + String(direction))
		await _capture("02-focus-" + String(direction))
	world.player.state.set_physics_process(true)
	world.player.animation.face(merchant.global_position - world.player.global_position)
	var event: InputEventAction = InputEventAction.new()
	event.action = &"harvest"
	event.pressed = true
	get_viewport().push_input(event, true)
	await _frames(1)
	event.pressed = false
	get_viewport().push_input(event, true)
	await _frames(8)
	_check(merchant.menu.is_open, "E input opens the moving merchant's shop")
	await _capture("03-shop-input")
	merchant.menu.close(false)
	world.player.state.set_physics_process(false)
	world.player.global_position = merchant.global_position + Vector2(160, 64)
	var stopped: Vector2 = merchant.global_position
	await _frames(50)
	_check(merchant.global_position.is_equal_approx(stopped), "NPC waits at least one second after focus ends")
	await _frames(180)
	_check(merchant.global_position.distance_to(stopped) > 2.0, "NPC resumes walking after focus delay")
	await _capture("04-resumed")
	_check(world.workers.hire("crop").is_empty(), "Can hire worker")
	var worker: WorkerActor = world.workers.actor_for("crop")
	var row: Dictionary = world.workers.record("crop")
	# No active work while testing the same idle behavior on a worker.
	world.workers.set_process(false)
	row.task = {}
	row.wake_at = INF
	row.active = false
	world.player.global_position = worker.global_position + Vector2(32, 0)
	world.player.camera.global_position = worker.global_position
	stopped = worker.global_position
	await _frames(12)
	_check(worker.ambient.focused and worker.global_position.is_equal_approx(stopped), "Idle worker stops near player")
	world.player.global_position = worker.global_position + Vector2(0, -32)
	await _frames(12)
	_check(worker.animation.facing_direction == &"up", "Idle worker turns continuously")
	await _capture("05-worker-focus")
	world.player.global_position += Vector2(200, 0)
	await _frames(240)
	_check(worker.global_position.distance_to(stopped) > 2.0, "Idle worker resumes walking")
	_check(worker.global_position.distance_to(worker.ambient.home) <= 80.5, "Idle worker remains local")
	await _capture("06-worker-roaming")
	var report: Dictionary = {"ok": failures.is_empty(), "checks": checks, "failures": failures, "personal_save_used": false}
	var file: FileAccess = FileAccess.open(output.path_join("report.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "  "))
	print("NPC_PLAYTEST ", JSON.stringify(report))
	get_tree().quit(0 if failures.is_empty() else 1)

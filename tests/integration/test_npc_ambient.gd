extends GutTest
const WORLD: PackedScene = preload("res://world/main_world.tscn")
var world: FarmWorld
var merchant: ShopMerchant

func before_each() -> void:
	world = WORLD.instantiate() as FarmWorld
	world.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(world)
	world.tool_upgrades.profile_ready = true
	world.land.state.restore_blocks(12, 4)
	merchant = world.get_node("LaiBuon") as ShopMerchant
	world.player.global_position = merchant.global_position + Vector2(300, 0)

func test_all_human_merchants_can_roam_but_signs_and_storage_stay_fixed() -> void:
	var count: int = 0
	for npc: Node in get_tree().get_nodes_in_group(&"shop_merchants"):
		var shop: ShopMerchant = npc as ShopMerchant
		if shop.interaction_sprite() is AnimatedSprite2D:
			assert_not_null(shop.ambient, String(shop.name))
			if shop.ambient != null:
				count += 1
				assert_true(shop.ambient.roam_radius >= 48.0 and shop.ambient.roam_radius <= 80.0)
		elif not shop is WorkerBoard or not (shop as WorkerBoard).worker_access:
			assert_null(shop.ambient, String(shop.name))
	assert_gte(count, 6)

func test_player_at_three_tiles_stops_npc_immediately_and_faces_player() -> void:
	var ambient: NpcAmbientBehaviour = merchant.ambient
	var start: Vector2 = merchant.global_position
	ambient.movement.set_target(start + Vector2(32, 0))
	ambient.body.velocity = Vector2(24, 0)
	world.player.global_position = start + Vector2(48, 0)
	merchant._physics_process(1.0 / 60.0)
	assert_true(ambient.focused)
	assert_eq(merchant.global_position, start)
	assert_eq(ambient.body.velocity, Vector2.ZERO)
	assert_eq(ambient.animation.facing_direction, &"right")
	assert_eq(ambient.animation.current_action, "idle")

func test_focus_tracks_player_continuously_in_every_direction() -> void:
	for direction: StringName in AnimationComponent.DIR_VECTORS:
		world.player.global_position = merchant.global_position + AnimationComponent.DIR_VECTORS[direction] * 32.0
		merchant._physics_process(0.016)
		assert_eq(merchant.ambient.animation.facing_direction, direction)
		assert_true(merchant.ambient.focused)

func test_just_outside_three_tiles_does_not_focus() -> void:
	world.player.global_position = merchant.global_position + Vector2(48.1, 0)
	assert_false(merchant.ambient.step_attention(0.016))
	assert_false(merchant.ambient.focused)

func test_leaving_focus_keeps_facing_and_waits_one_to_two_seconds() -> void:
	var ambient: NpcAmbientBehaviour = merchant.ambient
	world.player.global_position = merchant.global_position + Vector2(0, -32)
	assert_true(ambient.step_attention(0.0))
	world.player.global_position += Vector2(300, 0)
	assert_true(ambient.step_attention(0.0))
	assert_between(ambient.resume_remaining, 1.0, 2.0)
	assert_eq(ambient.animation.facing_direction, &"up")
	var delay: float = ambient.resume_remaining
	assert_true(ambient.step_attention(delay - 0.01))
	assert_true(ambient.step_attention(0.02))
	assert_false(ambient.step_attention(0.016))

func test_reentering_focus_cancels_resume_delay() -> void:
	var ambient: NpcAmbientBehaviour = merchant.ambient
	world.player.global_position = merchant.global_position + Vector2(20, 0)
	ambient.step_attention(0.0)
	world.player.global_position += Vector2(300, 0)
	ambient.step_attention(0.0)
	world.player.global_position = merchant.global_position + Vector2(-20, 0)
	assert_true(ambient.step_attention(0.5))
	assert_true(ambient.focused)
	assert_eq(ambient.resume_remaining, 0.0)
	assert_eq(ambient.animation.facing_direction, &"left")

func test_open_shop_holds_attention_even_outside_proximity() -> void:
	world.player.global_position = merchant.global_position + Vector2(0, 32)
	assert_true(merchant.open_shop(world.player))
	world.player.global_position = merchant.global_position + Vector2(200, 0)
	merchant._physics_process(0.016)
	assert_true(merchant.ambient.focused)
	assert_eq(merchant.ambient.animation.facing_direction, &"right")
	merchant.menu.close(false)
	merchant._physics_process(0.0)
	assert_between(merchant.ambient.resume_remaining, 1.0, 2.0)

func test_idle_worker_focuses_but_work_is_not_interrupted() -> void:
	world.player.wallet.set_balance(1000000)
	assert_eq(world.workers.hire("crop"), "")
	var actor: WorkerActor = world.workers.actor_for("crop")
	var row: Dictionary = world.workers.record("crop")
	row.task = {}
	world.player.global_position = actor.global_position + Vector2(32, 0)
	actor.behaviour._step(0.016)
	assert_true(actor.ambient.focused)
	assert_eq(actor.animation.facing_direction, &"right")
	assert_eq(actor.velocity, Vector2.ZERO)
	row.task = {"kind": "water_crop", "id": "focus_test", "point": WorkerRole.pair(actor.global_position), "work_at": 0.0, "finish_at": 9999999999.0}
	actor.behaviour._step(0.016)
	assert_false(actor.ambient.focused)
	assert_eq(actor.movement.speed, actor.definition.move_speed)
	assert_eq(String(row.task.kind), "water_crop")

func test_explicit_click_holds_npc_while_player_approaches() -> void:
	var target: InteractionTarget = InteractionTarget.new(merchant, InteractionTarget.Kind.MERCHANT, world.player)
	world.player.interactions.pending = target
	var start: Vector2 = merchant.global_position
	merchant._physics_process(0.016)
	assert_true(merchant.ambient.focused)
	assert_eq(merchant.global_position, start)
	world.player.interactions.pending = null
	merchant._physics_process(0.0)
	assert_between(merchant.ambient.resume_remaining, 1.0, 2.0)

func test_idle_worker_stroll_stays_anchored_in_five_tiles() -> void:
	world.player.wallet.set_balance(1000000)
	assert_eq(world.workers.hire("crop"), "")
	var actor: WorkerActor = world.workers.actor_for("crop")
	var row: Dictionary = world.workers.record("crop")
	actor.ambient.ensure_home()
	var home: Vector2 = actor.ambient.home
	for iteration: int in range(20):
		var point: Vector2 = world.workers.bridge.patrol_point(row)
		assert_lte(point.distance_to(home), 80.01)
		actor.global_position = point
		row.position = WorkerRole.pair(point)

func test_worker_rest_does_not_follow_an_old_work_target() -> void:
	world.player.wallet.set_balance(1000000)
	assert_eq(world.workers.hire("crop"), "")
	var actor: WorkerActor = world.workers.actor_for("crop")
	var row: Dictionary = world.workers.record("crop")
	row.active = false
	world.player.global_position = actor.global_position + Vector2(300, 0)
	actor.movement.set_target(actor.global_position + Vector2(400, 0))
	actor.behaviour._step(0.016)
	assert_false(actor.movement.has_target)
	assert_eq(actor.velocity, Vector2.ZERO)

func test_new_obstacle_stops_idle_worker_without_leaving_home_radius() -> void:
	world.player.wallet.set_balance(1000000)
	assert_eq(world.workers.hire("crop"), "")
	var actor: WorkerActor = world.workers.actor_for("crop")
	actor.global_position = Vector2(-4000, 0)
	actor.behaviour.set_physics_process(false)
	var wall: StaticBody2D = StaticBody2D.new()
	var shape_node: CollisionShape2D = CollisionShape2D.new()
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(10, 100)
	shape_node.shape = shape
	wall.add_child(shape_node)
	wall.position = actor.global_position + Vector2(24, 0)
	world.add_child(wall)
	world.process_mode = Node.PROCESS_MODE_INHERIT
	await wait_physics_frames(2)
	var origin: Vector2 = actor.global_position
	var goal: Vector2 = origin + Vector2(64, 0)
	var task: Dictionary = {"kind": "patrol", "point": WorkerRole.pair(goal), "finish_at": 9999999999.0}
	actor.movement.speed = NpcAmbientBehaviour.WALK_SPEED
	for frame: int in range(180):
		actor.behaviour._step_stroll(actor, task, 1.0 / 60.0)
	assert_lt(actor.global_position.x, wall.global_position.x - 5.0)
	assert_lte(actor.global_position.distance_to(origin), 80.0)
	assert_eq(WorkerRole.point(task.point), actor.global_position)

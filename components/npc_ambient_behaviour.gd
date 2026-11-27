class_name NpcAmbientBehaviour
extends Node
## Đi dạo quanh điểm nghỉ; dừng và nhìn người chơi trong ba ô.
## Chủ gọi step_attention/step_roam từ physics để worker vẫn ưu tiên công việc.

const TILE_SIZE: float = 16.0
const FOCUS_DISTANCE: float = 3.0 * TILE_SIZE
const WALK_SPEED: float = 24.0
var body: CharacterBody2D
var movement: MovementComponent
var animation: AnimationComponent
var attention_offset: Vector2 = Vector2.ZERO
var home: Vector2 = Vector2.INF
var roam_radius: float = 80.0
var focused: bool = false
var resume_remaining: float = 0.0
var _rest_remaining: float = 0.0
var _blocked_remaining: float = 0.0
var _player: FarmPlayer
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func configure(actor: CharacterBody2D, motion: MovementComponent, visual: AnimationComponent) -> void:
	body = actor
	movement = motion
	animation = visual
	if actor is WorkerActor:
		_rng.seed = hash(String((actor as WorkerActor).persistent_id))
	else:
		_rng.randomize()
	roam_radius = _rng.randf_range(3.0, 5.0) * TILE_SIZE
	_rest_remaining = _rng.randf_range(1.0, 3.0)

## Trả true khi phải đứng yên; không liên quan đến vị trí chuột.
func step_attention(delta: float, interacting: bool = false) -> bool:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"farm_players") as FarmPlayer
	var attention_origin: Vector2 = body.to_global(attention_offset)
	var nearby: bool = is_instance_valid(_player) and attention_origin.distance_squared_to(_player.global_position) <= FOCUS_DISTANCE * FOCUS_DISTANCE
	var requested: bool = false
	if is_instance_valid(_player) and _player.interactions != null and _player.interactions.pending != null:
		var target: Node = _player.interactions.pending.node
		requested = is_instance_valid(target) and (target == body or target.get_parent() == body)
	if nearby or interacting or requested:
		focused = true
		resume_remaining = 0.0
		_rest_remaining = 0.0
		movement.stop()
		if is_instance_valid(_player):
			animation.face(_player.global_position - attention_origin)
		animation.play("idle")
		return true
	if focused:
		focused = false
		resume_remaining = _rng.randf_range(1.0, 2.0)
	if resume_remaining > 0.0:
		resume_remaining = maxf(0.0, resume_remaining - delta)
		movement.stop()
		animation.play("idle")
		return true
	return false

## Điểm neo được chụp sau khi scene/spawner đã đặt NPC vào thế giới.
func ensure_home() -> void:
	if not home.is_finite():
		home = body.global_position

## Worker bắt đầu một đợt nghỉ mới tại nơi vừa làm việc xong.
func reset_attention() -> void:
	focused = false
	resume_remaining = 0.0

func step_roam(delta: float) -> void:
	ensure_home()
	if _rest_remaining > 0.0:
		_rest_remaining = maxf(0.0, _rest_remaining - delta)
		movement.stop()
		animation.play("idle")
		return
	if not movement.has_target:
		_choose_goal()
		return
	var before: Vector2 = body.global_position
	movement.move_to_target(delta)
	var displacement: Vector2 = body.global_position - before
	animation.face(displacement)
	animation.play("idle" if displacement.is_zero_approx() else "walk")
	_blocked_remaining = _blocked_remaining + delta if displacement.is_zero_approx() else 0.0
	if not movement.has_target or _blocked_remaining >= 0.5:
		movement.cancel_target()
		movement.stop()
		_blocked_remaining = 0.0
		_rest_remaining = _rng.randf_range(1.0, 3.0)

func _choose_goal() -> void:
	for attempt: int in range(12):
		var point: Vector2 = home + Vector2.from_angle(_rng.randf_range(0.0, TAU)) * _rng.randf_range(12.0, roam_radius)
		if body.global_position.distance_to(point) < 12.0:
			continue
		# Sweep the complete body along a straight path: no clipping or detours
		# outside the home circle, and no crossing water/building colliders.
		if body.test_move(body.global_transform, point - body.global_position, null, body.safe_margin, true):
			continue
		movement.set_target(point)
		return
	_rest_remaining = _rng.randf_range(1.0, 2.0)

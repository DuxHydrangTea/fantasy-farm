extends Node2D
## Wildlife bơi chậm theo đoạn nước đã kiểm tra, nghỉ giữa hai lượt.
@export var frames: SpriteFrames
@export var roam_offset: Vector2 = Vector2(48, 0)
@export var swim_animation: StringName = &"swim_down"
@export var idle_animation: StringName = &"swim_idle_down"
@export var initial_delay: float = 1.0
@export var swim_speed: float = 9.0
@export var faces_left: bool = true
var sprite: AnimatedSprite2D
var _home: Vector2
var _heading_out: bool = true

func _ready() -> void:
	_home = position
	sprite = AnimatedSprite2D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = frames
	sprite.use_parent_material = material != null
	add_child(sprite)
	_rest(initial_delay)

func _rest(delay: float) -> void:
	sprite.play(idle_animation)
	var pause: Tween = create_tween()
	pause.tween_interval(delay)
	pause.tween_callback(_swim)

func _swim() -> void:
	var target: Vector2 = _home + roam_offset if _heading_out else _home
	if not is_zero_approx(target.x - position.x):
		sprite.flip_h = (target.x > position.x) == faces_left
	sprite.play(swim_animation)
	var movement: Tween = create_tween()
	movement.tween_property(self, "position", target, position.distance_to(target) / swim_speed)
	movement.tween_callback(_rest.bind(2.5 + initial_delay))
	_heading_out = not _heading_out

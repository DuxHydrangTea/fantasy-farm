class_name ShopMerchant
extends PhysicsBody2D
## Điểm tương tác thương nhân gắn vào nhân vật scene, mở menu tương ứng cho người chơi trong tầm.

@export var interaction_offset: Vector2 = Vector2.ZERO
@export var interaction_label: String = ""
@export var chatter_role: StringName
@export var catalog: ShopCatalog
@export var shop_ui: ShopUI
@export var menu: TradeMenu
@export var bubble: PanelContainer
@export var bubble_text: Label
@export var prompt: Label
@export var bubble_timer: Timer
## Specialized merchant panels can reuse prompts without retaining an unused shop.
var create_shop_ui: bool = true
var _player: FarmPlayer
var _bubble_entrance: Tween
const CHATTER = preload("res://components/npc_chatter_lines.gd")
const THANKS: String = "Thank you!\nSee you again!"
const CHATTER_SCALE: Vector2 = Vector2(0.76, 0.76)
var _chatter_deck: Array[String] = []
var _chatter_line: String = ""
var _last_chatter_line: String = ""
var _chatter_rest: float = 0.0
## Chỉ NPC có CharacterBody2D và sprite động mới đi dạo; cửa kho/bảng vẫn cố định.
var ambient: NpcAmbientBehaviour

func _enter_tree() -> void:
	if menu != null:
		return
	if shop_ui != null:
		menu = shop_ui
		return
	var presentation: Node2D = preload("res://scenes/ui/merchant_interaction.tscn").instantiate() as Node2D
	presentation.name = "MerchantInteraction"
	presentation.position = interaction_offset
	shop_ui = presentation.get_node("ShopUI") as ShopUI
	if create_shop_ui:
		menu = shop_ui
	else:
		shop_ui.free()
		shop_ui = null
	bubble = presentation.get_node("Bubble") as PanelContainer
	bubble_text = bubble.get_node("Text") as Label
	prompt = presentation.get_node("Prompt") as Label
	bubble_timer = presentation.get_node("BubbleTimer") as Timer
	if catalog == null:
		catalog = preload("res://resources/shops/farm_supply.tres")
	add_child(presentation)

## Trả vị trí tương tác trong tọa độ thế giới.
func interaction_position() -> Vector2:
	return to_global(interaction_offset)

func _ready() -> void:
	add_to_group(&"shop_merchants")
	_configure_bubble()
	bubble.hide()
	prompt.hide()
	_refresh_prompt()
	bubble_timer.timeout.connect(_finish_bubble)
	bubble.resized.connect(_place_bubble)
	_place_bubble()
	_chatter_rest = randf_range(1.0, 2.0)
	for child: Node in get_children():
		if child is AnimatedSprite2D:
			(child as AnimatedSprite2D).play(&"idle_down")
	var actor: CharacterBody2D = get_node(".") as CharacterBody2D
	if actor != null and interaction_sprite() is AnimatedSprite2D:
		var motion: MovementComponent = MovementComponent.new()
		motion.name = "AmbientMovement"
		motion.speed = NpcAmbientBehaviour.WALK_SPEED
		add_child(motion)
		var visual: AnimationComponent = AnimationComponent.new()
		visual.name = "AmbientAnimation"
		visual.animated_sprite = interaction_sprite() as AnimatedSprite2D
		add_child(visual)
		ambient = NpcAmbientBehaviour.new()
		ambient.name = "AmbientBehaviour"
		add_child(ambient)
		ambient.configure(actor, motion, visual)
		ambient.attention_offset = interaction_offset
		add_to_group(&"grass_interactors")

func _physics_process(delta: float) -> void:
	if ambient != null and not ambient.step_attention(delta, menu != null and menu.is_open):
		ambient.step_roam(delta)

func _configure_bubble() -> void:
	FarmUI.speech(bubble)
	bubble.material = null
	bubble.scale = Vector2.ONE
	bubble.custom_minimum_size = Vector2(88, 27)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bubble_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bubble_text.add_theme_color_override("font_color", FarmUI.INK)
	bubble_text.add_theme_font_size_override("font_size", 11)
	bubble.reset_size()

func _place_bubble() -> void:
	# Center the panel above the NPC; the artwork's tail is off-center.
	var anchor_position: Vector2 = global_position
	if not _chatter_line.is_empty():
		anchor_position.x = interaction_sprite().global_position.x
	var anchor: Vector2 = (bubble.get_parent() as Node2D).to_local(anchor_position)
	bubble.pivot_offset = Vector2(bubble.size.x * 0.5, bubble.size.y)
	var lift: float = 36.0 if _chatter_line.is_empty() else 31.0
	bubble.position = anchor - bubble.pivot_offset + Vector2(0, -lift)
	var parent_canvas: Transform2D = (bubble.get_parent() as Node2D).get_global_transform_with_canvas()
	var projected: Rect2 = bubble.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, bubble.size)
	var view: Rect2 = get_viewport().get_visible_rect().grow(-8)
	var corrected: Vector2 = Vector2(clampf(projected.position.x, view.position.x, maxf(view.position.x, view.end.x - projected.size.x)), clampf(projected.position.y, view.position.y, maxf(view.position.y, view.end.y - projected.size.y)))
	bubble.position += parent_canvas.affine_inverse().basis_xform(corrected - projected.position)

func _process(delta: float) -> void:
	if bubble.visible:
		_place_bubble()
	if not is_instance_valid(_player):
		# Resolve only until the local player exists, not every frame.
		var players: Array[Node] = get_tree().get_nodes_in_group(&"farm_players")
		if not players.is_empty():
			_player = players[0] as FarmPlayer
	if is_instance_valid(_player):
		prompt.visible = _player.interactions == null and not _player.selection.is_menu_open() and not bubble.visible and _player.shop_interaction.nearest_merchant() == self
		if prompt.visible:
			_refresh_prompt()
		_step_chatter(delta)

func _step_chatter(delta: float) -> void:
	if chatter_role.is_empty():
		return
	var sprite: Node2D = interaction_sprite()
	var can_chat: bool = not _player.selection.is_menu_open() and sprite != null and sprite.is_visible_in_tree()
	if can_chat:
		var screen_point: Vector2 = sprite.get_global_transform_with_canvas().origin
		can_chat = get_viewport().get_visible_rect().grow(-8).has_point(screen_point)
	if not can_chat:
		if not _chatter_line.is_empty():
			_finish_bubble()
		return
	if bubble.visible:
		return
	_chatter_rest -= delta
	if _chatter_rest > 0.0:
		return
	if _chatter_deck.is_empty():
		_chatter_deck.assign(CHATTER.BY_ROLE.get(chatter_role, []))
		if _chatter_deck.is_empty():
			return
		_chatter_deck.shuffle()
		if _chatter_deck.size() > 1 and _chatter_deck.back() == _last_chatter_line:
			_chatter_deck.push_front(_chatter_deck.pop_back())
	_chatter_line = _chatter_deck.pop_back()
	_last_chatter_line = _chatter_line
	bubble.scale = CHATTER_SCALE
	_set_bubble_text(_chatter_line, true)
	bubble.show()
	_place_bubble()
	bubble_timer.start(randf_range(4.0, 5.0))

func _finish_bubble() -> void:
	bubble_timer.stop()
	bubble.hide()
	_chatter_line = ""
	_chatter_rest = randf_range(9.0, 11.0)

func _set_bubble_text(line: String, wrap: bool) -> void:
	bubble_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	bubble_text.custom_minimum_size.x = 110.0 if wrap else 0.0
	bubble_text.text = tr(line)
	bubble.reset_size()

## Mở menu cho người chơi trong tầm nếu chưa có menu khác.
func open_shop(customer: FarmPlayer) -> bool:
	if not is_within_interaction_range(customer) or customer.selection.is_menu_open():
		return false
	_player = customer
	_finish_bubble()
	return menu.open(self, customer)

## Kiểm tra người chơi nằm trong bán kính tương tác.
func is_within_interaction_range(customer: FarmPlayer) -> bool:
	return customer.global_position.distance_to(interaction_position()) <= 48.0

## Hiển thị lời cảm ơn sau giao dịch.
func thank_customer() -> void:
	_chatter_line = ""
	_set_bubble_text(THANKS, false)
	_place_bubble()
	if _bubble_entrance != null and _bubble_entrance.is_valid():
		_bubble_entrance.kill()
	bubble.scale = Vector2(0.85, 0.85)
	bubble.show()
	_bubble_entrance = create_tween()
	_bubble_entrance.tween_property(bubble, "scale", Vector2(1.06, 1.06), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_bubble_entrance.tween_property(bubble, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	bubble_timer.start(3.5)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		var ambient_line: bool = not _chatter_line.is_empty()
		_set_bubble_text(_chatter_line if ambient_line else THANKS, ambient_line)
		_place_bubble()
		_refresh_prompt()

func _refresh_prompt() -> void:
	if not is_instance_valid(prompt):
		return
	var action: StringName = _player.state.action_harvest if is_instance_valid(_player) and is_instance_valid(_player.state) else &"harvest"
	prompt.text = "[%s] %s" % [GameText.action_key(action), interaction_action_text()]

## Tìm sprite con dùng để biểu diễn mục tiêu tương tác.
func interaction_sprite() -> Node2D:
	for child: Node in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			return child as Node2D
	return null

## Trả nhãn tương tác theo cấu hình hoặc loại menu.
func interaction_action_text() -> String:
	if not interaction_label.is_empty():
		return tr(interaction_label)
	if menu is CookingMenu:
		return tr("Kitchen")
	if menu is ShopUI and catalog != null and catalog.display_name != "LAI BUON'S SHOP":
		return tr(catalog.display_name)
	return tr("Sell produce") if menu is ProduceSalesUI else tr("Trade")

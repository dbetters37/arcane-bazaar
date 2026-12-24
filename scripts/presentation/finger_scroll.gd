class_name FingerScroll
extends Node
# Lets a finger drag any list from anywhere on it, buttons and cards included.
# Godot's own touch scrolling stops at the first card or button under the
# finger, which on a phone is nearly the whole list.

const START := 12.0
const GROUP := "finger_lists"

var list: ScrollContainer = null
var from := Vector2.ZERO
var was_at := 0.0
var dragging := false
var speed := 0.0
var gliding: ScrollContainer = null
var glide_at := 0.0
var _busy := false

func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(func(node: Node) -> void:
		if node is ScrollContainer:
			node.add_to_group(GROUP)
	)

func _list_under(at: Vector2) -> ScrollContainer:
	var found: ScrollContainer = null
	for node in get_tree().get_nodes_in_group(GROUP):
		var s := node as ScrollContainer
		if s != null and s.is_visible_in_tree() and s.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and s.get_global_rect().has_point(at):
			var bar := s.get_v_scroll_bar()
			if bar.max_value > bar.page + 1.0 and not (bar.visible and bar.get_global_rect().has_point(at)):
				found = s
	return found

func _input(event: InputEvent) -> void:
	if _busy:
		return
	var press := event as InputEventMouseButton
	if press != null and press.button_index == MOUSE_BUTTON_LEFT:
		if press.pressed:
			gliding = null
			dragging = false
			speed = 0.0
			from = press.position
			list = _list_under(from)
			if list != null:
				was_at = float(list.scroll_vertical)
		else:
			if dragging:
				get_viewport().set_input_as_handled()
				if is_instance_valid(list) and absf(speed) > 60.0:
					gliding = list
					glide_at = float(list.scroll_vertical)
			list = null
			dragging = false
		return
	var move := event as InputEventMouseMotion
	if move == null or list == null:
		return
	if not is_instance_valid(list) or not list.is_visible_in_tree():
		list = null
		return
	var gone := move.position - from
	if not dragging:
		if absf(gone.y) < START or absf(gone.y) < absf(gone.x):
			return
		dragging = true
		from = move.position
		_let_go()
		gone = Vector2.ZERO
	var before := float(list.scroll_vertical)
	list.scroll_vertical = int(was_at - gone.y)
	speed = lerpf(speed, (float(list.scroll_vertical) - before) / maxf(get_process_delta_time(), 0.001), 0.35)
	get_viewport().set_input_as_handled()

# The button under the finger thinks it is being pressed. Slide off it and let
# go, so it doesn't fire when the drag ends.
func _let_go() -> void:
	_busy = true
	var off := Vector2(-4000, -4000)
	var slide := InputEventMouseMotion.new()
	slide.position = off
	slide.global_position = off
	slide.button_mask = MOUSE_BUTTON_MASK_LEFT
	get_viewport().push_input(slide, true)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = off
	up.global_position = off
	get_viewport().push_input(up, true)
	_busy = false

func _process(delta: float) -> void:
	if dragging:
		speed = lerpf(speed, 0.0, minf(1.0, delta * 6.0))
	if gliding == null:
		return
	if not is_instance_valid(gliding) or absf(speed) < 20.0:
		gliding = null
		return
	glide_at += speed * delta
	speed *= exp(-delta * 4.0)
	gliding.scroll_vertical = int(glide_at)

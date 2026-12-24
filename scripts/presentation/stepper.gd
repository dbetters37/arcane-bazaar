class_name Stepper
extends HBoxContainer
# A number with a big minus and plus on either side, made for a thumb. Holding
# a button down keeps counting, faster the longer it is held.

signal value_changed(value: float)

var min_value := 0.0
var max_value := 100.0
var step := 1.0
var editable := true:
	set(on):
		editable = on
		_paint()
var value := 0.0:
	set(to):
		var next := clampf(to, min_value, max_value)
		var moved := not is_equal_approx(next, value)
		value = next
		_paint()
		if moved:
			value_changed.emit(value)

var _less: Button
var _more: Button
var _number: Label
var _held := 0
var _held_for := 0.0
var _counted := false
var _next_tick := 0.0

func _init(low := 0.0, high := 100.0, now := 0.0) -> void:
	min_value = low
	max_value = high
	add_theme_constant_override("separation", 4)
	_less = _button("−", -1)
	_number = Label.new()
	_number.custom_minimum_size = Vector2(44, 40)
	_number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_number)
	_more = _button("+", 1)
	value = now
	_paint()

func _button(text: String, way: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(46, 40)
	b.focus_mode = Control.FOCUS_NONE
	b.button_down.connect(func() -> void:
		_held = way
		_held_for = 0.0
		_next_tick = 0.45
		_counted = false
	)
	b.button_up.connect(func() -> void: _held = 0)
	b.pressed.connect(func() -> void:
		if not _counted:
			value += step * float(way)
	)
	add_child(b)
	return b

func _process(delta: float) -> void:
	if _held == 0:
		return
	if not is_visible_in_tree():
		_held = 0
		return
	_held_for += delta
	if _held_for >= _next_tick:
		_next_tick = _held_for + (0.12 if _held_for < 1.6 else 0.035)
		_counted = true
		value += step * float(_held)

func _paint() -> void:
	if _number == null or _less == null or _more == null:
		return
	_number.text = str(int(value))
	_less.disabled = not editable or value <= min_value
	_more.disabled = not editable or value >= max_value

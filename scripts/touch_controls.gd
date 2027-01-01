extends CanvasLayer
## Autoload "Touch": turns fingers into the same named actions the keyboard and controller use,
## so no other script ever has to ask which one you're playing with.

@export_group("Thumbstick")
## Size of the stick's ring (pixels): how far your thumb can drag before the center starts to follow.
@export var stick_radius: float = 80.0
## How much of that drag already counts as full speed (0.5 = halfway out, 1 = only at the ring).
## Glass has no rim to feel, so a thumb that rests a little short should still run flat out.
@export_range(0.1, 1.0, 0.05) var full_speed_at: float = 0.5
## When your thumb drags past the edge, the stick's center slides along behind it, so a turn-around
## is never more than one stick-width away. Off = the center stays where your thumb first landed.
@export var stick_follows: bool = true
@export var stick_color: Color = Color(1, 1, 1, 0.3)

@export_group("Restart target")
@export var restart_at: Vector2 = Vector2(1375, 65)
## Size of the picture.
@export var restart_radius: float = 22.0
## How close a tap has to land. Bigger than the picture, because thumbs are.
@export var restart_touch_radius: float = 60.0

@export_group("Hints")
@export var hint_color: Color = Color(1, 1, 1, 0.4)
## Seconds for a hint to fade once you've done it.
@export var hint_fade: float = 0.6

## True on the title and end screens, where a tap anywhere means "go".
var tap_anywhere: bool = true
var show_hints: bool = false
## On the end screen, the box around your best time. Holding a finger or the mouse there holds
## "wipe_save" instead of meaning "go". Empty means there's nothing to hold.
var hold_zone: Rect2 = Rect2()

var _stick_finger: int = -1
var _stick_home: Vector2 = Vector2.ZERO
var _stick_now: Vector2 = Vector2.ZERO
var _confirm_finger: int = -1
var _hold_finger: int = -1
## True after you leave a run: the first tap back may only be there to bring back full screen.
var _just_returned: bool = false
var _move_hint: float = 1.0
var _call_hint: float = 1.0
var _canvas: Node2D
var _view: Vector2
var _time: float = 0.0


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps working while the game is paused
	_view = get_viewport().get_visible_rect().size
	_canvas = Node2D.new()
	_canvas.draw.connect(_draw_controls)
	add_child(_canvas)


func _process(delta: float) -> void:
	_time += delta
	if show_hints:
		if Input.get_vector("move_left", "move_right", "move_up", "move_down") != Vector2.ZERO and _move_hint == 1.0:
			_move_hint = 0.999
		if Input.is_action_just_pressed("confirm") and _call_hint == 1.0:
			_call_hint = 0.999
	if _move_hint < 1.0:
		_move_hint = maxf(_move_hint - delta / hint_fade, 0.0)
	if _call_hint < 1.0:
		_call_hint = maxf(_call_hint - delta / hint_fade, 0.0)
	get_tree().paused = _is_upright()
	_canvas.queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_finger_down(touch.index, touch.position)
		else:
			_finger_up(touch.index)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		# The mouse only matters for one thing: holding the best time to wipe it.
		var click := event as InputEventMouseButton
		if click.pressed and _in_hold_zone(click.position):
			Input.action_press("wipe_save")
		elif not click.pressed:
			Input.action_release("wipe_save")
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _stick_finger:
			_stick_now = drag.position
			_steer()


## You left mid-run: forget every finger and button, because the page may never hear them lift.
func let_go() -> void:
	_stick_finger = -1
	_confirm_finger = -1
	for action: String in ["move_left", "move_right", "move_up", "move_down", "confirm"]:
		Input.action_release(action)
	_just_returned = true


## Locking a phone drops the page out of full screen, and the page asks for it back on the next
## tap. iPhones can't do full screen, and a copy on the home screen already fills it, so there the
## first tap plays as normal. (fromHomeScreen is set in the page: html/head_include in export_presets.cfg.)
func _tap_restores_full_screen() -> bool:
	return OS.has_feature("web") and JavaScriptBridge.eval(
		"!window.fromHomeScreen && !document.fullscreenElement && !!(document.documentElement.requestFullscreen || document.documentElement.webkitRequestFullscreen)", true)


func _finger_down(finger: int, at: Vector2) -> void:
	if _just_returned:
		_just_returned = false  # only ever one tap, even if the browser says no to full screen
		if Run.phase == Run.Phase.HELD and _tap_restores_full_screen():
			return
	if _in_hold_zone(at):
		_hold_finger = finger
		Input.action_press("wipe_save")
	elif tap_anywhere:
		_press_confirm(finger)
	elif at.distance_to(restart_at) < restart_touch_radius:
		Input.action_press("restart")
		Input.action_release("restart")
	elif at.x >= _view.x / 2.0:
		_press_confirm(finger)
	elif _stick_finger == -1:
		_stick_finger = finger
		_stick_home = at
		_stick_now = at


func _finger_up(finger: int) -> void:
	if finger == _stick_finger:
		_stick_finger = -1
		_stick_now = _stick_home
		_steer()
	if finger == _confirm_finger:
		_confirm_finger = -1
		Input.action_release("confirm")
	if finger == _hold_finger:
		_hold_finger = -1
		Input.action_release("wipe_save")


func _in_hold_zone(at: Vector2) -> bool:
	return tap_anywhere and hold_zone.has_area() and hold_zone.has_point(at)


func _press_confirm(finger: int) -> void:
	_confirm_finger = finger
	Input.action_press("confirm")


func _steer() -> void:
	var offset: Vector2 = _stick_now - _stick_home
	if stick_follows and offset.length() > stick_radius:
		# Drag the center along, the way a mouse drags a window: it keeps its distance from your thumb.
		_stick_home = _stick_now - offset.limit_length(stick_radius)
	var push: Vector2 = ((_stick_now - _stick_home) / (stick_radius * full_speed_at)).limit_length(1.0)
	_set_strength("move_left", -push.x)
	_set_strength("move_right", push.x)
	_set_strength("move_up", -push.y)
	_set_strength("move_down", push.y)


func _set_strength(action: String, strength: float) -> void:
	if strength > 0.0:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


## Web pages can't turn an iPhone sideways, so an upright phone gets a picture asking for it.
func _is_upright() -> bool:
	var window: Vector2i = DisplayServer.window_get_size()
	return OS.has_feature("web") and window.y > window.x


func _draw_controls() -> void:
	if _is_upright():
		_draw_turn_phone()
		return
	if tap_anywhere:
		return
	_draw_restart()
	if _stick_finger != -1:
		var knob: Vector2 = _stick_home + (_stick_now - _stick_home).limit_length(stick_radius)
		_canvas.draw_arc(_stick_home, stick_radius, 0.0, TAU, 48, stick_color, 3.0, true)
		_canvas.draw_circle(knob, 30.0, stick_color)
	if Run.phase == Run.Phase.HELD:
		_draw_hints(1.0, 1.0)  # the start line's pictures again: move or call to go on
	elif show_hints:
		_draw_hints(_move_hint, _call_hint)


func _draw_restart() -> void:
	_canvas.draw_arc(restart_at, restart_radius, 0.6, TAU - 0.3, 24, stick_color, 4.0, true)
	var tip: Vector2 = restart_at + Vector2.from_angle(0.6) * restart_radius
	_canvas.draw_colored_polygon([tip + Vector2(-13, 0), tip + Vector2(9, 5), tip + Vector2(3, -16)], stick_color)


func _draw_hints(move_strength: float, call_strength: float) -> void:
	var move_at := Vector2(200, 560)
	var call_at := Vector2(1240, 560)
	var ink := Color(hint_color, hint_color.a * move_strength)
	if DisplayServer.is_touchscreen_available():
		# A thumb circling on the left, and a thumb tapping on the right.
		_canvas.draw_arc(move_at, 70.0, 0.0, TAU, 48, ink, 3.0, true)
		_canvas.draw_circle(move_at + Vector2.from_angle(_time * 2.0) * 36.0, 30.0, ink)
		ink.a = hint_color.a * call_strength
		var tap: float = fposmod(_time, 1.2) / 1.2
		_canvas.draw_circle(call_at, 30.0, ink)
		_canvas.draw_arc(call_at, 30.0 + 50.0 * tap, 0.0, TAU, 48, Color(ink, ink.a * (1.0 - tap)), 4.0, true)
	else:
		_draw_label("WASD or left stick", move_at, ink)
		ink.a = hint_color.a * call_strength
		_draw_label("Space or A", call_at, ink)


func _draw_label(words: String, at: Vector2, ink: Color) -> void:
	_canvas.draw_string(ThemeDB.fallback_font, at + Vector2(-150, 0), words, HORIZONTAL_ALIGNMENT_CENTER, 300.0, 28, ink)


func _draw_turn_phone() -> void:
	_canvas.draw_rect(Rect2(-_view * 4.0, _view * 9.0), Color.BLACK)
	var tilt: float = smoothstep(0.3, 0.7, fposmod(_time, 2.0) / 2.0) * PI / 2.0
	_canvas.draw_set_transform(_view / 2.0, tilt)
	_canvas.draw_rect(Rect2(-110, -200, 220, 400), Color.WHITE, false, 14.0)
	_canvas.draw_circle(Vector2(0, 165), 12.0, Color.WHITE)
	_canvas.draw_set_transform(Vector2.ZERO)

extends CharacterBody2D
## A creature that guards a spot and reacts to your call.
##
## It thinks with a state machine: it is always in exactly one named state, and each state
## decides what it does and what can happen next. (React: one `status` value instead of a pile
## of true/false flags that can contradict each other.)

enum State {
	GUARDING,  ## Holding its post. Leaves when a call reaches it.
	NOTICING,  ## A short pause where it leans toward the call. This is your warning.
	REACTING,  ## Running to the call. Ends when the call fades.
	RETURNING,  ## Going home. A new call can interrupt it.
}

@export_group("Feel")
## Seconds it pauses and leans before it moves.
@export var notice_time: float = 0.35
## Speed while running to a call (pixels per second).
@export var react_speed: float = 320.0
## Speed while going home.
@export var return_speed: float = 220.0

@export_group("Look")
## Touching it inside this radius is a catch.
@export var body_radius: float = 44.0
@export var color: Color = Color(1.0, 0.58, 0.14)

var state: State = State.GUARDING
## Which way it leans, and how hard (0..1). Only a look.
var lean: Vector2 = Vector2.ZERO

var _post: Vector2
var _call: Node2D
var _target: Vector2
var _timer: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	add_to_group("creatures")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_post = global_position


func _physics_process(delta: float) -> void:
	if not Run.is_running():
		return
	_time += delta
	match state:
		State.GUARDING:
			_lean_to(Vector2.ZERO)
		State.NOTICING:
			_lean_to(global_position.direction_to(_target))
			_timer -= delta
			if _timer <= 0.0:
				state = State.REACTING
		State.REACTING:
			_walk_to(_target, react_speed, delta)
			# The call deletes itself when it fades, and that's our signal to give up.
			if not is_instance_valid(_call):
				state = State.RETURNING
				Sfx.play("seeker_return")
		State.RETURNING:
			_walk_to(_post, return_speed, delta)
			if global_position == _post:
				state = State.GUARDING
	queue_redraw()


## A call reached us. Mid-thought creatures ignore it, so the same situation always
## gets the same reaction.
func hear(call: Node2D) -> void:
	if state == State.NOTICING or state == State.REACTING:
		return
	_call = call
	_target = call.global_position
	_timer = notice_time
	state = State.NOTICING
	Sfx.play("seeker_notice")


func touches(point: Vector2, radius: float) -> bool:
	return global_position.distance_to(point) <= body_radius + radius + 1.0


func _walk_to(target: Vector2, speed: float, delta: float) -> void:
	var gap: Vector2 = target - global_position
	if gap.length() <= speed * delta:
		global_position = target
		velocity = Vector2.ZERO
		_lean_to(Vector2.ZERO)
		return
	velocity = gap.normalized() * speed
	move_and_slide()
	_lean_to(velocity.normalized() * 0.6)


func _lean_to(direction: Vector2) -> void:
	lean = lean.lerp(direction, 0.25)


## Graybox look. Every state has to read with the sound off, so posture, brightness,
## and the eye all change together.
func _draw() -> void:
	var awake: bool = state == State.NOTICING or state == State.REACTING
	var brightness: float = 1.0 if awake else 0.62
	var breath: float = 0.0 if awake else sin(_time * 2.0) * 0.03
	var pull: float = lean.length()

	# The body stretches toward whatever it's leaning at.
	draw_circle(Vector2.ZERO, body_radius + 14.0, Color(color, 0.16 if awake else 0.07))
	var stretch := Vector2(1.0 + 0.22 * pull + breath, 1.0 - 0.14 * pull + breath)
	draw_set_transform(lean * 10.0, lean.angle() if pull > 0.01 else 0.0, stretch)
	draw_circle(Vector2.ZERO, body_radius, Color(color * brightness, 1.0), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)

	var eye: Vector2 = lean * 24.0
	match state:
		State.GUARDING:  # eye shut
			draw_line(eye + Vector2(-13, 0), eye + Vector2(13, 0), Color(0.12, 0.05, 0.0), 5.0, true)
		State.RETURNING:  # half asleep
			draw_circle(eye, 9.0, Color(0.12, 0.05, 0.0), true, -1.0, true)
			draw_rect(Rect2(eye + Vector2(-12, -12), Vector2(24, 12)), Color(color * brightness, 1.0))
		_:  # wide awake
			draw_circle(eye, 16.0, Color(1.0, 0.97, 0.88), true, -1.0, true)
			draw_circle(eye + lean * 6.0, 8.0, Color(0.12, 0.05, 0.0), true, -1.0, true)
	if state == State.NOTICING:
		# A closing ring counts down the warning.
		draw_arc(Vector2.ZERO, body_radius + 14.0 + 40.0 * _timer / notice_time, 0.0, TAU, 48, Color(color, 0.9), 4.0, true)

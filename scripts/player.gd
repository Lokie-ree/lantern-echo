extends CharacterBody2D
## You: a small quick light. You can move, and you can call.

const PulseScene: PackedScene = preload("res://scenes/pulse.tscn")
## Distance between the breadcrumbs that remember the way you came (pixels).
const CRUMB_GAP: float = 8.0

@export_group("Movement")
## Top speed (pixels per second).
@export var speed: float = 420.0
## How quickly you reach it. High = crisp.
@export var acceleration: float = 4200.0
## How quickly you stop when you let go.
@export var braking: float = 5200.0

@export_group("Getting caught")
## How far a catch shoves you back along your own path (pixels). Far enough to undo the
## door you just forced, so a wrong call costs you the puzzle, not just a pause.
@export var shove_distance: float = 320.0
## Seconds the shove takes.
@export var shove_time: float = 0.3
## Seconds you can't move, counted from the catch.
@export var stun_time: float = 1.0
## Seconds after the stun when you can't be caught again. Creatures still block you.
@export var grace_time: float = 0.8

@export_group("Look")
@export var radius: float = 18.0
@export var color: Color = Color(1.0, 0.95, 0.8)

var _pulse: Node2D
var _crumbs: PackedVector2Array = []
var _stun: float = 0.0
var _grace: float = 0.0
var _time: float = 0.0


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_crumbs.append(global_position)


func _physics_process(delta: float) -> void:
	_step(delta)
	Run.record(position)  # for the ghost, even while stunned


func _step(delta: float) -> void:
	queue_redraw()
	if Run.phase == Run.Phase.FINISHED:
		return
	var steer: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var wants_call: bool = Input.is_action_just_pressed("confirm")
	if steer != Vector2.ZERO or wants_call:
		Run.begin()  # starts the run or picks up a held one; does nothing if it's already going
	if not Run.is_running():
		return

	_time += delta
	if _stun > 0.0:
		_stun -= delta
		if stun_time - _stun < shove_time:
			_slide_back(shove_distance * delta / shove_time)
		return

	_grace = maxf(_grace - delta, 0.0)
	if wants_call and not is_instance_valid(_pulse):
		_drop_call()
	var rate: float = acceleration if steer != Vector2.ZERO else braking
	velocity = velocity.move_toward(steer * speed, rate * delta)
	move_and_slide()
	if global_position.distance_to(_crumbs[-1]) >= CRUMB_GAP:
		_crumbs.append(global_position)
	if _grace <= 0.0:
		_check_for_catch()


## One call at a time: you can't drop another until this one fades.
func _drop_call() -> void:
	_pulse = PulseScene.instantiate()
	_pulse.position = position
	add_sibling(_pulse)


func _check_for_catch() -> void:
	for creature: Node in get_tree().get_nodes_in_group("creatures"):
		if creature.touches(global_position, radius):
			Run.catches += 1
			Sfx.play("caught")
			_stun = stun_time
			_grace = grace_time
			velocity = Vector2.ZERO
			return


## Retrace our own breadcrumbs. Going back the way you came can't push you through a wall,
## and it can never be a shortcut.
func _slide_back(distance: float) -> void:
	while distance > 0.0 and _crumbs.size() > 0:
		var gap: float = global_position.distance_to(_crumbs[-1])
		if gap > distance:
			global_position = global_position.move_toward(_crumbs[-1], distance)
			return
		distance -= gap
		global_position = _crumbs[-1]
		if _crumbs.size() == 1:
			return
		_crumbs.remove_at(_crumbs.size() - 1)


func _draw() -> void:
	var glow: Color = color
	if _stun > 0.0:
		glow = Color(1.0, 0.35, 0.3)
	elif _grace > 0.0 and fposmod(_time, 0.16) < 0.08:
		glow = Color(color, 0.35)
	for i: int in 4:
		draw_circle(Vector2.ZERO, radius + 10.0 * (i + 1), Color(glow, glow.a * 0.06))
	draw_circle(Vector2.ZERO, radius, glow, true, -1.0, true)

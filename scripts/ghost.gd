extends Node2D
## Your fastest run since the game was opened, replayed as a faint light on the same run clock.
## It's a plain Node2D with no collision shape, so walls, creatures, and the exit never notice it.

const StagePath = preload("res://scripts/stage_path.gd")

@export_group("Look")
@export var radius: float = 18.0
## Violet, so it isn't mistaken for you, a creature, or the exit.
@export var color: Color = Color(0.72, 0.6, 1.0)
## How solid the ghost looks (0..1).
@export_range(0.0, 1.0) var strength: float = 0.4

var _path: StagePath


func _ready() -> void:
	# Paths are kept by room, so each room's ghost picks out its own piece of the run.
	_path = Run.ghost_paths.get(get_parent().scene_file_path)
	visible = false


func _physics_process(_delta: float) -> void:
	# One clock for the whole run: early, it hasn't arrived yet. Late, it has already left.
	var here: bool = _path != null and Run.phase != Run.Phase.WAITING and _path.covers(Run.ticks)
	if here:
		position = _path.place_at(Run.ticks)
		if not visible:
			# Appear right here, instead of sliding in from wherever it was last.
			reset_physics_interpolation()
	visible = here


func _draw() -> void:
	for i: int in 3:
		draw_circle(Vector2.ZERO, radius + 8.0 * (i + 1), Color(color, strength * 0.12))
	draw_circle(Vector2.ZERO, radius, Color(color, strength * 0.5), true, -1.0, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(color, minf(strength * 2.0, 1.0)), 2.5, true)

extends Node2D
## One call, dropped where you were standing. It never moves, and it removes itself when it fades.
## The player stamps out a new copy of this scene for every call.

## How far the call carries (pixels). The ring stops exactly here.
@export var reach: float = 320.0
## Seconds before the call fades and creatures lose interest.
@export var duration: float = 1.8
## Seconds for the ring to spread out to its full reach. Only a look: creatures hear it at once.
@export var spread_time: float = 0.2
@export var color: Color = Color(1.0, 0.95, 0.8)

var _age: float = 0.0


func _ready() -> void:
	Sfx.play("call")
	for creature: Node in get_tree().get_nodes_in_group("creatures"):
		if global_position.distance_to((creature as Node2D).global_position) <= reach:
			creature.hear(self)


func _physics_process(delta: float) -> void:
	if Run.phase == Run.Phase.HELD:
		return
	_age += delta
	if _age >= duration:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var left: float = 1.0 - _age / duration
	var spread: float = minf(_age / spread_time, 1.0)
	draw_circle(Vector2.ZERO, reach * spread, Color(color, 0.05 * left))
	draw_arc(Vector2.ZERO, reach * spread, 0.0, TAU, 96, Color(color, 0.15 + 0.45 * left), 3.0, true)
	# Small ripples mark the exact spot a Seeker will run to.
	for i: int in 2:
		var ripple: float = fposmod(_age * 1.5 + i * 0.5, 1.0)
		draw_arc(Vector2.ZERO, 8.0 + 30.0 * ripple, 0.0, TAU, 32, Color(color, (1.0 - ripple) * left), 3.0, true)

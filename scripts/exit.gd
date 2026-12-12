extends Area2D
## The way out of a room. It only reports that you got here; the room decides what happens next.
## A signal is Godot's event: the exit emits it, and whoever connected to it gets called.
## (React: an onReached prop the parent passes in. Python: a list of callbacks.)

signal reached

@export var size: Vector2 = Vector2(50, 180)
@export var color: Color = Color(0.4, 1.0, 0.65)

var _time: float = 0.0


func _ready() -> void:
	var shape := RectangleShape2D.new()
	shape.size = size
	($Shape as CollisionShape2D).shape = shape
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _on_body_entered(_body: Node2D) -> void:
	reached.emit()


func _draw() -> void:
	var glow: float = 0.5 + 0.2 * sin(_time * 3.0)
	draw_rect(Rect2(-size / 2.0 - Vector2(14, 14), size + Vector2(28, 28)), Color(color, glow * 0.2))
	draw_rect(Rect2(-size / 2.0, size), Color(color, glow))

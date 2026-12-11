@tool
extends StaticBody2D
## A wall block. Set its size in the Inspector and drag it around the room.
## @tool runs this script inside the editor too, so you see the real size while you build.

@export var size: Vector2 = Vector2(40, 200):
	set(value):
		size = value
		_resize()
@export var color: Color = Color(0.2, 0.22, 0.34):
	set(value):
		color = value
		queue_redraw()


func _ready() -> void:
	_resize()


func _resize() -> void:
	if not is_node_ready():
		return
	var shape := RectangleShape2D.new()
	shape.size = size
	($Shape as CollisionShape2D).shape = shape
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-size / 2.0, size), color)

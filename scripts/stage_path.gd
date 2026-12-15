extends RefCounted
## Where you were during one stage of a run: a spot every few game steps, like a flip book.
## The ghost reads it back. It's plain data, not a node, so nothing in the room can touch it.
## (TypeScript: a small class holding an array. RefCounted means Godot frees it when nobody holds it.)

## The run clock when this stage began.
var start_ticks: int = 0
## Steps between saved spots.
var gap_ticks: int = 6
## Steps from the start of the stage to its exit. -1 while the stage is still being run.
var length_ticks: int = -1
var points: PackedVector2Array = []


func _init(start: int, gap: int, first_point: Vector2) -> void:
	start_ticks = start
	gap_ticks = gap
	points.append(first_point)


## Called every step. Keeps only the spots that are due.
func record(now: int, place: Vector2) -> void:
	if length_ticks < 0 and now - start_ticks >= points.size() * gap_ticks:
		points.append(place)


## The exit: save the exact last spot, even if one wasn't due yet.
func finish(now: int, place: Vector2) -> void:
	length_ticks = now - start_ticks
	points.append(place)


## Is this clock reading inside the stage? False before you arrived and after you left.
func covers(now: int) -> bool:
	return now >= start_ticks and now < start_ticks + length_ticks


## Where you were at this clock reading. lerp slides between the two nearest saved spots.
func place_at(now: int) -> Vector2:
	var since: int = now - start_ticks
	var last: int = points.size() - 1
	var i: int = clampi(floori(float(since) / gap_ticks), 0, last - 1)
	var from_ticks: int = i * gap_ticks
	# The last hop is usually shorter, because the exit rarely lands on a saved step.
	var to_ticks: int = length_ticks if i + 1 == last else from_ticks + gap_ticks
	var along: float = clampf(float(since - from_ticks) / maxi(to_ticks - from_ticks, 1), 0.0, 1.0)
	return points[i].lerp(points[i + 1], along)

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


## This path as plain numbers, ready for JSON. JSON has no Vector2, so every spot becomes two
## numbers in one long list: x, y, x, y... This is called serializing. (TypeScript:
## JSON.stringify on a class keeps the data but forgets the class.)
func to_data() -> Dictionary:
	var flat: Array[float] = []
	for point: Vector2 in points:
		flat.append(snappedf(point.x, 0.1))
		flat.append(snappedf(point.y, 0.1))
	return {"start": start_ticks, "gap": gap_ticks, "length": length_ticks, "points": flat}


## The way back: plain numbers in, a working StagePath out. (Python: a from_dict classmethod.)
## Returns null if the data doesn't make sense, so a damaged save can't break the game.
static func from_data(data: Variant) -> RefCounted:
	if not data is Dictionary:
		return null
	var saved: Dictionary = data
	for key: String in ["start", "gap", "length"]:
		if not _is_number(saved.get(key)):
			return null
	var flat: Variant = saved.get("points")
	if not flat is Array or flat.size() < 4 or flat.size() % 2 != 0 or not flat.all(_is_number):
		return null
	if int(saved["gap"]) < 1 or int(saved["length"]) < 0:
		return null
	var path: RefCounted = new(int(saved["start"]), int(saved["gap"]), Vector2(flat[0], flat[1]))
	for i: int in range(2, flat.size(), 2):
		path.points.append(Vector2(flat[i], flat[i + 1]))
	path.length_ticks = int(saved["length"])
	return path


static func _is_number(value: Variant) -> bool:
	return value is float or value is int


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

extends Node
## Autoload "Run": the race itself. Is it going, how long has it taken, how many catches?
## An autoload is one script Godot keeps alive the whole time the game is open. Rooms get
## thrown away and reloaded on every restart, and this stays. (Roblox: a ModuleScript that
## everyone requires. React: context at the top of the app.)
##
## It also keeps the save file: your best time, its ghost, and how many runs you've ever started.
## Saving is writing a small JSON file and reading it back, much like json.dump / json.load
## in Python. "user://" is a folder Godot gives each game. On the web it lives in the browser.

enum Phase {
	WAITING,  ## The room is frozen until your first move or call.
	RUNNING,  ## The clock and the creatures are going.
	HELD,  ## You left the page mid-run. Frozen until your next move or call.
	FINISHED,  ## You reached the exit.
}

const SAVE_PATH: String = "user://lantern_echo_save.json"
## Bump this whenever a room changes in a way that makes it easier or harder. Old best times
## from a different layout are thrown away, so nobody's best is unfair. The run count stays.
## 1 = first Seeker room, 2 = the chain rooms (2026-12-12), 3 = catches send you back (2026-12-12).
const LAYOUT_VERSION: int = 3
const StagePath = preload("res://scripts/stage_path.gd")

var phase: Phase = Phase.WAITING
## The clock counts fixed game steps, not screen frames, so every phone runs the same race.
var ticks: int = 0
var catches: int = 0
## Your fastest run, saved to disk. -1 means none yet.
var best_ticks: int = -1
var is_new_best: bool = false
## The best this run just beat, so the finish screen can show the margin. -1 means there wasn't one.
var beaten_best_ticks: int = -1
## Every run ever started on this device, saved to disk. Shows who came back the next day.
var run_count: int = 0
## The clock reading when the current stage began, for per-stage split times.
var stage_start_ticks: int = 0
## Which ways in were used this run: "touch", "keyboard", "controller".
var inputs_used: Array[String] = []
## The fastest run ever recorded, saved to disk: one StagePath per room, by scene file.
var ghost_paths: Dictionary = {}
## That run's time. -1 means there's no ghost yet. It can be slower than best_ticks, because bests
## from before 2026-12-15 were never recorded. Beating the best brings the two together.
var ghost_ticks: int = -1
## The run being recorded right now. It becomes the ghost if it's the fastest.
var _recording: Dictionary = {}
var _stage_path: StagePath
## The browser's link back to _on_visibility_change. It stops working if nothing holds on to it.
var _visibility_callback: JavaScriptObject


func _ready() -> void:
	_load()
	if OS.has_feature("web"):
		# JavaScriptBridge lets GDScript use the page's own objects. This is the same
		# document.addEventListener("visibilitychange", ...) you'd put in a React useEffect.
		_visibility_callback = JavaScriptBridge.create_callback(_on_visibility_change)
		JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _visibility_callback)


## The page was hidden (locked phone, another tab or app) or came back.
func _on_visibility_change(_args: Array) -> void:
	if JavaScriptBridge.get_interface("document").hidden:
		hold()


## Freeze a run in progress. begin() picks it up again, so coming back works like the start line.
func hold() -> void:
	if phase == Phase.RUNNING:
		phase = Phase.HELD
		Touch.let_go()


func _physics_process(_delta: float) -> void:
	if phase == Phase.RUNNING:
		ticks += 1


## Notes which kind of device is playing, so the finish screen can compare like with like.
func _input(event: InputEvent) -> void:
	# While held, a tap may only be bringing back full screen, so it doesn't count as playing.
	if phase == Phase.FINISHED or phase == Phase.HELD:
		return
	var kind: String = ""
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		kind = "touch"
	elif event is InputEventKey:
		kind = "keyboard"
	elif event is InputEventJoypadButton:
		kind = "controller"
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.2:
		kind = "controller"
	if kind != "" and not inputs_used.has(kind):
		inputs_used.append(kind)


func is_running() -> bool:
	return phase == Phase.RUNNING


## Back to the start line.
func reset() -> void:
	phase = Phase.WAITING
	ticks = 0
	catches = 0
	is_new_best = false
	beaten_best_ticks = -1
	inputs_used.clear()
	_recording = {}


## Your first move or call starts the run, or picks up a held one.
func begin() -> void:
	if phase == Phase.HELD:
		phase = Phase.RUNNING
	elif phase == Phase.WAITING:
		phase = Phase.RUNNING
		run_count += 1
		_save()


## A room is starting: note the time for its split, and start a fresh path for it.
func begin_stage(room: String, place: Vector2, records_per_second: int) -> void:
	stage_start_ticks = ticks
	var gap: int = maxi(roundi(float(Engine.physics_ticks_per_second) / records_per_second), 1)
	_stage_path = StagePath.new(ticks, gap, place)
	_recording[room] = _stage_path


## The player reports where it is after every step.
func record(place: Vector2) -> void:
	if phase == Phase.RUNNING:
		_stage_path.record(ticks, place)


func end_stage(place: Vector2) -> void:
	_stage_path.finish(ticks, place)


func finish() -> void:
	if phase != Phase.RUNNING:
		return
	phase = Phase.FINISHED
	is_new_best = best_ticks == -1 or ticks < best_ticks
	beaten_best_ticks = best_ticks if is_new_best else -1
	if is_new_best:
		best_ticks = ticks
	var is_new_ghost: bool = ghost_ticks == -1 or ticks < ghost_ticks
	if is_new_ghost:
		ghost_ticks = ticks
		ghost_paths = _recording
	if is_new_best or is_new_ghost:
		_save()


## Forget the best time and the ghost, so the next player on a shared device starts fresh. The run
## count stays: it's how the playtest answers "did they come back for another run?"
func wipe_best() -> void:
	best_ticks = -1
	is_new_best = false
	ghost_ticks = -1
	ghost_paths = {}
	_save()


## "Touch", "Keyboard + controller", and so on.
func inputs_label() -> String:
	var names: PackedStringArray = []
	for kind: String in inputs_used:
		names.append(kind.capitalize())
	return " + ".join(names)


## Steps as seconds with two decimals, e.g. 742 steps -> "12.37".
static func format_ticks(count: int) -> String:
	return "%.2f" % (float(count) / Engine.physics_ticks_per_second)


func _save() -> void:
	var ghost: Dictionary = {}
	for room: String in ghost_paths:
		ghost[room] = ghost_paths[room].to_data()
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Couldn't write the save file (error %d)" % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify({
		"best_ticks": best_ticks,
		"run_count": run_count,
		"layout_version": LAYOUT_VERSION,
		"ghost_ticks": ghost_ticks,
		"ghost": ghost,
	}))
	file.close()


func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not data is Dictionary:
		return
	var save: Dictionary = data
	run_count = int(save.get("run_count", 0))
	# A best or a ghost from another version of the rooms doesn't count against this one.
	if int(save.get("layout_version", 0)) == LAYOUT_VERSION:
		best_ticks = int(save.get("best_ticks", -1))
		_load_ghost(save)


## All or nothing: if the save is older than the ghost, or any room's path is damaged, there's
## simply no ghost until the next finished run.
func _load_ghost(save: Dictionary) -> void:
	var saved_ticks: int = int(save.get("ghost_ticks", -1))
	var saved_rooms: Variant = save.get("ghost")
	if saved_ticks < 0 or not saved_rooms is Dictionary or saved_rooms.is_empty():
		return
	var paths: Dictionary = {}
	for room: String in saved_rooms:
		var path: StagePath = StagePath.from_data(saved_rooms[room])
		if path == null:
			return
		paths[room] = path
	ghost_ticks = saved_ticks
	ghost_paths = paths

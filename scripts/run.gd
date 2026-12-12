extends Node
## Autoload "Run": the race itself. Is it going, how long has it taken, how many catches?
## An autoload is one script Godot keeps alive the whole time the game is open. Rooms get
## thrown away and reloaded on every restart, and this stays. (Roblox: a ModuleScript that
## everyone requires. React: context at the top of the app.)

enum Phase {
	WAITING,  ## The room is frozen until your first move or call.
	RUNNING,  ## The clock and the creatures are going.
	FINISHED,  ## You reached the exit.
}

var phase: Phase = Phase.WAITING
## The clock counts fixed game steps, not screen frames, so every phone runs the same race.
var ticks: int = 0
var catches: int = 0
## Your fastest run since opening the game. -1 means none yet. (Saving it to disk is step 3.)
var best_ticks: int = -1
var is_new_best: bool = false
## The clock reading when the current stage began, for per-stage split times.
var stage_start_ticks: int = 0


func _physics_process(_delta: float) -> void:
	if phase == Phase.RUNNING:
		ticks += 1


func is_running() -> bool:
	return phase == Phase.RUNNING


## Back to the start line.
func reset() -> void:
	phase = Phase.WAITING
	ticks = 0
	catches = 0
	is_new_best = false


func begin() -> void:
	if phase == Phase.WAITING:
		phase = Phase.RUNNING


func finish() -> void:
	if phase != Phase.RUNNING:
		return
	phase = Phase.FINISHED
	is_new_best = best_ticks == -1 or ticks < best_ticks
	if is_new_best:
		best_ticks = ticks


## Steps as seconds with two decimals, e.g. 742 steps -> "12.37".
static func format_ticks(count: int) -> String:
	return "%.2f" % (float(count) / Engine.physics_ticks_per_second)

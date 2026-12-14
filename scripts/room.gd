extends Node2D
## Runs one stage: shows the clock, sends you on to the next stage, and handles restart and "go again".
## Stages are separate scenes. The Run autoload outlives them, so the clock keeps going between rooms.

const FIRST_ROOM: String = "res://scenes/room_1.tscn"

@export_group("Stage")
## The stage that comes after this one. Leave it empty on the last stage, where the exit ends the run.
@export_file("*.tscn") var next_room: String = ""

@export_group("Clock")
@export var clock_size: int = 40
@export var text_color: Color = Color(0.85, 0.88, 0.95)

@export_group("Finish")
## Seconds the finish message ignores taps, so nobody skips their time by accident.
@export var finish_hold: float = 1.0
@export var finish_time_size: int = 130
## How dark the room gets behind the message (0..1).
@export var finish_dim: float = 0.8
## The NEW BEST tag's color: warm lantern light against the dark.
@export var new_best_color: Color = Color(1.0, 0.75, 0.35)
## Color for the smaller lines (best, catches, run number, input).
@export var detail_color: Color = Color(0.6, 0.64, 0.72)

@export_group("Save wipe")
## Seconds you hold the best time (or Y / Triangle, or Backspace) to clear it.
@export var wipe_hold: float = 3.0
## The box around the best time that a finger or the mouse holds.
@export var wipe_zone: Rect2 = Rect2(470, 315, 500, 85)

var _clock: Label
var _hud: CanvasLayer
var _finished_for: float = -1.0
var _prompt: Label
var _best_label: Label
var _wipe_hint: Label
var _wipe_bar: ColorRect
var _wipe_held: float = 0.0


func _ready() -> void:
	# Only the first stage is a start line. Later stages pick up the run already going.
	if scene_file_path == FIRST_ROOM:
		Run.reset()
	Run.stage_start_ticks = Run.ticks
	$Exit.reached.connect(_on_exit_reached)
	Touch.tap_anywhere = false
	Touch.show_hints = true
	Touch.hold_zone = Rect2()
	_hud = CanvasLayer.new()
	add_child(_hud)
	_clock = _add_label("", clock_size, 34.0)


func _physics_process(delta: float) -> void:
	_clock.text = Run.format_ticks(Run.ticks)
	if Input.is_action_just_pressed("restart"):
		_restart()
		return
	if Run.phase != Run.Phase.FINISHED:
		return
	if _finished_for < 0.0:
		_finished_for = 0.0
		_show_finish()
		return
	_finished_for += delta
	_update_wipe(delta)
	if _finished_for >= finish_hold:
		_prompt.visible = true
		if Input.is_action_just_pressed("confirm"):
			_restart()


## Holding the best time for wipe_hold seconds forgets it. Letting go early cancels.
func _update_wipe(delta: float) -> void:
	if _wipe_bar == null or Run.best_ticks < 0:
		return
	if not Input.is_action_pressed("wipe_save"):
		_wipe_held = 0.0
	else:
		_wipe_held += delta
		if _wipe_held >= wipe_hold:
			Run.wipe_best()
			Sfx.play("wipe")
			_best_label.text = "Best cleared"
			_best_label.add_theme_color_override("font_color", detail_color)
			_wipe_hint.visible = false
			Touch.hold_zone = Rect2()
			_wipe_held = 0.0
	_wipe_bar.size.x = wipe_zone.size.x * clampf(_wipe_held / wipe_hold, 0.0, 1.0)


## Restart is always the whole run, from stage 1.
func _restart() -> void:
	get_tree().change_scene_to_file(FIRST_ROOM)


func _on_exit_reached() -> void:
	if not Run.is_running():
		return
	# A playtest aid: each stage's own time shows in Godot's Output panel, so we can see which stage costs the most.
	print("%s split: %s s (run %s s, catches %d)" % [name, Run.format_ticks(Run.ticks - Run.stage_start_ticks), Run.format_ticks(Run.ticks), Run.catches])
	if next_room == "":
		Run.finish()
	else:
		Sfx.play("stage")
		# Deferred: swap rooms after this physics step ends, not in the middle of it.
		get_tree().change_scene_to_file.call_deferred(next_room)


## The end screen, built to be screenshotted: the time big, then how it compares, then the details
## a classmate would ask about (catches, which run this was, and what you played with).
## Plain on purpose. Phase 5 dresses it up.
func _show_finish() -> void:
	Sfx.play("finish")
	Touch.tap_anywhere = true
	_clock.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, finish_dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(dim)
	_add_label(Run.format_ticks(Run.ticks), finish_time_size, 150.0)
	if Run.is_new_best:
		_best_label = _add_label("NEW BEST", 48, 330.0, new_best_color)
	else:
		_best_label = _add_label("Best  %s" % Run.format_ticks(Run.best_ticks), 44, 330.0)
	# The save wipe: a thin line under the best time fills while you hold it.
	Touch.hold_zone = wipe_zone
	_wipe_bar = ColorRect.new()
	_wipe_bar.color = detail_color
	_wipe_bar.position = Vector2(wipe_zone.position.x, wipe_zone.end.y - 6.0)
	_wipe_bar.size = Vector2(0.0, 3.0)
	_hud.add_child(_wipe_bar)
	_wipe_hint = _add_label("hold to clear", 18, wipe_zone.end.y + 2.0, Color(detail_color, 0.35))
	var details: PackedStringArray = ["Caught  %d" % Run.catches, "Run #%d" % Run.run_count]
	if Run.inputs_label() != "":
		details.append(Run.inputs_label())
	_add_label("    ·    ".join(details), 30, 415.0, detail_color)
	_prompt = _add_label("Go again", 36, 560.0)
	_prompt.visible = false


func _add_label(words: String, font_size: int, top: float, color: Color = text_color) -> Label:
	var label := Label.new()
	label.text = words
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = top
	_hud.add_child(label)
	return label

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

var _clock: Label
var _hud: CanvasLayer
var _finished_for: float = -1.0
var _prompt: Label


func _ready() -> void:
	# Only the first stage is a start line. Later stages pick up the run already going.
	if scene_file_path == FIRST_ROOM:
		Run.reset()
	Run.stage_start_ticks = Run.ticks
	$Exit.reached.connect(_on_exit_reached)
	Touch.tap_anywhere = false
	Touch.show_hints = true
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
	if _finished_for >= finish_hold:
		_prompt.visible = true
		if Input.is_action_just_pressed("confirm"):
			_restart()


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


## A plain stand-in. The real end screen is step 3.
func _show_finish() -> void:
	Sfx.play("finish")
	Touch.tap_anywhere = true
	_clock.visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, finish_dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(dim)
	_add_label(Run.format_ticks(Run.ticks), finish_time_size, 170.0)
	var best: String = "NEW BEST" if Run.is_new_best else "Best  %s" % Run.format_ticks(Run.best_ticks)
	_add_label(best, 44, 350.0)
	_add_label("Caught  %d" % Run.catches, 32, 425.0)
	_prompt = _add_label("Go again", 36, 560.0)
	_prompt.visible = false


func _add_label(words: String, font_size: int, top: float) -> Label:
	var label := Label.new()
	label.text = words
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", text_color)
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = top
	_hud.add_child(label)
	return label

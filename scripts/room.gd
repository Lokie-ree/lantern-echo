extends Node2D
## Runs one stage: shows the clock, sends you on to the next stage, and handles restart and "go again".
## Stages are separate scenes. The Run autoload outlives them, so the clock keeps going between rooms.

const FIRST_ROOM: String = "res://scenes/room_1.tscn"
const GhostScene: PackedScene = preload("res://scenes/ghost.tscn")

@export_group("Stage")
## The stage that comes after this one. Leave it empty on the last stage, where the exit ends the run.
@export_file("*.tscn") var next_room: String = ""

@export_group("Ghost")
## How many times a second your position is recorded for the ghost. Higher follows tight corners more exactly.
@export_range(1, 60) var ghost_records_per_second: int = 10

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

@export_group("New best")
## Seconds the old best sits on screen before the countdown starts.
@export var count_delay: float = 0.15
## Seconds the clock takes to count down from the old best to the new time.
@export var count_time: float = 0.7
## Seconds between countdown ticks.
@export var tick_gap: float = 0.05
## Seconds between the time landing and NEW BEST appearing.
@export var reveal_delay: float = 0.25
## How big the final time starts before it settles to normal size (1 = no pop).
@export var pop_scale: float = 1.5
## Seconds the pop takes to settle.
@export var pop_time: float = 0.45
## How strong the warm flash behind the time is (0..1).
@export var flash_strength: float = 0.35
## Seconds the flash takes to fade.
@export var flash_time: float = 0.6
## Size of the line that shows the beaten best, struck through.
@export var beaten_size: int = 30
## Where that line sits, from the top of the screen.
@export var beaten_top: float = 470.0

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
var _beaten_label: RichTextLabel
var _time_label: Label
## Seconds the finish screen ignores "go again". Longer on a new best, so nobody skips the moment.
var _hold_for: float = 0.0
var _since_tick: float = 0.0


func _ready() -> void:
	# Only the first stage is a start line. Later stages pick up the run already going.
	if scene_file_path == FIRST_ROOM:
		Run.reset()
	Run.begin_stage(scene_file_path, ($Player as Node2D).position, ghost_records_per_second)
	# Added last, so it moves after the player each step and both show the same moment.
	add_child(GhostScene.instantiate())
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
	if _finished_for >= _hold_for:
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
			if _beaten_label != null:
				_beaten_label.visible = false
			Touch.hold_zone = Rect2()
			_wipe_held = 0.0
	_wipe_bar.size.x = wipe_zone.size.x * clampf(_wipe_held / wipe_hold, 0.0, 1.0)


## Restart is always the whole run, from stage 1.
func _restart() -> void:
	get_tree().change_scene_to_file(FIRST_ROOM)


func _on_exit_reached() -> void:
	if not Run.is_running():
		return
	Run.end_stage(($Player as Node2D).position)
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
	Touch.tap_anywhere = true
	_clock.visible = false
	_hold_for = finish_hold
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, finish_dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(dim)
	_time_label = _add_label(Run.format_ticks(Run.ticks), finish_time_size, 150.0)
	if Run.is_new_best:
		_best_label = _add_label("", 48, 330.0, new_best_color)
		_play_new_best()
	else:
		Sfx.play("finish")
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


## The new-best moment as a short scene you watch: the old best, the clock counting down to the
## new time, the time landing with a pop and a flash, then NEW BEST and the margin.
## One Tween runs the steps in order, like a chain of awaits in an async function
## (await delay; await countDown; land(); await delay; reveal()).
func _play_new_best() -> void:
	var sequence: Tween = create_tween()
	if Run.beaten_best_ticks >= 0:
		_time_label.text = Run.format_ticks(Run.beaten_best_ticks)
		_time_label.add_theme_color_override("font_color", detail_color)
		sequence.tween_interval(count_delay)
		# Ease out: fast at first, then slowing as it settles, like a slot machine reel.
		sequence.tween_method(_show_count, float(Run.beaten_best_ticks), float(Run.ticks), count_time) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	sequence.tween_callback(_land)
	sequence.tween_interval(reveal_delay)
	sequence.tween_callback(_reveal)
	var length: float = reveal_delay
	if Run.beaten_best_ticks >= 0:
		length += count_delay + count_time
	_hold_for = maxf(finish_hold, length + 0.3)


## One frame of the countdown: show the clock at this many steps, and tick now and then.
func _show_count(at_ticks: float) -> void:
	_time_label.text = Run.format_ticks(roundi(at_ticks))
	_since_tick += get_process_delta_time()
	if _since_tick >= tick_gap:
		_since_tick = 0.0
		Sfx.play("tick")


func _land() -> void:
	_time_label.text = Run.format_ticks(Run.ticks)
	_time_label.add_theme_color_override("font_color", text_color)
	Sfx.play("new_best")
	_flash()
	_pop(_time_label)


func _reveal() -> void:
	if Run.best_ticks != Run.ticks:
		return  # the best was wiped mid-moment
	var tag: String = "NEW BEST"
	if Run.beaten_best_ticks >= 0:
		tag += "   -%s" % Run.format_ticks(Run.beaten_best_ticks - Run.ticks)
		_show_beaten_best()
	_best_label.text = tag
	_pop(_best_label, 1.2)


## A warm wash of lantern light over the dark that fades on its own.
## A Tween animates a property over time, like a CSS transition or Framer Motion's animate():
## you say where it should end up and how long to take, and Godot fills in every frame.
func _flash() -> void:
	var flash := ColorRect.new()
	flash.color = Color(new_best_color, flash_strength)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(flash)
	var tween: Tween = create_tween()
	tween.tween_property(flash, "color:a", 0.0, flash_time).set_ease(Tween.EASE_OUT)
	tween.tween_callback(flash.queue_free)


## The final time lands big and settles, with a slight overshoot (TRANS_BACK) so it feels stamped.
func _pop(label: Label, from_scale: float = pop_scale) -> void:
	var width: float = get_viewport().get_visible_rect().size.x
	label.pivot_offset = Vector2(width / 2.0, label.get_combined_minimum_size().y / 2.0)
	label.scale = Vector2.ONE * from_scale
	var tween: Tween = create_tween()
	tween.tween_property(label, "scale", Vector2.ONE, pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The best you just beat, struck through. RichTextLabel reads BBCode, a tag language like
## simple HTML: [s] is strikethrough, the same idea as <s> on a web page.
func _show_beaten_best() -> void:
	_beaten_label = RichTextLabel.new()
	_beaten_label.bbcode_enabled = true
	_beaten_label.fit_content = true
	_beaten_label.scroll_active = false
	_beaten_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_beaten_label.add_theme_font_size_override("normal_font_size", beaten_size)
	_beaten_label.add_theme_color_override("default_color", detail_color)
	_beaten_label.text = "[center]was  [s]%s[/s][/center]" % Run.format_ticks(Run.beaten_best_ticks)
	_beaten_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_beaten_label.offset_top = beaten_top
	_hud.add_child(_beaten_label)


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

extends Node2D
## Throwaway page that answers one question: does a Godot web build run, make sound,
## take input, and keep a save on the phones students use? Not game code.

const SAVE_PATH: String = "user://web_test.json"
const VIEW: Vector2 = Vector2(1440, 720)
const HALF: float = 40.0

@export var speed: float = 520.0
@export var stick_radius: float = 90.0
@export var chime_every: float = 2.0

## Four ways to make a sound, played in turn, so one listen shows which part is broken.
const SOUND_TESTS: Array[String] = [
	"A: beep, browser",
	"B: chime, Godot quick player",
	"C: chime, Godot streaming player",
	"D: chime, browser player",
]

var sound_test: int = -1
## The loudest sound the page measured during each test. -1 means not played yet.
var measured: Array[float] = [-1.0, -1.0, -1.0, -1.0]

var square: Vector2 = VIEW / 2.0
var times_opened: int = 0
var save_status: String = ""
var last_input: String = "none yet"
var inputs_seen: Dictionary[String, bool] = {}
var started: bool = false
var run_time: float = 0.0
var chime_wait: float = 0.0
var worst_frame: float = 0.0
var ring_age: float = 1.0
var ring_at: Vector2 = Vector2.ZERO

# The floating thumbstick: it appears wherever the left thumb lands.
var stick_finger: int = -1
var stick_home: Vector2 = Vector2.ZERO
var stick_now: Vector2 = Vector2.ZERO

var chime: AudioStreamPlayer


func _ready() -> void:
	chime = AudioStreamPlayer.new()
	chime.stream = _make_chime()
	add_child(chime)
	var wav := chime.stream as AudioStreamWAV
	_page("window.loadPageSound('chime', '%s', %d)" % [Marshalls.raw_to_base64(wav.data), wav.mix_rate])
	_load_and_count()


func _process(delta: float) -> void:
	if started:
		run_time += delta
		# Skip the first seconds, when the browser is still warming up.
		if run_time > 3.0:
			worst_frame = maxf(worst_frame, delta)
		chime_wait -= delta
		if chime_wait <= 0.0:
			chime_wait = chime_every
			_next_sound_test()

	var move: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if stick_finger != -1:
		move = ((stick_now - stick_home) / stick_radius).limit_length(1.0)
	square = (square + move * speed * delta).clamp(Vector2(HALF, HALF), VIEW - Vector2(HALF, HALF))
	ring_age += delta
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_saw("touch")
			if touch.position.x < VIEW.x / 2.0 and stick_finger == -1:
				stick_finger = touch.index
				stick_home = touch.position
				stick_now = touch.position
			elif touch.position.x >= VIEW.x / 2.0:
				_call()
		elif touch.index == stick_finger:
			stick_finger = -1
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == stick_finger:
			stick_now = drag.position
	elif event is InputEventKey and event.is_pressed():
		_saw("keyboard")
	elif event is InputEventJoypadButton and event.is_pressed():
		_saw("controller")
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5:
		_saw("controller")

	if event.is_action_pressed("confirm") and not event.is_echo():
		_call()


func _saw(device: String) -> void:
	last_input = device
	inputs_seen[device] = true
	started = true


func _call() -> void:
	ring_at = square
	ring_age = 0.0


func _next_sound_test() -> void:
	var peak: float = _page("window.takePeak()").to_float()
	if sound_test != -1:
		measured[sound_test] = peak
	sound_test = (sound_test + 1) % SOUND_TESTS.size()
	match sound_test:
		0:
			_page("window.pageBeep()")
		1:
			chime.playback_type = AudioServer.PLAYBACK_TYPE_SAMPLE
			chime.play()
		2:
			chime.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
			chime.play()
		3:
			_page("window.playPageSound('chime')")


## Runs a line of the page's own script (in export_presets.cfg) and returns the answer as text.
func _page(code: String) -> String:
	if not OS.has_feature("web"):
		return "only in a browser"
	return str(JavaScriptBridge.eval(code, true))


func _load_and_count() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary:
			times_opened = int((data as Dictionary).get("times_opened", 0))
	times_opened += 1
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		save_status = "could not write (error %d)" % FileAccess.get_open_error()
		return
	file.store_string(JSON.stringify({"times_opened": times_opened}))
	file.close()
	save_status = "written" if OS.is_userfs_persistent() else "browser says saves will NOT last"


## Half a second of a soft 660 Hz tone that fades out, built from raw samples.
func _make_chime() -> AudioStreamWAV:
	var rate: int = 22050
	var count: int = rate / 2
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	for i: int in count:
		var t: float = float(i) / rate
		var level: float = sin(TAU * 660.0 * t) * exp(-5.0 * t) * 0.7
		bytes.encode_s16(i * 2, int(level * 32767.0))
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = bytes
	return wav


func _draw() -> void:
	var window_size: Vector2i = DisplayServer.window_get_size()
	if window_size.y > window_size.x:
		_text("Turn your phone sideways", Vector2(0, 360), 72, Color.WHITE, VIEW.x)
		return

	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(0.25, 0.25, 0.3), false, 6.0)
	if ring_age < 0.6:
		draw_arc(ring_at, 40.0 + ring_age * 400.0, 0.0, TAU, 64, Color(1, 0.75, 0.3, 1.0 - ring_age / 0.6), 6.0)
	draw_rect(Rect2(square - Vector2(HALF, HALF), Vector2(HALF, HALF) * 2.0), Color(1, 0.75, 0.3))
	if stick_finger != -1:
		draw_arc(stick_home, stick_radius, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 4.0)
		draw_circle(stick_home + (stick_now - stick_home).limit_length(stick_radius), 34.0, Color(1, 1, 1, 0.35))

	_text("TIMES OPENED: %d" % times_opened, Vector2(40, 90), 56, Color(0.5, 1, 0.7))
	_text("Sound test 2", Vector2(1200, 60), 30, Color(0.5, 1, 0.7))
	_text("Save: %s" % save_status, Vector2(40, 135), 30, Color.WHITE)
	_text("Full screen: %s" % _page("window.fullscreenNote"), Vector2(40, 175), 30, Color.WHITE)
	_text("Audio: %s" % _page("window.audioNote()"), Vector2(40, 215), 30, Color.WHITE)
	if started and sound_test != -1:
		for i: int in SOUND_TESTS.size():
			var result: String = "" if measured[i] < 0.0 else "  = %.2f" % measured[i]
			var color: Color = Color(0.5, 1, 0.7) if i == sound_test else Color(1, 1, 1, 0.6)
			_text(SOUND_TESTS[i] + result, Vector2(660, 500 + i * 52), 34, color)
	_text("Running: %d:%02d" % [int(run_time) / 60, int(run_time) % 60], Vector2(40, 580), 36, Color.WHITE)
	_text("FPS: %d   Slowest frame: %d ms" % [Engine.get_frames_per_second(), int(worst_frame * 1000.0)], Vector2(40, 625), 30, Color.WHITE)
	_text("Inputs seen: %s" % (", ".join(inputs_seen.keys()) if started else last_input), Vector2(40, 670), 30, Color.WHITE)
	if not started:
		_text("Left half: drag to move.  Right half: tap to call.", Vector2(0, 260), 36, Color(1, 1, 1, 0.8), VIEW.x)
		_text("Or use WASD + Space, or a controller.", Vector2(0, 310), 30, Color(1, 1, 1, 0.6), VIEW.x)


## Draws a line of text. Pass a width to center it.
func _text(words: String, at: Vector2, size: int, color: Color, width: float = -1.0) -> void:
	var align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER if width > 0.0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(ThemeDB.fallback_font, at, words, align, width, size, color)

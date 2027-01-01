extends Node2D
## The title screen. The dark, a breathing light, and the name, like Lantern Drift. This time
## something is out there, and it leans toward the light with every breath.

const LIGHT_TEXTURE_SIZE: int = 256
const FIRST_ROOM: String = "res://scenes/room_1.tscn"

@export_group("Look")
@export var darkness: Color = Color(0.02, 0.02, 0.05)
@export var orb_color: Color = Color(1.0, 0.95, 0.8)
@export var orb_radius: float = 18.0
@export var text_color: Color = Color(0.85, 0.88, 0.95)
## Color of the line that tells iPhone players how to get full screen.
@export var note_color: Color = Color(0.4, 0.44, 0.52)
@export var title_size: int = 96

@export_group("Breathing")
## Light radius at its smallest and largest (pixels).
@export var light_low: float = 330.0
@export var light_high: float = 520.0
## Seconds for one full breath, in and out.
@export var breath_time: float = 4.4
@export var light_energy: float = 1.2

@export_group("Fades")
@export var fade_in_time: float = 1.2
@export var fade_out_time: float = 0.5

var _time: float = 0.0
var _leaving: bool = false
var _light: PointLight2D
var _fade: ColorRect

@onready var _seeker: CharacterBody2D = $Seeker


func _ready() -> void:
	Run.reset()
	Touch.tap_anywhere = true
	Touch.show_hints = false
	Touch.hold_zone = Rect2()
	var dark := CanvasModulate.new()
	dark.color = darkness
	add_child(dark)

	_light = PointLight2D.new()
	_light.texture = _make_light_texture()
	_light.position = $Orb.position
	_light.color = orb_color
	_light.energy = light_energy
	add_child(_light)
	$Orb.draw.connect(func() -> void: $Orb.draw_circle(Vector2.ZERO, orb_radius, orb_color, true, -1.0, true))

	_add_text("Lantern Echo", title_size, 130.0)
	_add_text("Tap to begin" if DisplayServer.is_touchscreen_available() else "Enter or A to begin", 30, 510.0)
	# Your best shows once you have one. It was loaded from the save file when the game opened.
	if Run.best_ticks >= 0:
		_add_text("Best  %s" % Run.format_ticks(Run.best_ticks), 30, 570.0)
	if _in_iphone_browser():
		_add_note("For full screen: menu beside the address, Share, Add to Home Screen", 24, 640.0)

	var layer := CanvasLayer.new()
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
	create_tween().tween_property(_fade, "color:a", 0.0, fade_in_time)


## True on an iPhone, unless the game was opened from the home screen. No web page can go full screen in an
## iPhone's browser, but a copy on the home screen opens without the address bar.
func _in_iphone_browser() -> bool:
	return OS.has_feature("web") and bool(JavaScriptBridge.eval("/iPhone|iPod/.test(navigator.userAgent) && !navigator.standalone", true))


func _process(delta: float) -> void:
	_time += delta
	var breath: float = 0.5 - 0.5 * cos(_time * TAU / breath_time)  # 0 = out, 1 = in
	_light.texture_scale = lerpf(light_low, light_high, breath) * 2.0 / LIGHT_TEXTURE_SIZE
	_seeker.lean = _seeker.position.direction_to($Orb.position) * breath
	# It wakes as the light reaches it. Nothing runs here, so this only changes its look.
	_seeker.state = _seeker.State.REACTING if breath > 0.5 else _seeker.State.RETURNING
	_seeker.queue_redraw()
	if Input.is_action_just_pressed("confirm") and not _leaving:
		_leave()


func _leave() -> void:
	_leaving = true
	Sfx.play("begin")
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "color:a", 1.0, fade_out_time)
	await tween.finished
	get_tree().change_scene_to_file(FIRST_ROOM)


func _add_text(words: String, font_size: int, top: float) -> Label:
	var label := Label.new()
	label.text = words
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size.x = get_viewport_rect().size.x
	label.position.y = top
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", text_color)
	add_child(label)
	return label


## A quiet line that doesn't need the light. It's an instruction, so it has to stay readable between breaths.
func _add_note(words: String, font_size: int, top: float) -> void:
	var note: Label = _add_text(words, font_size, top)
	var unshaded := CanvasItemMaterial.new()
	unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	note.material = unshaded
	note.add_theme_color_override("font_color", note_color)


func _make_light_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = LIGHT_TEXTURE_SIZE
	texture.height = LIGHT_TEXTURE_SIZE
	return texture

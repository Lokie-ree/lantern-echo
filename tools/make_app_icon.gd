extends SceneTree
## Draws the icon you tap on a home screen: a Seeker, wide awake in the dark.
##
## Android may trim it to a circle, so everything that matters stays well inside the middle.
##
## To change the look, edit this file, then run it, import, and rebuild the web version:
## godot --headless --path . --script res://tools/make_app_icon.gd
## godot --headless --path . --import

## Godot makes the browser tab's icon and the iPhone's from this one (Project Settings > Config > Icon).
const ICON: String = "res://art/app_icon.png"
## Android reads these two through web/manifest.webmanifest.
const FOR_ANDROID: Dictionary[int, String] = {192: "res://web/app-icon-192.png", 512: "res://web/app-icon-512.png"}
## The picture on the loading screen (Project Settings > Boot Splash, where the background color is DARK, below).
## It shows 192 wide, about the size Android draws the icon as the game opens, but phones pack up to 3 real
## pixels into each of those, so it's drawn bigger to stay sharp.
const LOADING: String = "res://art/boot_splash.png"
const LOADING_SIZE: int = 576

const DARK := Color("080a12")
## The Seeker's own colors, from scripts/creature.gd.
const BODY := Color(1.0, 0.58, 0.14)
const EYE := Color(1.0, 0.97, 0.88)
## Every size below is a share of the icon's width, measured from the center.
const BODY_RADIUS: float = 0.27
const EYE_RADIUS: float = 0.098
const PUPIL_RADIUS: float = 0.049
## Where it's looking: up and to the right.
const EYE_AT := Vector2(0.07, -0.05)
const PUPIL_AT := Vector2(0.095, -0.068)
const GLOW_RADIUS: float = 0.5
const GLOW_STRENGTH: float = 0.5


func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://art")
	_draw_icon(512).save_png(ICON)
	for size: int in FOR_ANDROID:
		_draw_icon(size).save_png(FOR_ANDROID[size])
	_draw_icon(LOADING_SIZE).save_png(LOADING)
	quit()


## Asks one question of every pixel: how far are you from the middle of each circle?
func _draw_icon(size: int) -> Image:
	var picture: Image = Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	for y: int in size:
		for x: int in size:
			# Where this pixel is, from -0.5 to 0.5, with the center at 0.
			var spot: Vector2 = Vector2(x + 0.5, y + 0.5) / size - Vector2.ONE / 2.0
			var glow: float = maxf(1.0 - spot.length() / GLOW_RADIUS, 0.0) * GLOW_STRENGTH
			var color: Color = DARK.lerp(BODY, glow)
			color = color.lerp(BODY, _inside(spot.length(), BODY_RADIUS, size))
			color = color.lerp(EYE, _inside(spot.distance_to(EYE_AT), EYE_RADIUS, size))
			color = color.lerp(BODY.darkened(0.88), _inside(spot.distance_to(PUPIL_AT), PUPIL_RADIUS, size))
			picture.set_pixel(x, y, color)
	return picture


## 1 inside the radius, 0 outside, and in between on the one pixel at the edge, so edges come out smooth.
func _inside(away: float, radius: float, size: int) -> float:
	return clampf((radius - away) * size + 0.5, 0.0, 1.0)

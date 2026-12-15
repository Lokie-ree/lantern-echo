extends Node
## Autoload "Sfx": every sound in the game, by name. Sfx.play("call") works from any script.
## It lives outside the rooms, so a sound keeps ringing while a room reloads.

const Tone = preload("res://scripts/tone.gd")

@export_group("Loudness (decibels, 0 = full, -6 = about half)")
@export var call_db: float = -8.0
@export var seeker_db: float = -8.0
@export var shy_db: float = -10.0
@export var stage_db: float = -10.0
@export var caught_db: float = -3.0
@export var finish_db: float = -8.0
## The new-best tune, which plays instead of the finish tune.
@export var new_best_db: float = -6.0
## Each tick of the countdown onto a new best.
@export var tick_db: float = -16.0
@export var begin_db: float = -10.0

var _players: Dictionary[String, AudioStreamPlayer] = {}


func _ready() -> void:
	# Your call: a clear note that echoes away into the dark.
	_add("call", Tone.echo(587.0, 660.0, 0.35, 3, 0.22, 0.45), call_db)
	# The Seeker's voice: low and curious. It asks, then grumbles on the way home.
	_add("seeker_notice", Tone.blip(196.0, 330.0, 0.3), seeker_db)
	_add("seeker_return", Tone.blip(262.0, 175.0, 0.35), seeker_db - 6.0)
	# The Shy One's voice: high and quick. A startled chirp, then a careful sigh home.
	_add("shy_notice", Tone.blip(880.0, 1320.0, 0.14), shy_db)
	_add("shy_return", Tone.blip(659.0, 494.0, 0.28), shy_db - 6.0)
	# Through a doorway into the next stage: a short rising echo, so you know the clock is still going.
	_add("stage", Tone.echo(440.0, 587.0, 0.22, 2, 0.16, 0.4), stage_db)
	# The save wipe: a slow falling tone, like a light going out.
	_add("wipe", Tone.blip(523.0, 131.0, 0.6), stage_db)
	_add("caught", Tone.blip(160.0, 50.0, 0.3), caught_db)
	_add("finish", Tone.tune([523.0, 659.0, 784.0, 1047.0] as Array[float], 0.5, 0.11), finish_db)
	# A new best: the finish tune an octave up, quick and bright, with a ringing echo tail. Sparkly, not heavy.
	_add("new_best", Tone.sparkle([1047.0, 1319.0, 1568.0, 2093.0, 2637.0, 3136.0] as Array[float], 0.6, 0.06, 2, 0.18, 0.45), new_best_db)
	# The countdown onto a new best: a tiny high click, like a reel spinning.
	_add("tick", Tone.blip(2349.0, 2794.0, 0.03), tick_db)
	_add("begin", Tone.echo(330.0, 440.0, 0.5, 2, 0.28, 0.4), begin_db)


func play(sound: String) -> void:
	_players[sound].play()


func _add(sound: String, stream: AudioStreamWAV, volume_db: float) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	add_child(player)
	_players[sound] = player

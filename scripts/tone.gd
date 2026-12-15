extends RefCounted
## Builds sounds in code, so the graybox needs no audio files (carried over from Lantern Drift).
## A sound is just a long list of numbers: we compute a wave and pack it into an AudioStreamWAV.

## Samples per second. 22050 is plenty for simple tones and keeps generation fast.
const MIX_RATE: int = 22050
## Fade-in at the start of a note (seconds), so it doesn't click.
const ATTACK: float = 0.005
## How much a note has faded by its last sample (e^-3, about 5% of full loudness).
const FADE_EXPONENT: float = 3.0


## A short sound whose pitch slides from freq_start to freq_end (Hz) and fades out.
static func blip(freq_start: float, freq_end: float, seconds: float) -> AudioStreamWAV:
	return _pack(_note(freq_start, freq_end, seconds))


## The same note again and again, quieter each time, like a shout in a cave.
## fade is how loud each repeat is compared with the one before it (0..1).
static func echo(freq_start: float, freq_end: float, seconds: float, repeats: int, gap: float, fade: float) -> AudioStreamWAV:
	var note: PackedFloat32Array = _note(freq_start, freq_end, seconds)
	var times: Array[float] = []
	var levels: Array[float] = []
	for i: int in repeats + 1:
		times.append(gap * i)
		levels.append(pow(fade, i))
	return _pack(_mix([note], times, levels))


## A few notes played one after another, each ringing over the next.
static func tune(notes_hz: Array[float], seconds: float, gap: float) -> AudioStreamWAV:
	var notes: Array[PackedFloat32Array] = []
	var times: Array[float] = []
	var levels: Array[float] = []
	for i: int in notes_hz.size():
		notes.append(_note(notes_hz[i], notes_hz[i], seconds))
		times.append(gap * i)
		levels.append(0.6)
	return _pack(_mix(notes, times, levels))


## A quick run of notes that then echoes, each echo quieter, like light glinting off the walls.
static func sparkle(notes_hz: Array[float], seconds: float, gap: float, repeats: int, echo_gap: float, fade: float) -> AudioStreamWAV:
	var notes: Array[PackedFloat32Array] = []
	for hz: float in notes_hz:
		notes.append(_note(hz, hz, seconds))
	var all_notes: Array[PackedFloat32Array] = []
	var times: Array[float] = []
	var levels: Array[float] = []
	for r: int in repeats + 1:
		for i: int in notes.size():
			all_notes.append(notes[i])
			times.append(gap * i + echo_gap * r)
			levels.append(0.4 * pow(fade, r))
	return _pack(_mix(all_notes, times, levels))


static func _note(freq_start: float, freq_end: float, seconds: float) -> PackedFloat32Array:
	var count: int = int(seconds * MIX_RATE)
	var wave := PackedFloat32Array()
	wave.resize(count)
	var phase: float = 0.0
	for i: int in count:
		var t: float = float(i) / MIX_RATE
		phase += TAU * lerpf(freq_start, freq_end, t / seconds) / MIX_RATE
		var envelope: float = minf(t / ATTACK, 1.0) * exp(-FADE_EXPONENT * t / seconds)
		# The last 10 ms go fully to zero, so the note never ends with a click.
		envelope *= minf((seconds - t) / 0.01, 1.0)
		wave[i] = (0.8 * sin(phase) + 0.2 * sin(phase * 2.0)) * envelope
	return wave


## Adds notes together at the given start times. One note in the list means reuse it every time.
static func _mix(notes: Array[PackedFloat32Array], times: Array[float], levels: Array[float]) -> PackedFloat32Array:
	var mixed := PackedFloat32Array()
	mixed.resize(int(times[-1] * MIX_RATE) + notes[-1].size() + 1)
	for n: int in times.size():
		var note: PackedFloat32Array = notes[n % notes.size()]
		var from: int = int(times[n] * MIX_RATE)
		for i: int in note.size():
			mixed[from + i] += note[i] * levels[n]
	return mixed


static func _pack(wave: PackedFloat32Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(wave.size() * 2)
	for i: int in wave.size():
		data.encode_s16(i * 2, int(clampf(wave[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.data = data
	return stream

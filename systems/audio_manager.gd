extends Node

## Lightweight procedural audio synthesizer for GRAVITY FLIP.
## Generates crisp original arcade SFX and a seamless ambient synthwave loop at runtime
## using 16-bit PCM AudioStreamWAV — zero external copyrighted assets needed.

const MIX_RATE := 22050

var _music_player: AudioStreamPlayer
var _thrust_player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_index := 0

var _sounds: Dictionary = {}
var _thrust_active := false
var _thrust_fade := 0.0
var _last_play_ms: Dictionary = {}

const SFX_COOLDOWNS_MS := {
	"click": 45,
	"coin": 45,
	"laser_warn": 450,
	"locked": 160,
}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	add_child(_music_player)

	_thrust_player = AudioStreamPlayer.new()
	_thrust_player.name = "ThrustPlayer"
	add_child(_thrust_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.name = "SFX_%d" % i
		add_child(p)
		_sfx_pool.append(p)

	_generate_all_audio()
	apply_settings()
	start_music()

func _process(delta: float) -> void:
	var target := 1.0 if (_thrust_active and bool(SaveManager.data["sfx_enabled"])) else 0.0
	_thrust_fade = move_toward(_thrust_fade, target, delta * 9.0)
	if _thrust_fade > 0.01:
		if not _thrust_player.playing:
			_thrust_player.play()
		var master := float(SaveManager.data.get("master_volume", 1.0))
		var vol := master * float(SaveManager.data["sfx_volume"]) * 0.28 * _thrust_fade
		_thrust_player.volume_db = linear_to_db(maxf(vol, 0.0001))
		_thrust_player.pitch_scale = lerpf(0.92, 1.18, _thrust_fade)
	elif _thrust_player.playing:
		_thrust_player.stop()

func set_thrust_active(active: bool) -> void:
	_thrust_active = active

func apply_settings() -> void:
	var master := float(SaveManager.data.get("master_volume", 1.0))
	var music_on := bool(SaveManager.data["music_enabled"])
	var music_vol := master * float(SaveManager.data["music_volume"]) * 0.42
	if music_on and music_vol > 0.001:
		_music_player.volume_db = linear_to_db(music_vol)
		if not _music_player.playing and _music_player.stream != null:
			_music_player.play()
	else:
		_music_player.volume_db = -80.0
		if _music_player.playing:
			_music_player.stop()

const WORLD_MUSIC_PITCH := {
	1: 1.00, 2: 1.06, 3: 0.92, 4: 0.88, 5: 1.10,
	6: 0.96, 7: 0.84, 8: 0.94, 9: 1.12, 10: 0.90,
}

func set_world_music_pitch(world_id: int) -> void:
	if _music_player == null:
		return
	var target_pitch := 1.0
	if world_id <= 10:
		target_pitch = float(WORLD_MUSIC_PITCH.get(world_id, 1.0))
	elif world_id == 200:
		target_pitch = 0.85
	else:
		var w := WorldThemes.get_world_id(world_id)
		target_pitch = 0.86 + float((w * 7) % 11) * 0.025 + float((world_id - 1) % 10) * 0.005
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_music_player, "pitch_scale", clampf(target_pitch, 0.80, 1.20), 0.45)

func start_music() -> void:
	if _sounds.has("music") and _music_player.stream == null:
		_music_player.stream = _sounds["music"]
	apply_settings()

func play_sfx(sound_name: String, pitch_variance: float = 0.0, volume_scale: float = 1.0) -> void:
	if not bool(SaveManager.data["sfx_enabled"]):
		return
	if not _sounds.has(sound_name):
		return
	var master := float(SaveManager.data.get("master_volume", 1.0))
	var vol := master * float(SaveManager.data["sfx_volume"]) * volume_scale
	if vol <= 0.001:
		return
	var now_ms := Time.get_ticks_msec()
	if SFX_COOLDOWNS_MS.has(sound_name):
		var min_gap := int(SFX_COOLDOWNS_MS[sound_name])
		var prev := int(_last_play_ms.get(sound_name, -99999))
		if now_ms - prev < min_gap:
			return
	_last_play_ms[sound_name] = now_ms
	var p := _sfx_pool[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_pool.size()
	p.stream = _sounds[sound_name]
	p.volume_db = linear_to_db(maxf(vol, 0.0001))
	p.pitch_scale = 1.0 + (randf_range(-pitch_variance, pitch_variance) if pitch_variance > 0.0 else 0.0)
	p.play()

func _exit_tree() -> void:
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
	if _thrust_player != null:
		_thrust_player.stop()
		_thrust_player.stream = null
	for p in _sfx_pool:
		if is_instance_valid(p):
			p.stop()
			p.stream = null
	_sounds.clear()

func vibrate(ms: int = 35) -> void:
	if not bool(SaveManager.data["vibration_enabled"]):
		return
	if OS.has_feature("mobile") or OS.has_feature("android"):
		Input.vibrate_handheld(ms)

func _generate_all_audio() -> void:
	_sounds["click"] = _make_click()
	_sounds["flip"] = _make_click()
	_sounds["locked"] = _make_locked()
	_sounds["coin"] = _make_coin()
	_sounds["star"] = _make_star()
	_sounds["crash"] = _make_crash()
	_sounds["complete"] = _make_complete()
	_sounds["unlock"] = _make_unlock()
	_sounds["laser_warn"] = _make_laser_warn()
	_sounds["transition"] = _make_transition()
	_sounds["shield_up"] = _make_powerup_chime(523.25, 783.99, 1046.5)
	_sounds["shield_break"] = _make_shield_break()
	_sounds["shield_expire"] = _make_powerup_chime(659.25, 523.25, 392.0)
	_sounds["magnet_up"] = _make_powerup_chime(440.0, 659.25, 987.77)
	_sounds["warp_up"] = _make_warp_chime()
	_sounds["achievement"] = _make_achievement()
	_sounds["daily_done"] = _make_unlock()
	_sounds["thrust"] = _make_thrust_loop()
	_sounds["music"] = _make_synthwave_loop()

	_thrust_player.stream = _sounds["thrust"]
	_music_player.stream = _sounds["music"]

func _build_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var count := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var s := clampf(samples[i], -0.98, 0.98)
		var v := int(round(s * 32767.0))
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = count
	return wav

func _make_click() -> AudioStreamWAV:
	var dur := 0.075
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	for i in range(n):
		var t := float(i) / MIX_RATE
		var env := exp(-t * 58.0)
		var freq := lerpf(920.0, 420.0, t / dur)
		arr[i] = sin(TAU * freq * t) * env * 0.48
	return _build_wav(arr)

func _make_locked() -> AudioStreamWAV:
	var dur := 0.14
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	for i in range(n):
		var t := float(i) / MIX_RATE
		var env := exp(-t * 24.0)
		var freq := 180.0 if t < 0.06 else 135.0
		arr[i] = (sin(TAU * freq * t) + 0.3 * sin(TAU * freq * 2.0 * t)) * env * 0.4
	return _build_wav(arr)

func _make_coin() -> AudioStreamWAV:
	var dur := 0.22
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / MIX_RATE
		var freq := 987.77 if t < 0.065 else 1318.51 # B5 -> E6
		var env := exp(-maxf(0.0, t - (0.0 if t < 0.065 else 0.065)) * 18.0)
		if t < 0.004:
			env *= t / 0.004
		phase += TAU * freq / MIX_RATE
		arr[i] = (sin(phase) * 0.72 + sin(phase * 2.0) * 0.18) * env * 0.48
	return _build_wav(arr)

func _make_star() -> AudioStreamWAV:
	var dur := 0.56
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var notes := [587.33, 880.0, 1174.66, 1760.0] # D5 A5 D6 A6 sparkle
	var starts := [0.0, 0.055, 0.11, 0.17]
	for i in range(n):
		var t := float(i) / MIX_RATE
		var s := 0.0
		for k in range(notes.size()):
			var dt: float = t - float(starts[k])
			if dt >= 0.0:
				var env := minf(dt / 0.008, 1.0) * exp(-dt * 8.5)
				var nf: float = float(notes[k])
				s += (sin(TAU * nf * dt) * 0.7 + sin(TAU * nf * 2.0 * dt) * 0.22) * env
		arr[i] = s * 0.28
	return _build_wav(arr)

func _make_crash() -> AudioStreamWAV:
	var dur := 0.42
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in range(n):
		var t := float(i) / MIX_RATE
		var p := t / dur
		var freq := lerpf(210.0, 38.0, sqrt(p))
		phase += TAU * freq / MIX_RATE
		var boom := sin(phase) * exp(-t * 8.0) * 0.72
		var crack := rng.randf_range(-1.0, 1.0) * exp(-t * 14.0) * 0.45
		var zap := sin(TAU * lerpf(800.0, 120.0, p) * t) * exp(-t * 22.0) * 0.22
		arr[i] = (boom + crack + zap) * 0.72
	return _build_wav(arr)

func _make_complete() -> AudioStreamWAV:
	var dur := 0.92
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var notes := [523.25, 659.25, 783.99, 1046.5, 1318.51] # C major arcade fanfare
	var starts := [0.0, 0.08, 0.16, 0.25, 0.34]
	for i in range(n):
		var t := float(i) / MIX_RATE
		var s := 0.0
		for k in range(notes.size()):
			var dt: float = t - float(starts[k])
			if dt >= 0.0:
				var attack := minf(dt / 0.012, 1.0)
				var decay := exp(-dt * (5.2 if k < 4 else 3.2))
				var f: float = float(notes[k])
				s += (sin(TAU * f * dt) * 0.65 + sin(TAU * f * 1.5 * dt) * 0.12 + sin(TAU * f * 2.0 * dt) * 0.18) * attack * decay
		arr[i] = s * 0.26
	return _build_wav(arr)

func _make_unlock() -> AudioStreamWAV:
	var dur := 0.38
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var notes := [659.25, 987.77, 1318.51]
	var starts := [0.0, 0.06, 0.12]
	for i in range(n):
		var t := float(i) / MIX_RATE
		var s := 0.0
		for k in range(notes.size()):
			var dt: float = t - float(starts[k])
			if dt >= 0.0:
				var env := minf(dt / 0.008, 1.0) * exp(-dt * 11.0)
				var nf: float = float(notes[k])
				s += sin(TAU * nf * dt) * env
		arr[i] = s * 0.3
	return _build_wav(arr)

func _make_laser_warn() -> AudioStreamWAV:
	var dur := 0.11
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	for i in range(n):
		var t := float(i) / MIX_RATE
		var env := sin(PI * (t / dur))
		arr[i] = sin(TAU * 1180.0 * t) * env * 0.2
	return _build_wav(arr)

func _make_transition() -> AudioStreamWAV:
	var dur := 0.36
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / MIX_RATE
		var p := t / dur
		var freq := lerpf(280.0, 740.0, p * p)
		phase += TAU * freq / MIX_RATE
		var env := sin(PI * p) * 0.42
		arr[i] = (sin(phase) * 0.72 + sin(phase * 1.5) * 0.22) * env
	return _build_wav(arr)

func _make_powerup_chime(f1: float, f2: float, f3: float) -> AudioStreamWAV:
	var dur := 0.42
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var notes := [f1, f2, f3]
	var starts := [0.0, 0.06, 0.12]
	for i in range(n):
		var t := float(i) / MIX_RATE
		var s := 0.0
		for k in range(3):
			var dt: float = t - float(starts[k])
			if dt >= 0.0:
				var nf: float = float(notes[k])
				s += (sin(TAU * nf * dt) * 0.72 + sin(TAU * nf * 2.0 * dt) * 0.18) * minf(dt / 0.008, 1.0) * exp(-dt * 9.0)
		arr[i] = s * 0.28
	return _build_wav(arr)

func _make_shield_break() -> AudioStreamWAV:
	var dur := 0.34
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / MIX_RATE
		var p := t / dur
		var freq := lerpf(1040.0, 220.0, sqrt(p))
		phase += TAU * freq / MIX_RATE
		arr[i] = (sin(phase) * 0.65 + sin(phase * 2.5) * 0.22) * exp(-t * 10.0) * 0.55
	return _build_wav(arr)

func _make_warp_chime() -> AudioStreamWAV:
	var dur := 0.48
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / MIX_RATE
		var p := t / dur
		var freq := lerpf(780.0, 240.0, p * p)
		phase += TAU * freq / MIX_RATE
		arr[i] = (sin(phase) * 0.72 + sin(phase * 0.5) * 0.25) * sin(PI * p) * 0.48
	return _build_wav(arr)

func _make_achievement() -> AudioStreamWAV:
	var dur := 0.72
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var notes := [523.25, 659.25, 783.99, 1046.5]
	var starts := [0.0, 0.07, 0.14, 0.22]
	for i in range(n):
		var t := float(i) / MIX_RATE
		var s := 0.0
		for k in range(4):
			var dt: float = t - float(starts[k])
			if dt >= 0.0:
				var nf: float = float(notes[k])
				s += (sin(TAU * nf * dt) * 0.7 + sin(TAU * nf * 2.0 * dt) * 0.2) * minf(dt / 0.01, 1.0) * exp(-dt * 5.6)
		arr[i] = s * 0.26
	return _build_wav(arr)

func _make_thrust_loop() -> AudioStreamWAV:
	# Seamless 0.5s futuristic ion-jet hum
	var dur := 0.5
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var smooth_noise := 0.0
	for i in range(n):
		var t := float(i) / MIX_RATE
		var raw := rng.randf_range(-1.0, 1.0)
		smooth_noise = smooth_noise * 0.88 + raw * 0.12
		var hum := sin(TAU * 110.0 * t) * 0.35 + sin(TAU * 165.0 * t) * 0.18 + sin(TAU * 220.0 * t) * 0.08
		arr[i] = (hum + smooth_noise * 0.65) * 0.48
	return _build_wav(arr, true)

func _make_synthwave_loop() -> AudioStreamWAV:
	# Seamless 8-second chill futuristic synthwave loop (A minor -> F -> C -> G, 120 BPM)
	var bpm := 120.0
	var beat := 60.0 / bpm # 0.5s
	var dur := beat * 16.0 # 8.0s (4 bars)
	var n := int(MIX_RATE * dur)
	var arr := PackedFloat32Array()
	arr.resize(n)

	var bass_roots := [55.0, 43.65, 65.41, 49.0] # A1, F1, C2, G1
	var arp_chords := [
		[220.0, 261.63, 329.63, 392.0],  # Am7
		[174.61, 220.0, 261.63, 329.63], # Fmaj7
		[261.63, 329.63, 392.0, 493.88], # Cmaj7
		[196.0, 246.94, 293.66, 392.0],  # G
	]

	for i in range(n):
		var t := float(i) / MIX_RATE
		var bar := mini(int(t / (beat * 4.0)), 3)
		var bar_t := fmod(t, beat * 4.0)
		var eighth_idx := int(bar_t / (beat * 0.5))
		var eighth_t := fmod(bar_t, beat * 0.5)

		# Warm pulsing bass
		var bf: float = bass_roots[bar]
		var bass_env := 0.35 + 0.65 * exp(-eighth_t * 9.5)
		var bass := (sin(TAU * bf * t) * 0.72 + sin(TAU * bf * 2.0 * t) * 0.24) * bass_env * 0.36

		# Airy neon arp
		var chord: Array = arp_chords[bar]
		var af: float = chord[eighth_idx % 4]
		var arp_env := minf(eighth_t / 0.015, 1.0) * exp(-eighth_t * 5.2)
		var arp := (sin(TAU * af * t) * 0.7 + sin(TAU * af * 2.0 * t) * 0.14) * arp_env * 0.19

		# Soft pad shimmer
		var pad := (sin(TAU * chord[0] * t) + sin(TAU * chord[1] * t) + sin(TAU * chord[2] * t)) * 0.045

		# Gentle kick pulse on each beat
		var beat_t := fmod(t, beat)
		var kick_freq := lerpf(110.0, 44.0, minf(beat_t / 0.11, 1.0))
		var kick := sin(TAU * kick_freq * beat_t) * exp(-beat_t * 18.0) * 0.24

		# Seamless micro crossfade edge guard
		var edge := 1.0
		if i < 200:
			edge = float(i) / 200.0
		elif i > n - 200:
			edge = float(n - i) / 200.0

		arr[i] = (bass + arp + pad + kick) * edge * 0.78

	return _build_wav(arr, true)

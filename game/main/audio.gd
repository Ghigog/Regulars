class_name GameAudio
extends RefCounted
## Sound and feedback: sound effects and music, buses and volumes, bursts, camera shake,
## tilt-shift, daylight and floating popups.

var game: Game
var _lens_hull := PackedVector2Array()   # the sharp region, see `update_lens`
var last_sfx := ""   # id of the sound effect last asked for (tests read it)


func _init(game_: Game) -> void:
	game = game_


# ---------------------------------------------------------------- sound & feedback

func _load_sounds() -> void:
	for id: String in Game.SOUNDS:
		var path := "res://assets/sfx/%s.wav" % id
		if not ResourceLoader.exists(path):
			continue
		var p := AudioStreamPlayer.new()
		var stream: AudioStreamWAV = load(path)
		if Game.LOOPING.has(id):
			stream = stream.duplicate()
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			stream.loop_end = stream.data.size() / (2 * (2 if stream.stereo else 1))   # 16-bit frames
		else:
			p.max_polyphony = 4
		p.volume_db = Game.SOUNDS[id]
		p.bus = _bus("Sfx")
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		p.stream = stream
		game.add_child(p)
		game._sfx[id] = p


## Cross-fades to a track from MUSIC. "closed" plays once; the others loop.
func play_music(id: String) -> void:
	if id == game.music_id:
		return
	game.music_id = id
	if game._music:
		var old := game._music
		var out := old.create_tween()
		out.tween_property(old, "volume_db", -50.0, Game.MUSIC_FADE)
		out.tween_callback(old.queue_free)
		game._music = null
	var path := "res://assets/music/%s.mp3" % Game.MUSIC.get(id, "")
	if not ResourceLoader.exists(path):
		return
	var stream: AudioStreamMP3 = load(path).duplicate()
	stream.loop = id != "closed"
	game._music = AudioStreamPlayer.new()
	game._music.bus = _bus("Music")
	game._music.process_mode = Node.PROCESS_MODE_ALWAYS
	game._music.stream = stream
	game._music.volume_db = -50.0
	game.add_child(game._music)
	game._music.play()
	game._music.create_tween().tween_property(game._music, "volume_db", Game.MUSIC_DB, Game.MUSIC_FADE)


## The name of an audio bus, made on first use and sent to the master bus.
func _bus(bus_name: String) -> String:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var at := AudioServer.bus_count - 1
		AudioServer.set_bus_name(at, bus_name)
		AudioServer.set_bus_send(at, "Master")
	return bus_name


## Volumes from the options screen, 0 to 1 each.
func set_volumes(sfx_level: float, music_level: float) -> void:
	for pair: Array in [["Sfx", sfx_level], ["Music", music_level]]:
		var at := AudioServer.get_bus_index(_bus(pair[0]))
		AudioServer.set_bus_mute(at, pair[1] <= 0.001)
		AudioServer.set_bus_volume_db(at, linear_to_db(maxf(pair[1], 0.001)))


## Plays a sound with a little random pitch so repeats do not sound identical.
## Someone comes in: the shop bell and, under it, the door's creak.
func door_bell() -> void:
	sfx("bell")
	sfx("creaky_door")


func sfx(id: String, vary := 0.06, pitch := 1.0) -> void:
	last_sfx = id
	if game._sfx.has(id):
		game._sfx[id].pitch_scale = pitch * randf_range(1.0 - vary, 1.0 + vary)
		game._sfx[id].play()


## A four-frame cut-out effect in the world: stars, bubbles, wisps, anger...
func burst(at: Vector3, id: String, size := 0.45) -> void:
	Fx.play(game, id, at, size).drift = Vector3(0, 0.5, 0)


func shake(amount := 0.12) -> void:
	var tw := game.cam.create_tween()
	for i in 5:
		tw.tween_property(game.cam, "h_offset", randf_range(-amount, amount), 0.04)
	tw.tween_property(game.cam, "h_offset", 0.0, 0.05)


## Tilt-shift on: the room stays sharp, the street and backdrop go soft, and colour is richer, like a close-up
## photo of a model. Off: everything sharp.
func set_tilt_shift(on: bool) -> void:
	game._lens.visible = on
	game._env.adjustment_saturation = 1.16 if on else 1.05
	game._env.adjustment_contrast = 1.06 if on else 1.0
	if on:
		update_lens()


## The room's box (floor and wall tops) on screen, as a convex hull in SCREEN_UV, counter-clockwise on screen
## so the shader's inside test is one sign.
func lens_hull() -> PackedVector2Array:
	var b := game.plan.bounds()
	var size := Vector2(game.get_viewport().get_visible_rect().size)
	var pts: Array[Vector2] = []
	for h in [0.0, Scenery.WALL_H]:
		for c in [Vector2(b.position), Vector2(b.end.x, b.position.y), Vector2(b.end), Vector2(b.position.x, b.end.y)]:
			pts.append(game.cam.unproject_position(Vector3(c.x, h, c.y)) / size)
	pts.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x or (p.x == q.x and p.y < q.y))
	var hull: Array[Vector2] = []
	for pass_i in 2:   # monotone chain: lower hull, then upper
		var start := hull.size()
		for p in pts:
			while hull.size() >= start + 2 and (hull[-1] - hull[-2]).cross(p - hull[-2]) <= 0.0:
				hull.pop_back()
			hull.append(p)
		hull.pop_back()
		pts.reverse()
	return PackedVector2Array(hull)


## Follows the room as the camera moves and the room grows. Called every frame from `_update_camera`.
func update_lens() -> void:
	if not game._lens.visible or game.plan == null:
		return
	_lens_hull = lens_hull()
	var pts := _lens_hull.duplicate()
	var n := pts.size()
	pts.resize(8)
	var mat := game._lens.material as ShaderMaterial
	mat.set_shader_parameter("room", pts)
	mat.set_shader_parameter("room_count", n)


## Whether a screen point (SCREEN_UV) is inside the sharp region as last set by `update_lens`.
func lens_contains(uv: Vector2) -> bool:
	var n := _lens_hull.size()
	for i in n:
		var a := _lens_hull[i]
		var e := _lens_hull[(i + 1) % n] - a
		if e.cross(uv - a) < 0.0:
			return false
	return n > 2


## How far into the night the light is, 0 to 1. Service runs morning, noon, sunset, then dusk into night, so
## the dusk part of the day's progress reaches 1 as service ends; the build phase keeps the night, and the next
## morning eases out of it through `_night`. The lights and the clock read this one value.
const DUSK_FROM := 0.75
func night_amount() -> float:
	var dusk := 0.0
	if game.phase == Game.Phase.SERVICE:
		dusk = clampf((game.day.day_progress() - DUSK_FROM) / (1.0 - DUSK_FROM), 0.0, 1.0)
	return smoothstep(0.0, 1.0, maxf(dusk, game._night))


## Morning light climbs to a high noon sun, drifts to a warm, low orange sunset, then dusk falls into the
## moonlit night that the build phase keeps.
func _update_daylight() -> void:
	var p: float = game.day.day_progress()
	var t := smoothstep(0.45, DUSK_FROM, p)   # 0 by day, 1 in the orange evening
	game._sun.light_color = Color("#fff3e2").lerp(Color("#ffb27c"), t)
	var dt: float = game.get_process_delta_time()
	if game.phase == Game.Phase.SERVICE:   # dusk carries the night in, so the hand-over to build has no jump
		var dusk := clampf((p - DUSK_FROM) / (1.0 - DUSK_FROM), 0.0, 1.0)
		game._night = maxf(move_toward(game._night, 0.0, dt * 0.7), dusk)
	else:
		game._night = move_toward(game._night, 1.0, dt * 0.7)
	var n := night_amount()  # 0 by day, 1 in the calm of the night: moonlight and lamps
	# East is the right of the screen and west is the left, so shadows run across
	# the picture: leftward in the morning, rightward by evening. Overhead at noon
	# (about 0.3 of the day), low in the west when the sunset is done. The arc leans a
	# little toward the camera so the faces we see are lit at midday.
	var day_arc := lerpf(24.0, 90.0, p / 0.3) if p < 0.3 else lerpf(90.0, 156.0, minf((p - 0.3) / (DUSK_FROM - 0.3), 1.0))
	var arc := deg_to_rad(lerpf(day_arc, 128.0, n))
	var east := Vector3(1, 0, -1).normalized()
	var over := Vector3(0, 1, 0).rotated(east, deg_to_rad(Game.SUN_LEAN))
	var from := east * cos(arc) + over * sin(arc)
	game._sun.basis = Basis.looking_at(-from)
	game._sun.light_color = game._sun.light_color.lerp(Color("#a9bdff"), n)  # cool silver moonlight
	game._env.background_color = Color(Scenery.t().backdrop).lerp(Color("#d9c9cc"), t).lerp(Color("#161b34"), n)
	game._env.ambient_light_color = Color("#ece0dc").lerp(Color("#d9bfd0"), t).lerp(Color("#6f80b8"), n)  # deep blue shade
	game._env.ambient_light_energy = lerpf(0.62, 0.5, n)
	game._env.tonemap_exposure = lerpf(1.12, 1.0, n)
	game._sun.light_energy = lerpf(lerpf(Game.SUN_ENERGY.x, Game.SUN_ENERGY.y, t), 0.42, n)
	for l in game._sconces:  # practical lights come up as the sun goes down, and glow warm all night
		l.light_energy = float(l.get_meta("full", 0.45)) * lerpf(lerpf(0.35, 1.0, t), 1.7, n)


func popup(text: String, at: Vector3, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.no_depth_test = true
	l.font_size = 64
	l.outline_size = 20
	l.pixel_size = 0.006
	l.modulate = col
	l.outline_modulate = Color(Build.PAPER)
	l.position = at
	game.add_child(l)
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", at.y + 1.3, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.7)
	tw.tween_property(l, "outline_modulate:a", 0.0, 0.5).set_delay(0.7)
	tw.chain().tween_callback(l.queue_free)

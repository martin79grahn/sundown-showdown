extends Node2D
## Sundown Showdown: a marshal walks up through a frontier town, a canyon and a railyard, shooting
## up-left, up and up-right at outlaws, with a wanted outlaw waiting at the end of each stage.
## World coordinates: y grows downward and the camera moves up, so screen y = world y + dist.

const SAVE := "user://save.cfg"
const W := 720.0
const PANEL := 300.0
const SCROLL := 62.0
const STAGE_LEN := 5200.0
const BULLET_SPEED := 920.0
const DIRS := [Vector2(-0.5, -0.866), Vector2(0, -1), Vector2(0.5, -0.866)]
const STAGES := [
	{"name": "DUSTWATER TOWN", "theme": "town", "ground": Color("#d8b07a"), "ground2": Color("#c29864"), "tint": Color(1.0, 0.98, 0.94),
		"margin": [130.0, 130.0], "shadow": Vector2(9, 7), "boss": "mae",
		"groups": {"outlaws": 4, "flank": 3, "knives": 2, "riflemen": 2, "dynamite": 1}},
	{"name": "RED MESA PASS", "theme": "canyon", "ground": Color("#d58c5a"), "ground2": Color("#bb7148"), "tint": Color(1.0, 0.92, 0.84),
		"margin": [118.0, 118.0], "shadow": Vector2(13, 8), "boss": "jack",
		"groups": {"outlaws": 3, "flank": 2, "knives": 2, "riflemen": 2, "dynamite": 2, "riders": 2}},
	{"name": "SUNDOWN RAILYARD", "theme": "rail", "ground": Color("#b98a68"), "ground2": Color("#9e7154"), "tint": Color(1.0, 0.8, 0.74),
		"margin": [150.0, 120.0], "shadow": Vector2(24, 9), "boss": "conductor",
		"groups": {"outlaws": 3, "flank": 3, "knives": 2, "riflemen": 3, "dynamite": 2, "riders": 3}},
	{"name": "SILVER CREEK MINE", "theme": "mine", "ground": Color("#9a8a78"), "ground2": Color("#82725f"), "tint": Color(0.92, 0.9, 0.96),
		"margin": [124.0, 124.0], "shadow": Vector2(10, 9), "boss": "pete", "glow": 0.06,
		"groups": {"outlaws": 3, "flank": 2, "knives": 3, "riflemen": 3, "dynamite": 3, "riders": 1}},
	{"name": "DRY BONES DESERT", "theme": "desert", "ground": Color("#e8cc92"), "ground2": Color("#d6b47a"), "tint": Color(1.0, 0.86, 0.74),
		"margin": [96.0, 96.0], "shadow": Vector2(20, 8), "boss": "vulture", "glow": 0.3,
		"groups": {"outlaws": 3, "flank": 3, "knives": 2, "riflemen": 2, "dynamite": 1, "riders": 4}},
	{"name": "FORT RENEGADE", "theme": "fort", "ground": Color("#a88a66"), "ground2": Color("#927352"), "tint": Color(0.86, 0.74, 0.84),
		"margin": [140.0, 140.0], "shadow": Vector2(28, 10), "boss": "havoc", "glow": 0.42,
		"groups": {"outlaws": 4, "flank": 3, "knives": 2, "riflemen": 4, "dynamite": 2, "riders": 2}},
]
## How hard the outlaws push: player hearts, enemy bullet speed, how fast they shoot (pace), the gap between
## attacks, boss health and how much money they drop.
const DIFFS := ["easy", "normal", "hard"]
const DIFF := {
	"easy": {"name": "EASY", "hp": 5, "shot": 0.8, "pace": 0.75, "gap": 1.3, "boss": 0.7, "drop": 1.25},
	"normal": {"name": "NORMAL", "hp": 3, "shot": 1.0, "pace": 1.0, "gap": 1.0, "boss": 1.0, "drop": 1.0},
	"hard": {"name": "HARD", "hp": 3, "shot": 1.2, "pace": 1.25, "gap": 0.75, "boss": 1.35, "drop": 0.85},
}
const MAGNET := 150.0                 # pickups within this distance fly to the player
const FOES := {
	"outlaw": {"hp": 1, "r": 18.0, "score": 100},
	"rifleman": {"hp": 2, "r": 18.0, "score": 200},
	"knife": {"hp": 1, "r": 16.0, "score": 150},
	"dynamite": {"hp": 2, "r": 18.0, "score": 250},
	"rider": {"hp": 3, "r": 26.0, "score": 400},
}
const LOOKS := {
	"player": {"hat": Color("#d8c39a"), "shirt": Color("#3b6ea8"), "pants": Color("#5a4632"), "bandana": Color(0, 0, 0, 0), "hair": Color("#6b3e22")},
	"outlaw": {"hat": Color("#2a2228"), "shirt": Color("#8a4a2e"), "pants": Color("#3e3a44"), "bandana": Color("#b7322c"), "hair": Color("#222")},
	"rifleman": {"hat": Color("#5b4a3a"), "shirt": Color("#56683e"), "pants": Color("#3a3226"), "bandana": Color("#d6c06a"), "hair": Color("#222")},
	"knife": {"hat": Color("#7a2a2a"), "shirt": Color("#c9b48a"), "pants": Color("#3e3a44"), "bandana": Color("#222228"), "hair": Color("#222")},
	"dynamite": {"hat": Color("#3d3d48"), "shirt": Color("#9a7a3a"), "pants": Color("#4a3a2a"), "bandana": Color("#4a7ab0"), "hair": Color("#222")},
	"rider": {"hat": Color("#1e1a20"), "shirt": Color("#5a2a4a"), "pants": Color("#2a2630"), "bandana": Color("#b7322c"), "hair": Color("#222")},
}
const BOSSES := {
	"mae": {"name": "BLACKJACK MAE", "hp": 45.0, "r": 36.0, "bounty": 5000, "y": 0.2},
	"jack": {"name": "IRONHIDE JACK", "hp": 70.0, "r": 46.0, "bounty": 8000, "y": 0.19},
	"conductor": {"name": "THE CONDUCTOR", "hp": 90.0, "r": 40.0, "bounty": 12000, "y": 0.15},
	"pete": {"name": "POWDER PETE", "hp": 100.0, "r": 40.0, "bounty": 15000, "y": 0.17},
	"vulture": {"name": "THE VULTURE", "hp": 105.0, "r": 34.0, "bounty": 18000, "y": 0.2},
	"havoc": {"name": "GENERAL HAVOC", "hp": 140.0, "r": 48.0, "bounty": 25000, "y": 0.15},
}
const BOSS_LOOK := {
	"mae": {"hat": Color("#2a1a30"), "shirt": Color("#9a3a6a"), "pants": Color("#3a1a3a"), "bandana": Color(0, 0, 0, 0), "hair": Color("#c96")},
	"jack": {"hat": Color("#3a3a40"), "shirt": Color("#8a9098"), "pants": Color("#3a3a40"), "bandana": Color("#2a2a30"), "hair": Color("#222")},
	"conductor": {"hat": Color("#1e2a4a"), "shirt": Color("#2a3a6a"), "pants": Color("#1e2a4a"), "bandana": Color(0, 0, 0, 0), "hair": Color("#ddd")},
	"pete": {"hat": Color("#e0b030"), "shirt": Color("#7a5a3a"), "pants": Color("#3a4a6a"), "bandana": Color("#c0392b"), "hair": Color("#9a9a9a")},
	"vulture": {"hat": Color("#151216"), "shirt": Color("#8a3a26"), "pants": Color("#2a2228"), "bandana": Color("#151216"), "hair": Color("#222")},
	"havoc": {"hat": Color("#2a2a26"), "shirt": Color("#4a5a3a"), "pants": Color("#2e3426"), "bandana": Color("#d4a83a"), "hair": Color("#ccc")},
}
const SIGNS := ["SALOON", "BANK", "HOTEL", "GENERAL STORE", "SHERIFF", "BARBER", "LIVERY", "ASSAY OFFICE", "POST OFFICE", "GUNSMITH", "DRY GOODS", "BATHS"]
const ROOFS := [Color("#7a5a44"), Color("#5f6b74"), Color("#8a4b3c"), Color("#6b5e4e"), Color("#4f5a48"), Color("#866a50")]
const PICKS := {
	"coin": {"label": "+$", "col": Color("#ffd166")},
	"bag": {"label": "+$40", "col": Color("#ffd166")},
	"ammo": {"label": "AMMO", "col": Color("#c8e66a")},
	"heart": {"label": "+HEART", "col": Color("#ff6b6b")},
	"boots": {"label": "FAST BOOTS", "col": Color("#c98a4b")},
	"rifle": {"label": "LONG RIFLE", "col": Color("#9ad1ff")},
	"twin": {"label": "TWIN SHOT", "col": Color("#ffe08a")},
	"badge": {"label": "STAR BADGE!", "col": Color("#ffe66d")},
}
## Guns: the pistol never runs dry; the others are bought in the shop and fed by ammo that outlaws drop.
const GUNS := {
	"pistol": {"name": "PISTOL", "cd": 0.17, "dmg": 1, "range": 560.0, "max": -1},
	"magnum": {"name": "MAGNUM", "cd": 0.34, "dmg": 3, "range": 720.0, "max": 48, "buy": 24, "pick": 8, "price": 100, "refill": 30,
		"desc": "Hits three times as hard, reaches further"},
	"shotgun": {"name": "SHOTGUN", "cd": 0.55, "dmg": 1, "range": 340.0, "pellets": 5, "spread": 0.3, "max": 30, "buy": 15, "pick": 5,
		"price": 150, "refill": 40, "desc": "Five pellets in a wide spray, short range"},
	"mg": {"name": "MACHINE GUN", "cd": 0.075, "dmg": 1, "range": 620.0, "spread": 0.06, "max": 240, "buy": 120, "pick": 30,
		"price": 250, "refill": 60, "desc": "A hail of lead, but eats ammo"},
}
const GUN_ORDER := ["pistol", "magnum", "shotgun", "mg"]
const HORSE_PRICE := 200
const HORSE_MEND := 80
const HORSE_HP := 3
const SHOP_AT := STAGE_LEN * 0.5     # the trading post stands halfway up each stage
const DROP := {"outlaw": 10, "knife": 10, "rifleman": 15, "dynamite": 20, "rider": 30}
const SOUNDS := ["shot", "eshot", "hit", "down", "boom", "pick", "power", "hurt", "boss", "clear", "over", "start", "thud", "throw", "music"]

var H := 1280.0
var field_h := 1280.0
var touch := false
var screen := "title"                # title, play, pause, over, win
var phase := "run"                   # run, poster, boss, clear
var phase_t := 0.0
var t := 0.0
var dist := 0.0
var scroll := SCROLL
var stage := 0
var loop := 0
var score := 0
var cash := 0                         # money for the trading post, separate from the score
var shop := {}                        # the trading post prop of this stage
var shop_done := false
var shop_sel := 0
var shop_t := 0.0
var shop_msg := ""
var shop_msg_t := 0.0
var shop_ok := false
var horse_t := 0.0
var best := 0
var bests := {"easy": 0, "normal": 0, "hard": 0}
var diff := "normal"
var new_best := false
var pl := {}
var pbul: Array = []
var ebul: Array = []
var enemies: Array = []
var props: Array = []
var decor: Array = []
var pickups: Array = []
var parts: Array = []
var decals: Array = []
var bombs: Array = []
var weeds: Array = []
var events: Array = []
var boss := {}
var banner := ""
var banner_t := 0.0
var shake := 0.0
var over_t := 0.0
var fingers := {}                    # touch index -> "stick", "fire0".."fire2", "pause" or ""
var stick := Vector2.ZERO
var weed_t := 5.0
var muted := false
var music: AudioStreamPlayer
var sfx: Array = []
var sounds := {}
var font: Font
var hud: Node2D
var wo := Vector2.ZERO                # world draw offset: scroll plus shake
var tint: ColorRect


func _ready() -> void:
	randomize()
	font = ThemeDB.fallback_font
	touch = OS.has_feature("mobile")
	_setup_input()
	_load()
	_setup_audio()
	tint = ColorRect.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tint.material = mat
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)
	hud = Node2D.new()
	add_child(hud)
	hud.draw.connect(_draw_hud)
	_fit()
	_new_player()
	_build_stage(0)
	music.play()
	music.stream_paused = muted
	_dev_args()


## Developer flags after "--": --test=shop (start just before the trading post with $600),
## --test=guns (all guns and a horse), --keys=a,b (actions held), --sel=N (shop row), --open (open the shop).
func _dev_args() -> void:
	var a := " ".join(OS.get_cmdline_user_args())
	if a.contains("--touch"):
		touch = true
		_fit()
	if a.contains("--test="):
		muted = true
		music.stream_paused = true
		_start_game()
		if a.contains("--test=shop"):
			cash = 600
			dist = SHOP_AT - 120.0
			pl.pos = Vector2(W / 2.0, field_h - 150.0 - dist)
			enemies.clear()
			events = events.filter(func(e: Array) -> bool: return e[0] > dist)
		for k in a.split(" "):
			if k.begins_with("--stage="):
				_begin_stage(int(k.substr(8)))
			if k.begins_with("--diff="):
				diff = k.substr(7)
			if k == "--boss":
				dist = STAGE_LEN
				shop_done = true
				events.clear()
				phase = "boss"
				_spawn_boss()
				boss.pos.y = field_h * float(BOSSES[boss.key].y) - dist
				boss.state = "fight"
				pl.pos = Vector2(W / 2.0, field_h - 150.0 - dist)
		if a.contains("--test=guns"):
			pl.guns = {"pistol": -1, "magnum": 24, "shotgun": 15, "mg": 120}
			pl.horse = HORSE_HP
			pl.gun = "shotgun"
			cash = 999
		if a.contains("--open"):
			pl.pos = shop.pos + Vector2(0, 50)
			_open_shop()
			shop_t = 1.0
		if a.contains("--log"):
			var tm := Timer.new()
			tm.wait_time = 3.0
			tm.autostart = true
			add_child(tm)
			tm.timeout.connect(func() -> void: print("pl %s boss %s bul %d | stage %d phase %s screen %s boss %s hp %d horse %d cash %d score %d" % [pl.pos, boss.get("pos", "-"), pbul.size(), 
				stage, phase, screen, str(boss.get("hp", "-")), pl.hp, pl.horse, cash, score]))
		for k in a.split(" "):
			if k.begins_with("--py="):
				pl.pos.y = field_h * float(k.substr(5)) - dist
			if k.begins_with("--sel="):
				shop_sel = int(k.substr(6))
			if k.begins_with("--keys="):
				for act in k.substr(7).split(","):
					Input.action_press(act)


func _setup_input() -> void:
	_bind("left", [KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT], [JOY_AXIS_LEFT_X, -1.0])
	_bind("right", [KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT], [JOY_AXIS_LEFT_X, 1.0])
	_bind("up", [KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP], [JOY_AXIS_LEFT_Y, -1.0])
	_bind("down", [KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN], [JOY_AXIS_LEFT_Y, 1.0])
	_bind("fire0", [KEY_Z, KEY_J], [JOY_BUTTON_X, JOY_BUTTON_LEFT_SHOULDER], [])
	_bind("fire1", [KEY_X, KEY_K, KEY_SPACE], [JOY_BUTTON_Y, JOY_BUTTON_A], [])
	_bind("fire2", [KEY_C, KEY_L], [JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER], [])
	_bind("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START], [])
	_bind("swap", [KEY_Q, KEY_TAB], [JOY_BUTTON_BACK], [JOY_AXIS_TRIGGER_RIGHT, 1.0])
	_bind("ok", [KEY_ENTER, KEY_SPACE, KEY_X, KEY_Z, KEY_C], [JOY_BUTTON_A, JOY_BUTTON_START], [])


func _bind(action: String, keys: Array, buttons: Array, axis: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.4)
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(action, e)
	for b in buttons:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		InputMap.action_add_event(action, e)
	if not axis.is_empty():
		var e := InputEventJoypadMotion.new()
		e.axis = axis[0]
		e.axis_value = axis[1]
		InputMap.action_add_event(action, e)


# ------------------------------------------------------------------ sound and saving

func _setup_audio() -> void:
	music = AudioStreamPlayer.new()
	music.volume_db = -6.0
	add_child(music)
	for i in 10:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx.append(p)
	for n in SOUNDS:
		var s: AudioStreamWAV = load("res://assets/sfx/%s.wav" % n)
		if n == "music":
			s.loop_mode = AudioStreamWAV.LOOP_FORWARD
			s.loop_begin = 0
			s.loop_end = int(s.get_length() * s.mix_rate)
		sounds[n] = s
	music.stream = sounds.music


func play(n: String, vol := 0.0, pitch := 1.0) -> void:
	if muted:
		return
	var pick: AudioStreamPlayer = sfx[0]
	for p in sfx:
		if not p.playing:
			pick = p
			break
	pick.stream = sounds[n]
	pick.volume_db = vol
	pick.pitch_scale = pitch
	pick.play()


func _load() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE) == OK:
		for d in DIFFS:   # the best score before difficulties existed counts as normal
			bests[d] = cf.get_value("game", "best_" + d, cf.get_value("game", "best", 0) if d == "normal" else 0)
		muted = cf.get_value("game", "muted", false)
		diff = cf.get_value("game", "diff", "normal")
		if not DIFF.has(diff):
			diff = "normal"
	best = bests[diff]


func _save() -> void:
	var cf := ConfigFile.new()
	bests[diff] = maxi(bests[diff], best)
	for d in DIFFS:
		cf.set_value("game", "best_" + d, bests[d])
	cf.set_value("game", "diff", diff)
	cf.set_value("game", "muted", muted)
	cf.save(SAVE)


# ------------------------------------------------------------------ input

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		touch = true
		_fit()
		if event.pressed and screen == "shop":
			_shop_tap(event.position)
			return
		if event.pressed:
			var b := _button_at(event.position)
			fingers[event.index] = b
			if b == "swap" and screen == "play":
				_next_gun()
			elif b == "stick":
				_stick_at(event.position)
			elif b == "pause" and screen in ["play", "pause"]:
				_toggle_pause()
			elif screen == "title":
				_title_tap(event.position)
			elif screen in ["over", "win", "pause"] and b != "pause":
				_tap()
		else:
			if fingers.get(event.index, "") == "stick":
				stick = Vector2.ZERO
			fingers.erase(event.index)
	elif event is InputEventScreenDrag:
		var cur: String = fingers.get(event.index, "")
		if cur == "stick":
			_stick_at(event.position)
		else:
			var b := _button_at(event.position)
			if b.begins_with("fire"):
				fingers[event.index] = b
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if screen == "shop":
			_shop_tap(event.position)
		elif screen == "title":
			_title_tap(event.position)
		elif screen in ["over", "win", "pause"]:
			_tap()
	elif event is InputEventKey and event.pressed and not event.echo:
		if screen == "play" and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_4:
			_pick_gun(GUN_ORDER[event.physical_keycode - KEY_1])
		elif event.physical_keycode == KEY_M:
			muted = not muted
			music.stream_paused = muted
			_save()
		elif event.physical_keycode == KEY_F11:
			var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		match screen:
			"play":
				_toggle_pause()
			"shop":
				_close_shop()
			"pause", "over", "win":
				_to_title()
			_:
				get_tree().quit()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if screen == "play":
			_toggle_pause()


func D() -> Dictionary:
	return DIFF[diff]


func _set_diff(d: String) -> void:
	if d == diff:
		return
	diff = d
	best = bests[diff]
	play("pick", -6.0, 1.2)
	_save()


func _diff_rect(i: int) -> Rect2:
	return Rect2(W / 2.0 - 75.0 + (i - 1) * 170.0, field_h * 0.24 + 470.0, 150, 56)


## A tap on the title screen: on a difficulty button it picks that difficulty, anywhere else it starts.
func _title_tap(p: Vector2) -> void:
	for i in DIFFS.size():
		if _diff_rect(i).grow(6).has_point(p):
			_set_diff(DIFFS[i])
			return
	_tap()


func _tap() -> void:
	match screen:
		"title":
			_start_game()
		"pause":
			_toggle_pause()
		"over":
			if over_t > 1.2:
				_to_title()
		"win":
			if over_t > 2.0:
				loop += 1
				_begin_stage(0)
				screen = "play"


func _toggle_pause() -> void:
	if screen == "play":
		screen = "pause"
		fingers.clear()
		stick = Vector2.ZERO
	elif screen == "pause":
		screen = "play"


func _stick_center() -> Vector2:
	return Vector2(150, H - PANEL / 2.0)


func _fire_buttons() -> Array:
	var c := Vector2(W - 190, H - PANEL / 2.0 + 30)
	return [c + Vector2(-112, -28), c + Vector2(0, -78), c + Vector2(112, -28)]


func _swap_button() -> Vector2:
	return Vector2(306, field_h + 74)


func _button_at(p: Vector2) -> String:
	if p.distance_to(Vector2(W - 44, 44)) < 40.0:
		return "pause"
	if not touch or p.y < field_h:
		return ""
	if p.distance_to(_swap_button()) < 50.0:
		return "swap"
	var fb := _fire_buttons()
	for i in 3:
		if p.distance_to(fb[i]) < 62.0:
			return "fire%d" % i
	if p.x < W * 0.5:
		return "stick"
	return ""


func _stick_at(p: Vector2) -> void:
	stick = ((p - _stick_center()) / 80.0).limit_length(1.0)
	if stick.length() < 0.2:
		stick = Vector2.ZERO


func _move_input() -> Vector2:
	var v := Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down"))
	v += stick
	return v.limit_length(1.0)


func _fire_held(i: int) -> bool:
	return Input.is_action_pressed("fire%d" % i) or fingers.values().has("fire%d" % i)


# ------------------------------------------------------------------ flow

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	t += dt
	_fit()
	if Input.is_action_just_pressed("pause") and screen in ["play", "pause"]:
		_toggle_pause()
	match screen:
		"title":
			dist += 30.0 * dt
			if dist > STAGE_LEN:
				dist = 0.0
			_update_weeds(dt)
			var di := DIFFS.find(diff)
			if Input.is_action_just_pressed("left"):
				_set_diff(DIFFS[maxi(di - 1, 0)])
			elif Input.is_action_just_pressed("right"):
				_set_diff(DIFFS[mini(di + 1, DIFFS.size() - 1)])
			elif Input.is_action_just_pressed("ok"):
				_start_game()
		"play":
			_update_play(dt)
		"pause":
			if Input.is_action_just_pressed("ok"):
				_toggle_pause()
		"shop":
			_update_shop(dt)
		"over", "win":
			over_t += dt
			_update_bullets(dt)
			_update_bombs(dt)
			if Input.is_action_just_pressed("ok"):
				_tap()
	if screen != "pause":
		_update_parts(dt)
		banner_t -= dt
	shake = maxf(0.0, shake - dt * 2.5)
	var tc: Color = STAGES[stage].tint
	tint.color = tc
	tint.position = Vector2(-40, -40)
	tint.size = Vector2(W + 80, field_h + 40)
	queue_redraw()
	hud.queue_redraw()


func _fit() -> void:
	H = get_viewport_rect().size.y
	field_h = H - (PANEL if touch else 0.0)


func _view_top() -> float:
	return -dist


func _screen_y(wy: float) -> float:
	return wy + dist


func _to_title() -> void:
	screen = "title"
	loop = 0
	enemies.clear()
	ebul.clear()
	pbul.clear()
	bombs.clear()
	boss = {}
	_build_stage(0)
	dist = 0.0


func _new_player() -> void:
	pl = {"pos": Vector2(W / 2.0, field_h - 150.0), "hp": D().hp, "inv": 0.0, "speed_lv": 0, "gun_lv": 0, "twin": false, "badge": 0.0,
		"walk": 0.0, "fire_cd": 0.0, "aim": Vector2(0, -1), "flash": 0.0, "dead": false, "hp_max": maxi(5, D().hp),
		"guns": {"pistol": -1}, "gun": "pistol", "horse": 0}


func _start_game() -> void:
	score = 0
	cash = 0
	loop = 0
	new_best = false
	_new_player()
	_begin_stage(0)
	screen = "play"
	play("start")


func _begin_stage(i: int) -> void:
	stage = i
	dist = 0.0
	scroll = SCROLL
	phase = "run"
	enemies.clear()
	pbul.clear()
	ebul.clear()
	bombs.clear()
	pickups.clear()
	decals.clear()
	parts.clear()
	boss = {}
	shop_done = false
	_build_stage(i)
	pl.pos = Vector2(W / 2.0, field_h - 150.0)
	pl.inv = 1.5
	banner = STAGES[i].name if loop == 0 else "%s  (ROUND %d)" % [STAGES[i].name, loop + 1]
	banner_t = 3.0


## Lays out a stage: the scenery on both sides, cover in the street and the timeline of attacks.
func _build_stage(i: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1000 + i * 77 + loop * 13
	props.clear()
	decor.clear()
	events.clear()
	var st: Dictionary = STAGES[i]
	var th: String = st.theme
	var m: Array = st.margin
	var end := -(STAGE_LEN + 2200.0)
	if th == "town":
		for side in 2:
			var y := 1500.0
			while y > end:
				var length := rng.randf_range(170, 300)
				decor.append({"kind": "building", "side": side, "y0": y - length, "y1": y, "roof": ROOFS[rng.randi() % ROOFS.size()],
					"sign": SIGNS[rng.randi() % SIGNS.size()], "seed": rng.randf() * 100.0})
				if rng.randf() < 0.5:
					decor.append({"kind": "trough", "pos": Vector2(m[0] + 8.0 if side == 0 else W - m[1] - 8.0, y - length * 0.5 + 40.0)})
				y -= length + rng.randf_range(16, 44)
	elif th == "canyon":
		var y := 1500.0
		while y > end:
			var side := rng.randi() % 2
			var x := rng.randf_range(m[0] + 10, m[0] + 60) if side == 0 else rng.randf_range(W - m[1] - 60, W - m[1] - 10)
			decor.append({"kind": "cactus" if rng.randf() < 0.6 else "bush", "pos": Vector2(x, y), "s": rng.randf_range(0.8, 1.3), "seed": rng.randf() * 50.0})
			y -= rng.randf_range(90, 200)
	elif th == "mine":
		var y := 1500.0
		while y > end:
			decor.append({"kind": "timber", "y": y, "seed": rng.randf() * 10.0})
			if rng.randf() < 0.6:
				var side := rng.randi() % 2
				decor.append({"kind": "orepile", "pos": Vector2(rng.randf_range(10, m[0] - 40) if side == 0 else rng.randf_range(W - m[1] + 40, W - 10), y - 120.0),
					"seed": rng.randf() * 10.0})
			y -= rng.randf_range(230, 300)
	elif th == "desert":
		var y := 1500.0
		while y > end:
			var side := rng.randi() % 2
			var x := rng.randf_range(12, m[0] - 6) if side == 0 else rng.randf_range(W - m[1] + 6, W - 12)
			var r := rng.randf()
			decor.append({"kind": "cactus" if r < 0.45 else ("skull" if r < 0.7 else "dune"), "pos": Vector2(x, y), "s": rng.randf_range(0.8, 1.3), "seed": rng.randf() * 50.0})
			if rng.randf() < 0.25:
				decor.append({"kind": "skull", "pos": Vector2(rng.randf_range(m[0] + 30, W - m[1] - 30), y - 60.0), "s": 0.8, "seed": rng.randf() * 50.0})
			y -= rng.randf_range(70, 150)
	elif th == "fort":
		var y := 1500.0
		while y > end:
			decor.append({"kind": "tower", "side": rng.randi() % 2, "y": y})
			if rng.randf() < 0.7:
				decor.append({"kind": "tent", "pos": Vector2(rng.randf_range(24, m[0] - 60), y - 260.0) if rng.randf() < 0.5 else Vector2(rng.randf_range(W - m[1] + 60, W - 24), y - 260.0),
					"col": [Color("#d8cbb0"), Color("#c9b48a"), Color("#b8a888")][rng.randi() % 3]})
			y -= rng.randf_range(520, 760)
	else:
		var y := 1500.0
		while y > end:
			var cars := rng.randi_range(2, 4)
			for k in cars:
				decor.append({"kind": "car", "y0": y - 150.0, "y1": y, "col": [Color("#8a3a2e"), Color("#5a3a2a"), Color("#3e5a48"), Color("#6a5a3a")][rng.randi() % 4]})
				y -= 162.0
			y -= rng.randf_range(260, 520)
		y = 1500.0
		while y > end:
			decor.append({"kind": "pole", "pos": Vector2(W - 60.0, y)})
			y -= 300.0
	# cover and obstacles in the street (none on the first screen)
	var y2 := field_h - 560.0
	while y2 > -(STAGE_LEN + 300.0):
		if rng.randf() < 0.55:
			var x := rng.randf_range(m[0] + 40, W - m[1] - 40)
			var n := rng.randi_range(1, 3)
			for k in n:
				var kind := "barrel" if rng.randf() < 0.55 else "crate"
				props.append({"kind": kind, "pos": Vector2(clampf(x + k * 36.0 - (n - 1) * 18.0, m[0] + 20, W - m[1] - 20), y2 + rng.randf_range(-8, 8)),
					"half": Vector2(16, 16), "hp": 3, "solid": true, "hit": 0.0, "seed": rng.randf() * 10.0})
		elif th == "canyon" and rng.randf() < 0.5:
			props.append({"kind": "rock", "pos": Vector2(rng.randf_range(m[0] + 40, W - m[1] - 40), y2), "half": Vector2(24, 20), "hp": -1, "solid": true, "hit": 0.0, "seed": rng.randf() * 10.0})
		elif th == "mine" and rng.randf() < 0.5:
			props.append({"kind": "cart", "pos": Vector2(rng.randf_range(m[0] + 40, W - m[1] - 40), y2), "half": Vector2(22, 30), "hp": -1, "solid": true, "hit": 0.0, "seed": rng.randf() * 10.0})
		elif th == "desert" and rng.randf() < 0.45:
			props.append({"kind": "rock", "pos": Vector2(rng.randf_range(m[0] + 40, W - m[1] - 40), y2), "half": Vector2(24, 20), "hp": -1, "solid": true, "hit": 0.0,
				"seed": rng.randf() * 10.0, "col": Color("#c9a77a")})
		elif th in ["town", "fort"] and rng.randf() < 0.25:
			props.append({"kind": "wagon", "pos": Vector2(rng.randf_range(m[0] + 50, W - m[1] - 50), y2), "half": Vector2(30, 62), "hp": -1, "solid": true, "hit": 0.0, "seed": 0.0})
		y2 -= rng.randf_range(170, 280)
	# the attacks
	var groups: Dictionary = st.groups
	var pool := []
	for g in groups:
		for k in groups[g]:
			pool.append(g)
	var d := 160.0
	while d < STAGE_LEN - 250.0:
		var g: String = pool[rng.randi() % pool.size()]
		if d < SHOP_AT - 1200.0 or d > SHOP_AT + 250.0:   # a quiet street around the trading post
			events.append([d, g])
		d += rng.randf_range(250, 400) / (1.0 + loop * 0.25) * D().gap
	# the trading post: a counter across the middle of the street, halfway up
	var shop_y := -SHOP_AT + field_h * 0.3
	props = props.filter(func(p: Dictionary) -> bool: return p.pos.y < shop_y - 220.0 or p.pos.y > shop_y + 360.0)
	shop = {"kind": "shop", "pos": Vector2((m[0] + W - m[1]) / 2.0, shop_y), "half": Vector2(92, 26), "hp": -1, "solid": true, "hit": 0.0, "seed": 0.0}
	props.append(shop)


func _foe(kind: String, pos: Vector2) -> Dictionary:
	var f: Dictionary = FOES[kind]
	return {"kind": kind, "pos": pos, "hp": f.hp + (1 if loop > 1 else 0), "t": randf() * 5.0, "state": "walk", "st": 0.0, "target": pos,
		"shots": 0, "walk": 0.0, "hit": 0.0, "fire": randf_range(0.6, 1.2), "aim": Vector2(0, 1)}


func _post() -> Vector2:
	var m: Array = STAGES[stage].margin
	return Vector2(randf_range(m[0] + 40, W - m[1] - 40), randf_range(field_h * 0.06, field_h * 0.42) - dist)


func _spawn_group(g: String) -> void:
	var top := -dist - 40.0
	var m: Array = STAGES[stage].margin
	match g:
		"outlaws":
			for k in 2 + (1 if loop > 0 else 0):
				var e := _foe("outlaw", Vector2(randf_range(m[0] + 30, W - m[1] - 30), top - k * 50.0))
				e.target = _post()
				enemies.append(e)
		"flank":
			for k in 2:
				var e := _foe("outlaw", Vector2(-30.0 if k == 0 else W + 30.0, randf_range(field_h * 0.1, field_h * 0.35) - dist))
				e.target = _post()
				enemies.append(e)
		"knives":
			for k in 3:
				var e := _foe("knife", Vector2(randf_range(m[0] + 30, W - m[1] - 30), top - k * 70.0))
				enemies.append(e)
		"riflemen":
			for k in 2:
				var x: float = m[0] - 12.0 if k == 0 else W - m[1] + 12.0
				if STAGES[stage].theme == "rail" and k == 0:
					x = 72.0
				var e := _foe("rifleman", Vector2(x, top - 60.0 - k * 120.0))
				e.state = "down"
				e.st = randf_range(0.5, 1.5)
				enemies.append(e)
		"dynamite":
			var e := _foe("dynamite", Vector2(randf_range(m[0] + 30, W - m[1] - 30), top))
			e.target = _post()
			enemies.append(e)
			var o := _foe("outlaw", Vector2(randf_range(m[0] + 30, W - m[1] - 30), top - 60.0))
			o.target = _post()
			enemies.append(o)
		"riders":
			for k in randi_range(1, 2):
				var e := _foe("rider", Vector2(randf_range(m[0] + 40, W - m[1] - 40), top - 60.0 - k * 160.0))
				e.state = "ride"
				enemies.append(e)


# ------------------------------------------------------------------ updates

func _update_play(dt: float) -> void:
	match phase:
		"run":
			dist += scroll * dt
			pl.pos.y -= scroll * dt
			if not shop_done and dist >= SHOP_AT:
				dist = SHOP_AT
				phase = "shop"
				banner = "TRADING POST"
				banner_t = 2.5
				_send_foes_away()
			while not events.is_empty() and events[0][0] <= dist:
				_spawn_group(events.pop_front()[1])
			if dist >= STAGE_LEN:
				phase = "poster"
				phase_t = 3.0
				play("boss")
		"poster":
			phase_t -= dt
			if phase_t <= 0.0:
				phase = "boss"
				_spawn_boss()
		"shop":
			if shop_done:
				phase = "run"
		"boss":
			_update_boss(dt)
		"clear":
			phase_t -= dt
			_update_boss(dt)
			if phase_t <= 0.0:
				if stage < STAGES.size() - 1:
					_begin_stage(stage + 1)
				else:
					screen = "win"
					over_t = 0.0
					if score > best:
						best = score
						new_best = true
						_save()
	_update_player(dt)
	if screen == "play" and not shop_done and not shop.is_empty() and not pl.dead:
		var dd: Vector2 = (pl.pos - shop.pos).abs()
		if dd.x < shop.half.x + 26.0 and dd.y < shop.half.y + 26.0:
			_open_shop()
			return
	_update_enemies(dt)
	_update_bullets(dt)
	_update_bombs(dt)
	_update_pickups(dt)
	_update_weeds(dt)
	for p in props:
		p.hit = maxf(0.0, p.hit - dt * 5.0)
	var bottom := field_h - dist + 120.0
	props = props.filter(func(p: Dictionary) -> bool: return p.pos.y < bottom and p.hp != 0)
	decals = decals.filter(func(d: Dictionary) -> bool: return d.pos.y < bottom)


func _update_player(dt: float) -> void:
	if pl.dead:
		return
	var m: Array = STAGES[stage].margin
	var mv := _move_input()
	var spd: float = 210.0 + 45.0 * pl.speed_lv + (60.0 if pl.horse > 0 else 0.0)
	pl.pos += mv * spd * dt
	if mv.length() > 0.1:
		pl.walk += dt * 11.0
		horse_t += dt * (0.6 + mv.length() * 0.5)
		if randf() < dt * 8.0:
			_dust(pl.pos + Vector2(0, 14))
	for p in props:
		if p.solid:
			pl.pos = _push_out(pl.pos, 15.0, p)
	var sy := _screen_y(pl.pos.y)
	pl.pos.x = clampf(pl.pos.x, m[0] + 16.0, W - m[1] - 16.0)
	pl.pos.y = clampf(sy, field_h * 0.16, field_h - 36.0) - dist
	pl.inv -= dt
	pl.badge -= dt
	pl.fire_cd -= dt
	pl.flash = maxf(0.0, pl.flash - dt)
	if Input.is_action_just_pressed("swap"):
		_next_gun()
	var fire := []
	for i in 3:
		if _fire_held(i):
			fire.append(i)
	if not fire.is_empty():
		pl.aim = (DIRS[fire[0]] as Vector2) if fire.size() == 1 else Vector2(0, -1)
		if pl.fire_cd <= 0.0:
			_fire(fire)


func _push_out(p: Vector2, r: float, prop: Dictionary) -> Vector2:
	var half: Vector2 = prop.half
	var c: Vector2 = prop.pos
	var q := Vector2(clampf(p.x, c.x - half.x, c.x + half.x), clampf(p.y, c.y - half.y, c.y + half.y))
	var d := p - q
	if d.length() >= r:
		return p
	if d.length() < 0.01:
		return Vector2(p.x, c.y + half.y + r)
	return q + d.normalized() * r


func _fire(dirs: Array) -> void:
	var id: String = pl.gun
	if id != "pistol" and pl.guns.get(id, 0) <= 0:
		_out_of_ammo()
		id = "pistol"
	var g: Dictionary = GUNS[id]
	var shotgun := id == "shotgun"
	var reach: float = g.range + (80.0 if shotgun else 150.0) * pl.gun_lv
	for i in dirs:
		if id != "pistol":
			if pl.guns[id] <= 0:
				break
			pl.guns[id] -= 1
		var d: Vector2 = DIRS[i]
		var origin: Vector2 = pl.pos + Vector2(d.x * 14.0 + 4.0, -20.0)
		var n: int = g.get("pellets", 1) + (2 if shotgun and pl.twin else 0)
		var spread: float = g.get("spread", 0.0)
		var offs := [-7.0, 7.0] if pl.twin and not shotgun else [0.0]
		for k in n:
			var dir := d
			if n > 1:
				dir = d.rotated(lerpf(-spread, spread, float(k) / (n - 1)) + randf_range(-0.04, 0.04))
			elif spread > 0.0:
				dir = d.rotated(randf_range(-spread, spread))
			var sp := BULLET_SPEED * (randf_range(0.85, 1.05) if shotgun else 1.0)
			for o in offs:
				pbul.append({"pos": origin + dir.orthogonal() * o, "vel": dir * sp, "life": reach / sp, "dmg": g.dmg, "gun": id})
	pl.fire_cd = g.cd * (0.55 if pl.badge > 0.0 else 1.0)
	pl.flash = 0.1 if id in ["magnum", "shotgun"] else 0.07
	match id:
		"magnum":
			play("shot", 0.0, 0.75)
			shake = maxf(shake, 0.12)
		"shotgun":
			play("shot", 0.0, 0.6)
			play("thud", -6.0)
			shake = maxf(shake, 0.2)
		"mg":
			play("shot", -9.0, 1.3)
		_:
			play("shot", -4.0)
	if id != "pistol" and pl.guns[id] <= 0:
		_out_of_ammo()


func _out_of_ammo() -> void:
	if pl.gun == "pistol":
		return
	_text(pl.pos + Vector2(0, -44), "OUT OF AMMO", Color("#ff9b8a"))
	pl.gun = "pistol"


## Next gun that has ammo (the pistol always does).
func _next_gun() -> void:
	var i := GUN_ORDER.find(pl.gun)
	for k in range(1, GUN_ORDER.size() + 1):
		var g: String = GUN_ORDER[(i + k) % GUN_ORDER.size()]
		if g == pl.gun:
			break
		if pl.guns.has(g) and (g == "pistol" or pl.guns[g] > 0):
			_pick_gun(g)
			return
	if pl.guns.size() == 1:
		_text(pl.pos + Vector2(0, -44), "BUY GUNS AT THE TRADING POST", Color("#ffe8b0"))


func _pick_gun(g: String) -> void:
	if not pl.guns.has(g) or g == pl.gun:
		return
	if g != "pistol" and pl.guns[g] <= 0:
		_text(pl.pos + Vector2(0, -44), "NO %s AMMO" % GUNS[g].name, Color("#ff9b8a"))
		return
	pl.gun = g
	pl.fire_cd = maxf(pl.fire_cd, 0.12)
	_text(pl.pos + Vector2(0, -44), GUNS[g].name, Color("#ffe8b0"))
	play("pick", -10.0, 0.8)


func _hurt_player() -> void:
	if pl.inv > 0.0 or pl.badge > 0.0 or pl.dead or screen != "play":
		return
	if pl.horse > 0:   # the horse takes the hit
		pl.horse -= 1
		pl.inv = 1.4
		shake = 0.6
		play("hurt", -2.0, 1.3)
		_burst(pl.pos, Color("#8a5a32"), 12, "debris")
		if pl.horse == 0:
			_text(pl.pos + Vector2(0, -44), "YOUR HORSE BOLTED!", Color("#ff9b8a"))
			_burst(pl.pos, Color(0.85, 0.75, 0.6, 0.5), 10, "smoke")
		else:
			_text(pl.pos + Vector2(0, -44), "HORSE HIT", Color("#ffb4a8"))
		return
	pl.hp -= 1
	pl.inv = 1.6
	pl.twin = false
	shake = 0.8
	play("hurt")
	_burst(pl.pos, Color("#ff6b6b"), 14, "spark")
	if pl.hp <= 0:
		pl.dead = true
		_burst(pl.pos, Color("#d8c39a"), 20, "debris")
		_hat(pl.pos, LOOKS.player.hat)
		screen = "over"
		over_t = 0.0
		if score > best:
			best = score
			new_best = true
			_save()
		play("over")


func _update_enemies(dt: float) -> void:
	var m: Array = STAGES[stage].margin
	var speed_k := 1.0 + loop * 0.15
	for e in enemies:
		e.t += dt
		e.hit = maxf(0.0, e.hit - dt * 6.0)
		if e.state == "dying":
			e.st -= dt
			if e.st <= 0.0:
				e.state = "gone"
			continue
		var to_pl: Vector2 = (pl.pos - e.pos).normalized()
		e.aim = to_pl
		match e.kind:
			"outlaw", "dynamite":
				if e.state == "walk" or e.state == "leave":
					var to: Vector2 = e.target - e.pos
					if to.length() < 6.0:
						if e.state == "leave":
							e.state = "gone"
						else:
							e.state = "aim"
							e.st = 0.6 if e.kind == "outlaw" else 0.9
					else:
						e.pos += to.normalized() * 95.0 * dt
						e.walk += dt * 9.0
				elif e.state == "aim":
					e.st -= dt * D().pace
					if e.st <= 0.0:
						if e.kind == "outlaw":
							_enemy_shot(e.pos + to_pl * 22.0, to_pl, 290.0 * speed_k, "ball")
						else:
							_throw_bomb(e.pos, pl.pos + Vector2(randf_range(-30, 30), randf_range(-30, 30)))
						e.shots += 1
						if e.shots >= (3 if e.kind == "outlaw" else 2):
							e.state = "leave"
							e.target = Vector2(-60.0 if e.pos.x < W / 2.0 else W + 60.0, e.pos.y + 40.0)
						else:
							e.state = "walk"
							e.target = _post()
			"knife":
				if e.state == "walk":
					var dir: Vector2 = (to_pl + Vector2(sin(e.t * 6.0) * 0.7, 0)).normalized()
					e.pos += dir * 175.0 * speed_k * dt
					e.walk += dt * 13.0
					if (pl.pos - e.pos).length() < 190.0:
						_enemy_shot(e.pos + to_pl * 18.0, to_pl, 400.0 * speed_k, "knife")
						play("throw")
						e.state = "leave"
						e.target = Vector2(-60.0 if e.pos.x > W / 2.0 else W + 60.0, e.pos.y - 80.0)
				else:
					var to: Vector2 = e.target - e.pos
					e.pos += to.normalized() * 200.0 * dt
					e.walk += dt * 13.0
					if to.length() < 10.0:
						e.state = "gone"
			"rifleman":
				e.st -= dt * D().pace
				if e.state == "down" and e.st <= 0.0 and _screen_y(e.pos.y) > 40.0:
					e.state = "up"
					e.st = 1.4
					e.shots = 0
				elif e.state == "up":
					if (e.shots == 0 and e.st < 1.0) or (e.shots == 1 and e.st < 0.5):
						_enemy_shot(e.pos + to_pl * 22.0, to_pl, 330.0 * speed_k, "ball")
						e.shots += 1
					if e.st <= 0.0:
						e.state = "down"
						e.st = randf_range(1.0, 1.8)
			"rider":
				e.pos.y += 190.0 * speed_k * dt
				e.pos.x += sin(e.t * 1.5) * 40.0 * dt
				e.pos.x = clampf(e.pos.x, m[0] + 30, W - m[1] - 30)
				e.fire -= dt * D().pace
				if e.fire <= 0.0 and e.pos.y < pl.pos.y - 60.0:
					e.fire = 0.9
					_enemy_shot(e.pos + to_pl * 30.0, to_pl, 320.0 * speed_k, "ball")
		# touching an outlaw hurts
		if e.state != "dying" and (pl.pos - e.pos).length() < FOES[e.kind].r + 12.0 and e.kind != "rifleman":
			_hurt_player()
	var bottom := field_h - dist + 90.0
	enemies = enemies.filter(func(e: Dictionary) -> bool: return e.state != "gone" and e.pos.y < bottom)


func _enemy_shot(p: Vector2, dir: Vector2, speed: float, kind: String) -> void:
	ebul.append({"pos": p, "vel": dir * speed * D().shot, "kind": kind, "rot": 0.0})
	if kind != "knife" and kind != "card":
		play("eshot", -6.0)


func _throw_bomb(from: Vector2, to: Vector2) -> void:
	var m: Array = STAGES[stage].margin
	to.x = clampf(to.x, m[0], W - m[1])
	bombs.append({"from": from, "to": to, "t": 0.0, "dur": 1.15})
	play("throw")


func _kill(e: Dictionary) -> void:
	e.state = "dying"
	e.st = 0.6
	score += FOES[e.kind].score
	_text(e.pos + Vector2(0, -30), "+%d" % FOES[e.kind].score, Color("#fff1c1"))
	_hat(e.pos, LOOKS[e.kind].hat)
	_burst(e.pos, Color("#d6b07a"), 8, "dust")
	play("down")
	if randf() < 0.6:
		pickups.append({"kind": "coin", "val": roundi(DROP[e.kind] * (loop + 1) * D().drop), "pos": e.pos, "t": 0.0})
	var owned: Array = pl.guns.keys().filter(func(g: String) -> bool: return g != "pistol")
	if not owned.is_empty() and randf() < 0.35:
		var w: String = pl.gun if pl.gun != "pistol" and randf() < 0.6 else owned[randi() % owned.size()]
		pickups.append({"kind": "ammo", "w": w, "pos": e.pos + Vector2(22, 10), "t": 0.0})


func _update_bullets(dt: float) -> void:
	var top := -dist - 40.0
	var bottom := field_h - dist + 40.0
	for b in pbul:
		b.pos += b.vel * dt
		b.life -= dt
		if b.pos.y < top or b.pos.x < -20 or b.pos.x > W + 20:
			b.life = 0.0
		for p in props:
			if b.life > 0.0 and p.solid and absf(b.pos.x - p.pos.x) < p.half.x and absf(b.pos.y - p.pos.y) < p.half.y:
				b.life = 0.0
				_burst(b.pos, Color("#f2d49b"), 4, "spark")
				if p.hp > 0:
					p.hp -= mini(p.hp, b.get("dmg", 1))
					p.hit = 1.0
					play("thud", -8.0)
					if p.hp == 0:
						_break_prop(p)
		for e in enemies:
			if b.life <= 0.0 or e.state == "dying" or (e.kind == "rifleman" and e.state != "up"):
				continue
			if (b.pos - e.pos).length() < FOES[e.kind].r:
				b.life = 0.0
				e.hp -= b.get("dmg", 1)
				e.hit = 1.0
				_burst(b.pos, Color("#ffe8a3"), 5, "spark")
				if e.hp <= 0:
					_kill(e)
				else:
					play("hit", -6.0)
		for w in weeds:
			if b.life > 0.0 and (b.pos - w.pos).length() < 18.0:
				b.life = 0.0
				w.dead = true
				score += 50
				_text(w.pos, "+50", Color("#fff1c1"))
				_burst(w.pos, Color("#a3824f"), 12, "debris")
		if b.life > 0.0 and not boss.is_empty() and boss.state == "fight":
			if (b.pos - boss.pos).length() < BOSSES[boss.key].r:
				b.life = 0.0
				boss.hp -= float(b.get("dmg", 1))
				boss.hit = 1.0
				_burst(b.pos, Color("#ffe8a3"), 5, "spark")
				play("hit", -8.0)
				if boss.hp <= 0.0:
					_boss_down()
	pbul = pbul.filter(func(b: Dictionary) -> bool: return b.life > 0.0)
	for b in ebul:
		b.pos += b.vel * dt
		b.rot += dt * 14.0
		if (b.pos - pl.pos).length() < 13.0 and not pl.dead:
			b.dead = true
			_hurt_player()
		for p in props:
			if p.solid and absf(b.pos.x - p.pos.x) < p.half.x and absf(b.pos.y - p.pos.y) < p.half.y:
				b.dead = true
				_burst(b.pos, Color("#f2d49b"), 3, "spark")
		if b.pos.y < top - 40 or b.pos.y > bottom or b.pos.x < -30 or b.pos.x > W + 30:
			b.dead = true
	ebul = ebul.filter(func(b: Dictionary) -> bool: return not b.get("dead", false))


func _break_prop(p: Dictionary) -> void:
	score += 50
	_burst(p.pos, Color("#9a6237") if p.kind == "barrel" else Color("#b98a52"), 16, "debris")
	_burst(p.pos, Color(0.8, 0.75, 0.65, 0.6), 6, "smoke")
	play("thud")
	var r := randf()
	var kind := "bag"
	if r < 0.14:
		kind = "heart"
	elif r < 0.30:
		kind = "boots"
	elif r < 0.46:
		kind = "rifle"
	elif r < 0.58:
		kind = "twin"
	elif r < 0.66:
		kind = "badge"
	pickups.append({"kind": kind, "pos": p.pos, "t": 0.0})


func _update_bombs(dt: float) -> void:
	for b in bombs:
		b.t += dt
		if b.t >= b.dur:
			b.dead = true
			_explode(b.to, 70.0)
	bombs = bombs.filter(func(b: Dictionary) -> bool: return not b.get("dead", false))


func _explode(p: Vector2, r: float) -> void:
	play("boom")
	shake = maxf(shake, 0.7)
	_burst(p, Color("#ffb347"), 18, "spark")
	_burst(p, Color(0.35, 0.3, 0.3, 0.7), 10, "smoke")
	_burst(p, Color("#6b4a32"), 10, "debris")
	parts.append({"kind": "ring", "p": p, "v": Vector2.ZERO, "life": 0.4, "max": 0.4, "col": Color("#ffe8a3"), "s": r, "rot": 0.0, "rv": 0.0})
	decals.append({"pos": p, "r": r * 0.6, "seed": randf() * 10.0})
	if (pl.pos - p).length() < r:
		_hurt_player()
	for q in props:
		if q.hp > 0 and (q.pos - p).length() < r + 16.0:
			q.hp = 0
			_break_prop(q)


func _update_pickups(dt: float) -> void:
	for p in pickups:
		p.t += dt
		var dd: float = (p.pos - pl.pos).length()
		if dd < MAGNET and not pl.dead and screen == "play":   # pulled in, faster the closer it gets
			p.pos = (p.pos as Vector2).move_toward(pl.pos, (260.0 + 900.0 * (1.0 - dd / MAGNET)) * dt)
			p.t = minf(p.t, 10.0)
			dd = (p.pos - pl.pos).length()
		if dd < 34.0 and not pl.dead:
			p.dead = true
			var info: Dictionary = PICKS[p.kind]
			var label: String = info.label
			match p.kind:
				"coin":
					cash += p.val
					score += 25
					label = "+$%d" % p.val
				"bag":
					cash += 40
					score += 100
				"ammo":
					var w: String = p.w
					var g: Dictionary = GUNS[w]
					pl.guns[w] = mini(pl.guns.get(w, 0) + int(g.pick), int(g.max))
					label = "%s +%d" % [g.name, g.pick]
				"heart":
					pl.hp = mini(pl.hp + 1, pl.hp_max)
				"boots":
					pl.speed_lv = mini(pl.speed_lv + 1, 3)
				"rifle":
					pl.gun_lv = mini(pl.gun_lv + 1, 3)
				"twin":
					pl.twin = true
				"badge":
					pl.badge = 8.0
			_text(p.pos + Vector2(0, -24), label, info.col)
			_burst(p.pos, info.col, 10, "spark")
			play("pick" if p.kind in ["coin", "bag", "ammo"] else "power")
	var bottom := field_h - dist + 40.0
	pickups = pickups.filter(func(p: Dictionary) -> bool: return not p.get("dead", false) and p.pos.y < bottom and p.t < 14.0)


func _update_weeds(dt: float) -> void:
	weed_t -= dt
	if weed_t <= 0.0:
		weed_t = randf_range(5.0, 11.0)
		var d := 1.0 if randf() < 0.5 else -1.0
		weeds.append({"pos": Vector2(-30.0 if d > 0 else W + 30.0, randf_range(field_h * 0.1, field_h * 0.7) - dist), "v": d * randf_range(110, 190), "rot": 0.0, "t": 0.0})
	for w in weeds:
		w.t += dt
		w.pos.x += w.v * dt
		w.rot += w.v * dt / 14.0
		if w.pos.x < -60 or w.pos.x > W + 60:
			w.dead = true
	weeds = weeds.filter(func(w: Dictionary) -> bool: return not w.get("dead", false))


# ------------------------------------------------------------------ the trading post

func _open_shop() -> void:
	screen = "shop"
	shop_sel = 0
	shop_t = 0.0
	shop_msg = ""
	fingers.clear()
	stick = Vector2.ZERO
	ebul.clear()
	bombs.clear()
	_send_foes_away()
	play("power")


func _close_shop() -> void:
	screen = "play"
	shop_done = true
	if phase == "shop":
		phase = "run"
	pl.pos = Vector2(pl.pos.x, maxf(pl.pos.y, shop.pos.y + shop.half.y + 40.0))
	pl.inv = 1.2
	pl.fire_cd = 0.3
	banner = "GOOD LUCK, MARSHAL"
	banner_t = 1.6


## The rows of the shop: [id, title, description, price (0 = cannot buy), note shown instead of the price].
func _shop_items() -> Array:
	var out := []
	for g in ["magnum", "shotgun", "mg"]:
		var info: Dictionary = GUNS[g]
		if not pl.guns.has(g):
			out.append([g, info.name, "%s. %d rounds." % [info.desc, info.buy], info.price, ""])
		elif pl.guns[g] < info.max:
			out.append([g, info.name + " AMMO", "Fill up to %d rounds (now %d)." % [info.max, pl.guns[g]], info.refill, ""])
		else:
			out.append([g, info.name, "Full of ammo.", 0, "FULL"])
	if pl.horse <= 0:
		out.append(["horse", "HORSE", "Rides faster and takes %d hits for you." % HORSE_HP, HORSE_PRICE, ""])
	elif pl.horse < HORSE_HP:
		out.append(["horse", "MEND HORSE", "Back to %d hits (now %d)." % [HORSE_HP, pl.horse], HORSE_MEND, ""])
	else:
		out.append(["horse", "HORSE", "Fit and ready.", 0, "OWNED"])
	out.append(["leave", "LEAVE", "Back to the street.", 0, ""])
	return out


func _buy(i: int) -> void:
	var items := _shop_items()
	if i < 0 or i >= items.size():
		return
	var it: Array = items[i]
	var id: String = it[0]
	if id == "leave":
		_close_shop()
		return
	var price: int = it[3]
	if price <= 0:
		_shop_say(it[4] if it[4] != "" else "SOLD OUT", false)
		return
	if cash < price:
		_shop_say("NOT ENOUGH MONEY", false)
		return
	cash -= price
	if id == "horse":
		pl.horse = HORSE_HP
		_shop_say("SADDLED UP!", true)
	else:
		var g: Dictionary = GUNS[id]
		var had: bool = pl.guns.has(id)
		pl.guns[id] = int(g.max) if had else int(g.buy)
		pl.gun = id
		_shop_say("%s %s" % [g.name, "REFILLED" if had else "BOUGHT"], true)


func _shop_say(msg: String, ok: bool) -> void:
	shop_msg = msg
	shop_ok = ok
	shop_msg_t = 1.8
	play("power" if ok else "thud", 0.0 if ok else -4.0)


func _update_shop(dt: float) -> void:
	shop_t += dt
	shop_msg_t -= dt
	var n := _shop_items().size()
	if Input.is_action_just_pressed("up"):
		shop_sel = (shop_sel + n - 1) % n
		play("pick", -12.0, 1.4)
	elif Input.is_action_just_pressed("down"):
		shop_sel = (shop_sel + 1) % n
		play("pick", -12.0, 1.4)
	elif shop_t > 0.3 and Input.is_action_just_pressed("ok"):
		_buy(shop_sel)
	elif Input.is_action_just_pressed("pause"):
		_close_shop()


func _shop_row(i: int) -> Rect2:
	return Rect2(54, field_h * 0.08 + 150.0 + i * 88.0, W - 108, 80)


func _shop_tap(p: Vector2) -> void:
	if shop_t < 0.3:
		return
	for i in _shop_items().size():
		if _shop_row(i).has_point(p):
			shop_sel = i
			_buy(i)
			return


# ------------------------------------------------------------------ bosses

func _spawn_boss() -> void:
	var key: String = STAGES[stage].boss
	var b: Dictionary = BOSSES[key]
	var hp: float = b.hp * (1.0 + 0.35 * loop) * D().boss
	boss = {"key": key, "pos": Vector2(W / 2.0, -dist - 120.0), "hp": hp, "max": hp, "t": 0.0, "st": 0.0, "state": "enter",
		"fire": 1.5, "fire2": 4.0, "hit": 0.0, "ang": 0.0, "sweep": 0.0, "down_t": 0.0}
	_send_foes_away()


func _send_foes_away() -> void:
	for e in enemies:
		if e.state != "dying":
			e.state = "leave" if e.kind in ["outlaw", "dynamite", "knife"] else e.state
			e.target = Vector2(-80.0 if e.pos.x < W / 2.0 else W + 80.0, e.pos.y)


func _update_boss(dt: float) -> void:
	if boss.is_empty():
		return
	var b := boss
	var info: Dictionary = BOSSES[b.key]
	var m: Array = STAGES[stage].margin
	var k := 1.0 + loop * 0.2
	b.t += dt
	b.hit = maxf(0.0, b.hit - dt * 6.0)
	var home := field_h * float(info.y) - dist
	if b.state == "enter":
		b.pos.y = move_toward(b.pos.y, home, 120.0 * dt)
		if absf(b.pos.y - home) < 1.0:
			b.state = "fight"
		return
	if b.state == "dead":
		b.down_t += dt
		if fmod(b.down_t, 0.15) < dt and b.down_t < 1.6:
			_explode_fx(b.pos + Vector2(randf_range(-50, 50), randf_range(-40, 40)))
		return
	var to_pl: Vector2 = (pl.pos - b.pos).normalized()
	var span := W / 2.0 - maxf(m[0], m[1]) - 60.0
	b.fire -= dt * D().pace
	b.fire2 -= dt * D().pace
	match b.key:
		"mae":
			b.pos.x = W / 2.0 + sin(b.t * 0.9) * span
			if b.fire <= 0.0:
				b.fire = 1.4 / k
				for i in 5:
					_enemy_shot(b.pos + Vector2(0, 30), to_pl.rotated((i - 2) * 0.2), 270.0 * k, "card")
				play("throw")
			if b.fire2 <= 0.0:
				b.fire2 = 5.5
				for i in 16:
					_enemy_shot(b.pos, Vector2.RIGHT.rotated(TAU * i / 16.0 + b.t), 200.0 * k, "card")
				play("throw")
		"jack":
			b.pos.x = move_toward(b.pos.x, clampf(pl.pos.x, W / 2.0 - span, W / 2.0 + span), 45.0 * dt)
			b.sweep += dt
			var cycle := fmod(b.sweep, 4.0)
			if cycle < 2.4:
				b.ang = PI / 2.0 + sin(cycle * 2.6) * 0.95
				if b.fire <= 0.0:
					b.fire = 0.075 / k
					_enemy_shot(b.pos + Vector2.RIGHT.rotated(b.ang) * 50.0, Vector2.RIGHT.rotated(b.ang), 330.0 * k, "ball")
			else:
				b.ang = lerp_angle(b.ang, to_pl.angle(), dt * 4.0)
			if b.hp < b.max * 0.5 and b.fire2 <= 0.0:
				b.fire2 = 2.2
				for i in 3:
					_throw_bomb(b.pos, pl.pos + Vector2((i - 1) * 90.0, randf_range(-20, 20)))
		"conductor":
			b.pos.x = W / 2.0 + sin(b.t * 1.3) * (span + 30.0)
			if b.fire <= 0.0:
				b.fire = 1.1 / k
				for i in 3:
					_enemy_shot(b.pos + Vector2(0, 30) + to_pl * i * 14.0, to_pl.rotated((i - 1) * 0.08), 340.0 * k, "ball")
			if b.fire2 <= 0.0:
				b.fire2 = 2.6 / k
				for i in 3:
					_throw_bomb(b.pos, pl.pos + Vector2((i - 1) * 100.0, randf_range(-40, 40)))
		"pete":
			# rides his ore cart along the top, lobbing dynamite and scattering rock
			b.pos.x = W / 2.0 + sin(b.t * 0.8) * span
			var angry: bool = b.hp < b.max * 0.5
			if b.fire <= 0.0:
				b.fire = (1.5 if angry else 2.0) / k
				for i in (3 if angry else 2):
					_throw_bomb(b.pos, pl.pos + Vector2((i - 0.5 * (2 if angry else 1)) * 110.0, randf_range(-30, 30)))
			if b.fire2 <= 0.0:
				b.fire2 = 3.2 / k
				for i in 12:
					_enemy_shot(b.pos + Vector2(0, 20), Vector2.RIGHT.rotated(TAU * i / 12.0 + b.t * 0.7), 230.0 * k, "ball")
				play("throw")
		"vulture":
			# circles on horseback, firing quick bursts and a spinning spray
			b.pos.x = W / 2.0 + sin(b.t * 1.1) * (span + 20.0)
			b.pos.y = home + sin(b.t * 2.2) * 50.0
			if b.sweep > 0.0:
				b.sweep -= dt
				b.ang += dt * 5.0
				b.st -= dt
				if b.st <= 0.0:
					b.st = 0.07
					for a in [0.0, PI]:
						_enemy_shot(b.pos, Vector2.RIGHT.rotated(b.ang + a), 240.0 * k, "ball")
			elif b.fire <= 0.0:
				b.fire = 1.3 / k
				for i in 3:
					_enemy_shot(b.pos + to_pl * (30.0 + i * 18.0), to_pl, (360.0 + i * 25.0) * k, "ball")
			if b.fire2 <= 0.0:
				b.fire2 = 5.5
				b.sweep = 1.6
				b.st = 0.0
		"havoc":
			# a big cannon at the gate: cannonballs that burst, fans of musket fire, and a sweep when hurt
			b.pos.x = move_toward(b.pos.x, clampf(pl.pos.x, W / 2.0 - span * 0.6, W / 2.0 + span * 0.6), 35.0 * dt)
			b.ang = lerp_angle(b.ang, to_pl.angle(), dt * 3.0)
			if b.fire <= 0.0:
				b.fire = 2.1 / k
				_throw_bomb(b.pos + Vector2.RIGHT.rotated(b.ang) * 60.0, pl.pos + Vector2(randf_range(-20, 20), randf_range(-20, 20)))
				_explode_fx(b.pos + Vector2.RIGHT.rotated(b.ang) * 70.0)
			if b.fire2 <= 0.0:
				b.fire2 = 2.6 / k
				for i in 7:
					_enemy_shot(b.pos + Vector2(0, 40), to_pl.rotated((i - 3) * 0.16), 300.0 * k, "ball")
				play("eshot")
			if b.hp < b.max * 0.5:
				b.sweep += dt
				if fmod(b.sweep, 5.0) < 1.6:
					b.st -= dt
					if b.st <= 0.0:
						b.st = 0.09 / k
						var a := PI / 2.0 + sin(b.sweep * 3.0) * 1.0
						_enemy_shot(b.pos + Vector2(0, 40), Vector2.RIGHT.rotated(a), 320.0 * k, "ball")
	if (pl.pos - b.pos).length() < info.r + 14.0:
		_hurt_player()


func _explode_fx(p: Vector2) -> void:
	play("boom", -4.0)
	shake = maxf(shake, 0.5)
	_burst(p, Color("#ffb347"), 12, "spark")
	_burst(p, Color(0.35, 0.3, 0.3, 0.7), 6, "smoke")
	parts.append({"kind": "ring", "p": p, "v": Vector2.ZERO, "life": 0.35, "max": 0.35, "col": Color("#ffe8a3"), "s": 50.0, "rot": 0.0, "rv": 0.0})


func _bounty_cash(key: String) -> int:
	return int(BOSSES[key].bounty / 50) * (loop + 1)


func _boss_down() -> void:
	var info: Dictionary = BOSSES[boss.key]
	boss.state = "dead"
	score += info.bounty * (loop + 1)
	var bounty := _bounty_cash(boss.key)
	cash += bounty
	banner = "BOUNTY  $%d" % bounty
	banner_t = 3.5
	phase = "clear"
	phase_t = 4.5
	ebul.clear()
	bombs.clear()
	play("clear")


# ------------------------------------------------------------------ particles

func _burst(p: Vector2, col: Color, n: int, kind: String) -> void:
	for i in n:
		var ang := randf() * TAU
		var sp := randf_range(60, 260)
		var life := randf_range(0.3, 0.7)
		if kind == "smoke":
			sp = randf_range(10, 50)
			life = randf_range(0.8, 1.4)
		elif kind == "debris":
			life = randf_range(0.6, 1.1)
		parts.append({"kind": kind, "p": p, "v": Vector2(cos(ang), sin(ang)) * sp, "life": life, "max": life, "col": col,
			"s": randf_range(2.5, 6.0) if kind != "smoke" else randf_range(10, 20), "rot": randf() * TAU, "rv": randf_range(-12, 12)})


func _dust(p: Vector2) -> void:
	parts.append({"kind": "smoke", "p": p + Vector2(randf_range(-6, 6), 0), "v": Vector2(randf_range(-15, 15), randf_range(5, 20)), "life": 0.5, "max": 0.5,
		"col": Color(0.85, 0.75, 0.6, 0.35), "s": 6.0, "rot": 0.0, "rv": 0.0})


func _hat(p: Vector2, col: Color) -> void:
	parts.append({"kind": "hat", "p": p, "v": Vector2(randf_range(-80, 80), randf_range(-160, -90)), "life": 0.9, "max": 0.9, "col": col, "s": 1.0, "rot": 0.0, "rv": randf_range(-9, 9)})


func _text(p: Vector2, s: String, col: Color) -> void:
	parts.append({"kind": "text", "p": p, "v": Vector2(0, -45), "life": 1.0, "max": 1.0, "col": col, "s": 0.0, "rot": 0.0, "rv": 0.0, "text": s})


func _update_parts(dt: float) -> void:
	for q in parts:
		q.life -= dt
		var v: Vector2 = q.v
		match q.kind:
			"spark", "debris", "dust":
				v *= pow(0.02, dt)
			"smoke":
				v *= pow(0.3, dt)
				q.s += dt * 14.0
			"hat":
				v *= pow(0.25, dt)
		q.v = v
		q.p += v * dt
		q.rot += q.rv * dt
	parts = parts.filter(func(q: Dictionary) -> bool: return q.life > 0.0)


# ------------------------------------------------------------------ drawing the world

func _draw() -> void:
	var sh := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 9.0
	wo = Vector2(0, dist) + sh
	draw_set_transform(wo, 0.0, Vector2.ONE)
	_draw_ground()
	var sd: Vector2 = STAGES[stage].shadow
	for d in decals:
		Art.ellipse(self, d.pos, d.r * 1.2, d.r, Color(0.15, 0.1, 0.08, 0.45))
		Art.ellipse(self, d.pos, d.r * 0.7, d.r * 0.55, Color(0.08, 0.05, 0.05, 0.4))
	_draw_decor(sd)
	var top := -dist - 140.0
	var bottom := field_h - dist + 140.0
	for p in props:
		if p.pos.y < top or p.pos.y > bottom:
			continue
		match p.kind:
			"barrel":
				Art.shadow(self, p.pos, 17, 14, sd)
				Art.barrel(self, p.pos, p.hit)
			"crate":
				draw_rect(Rect2(p.pos - Vector2(17, 17) + sd, Vector2(34, 34)), Art.SHADOW)
				Art.crate(self, p.pos, p.hit)
			"rock":
				Art.shadow(self, p.pos, 28, 20, sd)
				Art.rock(self, p.pos, 26.0, p.seed, p.get("col", Color("#a0705a")))
			"cart":
				draw_rect(Rect2(p.pos - Vector2(24, 32) + sd, Vector2(48, 64)), Art.SHADOW)
				_draw_cart(p.pos, p.hit, p.seed)
			"wagon":
				draw_rect(Rect2(p.pos - Vector2(32, 62) + sd, Vector2(64, 124)), Art.SHADOW)
				Art.wagon(self, p.pos, p.hit)
			"shop":
				_draw_shop_stall(p, sd)
	for p in pickups:
		_draw_pickup(p)
	for w in weeds:
		Art.shadow(self, w.pos + Vector2(0, 12), 14, 5, sd * 0.5)
		Art.tumbleweed(self, w.pos - Vector2(0, absf(sin(w.t * 5.0)) * 10.0), w.rot, 15.0)
	for e in enemies:
		_draw_foe(e, sd)
	if not boss.is_empty():
		_draw_boss(sd)
	if screen != "title" and not pl.dead:
		if not (pl.inv > 0.0 and fmod(t, 0.14) < 0.07):
			var riding: bool = pl.horse > 0
			Art.shadow(self, pl.pos + Vector2(0, 6), 18 if riding else 16, 34 if riding else 10, sd)
			if pl.badge > 0.0:
				draw_circle(pl.pos, 30.0 + sin(t * 10.0) * 3.0, Color(1, 0.9, 0.4, 0.25))
			if riding:
				draw_set_transform(wo + pl.pos + Vector2(0, 6), PI, Vector2.ONE * 1.4)
				Art.horse(self, Vector2.ZERO, horse_t, Color("#a8743e"), 0.0)
				draw_set_transform(wo, 0.0, Vector2.ONE)
			Art.gunslinger(self, pl.pos, Vector2(0, -1), pl.aim, 0.0 if riding else pl.walk, LOOKS.player, 1.4, pl.flash)
	for b in bombs:
		var k: float = b.t / b.dur
		var p: Vector2 = (b.from as Vector2).lerp(b.to, k)
		var hgt := sin(k * PI) * 130.0
		var pulse := 0.5 + 0.5 * sin(t * 18.0)
		draw_arc(b.to, 26.0 + pulse * 6.0, 0, TAU, 28, Color(1, 0.25, 0.2, 0.7), 3.0, true)
		Art.ellipse(self, b.to, 26.0, 26.0, Color(1, 0.2, 0.1, 0.12 + pulse * 0.1))
		Art.shadow(self, p, 6, 3, Vector2.ZERO)
		var bp := p - Vector2(0, hgt)
		draw_set_transform(wo + bp, b.t * 12.0, Vector2.ONE)
		draw_rect(Rect2(-4, -11, 8, 22), Color("#c0392b"))
		draw_rect(Rect2(-4, -4, 8, 3), Color("#e9d6a8"))
		draw_circle(Vector2(0, -13), 3.0 + pulse * 2.0, Color("#ffd166"))
		draw_set_transform(wo, 0.0, Vector2.ONE)
	for b in pbul:
		var d: Vector2 = (b.vel as Vector2).normalized()
		var big: bool = b.get("gun", "") == "magnum"
		var small: bool = b.get("gun", "") == "shotgun"
		var tail := 30.0 if big else (12.0 if small else 22.0)
		draw_line(b.pos - d * tail, b.pos, Color(1, 0.9, 0.5, 0.35), 7.0 if big else 4.0, true)
		draw_line(b.pos - d * (tail * 0.4), b.pos, Color("#fff4c2"), 5.0 if big else (2.5 if small else 3.0), true)
	for b in ebul:
		_draw_ebullet(b)
	_draw_parts()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_ground() -> void:
	var st: Dictionary = STAGES[stage]
	var g: Color = st.ground
	var g2: Color = st.ground2
	var top := -dist - 40.0
	var bottom := field_h - dist + 40.0
	draw_rect(Rect2(-40, top, W + 80, bottom - top), g)
	# patches, pebbles and ruts that stay put as the ground scrolls
	var row := int(floor(top / 70.0))
	while row * 70.0 < bottom:
		for j in 3:
			var hsh := Art.hash1(row * 3.0 + j + stage * 31.0)
			var p := Vector2(hsh * W, row * 70.0 + Art.hash1(row * 7.0 + j) * 70.0)
			Art.ellipse(self, p, 40.0 + 30.0 * hsh, 18.0 + 10.0 * hsh, Color(g2, 0.45))
			draw_circle(p + Vector2(30, 20), 2.5, g2.darkened(0.25))
			draw_circle(p + Vector2(-40, -10), 1.8, g.lightened(0.2))
		row += 1
	var ruts := [W / 2.0 - 70.0, W / 2.0 - 40.0, W / 2.0 + 45.0, W / 2.0 + 75.0]
	for rx in ruts:
		var pts := PackedVector2Array()
		var y := top
		while y < bottom:
			pts.append(Vector2(rx + sin(y * 0.008) * 10.0, y))
			y += 30.0
		draw_polyline(pts, Color(g2.darkened(0.15), 0.5), 4.0, true)
	var m: Array = st.margin
	match st.theme:
		"town":
			for side in 2:
				var x0: float = m[0] - 34.0 if side == 0 else W - m[1]
				draw_rect(Rect2(x0, top, 34, bottom - top), Color("#8a6440"))
				var y := floorf(top / 11.0) * 11.0
				while y < bottom:
					draw_line(Vector2(x0, y), Vector2(x0 + 34, y), Color("#6b4a2e"), 1.5)
					y += 11.0
				draw_line(Vector2(x0 + (34.0 if side == 0 else 0.0), top), Vector2(x0 + (34.0 if side == 0 else 0.0), bottom), Color("#4a3220"), 3.0)
		"canyon":
			for side in 2:
				_draw_wall(side, top, bottom)
		"mine":
			# the cart track up the middle, then grey rock walls
			var ty := floorf(top / 28.0) * 28.0
			while ty < bottom:
				draw_rect(Rect2(W / 2.0 - 30, ty, 60, 9), Color("#5a4632"))
				ty += 28.0
			for rx in [W / 2.0 - 20.0, W / 2.0 + 20.0]:
				draw_line(Vector2(rx, top), Vector2(rx, bottom), Color("#3a3a42"), 4.0)
				draw_line(Vector2(rx - 1, top), Vector2(rx - 1, bottom), Color("#a0a6b0"), 1.2)
			for side in 2:
				_draw_wall(side, top, bottom, [Color("#3a3436"), Color("#4e4648"), Color("#655b58"), Color("#7c706a")])
		"desert":
			pass
		"fort":
			for side in 2:
				var wx: float = m[0] - 16.0 if side == 0 else W - m[1] + 16.0
				var out0: float = 0.0 if side == 0 else wx
				draw_rect(Rect2(out0, top, wx if side == 0 else W - wx, bottom - top), Color("#86704e"))
				draw_rect(Rect2(wx + (6.0 if side == 0 else -30.0), top, 24, bottom - top), Color("#6b4a2e"))
				var ly := floorf(top / 17.0) * 17.0
				while ly < bottom:
					draw_circle(Vector2(wx, ly), 9.5, Color("#4a3220"))
					draw_circle(Vector2(wx - 1, ly - 1), 7.5, Color("#8a6440"))
					draw_circle(Vector2(wx - 1, ly - 1), 3.5, Color("#a87e52"))
					ly += 17.0
		"rail":
			draw_rect(Rect2(0, top, 140, bottom - top), Color("#8a7a6a"))
			var y := floorf(top / 26.0) * 26.0
			while y < bottom:
				draw_rect(Rect2(6, y, 130, 9), Color("#5a3a26"))
				y += 26.0
			for rx in [16.0, 60.0, 82.0, 126.0]:
				draw_line(Vector2(rx, top), Vector2(rx, bottom), Color("#3a3a42"), 5.0)
				draw_line(Vector2(rx - 1, top), Vector2(rx - 1, bottom), Color("#9aa0aa"), 1.5)
			draw_rect(Rect2(W - m[1] + 8, top, m[1], bottom - top), Color("#7a5a3e"))
			var y2 := floorf(top / 14.0) * 14.0
			while y2 < bottom:
				draw_line(Vector2(W - m[1] + 8, y2), Vector2(W, y2), Color("#5a4028"), 1.5)
				y2 += 14.0
			draw_line(Vector2(W - m[1] + 8, top), Vector2(W - m[1] + 8, bottom), Color("#3a2818"), 4.0)


func _wall_x(side: int, y: float) -> float:
	var s := 3.0 + side * 7.0
	return 66.0 + 26.0 * sin(y * 0.004 + s) + 14.0 * sin(y * 0.011 + s * 2.0) + 6.0 * sin(y * 0.03 + s)


func _draw_wall(side: int, top: float, bottom: float, cols: Array = []) -> void:
	if cols.is_empty():
		cols = [Color("#7a3a26"), Color("#9c4f32"), Color("#c06a42"), Color("#d98a5a")]
	var insets := [0.0, 14.0, 28.0, 44.0]
	var shade := PackedVector2Array()
	for layer in 4:
		var pts := PackedVector2Array()
		var y := top
		while y <= bottom + 24.0:
			var x: float = _wall_x(side, y) - insets[layer]
			pts.append(Vector2(x if side == 0 else W - x, y))
			y += 24.0
		if layer == 0:
			for p in pts:
				shade.append(p + Vector2(18.0 if side == 0 else -6.0, 0))
		var edge := -60.0 if side == 0 else W + 60.0
		pts.append(Vector2(edge, bottom + 30.0))
		pts.append(Vector2(edge, top - 30.0))
		if layer == 0:
			var sp := shade.duplicate()
			sp.append(Vector2(edge, bottom + 30.0))
			sp.append(Vector2(edge, top - 30.0))
			draw_colored_polygon(sp, Color(0.25, 0.08, 0.05, 0.25))
		draw_colored_polygon(pts, cols[layer])


func _draw_decor(sd: Vector2) -> void:
	var top := -dist - 340.0
	var bottom := field_h - dist + 340.0
	var m: Array = STAGES[stage].margin
	for d in decor:
		match d.kind:
			"building":
				if d.y1 < top or d.y0 > bottom:
					continue
				var edge: float = m[0] - 34.0 if d.side == 0 else W - m[1] + 34.0
				if d.side == 0:
					draw_rect(Rect2(edge, d.y0 + 6, 16, d.y1 - d.y0 - 4), Color(0.1, 0.05, 0.05, 0.22))
				Art.building(self, d.side, edge, d.y0, d.y1, d.roof, d.sign, d.seed, font, wo)
			"trough":
				if d.pos.y < top or d.pos.y > bottom:
					continue
				draw_rect(Rect2(d.pos - Vector2(8, 26), Vector2(16, 52)), Color("#5a3a22"))
				draw_rect(Rect2(d.pos - Vector2(5, 23), Vector2(10, 46)), Color("#4f86b8"))
			"cactus", "bush":
				if d.pos.y < top or d.pos.y > bottom:
					continue
				Art.shadow(self, d.pos, 12 * d.s, 9 * d.s, sd)
				if d.kind == "cactus":
					Art.cactus(self, d.pos, d.s, d.seed)
				else:
					Art.tumbleweed(self, d.pos, d.seed, 12.0 * d.s)
			"car":
				if d.y1 < top or d.y0 > bottom:
					continue
				draw_rect(Rect2(40 - 30 + sd.x, d.y0 + sd.y, 60, d.y1 - d.y0), Art.SHADOW)
				Art.freight_car(self, 38.0, d.y0, d.y1, d.col)
			"timber":
				if d.y < top or d.y > bottom:
					continue
				for side in 2:
					var wx := _wall_x(side, d.y)
					var x: float = wx + 8.0 if side == 0 else W - wx - 8.0
					draw_rect(Rect2(x - 7, d.y - 7, 14, 14), Color("#4a3220"))
					draw_rect(Rect2(x - 5, d.y - 5, 10, 10), Color("#7a5232"))
					var lx: float = x + (16.0 if side == 0 else -16.0)
					var fl := 0.85 + 0.15 * sin(t * 9.0 + d.seed + side)
					draw_circle(Vector2(lx, d.y + 14), 34.0 * fl, Color(1.0, 0.75, 0.35, 0.12))
					draw_circle(Vector2(lx, d.y + 14), 5.0, Color("#ffd27a"))
			"orepile":
				if d.pos.y < top or d.pos.y > bottom:
					continue
				for k in 5:
					var o := Vector2(Art.hash1(d.seed + k) * 40.0 - 20.0, Art.hash1(d.seed * 2.0 + k) * 24.0 - 12.0)
					Art.rock(self, d.pos + o, 10.0 + 4.0 * Art.hash1(d.seed + k * 3.0), d.seed + k, Color("#6a6470") if k % 2 == 0 else Color("#8a8a9a"))
				draw_circle(d.pos + Vector2(6, -4), 3.0, Color("#e8e8f0"))
			"skull":
				if d.pos.y < top or d.pos.y > bottom:
					continue
				var q: Vector2 = d.pos
				var k: float = d.s
				Art.ellipse(self, q, 9.0 * k, 8.0 * k, Color("#f2ead8"))
				draw_rect(Rect2(q + Vector2(-5, 4) * k, Vector2(10, 7) * k), Color("#f2ead8"))
				for sx in [-1.0, 1.0]:
					draw_circle(q + Vector2(sx * 3.5, -1) * k, 2.2 * k, Color("#3a2a20"))
					draw_polyline(PackedVector2Array([q + Vector2(sx * 8, -4) * k, q + Vector2(sx * 16, -10) * k, q + Vector2(sx * 20, -4) * k]), Color("#f2ead8"), 3.0 * k, true)
			"dune":
				if d.pos.y < top - 60 or d.pos.y > bottom + 60:
					continue
				Art.ellipse(self, d.pos, 46.0 * d.s, 20.0 * d.s, Color("#d6b47a"))
				Art.ellipse(self, d.pos + Vector2(-6, -4), 36.0 * d.s, 13.0 * d.s, Color("#f0d8a4"))
			"tower":
				if d.y < top or d.y - 90 > bottom:
					continue
				var wx: float = m[0] - 16.0 if d.side == 0 else W - m[1] + 16.0
				var c := Vector2(wx, d.y)
				draw_rect(Rect2(c - Vector2(40, 40) + sd * 2.0, Vector2(80, 80)), Art.SHADOW)
				draw_rect(Rect2(c - Vector2(40, 40), Vector2(80, 80)), Color("#5a3a22"))
				draw_rect(Rect2(c - Vector2(34, 34), Vector2(68, 68)), Color("#8a6440"))
				for k in 4:
					draw_line(c + Vector2(-34, -34 + k * 17), c + Vector2(34, -34 + k * 17), Color("#6b4a2e"), 2.0)
				draw_colored_polygon(PackedVector2Array([c + Vector2(-44, -44), c + Vector2(44, -44), c + Vector2(0, -6)]), Color("#7a3a26"))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-44, 44), c + Vector2(44, 44), c + Vector2(0, 6)]), Color("#5a2a1a"))
				draw_line(c + Vector2(0, -40), c + Vector2(0, -78), Color("#3a2416"), 3.0)
				var wave := sin(t * 4.0 + d.y) * 4.0
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -78), c + Vector2(26, -72 + wave), c + Vector2(0, -64)]), Color("#2a2a26"))
			"tent":
				if d.pos.y < top or d.pos.y > bottom:
					continue
				var q: Vector2 = d.pos
				draw_rect(Rect2(q - Vector2(30, 24) + sd, Vector2(60, 48)), Art.SHADOW)
				draw_colored_polygon(PackedVector2Array([q + Vector2(-30, -24), q + Vector2(0, -24), q + Vector2(0, 24), q + Vector2(-30, 24)]), (d.col as Color).darkened(0.15))
				draw_colored_polygon(PackedVector2Array([q + Vector2(0, -24), q + Vector2(30, -24), q + Vector2(30, 24), q + Vector2(0, 24)]), d.col)
				draw_line(q + Vector2(0, -26), q + Vector2(0, 26), Color("#6b5a44"), 3.0)
			"pole":
				if d.pos.y < top or d.pos.y > bottom:
					continue
				draw_line(d.pos + sd * 3.0, d.pos + sd * 3.0 + Vector2(40, 10), Color(0, 0, 0, 0.15), 3.0)
				draw_circle(d.pos, 6.0, Color("#4a3220"))
				draw_line(d.pos - Vector2(18, 0), d.pos + Vector2(18, 0), Color("#4a3220"), 4.0)
				for wx in [-14.0, 14.0]:
					draw_line(d.pos + Vector2(wx, 0), d.pos + Vector2(wx, -300), Color(0.15, 0.12, 0.12, 0.55), 1.0, true)


func _draw_shop_stall(p: Dictionary, sd: Vector2) -> void:
	var c: Vector2 = p.pos
	draw_rect(Rect2(c + Vector2(-100, -96) + sd, Vector2(200, 130)), Art.SHADOW)
	# back wall with shelves of guns
	draw_rect(Rect2(c + Vector2(-96, -92), Vector2(192, 70)), Color("#6b4a2e"))
	draw_rect(Rect2(c + Vector2(-90, -86), Vector2(180, 58)), Color("#8a6440"))
	for row in 2:
		var y := c.y - 74.0 + row * 26.0
		draw_line(Vector2(c.x - 88, y + 12), Vector2(c.x + 88, y + 12), Color("#4a3220"), 3.0)
		for k in 5:
			var gx := c.x - 70.0 + k * 35.0
			draw_line(Vector2(gx - 12, y + 6), Vector2(gx + 12, y + 2), Color("#2b2b33"), 4.0, true)
			draw_line(Vector2(gx - 12, y + 6), Vector2(gx - 4, y + 9), Color("#6b4222"), 5.0, true)
	# the shopkeeper behind the counter
	Art.gunslinger(self, c + Vector2(28, -16), Vector2(0, 1), Vector2(0, 1), 0.0,
		{"hat": Color("#e9d6a8"), "shirt": Color("#f4efe6"), "pants": Color("#3a3226"), "bandana": Color(0, 0, 0, 0), "hair": Color("#8a8a8a")}, 1.25)
	# striped awning
	for k in 8:
		draw_rect(Rect2(c + Vector2(-100 + k * 25, -108), Vector2(25, 26)), Color("#b7322c") if k % 2 == 0 else Color("#f4efe6"))
	for k in 8:
		draw_circle(c + Vector2(-87.5 + k * 25, -82), 12.5, Color("#b7322c") if k % 2 == 0 else Color("#f4efe6"))
	_label("TRADING POST", c + Vector2(0, -114), 22, Color("#ffe8b0"), HORIZONTAL_ALIGNMENT_CENTER, 6, false, self)
	# the counter
	draw_rect(Rect2(c - p.half - Vector2(0, 4), p.half * 2.0 + Vector2(0, 8)), Color("#4a3220"))
	draw_rect(Rect2(c - p.half, p.half * 2.0), Color("#9a6a3e"))
	draw_rect(Rect2(c - p.half, Vector2(p.half.x * 2.0, 10)), Color("#b98a52"))
	for k in 6:
		var x: float = c.x - p.half.x + 16.0 + k * 30.0
		draw_line(Vector2(x, c.y - p.half.y + 12), Vector2(x, c.y + p.half.y), Color("#7a5232"), 2.0)
	draw_circle(c + Vector2(-50, -p.half.y + 4), 8.0, Color("#ffd166"))
	_label("$", c + Vector2(-50, -p.half.y + 10), 16, Color("#8a5a00"), HORIZONTAL_ALIGNMENT_CENTER, 0, false, self)
	if not shop_done and screen != "title":
		var b := absf(sin(t * 4.0)) * 10.0
		var a := c + Vector2(0, p.half.y + 26 + b)
		draw_colored_polygon(PackedVector2Array([a, a + Vector2(-14, 18), a + Vector2(14, 18)]), Color("#ffd166"))
		_label("SHOP HERE", a + Vector2(0, 46), 20, Color("#ffe8b0"), HORIZONTAL_ALIGNMENT_CENTER, 5, false, self)


func _draw_cart(p: Vector2, white: float, seed: float) -> void:
	var iron := Color("#4a4a52").lerp(Color.WHITE, white)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			draw_rect(Rect2(p + Vector2(sx * 25 - 4, sy * 18 - 7), Vector2(8, 14)), Color("#2a2a30"))
	draw_rect(Rect2(p - Vector2(22, 30), Vector2(44, 60)), iron.darkened(0.3))
	draw_rect(Rect2(p - Vector2(18, 26), Vector2(36, 52)), iron)
	for k in 6:
		var o := Vector2(Art.hash1(seed + k) * 24.0 - 12.0, Art.hash1(seed * 3.0 + k) * 36.0 - 18.0)
		draw_circle(p + o, 7.0, Color("#6a6470"))
		draw_circle(p + o - Vector2(2, 2), 4.0, Color("#9a96a6") if k % 3 else Color("#d8d8e8"))


func _draw_foe(e: Dictionary, sd: Vector2) -> void:
	var white: float = e.hit
	var p: Vector2 = e.pos
	if e.state == "dying":
		var k: float = e.st / 0.6
		draw_set_transform(wo + p, (1.0 - k) * 1.4, Vector2.ONE * (0.8 + 0.2 * k))
		Art.gunslinger(self, Vector2.ZERO, Vector2(0, 1), Vector2(0.6, 0.8), 0.0, LOOKS[e.kind], 1.15, 0.0, 0.6 * (1.0 - k))
		draw_set_transform(wo, 0.0, Vector2.ONE)
		return
	match e.kind:
		"rider":
			Art.shadow(self, p + Vector2(0, 6), 18, 34, sd)
			Art.horse(self, p, e.t, Color("#7a4a2e"), white)
			Art.gunslinger(self, p + Vector2(0, -2), Vector2(0, 1), e.aim, 0.0, LOOKS.rider, 1.05, 0.0, white)
		"rifleman":
			var hidden: bool = e.state == "down"
			var cover := p + Vector2(0, 16)
			if hidden:
				Art.shadow(self, cover, 18, 8, sd)
				draw_circle(p + Vector2(0, 4), 12.0, LOOKS.rifleman.hat.darkened(0.2))
				draw_circle(p + Vector2(-1, 3), 9.0, LOOKS.rifleman.hat)
			else:
				Art.shadow(self, p + Vector2(0, 6), 15, 10, sd)
				Art.gunslinger(self, p, Vector2(0, 1), e.aim, 0.0, LOOKS.rifleman, 1.15, 0.12 if e.st > 0.9 and e.st < 1.0 else 0.0, white)
			draw_rect(Rect2(cover - Vector2(22, 7), Vector2(44, 14)), Color("#6b4a2e"))
			draw_rect(Rect2(cover - Vector2(20, 5), Vector2(40, 6)), Color("#8a6440"))
		_:
			Art.shadow(self, p + Vector2(0, 6), 15, 10, sd)
			var aim: Vector2 = e.aim
			var walking: bool = e.state != "aim"
			var flash := 0.06 if e.state == "aim" and e.st < 0.08 else 0.0
			if e.kind == "knife":
				aim = Vector2(aim.x * 0.4, 1).normalized()
			Art.gunslinger(self, p, Vector2(0, 1), aim, e.walk if walking else 0.0, LOOKS[e.kind], 1.3, flash, white)
			if e.kind == "dynamite" and e.state == "aim":
				draw_rect(Rect2(p + Vector2(14, -6), Vector2(6, 14)), Color("#c0392b"))
				draw_circle(p + Vector2(17, -8), 2.5 + sin(t * 20.0), Color("#ffd166"))


func _draw_boss(sd: Vector2) -> void:
	var b := boss
	var p: Vector2 = b.pos
	var white: float = b.hit * 0.8
	var fade := 1.0
	if b.state == "dead":
		fade = clampf(1.0 - b.down_t / 1.6, 0.0, 1.0)
		if fade <= 0.0:
			return
		p += Vector2(randf_range(-3, 3), randf_range(-3, 3))
	match b.key:
		"mae":
			Art.shadow(self, p + Vector2(0, 10), 40, 26, sd)
			Art.ellipse(self, p + Vector2(0, 6), 34, 26, Color("#5a2a6a").lerp(Color.WHITE, white))
			Art.ellipse(self, p + Vector2(-2, 4), 30, 22, Color("#7a3a8e").lerp(Color.WHITE, white))
			for i in 5:
				var a := PI / 2 + (i - 2) * 0.3
				draw_set_transform(wo + p + Vector2(cos(a), sin(a)) * 30.0, a, Vector2.ONE)
				draw_rect(Rect2(-6, -9, 12, 18), Color.WHITE)
				draw_rect(Rect2(-6, -9, 12, 18), Color("#b7322c"), false, 1.5)
			draw_set_transform(wo, 0.0, Vector2.ONE)
			Art.gunslinger(self, p, Vector2(0, 1), (pl.pos - p).normalized(), 0.0,
				{"hat": Color("#2a1a30"), "shirt": Color("#9a3a6a"), "pants": Color("#3a1a3a"), "bandana": Color(0, 0, 0, 0), "hair": Color("#c96"), }, 1.8, 0.0, white)
			var plume := PackedVector2Array()
			for i in 8:
				plume.append(p + Vector2(-14 - i * 4.0, -20 - sin(i * 0.5 + t * 3.0) * 5.0 - i * 1.5))
			draw_polyline(plume, Color("#e85a9a"), 6.0, true)
			# the card table in front of her
			Art.ellipse(self, p + Vector2(0, 58), 70, 22, Color("#5a3a22"))
			Art.ellipse(self, p + Vector2(0, 56), 64, 18, Color("#2f7a4a"))
			for i in 3:
				draw_rect(Rect2(p + Vector2(-30 + i * 22, 50), Vector2(10, 14)), Color("#f4efe6"))
		"jack":
			Art.shadow(self, p + Vector2(0, 14), 60, 40, sd)
			for k in [-1.0, 1.0]:
				Art.ellipse(self, p + Vector2(k * 56, 10), 10, 30, Color("#3a2618"))
				Art.ellipse(self, p + Vector2(k * 56, 10), 6, 26, Color("#6b4a2e"))
			draw_rect(Rect2(p - Vector2(48, 34), Vector2(96, 80)), Color("#5a3a22").lerp(Color.WHITE, white))
			draw_rect(Rect2(p - Vector2(44, 30), Vector2(88, 72)), Color("#7a5232").lerp(Color.WHITE, white))
			Art.gunslinger(self, p + Vector2(0, -12), Vector2(0, 1), Vector2.RIGHT.rotated(b.ang), 0.0,
				{"hat": Color("#3a3a40"), "shirt": Color("#8a9098"), "pants": Color("#3a3a40"), "bandana": Color("#2a2a30"), "hair": Color("#222")}, 1.9, 0.0, white)
			var gun := p + Vector2(0, 20)
			var dir := Vector2.RIGHT.rotated(b.ang)
			draw_line(gun, gun + dir * 54.0, Color("#2b2b33"), 16.0, true)
			for i in 6:
				var a: float = TAU * i / 6.0 + b.t * 20.0
				draw_line(gun + dir * 20.0 + dir.orthogonal() * cos(a) * 5.0, gun + dir * 58.0 + dir.orthogonal() * cos(a) * 5.0, Color("#5a5a66"), 2.5, true)
			draw_circle(gun, 12.0, Color("#3a3a44"))
			for i in 6:
				draw_circle(p + Vector2(-38 + i * 15, -26), 2.0, Color("#c8ccd4"))
		"conductor":
			for ry in [-18.0, 18.0]:
				draw_line(Vector2(-20, p.y + ry), Vector2(W + 20, p.y + ry), Color("#3a3a42"), 5.0)
			Art.shadow(self, p + Vector2(0, 10), 54, 30, sd)
			draw_rect(Rect2(p - Vector2(50, 28), Vector2(100, 56)), Color("#4a3a2a"))
			draw_rect(Rect2(p - Vector2(46, 24), Vector2(92, 48)), Color("#6b5236").lerp(Color.WHITE, white))
			var lever := sin(b.t * 6.0) * 22.0
			draw_line(p + Vector2(-34, lever), p + Vector2(34, -lever), Color("#2a2a30"), 6.0, true)
			Art.gunslinger(self, p, Vector2(0, 1), (pl.pos - p).normalized(), 0.0,
				{"hat": Color("#1e2a4a"), "shirt": Color("#2a3a6a"), "pants": Color("#1e2a4a"), "bandana": Color(0, 0, 0, 0), "hair": Color("#ddd")}, 1.8, 0.0, white)
			for side in [-1.0, 1.0]:
				draw_polyline(PackedVector2Array([p + Vector2(0, 10), p + Vector2(side * 9, 8), p + Vector2(side * 15, 12)]), Color("#e8e8e8"), 4.0, true)
		"pete":
			for ry in [-18.0, 18.0]:
				draw_line(Vector2(-20, p.y + 34 + ry * 0.5), Vector2(W + 20, p.y + 34 + ry * 0.5), Color("#3a3a42"), 4.0)
			Art.shadow(self, p + Vector2(0, 14), 52, 34, sd)
			_draw_cart(p + Vector2(0, 30), white, 3.0)
			Art.gunslinger(self, p, Vector2(0, 1), (pl.pos - p).normalized(), 0.0, BOSS_LOOK.pete, 1.8, 0.0, white)
			draw_circle(p + Vector2(0, -10), 4.0, Color("#fff2a0"))
			draw_circle(p + Vector2(0, -10), 40.0, Color(1, 0.85, 0.4, 0.12))
			for i in 3:   # a bundle of dynamite in his hand
				draw_rect(Rect2(p + Vector2(28 + i * 6, -4), Vector2(5, 16)), Color("#c0392b"))
			draw_circle(p + Vector2(34, -8), 3.0 + sin(t * 20.0), Color("#ffd166"))
		"vulture":
			Art.shadow(self, p + Vector2(0, 6), 20, 36, sd)
			Art.horse(self, p, b.t * 1.5, Color("#2a2228"), white)
			Art.gunslinger(self, p + Vector2(0, -2), Vector2(0, 1), (pl.pos - p).normalized(), 0.0, BOSS_LOOK.vulture, 1.5, 0.0, white)
			for i in 5:   # the poncho fringe flaps like wings
				var a := PI + i * PI / 4.0
				var flap := sin(t * 8.0 + i) * 4.0
				draw_line(p + Vector2(cos(a), sin(a)) * 16.0, p + Vector2(cos(a), sin(a)) * (30.0 + flap), Color("#5a2216"), 4.0, true)
		"havoc":
			Art.shadow(self, p + Vector2(0, 16), 64, 40, sd)
			draw_rect(Rect2(p - Vector2(70, 50), Vector2(140, 26)), Color("#6b4a2e"))
			for i in 7:
				draw_circle(p + Vector2(-60 + i * 20, -50), 9.0, Color("#8a6440"))
			Art.gunslinger(self, p + Vector2(0, -26), Vector2(0, 1), (pl.pos - p).normalized(), 0.0, BOSS_LOOK.havoc, 1.9, 0.0, white)
			var dir := Vector2.RIGHT.rotated(b.ang)
			var gun := p + Vector2(0, 20)
			for k in [-1.0, 1.0]:
				Art.ellipse(self, gun + dir.orthogonal() * k * 34.0, 10, 22, Color("#3a2618"), dir.angle())
			draw_line(gun - dir * 20.0, gun + dir * 70.0, Color("#1e1e24").lerp(Color.WHITE, white), 26.0, true)
			draw_line(gun - dir * 18.0, gun + dir * 68.0, Color("#3a3a44").lerp(Color.WHITE, white), 18.0, true)
			draw_circle(gun + dir * 70.0, 10.0, Color("#111"))
			draw_circle(gun - dir * 22.0, 12.0, Color("#2a2a30"))
	if fade < 1.0:
		draw_circle(p, 80.0, Color(1, 0.8, 0.4, (1.0 - fade) * 0.3))


func _draw_ebullet(b: Dictionary) -> void:
	match b.kind:
		"ball":
			draw_circle(b.pos, 9.0, Color(1, 0.4, 0.2, 0.3))
			draw_circle(b.pos, 5.0, Color("#ff8a3d"))
			draw_circle(b.pos, 2.5, Color("#fff2c2"))
		"knife":
			var d: Vector2 = (b.vel as Vector2).normalized()
			draw_line(b.pos - d * 10.0, b.pos + d * 8.0, Color("#dfe6ee"), 3.0, true)
			draw_line(b.pos - d * 14.0, b.pos - d * 9.0, Color("#5a3a22"), 4.0, true)
		"card":
			draw_set_transform(wo + b.pos, b.rot, Vector2.ONE)
			draw_rect(Rect2(-6, -8, 12, 16), Color(1, 1, 1))
			draw_rect(Rect2(-6, -8, 12, 16), Color("#b7322c"), false, 1.5)
			draw_set_transform(wo, 0.0, Vector2.ONE)


func _draw_pickup(p: Dictionary) -> void:
	var pos: Vector2 = p.pos + Vector2(0, sin(p.t * 4.0) * 3.0)
	var info: Dictionary = PICKS[p.kind]
	draw_circle(pos, 22.0 + sin(p.t * 6.0) * 2.0, Color(info.col, 0.22))
	match p.kind:
		"coin":
			draw_circle(pos, 11.0, Color("#b8860b"))
			draw_circle(pos, 9.0, Color("#ffd166"))
			_label("$", pos + Vector2(0, 6), 16, Color("#8a5a00"), HORIZONTAL_ALIGNMENT_CENTER, 0, false)
		"bag":
			Art.ellipse(self, pos + Vector2(0, 3), 13, 11, Color("#8a6a3e"))
			Art.ellipse(self, pos + Vector2(-1, 2), 11, 9, Color("#b8935a"))
			draw_rect(Rect2(pos + Vector2(-5, -12), Vector2(10, 6)), Color("#8a6a3e"))
			draw_line(pos + Vector2(-6, -7), pos + Vector2(6, -7), Color("#5a3a22"), 2.0)
			_label("$", pos + Vector2(0, 9), 15, Color("#5a3a00"), HORIZONTAL_ALIGNMENT_CENTER, 0, false, self)
		"ammo":
			draw_rect(Rect2(pos - Vector2(13, 9), Vector2(26, 18)), Color("#4f5a3a"))
			draw_rect(Rect2(pos - Vector2(11, 7), Vector2(22, 14)), Color("#6f7a4a"))
			for k in 3:
				draw_rect(Rect2(pos + Vector2(-8 + k * 6, -14), Vector2(4, 8)), Color("#e0b04a"))
			_label(GUNS[p.w].name.left(1), pos + Vector2(0, 6), 14, Color("#fff4c2"), HORIZONTAL_ALIGNMENT_CENTER, 0, false, self)
		"heart":
			draw_circle(pos + Vector2(-5, -3), 7.0, Color("#e63946"))
			draw_circle(pos + Vector2(5, -3), 7.0, Color("#e63946"))
			draw_colored_polygon(PackedVector2Array([pos + Vector2(-11.5, 0), pos + Vector2(11.5, 0), pos + Vector2(0, 13)]), Color("#e63946"))
		"boots":
			draw_rect(Rect2(pos + Vector2(-6, -12), Vector2(10, 16)), Color("#8a5a2e"))
			draw_rect(Rect2(pos + Vector2(-6, 2), Vector2(18, 7)), Color("#6b4222"))
		"rifle":
			draw_line(pos + Vector2(-14, 8), pos + Vector2(14, -8), Color("#3a3a44"), 4.0, true)
			draw_line(pos + Vector2(-14, 8), pos + Vector2(-4, 2), Color("#8a5a2e"), 6.0, true)
		"twin":
			for k in [-5.0, 5.0]:
				draw_line(pos + Vector2(k, 10), pos + Vector2(k, -10), Color("#fff4c2"), 4.0, true)
		"badge":
			var pts := PackedVector2Array()
			for i in 10:
				var a := -PI / 2 + TAU * i / 10.0
				pts.append(pos + Vector2(cos(a), sin(a)) * (13.0 if i % 2 == 0 else 6.0))
			draw_colored_polygon(pts, Color("#ffd166"))
			draw_circle(pos, 3.0, Color("#b8860b"))


func _draw_parts() -> void:
	for q in parts:
		var k: float = q.life / q.max
		var col: Color = q.col
		match q.kind:
			"spark":
				draw_circle(q.p, q.s * k, Color(col, k))
			"dust":
				draw_circle(q.p, q.s * k, Color(col, k * 0.8))
			"debris":
				draw_set_transform(wo + q.p, q.rot, Vector2.ONE)
				draw_rect(Rect2(-q.s, -q.s * 0.4, q.s * 2.0, q.s * 0.8), Color(col, minf(1.0, k * 2.0)))
				draw_set_transform(wo, 0.0, Vector2.ONE)
			"smoke":
				draw_circle(q.p, q.s, Color(col, col.a * k))
			"ring":
				draw_arc(q.p, q.s * (1.2 - k), 0, TAU, 32, Color(col, k), 6.0 * k + 1.0, true)
			"hat":
				var lift := sin((1.0 - k) * PI) * 1.5 + 1.0
				draw_set_transform(wo + q.p, q.rot, Vector2.ONE * lift)
				Art.ellipse(self, Vector2.ZERO, 15, 12, col.darkened(0.3))
				Art.ellipse(self, Vector2(-1, -1), 13, 10, col)
				Art.ellipse(self, Vector2(-1, -1), 7, 5.5, col.lightened(0.15))
				draw_set_transform(wo, 0.0, Vector2.ONE)
			"text":
				_label(q.text, q.p, 24, Color(col, minf(1.0, k * 2.5)), HORIZONTAL_ALIGNMENT_CENTER, 0, false, self)


# ------------------------------------------------------------------ drawing the HUD

func _label(s: String, p: Vector2, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, outline := 0, on_hud := true, c: CanvasItem = null) -> void:
	var ci: CanvasItem = c if c != null else (hud if on_hud else self)
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var x := p.x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		x -= w / 2.0
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		x -= w
	var o := outline if outline > 0 else maxi(4, size / 5)
	ci.draw_string_outline(font, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, o, Color(Art.INK, col.a * 0.85))
	ci.draw_string(font, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _draw_hud() -> void:
	var c := hud
	# warm light from the top and a soft vignette
	var glow := Color(1.0, 0.75, 0.4, STAGES[stage].get("glow", 0.10 + 0.12 * stage))
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, field_h * 0.4), Vector2(0, field_h * 0.4)]),
		PackedColorArray([glow, glow, Color(glow, 0), Color(glow, 0)]))
	var v0 := Color(0.12, 0.05, 0.05, 0.35)
	var v1 := Color(0.12, 0.05, 0.05, 0.0)
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(70, 0), Vector2(70, field_h), Vector2(0, field_h)]), PackedColorArray([v0, v1, v1, v0]))
	c.draw_polygon(PackedVector2Array([Vector2(W - 70, 0), Vector2(W, 0), Vector2(W, field_h), Vector2(W - 70, field_h)]), PackedColorArray([v1, v0, v0, v1]))
	if touch:
		_draw_panel()
	match screen:
		"title":
			_draw_title()
			return
		"pause":
			_draw_bar()
			_card("PAUSED", "TAP OR PRESS P TO CONTINUE")
			return
		"shop":
			_draw_bar()
			_draw_shop()
			return
	_draw_bar()
	if phase == "poster" and screen == "play":
		_draw_poster()
	if banner_t > 0.0 and screen == "play":
		_label(banner, Vector2(W / 2.0, field_h * 0.4), 46, Color("#ffe8b0"), HORIZONTAL_ALIGNMENT_CENTER, 12)
	if screen == "over":
		c.draw_rect(Rect2(0, 0, W, field_h), Color(0.1, 0.02, 0.02, minf(0.55, over_t)))
		_label("YOU'VE BEEN", Vector2(W / 2.0, field_h * 0.38), 40, Color("#ffe8b0"), HORIZONTAL_ALIGNMENT_CENTER)
		_label("GUNNED DOWN", Vector2(W / 2.0, field_h * 0.38 + 70), 64, Color("#ff7b6b"), HORIZONTAL_ALIGNMENT_CENTER, 14)
		_label("SCORE  %d   (%s)" % [score, D().name], Vector2(W / 2.0, field_h * 0.38 + 140), 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		if new_best and fmod(t, 0.6) < 0.4:
			_label("NEW BEST!", Vector2(W / 2.0, field_h * 0.38 + 190), 34, Color("#ffd166"), HORIZONTAL_ALIGNMENT_CENTER)
		if over_t > 1.2:
			_label("TAP TO CONTINUE" if touch else "PRESS SPACE", Vector2(W / 2.0, field_h * 0.38 + 250), 28, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
	elif screen == "win":
		c.draw_rect(Rect2(0, 0, W, field_h), Color(0.25, 0.08, 0.02, minf(0.55, over_t)))
		_label("THE FRONTIER", Vector2(W / 2.0, field_h * 0.34), 48, Color("#ffe8b0"), HORIZONTAL_ALIGNMENT_CENTER, 12)
		_label("IS SAFE AGAIN", Vector2(W / 2.0, field_h * 0.34 + 64), 48, Color("#ffd166"), HORIZONTAL_ALIGNMENT_CENTER, 12)
		_label("SCORE  %d   (%s)" % [score, D().name], Vector2(W / 2.0, field_h * 0.34 + 140), 34, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
		if over_t > 2.0:
			_label("TAP TO RIDE AGAIN (HARDER)" if touch else "PRESS SPACE TO RIDE AGAIN (HARDER)", Vector2(W / 2.0, field_h * 0.34 + 210), 24, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_bar() -> void:
	var c := hud
	c.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, 110), Vector2(0, 110)]),
		PackedColorArray([Color(0.08, 0.04, 0.03, 0.6), Color(0.08, 0.04, 0.03, 0.6), Color(0.08, 0.04, 0.03, 0), Color(0.08, 0.04, 0.03, 0)]))
	_label("$%d" % cash, Vector2(22, 44), 32, Color("#ffd166"))
	_label("SCORE %d   BEST %d" % [score, maxi(best, score)], Vector2(22, 72), 18, Color(1, 1, 1, 0.75))
	var g: Dictionary = GUNS[pl.gun]
	_label("%s  %s" % [g.name, "INF" if pl.gun == "pistol" else str(pl.guns[pl.gun])], Vector2(22, 104), 20, Color("#c8e66a") if pl.gun != "pistol" else Color(1, 1, 1, 0.85))
	if pl.horse > 0:
		for i in pl.horse:
			var hp := Vector2(W - 40.0 - i * 26.0, 100)
			c.draw_arc(hp, 8.0, PI * 0.15, PI * 1.85, 12, Color("#c8ccd4"), 4.0, true)
		_label("HORSE", Vector2(W - 40.0 - pl.horse * 26.0, 106), 16, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_RIGHT)
	var hx := W - (110.0 if touch else 40.0)
	for i in maxi(pl.hp, 0):
		var p := Vector2(hx - i * 30.0, 32)
		c.draw_circle(p + Vector2(-5, -3), 7.0, Color("#e63946"))
		c.draw_circle(p + Vector2(5, -3), 7.0, Color("#e63946"))
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-11.5, 0), p + Vector2(11.5, 0), p + Vector2(0, 13)]), Color("#e63946"))
		c.draw_circle(p + Vector2(-6, -5), 2.0, Color(1, 1, 1, 0.6))
	_label("BOOTS %s   RIFLE %s%s" % ["*".repeat(pl.speed_lv) if pl.speed_lv > 0 else "-", "*".repeat(pl.gun_lv) if pl.gun_lv > 0 else "-", "   TWIN" if pl.twin else ""],
		Vector2(W - 30, 72), 16, Color(1, 1, 1, 0.8), HORIZONTAL_ALIGNMENT_RIGHT)
	if touch:
		c.draw_circle(Vector2(W - 44, 32), 22.0, Color(1, 1, 1, 0.15))
		c.draw_rect(Rect2(W - 51, 23, 5, 18), Color(1, 1, 1, 0.85))
		c.draw_rect(Rect2(W - 42, 23, 5, 18), Color(1, 1, 1, 0.85))
	if phase in ["run", "shop"]:
		var k := clampf(dist / STAGE_LEN, 0, 1)
		c.draw_rect(Rect2(W / 2.0 - 100, 96, 200, 6), Color(0, 0, 0, 0.35))
		c.draw_rect(Rect2(W / 2.0 - 100, 96, 200 * k, 6), Color("#ffd166"))
		_label(STAGES[stage].name, Vector2(W / 2.0, 86), 18, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER)
	elif not boss.is_empty() and boss.state != "dead":
		var info: Dictionary = BOSSES[boss.key]
		_label(info.name, Vector2(W / 2.0, 86), 20, Color("#ffb4a8"), HORIZONTAL_ALIGNMENT_CENTER)
		c.draw_rect(Rect2(W / 2.0 - 150, 96, 300, 10), Color(0, 0, 0, 0.45))
		c.draw_rect(Rect2(W / 2.0 - 150, 96, 300 * maxf(0.0, boss.hp / boss.max), 10), Color("#e63946"))
	if pl.badge > 0.0:
		_label("STAR BADGE  %d" % ceili(pl.badge), Vector2(W / 2.0, 140), 22, Color("#ffd166"), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_poster() -> void:
	var c := hud
	var info: Dictionary = BOSSES[STAGES[stage].boss]
	var k := 1.0
	if phase == "poster":
		k = clampf((3.0 - phase_t) * 3.0, 0.0, 1.0)
	var r := Rect2(W / 2.0 - 190, field_h * 0.22, 380, 470)
	r.position.y -= (1.0 - k) * 600.0
	c.draw_set_transform(Vector2.ZERO, -0.03, Vector2.ONE)
	Art.wanted(c, r, font)
	_label("WANTED", Vector2(W / 2.0, r.position.y + 78), 64, Color("#3a2416"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	c.draw_rect(Rect2(r.position + Vector2(70, 100), Vector2(240, 190)), Color("#cdb47a"))
	Art.gunslinger(c, r.position + Vector2(190, 200), Vector2(0, 1), Vector2(0.4, 0.9).normalized(), 0.0, BOSS_LOOK[STAGES[stage].boss], 3.2)
	_label(info.name, Vector2(W / 2.0, r.position.y + 340), 34, Color("#3a2416"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	_label("DEAD OR ALIVE", Vector2(W / 2.0, r.position.y + 380), 22, Color("#6b3a22"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	_label("$%d REWARD" % _bounty_cash(STAGES[stage].boss), Vector2(W / 2.0, r.position.y + 432), 40, Color("#8a2a1a"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_title() -> void:
	var c := hud
	c.draw_rect(Rect2(0, 0, W, field_h), Color(0.15, 0.05, 0.02, 0.35))
	var y := field_h * 0.24
	_label("SUNDOWN", Vector2(W / 2.0, y + 4), 110, Color(0.2, 0.05, 0.0, 0.5), HORIZONTAL_ALIGNMENT_CENTER, 22)
	_label("SUNDOWN", Vector2(W / 2.0, y), 110, Color("#ffb347"), HORIZONTAL_ALIGNMENT_CENTER, 18)
	_label("SHOWDOWN", Vector2(W / 2.0, y + 110), 92, Color("#ffe8b0"), HORIZONTAL_ALIGNMENT_CENTER, 18)
	_label("Clean up the frontier, one outlaw at a time.", Vector2(W / 2.0, y + 170), 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	Art.gunslinger(c, Vector2(W / 2.0, y + 285), Vector2(0, 1), Vector2(0.5, 0.86), sin(t), LOOKS.player, 3.0, 0.08 if fmod(t, 2.0) < 0.06 else 0.0)
	if fmod(t, 1.0) < 0.7:
		_label("TAP TO RIDE" if touch else "PRESS SPACE TO RIDE", Vector2(W / 2.0, y + 430), 40, Color("#ffd166"), HORIZONTAL_ALIGNMENT_CENTER, 10)
	for i in DIFFS.size():
		var r := _diff_rect(i)
		var on: bool = DIFFS[i] == diff
		c.draw_rect(r.grow(3), Color("#3a2416"))
		c.draw_rect(r, Color("#ffd166") if on else Color("#5a3a22"))
		_label(DIFF[DIFFS[i]].name, Vector2(r.get_center().x, r.position.y + 38), 24, Color("#3a2416") if on else Color("#e9d6a8"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	if best > 0:
		_label("BEST (%s)  %d" % [D().name, best], Vector2(W / 2.0, y + 575), 26, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER)
	var lines := ["Joystick: walk.  Three buttons: shoot up-left, up, up-right.", "Gun button: switch weapon.  Tap a difficulty to pick it."] if touch else \
		["Arrows / WASD: walk", "Z / X / C (or J / K / L): shoot up-left, up, up-right", "Q / Tab or 1-4: switch weapon.  Spend your $ at the trading post.", "Left / Right here: difficulty.   P: pause   M: mute   F11: fullscreen"]
	for i in lines.size():
		_label(lines[i], Vector2(W / 2.0, field_h - (70.0 if touch else 150.0) + i * 30 - (lines.size() - 2) * 30), 20, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_CENTER)


func _card(head: String, sub: String) -> void:
	hud.draw_rect(Rect2(0, 0, W, field_h), Color(0.1, 0.04, 0.02, 0.5))
	_label(head, Vector2(W / 2.0, field_h * 0.42), 80, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 16)
	_label(sub, Vector2(W / 2.0, field_h * 0.42 + 64), 24, Color(1, 1, 1, 0.85), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_panel() -> void:
	var c := hud
	var r := Rect2(0, field_h, W, PANEL)
	c.draw_rect(r, Color("#3a2416"))
	c.draw_rect(r.grow(-8), Color("#5a3a22"))
	var y := r.position.y + 14.0
	while y < r.end.y - 10:
		c.draw_line(Vector2(10, y), Vector2(W - 10, y), Color(0, 0, 0, 0.08), 2.0)
		y += 9.0
	c.draw_rect(r.grow(-16), Color("#d8b47a", 0.4), false, 2.0)
	c.draw_line(Vector2(0, field_h), Vector2(W, field_h), Color("#1e120a"), 4.0)
	var held: Array = fingers.values()
	var sc := _stick_center()
	c.draw_circle(sc, 96.0, Color(0, 0, 0, 0.25))
	c.draw_arc(sc, 96.0, 0, TAU, 48, Color("#d8b47a", 0.6), 3.0, true)
	for a in 4:
		var d := Vector2.RIGHT.rotated(a * PI / 2.0)
		c.draw_colored_polygon(PackedVector2Array([sc + d * 84.0, sc + d * 68.0 + d.orthogonal() * 10.0, sc + d * 68.0 - d.orthogonal() * 10.0]), Color("#d8b47a", 0.6))
	var knob := sc + stick * 60.0
	c.draw_circle(knob, 44.0, Color("#8a5a32"))
	c.draw_circle(knob - Vector2(3, 3), 38.0, Color("#b07a44"))
	c.draw_circle(knob - Vector2(12, 12), 10.0, Color(1, 1, 1, 0.18))
	var fb := _fire_buttons()
	for i in 3:
		var on := held.has("fire%d" % i) or Input.is_action_pressed("fire%d" % i)
		var p: Vector2 = fb[i]
		c.draw_circle(p + Vector2(0, 5), 52.0, Color(0, 0, 0, 0.35))
		c.draw_circle(p, 52.0, Color("#a8322a") if on else Color("#c0392b"))
		c.draw_circle(p - Vector2(4, 4), 44.0, Color("#d9534a") if not on else Color("#b8423a"))
		var d: Vector2 = DIRS[i]
		c.draw_line(p - d * 18.0, p + d * 16.0, Color.WHITE, 6.0, true)
		c.draw_colored_polygon(PackedVector2Array([p + d * 26.0, p + d * 10.0 + d.orthogonal() * 12.0, p + d * 10.0 - d.orthogonal() * 12.0]), Color.WHITE)
	_label("FIRE", fb[1] + Vector2(0, 78), 18, Color("#e9d6a8"), HORIZONTAL_ALIGNMENT_CENTER)
	var sb := _swap_button()
	var on_s := held.has("swap")
	c.draw_circle(sb + Vector2(0, 4), 42.0, Color(0, 0, 0, 0.35))
	c.draw_circle(sb, 42.0, Color("#6b4a2e") if on_s else Color("#8a5a32"))
	c.draw_circle(sb - Vector2(3, 3), 36.0, Color("#a8743e") if not on_s else Color("#8a5a32"))
	_draw_gun_icon(c, sb, pl.gun, 1.2)
	_label("SWITCH", sb + Vector2(0, 66), 16, Color("#e9d6a8"), HORIZONTAL_ALIGNMENT_CENTER)
	if pl.guns.size() > 1:
		var nx := 0
		for g in GUN_ORDER:
			if pl.guns.has(g):
				c.draw_circle(sb + Vector2(-((pl.guns.size() - 1) * 7.0) + nx * 14.0, 50), 4.0, Color("#ffd166") if g == pl.gun else Color(1, 1, 1, 0.35))
				nx += 1


func _draw_gun_icon(c: CanvasItem, p: Vector2, id: String, k := 1.0) -> void:
	var steel := Color("#2b2b33")
	var wood := Color("#6b4222")
	match id:
		"pistol":
			c.draw_line(p + Vector2(-8, -3) * k, p + Vector2(12, -3) * k, steel, 5.0 * k, true)
			c.draw_line(p + Vector2(-8, -2) * k, p + Vector2(-13, 10) * k, wood, 7.0 * k, true)
		"magnum":
			c.draw_line(p + Vector2(-10, -4) * k, p + Vector2(18, -4) * k, Color("#4a4a58"), 6.0 * k, true)
			c.draw_circle(p + Vector2(-4, -2) * k, 5.0 * k, Color("#4a4a58"))
			c.draw_line(p + Vector2(-10, -2) * k, p + Vector2(-15, 11) * k, wood, 8.0 * k, true)
		"shotgun":
			c.draw_line(p + Vector2(-6, -5) * k, p + Vector2(22, -5) * k, steel, 4.0 * k, true)
			c.draw_line(p + Vector2(-6, -1) * k, p + Vector2(22, -1) * k, steel, 4.0 * k, true)
			c.draw_line(p + Vector2(-6, -2) * k, p + Vector2(-22, 6) * k, wood, 8.0 * k, true)
		"mg":
			c.draw_line(p + Vector2(-14, -3) * k, p + Vector2(22, -3) * k, steel, 6.0 * k, true)
			for i in 3:
				c.draw_line(p + Vector2(6 + i * 5, -8) * k, p + Vector2(6 + i * 5, 2) * k, Color("#5a5a66"), 2.0 * k)
			c.draw_circle(p + Vector2(-4, 6) * k, 7.0 * k, Color("#4a4a58"))
			c.draw_line(p + Vector2(-14, -2) * k, p + Vector2(-22, 6) * k, wood, 7.0 * k, true)
		"horse":
			c.draw_arc(p, 13.0 * k, PI * 0.15, PI * 1.85, 16, Color("#c8ccd4"), 6.0 * k, true)
			for i in 3:
				var a := PI * (0.45 + i * 0.55)
				c.draw_circle(p + Vector2(cos(a), sin(a)) * 13.0 * k, 1.6 * k, Color("#4a4a58"))
		"leave":
			c.draw_line(p + Vector2(-14, 0) * k, p + Vector2(12, 0) * k, Color("#3a2416"), 5.0 * k, true)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-18, 0) * k, p + Vector2(-6, -10) * k, p + Vector2(-6, 10) * k]), Color("#3a2416"))


func _draw_shop() -> void:
	var c := hud
	c.draw_rect(Rect2(0, 0, W, field_h), Color(0.1, 0.04, 0.02, 0.55))
	var items := _shop_items()
	var top := field_h * 0.08
	var r := Rect2(30, top, W - 60, 150.0 + items.size() * 88.0 + 70.0)
	c.draw_rect(r.grow(6), Color("#3a2416"))
	c.draw_rect(r, Color("#e9d6a8"))
	c.draw_rect(r.grow(-8), Color("#b98a52"), false, 3.0)
	_label("TRADING POST", Vector2(W / 2.0, top + 66), 48, Color("#3a2416"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	_label("YOUR MONEY  $%d" % cash, Vector2(W / 2.0, top + 112), 28, Color("#8a5a00"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	for i in items.size():
		var it: Array = items[i]
		var row := _shop_row(i)
		var sel := i == shop_sel
		var price: int = it[3]
		var can: bool = price > 0 and cash >= price
		c.draw_rect(row, Color("#f6e7c4") if sel else Color("#dcc490"))
		if sel:
			c.draw_rect(row, Color("#8a2a1a"), false, 4.0)
		var icon := Vector2(row.position.x + 46, row.get_center().y)
		c.draw_circle(icon, 30.0, Color("#c9ad78"))
		_draw_gun_icon(c, icon, it[0], 1.3)
		_label(it[1], Vector2(row.position.x + 92, row.position.y + 34), 26, Color("#3a2416"), HORIZONTAL_ALIGNMENT_LEFT, 2)
		_label(it[2], Vector2(row.position.x + 92, row.position.y + 62), 17, Color("#5a3a22"), HORIZONTAL_ALIGNMENT_LEFT, 1)
		var tag: String = it[4] if it[4] != "" else ("$%d" % price if price > 0 else "")
		var col := Color("#2f7a4a") if can else (Color("#8a2a1a") if price > 0 else Color("#6b5a44"))
		_label(tag, Vector2(row.end.x - 16, row.position.y + 48), 30, col, HORIZONTAL_ALIGNMENT_RIGHT, 2)
	var foot := r.end.y - 28
	if shop_msg_t > 0.0:
		_label(shop_msg, Vector2(W / 2.0, foot), 26, Color("#2f7a4a") if shop_ok else Color("#8a2a1a"), HORIZONTAL_ALIGNMENT_CENTER, 2)
	else:
		_label("TAP AN ITEM TO BUY IT" if touch else "UP / DOWN TO CHOOSE,  SPACE TO BUY,  ESC TO LEAVE", Vector2(W / 2.0, foot), 18, Color("#5a3a22"), HORIZONTAL_ALIGNMENT_CENTER, 1)

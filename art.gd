class_name Art
extends RefCounted
## Drawing, all in code, seen from above at a slight angle: gunslingers, horses, bosses, props and the
## scenery of each stage.

const INK := Color("#1d1520")
const SKIN := Color("#e8b48c")
const SHADOW := Color(0.1, 0.05, 0.08, 0.28)


static func hash1(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)


static func ellipse_pts(center: Vector2, rx: float, ry: float, rot := 0.0, seg := 24) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in seg:
		var a := TAU * i / seg
		p.append(center + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return p


static func ellipse(c: CanvasItem, center: Vector2, rx: float, ry: float, col: Color, rot := 0.0) -> void:
	var pts := ellipse_pts(center, rx, ry, rot)
	c.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	c.draw_polyline(pts, col, 1.0, true)


static func shadow(c: CanvasItem, p: Vector2, rx: float, ry: float, off: Vector2) -> void:
	ellipse(c, p + off, rx, ry, SHADOW)


## A gunslinger seen from above. look: the way the body faces (unit vector), aim: where the gun points.
## cols: hat, shirt, pants, bandana (alpha 0 for none), hair.
static func gunslinger(c: CanvasItem, p: Vector2, look: Vector2, aim: Vector2, walk: float, cols: Dictionary, s := 1.0, flash := 0.0, white := 0.0) -> void:
	var up := look.y < 0.0
	var side := Vector2(-look.y, look.x)
	var stride := sin(walk) * 5.0
	var hat: Color = (cols.hat as Color).lerp(Color.WHITE, white)
	var shirt: Color = (cols.shirt as Color).lerp(Color.WHITE, white)
	var pants: Color = (cols.pants as Color).lerp(Color.WHITE, white)
	# legs, behind the body
	for k in [-1.0, 1.0]:
		var hip: Vector2 = p + (side * 5.5 * k - look * 2.0) * s
		var foot: Vector2 = hip + (-look * (12.0 + stride * k)) * s
		c.draw_line(hip, foot, pants, 6.5 * s, true)
		ellipse(c, foot - look * 1.5 * s, 4.2 * s, 4.2 * s, Color("#4a2e1e").lerp(Color.WHITE, white))
	# body
	ellipse(c, p, 13.0 * s, 11.0 * s, shirt.darkened(0.25), look.angle() + PI / 2)
	ellipse(c, p - Vector2(1, 1) * s, 11.5 * s, 9.5 * s, shirt, look.angle() + PI / 2)
	c.draw_line(p + (side * 9.0 - look * 5.0) * s, p + (-side * 9.0 + look * 6.0) * s, Color("#6b4428").lerp(Color.WHITE, white), 2.5 * s, true)
	# arms: the gun arm reaches toward the aim, the other hangs by the side
	var shoulder_g := p + (side * 10.0 + look * 1.0) * s
	var hand_g := p + (aim * 20.0 + side * 4.0) * s
	var shoulder_o := p + (-side * 10.0 + look * 1.0) * s
	var hand_o := shoulder_o + (look * 6.0 - side * 3.0) * s
	c.draw_line(shoulder_o, hand_o, shirt.darkened(0.12), 5.5 * s, true)
	c.draw_circle(hand_o, 3.2 * s, SKIN.lerp(Color.WHITE, white))
	c.draw_line(shoulder_g, hand_g, shirt.darkened(0.12), 5.5 * s, true)
	c.draw_line(hand_g, hand_g + aim * 11.0 * s, Color("#2b2b33"), 4.0 * s, true)
	c.draw_circle(hand_g, 3.4 * s, SKIN.lerp(Color.WHITE, white))
	if flash > 0.0:
		muzzle(c, hand_g + aim * 15.0 * s, aim, s * (0.7 + flash * 4.0))
	# head and hat
	var head := p + look * 3.0 * s
	c.draw_circle(head, 8.5 * s, SKIN.lerp(Color.WHITE, white))
	if not up:
		c.draw_circle(head + (look * 2.0 + side * 3.0) * s, 1.4 * s, INK)
		c.draw_circle(head + (look * 2.0 - side * 3.0) * s, 1.4 * s, INK)
		if (cols.bandana as Color).a > 0.0:
			var bc: Color = (cols.bandana as Color).lerp(Color.WHITE, white)
			c.draw_colored_polygon(PackedVector2Array([head + (side * 8.0 + look * 3.0) * s, head + (-side * 8.0 + look * 3.0) * s, head + look * 9.5 * s]), bc)
	else:
		c.draw_circle(head - look * 2.0 * s, 6.0 * s, (cols.hair as Color).lerp(Color.WHITE, white))
	var hat_c := head - look * 3.0 * s
	ellipse(c, hat_c, 16.0 * s, 13.0 * s, hat.darkened(0.3), look.angle() + PI / 2)
	ellipse(c, hat_c - Vector2(0.8, 0.8) * s, 15.0 * s, 12.0 * s, hat, look.angle() + PI / 2)
	ellipse(c, hat_c - look * 1.0 * s, 8.5 * s, 7.0 * s, hat.darkened(0.15), look.angle() + PI / 2)
	ellipse(c, hat_c - look * 1.0 * s - Vector2(1.2, 1.2) * s, 7.0 * s, 5.5 * s, hat.lightened(0.18), look.angle() + PI / 2)
	c.draw_arc(hat_c - look * 1.0 * s, 8.0 * s, 0, TAU, 20, hat.darkened(0.45), 1.6 * s, true)


static func muzzle(c: CanvasItem, p: Vector2, dir: Vector2, s: float) -> void:
	c.draw_circle(p, 14.0 * s, Color(1, 0.85, 0.4, 0.25))
	var pts := PackedVector2Array()
	for i in 10:
		var a := dir.angle() + TAU * i / 10.0
		var r := (11.0 if i % 2 == 0 else 4.5) * s
		if i == 0:
			r *= 1.6
		pts.append(p + Vector2(cos(a), sin(a)) * r)
	c.draw_colored_polygon(pts, Color("#ffd166"))
	c.draw_circle(p, 3.5 * s, Color("#fffbe6"))


## A horse galloping down the screen with its rider.
static func horse(c: CanvasItem, p: Vector2, t: float, coat: Color, white := 0.0) -> void:
	var col := coat.lerp(Color.WHITE, white)
	for k in 4:
		var lx := -9.0 if k % 2 == 0 else 9.0
		var ly := -18.0 if k < 2 else 16.0
		var kick := sin(t * 16.0 + k * 1.6) * 7.0
		ellipse(c, p + Vector2(lx * 1.1, ly + kick), 4.0, 6.0, col.darkened(0.35))
	var tail := PackedVector2Array()
	for i in 6:
		tail.append(p + Vector2(sin(t * 10.0 + i) * 3.0 * i * 0.5, -28.0 - i * 4.0))
	c.draw_polyline(tail, col.darkened(0.5), 5.0, true)
	ellipse(c, p, 14.0, 30.0, col.darkened(0.2))
	ellipse(c, p + Vector2(-1, -2), 12.5, 27.0, col)
	ellipse(c, p + Vector2(0, 30), 7.0, 13.0, col)
	ellipse(c, p + Vector2(0, 40), 5.5, 7.0, col.darkened(0.12))
	c.draw_line(p + Vector2(0, 12), p + Vector2(0, 36), col.darkened(0.5), 3.0, true)
	for k in [-1.0, 1.0]:
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(k * 2, 22), p + Vector2(k * 7, 18), p + Vector2(k * 5, 25)]), col.darkened(0.3))
	ellipse(c, p + Vector2(0, -2), 10.0, 9.0, Color("#6b3a22").lerp(Color.WHITE, white))


static func barrel(c: CanvasItem, p: Vector2, white: float) -> void:
	var wood := Color("#9a6237").lerp(Color.WHITE, white)
	c.draw_circle(p, 17.0, wood.darkened(0.35))
	c.draw_circle(p - Vector2(1, 1), 15.5, wood)
	for i in 4:
		var x := -9.0 + i * 6.0
		c.draw_line(p + Vector2(x, -sqrt(maxf(0.0, 225.0 - x * x))), p + Vector2(x, sqrt(maxf(0.0, 225.0 - x * x))), wood.darkened(0.2), 1.2, true)
	c.draw_arc(p, 15.0, 0, TAU, 28, Color("#4b4f58"), 2.5, true)
	c.draw_arc(p, 9.0, 0, TAU, 20, Color("#4b4f58").lerp(Color.WHITE, white), 1.6, true)
	c.draw_circle(p + Vector2(-5, -5), 3.0, Color(1, 1, 1, 0.15))


static func crate(c: CanvasItem, p: Vector2, white: float) -> void:
	var wood := Color("#b98a52").lerp(Color.WHITE, white)
	var r := Rect2(p - Vector2(17, 17), Vector2(34, 34))
	c.draw_rect(r, wood.darkened(0.35))
	c.draw_rect(r.grow(-2), wood)
	for i in 3:
		c.draw_line(Vector2(r.position.x + 2, r.position.y + 10 + i * 8), Vector2(r.end.x - 2, r.position.y + 10 + i * 8), wood.darkened(0.2), 1.0)
	c.draw_line(r.position + Vector2(3, 3), r.end - Vector2(3, 3), wood.darkened(0.3), 3.0, true)
	c.draw_line(Vector2(r.end.x - 3, r.position.y + 3), Vector2(r.position.x + 3, r.end.y - 3), wood.darkened(0.3), 3.0, true)


static func rock(c: CanvasItem, p: Vector2, r: float, seed: float, col: Color) -> void:
	var pts := PackedVector2Array()
	var hi := PackedVector2Array()
	for i in 9:
		var a := TAU * i / 9.0
		var k := 0.75 + 0.3 * hash1(seed + i)
		pts.append(p + Vector2(cos(a) * r * k * 1.15, sin(a) * r * k))
		hi.append(p + Vector2(-r * 0.15, -r * 0.18) + Vector2(cos(a) * r * k * 0.8, sin(a) * r * k * 0.65))
	c.draw_colored_polygon(pts, col.darkened(0.3))
	c.draw_colored_polygon(hi, col)
	c.draw_circle(p + Vector2(-r * 0.3, -r * 0.35), r * 0.18, Color(1, 1, 1, 0.18))


static func cactus(c: CanvasItem, p: Vector2, s: float, seed: float) -> void:
	var g := Color("#4d8a45")
	for k in 2:
		var arm := p + Vector2(-14.0 if k == 0 else 14.0, -6.0 + 10.0 * hash1(seed + k)) * s
		c.draw_line(p, arm, g.darkened(0.15), 8.0 * s, true)
		c.draw_circle(arm, 6.5 * s, g.darkened(0.1))
		c.draw_circle(arm - Vector2(1, 1) * s, 4.5 * s, g.lightened(0.1))
	c.draw_circle(p, 11.0 * s, g.darkened(0.25))
	c.draw_circle(p - Vector2(1, 1) * s, 9.5 * s, g)
	for i in 8:
		var a := TAU * i / 8.0
		c.draw_line(p + Vector2(cos(a), sin(a)) * 3.0 * s, p + Vector2(cos(a), sin(a)) * 9.0 * s, g.darkened(0.25), 1.0, true)
	c.draw_circle(p, 2.5 * s, Color("#f6d55c"))


static func tumbleweed(c: CanvasItem, p: Vector2, rot: float, r: float) -> void:
	var col := Color("#a3824f")
	for i in 7:
		var a := rot + TAU * i / 7.0
		c.draw_arc(p + Vector2(cos(a), sin(a)) * r * 0.3, r * 0.7, a, a + 3.6, 10, col.darkened(0.1 * (i % 3)), 1.6, true)
	c.draw_arc(p, r, 0, TAU, 20, col.darkened(0.25), 1.6, true)


static func wagon(c: CanvasItem, p: Vector2, white: float) -> void:
	var wood := Color("#8a5a34").lerp(Color.WHITE, white)
	for k in [-1.0, 1.0]:
		for j in [-1.0, 1.0]:
			c.draw_rect(Rect2(p + Vector2(k * 34 - 4, j * 42 - 13), Vector2(8, 26)), Color("#3a2618"))
	c.draw_rect(Rect2(p - Vector2(30, 62), Vector2(60, 124)), wood.darkened(0.3))
	var canvas := Color("#ece3cf").lerp(Color.WHITE, white)
	c.draw_rect(Rect2(p - Vector2(28, 50), Vector2(56, 100)), canvas)
	for i in 6:
		var y := -46.0 + i * 18.4
		c.draw_line(p + Vector2(-28, y), p + Vector2(28, y), canvas.darkened(0.15), 2.0)
	c.draw_line(p + Vector2(0, -50), p + Vector2(0, 50), Color(1, 1, 1, 0.5), 3.0)
	c.draw_line(p + Vector2(0, 62), p + Vector2(0, 92), wood, 3.0)


## A storefront along the street: a roof seen from above, an awning and a sign facing the street.
static func building(c: CanvasItem, side: int, x_edge: float, y0: float, y1: float, roof: Color, sign: String, seed: float, font: Font, base := Vector2.ZERO) -> void:
	var dir := 1.0 if side == 0 else -1.0
	var far := x_edge - dir * 220.0
	var r := Rect2(minf(far, x_edge), y0, absf(x_edge - far), y1 - y0)
	c.draw_rect(r, roof.darkened(0.25))
	c.draw_rect(r.grow_individual(-3 if side == 1 else 0, -3, -3 if side == 0 else 0, -3), roof)
	var y := y0 + 10.0
	while y < y1 - 4.0:
		c.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), roof.darkened(0.12), 1.0)
		y += 9.0
	c.draw_line(Vector2(x_edge - dir * 40, y0 + 3), Vector2(x_edge - dir * 40, y1 - 3), roof.lightened(0.15), 3.0)
	# chimney or vent
	var cp := Vector2(x_edge - dir * (60 + 20 * hash1(seed)), lerpf(y0 + 20, y1 - 20, hash1(seed + 1)))
	c.draw_rect(Rect2(cp - Vector2(8, 8), Vector2(16, 16)), Color("#7a3c2c"))
	c.draw_rect(Rect2(cp - Vector2(5, 5), Vector2(10, 10)), Color("#2a1a18"))
	# striped awning
	var aw := Rect2(x_edge - (0.0 if side == 0 else 0.0) - (14.0 if side == 0 else 0.0), y0 + 8, 14, y1 - y0 - 16)
	if side == 1:
		aw.position.x = x_edge
	var stripe := [Color("#e9e2d0"), Color("#b8463c")] if hash1(seed + 2) < 0.5 else [Color("#e9e2d0"), Color("#3c6fb8")]
	var sy := aw.position.y
	var k := 0
	while sy < aw.end.y:
		c.draw_rect(Rect2(aw.position.x, sy, aw.size.x, minf(10.0, aw.end.y - sy)), stripe[k % 2])
		sy += 10.0
		k += 1
	# the sign, read along the street
	var mid := (y0 + y1) * 0.5
	var size := 15
	var w := font.get_string_size(sign, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var board := Vector2(x_edge - dir * 22.0, mid)
	c.draw_set_transform(base + board, -PI / 2 if side == 0 else PI / 2, Vector2.ONE)
	c.draw_rect(Rect2(-w / 2 - 8, -11, w + 16, 22), Color("#3a2416"))
	c.draw_rect(Rect2(-w / 2 - 6, -9, w + 12, 18), Color("#e2c48a"))
	c.draw_string(font, Vector2(-w / 2, 6), sign, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("#3a2416"))
	c.draw_set_transform(base, 0.0, Vector2.ONE)


static func freight_car(c: CanvasItem, x: float, y0: float, y1: float, col: Color) -> void:
	var r := Rect2(x - 30, y0, 60, y1 - y0)
	c.draw_rect(r, col.darkened(0.35))
	c.draw_rect(r.grow(-3), col)
	var y := y0 + 12.0
	while y < y1 - 8.0:
		c.draw_line(Vector2(r.position.x + 3, y), Vector2(r.end.x - 3, y), col.darkened(0.2), 2.0)
		y += 14.0
	c.draw_line(Vector2(x, y0 + 3), Vector2(x, y1 - 3), col.lightened(0.18), 4.0)
	c.draw_rect(Rect2(x - 6, y0 - 6, 12, 6), Color("#2a2a30"))


static func wanted(c: CanvasItem, r: Rect2, font: Font) -> void:
	c.draw_rect(r.grow(6), Color(0, 0, 0, 0.35))
	c.draw_rect(r, Color("#e9d6a8"))
	c.draw_rect(r.grow(-10), Color("#dcc58f"), false, 2.0)
	for i in 14:
		var p := r.position + Vector2(hash1(i * 3.1) * r.size.x, hash1(i * 7.7) * r.size.y)
		c.draw_circle(p, 3.0 + 6.0 * hash1(i), Color(0.55, 0.4, 0.2, 0.12))
	c.draw_circle(Vector2(r.get_center().x, r.position.y + 14), 5.0, Color("#6b6b70"))

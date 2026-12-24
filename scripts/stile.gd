class_name Stile
extends RefCounted
## Colori, font e immagini del gioco: pelle, legno, ottone e pergamena come nella scatola e nel regolamento.

const INCHIOSTRO := Color("2a1a0e")
const INCHIOSTRO2 := Color("5a4028")
const CREMA := Color("f3e6c4")
const ORO := Color("f0b93a")
const ORO2 := Color("c4561c")
const LEGNO := Color("4a2413")
const LEGNO2 := Color("6b3519")
const NOTTE := Color("0b2229")
const ROSSO := Color("b3261c")
const VERDE := Color("3f8f3a")
const BLU := Color("1f5d8a")
const GRIGIO := Color("8d877a")

static var _f := {}
static var _t := {}
static var _com := {}

static func f(n := "testo") -> Font:
	if _f.is_empty():
		_f["testo"] = load("res://assets/font/electrolize.ttf")
		_f["titolo"] = load("res://assets/font/almendra.ttf")
		_f["dado"] = load("res://assets/font/boogaloo.ttf")
		_f["insegna"] = load("res://assets/font/rye.ttf")
		var g := FontVariation.new()
		g.base_font = _f.testo
		g.variation_embolden = 0.7
		_f["forte"] = g
	return _f[n]

static func tex(p: String) -> Texture2D:
	if not _t.has(p):
		var q := "res://assets/" + p
		_t[p] = load(q) if ResourceLoader.exists(q) else null
	return _t[p]

static func eroe_tex(id: String, piu := false) -> Texture2D: return tex("chip/%s%s.webp" % [id, "1" if piu else ""])
static func nemico_tex(id: String) -> Texture2D: return tex("chip/%s.webp" % id)
static func icona(n: String) -> Texture2D: return tex("icone/%s.webp" % n)
static func carta_bott(b: Dictionary) -> Texture2D:
	if b.get("t", false):
		var k: int = Dati.ORDINE_TESORI.find(b.id)
		if k < 0: k = 20 + Dati.TESORI_U.find(b.id)
		return tex("carte/tesoro_%02d.webp" % k) if b.get("ok", false) else tex("carte/forziere_%02d.webp" % k)
	return tex("carte/bottino_%02d.webp" % Dati.BOTTINI[b.id][5]) if Dati.BOTTINI.has(b.id) else null

static func colore(id: String) -> Color:
	return Color(Dati.GEARLOC[id].col) if Dati.GEARLOC.has(id) else GRIGIO

## Riquadro di una faccia: [texture, Rect2]. Dadi abilità: ("boomer", n, faccia); comuni: nome.
static func faccia_ab(g: String, n: int, i: int) -> Array:
	return [tex("facce/%s.webp" % g), Rect2(i * 112, (n - 1) * 112, 112, 112)]
static var _com_u := {}
static func faccia_tir(t: String, f: String) -> String:
	return t + "_" + (f.replace(" ", "") if t == "goblin_queen" else f.split(" ")[0])
static func faccia(nome: String) -> Array:
	if _com.is_empty(): _com = JSON.parse_string(FileAccess.get_file_as_string("res://assets/facce/comuni.json"))
	if not _com.has(nome):
		if _com_u.is_empty(): _com_u = JSON.parse_string(FileAccess.get_file_as_string("res://assets/facce/comuni_u.json"))
		if _com_u.has(nome): return [tex("facce/comuni_u.webp"), Rect2(_com_u[nome][0] * 112, _com_u[nome][1] * 112, 112, 112)]
	var q: Array = _com.get(nome, [0, 0])
	return [tex("facce/comuni.webp"), Rect2(q[0] * 112, q[1] * 112, 112, 112)]

## Le sei facce di un dado descritto come negli eventi "tiro", e la faccia uscita: [facce, indice]
static func dado(d: Dictionary, g := "", tir := "") -> Array:
	var l := []
	var k := 0
	match d.get("t", ""):
		"att":
			l = ["att1", "att1", "att1", "att1", "att2", "att0"]
			k = [5, 0, 4][clampi(d.v, 0, 2)]
		"dif":
			l = ["dif0", "dif0", "dif1", "dif1", "dif1", "dif2"]
			k = [0, 2, 5][clampi(d.v, 0, 2)]
		"d6":
			l = ["d61", "d62", "d63", "d64", "d65", "d66"]
			k = clampi(d.v - 1, 0, 5)
		"ini":
			for v in (Dati.GEARLOC[g].ini if g != "" else [1, 2, 3, 4, 5, 6]): l.append("ini_%s%d" % [g if g != "" else "n", v])
			for j in 6:
				if l[j].ends_with(str(d.v)): k = j
		"scasso":
			for x in Dati.D_SCASSO[d.q]: l.append(x[1] + x[0])
			k = maxi(0, l.find(d.k + str(mini(3, d.v))))
			if not (d.k + str(mini(3, d.v))) in l: l[k] = d.k + str(mini(3, d.v))
		"intuito":
			l = Dati.D_INTUITO.duplicate()
			k = maxi(0, l.find(d.k))
		"stato":
			l = Dati.D_STATO.duplicate()
			k = maxi(0, l.find(d.k))
		"tir":
			if d.get("chi", "") == "abominio" or Dati.TIRANNI.has(d.get("chi", "")): tir = d.chi
			if tir == "abominio" or Dati.TIRANNI.has(tir):
				for x in (Dati.DADO_ABOM if tir == "abominio" else Dati.TIRANNI[tir].dado): l.append(faccia_tir(tir, x))
				for j in 6:
					if l[j] == faccia_tir(tir, str(d.k)): k = j
			else: l = ["att0", "att0", "att0", "att0", "att0", "att0"]
		"bott":
			l = ["bott1", "bott2", "bott3", "bott4", "bott5", "bott6"]
			k = clampi(d.v - 1, 0, 5)
		"ab":
			for i in 6: l.append([g, d.n, i])
			k = d.get("f", 0)
		_:
			l = ["d61", "d62", "d63", "d64", "d65", "d66"]
	var r := []
	for x in l: r.append(faccia_ab(x[0], x[1], x[2]) if x is Array else faccia(x))
	return [r, k]

## Testo su più righe che si restringe finché sta nel riquadro. Restituisce l'altezza usata.
static func scrivi(c: CanvasItem, r: Rect2, t: String, dim: int, col: Color, font := "testo", all := HORIZONTAL_ALIGNMENT_LEFT, vert := 0.0, minimo := 11, ombra := Color(0, 0, 0, 0)) -> float:
	if t == "" or r.size.x < 8 or r.size.y < 8: return 0.0
	var fo := f(font)
	var s := fo.get_multiline_string_size(t, all, r.size.x, dim)
	while dim > minimo and (s.y > r.size.y or _parola_larga(fo, t, dim) > r.size.x):
		dim -= 1
		s = fo.get_multiline_string_size(t, all, r.size.x, dim)
	var p := r.position + Vector2(0, maxf(0, (r.size.y - s.y) * vert) + fo.get_ascent(dim))
	var righe := maxi(1, int(r.size.y / fo.get_height(dim) + 0.2))
	if ombra.a > 0: c.draw_multiline_string(fo, p + Vector2(1.5, 2), t, all, r.size.x, dim, righe, ombra)
	c.draw_multiline_string(fo, p, t, all, r.size.x, dim, righe, col)
	return s.y

static func _parola_larga(fo: Font, t: String, dim: int) -> float:
	var m := 0.0
	for w in t.split(" "):
		for z in w.split("\n"): m = maxf(m, fo.get_string_size(z, HORIZONTAL_ALIGNMENT_LEFT, -1, dim).x)
	return m

static func alto(t: String, larg: float, dim: int, font := "testo") -> float:
	return f(font).get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, larg, dim).y

static func scatola(col: Color, bordo := Color(0, 0, 0, 0), sp := 0, rag := 10, ombra := 0) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = col
	b.border_color = bordo
	b.set_border_width_all(sp)
	b.set_corner_radius_all(rag)
	b.anti_aliasing = true
	if ombra > 0:
		b.shadow_color = Color(0, 0, 0, 0.45)
		b.shadow_size = ombra
		b.shadow_offset = Vector2(0, ombra * 0.4)
	return b

static func foglio(c: CanvasItem, r: Rect2, tinta := Color("ecd9ae")) -> void:
	c.draw_style_box(scatola(Color(0, 0, 0, 0.30), Color(0, 0, 0, 0), 0, 10, 10), r.grow(-6))
	c.draw_texture_rect(tex("ui/foglio.webp"), r, false, tinta)

static func targa(c: CanvasItem, r: Rect2, t: String, dim := 26) -> void:
	c.draw_texture_rect(tex("ui/targa.webp"), r, false)
	scrivi(c, Rect2(r.position + Vector2(r.size.x * 0.11, r.size.y * 0.2), Vector2(r.size.x * 0.78, r.size.y * 0.6)), t, dim, INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)

static func pelle(c: CanvasItem, r: Rect2, angoli := true, tinta := Color(1, 1, 1)) -> void:
	c.draw_texture_rect(tex("ui/pelle.webp"), r, true, tinta)
	if angoli:
		var a := tex("ui/angolo.webp")
		var l := clampf(minf(r.size.x, r.size.y) * 0.16, 30, 110)
		var e := r.end
		c.draw_texture_rect(a, Rect2(r.position, Vector2(l, l * 0.95)), false)
		c.draw_set_transform(Vector2(e.x, r.position.y), 0, Vector2(-1, 1))
		c.draw_texture_rect(a, Rect2(Vector2.ZERO, Vector2(l, l * 0.95)), false)
		c.draw_set_transform(Vector2(r.position.x, e.y), 0, Vector2(1, -1))
		c.draw_texture_rect(a, Rect2(Vector2.ZERO, Vector2(l, l * 0.95)), false)
		c.draw_set_transform(e, 0, Vector2(-1, -1))
		c.draw_texture_rect(a, Rect2(Vector2.ZERO, Vector2(l, l * 0.95)), false)
		c.draw_set_transform(Vector2.ZERO)

static func faccia_in(c: CanvasItem, fa: Array, r: Rect2, mod := Color.WHITE) -> void:
	c.draw_texture_rect_region(fa[0], r, fa[1], mod)

## Testo con goccia/scudo ecc.: simboli disegnati, niente caratteri speciali
static func goccia(c: CanvasItem, p: Vector2, r: float, col := Color("c8281c")) -> void:
	var pt := PackedVector2Array()
	for k in 21:
		var a := lerpf(-0.6, PI + 0.6, k / 20.0)
		pt.append(p + Vector2(cos(a), sin(a)) * r)
	pt.append(p + Vector2(0, -r * 1.9))
	c.draw_colored_polygon(pt, col)
static func scudo(c: CanvasItem, p: Vector2, r: float, col := Color("e7a826")) -> void:
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-r, -r), p + Vector2(0, -r * 0.7), p + Vector2(r, -r), p + Vector2(r * 0.92, r * 0.25), p + Vector2(0, r * 1.2), p + Vector2(-r * 0.92, r * 0.25)]), col)
static func osso(c: CanvasItem, p: Vector2, r: float, col := Color("1c140e")) -> void:
	for s in [1, -1]:
		var a := p + Vector2(-r, -r * s) * 0.62
		var b := p + Vector2(r, r * s) * 0.62
		c.draw_line(a, b, col, r * 0.36, true)
		for q in [a, b]:
			var v: Vector2 = (q - p).normalized()
			var n := Vector2(-v.y, v.x)
			c.draw_circle(q + n * r * 0.22, r * 0.26, col, true, -1, true)
			c.draw_circle(q - n * r * 0.22, r * 0.26, col, true, -1, true)

class_name Tessera
extends Control
## Un elemento da toccare disegnato a mano: carta, scheda di legno, pergamena, dado, ritratto.
## Il testo si adatta sempre al riquadro: niente a capo una lettera per riga.

signal premuta(t: Tessera)

var tipo := "legno"            # legno, oro, carta, incontro, bottino, dado, ritratto, chip, piatto
var titolo := ""
var sotto := ""
var premi := {}                # ricompense {"p","a","b","B","t","T"}
var batt = null                # true battaglia, false pacifico, null niente
var tx: Texture2D = null
var regione := Rect2()
var facce: Array = []          # facce di dado da mostrare in fila [[tex, rect], ...]
var bott := {}                 # bottino/tesoro
var sel := false:
	set(v):
		sel = v
		queue_redraw()
var attiva := true:
	set(v):
		attiva = v
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if v else CURSOR_ARROW
		queue_redraw()
var consiglio := false:
	set(v):
		consiglio = v
		queue_redraw()
var voti: Array = []           # ritratti di chi ha votato questa scelta
var stemma: Array = []         # [colore, testo]: dado di una caratteristica
var dati = null                # indice dell'opzione o altro
var dim := 22
var numero := ""               # bollo in alto a destra
var sopra := false
var _giu := false

func _init(t := "legno", tit := "", sot := "") -> void:
	tipo = t
	titolo = tit
	sotto = sot
	mouse_default_cursor_shape = CURSOR_POINTING_HAND
	mouse_filter = MOUSE_FILTER_STOP

func _ready() -> void:
	mouse_entered.connect(func(): sopra = true; queue_redraw())
	mouse_exited.connect(func(): sopra = false; _giu = false; queue_redraw())
	resized.connect(queue_redraw)

func _gui_input(e: InputEvent) -> void:
	if not attiva: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _giu = true
		elif _giu:
			_giu = false
			if Rect2(Vector2.ZERO, size).has_point(e.position):
				Suoni.fai("clic")
				premuta.emit(self)
		accept_event()
		queue_redraw()

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if _giu: r = r.grow(-2)
	var spenta := 1.0 if attiva else 0.45
	if consiglio: draw_style_box(Stile.scatola(Color(1, 0.85, 0.3, 0.25), Color("ffe27a"), 4, 14, 12), r.grow(5))
	match tipo:
		"legno", "oro", "rosso", "piatto": _legno(r, spenta)
		"carta": _carta(r, spenta)
		"bottino": _bottino(r, spenta)
		"dado": _dado(r, spenta)
		"ritratto", "chip": _ritratto(r, spenta)
	if numero != "":
		var p := Vector2(r.end.x - 15, r.position.y + 15)
		draw_circle(p, 15, Stile.ROSSO, true, -1, true)
		Stile.scrivi(self, Rect2(p - Vector2(15, 13), Vector2(30, 26)), numero, 19, Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
	for k in voti.size(): draw_texture_rect(Stile.eroe_tex(voti[k]), Rect2(r.position.x + 8 + k * 36, r.end.y - 42, 34, 34), false)

func _legno(r: Rect2, sp: float) -> void:
	var base := {"legno": Stile.LEGNO, "oro": Color("a8701a"), "rosso": Color("7c1d14"), "piatto": Color(0, 0, 0, 0.35)}[tipo] as Color
	if sopra and attiva: base = base.lightened(0.10)
	if sel: base = Color("2f6e33")
	draw_style_box(Stile.scatola(Color(base, sp if tipo != "piatto" else 0.4), Color(Stile.ORO, 0.9 * sp) if sel or tipo == "oro" else Color("b98a45", 0.8 * sp), 3 if sel else 2, 9, 5 if tipo != "piatto" else 0), r)
	# venature
	if tipo != "piatto":
		for k in 3:
			var y := r.position.y + r.size.y * (0.25 + 0.25 * k)
			draw_line(Vector2(r.position.x + 10, y), Vector2(r.end.x - 10, y + (k - 1) * 2), Color(0, 0, 0, 0.13 * sp), 2)
	var x := r.position.x + 12
	var w := r.size.x - 24
	if stemma.size() > 0:
		var q0 := minf(r.size.y - 24, 78.0)
		var rs := Rect2(x, r.position.y + (r.size.y - q0) / 2, q0, q0)
		draw_style_box(Stile.scatola(stemma[0], (stemma[0] as Color).lightened(0.35), 3, 14), rs)
		Stile.scrivi(self, rs, stemma[1], int(q0 * 0.7), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		x += q0 + 12
		w = r.end.x - 12 - x
	elif tx or facce.size() > 0:
		var l := minf(r.size.y - 12, 92.0)
		if facce.size() > 1:
			var q := minf(l / (1.0 if r.size.y < 74 else 2.05), 44.0)
			var col := mini(facce.size(), 6 if r.size.y < 74 else 3)
			for k in facce.size(): Stile.faccia_in(self, facce[k], Rect2(x + (k % col) * (q + 2), r.position.y + (r.size.y - q * ceilf(facce.size() / float(col)) - 2) / 2 + (k / col) * (q + 2), q, q), Color(1, 1, 1, sp))
			x += col * (q + 2) + 8
		elif facce.size() == 1:
			Stile.faccia_in(self, facce[0], Rect2(x, r.position.y + (r.size.y - l) / 2, l, l), Color(1, 1, 1, sp))
			x += l + 10
		else:
			var tr := Rect2(x, r.position.y + (r.size.y - l) / 2, l * (tx.get_width() / float(tx.get_height()) if regione.size.x == 0 else 1.0), l)
			if regione.size.x > 0: draw_texture_rect_region(tx, tr, regione, Color(1, 1, 1, sp))
			else:
				if tx.resource_path.contains("icone/"):
					draw_circle(tr.get_center(), l / 2, Color("e6d3a4"), true, -1, true)
					tr = tr.grow(-l * 0.14)
				draw_texture_rect(tx, tr, false, Color(1, 1, 1, sp))
			x += l * 0.0 + tr.size.x + 10
		w = r.end.x - 12 - x
	var chiaro := Color(Stile.CREMA, sp)
	if sotto == "":
		Stile.scrivi(self, Rect2(x, r.position.y + 4, w, r.size.y - 8), titolo, dim, chiaro, "titolo" if tipo != "piatto" else "testo", HORIZONTAL_ALIGNMENT_CENTER if tx == null and facce.is_empty() and stemma.is_empty() else HORIZONTAL_ALIGNMENT_LEFT, 0.5, 11, Color(0, 0, 0, 0.5))
	else:
		var fo := Stile.f("titolo")
		var d := dim
		var h := fo.get_multiline_string_size(titolo, HORIZONTAL_ALIGNMENT_LEFT, w, d).y
		while d > 13 and h > r.size.y * 0.48:
			d -= 1
			h = fo.get_multiline_string_size(titolo, HORIZONTAL_ALIGNMENT_LEFT, w, d).y
		var ds := maxi(12, dim - 5)
		var hs := minf(Stile.alto(sotto, w, ds), r.size.y - h - 10)
		var y0 := r.position.y + maxf(4, (r.size.y - h - hs - 2) / 2)
		Stile.scrivi(self, Rect2(x, y0, w, h + 2), titolo, d, Color(Stile.ORO if tipo != "oro" else Color("fff3cf"), sp), "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 11, Color(0, 0, 0, 0.5))
		Stile.scrivi(self, Rect2(x, y0 + h + 2, w, r.end.y - y0 - h - 5), sotto, ds, chiaro, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 10)

## Scelta di un Incontro su pergamena, con ricompense e simbolo di battaglia o pace
func _carta(r: Rect2, sp: float) -> void:
	draw_style_box(Stile.scatola(Color(0, 0, 0, 0.35), Color(0, 0, 0, 0), 0, 16, 10), r.grow(-4))
	draw_texture_rect(Stile.tex("carte/scelta.webp"), r, false, Color(1, 1, 1) if attiva else Color(0.75, 0.72, 0.65))
	if sel or (sopra and attiva): draw_style_box(Stile.scatola(Color(0, 0, 0, 0), Stile.ORO if sel else Color(Stile.ORO, 0.7), 5, 16), r)
	var m := r.size.x * 0.07
	var w := r.size.x - m * 2
	var y := r.position.y + m * 0.8
	var ic := minf(56, r.size.y * 0.16)
	if batt != null:
		draw_texture_rect(Stile.icona("spade" if batt else "ragno"), Rect2(r.end.x - m - ic, y, ic, ic), false, Color(1, 1, 1, 0.9))
		Stile.scrivi(self, Rect2(r.position.x + m, y, w - ic - 8, 20), "Battaglia" if batt else "Senza battaglia", 15, Stile.INCHIOSTRO2, "testo")
	var ht := r.size.y * (0.24 if sotto != "" else 0.5)
	var a := Stile.scrivi(self, Rect2(r.position.x + m, y + 22, w - (ic + 8 if batt != null else 0.0), ht), titolo, dim + 4, Stile.INCHIOSTRO, "insegna", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 14)
	y += 22 + maxf(a, ic - 22) + 6
	draw_line(Vector2(r.position.x + m, y), Vector2(r.end.x - m, y), Color(Stile.INCHIOSTRO2, 0.6), 2)
	var hp := 52.0 if not premi.is_empty() else 0.0
	Stile.scrivi(self, Rect2(r.position.x + m, y + 8, w, r.end.y - y - hp - m - 8), sotto, dim, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 12)
	if hp > 0: Tessera.disegna_premi(self, Rect2(r.position.x + m, r.end.y - hp - m * 0.5, w, hp - 4), premi)

static func disegna_premi(c: CanvasItem, r: Rect2, pr: Dictionary, col := Color(1, 1, 1)) -> void:
	var x := r.position.x
	var l := r.size.y
	if pr.get("p", 0) > 0:
		c.draw_texture_rect(Stile.icona("prog"), Rect2(x, r.position.y, l, l), false, col)
		c.draw_circle(Vector2(x + l / 2, r.position.y + l / 2), l * 0.25, Stile.INCHIOSTRO, true, -1, true)
		Stile.scrivi(c, Rect2(x, r.position.y, l, l), str(int(pr.p)), int(l * 0.44), Stile.CREMA, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		x += l + 6
	for k in int(pr.get("a", 0)):
		c.draw_texture_rect(Stile.icona("add"), Rect2(x, r.position.y, l, l), false, col)
		x += l + 2
	for q in [["b", "bottino", true], ["B", "bottino", false], ["t", "tesoro", true], ["T", "tesoro", false]]:
		var n: int = int(pr.get(q[0], 0))
		if n <= 0: continue
		c.draw_texture_rect(Stile.icona(q[1]), Rect2(x, r.position.y, l, l), false, col)
		x += l + 2
		var t := ("%d a testa" % n) if q[2] else ("%d al Gruppo" % n)
		var w := minf(r.end.x - x, 86)
		Stile.scrivi(c, Rect2(x, r.position.y, w, l), t, 16, Stile.INCHIOSTRO if col.r > 0.9 else Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 11)
		x += w + 4

func _bottino(r: Rect2, sp: float) -> void:
	# carta 480x672
	var k := minf(r.size.x / 480.0, r.size.y / 672.0)
	var s := Vector2(480, 672) * k
	var q := Rect2(r.position + (r.size - s) / 2, s)
	Tessera.disegna_bottino(self, q, bott, Color(1, 1, 1) if attiva else Color(0.6, 0.6, 0.6))
	if sel or (sopra and attiva): draw_style_box(Stile.scatola(Color(0, 0, 0, 0), Color("fff3b0") if sel else Color(1, 1, 1, 0.8), 4, int(24 * k)), q)

static func disegna_bottino(c: CanvasItem, q: Rect2, b: Dictionary, mod := Color.WHITE) -> void:
	var t := Stile.carta_bott(b)
	if t == null: return
	c.draw_texture_rect(t, q, false, mod)
	var k := q.size.x / 480.0
	if b.get("t", false) and not b.get("ok", false):
		if b.get("lock", 0) > 0: Stile.scrivi(c, Rect2(q.position + Vector2(40, 260) * k, Vector2(400, 60) * k), "%d su 3 aperte" % b.lock, int(38 * k), Color.WHITE, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 8, Color.BLACK)
		return
	var nome: String = Dati.TESORI[b.id][0] if b.get("t", false) else Dati.BOTTINI[b.id][0]
	var tes: String = Dati.TESORI[b.id][1] if b.get("t", false) else Dati.BOTTINI[b.id][1]
	Stile.scrivi(c, Rect2(q.position + Vector2(30, 20) * k, Vector2(420, 96) * k), nome, int(50 * k), Color("201005") * mod, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 7)
	var tipo_t := ""
	if b.get("t", false):
		tipo_t = ("Piano di riserva: %d Ossa" % Dati.TESORI[b.id][2]) if Dati.TESORI[b.id][2] > 0 else "Permanente"
	elif b.has("usi") and b.usi > 0: tipo_t = "Un solo uso" if b.usi == 1 else "Ancora %d usi" % b.usi
	elif b.id == "stufato": tipo_t = "Restano %d PF" % b.get("hp", 7)
	else: tipo_t = "Permanente"
	Stile.scrivi(c, Rect2(q.position + Vector2(30, 114) * k, Vector2(420, 30) * k), tipo_t, int(25 * k), Color("201005") * mod, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 6)
	Stile.scrivi(c, Rect2(q.position + Vector2(34, 484) * k, Vector2(412, 172) * k), tes, int(33 * k), Color("201005") * mod, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.3, 6)

func _dado(r: Rect2, sp: float) -> void:
	var ht := 0.0 if titolo == "" else clampf(r.size.y * 0.27, 16, 34)
	var l := minf(r.size.x, r.size.y - ht)
	var q := Rect2(r.position.x + (r.size.x - l) / 2, r.position.y, l, l).grow(-3)
	if sel: draw_style_box(Stile.scatola(Color(1, 0.85, 0.3, 0.9), Color("fff3b0"), 3, int(l * 0.2), 8), q.grow(4))
	elif attiva: draw_style_box(Stile.scatola(Color(0, 0, 0, 0), Color(Stile.ORO, 0.95 if sopra else 0.55), 3, int(l * 0.2)), q.grow(3))
	if facce.size() > 0: Stile.faccia_in(self, facce[0], q, Color(1, 1, 1) if attiva or sel else Color(0.5, 0.5, 0.5, 0.8))
	if ht > 0: Stile.scrivi(self, Rect2(r.position.x, r.end.y - ht, r.size.x, ht), titolo, mini(dim, int(ht * 0.62)), Color(Stile.CREMA, 1.0 if attiva or sel else 0.5), "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.3, 9)

func _ritratto(r: Rect2, sp: float) -> void:
	var ht := 0.0 if titolo == "" else (r.size.y * (0.22 if sotto == "" else 0.36))
	var l := minf(r.size.x, r.size.y - ht)
	var q := Rect2(r.position.x + (r.size.x - l) / 2, r.position.y, l, l).grow(-4)
	if sel or sopra: draw_circle(q.get_center(), l / 2, Stile.ORO if sel else Color(Stile.ORO, 0.6), true, -1, true)
	if tx: draw_texture_rect(tx, q, false, Color(1, 1, 1) if attiva else Color(0.55, 0.55, 0.55))
	if ht > 0:
		var a := Stile.scrivi(self, Rect2(r.position.x, r.end.y - ht, r.size.x, ht * (1.0 if sotto == "" else 0.55)), titolo, dim, Color(Stile.CREMA, sp), "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.3, 10, Color(0, 0, 0, 0.6))
		if sotto != "": Stile.scrivi(self, Rect2(r.position.x, r.end.y - ht + a, r.size.x, ht - a), sotto, dim - 5, Color(Stile.CREMA, 0.9 * sp), "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.0, 9, Color(0, 0, 0, 0.6))

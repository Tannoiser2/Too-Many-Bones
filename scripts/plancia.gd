class_name Plancia
extends Control
## La plancia di un Gearloc con i dadi veri nelle loro sedi. Si tocca un dado per sceglierlo o per leggerlo.

signal toccato(chiave)      # numero dell'abilità (1-16), "att", "dif", "hp", "des", "a0".., "b0".., "bp"

const RAP := 980.0 / 885.0
const SX := [487.0, 609.0, 727.0, 850.0]
const SY := [415.0, 532.0, 652.0, 777.0]
const AX := [475.0, 555.0, 635.0, 715.0, 796.0, 876.0]
const BX := [491.0, 578.0, 667.0, 757.0, 848.0]
const STX := {"hp": [201.0, 157.0, "b3261c"], "att": [359.0, 157.0, "7c828a"], "des": [201.0, 253.0, "3f8f3a"], "dif": [359.0, 251.0, "d99a22"]}

var e: Eroe = null:
	set(v):
		e = v
		queue_redraw()
var luci := {}              # chiave -> true: si può toccare
var scelti := {}            # chiave -> quanti scelti
var consigli := {}
var pulsa := 0.0
var in_battaglia := false

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	resized.connect(queue_redraw)

func _process(d: float) -> void:
	if luci.size() > 0 and is_visible_in_tree():
		pulsa += d
		queue_redraw()

func area() -> Rect2:
	var w := minf(size.x, size.y * RAP)
	return Rect2((size - Vector2(w, w / RAP)) / 2, Vector2(w, w / RAP))

func _k() -> float: return area().size.x / 980.0
func _p(x: float, y: float) -> Vector2: return area().position + Vector2(x, y) * _k()
func _sede(x: float, y: float, l := 62.0) -> Rect2:
	var s := l * _k()
	return Rect2(_p(x, y) - Vector2(s, s) / 2, Vector2(s, s))

func sede_di(k) -> Rect2:
	if k is int: return _sede(SX[(k - 1) % 4], SY[(k - 1) / 4])
	if STX.has(k): return _sede(STX[k][0], STX[k][1])
	var s := str(k)
	if s == "bp": return Rect2(_p(450, 198), Vector2(445, 108) * _k())
	if s == "attivi": return Rect2(_p(440, 60), Vector2(465, 72) * _k())
	if s == "abilita": return Rect2(_p(425, 355), Vector2(485, 490) * _k())
	if s == "stat": return Rect2(_p(60, 105), Vector2(345, 190) * _k())
	return Rect2()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed and e != null:
		var q: Vector2 = ev.position
		for n in range(1, 17):
			if sede_di(n).grow(9 * _k()).has_point(q):
				toccato.emit(n)
				return
		for s in STX:
			if sede_di(s).grow(26 * _k()).has_point(q):
				toccato.emit(s)
				return
		for j in 6:
			if _sede(AX[j], 94).grow(6 * _k()).has_point(q):
				if j < e.d.a:
					if j < e.attivi.size() and e.attivi[j].get("n", 0) > 0: toccato.emit(e.attivi[j].n)
				elif j - e.d.a < e.bloccati.size() and e.bloccati[j - e.d.a].get("n", 0) > 0: toccato.emit(e.bloccati[j - e.d.a].n)
				return
		if sede_di("bp").has_point(q): toccato.emit("bp")

func _draw() -> void:
	if e == null: return
	var a := area()
	draw_texture_rect(Stile.tex("mat/%s.webp" % e.id), a, false)
	# caratteristiche
	for s in STX:
		var v: int = e.st[s]
		if v > 0:
			var r := sede_di(s)
			var c := Color(STX[s][2])
			if e.tolti.has(s): c = c.darkened(0.6)
			draw_style_box(Stile.scatola(c, c.lightened(0.35), maxi(1, int(3 * _k())), int(12 * _k())), r)
			Stile.scrivi(self, r, str(v), int(46 * _k()), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 8, Color(0, 0, 0, 0.5))
		if e.tolti.has(s): _croce(sede_di(s))
		_luce(s, sede_di(s))
	# abilità
	for n in range(1, 17):
		var r := sede_di(n)
		var d: String = e.ab[n].dove
		match d:
			"pronto": Stile.faccia_in(self, Stile.faccia_ab(e.id, n, mostra(e, n)), r)
			"fuori": Stile.faccia_in(self, Stile.faccia_ab(e.id, n, mostra(e, n)), r, Color(1, 1, 1, 0.16))
			"esausto", "nemico":
				Stile.faccia_in(self, Stile.faccia_ab(e.id, n, mostra(e, n)), r, Color(0.35, 0.35, 0.35, 0.8))
				_croce(r)
			_: draw_style_box(Stile.scatola(Color(0, 0, 0, 0), Color(1, 1, 1, 0.35), 2, int(12 * _k())), r)
		if e.id == "tantrum" and n == 8 and e.asce > 0: _bollo(r, str(e.asce))
		if e.id == "boomer" and n == 4: Stile.faccia_in(self, Stile.faccia_ab("boomer", 4, [0, 1, 2, 3][clampi(e.granate, 0, 3)]), r)
		_luce(n, r)
	# spazi Attivi e Bloccati
	for j in e.attivi.size():
		if j < 6: _slot(e.attivi[j], _sede(AX[j], 94))
	for j in e.bloccati.size():
		if e.d.a + j < 6: _slot(e.bloccati[j], _sede(AX[e.d.a + j], 94))
	# Piano di riserva
	var pos := 0
	for x in e.bp:
		if pos < 5:
			var r2 := _sede(BX[pos], 230)
			if x.t == "att": Stile.faccia_in(self, Stile.faccia("att0"), r2)
			elif x.t == "dif": Stile.faccia_in(self, Stile.faccia("dif0"), r2)
			else: Stile.faccia_in(self, Stile.faccia_ab(Dati.ORDINE[0] if false else _chi(x), x.n, _faccia_ossa(_chi(x), x.n)), r2)
			if x.o > 1: _bollo(r2, str(x.o))
		pos += x.o
	_luce("bp", sede_di("bp"))
	# punti ferita
	var pp := _p(92, 424)
	Stile.goccia(self, pp + Vector2(2, 3), 40 * _k(), Color(0, 0, 0, 0.5))
	Stile.goccia(self, pp, 40 * _k())
	Stile.scrivi(self, Rect2(pp - Vector2(40, 30) * _k(), Vector2(80, 62) * _k()), str(maxi(0, e.hp)), int(54 * _k()), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 8)
	Stile.scrivi(self, Rect2(_p(64, 468), Vector2(80, 30) * _k()), "su %d" % e.max_hp(), int(24 * _k()), Color.WHITE, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 8, Color.BLACK)
	if e.buff_tot() > 0:
		Stile.goccia(self, _p(166, 428), 30 * _k(), Color("3a8fc8"))
		Stile.scrivi(self, Rect2(_p(136, 406), Vector2(60, 46) * _k()), "+%d" % e.buff_tot(), int(36 * _k()), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 8)
	_speciali()
	if e.piu:
		var ri := Rect2(_p(62, 300), Vector2(280, 30) * _k())
		draw_style_box(Stile.scatola(Color(Stile.ORO, 0.35), Stile.ORO, 2, 6), ri)
	if e.ko:
		draw_rect(a, Color(0.25, 0, 0, 0.45))
		Stile.scrivi(self, a, "KO", int(230 * _k()), Color("ffdfd0"), "insegna", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 20, Color(0, 0, 0, 0.7))

## la faccia con cui un dado aspetta sulla plancia
static func mostra(e_: Eroe, n: int) -> int:
	if e_.d.ab[n][3] == "sale": return clampi(e_.ab[n].v - 1, 0, 5)
	if e_.id == "stanza" and Dati.CANZONI.has(n): return 0
	return 5

## il Ritmo di Stanza e la lupa di Duster, in basso a sinistra
func _speciali() -> void:
	if e.id == "stanza" and (e.prep.size() > 0 or in_battaglia):
		var ro := Rect2(_p(62, 790), Vector2(340, 66) * _k())
		draw_style_box(Stile.scatola(Color(0, 0, 0, 0.62), Color("35b0a0"), 2, 8), ro)
		Stile.scrivi(self, Rect2(_p(70, 792), Vector2(120, 62) * _k()), "Ritmo %d" % e.ritmo(), int(25 * _k()), Color.WHITE, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 8)
		for j in mini(4, e.prep.size()): Stile.faccia_in(self, Stile.faccia_ab("stanza", e.prep[j].n, faccia_di("stanza", e.prep[j].n, "fuoco", e.prep[j].v)), Rect2(_p(192 + j * 52, 799), Vector2(48, 48) * _k()))
	elif e.id == "dusterg":
		var ro2 := Rect2(_p(62, 780), Vector2(250, 78) * _k())
		draw_style_box(Stile.scatola(Color(0, 0, 0, 0.62), Color("c81e64"), 2, 8), ro2)
		draw_texture_rect(Stile.tex("chip/nightshade_r.webp"), Rect2(_p(68, 785), Vector2(68, 68) * _k()), false, Color(0.4, 0.4, 0.4) if e.lupa_giu else Color.WHITE)
		Stile.scrivi(self, Rect2(_p(144, 783), Vector2(164, 36) * _k()), "Nightshade", int(23 * _k()), Color.WHITE, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 8)
		Stile.scrivi(self, Rect2(_p(144, 818), Vector2(164, 34) * _k()), "%d PF su %d, Attacco %d" % [maxi(0, e.lupa.hp if e.lupa != null and e.lupa.vivo else e.lupa_hp), e.lupa_max(), e.lupa_att()], int(19 * _k()), Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 7)

func _chi(x: Dictionary) -> String: return e.id
static func _faccia_ossa(g: String, n: int) -> int:
	for i in 6:
		if Dati.faccia(g, n, i)[0].begins_with("osso"): return i
	return 0
static func faccia_di(g: String, n: int, k: String, v: int) -> int:
	var b := -1
	for i in 6:
		var f := Dati.faccia(g, n, i)
		if f[0] == k and f[1] == v: return i
		if f[0] == k: b = i
	return b if b >= 0 else 5

func _slot(s: Dictionary, r: Rect2) -> void:
	if s.t == "dif" or s.get("n", 0) == 0:
		Stile.faccia_in(self, Stile.faccia("dif%d" % clampi(s.v, 0, 2)), r)
		if s.v > 2: _bollo(r, str(s.v))
		return
	var g: String = e.id
	if s.has("di") and in_battaglia and s.di is int and s.di != e.i and Plancia.nomi.size() > s.di: g = Plancia.nomi[s.di]
	if s.k == "canto":
		Stile.faccia_in(self, Stile.faccia_ab(g, s.n, clampi(s.v - 1, 0, 4) if s.v > 0 else 5), r)
		if s.v == 0: Stile.scrivi(self, Rect2(r.position + Vector2(0, r.size.y * 0.66), Vector2(r.size.x, r.size.y * 0.34)), "pausa", int(17 * _k()), Color.WHITE, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 7, Color.BLACK)
		return
	if s.k == "furia":
		Stile.faccia_in(self, Stile.faccia_ab("tantrum", clampi(e.furia_n, 1, 3), clampi(e.furia, 0, 5)), r)
		return
	Stile.faccia_in(self, Stile.faccia_ab(g, s.n, faccia_di(g, s.n, s.k, s.v)), r)
	if s.v != 0 and not (s.k in ["scam", "rush", "rip"]): _bollo(r, str(s.v))
static var nomi: Array = []

func _bollo(r: Rect2, t: String) -> void:
	var p := r.end - Vector2(9, 9) * _k()
	draw_circle(p, 13 * _k(), Stile.INCHIOSTRO, true, -1, true)
	Stile.scrivi(self, Rect2(p - Vector2(13, 12) * _k(), Vector2(26, 24) * _k()), t, int(20 * _k()), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 7)

func _croce(r: Rect2) -> void:
	var g := r.grow(-r.size.x * 0.2)
	draw_line(g.position, g.end, Color("d8402c"), 4 * _k(), true)
	draw_line(Vector2(g.end.x, g.position.y), Vector2(g.position.x, g.end.y), Color("d8402c"), 4 * _k(), true)

func _luce(k, r: Rect2) -> void:
	if scelti.has(k) and scelti[k] > 0:
		draw_style_box(Stile.scatola(Color(1, 0.9, 0.4, 0.18), Color("fff3b0"), maxi(2, int(6 * _k())), int(14 * _k()), 6), r.grow(5 * _k()))
		if scelti[k] > 1: _bollo(r, str(scelti[k]))
	elif luci.has(k):
		var a := 0.55 + 0.4 * sin(pulsa * 4.5)
		draw_style_box(Stile.scatola(Color(0, 0, 0, 0), Color(1, 0.8, 0.25, a), maxi(2, int(5 * _k())), int(14 * _k())), r.grow(5 * _k()))
	if consigli.has(k): draw_arc(r.get_center(), r.size.x * 0.82, 0, TAU, 32, Color("7dff8a"), 4 * _k(), true)

class_name Tavolo3D
extends Node3D
## Il tappeto di battaglia in 3D: gettoni sopra le pile di Punti Ferita, dadi che rotolano, Iniziativa, Fila.
## Le pedine restano ferme sul tavolo col loro orientamento.

signal toccato(che: String, v: int)       # "u" id dell'unità, "pos" posizione, "" vuoto

const PX := [192.0, 500.0, 802.0, 1112.0]
const PZ := [285.0, 585.0, 880.0, 1176.0]
const LARG := 16.0
const PROF := 14.19
const R := 1.06
const HP_H := 0.085

## tappeti di Undertow (terra e zattera): griglia più stretta e sei posizioni laterali
const UX := [432.0, 718.0, 1000.0, 1284.0]
const UZ := [434.0, 716.0, 995.0, 1280.0]
const ULATI := [Vector2(186, 571), Vector2(1532, 575), Vector2(186, 852), Vector2(1532, 857), Vector2(186, 1134), Vector2(1532, 1138)]
const ULARG := 17.2
const UPROF := 15.14
const UK := ULARG / 1700.0
static var terr := ""
static func larg() -> float: return LARG if terr == "" else ULARG
static func prof() -> float: return PROF if terr == "" else UPROF

var stuoia: MeshInstance3D
var sotto_st: MeshInstance3D
var radice_o: Node3D
var firma_o := ""
var camera: Camera3D
var bersaglio := Vector3(0.0, 0, 0.5)
var yaw := 0.0
var pitch := deg_to_rad(60.0)
var dist := 17.5
var tocco := ToccoMappa.new()
var nodi := {}                 # id -> {"n": Node3D, "pila": Node3D, "chip": MeshInstance3D, "hp", "pos", "firma"}
var radice_u: Node3D
var radice_i: Node3D
var radice_d: Node3D
var radice_e: Node3D
var radice_f: Node3D
var evid := {}                 # pos -> MeshInstance3D
var tempo := 0.0
var vel := 1.0
var attivo_id := -1
var anello: MeshInstance3D
var _mat := {}
var _mesh := {}
var _premuto := Vector2.ZERO
var _tasto := -1
var _trascina := false
var vista_libera := false
var luce: DirectionalLight3D

func _ready() -> void:
	var we := WorldEnvironment.new()
	var en := Environment.new()
	en.background_mode = Environment.BG_COLOR
	en.background_color = Color("0c1f24")
	en.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	en.ambient_light_color = Color("c9c2b0")
	en.ambient_light_energy = 0.62
	en.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = en
	add_child(we)
	luce = DirectionalLight3D.new()
	luce.light_color = Color("fff0d8")
	luce.light_energy = 0.42
	luce.rotation_degrees = Vector3(-60, 32, 0)
	luce.shadow_enabled = true
	luce.shadow_opacity = 0.55
	luce.shadow_blur = 1.5
	luce.directional_shadow_max_distance = 60
	add_child(luce)
	camera = Camera3D.new()
	camera.fov = 45
	camera.far = 200
	add_child(camera)
	# tavolo di cuoio e tappeto
	var t := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(90, 90)
	t.mesh = pm
	t.position.y = -0.14
	var m := materia(Stile.tex("ui/pelle.webp"), 0.95)
	m.uv1_scale = Vector3(7, 7, 1)
	m.albedo_color = Color("6d8a88")
	t.material_override = m
	add_child(t)
	var q := MeshInstance3D.new()
	var qm := PlaneMesh.new()
	qm.size = Vector2(LARG, PROF)
	q.mesh = qm
	var tm := materia(Stile.tex("mat/tappeto.webp"), 0.9, true)
	q.material_override = tm
	add_child(q)
	stuoia = q
	terr = ""
	var sp := MeshInstance3D.new()
	sotto_st = sp
	var bm := BoxMesh.new()
	bm.size = Vector3(LARG - 0.9, 0.12, PROF - 0.9)
	sp.mesh = bm
	sp.position.y = -0.07
	sp.material_override = tinta(Color("1a1512"))
	add_child(sp)
	for n in ["radice_u", "radice_i", "radice_d", "radice_e", "radice_f", "radice_o"]:
		var x := Node3D.new()
		add_child(x)
		set(n, x)
	anello = MeshInstance3D.new()
	var to := TorusMesh.new()
	to.inner_radius = 1.13
	to.outer_radius = 1.27
	to.rings = 48
	to.ring_segments = 8
	anello.mesh = to
	anello.material_override = luminoso(Color("ffd24a"), 0.95)
	anello.visible = false
	add_child(anello)
	centra()

# ------------------------------------------------------------------ materiali e forme
func materia(t: Texture2D, rug := 0.7, alfa := false) -> StandardMaterial3D:
	var k := "%s|%s" % [t.resource_path if t else "-", alfa]
	if _mat.has(k): return _mat[k]
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.roughness = rug
	m.metallic_specular = 0.15
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if alfa: m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	_mat[k] = m
	return m
func tinta(c: Color, rug := 0.6) -> StandardMaterial3D:
	var k := "c" + c.to_html()
	if _mat.has(k): return _mat[k]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rug
	m.metallic_specular = 0.2
	_mat[k] = m
	return m
func luminoso(c: Color, a: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(c, a)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func tappeto(t: String) -> void:
	if t == terr: return
	terr = t
	(stuoia.mesh as PlaneMesh).size = Vector2(larg(), prof())
	stuoia.material_override = materia(Stile.tex("mat/tappeto%s.webp" % ("" if t == "" else "_" + t)), 0.9, true)
	(sotto_st.mesh as BoxMesh).size = Vector3(larg() - 0.9, 0.12, prof() - 0.9)
	for k in nodi: nodi[k].n.position = punto(nodi[k].pos)
	if not vista_libera: _misura()

static func punto(pos: int) -> Vector3:
	if terr != "" or pos >= 16:
		var q = Vector2(UX[pos % 4], UZ[pos / 4]) if pos < 16 else ULATI[pos - 16]
		return Vector3(q.x * UK - ULARG / 2, 0, q.y * UK - UPROF / 2)
	return Vector3(PX[pos % 4] / 100.0 - LARG / 2, 0, PZ[pos / 4] / 100.0 - PROF / 2)

## disco con la faccia del gettone: un quadrato con la stampa tonda sopra un cilindro
func gettone(t: Texture2D, r: float, h := 0.12, bordo := Color("171310")) -> Node3D:
	var n := Node3D.new()
	var c := MeshInstance3D.new()
	c.mesh = cilindro(r, h)
	c.material_override = tinta(bordo)
	c.position.y = h / 2
	n.add_child(c)
	var f := MeshInstance3D.new()
	f.mesh = disco(r)
	f.material_override = materia(t, 0.65)
	f.position.y = h + 0.004
	n.add_child(f)
	return n
func cilindro(r: float, h: float) -> Mesh:
	var k := "cil%.3f_%.3f" % [r, h]
	if not _mesh.has(k):
		var m := CylinderMesh.new()
		m.top_radius = r
		m.bottom_radius = r
		m.height = h
		m.radial_segments = 40
		m.rings = 1
		_mesh[k] = m
	return _mesh[k]
func disco(r: float) -> Mesh:
	var k := "dis%.3f" % r
	if not _mesh.has(k):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var N := 48
		for i in N:
			var a := TAU * i / N
			var b := TAU * (i + 1) / N
			for q in [Vector2.ZERO, Vector2(cos(a), sin(a)), Vector2(cos(b), sin(b))]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(0.5, 0.5) + q * 0.497)
				st.add_vertex(Vector3(q.x * r, 0, q.y * r))
		st.generate_tangents()
		_mesh[k] = st.commit()
	return _mesh[k]

## cubo con sei facce prese dai fogli dei dadi: facce = [[texture, Rect2] x 6]
func cubo(facce: Array, l: float) -> MeshInstance3D:
	var am := ArrayMesh.new()
	var N := [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]
	for i in 6:
		var n: Vector3 = N[i]
		var u := Vector3.RIGHT if absf(n.y) > 0.5 else Vector3.UP.cross(n)
		var v := n.cross(u)
		var t: Texture2D = facce[i][0]
		var rr: Rect2 = facce[i][1]
		var ts := t.get_size()
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in [[-1, 1], [1, 1], [1, -1], [-1, 1], [1, -1], [-1, -1]]:
			st.set_normal(n)
			var uv := (rr.position + rr.size * Vector2(q[0] * 0.475 + 0.5, 0.5 - q[1] * 0.475)) / ts
			st.set_uv(uv)
			st.add_vertex((n + u * q[0] + v * q[1]) * l / 2)
		st.commit(am)
		am.surface_set_material(i, materia(t, 0.55))
	var m := MeshInstance3D.new()
	m.mesh = am
	return m
## rotazione che porta in alto la faccia i
static func base_faccia(i: int) -> Basis:
	match i:
		1: return Basis(Vector3.RIGHT, PI)
		2: return Basis(Vector3.BACK, PI / 2)
		3: return Basis(Vector3.BACK, -PI / 2)
		4: return Basis(Vector3.RIGHT, -PI / 2)
		5: return Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.BACK, 0)
	return Basis.IDENTITY
## fa sì che la figura sia dritta per chi guarda dal lato vicino
static func base_dritta(i: int) -> Basis:
	var b := base_faccia(i)
	# direzione "in su" della figura sulla faccia i
	var N := [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]
	var n: Vector3 = N[i]
	var u := Vector3.RIGHT if absf(n.y) > 0.5 else Vector3.UP.cross(n)
	var su := b * n.cross(u)
	var a := Vector2(su.x, su.z).angle_to(Vector2(0, -1))
	return Basis(Vector3.UP, -a) * b

# ------------------------------------------------------------------ unità
func svuota() -> void:
	firma_o = ""
	for r in [radice_u, radice_i, radice_d, radice_e, radice_f, radice_o]:
		for c in r.get_children(): c.queue_free()
	nodi.clear()
	anello.visible = false
	evidenzia({})

func _texture_u(u: Unita) -> Texture2D:
	if u.coperto: return Stile.tex("chip/p%d.webp" % (1 if u.b.get("pt", 1) <= 1 else (5 if u.b.pt <= 5 else 20)) if not u.b.get("tipo", "") in ["krelln", "mech"] else ("chip/pk3.webp" if u.b.tipo == "krelln" else "chip/pm3.webp"))
	if u.lato == "t": return Stile.nemico_tex("%s_r" % (u.dado_t if u.dado_t == "nobulous" else "abominio"))
	if u.e: return Stile.eroe_tex(u.e.id, u.e.piu)
	if u.b.has("id"): return Stile.nemico_tex(u.b.id)
	if u.chip != "" and Stile.tex("chip/%s.webp" % u.chip): return Stile.tex("chip/%s.webp" % u.chip)
	return Stile.tex("chip/figura.webp")

func _hp(u: Unita) -> int: return maxi(0, u.e.hp if u.e else u.hp)

func sincronizza(b: Battaglia, anima := true) -> void:
	tappeto(b.terreno)
	_oggetti(b)
	var vivi := {}
	for u in b.unita:
		if not u.vivo or u.pos < 0: continue
		vivi[u.id] = true
		if not nodi.has(u.id): _crea(u)
		var d: Dictionary = nodi[u.id]
		if d.pos != u.pos:
			d.pos = u.pos
			d.n.position = punto(u.pos)
		if d.get("cop", false) != u.coperto or d.get("idn", "") != u.b.get("id", ""):
			d.cop = u.coperto
			d.idn = u.b.get("id", "")
			(d.chip.get_child(1) as MeshInstance3D).material_override = materia(_texture_u(u), 0.65)
		_pila(u, d)
		_contorno(u, d)
	for k in nodi.keys():
		if not vivi.has(k):
			if not nodi[k].get("via", false): nodi[k].n.queue_free()
			nodi.erase(k)
	_iniziativa(b)
	_fila(b)
	if b.attuale and nodi.has(b.attuale.id): segna(b.attuale.id)

## pezzi di zattera rotti, dadi Bottino e bombe
func _oggetti(b: Battaglia) -> void:
	var f := str([b.terreno, b.relitti.keys(), b.dadi_bott, b.bombe])
	if f == firma_o: return
	firma_o = f
	for c in radice_o.get_children(): c.free()
	var k := 0
	for q in b.relitti:
		k += 1
		var g := gettone(Stile.tex("chip/relitto%d.webp" % (1 + (k - 1) % 4)), 1.33, 0.03, Color("2a2a20"))
		g.position = punto(q)
		radice_o.add_child(g)
	for q in b.dadi_bott:
		var fb := Stile.faccia("bott4")
		var c1 := cubo([fb, fb, fb, fb, fb, fb], 0.62)
		c1.position = punto(q) + Vector3(-0.85, 0.34, -0.85)
		radice_o.add_child(c1)
	for z in b.bombe:
		var fb2 := Stile.faccia("goblin_queen_bomba%d" % z.n)
		var c2 := cubo([fb2, fb2, fb2, fb2, fb2, fb2], 0.7)
		c2.position = punto(z.pos) + Vector3(0.9, 0.36, -0.9)
		radice_o.add_child(c2)

func _crea(u: Unita) -> void:
	var n := Node3D.new()
	radice_u.add_child(n)
	n.position = punto(u.pos)
	var pila := Node3D.new()
	n.add_child(pila)
	var ch := gettone(_texture_u(u), R, 0.13, Stile.colore(u.e.id).darkened(0.45) if u.e else Color("171310"))
	n.add_child(ch)
	var con := Node3D.new()
	n.add_child(con)
	nodi[u.id] = {"n": n, "pila": pila, "chip": ch, "con": con, "hp": -1, "buff": -1, "pos": u.pos, "firma": "", "piu": u.e.piu if u.e else false}

func _pila(u: Unita, d: Dictionary) -> void:
	var h := 1 if u.coperto else mini(_hp(u), 24)
	var bf: int = u.e.buff_tot() if u.e else 0
	if u.e and d.piu != u.e.piu:
		d.piu = u.e.piu
		(d.chip.get_child(1) as MeshInstance3D).material_override = materia(_texture_u(u), 0.65)
	if d.hp == h and d.buff == bf: return
	d.hp = h
	d.buff = bf
	for c in d.pila.get_children(): c.free()
	for k in h + bf:
		var c := MeshInstance3D.new()
		c.mesh = cilindro(R * 0.97, HP_H * 0.9)
		c.material_override = tinta(Color("a81e18") if k < h else Color("2f7fb0"), 0.5)
		c.position = Vector3(sin(k * 2.4) * 0.018, HP_H * (k + 0.5), cos(k * 1.7) * 0.018)
		d.pila.add_child(c)
		var g := MeshInstance3D.new()
		g.mesh = cilindro(R * 0.975, HP_H * 0.28)
		g.material_override = tinta(Color("d9cdb4"), 0.6)
		g.position = c.position
		d.pila.add_child(g)
	d.chip.position.y = HP_H * (h + bf)

## dadi Difesa ed effetti appoggiati attorno al gettone
func _contorno(u: Unita, d: Dictionary) -> void:
	var l := []
	for v in u.difese: l.append(["dif%d" % clampi(v, 0, 2)])
	if u.e:
		for s in u.e.attivi + u.e.bloccati:
			if s.k == "dif" or s.k == "difa": l.append(["dif%d" % clampi(s.v, 0, 2)])
	for k in u.eff:
		var f: String = {"veleno": "v%d" % clampi(int(u.eff[k]), 1, 3), "debole": "d%d" % clampi(int(u.eff[k]), 1, 2), "stordito": "s", "sangue": "e_sangue", "disabile": "e_disabile", "terrore": "e_terrore", "scherno": "e_scherno", "volo": "e_volo", "intoccabile": "e_intoccabile", "argento": "mulmesh_argento", "rovente": "volkesh_scaglie", "incendiato": "volkesh_incendia", "fermo": "barnacle_avvolgi", "perla": "e_terrore"}.get(k, "")
		if f != "": l.append([f])
		if k == "preda": l.append(["dusterg", 14])
	for a in u.azz: if a is Dictionary and a.has("di") and Plancia.nomi.size() > a.di: l.append([Plancia.nomi[a.di], a.n])
	var firma := str(l)
	if firma == d.firma: return
	d.firma = firma
	for c in d.con.get_children(): c.free()
	for k in l.size():
		var fa := Stile.faccia(l[k][0]) if l[k].size() == 1 else Stile.faccia_ab(l[k][0], l[k][1], 5)
		var c := cubo([fa, fa, fa, fa, fa, fa], 0.46)
		var a := deg_to_rad(62 - k * 27)
		c.position = Vector3(cos(a) * (R + 0.30), 0.23, sin(a) * (R + 0.30))
		d.con.add_child(c)

func _iniziativa(b: Battaglia) -> void:
	for c in radice_i.get_children(): c.free()
	var l = b.ini.filter(func(u): return u.vivo and (u.pos >= 0 or u.lato == "t"))
	var n = l.size()
	if n == 0: return
	if terr != "":
		var pu := minf(1.12, 10.6 / n)
		for k in n:
			var w: Unita = l[k]
			var gg := gettone(_texture_u(w), minf(0.50, pu * 0.46), 0.08, Color("ffd24a") if w == b.attuale else Color("171310"))
			gg.position = Vector3(3.6 + pu * k - ULARG / 2, 0, 138 * UK - UPROF / 2)
			if w == b.attuale: gg.scale = Vector3(1.3, 1.3, 1.3)
			radice_i.add_child(gg)
		return
	var passo := minf(1.12, 10.3 / n)
	for k in n:
		var u: Unita = l[k]
		var z = 2.45 + passo * k - PROF / 2
		var g := gettone(_texture_u(u), minf(0.50, passo * 0.46), 0.08, Color("ffd24a") if u == b.attuale else Color("171310"))
		g.position = Vector3(14.21 - LARG / 2, 0, z)
		if u == b.attuale:
			g.position.x -= 0.9
			g.scale = Vector3(1.35, 1.35, 1.35)
		radice_i.add_child(g)

func _fila(b: Battaglia) -> void:
	for c in radice_f.get_children(): c.free()
	for k in b.fila.size():
		var g := gettone(Stile.nemico_tex(b.fila[k].id), 0.62, 0.1)
		g.position = Vector3(-7.2 + k * 1.36, -0.13, -prof() / 2 - 0.95)
		radice_f.add_child(g)

func segna(id: int) -> void:
	attivo_id = id
	anello.visible = nodi.has(id)

func evidenzia(l: Dictionary) -> void:
	for k in evid: evid[k].queue_free()
	evid = {}
	for q in l:
		var m := MeshInstance3D.new()
		var to := TorusMesh.new()
		to.inner_radius = 0.98
		to.outer_radius = 1.32
		to.rings = 40
		to.ring_segments = 6
		m.mesh = to
		m.scale.y = 0.35
		m.material_override = luminoso(l[q], 0.85)
		m.position = punto(q) + Vector3(0, 0.05, 0)
		add_child(m)
		evid[q] = m

func _process(d: float) -> void:
	tempo += d
	for q in evid:
		var s := 1.0 + 0.05 * sin(tempo * 5.0 + q)
		evid[q].scale = Vector3(s, 0.35, s)
	if anello.visible and nodi.has(attivo_id):
		anello.position = nodi[attivo_id].n.position + Vector3(0, 0.06, 0)
		anello.scale = Vector3(1, 0.5, 1) * (1.0 + 0.02 * sin(tempo * 3.0))

# ------------------------------------------------------------------ animazioni
func quota(id: int) -> Vector3:
	if not nodi.has(id): return Vector3.ZERO
	return nodi[id].n.position + Vector3(0, nodi[id].chip.position.y + 0.3, 0)

func muovi(id: int, a: int, t := 0.45) -> Tween:
	if not nodi.has(id): return null
	var d: Dictionary = nodi[id]
	d.pos = a
	var da: Vector3 = d.n.position
	var fin := punto(a)
	Suoni.fai("chip")
	var tw := create_tween()
	tw.tween_method(func(x: float):
		if is_instance_valid(d.n): d.n.position = da.lerp(fin, x) + Vector3(0, sin(x * PI) * 0.7, 0), 0.0, 1.0, t).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tw

func entra(id: int, t := 0.4) -> void:
	if not nodi.has(id): return
	var n: Node3D = nodi[id].n
	var y := n.position.y
	n.position.y = 4.0
	Suoni.fai("chip")
	create_tween().tween_property(n, "position:y", y, t).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func slancio(id: int, verso: int, t := 0.28) -> void:
	if not nodi.has(id) or not nodi.has(verso): return
	var n: Node3D = nodi[id].n
	var o := punto(nodi[id].pos)
	var v := (punto(nodi[verso].pos) - o).normalized()
	var tw := create_tween()
	tw.tween_property(n, "position", o + v * 0.75 + Vector3(0, 0.25, 0), t * 0.45).set_ease(Tween.EASE_IN)
	tw.tween_property(n, "position", o, t * 0.55)

func scuoti(id: int, t := 0.3) -> void:
	if not nodi.has(id): return
	var n: Node3D = nodi[id].n
	var o := punto(nodi[id].pos)
	var tw := create_tween()
	for k in 4: tw.tween_property(n, "position", o + Vector3(0.13 * (1 if k % 2 == 0 else -1), 0, 0), t / 5)
	tw.tween_property(n, "position", o, t / 5)

func togli(id: int, t := 0.45) -> void:
	if not nodi.has(id): return
	var d: Dictionary = nodi[id]
	nodi.erase(id)
	if attivo_id == id: anello.visible = false
	var n: Node3D = d.n
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(n, "position", n.position + Vector3(-1.2, 1.6, -2.0), t)
	tw.tween_property(n, "rotation:z", 1.2, t)
	tw.tween_property(n, "scale", Vector3(0.05, 0.05, 0.05), t)
	tw.chain().tween_callback(n.queue_free)

func scoppio(p: Vector3, col: Color, n := 14, forza := 2.2) -> void:
	var mm := tinta(col, 0.9)
	for k in n:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3.ONE * randf_range(0.06, 0.16)
		m.mesh = b
		m.material_override = mm
		m.position = p
		radice_e.add_child(m)
		var a := randf() * TAU
		var v := Vector3(cos(a) * randf() * forza, randf_range(0.6, 1.6) * forza * 0.6, sin(a) * randf() * forza)
		var tw := create_tween()
		tw.tween_method(func(x: float):
			if is_instance_valid(m):
				m.position = p + v * x - Vector3(0, 4.0 * x * x, 0)
				m.scale = Vector3.ONE * (1.0 - x * 0.8), 0.0, 1.0, 0.55)
		tw.tween_callback(m.queue_free)

func colpo_da_a(a: int, b: int, col := Color("f4d06a"), t := 0.22) -> void:
	if not nodi.has(a) or not nodi.has(b): return
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.14
	s.height = 0.28
	m.mesh = s
	m.material_override = luminoso(col, 1.0)
	radice_e.add_child(m)
	var p := quota(a)
	var q := quota(b)
	var tw := create_tween()
	tw.tween_method(func(x: float):
		if is_instance_valid(m): m.position = p.lerp(q, x) + Vector3(0, sin(x * PI) * 1.1, 0), 0.0, 1.0, t)
	tw.tween_callback(m.queue_free)

## fa rotolare i dadi sul bordo del tavolo. dadi: [[facce, indice], ...]. Restituisce la durata.
func tira(dadi: Array, lato := "g", t := 0.8) -> float:
	pulisci_dadi()
	var n := dadi.size()
	if n == 0: return 0.0
	Suoni.fai("dadi")
	var perf := mini(n, 9)
	for k in n:
		var c := cubo(dadi[k][0], 0.86)
		radice_d.add_child(c)
		var riga := k / 9
		var nr := mini(9, n - riga * 9)
		var x := -1.8 + (k % 9 - (nr - 1) / 2.0) * 1.18
		var fin := Vector3(x + randf_range(-0.06, 0.06), 0.30, prof() / 2 + 0.85 + riga * 1.0 + randf_range(-0.08, 0.08))
		var da := fin + Vector3(randf_range(-3, 3), 3.5, 4.5 if lato == "g" else -9.0)
		var gi := Basis(Vector3.UP, randf_range(-0.14, 0.14)) * base_dritta(dadi[k][1])
		var qf := gi.get_rotation_quaternion()
		var asse := Vector3(randf_range(0.5, 1), randf_range(-0.4, 0.4), randf_range(-0.8, 0.8)).normalized()
		var giri := randf_range(1.6, 2.6) * TAU * (-1 if lato == "g" else 1)
		c.position = da
		var tt := t * randf_range(0.75, 1.0)
		var tw := create_tween()
		tw.tween_method(func(z: float):
			if not is_instance_valid(c): return
			var o := 1.0 - pow(1.0 - z, 2.2)
			c.position = Vector3(lerpf(da.x, fin.x, o), fin.y + absf(cos(z * PI * 2.5)) * 2.6 * pow(1.0 - z, 1.6), lerpf(da.z, fin.z, o))
			c.quaternion = Quaternion(asse, giri * (1.0 - o)) * qf, 0.0, 1.0, tt)
	return t

func pulisci_dadi() -> void:
	for c in radice_d.get_children(): c.queue_free()

# ------------------------------------------------------------------ camera e tocco
func centra(alto := false) -> void:
	yaw = 0.0
	pitch = deg_to_rad(88.0 if alto else 61.0)
	vista_libera = false
	_misura()

func _misura() -> void:
	# inquadra tappeto, dadi e Fila qualunque sia la forma della finestra
	var v := get_viewport()
	var s := Vector2(16, 12) if v == null else v.get_visible_rect().size
	var asp := s.x / maxf(1.0, s.y)
	bersaglio = Vector3(0, 0, 0.35)
	var tan_v := tan(deg_to_rad(22.5))
	var lx := larg() / 2 + 0.1
	var lz := prof() / 2
	var pt := [Vector3(-lx, 0, -lz - 1.2), Vector3(lx, 0, -lz - 1.2), Vector3(-lx, 0, lz + 1.8), Vector3(lx, 0, lz + 1.8)]
	var o := Vector3(0, sin(pitch), cos(pitch))
	var su := Vector3(0, cos(pitch), -sin(pitch))
	dist = 40.0
	for giro in 14:
		# estremi inquadrati (in frazioni di mezza finestra) dalla posizione attuale
		var mx := 0.0
		var alto_ := -9.0
		var basso := 9.0
		for q in pt:
			var w: Vector3 = q - bersaglio - o * dist
			var prof := -w.dot(o)
			mx = maxf(mx, absf(w.x) / (prof * tan_v * asp))
			var y := w.dot(su) / (prof * tan_v)
			alto_ = maxf(alto_, y)
			basso = minf(basso, y)
		dist *= lerpf(1.0, maxf(mx, (alto_ - basso) / 2.0) / 0.98, 0.8)
		bersaglio.z -= (alto_ + basso) / 2.0 * dist * tan_v / maxf(0.4, sin(pitch)) * 0.8
	aggiorna_camera()

func aggiorna_camera() -> void:
	dist = clampf(dist, 5.0, 45.0)
	pitch = clampf(pitch, deg_to_rad(18), deg_to_rad(89))
	var o := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
	camera.position = bersaglio + o
	camera.look_at(bersaglio, Vector3.UP)

func _sposta(delta: Vector2) -> void:
	var f := Vector3(-sin(yaw), 0, -cos(yaw))
	var dx := Vector3(cos(yaw), 0, -sin(yaw))
	var k := dist * 0.0012
	bersaglio += -dx * delta.x * k + f * delta.y * k / maxf(0.35, sin(pitch))
	bersaglio.x = clampf(bersaglio.x, -9, 9)
	bersaglio.z = clampf(bersaglio.z, -9, 10)

func ingresso(e: InputEvent) -> bool:
	var g := tocco.evento(e)
	if not g.is_empty():
		if g.dita >= 2 or (g.sposta as Vector2) != Vector2.ZERO:
			if g.dita >= 2 or tocco._mosso:
				vista_libera = true
				if g.dita >= 2:
					dist /= maxf(0.5, g.zoom)
					yaw += g.ruota
					pitch += g.inclina * 0.006
				_sposta(g.sposta if g.dita < 2 else Vector2(g.sposta.x, 0))
				aggiorna_camera()
		if g.clic: _clic(g.centro)
		return true
	if ToccoMappa.mouse_finto(e): return true
	if e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			if e.pressed:
				dist *= 0.92 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.08
				vista_libera = true
				aggiorna_camera()
			return true
		if e.pressed:
			_premuto = e.position
			_trascina = false
			_tasto = e.button_index
		else:
			if not _trascina and e.button_index == MOUSE_BUTTON_LEFT and _tasto == e.button_index: _clic(e.position)
			_tasto = -1
		return true
	if e is InputEventMouseMotion and _tasto >= 0:
		if e.position.distance_to(_premuto) > 6: _trascina = true
		if _trascina:
			vista_libera = true
			if _tasto == MOUSE_BUTTON_LEFT and not e.shift_pressed: _sposta(e.relative)
			else:
				yaw -= e.relative.x * 0.006
				pitch += e.relative.y * 0.006
			aggiorna_camera()
		return true
	if e is InputEventMagnifyGesture:
		dist /= e.factor
		vista_libera = true
		aggiorna_camera()
		return true
	if e is InputEventPanGesture:
		_sposta(-e.delta * 8.0)
		vista_libera = true
		aggiorna_camera()
		return true
	return false

func _clic(p: Vector2) -> void:
	var o := camera.project_ray_origin(p)
	var d := camera.project_ray_normal(p)
	if absf(d.y) < 0.001: return
	# prima i gettoni, all'altezza della loro pila
	var best := -1
	var bd := 1e9
	for id in nodi:
		var y: float = nodi[id].chip.position.y + 0.1
		for h in [y, y * 0.5]:
			var q: Vector3 = o + d * (-(o.y - h) / d.y)
			var dd := Vector2(q.x, q.z).distance_to(Vector2(nodi[id].n.position.x, nodi[id].n.position.z))
			if dd < R + 0.15 and dd < bd:
				bd = dd
				best = id
	if best >= 0:
		toccato.emit("u", best)
		return
	var q2: Vector3 = o + d * (-o.y / d.y)
	for k in (16 if terr == "" else 22):
		if Vector2(q2.x, q2.z).distance_to(Vector2(punto(k).x, punto(k).z)) < 1.45:
			toccato.emit("pos", k)
			return
	toccato.emit("", -1)

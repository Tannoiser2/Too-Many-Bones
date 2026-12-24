class_name IA
extends RefCounted
## Compagni del computer: decidono con valutazioni dei Danni attesi, della minaccia dei nemici e della salute del Gruppo.
## Le priorità di addestramento seguono i consigli delle schede ufficiali dei Gearloc, corrette con partite automatiche.

var p: Partita
var par := {}          # parametri di prova (tests/sim.gd)
var piano := {}        # mossa scelta dalla pianificazione: {"eroe", "pos", "bers", "stile"}
var prova := false     # copia usata per le prove: niente pianificazione
var budget := 700      # millisecondi per turno
var casuale := RandomNumberGenerator.new()

# ------------------------------------------------------------------ pianificazione
## Prova le mosse migliori su copie della battaglia, con dadi e mazzi rimescolati, e tiene quella che rende di più.
func pianifica(t: TurnoEroe) -> void:
	piano = {}
	if prova or budget <= 0 or p.batt == null: return
	var e := t.e
	var cand := _candidati(t)
	if cand.size() < 2: return
	var som := []
	var qua := []
	for c in cand:
		som.append(0.0)
		qua.append(0.0)
	var n := 0
	var t0 := Time.get_ticks_msec()
	var vivi := range(cand.size())
	while n < 60 and (Time.get_ticks_msec() - t0 < budget or n < 3) and vivi.size() > 1:
		var sm := casuale.randi()
		for k in vivi:
			var v: float = await _simula(t, cand[k], sm)
			som[k] += v
			qua[k] += v * v
		n += 1
		if p.ui and n % 2 == 0: await p.ui.evento("respiro", {})
		if n in [4, 8, 14, 24]:
			# scarta le mosse chiaramente peggiori
			vivi.sort_custom(func(a, b): return som[a] > som[b])
			vivi = vivi.slice(0, maxi(2, int(ceil(vivi.size() * 0.55))))
	var best: int = vivi[0]
	for k in vivi:
		if som[k] > som[best]: best = k
	piano = cand[best]
	piano["eroe"] = e.i
	piano["round"] = p.batt.round_n

func _candidati(t: TurnoEroe) -> Array:
	var e := t.e
	var pos := [[val_posizione(e, e.u.pos, 0) + 0.01, e.u.pos]]
	for o in t.opz_mosse(): pos.append([val_posizione(e, o.pos, o.costo), o.pos])
	pos.sort_custom(func(a, b): return a[0] > b[0])
	var ps := []
	for q in pos.slice(0, 3): ps.append(q[1])
	if not e.u.pos in ps: ps.append(e.u.pos)
	var r := []
	for q in ps:
		var l := bers_da(e, q)
		l.sort_custom(func(a, b): return val_danno(a, 3) > val_danno(b, 3))
		var stili := ["eq", "dif"] if l.size() > 0 else ["eq"]
		if l.is_empty(): r.append({"pos": q, "bers": -1, "stile": "eq"})
		for w in l.slice(0, 3 if q == ps[0] or l.size() < 3 else 2):
			for s in stili:
				if s == "dif" and w != l[0]: continue
				r.append({"pos": q, "bers": w.id, "stile": s})
			if w == l[0] and q == ps[0]: r.append({"pos": q, "bers": w.id, "stile": "att"})
	return r.slice(0, 11)

func _simula(t: TurnoEroe, c: Dictionary, sm: int) -> float:
	var b2 = copia(p.batt, sm)
	var p2 = b2.p
	var e2: Eroe = p2.eroi[t.e.i]
	p2.ia.piano = c.duplicate()
	p2.ia.piano["eroe"] = e2.i
	p2.ia.piano["round"] = b2.round_n
	var t2 := TurnoEroe.new(b2, e2)
	t2.gratis_mosse = t.gratis_mosse
	var r0 = b2.round_n
	await t2.corpo()
	await b2._passa(e2.u)
	await b2._turni()
	var giri := 0
	while b2.esito == "" and giri < 7:
		giri += 1
		await b2._round()
	var v := 0.0
	if b2.esito == "v": v += 10.0
	elif b2.esito == "": v += 2.0
	for z in p2.eroi:
		if z.u and z.u.vivo: v += 1.2 + 1.3 * float(z.hp) / z.max_hp()
	if b2.esito != "v":
		var tot := 0.0
		var ora := 0.0
		for w in p.batt.nemici(): tot += w.hp
		for w in b2.nemici(): ora += w.hp
		v += 3.0 * (1.0 - minf(1.0, ora / maxf(1.0, tot + 5.0 * p.batt.fila.size()))) - 0.3 * b2.fila.size()
	v -= (b2.round_n - r0) * 0.05
	_sciogli(b2)
	return v

func _sciogli(b: Battaglia) -> void:
	# rompe i riferimenti circolari, altrimenti le copie resterebbero in memoria
	var q = b.p
	for e in q.eroi:
		e.u = null
		e.lupa = null
		e.bers = null
	for u in b.unita + b.ini:
		u.e = null
		u.di_chi = null
		u.ferito_da = []
		u.attaccato_da = []
	b.unita = []
	b.ini = []
	b.dadi_t = []
	b.x = {}
	q.batt = null
	q.ia.p = null
	q.ia = null
	b.p = null

static func copia(b: Battaglia, sm: int) -> Battaglia:
	var p1 = b.p
	var q := Partita.new()
	q.cfg = p1.cfg.duplicate()
	q.cfg["posti"] = p1.cfg.posti.map(func(_z): return "ia")
	q.rng.seed = sm
	q.tiranno = p1.tiranno
	q.tappa = p1.tappa
	q.giorno = p1.giorno
	q.progressi = p1.progressi
	q.pile = p1.pile.duplicate(true)
	for k in q.pile: q.mescola(q.pile[k])
	q.sconfitti = p1.sconfitti.duplicate()
	q.fuori = p1.fuori.duplicate()
	q.maz_bott = p1.maz_bott.duplicate()
	q.mescola(q.maz_bott)
	q.sca_bott = p1.sca_bott.duplicate()
	q.maz_tes = p1.maz_tes.duplicate()
	q.persist = p1.persist.duplicate(true)
	q.ia = IA.new()
	q.ia.p = q
	q.ia.prova = true
	var mu := {}
	for e in p1.eroi:
		var n := Eroe.new()
		for k in ["id", "i", "d", "nome", "hp", "piu", "buff", "granate", "asce", "morti", "ko", "es_att", "es_dif", "mod_att", "furia", "furia_n", "dex", "mossa_gratis", "bp_usato", "ascia_usata", "tirato", "birra_turni", "bis", "lupa_hp", "lupa_giu", "artiglio", "nido", "intinta"]: n.set(k, e.get(k))
		for k in ["st", "ab", "attivi", "bloccati", "bp", "bottini", "tolti", "furia_usati", "usati_batt", "prep", "acqua_batt"]: n.set(k, e.get(k).duplicate(true))
		q.eroi.append(n)
	var c = Battaglia.new()
	c.p = q
	q.batt = c
	var tutte = b.unita.duplicate()
	for u in b.ini:
		if not u in tutte: tutte.append(u)
	for u in tutte:
		var w := Unita.new()
		for k in ["id", "lato", "nome", "b", "chip", "pos", "corsia", "hp", "hpmax", "att", "dif", "forma", "inerte", "tiranno", "trono", "richiami", "rinato", "ispirato", "mod_att", "trappola", "ignorati", "persi", "vivo", "senza_ini", "senza_conta", "fuori_conto", "dado_t", "coperto"]: w.set(k, u.get(k))
		w.eff = u.eff.duplicate(true)
		w.difese = u.difese.duplicate()
		w.azz = u.azz.duplicate(true)
		if u.e: w.e = q.eroi[u.e.i]
		if u.di_chi: w.di_chi = q.eroi[u.di_chi.i]
		mu[u] = w
	for u in b.unita: c.unita.append(mu[u])
	for u in b.ini: c.ini.append(mu[u])
	for e in p1.eroi:
		if e.u and mu.has(e.u): q.eroi[e.i].u = mu[e.u]
		if e.bers and mu.has(e.bers): q.eroi[e.i].bers = mu[e.bers]
		if e.lupa and mu.has(e.lupa): q.eroi[e.i].lupa = mu[e.lupa]
	c.x = b.x.duplicate()
	for k in ["alleato_u", "gol_u", "guardia", "masso", "amalgama", "alleato_bu"]:
		if c.x.has(k) and c.x[k] != null: c.x[k] = mu.get(b.x[k], b.x[k])
	for k in c.x:
		if c.x[k] is Array: c.x[k] = c.x[k].duplicate()
	c.terreno = b.terreno
	c.relitti = b.relitti.duplicate()
	c.dadi_bott = b.dadi_bott.duplicate()
	c.bombe = b.bombe.duplicate(true)
	for u in b.dadi_t: c.dadi_t.append(mu.get(u, u))
	c.fila = b.fila.duplicate(true)
	c.ix = b.ix
	c.round_n = b.round_n
	c.prossimo_id = b.prossimo_id
	c.primo_corsia1 = b.primo_corsia1
	c.sonica = b.sonica
	c.sconfitti_qui = b.sconfitti_qui.duplicate()
	c.tir_sconfitto = b.tir_sconfitto
	if b.tir and mu.has(b.tir): c.tir = mu[b.tir]
	for o in b.ordini_fine: c.ordini_fine.append([mu.get(o[0], o[0]) if not o[0] is String else o[0], o[1]])
	for r in b.rianimati: c.rianimati.append([q.eroi[r[0].i], r[1]])
	for e in b.coda_g: c.coda_g.append(q.eroi[e.i])
	for e in b.rimossi: c.rimossi.append(q.eroi[e.i])
	return c

func in_piano(e: Eroe) -> bool:
	return piano.get("eroe", -1) == e.i and p.batt != null and piano.get("round", -1) == p.batt.round_n

const CRESCITA := {
"boomer": ["hp", "att", "des", "hp", "att", "hp", "des", "att", "hp", "dif", "att", "des", "hp", "dif", "5", "13", "7", "14", "9", "6", "10", "15"],
"picket": ["des", "1", "2", "hp", "5", "des", "hp", "11", "12", "dif", "hp", "16", "des", "dif", "hp", "9", "13", "3"],
"patches": ["des", "hp", "hp", "1", "dif", "hp", "6", "des", "dif", "hp", "2", "7", "att", "des", "hp", "9", "5", "14", "3", "11", "16"],
"tantrum": ["hp", "des", "att", "hp", "att", "des", "hp", "att", "des", "hp", "att", "7", "dif", "hp", "2", "10", "11", "6", "9", "3", "15", "14"],
"stanza": ["des", "7", "att", "des", "hp", "13", "10", "des", "att", "hp", "3", "4", "dif", "hp", "14", "15", "des", "att", "hp"],
"dusterg": ["hp", "hp", "1", "des", "att", "5", "6", "hp", "14", "7", "att", "15", "16", "des", "12", "16", "12", "hp", "9", "16", "dif", "10", "11"]}

# scelta preferita negli Incontri: [1-2 Gearloc, 3-4 Gearloc]
const SCELTE := {"sp1": [0, 0], "sp2": [0, 0], "sp3": [0, 0], "sp4": [0, 1], "sp5": [1, 1], "sp6": [1, 1], "g1": [1, 1], "g2": [1, 1], "g3": [1, 1], "g4": [0, 0], "g5": [0, 0], "g6": [1, 1], "g7": [0, 0], "g8": [1, 1], "g9": [0, 0], "g11": [0, 0], "g12": [1, 1], "g13": [0, 0], "g14": [0, 0], "g15": [0, 0], "g16": [1, 1], "g17": [0, 0], "g18": [1, 1], "g19": [0, 0], "g20": [0, 0], "g21": [1, 1], "g22": [1, 1], "g23": [0, 1], "g24": [1, 0], "g26": [1, 1], "s1": [1, 1], "s2": [0, 0], "s3": [0, 0], "s4": [0, 0], "s5": [0, 0], "s6": [1, 1], "s7": [1, 1], "s8": [1, 1], "s9": [0, 0], "s10": [0, 0], "s11": [1, 1], "s12": [1, 1], "nom1": [0, 0], "drellen1": [1, 1], "re1": [0, 1], "gend2": [0, 1], "marrow2": [0, 1], "duster1": [1, 1], "duster3": [0, 0],
"usp1": [0, 0], "usp2": [1, 1], "usp3": [0, 0], "usp4": [1, 1], "usp5": [1, 1], "usp6": [0, 0], "usp7": [0, 0], "usp8": [0, 0], "usp9": [1, 1], "usp10": [1, 1], "usp11": [1, 1], "usp12": [1, 1], "usp14": [1, 1],
"u1": [1, 1], "u3": [1, 1], "u4": [0, 1], "u7": [0, 0], "u9": [1, 1], "u10": [1, 0], "u11": [0, 0], "u13": [0, 0], "u14": [1, 1], "u15": [1, 1], "u16": [1, 1], "u17": [1, 1], "u19": [1, 1], "u20": [1, 1], "u22": [0, 0], "u23": [1, 1], "u28": [1, 1],
"v1": [0, 0], "v2": [0, 0], "v3": [1, 1], "v4": [1, 1], "v6": [1, 1], "v7": [1, 1], "v8": [1, 1], "v9": [1, 1], "v11": [0, 0], "v12": [0, 0], "barn1": [1, 1], "volk2": [0, 0], "nob1": [1, 1], "nob2": [1, 1]}

func decidi(r: Dictionary) -> Array:
	var v := []
	if r.max > 1 or r.min == 0: return _molti(r)
	for k in r.opz.size(): v.append(voto(r, r.opz[k], k))
	var b := 0
	for k in v.size():
		if v[k] > v[b]: b = k
	return [b]

func eroe(r: Dictionary) -> Eroe: return p.eroi[r.chi] if r.chi >= 0 else p.eroi[p.capo()]

# ------------------------------------------------------------------ valutazioni di battaglia
func minaccia(w: Unita) -> float:
	if w.inerte: return 0.6
	var m := float(p.batt.dadi_att(w)) * (int(w.b.mira) if str(w.b.mira).is_valid_int() else 1)
	if w.b.get("att", 0) < 0: m += 1.0
	for a in w.b.ab:
		if w.eff.has("disabile"): break
		var q := 1.0 if a[2] == 0 else 0.4
		match a[0]:
			"veleno": m += a[1] * 1.0 * q * (int(w.b.mira) if str(w.b.mira).is_valid_int() else 1)
			"richiamo": m += 1.2 if w.richiami < a[1] else 0.0
			"dispetto", "corrosivo": m += 0.4
			"indebolisci", "stordisci": m += 0.7 * a[1] if a[0] == "indebolisci" else 1.0
			"ispira": m += 0.8
			"razzia", "sangue", "scossa", "branco", "cieco": m += 0.5
			"detona": m += 0.4
	if w.eff.has("stordito"): m *= 0.7
	if w.tiranno: m += 2.5
	if p.batt.x.has("guardia") and p.batt.x.guardia == w: m += 7.0
	return maxf(0.4, m)

func danno_eff(w: Unita, d: float, vero := false) -> float:
	if w.trono > 0: return minf(d, w.trono) * 0.8
	if not vero:
		if w.ha("pelle"): d -= maxi(0, w.val("pelle") - w.ignorati)
		d -= w.difesa_tot()
	if w.eff.has("argento") and not vero: return 0.0
	if w.b.get("id", "") == "drellen" and p.batt.nemici().filter(func(z): return z != w and z.b.get("tipo", "") == "palude").size() > 0: return 0.0
	d = maxf(0.0, d)
	if w.ha("schiva") and not vero: d *= 0.3
	if w.ha("tempra"): d = minf(maxf(0.0, 1.0 - w.persi), d)
	return minf(d, w.hp)

## quanto vale infliggere d Danni a w
func val_danno(w: Unita, d: float, vero := false) -> float:
	var e := danno_eff(w, d, vero)
	if e <= 0.0: return 0.0
	var m := minaccia(w)
	var v := (1.0 + m * 0.8) * e / maxf(1.0, w.hp)
	v += e * 0.25
	if e >= w.hp - 0.01: v += 1.2 + m * 0.6
	return v

func pericolo(e: Eroe) -> float:
	# Danni attesi contro questo Gearloc nel prossimo giro
	var t := 0.0
	var b = p.batt
	if b == null or e.u == null: return 0.0
	if b.x.get("guardia") != null and b.x.guardia.vivo and (Battaglia.adiac(e.u.pos, 5) or Battaglia.adiac(e.u.pos, 6)):
		t += 1.1 * b.ini.size() / (1.0 + b.gruppo().filter(func(g): return g != e.u and (Battaglia.adiac(g.pos, 5) or Battaglia.adiac(g.pos, 6))).size())
	for w in b.nemici():
		if w.inerte or w.eff.has("stordito"): continue
		if w.senza_ini and not w.fuori_conto: continue
		var d = b.dadi_att(w)
		if w.forma == "d":
			var n := float(b.gruppo().size())
			var q := 1.0 / n
			var ord = b._ordina(w, b.gruppo(), "f" if w.b.mira == "f" else "w")
			var quanti := int(w.b.mira) if str(w.b.mira).is_valid_int() else 1
			if ord.find(e.u) < quanti: q = 0.9
			else: q *= 0.3
			t += d * q
		else:
			var ds = Battaglia.dist(w.pos, e.u.pos)
			if ds <= 1: t += d
			elif ds <= 3: t += d * 0.5
	return t

func val_cura(c: Eroe, n: int) -> float:
	var g := mini(n, c.max_hp() - c.hp)
	if g <= 0: return -1.0
	var v := g * 0.7
	if c.hp <= 2: v += 2.0
	if p.batt and c.u and c.u.vivo and c.hp <= pericolo(c) - c.difesa(): v += 1.5
	return v

func bers_da(e: Eroe, q: int) -> Array:
	# bersagli possibili se fosse in posizione q
	var te := TurnoEroe.new(p.batt, e)
	var p0 := e.u.pos
	e.u.pos = q
	var l := te.bersagli()
	e.u.pos = p0
	return l

func dadi_utili(e: Eroe) -> Dictionary:
	return {"att": e.att_tot(p.batt.x.get("no_dado_att", false)), "dif": e.dif_disp()}

func val_posizione(e: Eroe, q: int, costo: int) -> float:
	var b = p.batt
	var dex := e.dex - costo
	if dex < 0: return -9.0
	var du := dadi_utili(e)
	var best := 0.0
	for w in bers_da(e, q):
		var n := mini(dex, du.att)
		var d := n * 1.0
		best = maxf(best, val_danno(w, d) + (0.4 if w.eff.has("scherno") else 0.0))
		if e.id == "picket" and e.ossa() >= 1: best += 0.15
	var v := best
	for bo in b.bombe:
		if bo.pos == q or Battaglia.adiac(bo.pos, q): v -= 1.5
	if b.x.get("frecce_pos", -1) == q: v += 0.6
	v += maxi(0, dex - du.att) * 0.35
	# vicinanza ai nemici: rischio
	var p0 := e.u.pos
	e.u.pos = q
	var per := pericolo(e) - e.difesa()
	e.u.pos = p0
	if per >= e.hp: v -= 1.2 if e.d.forma == "d" else 0.7
	v -= maxf(0.0, per) * (0.16 if e.d.forma == "d" else 0.05)
	if e.d.forma == "m" and best <= 0.0:
		var ds := 9
		for w in b.nemici():
			if not w.eff.has("volo"): ds = mini(ds, Battaglia.dist(q, w.pos))
		v -= ds * 0.18
		if e.hp <= 2: v += ds * 0.25
	return v

func voto(r: Dictionary, o: Dictionary, k: int) -> float:
	var e := eroe(r)
	match r.chiave:
		"turno": return _turno(e, o)
		"risolvi": return _risolvi(e, o)
		"bersaglio":
			if not o.has("u"): return 0.05
			var w := _u(o.u)
			if in_piano(e) and piano.bers == o.u: return 99.0
			return 0.1 + val_danno(w, mini(e.dex, e.att_tot())) + 0.05 * minaccia(w)
		"mira": return _mira(e, o, r.x.gr)
		"cura_chi": return val_cura(p.eroi[o.eroe], r.x.get("n", 2))
		"bers_danno": return val_danno(_u(o.u), r.x.get("n", 2), r.x.get("vero", false))
		"bers_effetto":
			var w2 := _u(o.u)
			var m := minaccia(w2)
			match r.x.k:
				"veleno":
					if w2.b.get("id", "") == "drellen": return -1.0
					return minf(w2.hp, r.x.v * 1.5) * 0.7 + m * 0.2 - w2.eff.get("veleno", 0)
				"stordito": return m * (0.2 if w2.eff.has("stordito") else 1.0) + w2.hp * 0.1
				"disabile": return -1.0 if w2.eff.has("disabile") else w2.b.ab.size() + m * 0.2 + w2.hp * 0.1
			return m + w2.hp * 0.1
		"a_chi":
			var c: Eroe = p.eroi[o.eroe]
			match r.x.k:
				"buff", "difa", "vita", "boost", "recu": return pericolo(c) - c.hp * 0.3 - c.difesa() * 0.5 + (0.4 if c == e else 0.0)
				"buffatt": return c.dado("des") + c.base("des") - c.att_tot() * 0.6 + (0.6 if c.id == "tantrum" else 0.0)
				"inter": return pericolo(c) - c.hp * 0.5
				"perma": return 6 - c.max_hp()
			return 0.0
		"rianima_chi": return p.eroi[o.eroe].att_tot()
		"piazza":
			var v := 0.0
			for w3 in p.batt.nemici():
				var ds = Battaglia.dist(o.pos, w3.pos)
				if e.d.forma == "m": v += (1.0 if ds == 1 else 0.0) * (0.6 if e.id != "patches" else 0.1) - ds * 0.02
				else: v += ds * 0.1
			return v
		"addestra": return _addestra(e, o)
		"incontro": return _incontro(r, o)
		"recupero": return _recupero(e, o, r.x)
		"tiranno":
			var margine: int = p.giorni_max() - p.giorno
			if p.campagna() and p.tappa < 2: return 1.0 if k == 0 else 0.0
			return (1.0 if margine <= par.get("margine", 1) else -1.0) if k == 0 else 0.0
		"sposta":
			var v2 := 0.0
			for w4 in p.batt.nemici():
				var d2 = Battaglia.dist(o.pos, w4.pos)
				if e.d.forma == "m" and not e.hp <= 1: v2 += (1.0 if d2 == 1 else 0.0) * val_danno(w4, 2)
				else: v2 += d2 * 0.1
			return v2
		"scambio":
			var w5 := _u(o.u)
			if w5.lato == "n": return 1.0 if r.x.get("doppio", false) else -0.5
			return val_cura(w5.e, 3) if r.x.get("doppio", false) and w5.e else 0.0
		"canzoni": return _canto(e, o)
		"scossa": return -float(CRESCITA[e.id].find(str(o.n)) < 6)
		"lab": return (1.0 if p.eroi.all(func(z): return z.hp >= z.max_hp()) and p.giorno >= 6 and p.np() >= 3 else -1.0) if k == 0 else 0.0
		"apnea": return (1.0 if e.hp - r.x.costo >= 4 else -1.0) if k == 0 else 0.0
		"apnea_quanto": return o.pr * (o.b + 1.4 * o.t)
		"arpioni": return 1.0 if o.n == mini(3, r.x.restano) else 0.0
		"bot_ancora": return (1.0 if r.x.giro < 2 else -1.0) if k == 0 else 0.0
		"tifone":
			match o.a:
				"ab": return 1.0
				"hp": return 0.9 if p.eroi[o.e].hp > 3 else 0.2
			return 1.6 - _val_bott(o.b)
		"scambia_bott", "catapulta":
			if k == 0: return 0.0
			return 0.8 - _val_bott(o.b) if o.has("b") else -1.0
		"falo":
			if o.has("lupa"): return minf(r.x.n, e.lupa_max() - e.lupa_hp) * 0.6
			return val_cura(p.eroi[o.eroe], r.x.n)
		"gadget": return {"cura": 1.0 if e.hp <= 2 else 0.1, "danno": 0.6, "muovi": 0.0}[o.g]
		"doppio", "risposta": return 1.0 - k * 0.1 if not (r.chiave == "risposta" and k == r.opz.size() - 1) else -1.0
		"togli":
			return -o.s.v * (1.5 if o.s.k in ["difa", "buff", "duro", "fumo"] else 1.0)
		"limita": return {"att": 1.0, "dif": 1.2, "des": -1.0, "hp": 0.2}[o.s] - e.dado(o.s)
		"pareggio":
			var c2 := _u(o.u)
			return (c2.e.difesa() if c2.e else 0) + (1.0 if c2.e and (c2.e.att_k("rip") > 0 or c2.e.att_k("duro") > 0) else 0.0)
		"strada":
			var v3 := 0.0
			for g in p.batt.gruppo():
				if Battaglia.adiac(o.pos, g.pos): v3 += 0.5 if g.forma == "m" else -0.7
			return v3
		"alleato": return 1.0 + val_danno(_u(o.u), 2.5) if o.has("u") else 0.0
		"bluff_chi": return 0.3 if _u(o.u).lato == "n" else 0.0
		"bluff_dove": return float(o.pos / 4) * -1.0
		"rilancia": return 1.0 if o.testo.contains("Ossa") else 0.0
		"recupera_dado": return 1.0 if o.has("n") else 0.5
		"dado_extra": return _val_dado(e, o, {"att": 0, "dif": 0})
		"consumabile": return {"boomer": {12: 1.2, 16: 1.0}, "picket": {4: 0.5, 8: 1.0}, "patches": {4: 1.0, 8: 1.1, 12: 0.8 if e.ab[11].dove != "fuori" else 0.1}, "tantrum": {8: 1.0, 12: 0.8}, "stanza": {12: 0.8, 16: 1.0}, "dusterg": {4: 0.8, 8: 1.0}}[e.id].get(o.n, 0.0)
		"scarta_bottino": return -_val_bott(o.b)
		"cedi": return -_val_bott(o.b)
		"tieni_bottino": return _val_bott(o.b)
		"assegna", "dai_a":
			var c3: Eroe = p.eroi[o.eroe]
			return 4 - c3.peso() + (0.5 if c3.id == "patches" else 0.0)
		"esplora_pila": return o.pt * (1.0 if p.np() * p.giorno >= o.pt else -1.0)
		"esplora_scelta":
			var n := Dati.nemico(o.nem)
			var forte: float = n.hp + 1.5 * maxi(n.att, 2 if n.att < 0 else 0) + n.dif + 2 * n.ab.size()
			var media := {1: 6.5, 5: 14.0, 20: 24.0}
			return (media.get(n.pt, 10.0) - forte) * (1.0 if k == 0 else -1.0)
		"intuito": return _intuito(r, o)
		"tiratore", "campione", "scassinatore", "mano", "perde":
			var c4: Eroe = p.eroi[o.eroe]
			match r.chiave:
				"tiratore": return c4.att_tot()
				"campione": return c4.hp + 2 * c4.att_tot() + c4.dif_tot()
				"mano": return -c4.st.hp
			return c4.hp
		"ordine": return p.eroi[o.eroe].hp + p.eroi[o.eroe].dif_tot() * 2 + p.eroi[o.eroe].att_tot()
		"quanti_dadi": return 1.0 if k == 1 or r.opz.size() == 1 else 0.0
		"ceppo": return 1.0 if k == 2 else 0.0
		"corsa": return 1.0 if k == mini(3, r.opz.size() - 1) else 0.0
		"corsa_dado": return 1.0 if o.k[0] == "d" else 0.0
		"barili": return 1.0 if k == mini(p.np(), 4) - 1 else 0.0
		"vecchina": return 1.0 if k == mini(3, r.opz.size() - 1) else 0.0
		"freccette": return [1.0, 0.9, 0.8, 0.5, 0.7][k]
		"esplosivo":
			var g2: Dictionary = r.x.griglia
			var v4 := 0.0
			v4 += mini(3, g2.get(o.pos, 0))
			for q in Battaglia.vicini(o.pos): v4 += 0.5 * mini(1, g2.get(q, 0))
			return v4
		"bestiola":
			var pr := prob_almeno(o.n, o.hp)
			return pr * o.hp
		"coltello": return 0.5 if k > 0 else 0.0
		"mappa": return 0.5 if k == 0 else 0.0
		"mappa_scelta": return 1.0 if not o.inc in ["g21", "g22", "g18", "g12"] else 0.0
		"scoiattolo": return 1.0 if k == 1 else 0.0
		"razzo":
			var pt: int = r.x.pt
			var bene: bool = (pt >= 5 and pt - 3 < 5) or (pt >= 20 and pt - 3 < 20) or pt % 5 >= 3
			return (1.0 if bene else -1.0) if k == 0 else 0.0
		"spiriti", "aiuto_add", "aiuto_scasso", "occhiali": return 1.0 - k
		"ingredienti": return 1.0 if k == (0 if p.giorno < 5 else 1) else 0.0
		"tipo_serratura": return [1.0, 0.9, 0.8][k]
	return -k * 0.01

func _u(i: int) -> Unita:
	for w in p.batt.unita:
		if w.id == i: return w
	return null

static func prob_almeno(dadi: int, n: int) -> float:
	var d := {0: 1.0}
	for q in dadi:
		var nd := {}
		for s in d:
			for f in [[0, 1.0 / 6], [1, 4.0 / 6], [2, 1.0 / 6]]: nd[s + f[0]] = nd.get(s + f[0], 0.0) + d[s] * f[1]
		d = nd
	var t := 0.0
	for s in d:
		if s >= n: t += d[s]
	return t

# ------------------------------------------------------------------ turno
func _turno(e: Eroe, o: Dictionary) -> float:
	match o.a:
		"fine": return 0.0
		"lancia": return 1.0 + val_posizione(e, e.u.pos, 0) * 0.001
		"muovi":
			if in_piano(e):
				if e.u.pos == piano.pos: return -1.0
				return 50.0 if o.pos == piano.pos else -1.0
			var v := val_posizione(e, o.pos, o.costo) - val_posizione(e, e.u.pos, 0)
			return 2.0 + v if v > 0.15 + 0.05 * o.passi else -1.0
	return _libera(e, o)

## quanto vale una sezione di una canzone, adesso
func _val_canto(e: Eroe, n: int, sez: int) -> float:
	if sez < 1 or sez > Dati.CANZONI[n].size(): return 0.0
	var b := p.batt
	var c: Array = Dati.CANZONI[n][sez - 1]
	var v: int = c[1]
	var nem := b.nemici().filter(func(w): return not w.inerte)
	var am := b.eroi_vivi()
	var bl := bers_da(e, e.u.pos)
	match c[0]:
		"mov": return 0.15 * v
		"des": return 0.75 * v if c[2] == "S" else 0.55 * v * am.size()
		"ossa": return 0.35 if c[2] == "S" else 0.3 * am.size()
		"frena": return 0.12 * v * nem.filter(func(w): return w.forma == "m").size()
		"danno":
			var t := 0.0
			if c[2] == "T":
				for w in bl: t = maxf(t, val_danno(w, v, true))
				return t
			for w in nem: t += val_danno(w, v, true)
			if c[2] == "A":
				for z in am: t -= 0.5 if z.hp > 2 else 2.5
			return t
		"cura":
			var t2 := 0.0
			for z in am: t2 += maxf(0.0, val_cura(z, v))
			if c[2] == "A":
				for w in nem: t2 -= 0.3 * mini(v, w.hpmax - w.hp)
			return t2
		"rian": return 3.0 * v if p.eroi.any(func(z): return z.ko) else 0.0
		"disab", "stord":
			var t3 := 0.0
			for w in bl:
				if w.lato == "n" and w.b.get("pt", 0) in [1, 3, 5] and w.b.pt <= v and w.b.get("tipo", "") != "mech" : t3 = maxf(t3, minaccia(w) * (0.6 if c[0] == "stord" else 0.3))
			return t3
		"trance":
			var t4 := 0.0
			for w in nem:
				if w.b.get("pt", 0) in range(1, v + 1) and nem.size() > 1: t4 = maxf(t4, b.dadi_att(w) * 0.8)
			return t4
		"buff": return 0.7 * v if c[2] == "S" else 0.6 * v * am.size()
		"dif": return 0.6
		"bis": return 2.0
		"ferma": return 0.4 if b.fila.size() > 0 else 0.0
		"scarica": return 0.0 if b.fila.is_empty() else 0.3
		"inciampa": return 0.15 * v * nem.size() - (0.3 if c[2] == "A" else 0.0)
	return 0.1

func _canto(e: Eroe, o: Dictionary) -> float:
	var costo := 0.5 if e.dex <= 2 else 0.35
	match o.c:
		"fine": return 0.0
		"basta": return 0.05
		"pausa": return 0.12 + 0.1 * _val_canto(e, o.n, 1)
		"avanza": return _val_canto(e, o.n, o.s.v + 1) + 0.25 * _val_canto(e, o.n, o.s.v + 2) + 0.1 - costo
		"attacco": return 0.8 * _val_canto(e, o.n, 1) + 0.35 * _val_canto(e, o.n, 2) + 0.15 * _val_canto(e, o.n, 3) - costo
		"nuova":
			var perde := 0.0
			for z in e.prep: if z.n == o.n: perde = 0.3 * z.v
			return 0.8 * _val_canto(e, o.n, 1) + 0.35 * _val_canto(e, o.n, 2) + 0.15 * _val_canto(e, o.n, 3) - costo - perde
	return 0.0

func _libera(e: Eroe, o: Dictionary) -> float:
	match o.a:
		"attivo_u":
			match o.s.k:
				"nebbia": return 2.4 if e.tirato and pericolo(e) - e.difesa() >= maxi(2, e.hp - 1) else -1.0
				"intinta": return 2.6 if e.dex >= 1 and bers_da(e, e.u.pos).any(func(w): return w.lato == "n" and w.hp >= 3 and w.b.get("tipo", "") != "mech") else -1.0
				"preda": return 1.8
				"feroce": return 3.0
			return -1.0
		"raccogli": return 2.3
		"piastra": return 2.6
		"entra_lab": return 9.0
		"pannello": return 1.2 if e.dex >= 3 else -1.0
		"scaglia_ab": return 2.4
		"ripara_r": return 1.6 if p.batt.relitti.size() >= 4 else -1.0
		"tuffo": return 9.0
		"libera", "attivo":
			if o.a == "attivo" and o.s.k == "rush":
				# Carica: solo per raggiungere un nemico
				if not e.tirato and bers_da(e, e.u.pos).is_empty() and e.hp > 2: return 1.6
			return -1.0
		"ascia": return 2.5
		"morti": return 3.0 if e.max_hp() - e.hp >= e.morti or e.hp <= 2 else -1.0
		"furia":
			if e.furia_n == 1: return -1.0
			if e.furia_n == 2: return val_cura(e, e.furia) - 1.5
			return val_danno(e.bers, 2) - 0.8
		"esegui": return 4.0 + val_danno(_u(o.u), 99, true)
		"avanza": return 3.0
		"bott":
			var fer := e.max_hp() - e.hp
			match o.b.id:
				"scarponi": return -1.0
				"caviale": return 2.2 if p.batt.round_n == 1 and fer >= 1 else -1.0
				"fili": return 2.0 if p.batt.round_n == 1 and (p.batt.tir != null or p.batt.nemici().size() >= 3) else -1.0
				"banane": return 1.9 if fer >= mini(5, p.batt.round_n) and e.hp <= 2 else -1.0
				"kelp": return 2.1 if e.hp <= 1 and fer >= 2 else -1.0
				"unguento": return 1.9 if e.hp <= 2 and o.b.get("pf", 0) >= 2 else -1.0
				"mirtilli": return 1.9 if (fer >= 3 and e.hp <= 2) or p.batt.eroi_vivi().any(func(z): return z != e and z.hp <= 2 and Battaglia.adiac(z.u.pos, e.u.pos) and z.max_hp() - z.hp >= 3) else -1.0
				"desquamatore": return 1.4 if pericolo(e) - e.difesa() >= e.hp else -1.0
				"lancia", "lama": return 1.6
				"arpione": return 1.7 if p.batt.nemici().any(func(w): return w.b.get("tipo", "") == "krelln") else -1.0
				"rete": return 1.9 if p.batt.nemici().any(func(w): return w.b.get("pt", 0) == 5 and w.hp >= 4) and p.batt.round_n <= 3 else -1.0
				"nido": return 1.7 if e.hp <= 2 and fer >= 2 else -1.0
				"alga": return 1.8 if e.u.eff.has("stordito") or e.u.eff.has("sangue") or e.u.eff.get("veleno", 0) >= 2 else -1.0
				"mechrotto": return 1.5 if e.dex <= 2 and e.pronti().size() + e.att_tot() + e.dif_disp() >= e.dex + 2 else -1.0
				"defibrillatore": return 2.4
				"freccebomba": return 1.8 if p.batt.nemici().size() >= 2 else -1.0
				"soffiata": return 1.6 if p.batt.nemici().any(func(w): return w.b.get("pt", 0) >= 5 and w.hp >= 5) else -1.0
				"bombarotta": return 1.3
				"occhio", "corona", "cervello": return 1.6 if not e.tirato else -1.0
				"perla": return 1.8
				"elettrosintesi": return 1.8 if p.batt.nemici().filter(func(w): return w.b.get("tipo", "") in ["krelln", "mech"]).size() >= 2 else -1.0
				"gadget": return 0.8
				"laccio": return -1.0
				"catrame": return 1.5 if p.batt.relitti.size() >= 4 else -1.0
				"cella": return -1.0
				"carnepalude": return 2.0 if fer >= 5 or e.hp <= 2 else -1.0
				"bacche": return 2.0 if fer >= 3 and e.hp <= 3 else -1.0
				"erbe": return 1.8 if e.hp <= 2 else -1.0
				"acqua": return 1.8 if fer >= 2 and e.hp <= 2 else -1.0
				"semi":
					for c in p.batt.eroi_vivi():
						if c.hp <= 2 and c.max_hp() - c.hp >= 2: return 1.9
					return -1.0
				"scoperta": return 2.2
				"asce": return 1.5
				"radice": return 2.4 if p.batt.round_n == 1 and p.batt.nemici().size() >= 2 else -1.0
				"meccanica": return 1.5 if (p.batt.tir != null or e.dex <= 2) and e.pronti().size() + e.att_tot() + e.dif_disp() >= e.dex + 2 else -1.0
				"incenso": return 1.4
				"pezzi": return 1.2 if e.id != "patches" and p.batt.nemici().size() >= 2 else -1.0
				"riflessi": return 0.3 if p.batt.tiro.filter(func(d): return d.t == "ab" and not d.usato and d.k.begins_with("osso")).size() > 0 else -1.0
	return -1.0

func _val_dado(e: Eroe, o: Dictionary, gia: Dictionary) -> float:
	var b = p.batt
	if o.t == "att":
		var n: int = gia.att
		if e.bers == null: return -1.0
		var v := val_danno(e.bers, n + 1.0) - val_danno(e.bers, float(n))
		if n == 0: v = maxf(v, 0.3)
		if e.bers.ha("tempra") and n >= 2: v = 0.05
		return v + 0.12
	if o.t == "dif":
		var per = pericolo(e) - e.difesa() - gia.dif * 0.83
		var v2 := clampf(per, 0.0, 1.0) * (0.75 if e.hp > per else 1.35)
		if e.id == "picket": v2 = maxf(v2, 0.55) + 0.1
		return v2 + 0.14
	var f := Dati.faccia(e.id, o.n, 4)
	var nn = b.nemici().filter(func(w): return not w.inerte)
	var md := 0.0
	var alto := 0.0
	for w in nn:
		md += minaccia(w)
		alto = maxf(alto, minaccia(w))
	var fer := 0.0
	var per_tot := 0.0
	for c in b.eroi_vivi():
		fer = maxf(fer, val_cura(c, 3))
		per_tot = maxf(per_tot, pericolo(c) - c.difesa())
	match f[0]:
		"fuoco":
			var serve := 0
			for z in range(1, 17):
				if Dati.CANZONI.has(z) and e.ab[z].dove in ["pronto", "attivo"]: serve += 1
			if o.n == 16: return 0.9 if serve > 0 and e.ritmo() < 7 else -1.0
			return 0.35 if serve > 1 and e.ritmo() < 4 and b.round_n <= 2 else -1.0
		"infetta": return val_danno(e.bers, 1.0) + 0.6 if e.bers and e.bers.b.get("tipo", "") != "mech" else -1.0
		"elettro": return val_danno(e.bers, 1.0) + 0.5 if e.bers else -1.0
		"fende": return val_danno(e.bers, 1.4, true) + 0.3 if e.bers else -1.0
		"taglio": return val_danno(e.bers, 0.6) + (0.7 if e.bers.hp >= 3 and not e.bers.eff.has("sangue") and e.bers.b.get("tipo", "") != "mech" else 0.0) if e.bers else -1.0
		"vibro": return val_danno(e.bers, 2.0) + 0.3 if e.bers else -1.0
		"lancio":
			var ml := 0.0
			for w3 in nn:
				if not Battaglia.adiac(w3.pos, e.u.pos): ml = maxf(ml, val_danno(w3, 1.6))
			return ml + 0.2 if ml > 0.0 else -1.0
		"curas": return 1.5 if e.hp <= 2 and e.att_k("finta") == 0 and e.liberi_attivi() > 0 else (0.7 if e.liberi_attivi() > 0 else -1.0)
		"nebbia": return minf(1.6, 0.5 + maxf(0.0, pericolo(e) - e.difesa()) * 0.4)
		"bracc": return 0.8 if e.liberi_attivi() > 0 else -1.0
		"emp": return 0.8 if nn.any(func(w): return w.b.get("ab", []).size() > 0 and w.b.get("pt", 0) in [1, 3, 5] and not w.eff.has("disabile")) else -1.0
		"cellad": return 0.5 if e.liberi_attivi() > 0 else -1.0
		"preda": return 0.7
		"feroce": return 0.9
		"el", "cas", "mic": return 0.95 if e.granate < 3 and e.blocc(f[0]) == 0 and e.liberi_bloccati() > 0 else -1.0
		"fr":
			var m := 0.0
			for w2 in nn: m = maxf(m, val_danno(w2, 2.6))
			return m + 0.3 * (nn.size() - 1)
		"bb": return 0.75 * nn.size()
		"stu": return alto * 0.55
		"nap": return alto * 0.3 + 0.8
		"dis": return 0.5
		"fumo": return minf(2.0, per_tot * 0.6)
		"son": return 0.1
		"buff": return minf(1.6, per_tot * 0.5) if e.liberi_attivi() > 0 else -1.0
		"parti": return 1.0 if e.granate < 3 and (o.n == 13 or e.liberi_bloccati() > 0) else 0.2
		"piu": return 0.8 if e.granate > 0 and (e.ab[5].dove == "pronto" or e.ab[6].dove == "pronto") else 0.1
		"gran": return 0.5
		"sfr": return 2.0
		"regen": return 0.9 if e.liberi_bloccati() > 0 else -1.0
		"difk", "dank": return 1.0 if e.liberi_bloccati() > 0 else -1.0
		"scherk": return 0.3 if e.liberi_bloccati() > 0 else -1.0
		"difa": return 1.15 if e.liberi_attivi() > 0 else -1.0
		"addif": return 0.7 if e.liberi_bloccati() > 0 else -1.0
		"inter": return 0.4 if b.eroi_vivi().size() > 1 else -1.0
		"rip", "rush", "scam": return 0.75 if e.liberi_attivi() > 0 else -1.0
		"birra": return 1.5 if e.hp <= 1 and per_tot > 0 else -1.0
		"carne": return val_cura(e, 3)
		"cura": return fer * 0.9
		"xcura": return 0.5 if fer > 2 else (0.4 if e.liberi_bloccati() > 0 and e.blocc("xcura") == 0 else -1.0)
		"ricura": return maxf(0.6, fer * 0.4)
		"lama": return val_danno(e.bers, 2.0) + 0.3 if e.bers else -1.0
		"vel":
			if e.bers == null or e.bers.inerte or e.bers.b.id == "drellen": return -1.0
			return 0.35 + minf(e.bers.hp, 2.5) * 0.35 + minaccia(e.bers) * 0.1
		"dardo": return 1.4
		"buffatt": return 0.8 if b.round_n <= 3 else 0.1
		"ribuff": return 0.3
		"recu", "boost": return 0.7 if b.round_n <= 3 else 0.2
		"perma": return 0.6
		"vita": return 1.6 if per_tot > 1 or b.eroi_vivi().size() < p.np() else 0.5
		"rian":
			return 2.2 if b.eroi_vivi().size() < p.np() else 1.0
		"rab", "avanza": return 0.35 if e.furia >= 0 else -1.0
		"ascia", "arvel": return 0.6
		"sfer": return 0.75 if e.liberi_attivi() > 0 else -1.0
		"duro": return 1.4 if per_tot > 1 and e.liberi_attivi() > 0 else 0.3
		"giu": return 0.25 if e.bers else -1.0
		"menoatt": return 0.7 if e.bers and p.batt.dadi_att(e.bers) >= 2 and Battaglia.adiac(e.bers.pos, e.u.pos) else -0.1
		"disa": return 1.0 if e.bers and e.bers.b.get("ab", []).size() > 0 and Battaglia.adiac(e.bers.pos, e.u.pos) and not e.bers.tiranno and not e.bers.eff.has("disabile") else -0.1
		"salto": return 0.2 if e.bers else 0.9
		"piuatt", "piuattx": return 0.6 if b.round_n <= 2 else 0.0
		"scher": return 0.2 if e.att_k("duro") > 0 and b.eroi_vivi().size() > 1 else -1.0
		"stutti", "ispira": return minf(1.5, md * 0.15)
	return 0.1

func _molti(r: Dictionary) -> Array:
	var e := eroe(r)
	if r.chiave == "dadi":
		var sel := []
		var gia := {"att": 0, "dif": 0}
		var gr := 0
		while sel.size() < r.max:
			var b := -1
			var bv := 0.0
			for k in r.opz.size():
				if k in sel: continue
				var o: Dictionary = r.opz[k]
				if o.t == "ab" and e.id == "boomer" and o.n in [5, 6, 7, 8, 9, 10, 11] and gr >= e.granate: continue
				var v := _val_dado(e, o, gia)
				if in_piano(e):
					if piano.stile == "dif" and o.t == "dif" and v > 0: v = v * 1.6 + 0.6
					if piano.stile == "att" and o.t == "att" and v > 0: v = v * 1.6 + 0.6
				if v > bv + 0.0001:
					bv = v
					b = k
			if b < 0: break
			sel.append(b)
			var c: Dictionary = r.opz[b]
			if c.t != "ab": gia[c.t] += 1
			elif e.id == "boomer" and c.n in [5, 6, 7, 8, 9, 10, 11]: gr += 1
		return sel
	if r.chiave == "rilancia":
		var l := []
		for k in r.opz.size():
			if str(r.opz[k].testo).contains("Ossa") and l.size() < r.max: l.append(k)
		if l.is_empty(): l = [0]
		return l
	var l2 := []
	for k in r.min: l2.append(k)
	return l2

# ------------------------------------------------------------------ uso dei dadi
func _risolvi(e: Eroe, o: Dictionary) -> float:
	var b = p.batt
	match o.a:
		"fine": return 0.0
		"attacco":
			var w := _u(o.u)
			var v := val_danno(w, o.n)
			if v <= 0.0: return 0.05 if w.ha("pelle") and w.difesa_tot() == 0 else (0.15 if w.difesa_tot() > 0 or w.trono > 0 else -1.0)
			if w.ha("sferzata") and e.hp <= w.val("sferzata") - e.difesa() and danno_eff(w, o.n) < w.hp: return -0.5
			return 1.0 + v * 0.1
		"dado":
			var d: Dictionary = b.tiro[o.d]
			var m: String = o.modo
			if d.t == "dif": return 1.6 if m == "attivo" else 1.7
			if m == "bp":
				if d.k == "osso~": return 1.2
				if d.k == "osso!": return 5.0
				# un Ossa vale la pena se il Piano di riserva può servire; altrimenti si tiene il dado
				return 0.9 if d.v >= 2 or e.ossa() in [1, 2, 3, 4] else 0.2
			if m == "blocca":
				return 1.8 if d.k in ["regen", "movk", "difk", "dank", "addif", "e325", "el", "cas", "mic", "parti"] else (0.4 if d.k != "scherk" else -1.0)
			if m.begins_with("su"): return 1.5 if d.k == "xcura" else (1.5 if b.tiro[int(m.substr(2))].k in ["osso", "teschio"] or b.tiro[int(m.substr(2))].v <= 2 else -1.0)
			if m.begins_with("mod_"): return 2.0 if m == "mod_xcura" and _fer(d.v) >= d.v + 1 else (3.0 if m == "mod_ribuff" else -1.0)
			if m == "attivo": return 1.5
			if m == "rianima": return 6.0
			match d.k:
				"teschio", "fr", "bb", "bbp", "stu", "nap", "napp", "dis", "son", "fumo", "sbb", "sfr": return 3.0
				"piu": return 4.0
				"cura", "carne":
					var mv := -1.0
					for c in (b.eroi_vivi() if d.k == "cura" else [e]):
						if c.max_hp() - c.hp >= mini(d.v, 2) or c.hp <= 2: mv = maxf(mv, val_cura(c, d.v))
					return mv
				"lama": return 1.0 + val_danno(e.bers, d.v)
				"vel": return 2.0 if not e.bers.b.get("id", "") == "drellen" and not e.bers.inerte and e.bers.eff.get("veleno", 0) < d.v else -1.0
				"scam", "rush": return -1.0
				"nebbia": return 2.0 if pericolo(e) - e.difesa() >= e.hp else 0.3
				"curas": return 1.6 if e.max_hp() - e.hp >= 1 else -1.0
				"preda", "feroce": return 1.9
				"rab":
					if e.furia == 5 and not e.piu and m == "meno": return 2.0
					if m == "piu" and e.furia + d.v == 4: return 1.8
					return -1.0
				"scher": return 0.3
				"buff", "buffatt", "difa", "inter", "recu", "boost", "vita", "duro", "sfer", "arvel": return 1.4
			return 1.3
		"bp": return _bp(e, o)
		"est":
			match o.b.id:
				"cerotti": return 0.9 if _fer(1) > 0 and _peggio() <= 3 else -1.0
				"infusore": return 0.8
				"boomerang": return 0.9
				"fulmine": return 0.9
				"frecce", "fiale": return 0.7
				"stimolante": return 0.8 if e.hp <= 2 and e.max_hp() - e.hp >= 4 else -1.0
				"rampino": return 0.9 if e.hp <= pericolo(e) - e.difesa() else -1.0
				"cintura": return 0.5
				"latta": return -1.0
			return -1.0
	return _libera(e, o)

func _fer(n: int) -> int:
	var m := 0
	for c in p.batt.eroi_vivi(): m = maxi(m, c.max_hp() - c.hp)
	return m
func _peggio() -> int:
	var m := 99
	for c in p.batt.eroi_vivi(): m = mini(m, c.hp)
	return m

func _bp(e: Eroe, o: Dictionary) -> float:
	var avanzo := e.ossa() - 5
	var pieno := 0.5 if avanzo > 0 else 0.0
	# mettere da parte le Ossa per l'Innata +1 se manca poco e non c'è urgenza
	var tieni := 0.45 if not e.piu and e.ossa() >= 4 and _peggio() > 2 and p.batt.tir == null and e.id != "tantrum" else 0.0
	match e.id + str(o.c):
		"boomer6", "patches6", "picket6", "tantrum6", "stanza6", "dusterg6": return 5.0
		"stanza1": return 0.4 + pieno
		"stanza3": return 0.6 + pieno
		"stanza5": return 1.6 if danno_eff(e.bers, e.ritmo() / 2) >= e.bers.hp and (e.bers.tiranno or p.batt.nemici().size() == 1) else -1.0
		"dusterg1": return -1.0 if avanzo <= 0 else 0.1
		"dusterg2": return 0.95
		"dusterg3": return 0.9 if e.hp > 2 and pericolo(e) - e.difesa() >= e.hp else -1.0
		"dusterg4": return 0.7 - tieni
		"boomer1", "boomer4", "patches3":
			var n: int = {"boomer1": 1, "boomer4": 3, "patches3": 2}[e.id + str(o.c)]
			var v := val_danno(e.bers, n)
			if v <= 0.0: return -1.0
			return (0.9 if danno_eff(e.bers, n) >= e.bers.hp else 0.35) + v * 0.1 + pieno - tieni
		"boomer2": return 0.8 if p.batt.tiro.filter(func(d): return d.t == "ab" and d.n <= 3 and not d.usato and d.k == "osso").size() > 0 and e.granate == 0 else -1.0
		"boomer3": return -1.0
		"boomer5": return 0.9 if pericolo(e) - e.difesa() >= e.hp else (0.3 if avanzo > 0 else -1.0)
		"picket2", "picket5":
			var dn := e.difesa() + e.blocc("difk") + e.blocc("dank")
			for d in p.batt.tiro:
				if not d.usato and (d.t == "dif" or d.k == "difa"): dn += d.v
			var v2 := val_danno(e.bers, dn)
			var k: float = danno_eff(e.bers, dn)
			if k >= e.bers.hp: return 1.75 + v2 * 0.1
			if k >= 3 and pericolo(e) < e.hp: return 1.65
			return -1.0
		"picket3": return 0.7 if p.batt.tiro.filter(func(d): return not d.usato and d.t == "ab" and d.k.begins_with("osso")).size() >= 2 else -1.0
		"picket4": return 0.8 if e.max_hp() - e.hp >= 2 or pericolo(e) > e.difesa() + 1 else -1.0
		"patches2": return 0.7 - tieni if _fer(1) > 0 and _peggio() <= 3 else (0.2 if avanzo > 0 and _fer(1) > 0 else -1.0)
		"patches4": return 0.75 - tieni
		"patches5": return 1.2
		"tantrum1": return 0.8 if e.furia == 3 else -1.0
		"tantrum2": return 1.5 if e.furia == 5 and not e.piu else -1.0
		"tantrum4": return 0.8
		"tantrum5": return 1.4 if e.max_hp() - e.hp >= 3 else -1.0
	return -1.0

func _mira(e: Eroe, o: Dictionary, g: String) -> float:
	var b = p.batt
	match g:
		"fr", "sfr":
			var v := 0.0
			var c = b.in_pos(o.pos)
			if c: v += val_danno(c, 3) if c.lato == "n" else -4.0
			for q in Battaglia.vicini(o.pos):
				var w = b.in_pos(q)
				if w: v += val_danno(w, 1.5) * 0.8 if w.lato == "n" else (-0.5 if w.e and w.e.hp > 2 and w.e.difesa() > 0 else -1.6)
			return v
		"stu", "nap", "dis":
			var w2 := _u(o.u)
			if w2.tiranno and g != "nap": return -5.0
			if g != "nap" and w2.b.get("pt", 0) > 5: return -5.0
			if g == "nap": return w2.hp * 0.3 + minaccia(w2) * 0.3 - (3.0 if w2.eff.has("napalm") else 0.0) - (2.0 if w2.ha("tempra") else 0.0)
			if g == "dis": return w2.b.ab.size() + minaccia(w2) * 0.2 - (5.0 if w2.eff.has("disabile") else 0.0)
			return minaccia(w2) + w2.hp * 0.1 - (5.0 if w2.eff.has("stordito") else 0.0)
		"fumo":
			var c2 := _u(o.u).e
			return pericolo(c2) - c2.hp * 0.4 - c2.difesa() * 0.4 - (9.0 if c2.liberi_attivi() <= 0 else 0.0)
	return 0.0

# ------------------------------------------------------------------ fuori dalla battaglia
## contro Nom si combatte uno alla volta e la sua Pelle dura mangia i colpi piccoli: servono tanti dadi Attacco
func _ordine(e: Eroe) -> Array:
	var l: Array = par.get("crescita_" + e.id, CRESCITA[e.id])
	if p.tiranno == "nom" and par.get("nom", 2) > 0:
		var s: Array = [[], ["att", "des", "att", "hp", "att"], ["hp", "att", "des", "att", "des", "att", "hp"], ["att", "att", "des", "att", "des"]][par.get("nom", 2)]
		return s + l
	return l

func _addestra(e: Eroe, o: Dictionary) -> float:
	var chi: String = o.s if o.has("s") else str(o.n)
	var fatte := {"hp": e.st.hp, "des": e.st.des, "att": e.st.att, "dif": e.st.dif}
	# in modalità facile i primi punti Salute sono regalati
	fatte.hp -= 2 - int(p.cfg.get("livello", 0)) if int(p.cfg.get("livello", 0)) < 2 else 0
	var pos := 0
	fatte["12"] = 0 if e.id != "dusterg" else (e.istinto() if e.istinto() < 5 else e.istinto() - 4)
	fatte["16"] = 0 if e.id != "dusterg" else e.alfa()
	if o.has("liv") and o.n == 12 and o.liv == 1: return 1.5
	for c in _ordine(e):
		pos += 1
		if e.id == "dusterg" and c in ["12", "16"]:
			if fatte[c] > 0: fatte[c] -= 1
			elif c == chi: return 100.0 - pos
			continue
		if c in ["hp", "des", "att", "dif"]:
			if fatte[c] > 0: fatte[c] -= 1
			elif c == chi: return 100.0 - pos
		elif e.ab[int(c)].dove != "fuori": continue
		elif c == chi: return 100.0 - pos
	return {"hp": 5.0, "des": 4.0, "att": 4.5, "dif": 4.2}.get(chi, 1.0)

func _incontro(r: Dictionary, o: Dictionary) -> float:
	var inc: String = r.x.inc
	if par.has("caso"): return casuale.randf()
	var pr: Array = par.get("scelte", SCELTE).get(inc, [0, 0])
	var forti := 0.0
	for e in p.eroi: forti += float(e.hp) / e.max_hp() / p.np()
	var v := 1.0 if o.j == pr[1 if p.grande() else 0] else 0.0
	if forti < 0.45 and o.batt: v -= 1.2
	if inc == "sp4": v = 1.0 if (o.j == 1) == (forti > 0.8 and p.giorno >= 5) else 0.0
	if inc == "g18" and o.j == 2: v = -1.0
	return v

func _val_bott(b: Dictionary) -> float:
	if b.t: return 2.5 if b.ok else 2.0
	return {"scoperta": 1.8, "carnepalude": 1.6, "bacche": 1.7, "erbe": 1.5, "semi": 1.6, "armatura": 1.2, "brocchiere": 1.3, "bastone": 1.0, "minotauro": 1.0, "gemma": 1.9, "stufato": 0.4 + b.hp * 0.2, "razzo": 1.4, "meccanica": 1.3, "asce": 1.2, "incenso": 1.2, "radice": 1.5, "birratroll": 1.7, "bombaRe": 9.0, "pezzi": 1.0, "braccio": 1.1, "acqua": 1.3, "mappatesoro": 1.2, "spiriti": 0.6, "pesce": 1.7, "scarponi": 0.7, "banane": 1.2, "kelp": 1.4, "mirtilli": 1.7, "rete": 1.7, "lancia": 1.2, "lama": 1.2, "arpione": 1.2, "nido": 1.4, "alga": 1.0, "caviale": 1.5, "fili": 1.3, "defibrillatore": 1.5, "teschiocor": 1.2, "unguento": 0.9 + b.get("pf", 0) * 0.2, "dardi": 1.3, "canna": 1.2, "manualetattico": 1.4, "uniforme": 9.0, "corazzadrago": 9.0, "elmodrago": 9.0, "freccebomba": 1.8, "mercante": 0.3, "occhio": 2.0, "corona": 2.0, "cervello": 2.0, "artiglio": 2.0}.get(b.id, 0.5)

func _recupero(e: Eroe, o: Dictionary, x: Dictionary) -> float:
	var manca := e.max_hp() - e.hp
	match o.a:
		"scassa": return 5.0 - (o.dif as Array).max() * 0.1
		"bott":
			match o.b.id:
				"pesce", "mirtilli": return 3.4 if manca >= 4 else -1.0
				"unguento", "kelp": return -1.0
				"visore", "canna": return 4.3
				"sensore", "calamaro", "diario": return -1.0
				"elettrosintesi": return 4.6 if p.eroi.any(func(z): return z.bottini.any(func(y): return y.t and not y.ok)) else -1.0
				"bacche": return 4.0 if manca >= 5 else -1.0
				"acqua", "semi": return -1.0
				"stufato": return 3.5
				"scoperta", "gemma", "birratroll", "mappatesoro": return 4.5
				"cannocchiale": return 4.4
			return -1.0
		"riposa_lupa": return 2.6 if e.lupa_max() - e.lupa_hp >= 2 else 0.8
		"falo": return 4.2
		"guida": return -1.0
		"riposa": return 3.0 if manca >= 1 and (e.hp < e.max_hp() * 0.75 or manca >= 2) else 1.0
		"cerca":
			var peggio := 9.0
			for b in e.bottini: peggio = minf(peggio, _val_bott(b))
			return 2.0 if peggio < 0.9 else -1.0
		"esplora": return 1.5
		"dai": return -1.0
		"fine": return 0.0 if x.fatte.is_empty() else 0.5
	return -1.0

func _intuito(r: Dictionary, o: Dictionary) -> float:
	var tr: Array = r.x.tiro
	var tipo: String = r.x.tipo
	var serve: int = r.x.serve
	var ora := 0
	for d in tr:
		if d.k == tipo: ora += d.v
	if o.q < 0: return 0.1
	var d: Dictionary = tr[o.q]
	if r.x.intu == "salva":
		if d.k != tipo: return 0.0
		return 1.0 + (1.0 if ora < serve and ora + 1 >= serve else 0.0) + (0.5 if d.v + 1 >= serve else 0.0)
	if r.x.intu == "converti":
		return (1.0 + (serve - d.v) * -0.1) if ora < serve else 0.0
	if ora >= serve: return 0.0
	return 1.0 + (0.5 if d.k != tipo else -d.v * 0.2)

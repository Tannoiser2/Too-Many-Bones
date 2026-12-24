class_name Battaglia
extends RefCounted
## Una battaglia sul Tappeto: Fila, Iniziativa, turni dei nemici e dei Gearloc, abilità.
## Posizioni 0-15: riga 0 nemici a distanza, 1 nemici in mischia, 2 Gearloc in mischia, 3 Gearloc a distanza.

const COL_CORSIA := {1: 1, 2: 2, 3: 0, 4: 3}

var p: Partita
var x := {}                   # regole speciali dell'Incontro
var unita: Array = []
var fila: Array = []          # nemici in attesa: {"id", "hp"...}
var ini: Array = []           # Unita in ordine
var ix := 0
var round_n := 1
var prossimo_id := 1
var attuale: Unita = null
var tiro: Array = []          # dadi tirati dal Gearloc attivo
var tiro_nem: Array = []
var coda_g: Array = []        # Gearloc che aspettano di entrare
var rimossi: Array = []       # Gearloc tolti da Duster
var rianimati: Array = []     # [Eroe, PF]
var sconfitti_qui: Array = []
var ordini_fine: Array = []   # cambi di Iniziativa a fine round
var esito := ""
var tir: Unita = null
var tir_sconfitto := false
var primo_corsia1 := 0        # id del primo nemico in corsia 1
var sonica := 0
var sfera_facce := []
var corsie := {}              # unità -> corsia

func ev(t: String, d := {}) -> void: await p.ev(t, d)
func tattica() -> bool: return p.cfg.get("tattica", false)
func diag_ora() -> bool: return round_n >= 6

# ------------------------------------------------------------------ geometria
static func vicini(pos: int, diag := false) -> Array:
	var r := []
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			if dx == 0 and dy == 0 or (not diag and dx != 0 and dy != 0): continue
			var y: int = pos / 4 + dy
			var c: int = pos % 4 + dx
			if y >= 0 and y < 4 and c >= 0 and c < 4: r.append(y * 4 + c)
	return r
static func adiac(a: int, b: int) -> bool:
	return a >= 0 and b >= 0 and absi(a / 4 - b / 4) + absi(a % 4 - b % 4) == 1
static func dist(a: int, b: int) -> int: return absi(a / 4 - b / 4) + absi(a % 4 - b % 4)
func in_pos(q: int) -> Unita:
	for u in unita:
		if u.pos == q and u.vivo: return u
	return null
func nemici() -> Array: return unita.filter(func(u): return u.lato == "n" and u.vivo and u.pos >= 0)
func gruppo() -> Array: return unita.filter(func(u): return u.lato == "g" and u.vivo and u.pos >= 0)
func eroi_vivi() -> Array:
	var r := []
	for u in gruppo():
		if u.e: r.append(u.e)
	return r
## posizioni raggiungibili: pos -> passi
func raggiungi(da: int, passi: int, diag: bool) -> Dictionary:
	var r := {da: 0}
	var fr := [da]
	for k in passi:
		var nf := []
		for q in fr:
			for v in vicini(q, diag):
				if not r.has(v) and in_pos(v) == null:
					r[v] = k + 1
					nf.append(v)
		fr = nf
	r.erase(da)
	return r

# ------------------------------------------------------------------ svolgimento
func combatti() -> bool:
	p.batt = self
	p.stat.battaglie += 1
	p.fase = "battaglia"
	await _prepara()
	var giri := 0
	while esito == "" and not p.fermata:
		giri += 1
		if giri > 60:
			esito = "s"
			break
		await _round()
	await _fine()
	return esito == "v"

func _prepara() -> void:
	for e in p.eroi:
		e.ko = e.hp <= 0
		e.u = null
		e.es_att = x.get("meno_att_" + str(e.i), 0)
		e.es_dif = x.get("meno_dif_" + str(e.i), 0)
		e.mod_att = x.get("piu_att", 0)
		e.tolti = {}
		e.usati_batt = {}
		e.birra_turni = 0
		if e.meno_hp_poi > 0:
			e.hp = maxi(1, e.hp - e.meno_hp_poi)
			e.meno_hp_poi = 0
		if e.id == "tantrum":
			e.furia = 0
			e.furia_n = 1
			e.furia_usati = []
			e.attivi.append({"t": "ab", "k": "furia", "v": 0, "di": e.i, "n": 1})
		if e.esaurisci_poi > 0:
			var pr: Array = e.pronti()
			var o := []
			for n in pr: o.append({"testo": e.d.ab[n][0], "n": n})
			var q := mini(e.esaurisci_poi, pr.size())
			if q > 0:
				for k in await p.chiedi(e.i, "esaurisci", "Lo zaino è finito nel pozzo: quali %d dadi abilità esaurisci?" % q, o, {"min": q, "max": q}): e.ab[o[k].n].dove = "esausto"
			e.esaurisci_poi = 0
	await _scoiattolo()
	# nemici messi a mano (Tiranni, ratti, figure)
	for s in x.get("sul_tappeto", []):
		await entra_nemico(s, s.get("pos", -1))
	await _riempi(true)
	# Gearloc
	var quanti := 0
	var massimo: int = x.get("max_g", 9)
	var tutti: Array = p.eroi.filter(func(e): return e.hp > 0)
	if x.has("solo_eroe"): tutti = tutti.filter(func(e): return e.i == x.solo_eroe)
	if x.has("gol"): tutti = []
	if massimo < tutti.size():
		var ord := []
		var res := tutti.duplicate()
		while res.size() > 1:
			var e: Eroe = await p.scegli_eroe("ordine", "Chi entra %s?" % ("per primo" if ord.is_empty() else "dopo"), res)
			if e == null: break
			ord.append(e)
			res.erase(e)
		tutti = ord + res
	for e in tutti:
		if quanti < massimo:
			quanti += 1
			await entra_eroe(e, true)
		else: coda_g.append(e)
	for e in p.eroi:
		if e.hp > 0 and not e in tutti: coda_g.append(e)
	if x.has("alleato"):
		var a := _nuova("g", "Mercante Mohlnor")
		a.hp = 4
		a.hpmax = 4
		a.att = 2
		a.chip = "mercante"
		for q in [9, 10, 8, 11, 13, 14, 12, 15]:
			if in_pos(q) == null:
				a.pos = q
				break
		x["alleato_u"] = a
	if x.has("gol"):
		var g := _nuova("g", "Golem d'oro")
		g.b = Dati.nemico("golden_golem")
		g.chip = "golden_golem"
		g.hp = 9
		g.hpmax = 9
		g.att = 5
		g.dif = 3
		g.pos = 9
		x["gol_u"] = g
	# Iniziativa
	var l := []
	for u in unita:
		if u.inerte: continue
		var v := 0.0
		if u.lato == "n":
			v = u.b.ini + (5 - u.corsia) * 0.01
			if u.b.id == "duster": v = 99
			if x.get("distanza_prima", false) and u.forma == "d": v += 50
		elif u.e:
			var t: int = p.tira(u.e.d.ini)
			await ev("tiro", {"eroe": u.e.i, "dadi": [{"t": "ini", "v": t}], "titolo": "Iniziativa"})
			v = t + 0.5
		elif u.b.has("ini"): v = u.b.ini + 0.5
		else: continue
		l.append([v, u])
	l.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1].id < b[1].id)
	for c in l: ini.append(c[1])
	if x.has("alleato_u"):
		for k in ini.size():
			if ini[k].e:
				ini.insert(k + 1, x.alleato_u)
				break
	if x.get("sorpresa", "") != "": _in_fondo(func(u): return u.lato == ("n" if x.sorpresa == "gruppo" else "g"))
	if p.persist.has("scuoio"):
		var tp: String = p.persist.scuoio
		p.persist.erase("scuoio")
		_in_fondo(func(u): return u.lato == "n" and u.b.get("tipo", "") == tp)
	# inizio battaglia
	for u in gruppo():
		var e: Eroe = u.e
		if e == null: continue
		var tuoi := []
		if (e.id == "picket" or x.get("difesa_prima", false)) and not x.get("no_dif", false):
			for k in e.dif_disp(): tuoi.append({"t": "dif", "v": _dif_dado(e)})
			if tuoi.size() > 0:
				await ev("tiro", {"eroe": e.i, "dadi": tuoi, "titolo": "Muro di scudi" if e.id == "picket" else "Difesa preventiva"})
				tuoi.sort_custom(func(a, b): return a.v > b.v)
				for q in tuoi:
					if q.v > 0 and e.liberi_attivi() > 0: e.attivi.append({"t": "dif", "k": "dif", "v": q.v, "di": e.i, "n": 0})
		if x.get("danno_inizio", 0) > 0: await danno(u, x.danno_inizio, {})
		if x.get("veleno_paluda", []).has(e.i): u.eff["veleno"] = 2
		if e.blocc("scherk") > 0: u.eff["scherno"] = 9
	for u in nemici():
		if x.has("bomba_trono") and u.trono > 0:
			u.trono = 0
			p.dico("BOOM! La bomba del Re distrugge il Trono.")
	p.dico("Comincia la battaglia.")
	await ev("battaglia", {})
	_controlla()

func _scoiattolo() -> void:
	for e in p.eroi:
		var b: Dictionary = e.ha_bott("scoiattolo")
		if b.is_empty() or e.hp <= 0 or x.get("max_n", 4) < 4: continue
		var o := [{"testo": "Non usarlo", "c": 0}]
		for c in [1, 2, 3, 4]: o.append({"testo": "Corsia %d" % c, "c": c})
		var k: int = await p.scegli(e.i, "scoiattolo", "%s: in quale corsia mandi lo Scoiattolo meccanico?" % e.nome, o)
		if k > 0:
			x["ritardo"] = o[k].c
			return

func _in_fondo(cond: Callable) -> void:
	var a := ini.filter(func(u): return not cond.call(u))
	var b := ini.filter(cond)
	ini = a + b

func _nuova(lato: String, nome: String) -> Unita:
	var u := Unita.new()
	u.id = prossimo_id
	prossimo_id += 1
	u.lato = lato
	u.nome = nome
	unita.append(u)
	return u

# ------------------------------------------------------------------ ingressi
func max_nemici() -> int: return x.get("max_n", 4)

func _riempi(inizio: bool) -> void:
	var rit := []
	while fila.size() > 0 and not p.fermata:
		var n: int = nemici().filter(func(u): return not u.inerte).size() + rit.size()
		if n >= max_nemici() or n >= 4: break
		var c: Dictionary = fila.pop_front()
		if inizio and x.has("ritardo") and Dati.nemico(c.id).pt > 0 and _corsia_libera() == x.ritardo:
			rit.append(c)
			corsie[-1] = x.ritardo
			x.erase("ritardo")
			p.dico("%s insegue lo scoiattolo: arriverà un round dopo." % Dati.nemico(c.id).nome)
			continue
		await entra_nemico(c, -1, not inizio)
	corsie.erase(-1)
	for c in rit: fila.push_front(c)

func _corsia_libera() -> int:
	for c in [1, 2, 3, 4]:
		var occ = corsie.get(-1, 0) == c
		for u in nemici():
			if u.corsia == c and not u.inerte: occ = true
		if not occ: return c
	return 1

func posto_nemico(forma: String, corsia: int) -> int:
	if x.get("corsia1", false):
		for q in ([5, 1] if x.get("fila_indiana", false) or forma == "m" else [1, 5]):
			if in_pos(q) == null: return q
		return -1
	var r := 1 if forma == "m" else 0
	if x.get("nebbia", false) and round_n == 1: r = 3
	var q0: int = r * 4 + COL_CORSIA[corsia]
	if in_pos(q0) == null: return q0
	for c in [1, 2, 3, 4]:
		if in_pos(r * 4 + COL_CORSIA[c]) == null: return r * 4 + COL_CORSIA[c]
	r = 1 - mini(r, 1)
	for c in [1, 2, 3, 4]:
		if in_pos(r * 4 + COL_CORSIA[c]) == null: return r * 4 + COL_CORSIA[c]
	for q in 16:
		if in_pos(q) == null: return q
	return -1

func entra_nemico(c: Dictionary, dove := -1, dopo := false) -> Unita:
	var u := _nuova("n", "")
	if c.has("inerte"):
		u.inerte = true
		u.nome = c.nome
		u.chip = c.chip
		u.hp = c.hp
		u.hpmax = c.hp
		u.pos = dove
		await ev("entra", {"u": u})
		return u
	var b := Dati.nemico(c.id)
	u.b = b
	u.nome = b.nome
	u.chip = b.id
	u.forma = b.forma
	u.corsia = c.get("corsia", _corsia_libera())
	u.hpmax = b.hp
	u.hp = c.get("hp", b.hp) + c.get("piu_hp", 0)
	u.hpmax = maxi(u.hpmax, u.hp)
	u.att = maxi(0, b.att) * (2 if c.get("rinato", false) else 1)
	u.dif = b.dif
	u.rinato = c.get("rinato", false)
	u.richiami = c.get("richiami", 0)
	u.tiranno = b.pt == 0
	if c.has("piu_hp"): x["segnato"] = u.id
	if c.get("stella", false): x["stella_u"] = u.id
	if x.has("meno_hp"): u.hp = maxi(1, u.hp - x.meno_hp)
	if u.tiranno:
		tir = u
		if b.id == "goblin_king": u.trono = c.get("trono", 0)
	u.pos = dove if dove >= 0 else posto_nemico(u.forma, u.corsia)
	if u.pos < 0:
		unita.erase(u)
		fila.push_front(c)
		return null
	p.dico("Entra %s (corsia %d)." % [u.nome, u.corsia])
	await ev("entra", {"u": u})
	if u.corsia == 1 and primo_corsia1 == 0:
		primo_corsia1 = u.id
		if x.get("debole_corsia1", false): u.eff["debole"] = 2
	if dopo:
		if u.tiranno or b.pt == 20: ini.push_front(u)
		else: ini.append(u)
	for k in b.extra:
		var n5 := p.pesca_nemico(5)
		if n5 != "": fila.push_front({"id": n5})
	if x.get("rinforzo5", false) and u.hp >= 5:
		var n1 := p.pesca_nemico(1)
		if n1 != "": fila.append({"id": n1})
	if x.get("trappola", false):
		var v := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Trappola"})
		if v >= 3:
			u.trappola = 2
			u.eff["stordito"] = 1
	if x.get("spuntoni", false): await danno(u, 1, {"vero": true})
	return u

func entra_eroe(e: Eroe, inizio := false) -> void:
	var u := _nuova("g", e.nome)
	u.e = e
	e.u = u
	e.ko = false
	u.chip = e.id
	u.hp = e.hp
	u.hpmax = e.max_hp()
	u.forma = e.d.forma
	var o := []
	var righe := [2] if e.d.forma == "m" or x.get("nebbia", false) else [3]
	var cand := []
	if x.get("corsia1", false):
		cand = [9, 13] if x.get("fila_indiana", false) or e.d.forma == "m" else [13, 9]
		for q in cand:
			if in_pos(q) == null:
				u.pos = q
				break
	else:
		for r in righe + [2, 3]:
			for c in 4:
				if in_pos(r * 4 + c) == null: cand.append(r * 4 + c)
			if cand.size() > 0: break
		for q in cand: o.append({"testo": "Posizione %d" % (q % 4 + 1), "pos": q})
		var k: int = await p.scegli(e.i, "piazza", "%s: dove ti schieri?" % e.nome, o, {"batt": true})
		if k >= 0: u.pos = o[k].pos
	if u.pos < 0:
		for q in [13, 14, 12, 15, 9, 10, 8, 11]:
			if in_pos(q) == null:
				u.pos = q
				break
	if u.pos < 0:
		unita.erase(u)
		e.u = null
		coda_g.append(e)
		return
	if not inizio:
		ini.push_front(u)
		if e.blocc("scherk") > 0: u.eff["scherno"] = 9
		p.dico("%s entra in battaglia." % e.nome, e.id)
	await ev("entra", {"u": u})

# ------------------------------------------------------------------ round
func _round() -> void:
	p.dico("Round %d%s." % [round_n, " (Fatica)" if round_n >= 6 else ""])
	await ev("round", {"n": round_n})
	if round_n >= 6:
		for u in unita.duplicate():
			if u.vivo and u.pos >= 0 and not u.inerte and not (u.e and u.e.birra_turni > 0):
				await perdi(u, 1, null, true)
				if u.vivo: u.azzera_turno()
		_controlla()
		if esito != "": return
	await _inizio_round()
	_controlla()
	if esito != "": return
	ix = 0
	await _turni()

## Gioca i turni da ix in poi e chiude il round (usata anche dalle prove dell'IA).
func _turni() -> void:
	while ix < ini.size() and esito == "" and not p.fermata:
		var u: Unita = ini[ix]
		attuale = u
		if u.vivo and u.pos >= 0:
			for w in unita: w.azzera_turno()
			await ev("turno", {"u": u})
			if x.get("solo_distanza_r1", false) and round_n == 1 and not (u.e and u.forma == "d"): pass
			elif u.lato == "n": await turno_nemico(u)
			elif u.e: await TurnoEroe.new(self, u.e).gioca()
			else: await turno_alleato(u)
		await _passa(u)
	await _chiudi_round()

func _passa(u: Unita) -> void:
	_dopo_turno()
	var ora := ini.find(u)
	ix = (ora if ora >= 0 else ix - 1) + 1
	_controlla()

func _chiudi_round() -> void:
	attuale = null
	if esito != "" or p.fermata: return
	await _fine_round()
	_controlla()
	round_n += 1
	if x.has("limite_round") and round_n > x.limite_round and esito == "":
		var rest := nemici().size()
		esito = "v" if rest <= x.get("ammessi", 0) else "s"
		x["rimasti"] = rest

func _inizio_round() -> void:
	for e in eroi_vivi():
		if e.usati_batt.has("radice"): p.cura(e, 1)
	if x.get("frecce", false):
		for u in nemici(): await danno(u, 1, {"vero": true})
	if x.get("fuoco", false):
		for u in gruppo(): await danno(u, 1, {"vero": true})
	if x.get("miasmi", false):
		var v := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Miasmi"})
		if v <= 3:
			for u in gruppo(): await danno(u, 1, {"vero": true})
	if x.get("bugle", false) and round_n >= 2 and round_n <= 5: _rinforzo(1)
	if x.has("dadi_ossa") and x.has("stella_u"):
		var v2 := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v2}], "titolo": "Correre in tutte le direzioni"})
		if v2 <= x.dadi_ossa:
			for u in nemici():
				if u.id == x.stella_u: u.eff["stordito"] = 1
	for u in gruppo(): u.eff.erase("bloccato")
	for u in unita: u.azzera_turno()

func _rinforzo(pt: int, cima := false, filtro := Callable()) -> void:
	var n := p.pesca_nemico(pt, filtro)
	if n == "": return
	if cima: fila.push_front({"id": n})
	else: fila.append({"id": n})
	p.dico("Un rinforzo si unisce alla Fila.")

func _fine_round() -> void:
	if x.get("incendio", false):
		for u in nemici(): await danno(u, 2, {"vero": true})
	if x.has("rinforzo_d6") and round_n >= 3 and round_n <= 5:
		var v := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Rinforzi?"})
		if v <= 3: _rinforzo(1)
	if x.has("sfera_dan"):
		for s in nemici():
			if s.chip == "sfera":
				for u in gruppo():
					if not adiac(s.pos, u.pos): await danno(u, 1, {})
	if x.get("nom_scappa", false) and round_n >= 3 and tir and tir.vivo: _via(tir, "Nom se ne va.")
	for e in eroi_vivi():
		var b: Dictionary = e.ha_bott("occhiali")
		if not b.is_empty() and ini.find(e.u) > 0:
			if await p.si(e.i, "occhiali", "%s: usi gli Occhiali arrugginiti per salire di 3 posti?" % e.nome):
				p.usa_bottino(e, b)
				ordini_fine.append([e.u, -3])
	for o in ordini_fine:
		if o[0] is String:
			var a := ini.filter(func(u): return u.lato == "g" and u.vivo)
			var c := ini.filter(func(u): return not (u.lato == "g" and u.vivo))
			ini = a + c
		else: sposta_ini(o[0], o[1])
	ordini_fine = []
	ini = ini.filter(func(u): return u.vivo)
	for u in unita.duplicate():
		if not u.vivo: unita.erase(u)
	_controlla()
	if esito != "": return
	# duello: gli altri entrano
	if x.has("solo_eroe") and x.get("duello", false) and (round_n >= 3 or x.get("duello_fine", false)):
		x.erase("solo_eroe")
		x.erase("max_n")
		for e in coda_g.duplicate():
			coda_g.erase(e)
			await entra_eroe(e)
	if x.has("gol") and round_n == 3:
		var g: Unita = x.gol_u
		if g.vivo:
			g.lato = "n"
			g.corsia = _corsia_libera()
			p.dico("Il Golem d'oro si rivolta contro di voi!")
		for e in coda_g.duplicate():
			coda_g.erase(e)
			await entra_eroe(e)
	if x.has("fila_indiana") or x.has("max_g_libero"):
		while coda_g.size() > 0 and gruppo().size() < x.get("max_g", 9):
			var e2: Eroe = coda_g.pop_front()
			await entra_eroe(e2)
	for r in rianimati:
		r[0].hp = mini(r[1], r[0].max_hp())
		await entra_eroe(r[0])
	rianimati = []
	await _riempi(false)

func sposta_ini(u: Unita, posti: int) -> void:
	var a := ini.find(u)
	if a < 0: return
	ini.remove_at(a)
	ini.insert(clampi(a + posti, 0, ini.size()), u)

func _via(u: Unita, t: String) -> void:
	u.vivo = false
	p.dico(t)
	if u == tir: tir = null

func _dopo_turno() -> void:
	# fila indiana: chi è dietro avanza
	if x.get("fila_indiana", false):
		for c in [[5, 1], [9, 13]]:
			if in_pos(c[0]) == null and in_pos(c[1]) != null: in_pos(c[1]).pos = c[0]

func _controlla() -> void:
	if esito != "": return
	if x.get("tiranno_batt", false):
		if tir_sconfitto:
			esito = "v"
			return
	elif nemici().is_empty() and fila.is_empty(): 
		esito = "v"
		return
	if x.has("ammessi_subito") and nemici().size() == 0:
		esito = "v"
		return
	if x.has("alleato_u") and not x.alleato_u.vivo:
		esito = "s"
		return
	if gruppo().filter(func(u): return u.e != null or x.has("gol")).is_empty():
		if x.has("gol") and coda_g.size() > 0 and x.gol_u.vivo: return
		if coda_g.is_empty() and rimossi.is_empty() or (x.has("solo_eroe") and not x.get("duello", false)): esito = "s"
		elif x.has("gol") and round_n <= 3: return
		elif x.get("duello", false): return

func _fine() -> void:
	for e in p.eroi:
		e.buff = 0
		for s in e.attivi + e.bp: _libera(s)
		e.attivi = []
		e.bp = []
		if esito != "v" and p.cfg.get("livello", 0) > 0:
			for s in e.bloccati: _libera(s)
			e.bloccati = []
		for n in e.ab:
			if e.ab[n].dove in ["esausto", "nemico"]: e.ab[n].dove = "pronto"
		if e.usati_batt.has("radice"):
			var r: Dictionary = e.ha_bott("radice")
			if not r.is_empty(): p.butta(e, r)
		if e.u: e.hp = maxi(0, e.u.hp) if not e.ko else 0
		if e.birra_turni > 0: e.hp = 1
		e.birra_turni = 0
		e.es_att = 0
		e.es_dif = 0
		e.mod_att = 0
		e.tolti = {}
		e.hp = mini(e.hp, e.max_hp())
		e.u = null
	for u in nemici():
		if not u.b.is_empty() and u.b.pt > 0: p.rimetti(u.b.id)
	for c in fila:
		if Dati.nemico(c.id).pt > 0: p.rimetti(c.id)
	p.ultimi_tipi = []
	for idn in sconfitti_qui:
		var n := Dati.nemico(idn)
		if n.pt > 0:
			p.sconfitti.append(idn)
			if not n.tipo in p.ultimi_tipi: p.ultimi_tipi.append(n.tipo)
		if n.tipo == "goblin": p.persist["ultimo_goblin"] = idn
	if esito == "v": p.stat.vinte += 1
	p.dico("Battaglia vinta!" if esito == "v" else "Battaglia persa.")
	await ev("fine_battaglia", {"esito": esito})
	p.batt = null

func _libera(s: Dictionary) -> void:
	# il dado abilità torna al suo proprietario come esaurito (o nella riserva se Consumabile)
	if s.t != "ab" or s.n == 0: return
	var e: Eroe = p.eroi[s.di]
	if s.k == "furia": return
	if s.get("riuso", false): e.ab[s.n].dove = "pronto"
	else: e.ab[s.n].dove = "fuori" if e.cons(s.n) else "esausto"

func togli_da(l: Array, s: Dictionary) -> void:
	l.erase(s)
	_libera(s)

# ------------------------------------------------------------------ Danni
## Danno a un'unità. o: vero, da (Unita), att (dadi Attacco), senza_dif. Restituisce i PF persi.
func danno(u: Unita, n: int, o := {}) -> int:
	if n <= 0 or u == null or not u.vivo: return 0
	var vero: bool = o.get("vero", false)
	var da: Unita = o.get("da", null)
	if u.e and u.e.birra_turni > 0: return 0
	if u.lato == "n" and u.trono > 0:
		if da == null or not adiac(da.pos, u.pos) or da == u: 
			await ev("parato", {"u": u})
			return 0
		var t := mini(n, u.trono)
		u.trono -= t
		p.dico("Il Trono perde %d PF%s." % [t, " ed è distrutto" if u.trono <= 0 else ""])
		await ev("danno", {"u": u, "n": t, "trono": true})
		return 0
	if u.lato == "n" and u == da and u.b.get("id", "") == "goblin_king": return 0
	if u.eff.has("argento") and o.get("att", false):
		p.dico("Il Manto d'argento ferma i dadi Attacco.")
		return 0
	if u.b.get("id", "") == "drellen" and u.lato == "n" and u.ha("signorepalude"):
		for w in nemici():
			if w != u and w.b.get("tipo", "") == "palude":
				p.dico("La palude protegge Drellen.")
				await ev("parato", {"u": u})
				return 0
	var prima := n
	if not vero:
		if u.e:
			var e := u.e
			n = maxi(0, n - e.blocc("difk"))
			n = _para_eroe(e, n)
			if n > 0 and e.buff > 0:
				var q := mini(e.buff, n)
				e.buff -= q
				n -= q
			for s in e.attivi.duplicate():
				if n > 0 and s.k == "buff":
					var q2 := mini(s.v, n)
					s.v -= q2
					n -= q2
					if s.v <= 0:
						togli_da(e.attivi, s)
						for z in e.attivi.duplicate():
							if z.k == "boost" and e.att_k("buff") == 0: togli_da(e.attivi, z)
		else:
			if u.ha("pelle"):
				var q3 := mini(n, maxi(0, u.val("pelle") - u.ignorati))
				u.ignorati += q3
				n -= q3
			while n > 0 and u.difese.size() > 0:
				u.difese.sort()
				var q4: int = mini(n, u.difese[0])
				u.difese[0] -= q4
				n -= q4
				if u.difese[0] <= 0: u.difese.pop_front()
	if n <= 0:
		p.dico("%s para tutto (%d)." % [u.nome, prima])
		await ev("parato", {"u": u})
		return 0
	return await perdi(u, n, da)

func _para_eroe(e: Eroe, n: int) -> int:
	# usa prima i dadi Difesa più piccoli, poi quelli speciali
	var l: Array = []
	for s in e.attivi + e.bloccati:
		if s.k == "dif" or s.k == "difa": l.append(s)
	l.sort_custom(func(a, b): return (a.v + (10 if a.k == "difa" else 0)) < (b.v + (10 if b.k == "difa" else 0)))
	for s in l:
		if n <= 0: break
		var q := mini(n, s.v)
		s.v -= q
		n -= q
		if s.v <= 0:
			if s in e.attivi: togli_da(e.attivi, s)
			else: togli_da(e.bloccati, s)
	return n

## Perdita diretta di PF.
func perdi(u: Unita, n: int, da: Unita = null, fatica := false) -> int:
	if not u.vivo: return 0
	if u.ha("tempra") or (u.e and u.e.att_k("duro") > 0):
		n = mini(n, maxi(0, 1 - u.persi))
	n = mini(n, u.hp)
	if n <= 0: return 0
	u.hp -= n
	u.persi += n
	if da and da != u and not da in u.ferito_da: u.ferito_da.append(da)
	if da and da.e and u.lato == "n": da.e.statistiche.danni += n
	p.dico("%s perde %d PF (%d/%d)." % [u.nome, n, u.hp, u.hpmax])
	if u.e:
		u.e.hp = u.hp
		if u.e.id == "tantrum": _furia_su(u.e, n)
	await ev("danno", {"u": u, "n": n, "da": da, "fatica": fatica})
	if u.lato == "n" and x.get("nom_scappa", false) and u == tir and u.hp <= 5:
		_via(u, "Nom ne ha abbastanza e se ne va.")
		await ev("ko", {"u": u})
	elif u.hp <= 0: await _abbattuto(u, da)
	return n

func _furia_su(e: Eroe, n: int) -> void:
	if e.furia < 0: return
	e.furia = clampi(e.furia + n, 0, 5)
	for s in e.attivi:
		if s.k == "furia": s.v = e.furia

func _abbattuto(u: Unita, da: Unita) -> void:
	if u.e:
		var e := u.e
		for s in e.attivi.duplicate():
			if s.k == "vita":
				u.hp = mini(s.v, e.max_hp())
				e.hp = u.hp
				togli_da(e.attivi, s)
				p.dico("Vita liquida! %s resta in piedi con %d PF." % [e.nome, e.hp], e.id)
				await ev("cura", {"u": u, "n": u.hp})
				return
		u.vivo = false
		e.ko = true
		e.hp = 0
		e.statistiche.ko += 1
		for s in e.attivi + e.bp: _libera(s)
		e.attivi = []
		e.bp = []
		e.buff = 0
		e.furia = -1
		if p.cfg.get("livello", 0) > 0:
			for s in e.bloccati: _libera(s)
			e.bloccati = []
			if e.id == "boomer": pass
		p.dico("%s è KO!" % e.nome, e.id)
		await ev("ko", {"u": u})
		if x.get("gabbia", false) and coda_g.size() > 0:
			var w: Eroe = coda_g.pop_front()
			await entra_eroe(w)
		if rimossi.size() > 0:
			var r: Eroe = rimossi.pop_front()
			await entra_eroe(r)
		if x.get("duello", false): x["duello_fine"] = true
		return
	u.vivo = false
	for s in u.azz: _libera(s)
	u.azz = []
	if u.lato == "g":
		p.dico("%s è sconfitto." % u.nome)
		await ev("ko", {"u": u})
		return
	if da and da.e:
		da.e.statistiche.sconfitti += 1
		if da.e.id == "tantrum" and not u.inerte: da.e.morti = mini(5, da.e.morti + 1)
		var c: Dictionary = da.e.ha_bott("collana")
		if not c.is_empty() and u.b.has("tipo"):
			if c.get("tipo", "") == "": c["tipo"] = u.b.tipo
			if c.tipo == u.b.tipo: c["conta"] = c.get("conta", 0) + 1
	p.dico("%s è sconfitto!" % u.nome)
	await ev("ko", {"u": u})
	if u.b.is_empty(): return
	if u.ha("nonmorto") and not u.rinato:
		fila.push_front({"id": u.b.id, "hp": 2, "rinato": true})
		p.dico("%s non è morto: tornerà." % u.nome)
		return
	if u.id == primo_corsia1: x["corsia1_caduta"] = true
	if x.get("duello", false): x["duello_fine"] = true
	if u.b.id == x.get("drago20", "-"): x["drago_caduto"] = true
	if (x.get("ritorno", false) or (x.get("ritorno_orchi", false) and u.b.tipo == "orco")) and round_n <= 3 and u.b.pt > 0:
		fila.append({"id": u.b.id})
		return
	sconfitti_qui.append(u.b.id)
	if u == tir: tir_sconfitto = true

func effetto(u: Unita, k: String, v := 1, da: Unita = null) -> bool:
	if u == null or not u.vivo or u.inerte: return false
	if k == "veleno" and u.b.get("id", "") == "drellen": return false
	if u.lato == "g" and k in Dati.NEGATIVI and sonica > 0:
		p.dico("La Purga sonica annulla %s." % Dati.EFFETTI[k])
		return false
	if u.e and da and da.lato == "n" and k in Dati.NEGATIVI:
		var s: Dictionary = u.e.ha_bott("spiriti")
		if not s.is_empty() and await p.si(u.e.i, "spiriti", "%s sta per subire %s: usi gli Spiriti di Ebon?" % [u.nome, Dati.EFFETTI[k]]):
			p.usa_bottino(u.e, s)
			return false
	u.eff[k] = v
	p.dico("%s: %s%s." % [u.nome, Dati.EFFETTI.get(k, k), " %d" % v if k in ["veleno", "debole"] else ""])
	await ev("effetto", {"u": u, "k": k})
	return true

# ------------------------------------------------------------------ turno dei nemici
func _inizio_turno_eff(u: Unita) -> void:
	if u.eff.has("veleno"):
		var v: int = u.eff.veleno
		if v > 1: u.eff.veleno = v - 1
		else: u.eff.erase("veleno")
		await danno(u, v, {"vero": true})
	if u.vivo and u.eff.has("sangue"): await danno(u, 1, {"vero": true})

func turno_nemico(u: Unita) -> void:
	u.eff.erase("scherno")
	u.eff.erase("intoccabile")
	u.eff.erase("argento")
	if u.ha("ritirata") and u.hp <= 3:
		# meglio il Veleno prima? decide il Gruppo: si applica prima, a suo favore
		pass
	await _inizio_turno_eff(u)
	if not u.vivo: return
	if u.eff.has("napalm"):
		var na: Dictionary = u.eff.napalm
		na.r -= 1
		await danno(u, 2, {})
		if na.r <= 0:
			u.eff.erase("napalm")
			for s in u.azz.duplicate():
				if s.k == "nap":
					u.azz.erase(s)
					_libera(s)
		if not u.vivo: return
	if u.ha("ritirata") and u.hp <= 3:
		u.vivo = false
		for s in u.azz: _libera(s)
		fila.push_front({"id": u.b.id})
		tir = null
		p.dico("%s si ritira e tornerà in piena forma." % u.nome)
		await ev("ko", {"u": u, "via": true})
		return
	if u.eff.has("stordito"):
		if u.trappola > 1: u.trappola -= 1
		else: u.eff.erase("stordito")
		p.dico("%s è Stordito e perde il turno." % u.nome)
		return
	if u.ha("recupera"): await _recupera(u, u.val("recupera"))
	if u.ha("richiamo") and u.richiami < u.val("richiamo"):
		u.richiami += 1
		_rinforzo(5 if u.b.pt == 20 else 1)
	# bersaglio e movimento
	var picch: Unita = null
	if u.ha("picchiata") and u.eff.has("volo"):
		var deb := _ordina(u, bersagliabili(u, true), "w")
		for t in deb:
			var lib := vicini(t.pos).filter(func(q): return in_pos(q) == null)
			if adiac(u.pos, t.pos): lib = [u.pos]
			if lib.size() > 0:
				lib.sort_custom(func(a, b): return dist(u.pos, a) < dist(u.pos, b))
				await _muovi(u, lib[0])
				picch = t
				p.dico("%s piomba su %s." % [u.nome, t.nome])
				break
	elif u.forma == "m" and not (x.get("fermi_r1", false) and round_n == 1) and not x.get("corsia1", false):
		await _insegui(u)
	if not u.vivo: return
	var bers := await _bersagli(u, picch)
	# Fumo, Risposta, Intercettare
	var veri := []
	for t in bers:
		var r = await _protezione(u, t)
		if r != null: veri.append(r)
		if not u.vivo: return
	bers = veri
	# abilità senza un momento preciso
	for a in u.b.ab:
		if a[2] > 0 or u.eff.has("disabile"): continue
		for t in bers:
			if t.vivo: await _abilita_su(u, t, a[0], a[1])
	# dadi
	tiro_nem = []
	var oss := 0
	var nd := maxi(0, u.dif - u.difese.size())
	var nuove := []
	for k in nd:
		var v: int = p.tira(Dati.D_DIF)
		tiro_nem.append({"t": "dif", "v": v})
		if v == 0: oss += 1
		else: nuove.append(v)
	var na2 := dadi_att(u)
	u.ispirato = 0
	var tiri := []
	for t in bers:
		var l := []
		var nn := na2
		if tattica() and u.forma == "d" and _coperto(u, t): nn = maxi(0, nn - 1)
		if tattica() and t.e:
			var att := 0
			for w in nemici():
				if w != u and not w.inerte and adiac(w.pos, t.pos): att += 1
			if att > 0 and u.forma == "m" and nn > 0: nn += 1
		for k in nn:
			var v2: int = p.tira(Dati.D_ATT)
			l.append(v2)
			tiro_nem.append({"t": "att", "v": v2})
			if v2 == 0: oss += 1
		if u.ha("frenesia") and nn > 0 and not 0 in l:
			for k in nn:
				var v3: int = p.tira(Dati.D_ATT)
				l.append(v3)
				tiro_nem.append({"t": "att", "v": v3})
				if v3 == 0: oss += 1
			p.dico("Frenesia! %s attacca ancora." % u.nome)
		tiri.append(l)
	var ft := ""
	if u.tiranno and not u.eff.has("disabile"):
		var ok := true
		if u.b.id == "drellen": ok = bers.size() > 0
		if u.b.id == "gendricks": ok = nemici().filter(func(w): return w.chip == "sfera").is_empty()
		if ok:
			ft = p.tira(Dati.TIRANNI[u.b.id].dado)
			tiro_nem.append({"t": "tir", "k": ft, "chi": u.b.id, "v": 0})
	if tiro_nem.size() > 0: await ev("tiro", {"u": u, "dadi": tiro_nem, "titolo": u.nome})
	for v in nuove: u.difese.append(v)
	# faccia del Tiranno che agisce prima dei Danni
	if ft == "mangia":
		p.dico("Om Nom! La Difesa del bersaglio sparisce.")
		for t in bers:
			if t.e: _via_difese(t.e)
	if _bp(u, "kabum", oss):
		p.dico("Kabum! I Gearloc volano via.")
		for t in gruppo():
			if t.e: await _scaglia(t, u.pos)
	# Danni
	var feriti := []
	for k in bers.size():
		var t: Unita = bers[k]
		var tot := 0
		for v in tiri[k]: tot += v
		if tot <= 0: continue
		var colpiti := [t]
		var lat := []
		if u.ha("vampa"): lat = vicini(t.pos)
		elif u.ha("bum"): lat = vicini(t.pos)
		if t.vivo:
			var o := {"da": u, "vero": ft == "cranio"}
			var h0 := t.hp
			await danno(t, tot, o)
			if t.hp < h0: feriti.append(t)
			await _colpito(u, t)
		for q in lat:
			var w := in_pos(q)
			if w == null or not w.vivo or w == t: continue
			await danno(w, tot if u.ha("vampa") else tot / 2, {"da": u})
		if t.vivo and t.e and not adiac(u.pos, t.pos):
			if not t.e.ha_bott("fionda").is_empty():
				var v4: int = p.tira(Dati.D_ATT)
				await ev("tiro", {"eroe": t.e.i, "dadi": [{"t": "att", "v": v4}], "titolo": "Lanciasassi"})
				if v4 > 0: await danno(u, v4, {"da": t, "att": true})
		if not u.vivo: break
	# abilità pagate con le Ossa
	if u.vivo and not u.eff.has("disabile"):
		for a in u.b.ab:
			if a[2] == 0 or oss < a[2] or a[0] == "kabum": continue
			match a[0]:
				"chiamaorchi": _rinforzo(5 if oss >= 2 else 1, true, func(n): return n.tipo == "orco")
				"maldestro":
					p.dico("%s si fa male da solo." % u.nome)
					await danno(u, a[1], {"vero": true})
				"recupera": await _recupera(u, a[1])
				"scherno": u.eff["scherno"] = 1
				"nascondi": u.eff["intoccabile"] = 1
				"ispira": _ispira(u, a[1])
				_:
					for t in bers:
						if t.vivo: await _abilita_su(u, t, a[0], a[1])
			if not u.vivo: break
	if u.vivo and ft != "": await _faccia_tiranno(u, ft, bers, feriti)
	if u.vivo:
		# reazioni alle unità del loro stesso lato (Vampa su un lupo)
		for t in bers:
			if t.vivo and t.lato == "n" and t.ha("sferzata") and t.persi > 0 and adiac(t.pos, u.pos): await danno(u, t.val("sferzata"), {"da": t})
	if not u.vivo: return
	# fine turno
	var corr := u.ha("corrosivo") or _bp(u, "corrosivo", oss)
	if corr:
		for t in bers:
			if t.vivo and t.e: _corrodi(t.e)
	if u.ha("ispira"): _ispira(u, u.val("ispira"))
	if u.ha("volo"):
		if u.eff.has("volo"): u.eff.erase("volo")
		else: u.eff["volo"] = 1
	u.eff.erase("debole")
	u.eff.erase("terrore")

func dadi_att(u: Unita) -> int:
	var n := u.att
	if u.b.get("att", 0) < 0: n = mini(round_n, 5) * (2 if u.rinato else 1)
	if u.ha("rabbia") and u.hp < u.hpmax: n += u.val("rabbia")
	if u.ha("razzia"): n += nemici().filter(func(w): return w != u and w.b.get("tipo", "") == "orco").size()
	n += u.ispirato - u.mod_att - u.eff.get("debole", 0)
	if x.get("arcieri", false) and u.forma == "d": n += 1
	return maxi(0, n)

func _bp(u: Unita, ab: String, oss: int) -> bool:
	if u.eff.has("disabile"): return false
	for a in u.b.ab:
		if a[0] == ab and a[2] > 0 and oss >= a[2]: return true
	return false

func _coperto(u: Unita, t: Unita) -> bool:
	# variante tattica: un alleato nella stessa colonna, più vicino al tiratore
	for w in unita:
		if w.vivo and w != t and w.lato == t.lato and w.pos >= 0 and w.col() == t.col() and absi(w.riga() - u.riga()) < absi(t.riga() - u.riga()): return true
	return false

func _recupera(u: Unita, n: int) -> void:
	var g := mini(n, u.hpmax - u.hp)
	if g > 0:
		u.hp += g
		p.dico("%s recupera %d PF." % [u.nome, g])
		await ev("cura", {"u": u, "n": g})

func _ispira(u: Unita, n: int) -> void:
	for k in range(ix + 1, ini.size()):
		var w: Unita = ini[k]
		if w.vivo and w.lato == "n" and not w.inerte:
			ini.remove_at(k)
			ini.insert(ix + 1, w)
			w.ispirato += n
			p.dico("%s ispira %s." % [u.nome, w.nome])
			return

func bersagliabili(u: Unita, qualsiasi := false) -> Array:
	var r := []
	for t in (gruppo() if u.lato == "n" else nemici()):
		if t.eff.has("intoccabile") or t.eff.has("volo"): continue
		if u.forma == "m" and not qualsiasi and not adiac(u.pos, t.pos): continue
		r.append(t)
	return r

func _ordina(u: Unita, l: Array, come: String) -> Array:
	var a := l.duplicate()
	if come == "f": a.sort_custom(func(m, n): return m.hp > n.hp if m.hp != n.hp else m.id < n.id)
	else: a.sort_custom(func(m, n): return m.hp < n.hp if m.hp != n.hp else m.id < n.id)
	return a

func _bersagli(u: Unita, picch: Unita) -> Array:
	var l := bersagliabili(u)
	if picch and picch in l: return [picch]
	if l.is_empty(): return []
	var m: String = u.b.mira
	var n := int(m) if m.is_valid_int() else 1
	var o := _ordina(u, l, m if n == 1 else "w")
	var sch := o.filter(func(t): return t.eff.has("scherno") and adiac(t.pos, u.pos))
	var r := []
	if sch.size() > 0:
		for k in n: r.append(sch[0])
		return r
	while r.size() < n and o.size() > 0:
		var pari := o.filter(func(t): return t.hp == o[0].hp)
		var t: Unita = o[0]
		if pari.size() > 1:
			var op := []
			for w in pari: op.append({"testo": w.nome, "u": w.id})
			var k: int = await p.scegli(p.capo(), "pareggio", "Parità: chi prende di mira %s?" % u.nome, op, {"minore": true, "batt": true, "nem": u})
			if k >= 0: t = pari[k]
		r.append(t)
		o.erase(t)
	return r

func _muovi(u: Unita, q: int) -> void:
	if q == u.pos: return
	var da := u.pos
	u.pos = q
	await ev("muovi", {"u": u, "da": da, "a": q})
	if x.get("spuntoni", false) and u.lato == "n": await danno(u, 1, {"vero": true})

func _insegui(u: Unita) -> void:
	var l := bersagliabili(u, true)
	for t in l:
		if adiac(u.pos, t.pos): return
	if l.is_empty(): return
	var dg: bool = u.b.diag or diag_ora()
	var r := raggiungi(u.pos, 15, dg)
	var best := []
	var bd := 99
	for t in l:
		var d0 := 99
		for q in vicini(t.pos):
			if r.has(q): d0 = mini(d0, r[q])
		if d0 < bd:
			bd = d0
			best = [t]
		elif d0 == bd and d0 < 99: best.append(t)
	if best.is_empty() or bd >= 99: return
	var m: String = u.b.mira
	var t: Unita = _ordina(u, best, "f" if m == "f" else "w")[0]
	# passo più breve verso una casella accanto al bersaglio
	var arrivi := vicini(t.pos).filter(func(q): return r.has(q) and r[q] == bd)
	var fine: int = arrivi[0]
	var o := []
	if bd <= 2 and arrivi.size() > 1:
		for q in arrivi: o.append({"testo": "Posizione", "pos": q})
		var k: int = await p.scegli(p.capo(), "strada", "Dove si mette %s?" % u.nome, o, {"minore": true, "batt": true, "nem": u})
		if k >= 0: fine = arrivi[k]
	# ricostruisce il percorso all'indietro
	var via := [fine]
	while r.get(via[0], 0) > 1:
		for q in vicini(via[0], dg):
			if r.get(q, 99) == r[via[0]] - 1:
				via.push_front(q)
				break
	for k in mini(2, via.size()):
		await _muovi(u, via[k])
		if not u.vivo: return

func _protezione(u: Unita, t: Unita):
	if t.e == null: return t
	var e := t.e
	for s in e.attivi.duplicate():
		if s.k == "inter":
			var pk: Eroe = p.eroi[s.di]
			if pk != e and pk.u and pk.u.vivo:
				s.v -= 1
				if s.v <= 0: togli_da(e.attivi, s)
				p.dico("Picket intercetta l'attacco contro %s!" % e.nome, "picket")
				await ev("effetto", {"u": pk.u, "k": "inter"})
				return pk.u
	for s in e.attivi.duplicate():
		if s.k == "fumo":
			s.v -= 1
			if s.v <= 0: togli_da(e.attivi, s)
			p.dico("Il fumo nasconde %s: %s manca." % [e.nome, u.nome], e.id)
			await ev("parato", {"u": t})
			return null
	if adiac(u.pos, t.pos):
		var rp := e.attivi.filter(func(s): return s.k == "rip")
		if rp.size() > 0:
			var o := [{"testo": "Sì"}, {"testo": "No"}]
			if rp.size() > 1: o.insert(1, {"testo": "Sì, e usa anche la seconda: 3 Danni"})
			var k: int = await p.scegli(e.i, "risposta", "%s attacca Picket: usi Risposta per evitare tutto?" % u.nome, o, {"batt": true, "nem": u, "due": rp.size() > 1})
			if k >= 0 and k < o.size() - 1:
				togli_da(e.attivi, rp[0])
				p.dico("Picket evita tutto con Risposta!", e.id)
				await ev("parato", {"u": t})
				if o.size() > 2 and k == 1:
					togli_da(e.attivi, rp[1])
					await danno(u, 3, {"da": t})
				return null
	return t

func _abilita_su(u: Unita, t: Unita, k: String, v: int) -> void:
	match k:
		"veleno": await effetto(t, "veleno", v, u)
		"indebolisci": await effetto(t, "debole", v, u)
		"stordisci": await effetto(t, "stordito", 1, u)
		"dispetto":
			if t.e:
				for q in v:
					var l := t.e.attivi.filter(func(s): return s.k != "furia")
					if l.is_empty(): break
					var o := []
					for s in l: o.append({"testo": nome_spazio(s), "s": s})
					var j: int = await p.scegli(t.e.i, "togli", "Dispetto! Quale dado perde %s?" % t.nome, o, {"minore": true, "batt": true})
					if j >= 0:
						togli_da(t.e.attivi, l[j])
						p.dico("%s perde %s dagli spazi Attivi." % [t.nome, nome_spazio(l[j])], t.e.id)
			else:
				for q in v: t.difese.pop_back()
		"limita":
			if t.e:
				var o2 := []
				for s in ["att", "dif", "des", "hp"]:
					if t.e.dado(s) > 0: o2.append({"testo": NOMI_ST[s] + " +%d" % t.e.dado(s), "s": s})
				if o2.is_empty(): return
				var j2: int = await p.scegli(t.e.i, "limita", "Limita! Quale dado Caratteristica perdi per questa battaglia?", o2, {"batt": true})
				var s2: String = o2[maxi(0, j2)].s
				t.e.tolti[s2] = true
				p.dico("%s perde il dado %s per questa battaglia." % [t.nome, NOMI_ST[s2]], t.e.id)
				if s2 == "hp":
					t.hpmax = t.e.max_hp()
					t.hp = mini(t.hp, t.hpmax)
					t.e.hp = t.hp

const NOMI_ST := {"hp": "Salute", "des": "Destrezza", "att": "Attacco", "dif": "Difesa"}

func nome_spazio(s: Dictionary) -> String:
	if s.t == "dif": return "Difesa %d" % s.v
	return p.eroi[s.di].d.ab[s.n][0] if s.n > 0 else str(s.k)

func _via_difese(e: Eroe) -> void:
	for s in e.attivi.duplicate():
		if s.k == "dif" or s.k == "difa": togli_da(e.attivi, s)

func _corrodi(e: Eroe) -> void:
	for s in e.attivi.duplicate():
		if s.k == "dif":
			e.es_dif += 1
			e.attivi.erase(s)
			p.dico("Corrosivo: un dado Difesa di %s si esaurisce." % e.nome, e.id)
		elif s.k == "difa": togli_da(e.attivi, s)

func _colpito(u: Unita, t: Unita) -> void:
	# reazioni di Tantrum quando è colpito da un nemico adiacente
	if t.e == null or not t.vivo or not adiac(u.pos, t.pos): return
	for s in t.e.attivi.duplicate():
		if not u.vivo: return
		if s.k == "arvel":
			togli_da(t.e.attivi, s)
			await effetto(u, "veleno", s.v, t)
		elif s.k == "sfer":
			togli_da(t.e.attivi, s)
			p.dico("Tantrum restituisce il colpo!", t.e.id)
			await danno(u, s.v, {"da": t})

func _scaglia(t: Unita, da: int) -> void:
	var best := t.pos
	var bd := dist(t.pos, da)
	for q in 16:
		if in_pos(q) == null and dist(q, da) > bd:
			bd = dist(q, da)
			best = q
	if best != t.pos: await _muovi(t, best)

func _faccia_tiranno(u: Unita, ft: String, bers: Array, feriti: Array) -> void:
	var k := ft.split(" ")[0]
	var nf: Array = Dati.TIRANNI[u.b.id].facce[k]
	if k in ["mangia", "cranio"]: return
	p.dico("%s: %s." % [u.nome, nf[0]])
	match k:
		"clava":
			for t in bers:
				if t.vivo:
					await _scaglia(t, u.pos)
					await danno(t, 1, {"vero": true, "da": u})
		"ampolla":
			for t in bers:
				if t.vivo and t.eff.has("veleno") and not p.persist.has("antidoto"): t.eff.veleno = 3
		"veleno":
			for t in bers:
				if t.vivo: await effetto(t, "veleno", 2, u)
		"argento": u.eff["argento"] = 1
		"ululato":
			var pu := ini.find(u)
			for j in range(0, ini.size()):
				if ini[j].lato == "n" and ini[j] != u and j - 1 > pu:
					var w: Unita = ini[j]
					ini.remove_at(j)
					ini.insert(j - 1, w)
		"corno": _rinforzo(5 if p.grande() else 1)
		"bomba":
			var f: Unita = _ordina(u, nemici(), "f")[0]
			var q0 := f.pos
			if f != u: await danno(f, 3, {})
			for q in vicini(q0):
				var w2 := in_pos(q)
				if w2 and w2.vivo and w2 != u: await danno(w2, 3, {})
		"sfera":
			var lane := int(ft.split(" ")[1])
			for r in 4:
				var q1: int = r * 4 + COL_CORSIA[lane]
				if in_pos(q1) == null:
					await entra_nemico({"inerte": true, "nome": "Sfera", "chip": "sfera", "hp": 3 if p.persist.has("sfera3") else 4}, q1)
					break
		"mander":
			var kb := nemici().filter(func(w): return w.b.get("id", "").begins_with("kobold"))
			if kb.size() > 0:
				var c: Unita = _ordina(u, kb, "w")[0]
				await danno(c, 1, {})
				if c.vivo:
					var g := gruppo()
					g.sort_custom(func(a, b): return dist(a.pos, c.pos) < dist(b.pos, c.pos))
					for t2 in g:
						var lib := vicini(t2.pos).filter(func(q): return in_pos(q) == null)
						if adiac(c.pos, t2.pos): lib = [c.pos]
						if lib.size() > 0:
							lib.sort_custom(func(a, b): return dist(c.pos, a) < dist(c.pos, b))
							await _muovi(c, lib[0])
							await danno(t2, 2, {"da": c})
							break
		"rabbia":
			for e2 in u.eff.keys(): u.eff.erase(e2)
			for s in 2:
				var mig := u.pos
				for q in vicini(u.pos, diag_ora()):
					if in_pos(q) == null and dist(q, 0) < dist(mig, 0): mig = q
				await _muovi(u, mig)
			await _recupera(u, 3)
		"mantello":
			if gruppo().size() >= 2:
				for j in ini.size():
					var w3: Unita = ini[(ix + 1 + j) % ini.size()]
					if w3.vivo and w3.e and w3.pos >= 0:
						var q2 := w3.pos
						p.dico("Duster fa sparire %s!" % w3.nome)
						w3.vivo = false
						w3.pos = -1
						rimossi.append(w3.e)
						await ev("ko", {"u": w3, "via": true})
						await _muovi(u, q2)
						break
		"pugnale":
			for t in feriti:
				if t.vivo: await effetto(t, "sangue", 1, u)

# ------------------------------------------------------------------ alleati senza plancia (Mercante, Golem)
func turno_alleato(u: Unita) -> void:
	var passi := 2
	var r := raggiungi(u.pos, passi, u.b.get("diag", false) or diag_ora())
	r[u.pos] = 0
	var o := []
	for q in r:
		for t in bersagliabili(u, true):
			if adiac(q, t.pos): o.append({"testo": "%s attacca %s" % [u.nome, t.nome], "u": t.id, "pos": q})
	o.append({"testo": "Resta fermo", "pos": u.pos})
	var viste := {}
	var o2 := []
	for c in o:
		var kk: int = c.get("u", -1)
		if viste.has(kk): continue
		viste[kk] = true
		o2.append(c)
	var k: int = await p.scegli(p.capo(), "alleato", "%s: che cosa fa?" % u.nome, o2, {"batt": true})
	if k < 0: return
	await _muovi(u, o2[k].pos)
	var dadi := []
	for q in maxi(0, u.dif - u.difese.size()):
		var v: int = p.tira(Dati.D_DIF)
		dadi.append({"t": "dif", "v": v})
		if v > 0: u.difese.append(v)
	var tot := 0
	if o2[k].has("u"):
		for q in u.att:
			var v2: int = p.tira(Dati.D_ATT)
			dadi.append({"t": "att", "v": v2})
			tot += v2
	if dadi.size() > 0: await ev("tiro", {"u": u, "dadi": dadi, "titolo": u.nome})
	if tot > 0:
		for t in nemici():
			if t.id == o2[k].u:
				await danno(t, tot, {"da": u, "att": true})
				if t.vivo and t.ha("sferzata") and t.persi > 0: await danno(u, t.val("sferzata"), {"da": t})

func _dif_dado(e: Eroe) -> int:
	var v: int = p.tira(Dati.D_DIF)
	if not e.ha_bott("armatura").is_empty():
		if v == 1: v = 2
		elif v == 0: v = 1
	return v

func dado_unita(u: Unita) -> int: return dadi_att(u) if u.lato == "n" else u.att

class_name Battaglia
extends RefCounted
## Una battaglia sul Tappeto: Fila, Iniziativa, turni dei nemici e dei Gearloc, abilità.
## Posizioni 0-15: riga 0 nemici a distanza, 1 nemici in mischia, 2 Gearloc in mischia, 3 Gearloc a distanza.

const COL_CORSIA := {1: 1, 2: 2, 3: 0, 4: 3}
const ZATTERA := {1: [0, 12], 2: [15, 3], 3: [2, 14], 4: [13, 1]}      # corsia -> [mischia, distanza] sulla zattera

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
var terreno := ""             # "" tappeto base, "terra" o "acqua" (Undertow: sei posizioni laterali, 16-21)
var relitti := {}             # posizioni rotte della zattera
var dadi_bott: Array = []     # posizioni con il dado Bottino
var bombe: Array = []         # bombe a orologeria: {"pos", "n"}
var dadi_t: Array = []        # dadi Tiranno con un turno proprio (Nobulous e Abominio)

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
## posizioni laterali: 16, 18, 20 a sinistra (numeri 1, 3, 5) e 17, 19, 21 a destra (2, 4, 6)
static func lati(pos: int) -> Array:
	var k := (pos - 16) / 2
	var c := 0 if pos % 2 == 0 else 3
	var r := [k * 4 + c, (k + 1) * 4 + c]
	if pos - 2 >= 16: r.append(pos - 2)
	if pos + 2 <= 21: r.append(pos + 2)
	return r
## come vic(), ma tiene conto delle posizioni laterali di questa battaglia
func vic(pos: int, diag := false) -> Array:
	if terreno == "": return vicini(pos, diag)
	if pos >= 16: return lati(pos)
	var r := vicini(pos, diag)
	for q in range(16, 22):
		if pos in lati(q): r.append(q)
	return r
## può entrare di sua volontà (o essere spinto) in una posizione laterale?
func puo_stare(u: Unita, q: int) -> bool:
	if q < 16: return true
	if terreno == "" or u == null: return false
	if u.lato == "g" and x.get("liane", false): return true
	if x.has("lati_soli") and not q in x.lati_soli: return false
	var t: String = u.b.get("tipo", "")
	if terreno == "terra": return t == "mech"
	return t == "krelln" or (t == "mech" and x.get("mech_acqua", false))
func di_lato(u: Unita) -> bool: return puo_stare(u, 16) and u.lato == "n" or (u.lato == "g" and u.b.get("tipo", "") == "mech" and terreno == "terra")
func libere(pos: int, u: Unita) -> Array: return vic(pos).filter(func(q): return in_pos(q) == null and puo_stare(u, q))
static func adiac(a: int, b: int) -> bool:
	if a >= 16: return b >= 0 and b in lati(a)
	if b >= 16: return a >= 0 and a in lati(b)
	return a >= 0 and b >= 0 and absi(a / 4 - b / 4) + absi(a % 4 - b % 4) == 1
static func dist(a: int, b: int) -> int:
	if a >= 16 and b >= 16 and a % 2 == b % 2: return absi(a - b) / 2
	if a >= 16:
		var l := lati(a)
		return 1 + mini(dist(l[0], b), dist(l[1], b))
	if b >= 16: return dist(b, a)
	return absi(a / 4 - b / 4) + absi(a % 4 - b % 4)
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
func raggiungi(da: int, passi: int, diag: bool, chi: Unita = null) -> Dictionary:
	if terreno != "": return _raggiungi_u(da, passi, diag, chi)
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

## con zattera e posizioni laterali: il valore è il costo in Movimento (posizioni rotte e uscita dall'acqua costano 1 in più ai Gearloc)
func _raggiungi_u(da: int, passi: int, diag: bool, chi: Unita) -> Dictionary:
	var g: bool = chi != null and chi.lato == "g" and terreno == "acqua"
	if g and chi.e and not chi.e.ha_bott("maschera").is_empty(): g = false
	var r := {da: 0}
	var fr := [da]
	while fr.size() > 0:
		var q: int = fr.pop_front()
		var l := vic(q, diag)
		if x.get("liane", false) and chi and chi.lato == "g" and q >= 16: l.append(q + 1 if q % 2 == 0 else q - 1)
		for v in l:
			if in_pos(v) != null or not puo_stare(chi, v): continue
			if x.get("liane", false) and chi and chi.lato == "g" and v < 16: continue
			if q == da and da >= 16 and v >= 16 and chi and chi.lato == "g" and not x.get("liane", false) and chi.b.get("tipo", "") != "mech": continue
			var c: int = r[q] + 1
			if g and relitti.has(v): c += 1
			if g and q >= 16: c += 1
			if c <= passi and c < r.get(v, 99):
				r[v] = c
				fr.append(v)
	r.erase(da)
	return r

# ------------------------------------------------------------------ svolgimento
func combatti() -> bool:
	p.batt = self
	p.stat.battaglie += 1
	p.fase = "battaglia"
	terreno = x.get("terreno", "")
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
		if e.i in p.persist.get("kakler", []): e.es_att = 99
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
		await _prima_batt(e)
	for o_ in x.get("ostacoli", []):
		var os_ := _nuova("x", o_.get("nome", "Roccia"))
		os_.inerte = true
		os_.chip = o_.get("chip", "roccia%d" % (1 + unita.size() % 4))
		os_.hp = o_.get("hp", 0)
		os_.hpmax = os_.hp
		os_.pos = o_.pos
		await ev("entra", {"u": os_})
	if x.has("relitti"):
		for q in x.relitti: relitti[q] = true
	if x.has("masso_pos"):
		var ma := _nuova("x", "Masso")
		ma.inerte = true
		ma.chip = "roccia2"
		ma.pos = x.masso_pos
		x["masso"] = ma
		await ev("entra", {"u": ma})
	await _scoiattolo()
	# nemici messi a mano (Tiranni, ratti, figure)
	for s in x.get("sul_tappeto", []):
		await entra_nemico(s, s.get("pos", -1))
	if x.get("regina", false): await metti_guardia(4 if p.persist.has("guardia_debole") else 0)
	if x.has("amalgama_id"):
		x["amalgama"] = await entra_nemico({"id": x.amalgama_id, "corsia": 1}, 1)
		x.amalgama.nome = "Amalgamech: " + x.amalgama.nome
	await _riempi(true)
	x.erase("riservate")
	# Gearloc
	var quanti := 0
	var massimo: int = x.get("max_g", 9)
	var tutti: Array = p.eroi.filter(func(e): return e.hp > 0)
	if x.has("solo_eroe"): tutti = tutti.filter(func(e): return e.i == x.solo_eroe)
	if x.has("gol"): tutti = []
	if x.has("capo_fuori"): tutti = tutti.filter(func(e): return e.i != x.capo_fuori)
	if x.get("koll", false) and tutti.size() > 1:
		for e in tutti.duplicate():
			if tutti.size() > 1 and not await p.si(e.i, "entra_ora", "%s: entri in battaglia dall'inizio?" % e.nome, {"testo": "I nemici normali sul tappeto non superano mai il numero dei Gearloc in campo. Potrai entrare alla fine di ogni round."}): tutti.erase(e)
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
		if u.inerte or u.senza_ini or u.coperto: continue
		var v := 0.0
		if u.lato == "n":
			v = u.b.ini + (5 - u.corsia) * 0.01
			if u.b.id == "duster": v = 99
			if x.get("distanza_prima", false) and u.forma == "d": v += 50
			if x.get("prima_forma", "") == u.forma: v += 50
		elif u.e:
			var t: int = p.tira(u.e.d.ini)
			await ev("tiro", {"eroe": u.e.i, "dadi": [{"t": "ini", "v": t}], "titolo": "Iniziativa"})
			var ol: Dictionary = u.e.ha_bott("oli")
			if not ol.is_empty() and t <= 3 and await p.si(u.e.i, "occhiali", "%s ha tirato %d: usi gli Oli non essenziali per rilanciare?" % [u.e.nome, t]):
				p.usa_bottino(u.e, ol)
				t = p.tira(u.e.d.ini)
				await ev("tiro", {"eroe": u.e.i, "dadi": [{"t": "ini", "v": t}], "titolo": "Iniziativa"})
			v = t + 0.5
		elif u.di_chi:
			v = p.tira([3, 3, 3, 6, 6, 6]) + 0.45
			await ev("tiro", {"eroe": u.di_chi.i, "dadi": [{"t": "ab", "n": 13, "f": 0 if v < 5 else 3, "v": int(v)}], "titolo": "Iniziativa di Nightshade"})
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
		if e.id == "dusterg" and e.piu and await p.si(e.i, "ombra_inizio", "Tessitrice d'ombre: Duster comincia Intoccabile?", {"batt": true}): u.eff["intoccabile"] = 1
	for u in nemici():
		if x.has("bomba_trono") and u.trono > 0:
			u.trono = 0
			p.dico("BOOM! La bomba del Re distrugge il Trono.")
	p.dico("Comincia la battaglia.")
	await ev("battaglia", {})
	await _dopo_schieramento()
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
		if not inizio and (canto("ferma") > 0 or x.get("sbarrato", 0) == round_n): break
		if x.get("koll", false) and Dati.nemico(fila[0].id).pt > 0 and nemici().filter(func(u): return not u.tiranno).size() >= gruppo().filter(func(u): return u.e != null).size(): break
		if x.has("ferma_barnacle") and fila[0].id == "barnacle":
			if x.ferma_barnacle == round_n or fila.size() > 1: break
		var n: int = nemici().filter(func(u): return not u.inerte and not u.fuori_conto).size() + rit.size()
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
	for c in ([1, 3] if x.get("due_corsie", false) else [1, 2, 3, 4]):
		var occ = corsie.get(-1, 0) == c
		for u in nemici():
			if u.corsia == c and not u.inerte and not u.fuori_conto: occ = true
		if not occ: return c
	return 1

func _lib(q: int) -> bool: return in_pos(q) == null and not q in x.get("riservate", [])
func posto_nemico(forma: String, corsia: int) -> int:
	if x.get("accanto", false):
		for q in [8, 10, 5, 13]:
			if _lib(q): return q
	if x.get("coperti", false):
		for c in [1, 2, 3, 4]:
			if _lib(COL_CORSIA[c]): return COL_CORSIA[c]
	if x.get("corsia1", false):
		for q in ([5, 1] if x.get("fila_indiana", false) or forma == "m" else [1, 5]):
			if _lib(q): return q
		return -1
	if terreno == "acqua":
		var z: Array = ZATTERA[corsia]
		if _lib(z[0 if forma == "m" else 1]): return z[0 if forma == "m" else 1]
		for k in ([0, 1] if forma == "m" else [1, 0]):
			for c in [1, 2, 3, 4]:
				if _lib(ZATTERA[c][k]): return ZATTERA[c][k]
		for q in 16:
			if _lib(q): return q
		return -1
	var r := 1 if forma == "m" else 0
	if x.get("nebbia", false) and round_n == 1: r = 3
	var q0: int = r * 4 + COL_CORSIA[corsia]
	if _lib(q0): return q0
	for c in [1, 2, 3, 4]:
		if _lib(r * 4 + COL_CORSIA[c]): return r * 4 + COL_CORSIA[c]
	r = 1 - mini(r, 1)
	for c in [1, 2, 3, 4]:
		if _lib(r * 4 + COL_CORSIA[c]): return r * 4 + COL_CORSIA[c]
	for q in 16:
		if _lib(q): return q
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
	u.tiranno = b.pt == 0 and not (b.id.begins_with("tent") or b.id == "abominio")
	u.fuori_conto = c.get("fuori_conto", false)
	u.senza_ini = c.get("senza_ini", false)
	u.coperto = x.get("coperti", false)
	if b.id == "volkesh" and x.has("collera"): pass
	if c.has("via_ab"): u.b.ab = []
	if x.has("due_pf"):
		u.hp = mini(2, u.hp)
		u.hpmax = u.hp
	if x.get("mezzi_krelln", false) and b.tipo == "krelln": u.hp = maxi(1, u.hp / 2)
	if x.get("artiglio", false): u.hp = maxi(1, u.hp - 1)
	if p.persist.has("tent_deboli") and b.id in ["tent3", "tent4"] and x.get("tiranno_batt", false):
		u.hp -= 2
		u.hpmax = u.hp
	if b.id == "nobulous" and p.persist.get("nob_pf", 0) > 0:
		u.hp += p.persist.nob_pf
		u.hpmax = u.hp
	if c.has("piu_hp"): x["segnato"] = u.id
	if c.get("stella", false): x["stella_u"] = u.id
	if x.has("meno_hp"): u.hp = maxi(1, u.hp - x.meno_hp)
	if u.tiranno:
		tir = u
		if b.id == "goblin_king": u.trono = c.get("trono", 0)
	if dove >= 0: u.pos = dove
	elif di_lato(u) and not (terreno == "terra" and b.id in ["nobulous", "abominio"]): u.pos = await _posto_laterale(u)
	else: u.pos = posto_nemico(u.forma, u.corsia)
	if u.pos < 0:
		unita.erase(u)
		fila.push_front(c)
		return null
	if b.arm and not x.get("no_corazza", false):
		var ar: int = b.dif
		for e in p.eroi:
			if not e.ha_bott("tuta").is_empty(): ar = maxi(0, b.dif - 1)
		_corazza(u, ar)
	p.dico("Entra %s%s." % [u.nome, "" if u.pos >= 16 else " (corsia %d)" % u.corsia])
	await ev("entra", {"u": u})
	await _all_ingresso(u, c)
	if u.corsia == 1 and primo_corsia1 == 0:
		primo_corsia1 = u.id
		if x.get("debole_corsia1", false): u.eff["debole"] = 2
	if dopo:
		if u.senza_ini or u.coperto: pass
		elif u.tiranno or b.pt == 20 or b.id == "abominio": ini.push_front(u)
		else: _in_coda(u)
	for k in (0 if c.get("extra", -1) == 0 else b.extra):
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
	if x.has("posti_g"):
		for q in x.posti_g:
			if in_pos(q) == null: cand.append(q)
	if x.has("un_g_acqua") and u.pos < 0 and x.un_g_acqua == e.i:
		cand = range(16, 22).filter(func(q): return in_pos(q) == null)
	if cand.is_empty() and terreno == "acqua" and e.id != "dusterg":
		for q in range(4, 12):
			if in_pos(q) == null: cand.append(q)
	if cand.is_empty() and e.id == "dusterg" and not x.get("corsia1", false):
		for q in 16:
			if in_pos(q) == null: cand.append(q)
	if cand.size() > 0:
		for q in cand: o.append({"testo": "Posizione", "pos": q})
		var kk: int = await p.scegli(e.i, "piazza", "%s: dove ti schieri?" % e.nome, o, {"batt": true})
		if kk >= 0: u.pos = o[kk].pos
	elif x.get("corsia1", false):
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
			if u.vivo and u.pos >= 0 and not u.inerte and u.b.get("tipo", "") != "mech" and not (u.e and u.e.birra_turni > 0):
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
			elif u.dado_t != "": await _turno_dado(u)
			elif u.lato == "n": await turno_nemico(u)
			elif u.e: await TurnoEroe.new(self, u.e).gioca()
			else: await turno_alleato(u)
			if u.e and u.e.bis and u.vivo and esito == "":
				u.e.bis = false
				p.dico("%s gioca un altro turno!" % u.nome, u.e.id)
				for w in unita: w.azzera_turno()
				await ev("turno", {"u": u})
				await TurnoEroe.new(self, u.e).gioca()
				u.e.bis = false
		await _passa(u)
	await _chiudi_round()

func _passa(u: Unita) -> void:
	_dopo_turno()
	if x.has("guardia") and esito == "" and not p.fermata: await _pattuglia()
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
	await _inizio_round_u()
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
	await _fine_round_u()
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
	await _entrate_u()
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
	if x.get("salvo_tutti", false): return
	if x.has("vince_se"):
		if x.vince_se.call(self):
			esito = "v"
			return
	if x.get("tiranno_batt", false): pass
	elif nemici().filter(func(u): return not u.senza_conta).is_empty() and fila.is_empty():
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
		e.bis = false
		e.fine_batt()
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
		if n.pt > 0 and not idn in x.get("non_contare", []):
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
	if u.lato == "x":
		if not (o.get("att", false) or (da and da.lato == "n" and x.get("effigie", false))) or u.hpmax <= 0: return 0
		return await perdi(u, n, da)
	if u.lato == "n" and u.b.has("ab") and u.ha("inganno"):
		for w in nemici():
			if w != u and w.ha("inganno"):
				p.dico("Inganno! Il colpo a %s ferisce %s." % [u.nome, w.nome])
				u = w
				break
	if o.get("att", false) and u.ha("schiva"):
		p.dico("%s schiva i dadi Attacco." % u.nome)
		await ev("parato", {"u": u})
		return 0
	if u.e and da and da.lato == "n" and x.get("barriera", false) and not vero:
		n -= 1
		if n <= 0:
			await ev("parato", {"u": u})
			return 0
	if x.get("dormono", false) and u.lato == "n" and u.eff.has("stordito") and o.get("att", false): n *= 2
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
	var tolti_ := await perdi(u, n, da)
	if tolti_ > 0 and u.eff.has("rovente") and da and da != u and da.vivo and adiac(da.pos, u.pos):
		p.dico("La pelle rovente scotta %s." % da.nome)
		await danno(da, tolti_, {})
	if u.eff.has("stordito") and x.get("dormono", false): u.eff.erase("stordito")
	return tolti_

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
	if u.ha("scortata") and x.has("guardia") and x.guardia != null and x.guardia.vivo: n = mini(n, u.hp - 1)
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
			if s.k == "finta":
				u.hp = 2
				e.hp = 2
				togli_da(e.attivi, s)
				u.eff["intoccabile"] = 1
				p.dico("Finta morte! Duster resta a 2 PF.", e.id)
				await ev("cura", {"u": u, "n": 2})
				return
			if s.k == "vita":
				u.hp = mini(s.v, e.max_hp())
				e.hp = u.hp
				togli_da(e.attivi, s)
				p.dico("Vita liquida! %s resta in piedi con %d PF." % [e.nome, e.hp], e.id)
				await ev("cura", {"u": u, "n": u.hp})
				return
		if p.persist.get("tenacia", false):
			p.persist.erase("tenacia")
			u.hp = 1
			e.hp = 1
			p.dico("Determinazione dei Gearloc! %s resta a 1 PF." % e.nome, e.id)
			return
		await _ultimo_colpo(e, u)
		u.vivo = false
		e.ko = true
		e.hp = 0
		e.prep_via()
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
	if u.di_chi:
		u.di_chi.lupa_hp = 0
		u.di_chi.lupa_giu = true
		u.di_chi.lupa = null
	if u.lato == "x":
		p.dico("%s: distrutto!" % u.nome)
		await ev("ko", {"u": u})
		if da and da.e and u.nome == "Effigie del Re Goblin": x["effigie_di"] = da.e.i
		return
	if u.lato == "g":
		p.dico("%s è sconfitt%s." % [u.nome, Dati.fine_o(u.b.get("id", ""))])
		await ev("ko", {"u": u})
		return
	if da and da.e:
		da.e.statistiche.sconfitti += 1
		if da.e.id == "tantrum" and not u.inerte: da.e.morti = mini(5, da.e.morti + 1)
		var c: Dictionary = da.e.ha_bott("collana")
		if not c.is_empty() and u.b.has("tipo"):
			if c.get("tipo", "") == "": c["tipo"] = u.b.tipo
			if c.tipo == u.b.tipo: c["conta"] = c.get("conta", 0) + 1
	p.dico("%s è sconfitt%s!" % [u.nome, Dati.fine_o(u.b.get("id", ""))])
	await ev("ko", {"u": u})
	if u.b.is_empty(): return
	if u.b.has("ab") and u.b.ab.any(func(a): return a[0] == "tesoro") and not x.get("niente_tesoro", false) and dadi_bott.size() < 1: dadi_bott.append(u.pos)
	if x.get("bott_ko", false) and da and da.e:
		var bk := p.pesca_bottino()
		if bk != "":
			var nb := p.nuovo_bott(bk)
			nb["presto"] = true
			await p.dai_bottino(da.e, nb)
	if await _ko_u(u): return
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
	if u.b.get("tipo", "") == "mech" and k in ["veleno", "debole", "terrore", "stordito", "sangue"]:
		p.dico("%s è una macchina: nessun effetto." % u.nome)
		return false
	if k in Dati.NEGATIVI and canto("pulisci", u) > 0:
		p.dico("L'assedio di Caron protegge %s." % u.nome)
		return false
	if u.e and k == "veleno" and terreno == "acqua" and not u.e.ha_bott("maschera").is_empty(): return false
	if u.e and k in Dati.NEGATIVI:
		for sr in u.e.bloccati.duplicate():
			if sr.k == "radici":
				sr.v -= 1
				if sr.v <= 0: togli_da(u.e.bloccati, sr)
				p.dico("Radici amare: %s evita %s." % [u.nome, Dati.EFFETTI[k]], u.e.id)
				return false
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
	if u.vivo and u.eff.has("incendiato"):
		u.eff.erase("incendiato")
		p.dico("%s è in fiamme!" % u.nome)
		await danno(u, 3, {"vero": true})

func turno_nemico(u: Unita) -> void:
	u.eff.erase("scherno")
	u.eff.erase("intoccabile")
	u.eff.erase("argento")
	u.eff.erase("rovente")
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
	if u.ha("ripara"): _ripara(u)
	if u.ha("cieco"):
		var vc := (gruppo() if u.lato == "n" else nemici()).filter(func(w): return adiac(w.pos, u.pos) and not w.eff.has("volo"))
		if vc.size() > 0:
			var tc: Unita = _ordina(u, vc, "f")[0]
			p.dico("Colpo cieco di %s su %s." % [u.nome, tc.nome])
			await danno(tc, u.val("cieco"), {"da": u})
			if not u.vivo or esito != "": return
	if u.ha("richiamo") and u.richiami < u.val("richiamo"):
		u.richiami += 1
		_rinforzo(5 if u.b.pt == 20 else 1)
	# bersaglio e movimento
	var picch: Unita = null
	if u.ha("picchiata") and u.eff.has("volo"):
		var deb := _ordina(u, bersagliabili(u, true), "w")
		for t in deb:
			var lib := libere(t.pos, u)
			if adiac(u.pos, t.pos): lib = [u.pos]
			if lib.size() > 0:
				lib.sort_custom(func(a, b): return dist(u.pos, a) < dist(u.pos, b))
				await _muovi(u, lib[0])
				picch = t
				p.dico("%s piomba su %s." % [u.nome, t.nome])
				break
	elif u.eff.has("fermo"):
		u.eff.erase("fermo")
		p.dico("%s è bloccato e non si muove." % u.nome)
	elif u.b.tipo == "krelln" and terreno == "acqua": await _nuota(u)
	elif u.forma == "m" and not (x.get("fermi_r1", false) and round_n == 1) and not x.get("corsia1", false) and not u.senza_ini:
		await _insegui(u)
	if not u.vivo: return
	if u.ha("detona") and u.hp < u.hpmax:
		p.dico("%s si fa esplodere!" % u.nome)
		await ev("esplosione", {"pos": u.pos, "n": u.val("detona")})
		var dq := vic(u.pos)
		u.hp = 0
		await _abbattuto(u, null)
		for q in dq:
			var we := in_pos(q)
			if we and we.vivo and we.lato != "x": await danno(we, u.val("detona"), {"vero": true})
		return
	var bers := await _bersagli(u, picch)
	# Fumo, Risposta, Intercettare
	var veri := []
	for t in bers:
		var r = await _protezione(u, t)
		if r != null: veri.append(r)
		if not u.vivo: return
	bers = veri
	if u.b.tipo == "krelln" and terreno == "acqua" and u.pos >= 16 and bers.is_empty() and u.lato == "n": await _morde_zattera(u)
	if esito != "": return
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
		var ok: bool = u.b.id != "nobulous" and not x.get("no_dado_t", false)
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
		if u.ha("vampa"): lat = vic(t.pos)
		elif u.ha("bum"): lat = vic(t.pos)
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
	if x.get("vampa_tutti", false):
		for k in bers.size():
			var tv := 0
			for v in tiri[k]: tv += v
			if tv <= 0: continue
			for q in vic(bers[k].pos):
				var wv := in_pos(q)
				if wv and wv.vivo and wv.lato != "x" and not (wv.e and x.get("ignifugo", -1) == wv.e.i): await danno(wv, tv, {"da": u if wv != u else null})
			if not u.vivo: break
	if u.vivo and u.ha("branco") and bers.size() > 0: await _branco(u, bers)
	if u.vivo and oss > 0 and canto("inciampa", u) > 0:
		p.dico("%s inciampa nella melodia." % u.nome)
		await danno(u, canto("inciampa", u), {"vero": true})
	if u.vivo and u.ha("maldestro"): await danno(u, u.val("maldestro"), {"vero": true})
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
				"nascondi", "sparisce":
					u.eff["intoccabile"] = 1
					p.dico("%s sparisce: Intoccabile." % u.nome)
				"disordine":
					x["disordine"] = true
					p.dico("Disordine! A fine round si passa alla Fatica.")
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
	if u.ha("scambia"): await _scambia(u)
	if u.ha("ispira"): _ispira(u, u.val("ispira"))
	if u.ha("volo"):
		if u.eff.has("volo"): u.eff.erase("volo")
		else: u.eff["volo"] = 1
	u.eff.erase("debole")
	u.eff.erase("terrore")

func dadi_att(u: Unita) -> int:
	var n := u.att
	if u.b.get("att", 0) == -2: n = u.hp + u.att
	elif u.b.get("att", 0) < 0: n = mini(round_n, 5) * (2 if u.rinato else 1)
	if u.ha("rabbia") and u.hp < u.hpmax: n += u.val("rabbia")
	if u.ha("razzia"): n += nemici().filter(func(w): return w != u and w.b.get("tipo", "") == "orco").size()
	if x.get("goblin_forti", false) and u.b.get("tipo", "") == "goblin": n += 1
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
	var cand := gruppo() if u.lato == "n" else nemici()
	if u.lato == "n" and x.get("effigie", false): cand += unita.filter(func(w): return w.lato == "x" and w.vivo and w.hpmax > 0)
	if x.get("rabbia_mech", false) and u.b.get("id", "") == "mechorilla" and u.lato == "n": cand += nemici().filter(func(w): return w != u)
	for t in cand:
		if t.e and x.get("invisibile", 0) >= round_n: continue
		if t.eff.has("intoccabile") or t.eff.has("volo"): continue
		if t.e and x.get("divisa", -1) == t.e.i and u.b.get("id", "") == "goblin_queen": continue
		if t.e and u.eff.get("perla", -1) == t.e.i: continue
		if u.lato == "g" and t.lato == "n" and not mirabile(t, u.pos): continue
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
	if x.get("coperti", false): await _scopri()
	if x.get("spuntoni", false) and u.lato == "n": await danno(u, 1, {"vero": true})

func _insegui(u: Unita) -> void:
	var l := bersagliabili(u, true)
	for t in l:
		if adiac(u.pos, t.pos): return
	if l.is_empty(): return
	var dg: bool = u.b.diag or diag_ora()
	var pmax: int = maxi(0, 2 - canto("frena", u))
	if pmax == 0: return
	var r := raggiungi(u.pos, 15, dg, u)
	var best := []
	var bd := 99
	for t in l:
		var d0 := 99
		for q in vic(t.pos):
			if r.has(q): d0 = mini(d0, r[q])
		if d0 < bd:
			bd = d0
			best = [t]
		elif d0 == bd and d0 < 99: best.append(t)
	if best.is_empty() or bd >= 99: return
	var m: String = u.b.mira
	var t: Unita = _ordina(u, best, "f" if m == "f" else "w")[0]
	# passo più breve verso una casella accanto al bersaglio
	var arrivi := vic(t.pos).filter(func(q): return r.has(q) and r[q] == bd)
	var fine: int = arrivi[0]
	var o := []
	if bd <= 2 and arrivi.size() > 1:
		for q in arrivi: o.append({"testo": "Posizione", "pos": q})
		var k: int = await p.scegli(p.capo(), "strada", "Dove si mette %s?" % u.nome, o, {"minore": true, "batt": true, "nem": u})
		if k >= 0: fine = arrivi[k]
	# ricostruisce il percorso all'indietro
	var via := [fine]
	while r.get(via[0], 0) > 1:
		for q in vic(via[0], dg):
			if r.get(q, 99) == r[via[0]] - 1 and q in r:
				via.push_front(q)
				break
	for k in mini(pmax, via.size()):
		await _muovi(u, via[k])
		if not u.vivo: return
		if x.get("laccio", 0) > 0:
			x.laccio -= 1
			p.dico("Il laccio blocca %s!" % u.nome)
			return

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
		"sangue": await effetto(t, "sangue", 1, u)
		"scossa":
			if t.e: await _scossa(t.e, v)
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
	await _colpito_u(u, t)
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
	for q in (16 if terreno == "" or t.lato == "g" else 22):
		if in_pos(q) == null and puo_stare(t, q) and dist(q, da) > bd:
			bd = dist(q, da)
			best = q
	if best != t.pos: await _muovi(t, best)

func _faccia_tiranno(u: Unita, ft: String, bers: Array, feriti: Array) -> void:
	var k := ft.split(" ")[0]
	var nf: Array = Dati.TIRANNI[u.b.id].facce[k]
	if k in ["mangia", "cranio"]: return
	p.dico("%s: %s." % [u.nome, nf[0]])
	if Dati.TIRANNI[u.b.id].get("set", "") == "u":
		await _faccia_u(u, ft, bers, feriti)
		return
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
			for q in vic(q0):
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
						var lib := libere(t2.pos, c)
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
				for q in vic(u.pos, diag_ora()):
					if in_pos(q) == null and puo_stare(u, q) and dist(q, 0) < dist(mig, 0): mig = q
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
	await _inizio_turno_eff(u)
	if not u.vivo or esito != "": return
	if u.eff.has("stordito"):
		u.eff.erase("stordito")
		return
	if u.ha("ripara"): _ripara(u)
	var passi: int = 2 + canto("mov", u) - canto("frena", u)
	var r := raggiungi(u.pos, maxi(0, passi), u.b.get("diag", false) or diag_ora(), u)
	if u.di_chi:
		for t in nemici():
			if t.eff.has("preda"):
				for q in libere(t.pos, u):
					if not r.has(q): r[q] = 0
	r[u.pos] = 0
	var o := []
	for q in r:
		for t in bersagliabili(u, true):
			if (adiac(q, t.pos) or u.forma == "d") and (mirabile(t, q)): o.append({"testo": "%s attacca %s" % [u.nome, t.nome], "u": t.id, "pos": q})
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
		for q in dado_unita(u):
			var v2: int = p.tira(Dati.D_ATT)
			dadi.append({"t": "att", "v": v2})
			tot += v2
	if dadi.size() > 0: await ev("tiro", {"u": u, "dadi": dadi, "titolo": u.nome})
	if o2[k].has("u") and not u.di_chi and not u.b.is_empty():
		for t in nemici():
			if t.id == o2[k].u:
				for a in u.b.get("ab", []):
					if a[2] == 0 and a[0] in ["veleno", "indebolisci", "sangue", "stordisci"]: await _abilita_su(u, t, a[0], a[1])
	if tot > 0:
		for t in nemici():
			if t.id == o2[k].u:
				if t.eff.has("preda") and u.di_chi:
					t.eff.erase("preda")
					tot *= 2
					p.dico("Promessa di preda: Danni doppi!")
				var fe := await danno(t, tot, {"da": u, "att": true})
				if u.di_chi and fe > 0 and u.di_chi.istinto() in [3, 4]: _cura_lupa(u.di_chi, fe)
				if t.vivo and t.ha("sferzata") and t.persi > 0: await danno(u, t.val("sferzata"), {"da": t})

func _dif_dado(e: Eroe) -> int:
	var v: int = p.tira(Dati.D_DIF)
	if not e.ha_bott("armatura").is_empty():
		if v == 1: v = 2
		elif v == 0: v = 1
	return v

func dado_unita(u: Unita) -> int:
	if u.di_chi: return u.di_chi.lupa_att()
	return dadi_att(u) if u.lato == "n" or u.b.get("att", 0) < 0 else u.att


# ------------------------------------------------------------------ UNDERTOW
## Valore totale di una canzone attiva che riguarda l'unità u
func canto(k: String, u: Unita = null) -> int:
	var t := 0
	for e in p.eroi:
		if e.id != "stanza" or e.ko or e.u == null: continue
		for s in e.attivi:
			if s.k != "canto" or s.v <= 0: continue
			var c: Array = Dati.CANZONI[s.n][s.v - 1]
			if c[0] != k: continue
			if u == null or c[2] == "A" or (c[2] == "S" and u == e.u) or (c[2] == "P" and u.lato == "g") or (c[2] == "B" and u.lato == "n"): t += c[1]
	return t

func _scopri() -> void:
	for w in nemici():
		if w.coperto and gruppo().any(func(g): return adiac(g.pos, w.pos)):
			w.coperto = false
			p.dico("Dalla nebbia spunta %s!" % w.nome)
			ini.append(w)
			await ev("cambia", {"u": w})

func mirabile(t: Unita, _da: int) -> bool:
	if t.coperto: return false
	if t.b.get("id", "") == "volkesh" and t.ha("trespolo") and round_n < p.np(): return false
	if t.ha("regiungla") and nemici().any(func(w): return w != t): return false
	if x.get("krelln_giu", false) and t.b.get("tipo", "") == "krelln" and round_n < 6: return false
	return true

func _prima_batt(e: Eroe) -> void:
	e.prep = []
	if e.id == "stanza" and e.hp > 0:
		var i := p.rng.randi_range(0, 5)
		var v: int = Dati.faccia("stanza", 6, i)[1]
		await ev("tiro", {"eroe": e.i, "dadi": [{"t": "ab", "n": 6, "f": i, "v": v, "k": "fuoco"}], "titolo": "La liuta di Stanza"})
		if e.piu: v = mini(5, v + 1)
		e.prep.append({"n": 6, "v": v})
		e.ab[6].dove = "prep"
		p.dico("Stanza accorda la liuta: Ritmo %d." % v, e.id)
	var a: Dictionary = e.ha_bott("artiglio")
	if not a.is_empty() and e.hp > 0:
		var f: String = p.tira(["scudo", "scudo", "fuoco", "fuoco", "fuoco", "fuoco"])
		if f == "scudo":
			e.artiglio = true
			p.dico("L'Artiglio di Vol'Kesh protegge %s dal primo attacco." % e.nome, e.id)
		else:
			x["artiglio"] = true
			p.dico("L'Artiglio di Vol'Kesh brucia: i nemici entrano con 1 PF in meno.", e.id)

func _corazza(u: Unita, n: int) -> void:
	var t := u.difesa_tot()
	while t < n:
		var v := mini(2, n - t)
		u.difese.append(v)
		t += v
func _ripara(u: Unita) -> void:
	var m: int = mini(u.val("ripara"), u.b.dif - u.difesa_tot())
	if m > 0:
		_corazza(u, u.difesa_tot() + m)
		p.dico("%s si ripara: Corazza %d." % [u.nome, u.difesa_tot()])

func _posto_laterale(u: Unita) -> int:
	var v := p.d6()
	await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Dove compare %s?" % u.nome})
	for k in 6:
		var q := 16 + (v - 1 + k) % 6
		if in_pos(q) == null and puo_stare(u, q): return q
	return posto_nemico(u.forma, u.corsia)

func _in_coda(u: Unita) -> void:
	var k := ini.size()
	while k > 0 and ini[k - 1].dado_t != "": k -= 1
	ini.insert(k, u)

func _all_ingresso(u: Unita, _c: Dictionary) -> void:
	if u.ha("equip"):
		var v := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Equipaggiamento: %s" % u.nome})
		if v <= 2:
			u.hp += 2
			u.hpmax += 2
			p.dico("%s ha un pezzo di corazza: +2 PF." % u.nome)
		elif v <= 4:
			u.att += 1
			p.dico("%s ha una cote: +1 Attacco." % u.nome)
		else:
			u.b.ini += 2
			p.dico("%s ha un monocolo: +2 Iniziativa." % u.nome)
	if u.ha("trappola") and terreno != "acqua":
		var viv: Array = p.eroi.filter(func(e): return not e.ko and e.hp > 0)
		if viv.size() > 0:
			var e: Eroe = await p.scegli_eroe("trappola", "Chi controlla la trappola di %s?" % u.nome, viv, {"batt": true})
			if e:
				var v2 := p.d6()
				await ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": v2}], "titolo": "Trappola"})
				var tr := [e, "ele" if v2 in [3, 4] else ("ini" if v2 >= 5 else p.tira(Dati.D_STATO))]
				if e.u and round_n >= 1 and u in ini or (e.u and e.u.pos >= 0 and ini.size() > 0): await _scatta(tr)
				else:
					if not x.has("trappole"): x["trappole"] = []
					x.trappole.append(tr)
	if u.b.id in ["guru_toblin", "guru_gwins"]:
		var altro: String = "guru_gwins" if u.b.id == "guru_toblin" else "guru_toblin"
		for k in p.pile[20].size():
			if p.pile[20][k].id == altro:
				p.pile[20].remove_at(k)
				fila.push_front({"id": altro})
				p.dico("Inganno! Anche l'altro Guru si mette in Fila.")
				break
	if u.b.id == "abominio" and x.get("nob", false) and dadi_t.is_empty():
		var l := ["nobulous", "abominio"]
		if x.get("laboratorio", false): l = ["abominio"]
		if p.persist.has("dado_abom_rotto"): l.erase("abominio")
		for d in l:
			var w := Unita.new()
			w.id = prossimo_id
			prossimo_id += 1
			w.lato = "t"
			w.nome = "Dado di Nobulous" if d == "nobulous" else "Dado dell'Abominio"
			w.chip = d + "_r"
			w.dado_t = d
			w.pos = 0
			dadi_t.append(w)
			ini.append(w)

func _scatta(tr: Array) -> void:
	var u: Unita = tr[0].u
	if u == null or not u.vivo: return
	match tr[1]:
		"ini":
			p.dico("Filo spinato: %s scende di 2 posti." % u.nome)
			sposta_ini(u, 2)
		"ele":
			p.dico("Trappola elettrica: %s non può usare abilità in questo round." % u.nome)
			u.eff["disabile"] = 1
		"s": await effetto(u, "stordito", 1)
		_: await effetto(u, "veleno" if tr[1][0] == "v" else "debole", int(tr[1][1]))

func _dopo_schieramento() -> void:
	p.persist.erase("kakler")
	if x.get("coperti", false): await _scopri()
	for tr in x.get("trappole", []): await _scatta(tr)
	x.erase("trappole")
	if p.persist.has("veleno_poi"):
		p.persist.erase("veleno_poi")
		for u in gruppo():
			if u.e: await effetto(u, "veleno", 2)
	for e in p.eroi:
		if e.id == "dusterg" and e.u and e.hp < e.max_hp(): await entra_lupa(e, true)
	if x.get("nob", false) and dadi_t.size() > 0:
		# i dadi Tiranno restano sempre in fondo
		ini = ini.filter(func(w): return w.dado_t == "") + dadi_t
	if x.get("dormono", false):
		for u in nemici():
			if u.b.get("tipo", "") != "mech": u.eff["stordito"] = 1
	if x.get("lava_colpo", false):
		var na := 0
		for u in nemici(): na += dadi_att(u)
		var nd := 0
		for e in eroi_vivi(): nd += e.dif_tot()
		var da := []
		var ta := 0
		for k in na:
			var v: int = p.tira(Dati.D_ATT)
			da.append({"t": "att", "v": v})
			ta += v
		for k in nd:
			var v2: int = p.tira(Dati.D_DIF)
			da.append({"t": "dif", "v": v2})
			ta -= v2
		await ev("tiro", {"dadi": da.slice(0, 18), "titolo": "Ritirata sotto i colpi"})
		p.dico("Danni durante la ritirata: %d." % maxi(0, ta))
		while ta > 0 and gruppo().size() > 0 and not p.fermata:
			var c: Eroe = await p.scegli_eroe("perde", "Chi subisce 1 Danno? (ne restano %d)" % ta, eroi_vivi(), {"batt": true})
			if c == null: break
			await danno(c.u, 1, {})
			ta -= 1
	if x.has("alleato_b"):
		var ab: Dictionary = x.alleato_b
		var u2 := _nuova("g", Dati.nemico(ab.id).nome)
		u2.b = Dati.nemico(ab.id)
		u2.chip = ab.id
		u2.hp = u2.b.hp + ab.get("hp", 0)
		u2.hpmax = u2.hp
		u2.att = maxi(0, u2.b.att) + ab.get("att", 0)
		u2.dif = 0 if u2.b.arm else u2.b.dif
		u2.forma = u2.b.forma
		if u2.b.arm: _corazza(u2, u2.b.dif)
		for q in ([8, 9, 10, 11, 12, 13] if terreno != "acqua" else [5, 6, 9, 10, 4, 7]):
			if in_pos(q) == null:
				u2.pos = q
				break
		u2.senza_ini = ab.get("senza_ini", false)
		x["alleato_bu"] = u2
		if ab.has("deve_vivere"): x["alleato_u"] = u2
		if not u2.senza_ini:
			var v3 := p.d6()
			var k2 := 0
			while k2 < ini.size() and ini[k2].lato == "n" and ini[k2].b.ini > v3: k2 += 1
			ini.insert(k2, u2)
		await ev("entra", {"u": u2})
	if p.persist.has("bot") and not x.has("bot"):
		var bo: Dictionary = p.persist.bot
		p.persist.erase("bot")
		var u3 := _nuova("g", "Bot del Gruppo")
		u3.b = {"id": "mech_swarm", "nome": "Bot del Gruppo", "pt": 3, "hp": bo.hp, "ini": 3, "att": bo.att, "dif": bo.dif, "forma": "m", "tipo": "mech", "mira": "w", "ab": [], "diag": false, "extra": 0, "copie": 1, "arm": false}
		u3.chip = "mech_swarm"
		u3.hp = bo.hp
		u3.hpmax = bo.hp
		u3.att = bo.att
		u3.dif = bo.dif
		for q in [8, 9, 10, 11, 5, 6]:
			if in_pos(q) == null:
				u3.pos = q
				break
		for k in ini.size():
			if ini[k].e and ini[k].e.i == p.capo():
				ini.insert(k + 1, u3)
				break
		if not u3 in ini: ini.append(u3)
		await ev("entra", {"u": u3})
	if not p.persist.is_empty() and x.get("terreno", "") != "" and not x.get("tiranno_batt", false):
		for e in p.eroi:
			var ap: Dictionary = e.ha_bott("appunti")
			if not ap.is_empty() and nemici().any(func(w): return w.b.get("tipo", "") == "bestia"):
				if await p.si(e.i, "occhiali", "Usi gli Appunti neurologici? Le Bestie scendono nell'Iniziativa."):
					p.usa_bottino(e, ap)
					for w in nemici():
						if w.b.get("tipo", "") == "bestia": sposta_ini(w, 1)

# ------------------------------------------------------------------ Nightshade
func entra_lupa(e: Eroe, inizio := false) -> void:
	if e.lupa != null and e.lupa.vivo or e.lupa_giu or e.u == null: return
	var o := []
	for q in ([8, 9, 10, 11] if terreno != "acqua" else [4, 5, 6, 7, 8, 9, 10, 11]):
		if in_pos(q) == null: o.append({"testo": "Posizione", "pos": q})
	if o.is_empty():
		for q in 16:
			if in_pos(q) == null: o.append({"testo": "Posizione", "pos": q})
	if o.is_empty(): return
	var k: int = await p.scegli(e.i, "piazza", "Duster è ferita: dove compare Nightshade?", o, {"batt": true, "lupa": true})
	if k < 0: return
	var u := _nuova("g", "Nightshade")
	u.di_chi = e
	u.chip = "nightshade"
	u.b = {"id": "nightshade", "nome": "Nightshade", "pt": 0, "hp": 2, "ini": 3, "att": 2, "dif": 0, "forma": "m", "tipo": "bestia", "mira": "w", "ab": [], "diag": false, "extra": 0, "copie": 0, "arm": false}
	u.hp = clampi(e.lupa_hp, 1, e.lupa_max())
	u.hpmax = e.lupa_max()
	u.att = e.lupa_att()
	u.pos = o[k].pos
	e.lupa = u
	if inizio:
		var v: int = p.tira([3, 3, 3, 6, 6, 6])
		var i := 0
		while i < ini.size() and ((ini[i].lato == "n" and ini[i].b.ini > v) or (ini[i].e != null and v == 3)): i += 1
		ini.insert(i, u)
	else: ini.push_front(u)
	p.dico("Nightshade balza in battaglia!", e.id)
	await ev("entra", {"u": u})

func _cura_lupa(e: Eroe, n: int) -> void:
	e.lupa_hp = clampi(e.lupa_hp + n, 0, e.lupa_max())
	if e.lupa: e.lupa.hp = e.lupa_hp

func _colpito_u(u: Unita, t: Unita) -> void:
	if t.di_chi:
		t.di_chi.lupa_hp = maxi(0, t.hp)
		var li: int = t.di_chi.istinto()
		if t.persi > 0 and li >= 1 and li <= 4 and adiac(u.pos, t.pos):
			var n := 1 if li in [1, 3] else 2
			p.dico("Nightshade contrattacca!", t.di_chi.id)
			var f := await danno(u, n, {"da": t})
			if li >= 3 and t.vivo and f > 0: _cura_lupa(t.di_chi, f)
		return
	if t.e == null: return
	for s in t.e.attivi.duplicate():
		if s.k == "bracc" and u.vivo:
			togli_da(t.e.attivi, s)
			p.dico("I Bracciali di Duster esplodono su %s." % u.nome, t.e.id)
			await danno(u, s.v, {"da": t})
			if u.vivo and u.b.get("pt", 0) in [1, 3, 5] and _spendi_cellad(t.e): await effetto(u, "stordito", 1, t)

func _spendi_cellad(e: Eroe) -> bool:
	for s in e.attivi:
		if s.k == "cellad":
			s.v -= 1
			if s.v <= 0: togli_da(e.attivi, s)
			return true
	return false

func _ultimo_colpo(e: Eroe, u: Unita) -> void:
	var b: Dictionary = e.ha_bott("proto05")
	if b.is_empty() or esito != "": return
	var l := nemici().filter(func(w): return not w.tiranno and mirabile(w, u.pos) and (e.d.forma == "d" or adiac(w.pos, u.pos)))
	if l.is_empty(): return
	p.usa_bottino(e, b)
	var n := 0
	var dd := []
	for k in e.att_tot():
		var v: int = p.tira(Dati.D_ATT)
		n += v
		dd.append({"t": "att", "v": v})
	await ev("tiro", {"eroe": e.i, "dadi": dd, "titolo": "MW-PROTO-05"})
	await danno(l[0], n, {"da": u, "att": true})

# ------------------------------------------------------------------ Krelln, Mech e altri nemici
func _nuota(u: Unita) -> void:
	var l := bersagliabili(u)
	var fr := canto("frena", u)
	if u.pos < 16:
		# sulla zattera: una posizione verso l'acqua
		if fr >= 1: return
		var best := -1
		var bd := 99
		for q in vic(u.pos):
			if in_pos(q) != null: continue
			var d := 99
			if q >= 16: d = 0
			else:
				for w in range(16, 22): d = mini(d, dist(q, w))
			if d < bd:
				bd = d
				best = q
		if best >= 0: await _muovi(u, best)
		return
	if l.size() > 0: return
	if fr >= 1: return
	if u.ha("sommergi"):
		var v := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "%s si immerge" % u.nome})
		for k in 6:
			var q2 := 16 + (v - 1 + k) % 6
			if (in_pos(q2) == null or q2 == u.pos) and puo_stare(u, q2):
				await _muovi(u, q2)
				break
		return
	for k in range(1, 6):
		var q3 := 16 + (u.pos - 16 + k) % 6
		if in_pos(q3) == null and puo_stare(u, q3):
			await _muovi(u, q3)
			return

func _morde_zattera(u: Unita) -> void:
	var l := vic(u.pos).filter(func(q): return q < 16 and not relitti.has(q))
	if l.is_empty(): return
	var n := 0
	var dd := []
	for k in dadi_att(u):
		var v: int = p.tira(Dati.D_ATT)
		n += v
		dd.append({"t": "att", "v": v})
	await ev("tiro", {"u": u, "dadi": dd, "titolo": "%s attacca la zattera" % u.nome})
	if n <= 0: return
	var o := []
	for q in l: o.append({"testo": "Posizione", "pos": q})
	var j: int = await p.scegli(p.capo(), "relitto", "Quale pezzo di zattera si rompe?", o, {"minore": true, "batt": true, "nem": u})
	await rompi_zattera(l[maxi(0, j)])

func rompi_zattera(q: int) -> void:
	if relitti.size() >= 4:
		p.dico("La zattera va in pezzi! La battaglia è persa.")
		esito = "s"
		await ev("relitto", {"pos": q, "fine": true})
		return
	relitti[q] = true
	p.dico("Un pezzo di zattera si rompe (%d su 4)." % relitti.size())
	await ev("relitto", {"pos": q})

func _branco(u: Unita, bers: Array) -> void:
	for w in nemici():
		if w == u or w.b.get("tipo", "") != "bestia" or w.inerte: continue
		for t in bers:
			if not t.vivo: continue
			var v: int = p.tira(Dati.D_ATT)
			await ev("tiro", {"u": w, "dadi": [{"t": "att", "v": v}], "titolo": "Una sola mente: %s" % w.nome})
			if v > 0:
				await danno(t, v, {"da": w})
				await _colpito(w, t)

func _scambia(u: Unita) -> void:
	var l := (gruppo() if u.lato == "n" else nemici()).filter(func(t): return not t.inerte)
	if l.is_empty(): return
	var bd := 99
	for t in l: bd = mini(bd, dist(u.pos, t.pos))
	var v: Unita = _ordina(u, l.filter(func(t): return dist(u.pos, t.pos) == bd), "f")[0]
	var q := u.pos
	u.pos = v.pos
	v.pos = q
	p.dico("%s scambia posto con %s." % [u.nome, v.nome])
	await ev("muovi", {"u": u, "da": q, "a": u.pos})
	await ev("muovi", {"u": v, "da": u.pos, "a": v.pos})

func _scossa(e: Eroe, n: int) -> void:
	for k in n:
		var o := []
		for j in e.pronti():
			if not j in [6, 12, 13, 16] or not e.id in ["stanza", "dusterg"]: o.append({"testo": e.d.ab[j][0], "n": j})
		if o.is_empty(): return
		var s: int = await p.scegli(e.i, "scossa", "Scossa! Quale dado abilità esaurisce %s?" % e.nome, o, {"batt": true})
		if s < 0: return
		e.ab[o[s].n].dove = "fuori" if e.cons(o[s].n) else "esausto"
		p.dico("Scossa: %s esaurisce %s." % [e.nome, o[s].testo], e.id)

# ------------------------------------------------------------------ sconfitte speciali
## true se il nemico non va contato tra gli sconfitti
func _ko_u(u: Unita) -> bool:
	var i: String = u.b.id
	if i.begins_with("tent"): return true
	if i == "abominio":
		if x.get("laboratorio", false):
			x["abom_giu"] = true
			esito = "v"
			return true
		if not x.get("abom_giu", false) and not x.get("nob_c", false):
			x["abom_giu"] = true
			fila.push_front({"id": "nobulous"})
			fila.push_front({"id": "abominio"})
			p.dico("L'Abominio cade... e si rialza. Nobulous entra in scena!")
		return true
	if i == "goblin_qguard" and x.has("guardia") and x.guardia == u:
		p.dico("La Guardia della Regina è a terra.")
		return true
	if x.has("amalgama") and x.amalgama == u:
		var l: Array = x.amalgama_l
		if l.size() > 0:
			var nn := Dati.nemico(l.pop_front())
			var q := u.pos
			var w := _nuova("n", "Amalgamech: " + nn.nome)
			w.b = nn
			w.chip = nn.id
			w.forma = nn.forma
			w.corsia = u.corsia
			w.hp = nn.hp
			w.hpmax = nn.hp
			w.att = maxi(0, nn.att)
			w.dif = nn.dif
			w.pos = q
			_corazza(w, nn.dif)
			for k in ini.size():
				if ini[k] == u: ini[k] = w
			x["amalgama"] = w
			p.dico("L'Amalgamech perde un pezzo e ne mostra un altro: %s." % nn.nome)
			await ev("entra", {"u": w})
			if ix < ini.size() and ini[ix] == w: ix += 0
		return true
	return false

# ------------------------------------------------------------------ inizio e fine round
func _colpisci_area(q: int, n: int, vero := false, meta := false) -> void:
	await ev("esplosione", {"pos": q, "n": n})
	var c := in_pos(q)
	var in_ := vic(q)
	if c and c.vivo and c.lato != "x": await danno(c, n, {"vero": vero})
	for z in in_:
		var w := in_pos(z)
		if w and w.vivo and w.lato != "x": await danno(w, n / 2 if meta else n, {"vero": vero})

func _inizio_round_u() -> void:
	if terreno == "" and p.mondo() == "base": return
	for b in bombe.duplicate():
		bombe.erase(b)
		p.dico("BUM! La bomba esplode: %d Danni." % b.n)
		await _colpisci_area(b.pos, b.n, false, true)
	if x.get("palla", false):
		var v := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Palla di fuoco"})
		await _colpisci_area(15 + v, 1)
	if x.get("corsia_fuoco", false):
		var v2 := p.d6()
		await ev("tiro", {"dadi": [{"t": "d6", "v": v2}], "titolo": "Vol'Kesh prende la mira"})
		x["corsia_f"] = [0, 1, 2, 3, 4, 1, 2][v2]
		p.dico("Il fuoco cadrà a fine round sulla corsia %d." % x.corsia_f)
	if x.has("elmo"):
		var l := _ordina(null, (gruppo() + nemici()).filter(func(u): return not (u.e and u.e.i == x.elmo)), "f").slice(0, 2)
		for u in l:
			p.dico("Vol'Kesh incendia %s." % u.nome)
			await perdi(u, 2)
	if x.get("lava", false):
		for u in unita.duplicate():
			if u.vivo and u.pos >= 0 and u.lato != "x" and u.b.get("tipo", "") != "mech" and not relitti.has(u.pos): await danno(u, 1, {"vero": true})
	if x.get("remi", false):
		for e in eroi_vivi():
			var v3 := p.d6()
			await ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": v3}], "titolo": "Ai remi!"})
			if v3 >= 5:
				var n := p.pesca_nemico(1)
				if n == "": continue
				var o := []
				for q in 16:
					if in_pos(q) == null: o.append({"testo": "Posizione", "pos": q})
				if o.is_empty(): continue
				var k: int = await p.scegli(e.i, "bluff_dove", "%s salta a bordo: dove?" % Dati.nemico(n).nome, o, {"batt": true})
				await entra_nemico({"id": n, "senza_ini": true, "fuori_conto": true}, o[maxi(0, k)].pos)
	if x.get("sveglia_mech", false) and round_n == 6 and nemici().size() + fila.size() > 0:
		x.erase("sveglia_mech")
		fila.append({"id": "mechorilla"})
		p.dico("La Mechorilla apre gli occhi...")
	if x.has("ripesca") and round_n == 3:
		if nemici().any(func(w): return w.b.get("tipo", "") == "krelln"):
			for u in ini:
				if u.e and u.vivo and u.pos >= 0 and u.pos < 16:
					await _in_acqua(u)
					break
	for e in eroi_vivi():
		var t: Dictionary = e.ha_bott("teschiocor")
		if not t.is_empty() and e.liberi_attivi() > 0:
			if await p.si(e.i, "teschiocor", "%s: usi il Teschio corazzato? Un dado Difesa 1 negli spazi Attivi." % e.nome, {"batt": true}):
				p.usa_bottino(e, t)
				e.attivi.append({"t": "dif", "k": "dif", "v": 1, "di": e.i, "n": 0})
	for e in eroi_vivi():
		var c: Dictionary = e.ha_bott("catapulta")
		if c.is_empty(): continue
		var o2 := [{"testo": "Non caricarla"}]
		for z in p.eroi:
			for b2 in z.bottini:
				if b2 != c: o2.append({"testo": "%s (%s)" % [p.nome_bott(b2), z.nome], "b": b2, "di": z, "sotto": p.testo_bott(b2)})
		if o2.size() < 2 or nemici().is_empty(): continue
		var k2: int = await p.scegli(e.i, "catapulta", "Catapulta: che cosa lanciate? 1 PF in meno a ogni nemico.", o2, {"batt": true})
		if k2 > 0:
			p.butta(o2[k2].di, o2[k2].b)
			p.dico("La Catapulta lancia %s!" % o2[k2].testo)
			for w in nemici(): await perdi(w, 1)

func _in_acqua(u: Unita) -> void:
	var l := range(16, 22).filter(func(q): return in_pos(q) == null)
	if l.is_empty(): return
	l.sort_custom(func(a, b): return dist(u.pos, a) < dist(u.pos, b))
	var o := []
	for q in l: o.append({"testo": "Posizione", "pos": q})
	var k: int = 0
	if x.get("tiranno_batt", false): k = maxi(0, await p.scegli(p.capo(), "acqua_dove", "%s finisce in acqua: dove?" % u.nome, o, {"batt": true, "minore": true}))
	p.dico("%s finisce in acqua!" % u.nome)
	await _muovi(u, l[k])

func _fine_round_u() -> void:
	for u in gruppo(): u.eff.erase("disabile")
	if terreno == "" and p.mondo() == "base": return
	if x.has("corsia_f"):
		var c: int = COL_CORSIA[x.corsia_f]
		x.erase("corsia_f")
		p.dico("Il fuoco di Vol'Kesh investe la corsia!")
		for r in 4:
			var w := in_pos(r * 4 + c)
			if w and w.vivo and w.lato != "x": await danno(w, 3, {})
	if x.get("scivola", false): await _scivola()
	if x.has("masso"): await _rotola()
	if x.get("cattura", false):
		for u in unita.duplicate():
			if u.vivo and u.pos >= 0 and u.hp == 1 and u.lato in ["g", "n"]:
				p.dico("Nobulous cattura %s." % u.nome)
				p.persist["nob_pf"] = p.persist.get("nob_pf", 0) + 1
				u.hp = 0
				await ev("danno", {"u": u, "n": 1})
				await _abbattuto(u, null)
	if x.get("cambia5", false):
		for u in nemici():
			if u.b.get("pt", 0) != 5: continue
			var nv := p.pesca_nemico(5)
			if nv == "": break
			p.rimetti(u.b.id)
			u.b = Dati.nemico(nv)
			u.nome = u.b.nome
			u.chip = nv
			u.forma = u.b.forma
			u.att = maxi(0, u.b.att)
			u.dif = u.b.dif
			p.dico("Un lampo: ora è %s!" % u.nome)
			await ev("cambia", {"u": u})
	if x.get("arenati", false) and unita.any(func(w): return w.vivo and w.lato == "x"):
		for k in (2 if p.grande() else 1):
			var m := p.pesca3("mech")
			if m != "": fila.append({"id": m})
		p.dico("La zattera è ancora incagliata: arrivano altri Mech.")
	if x.has("frecce_pos") and in_pos(x.frecce_pos) == null:
		x.erase("frecce_pos")
		p.dico("Nessuno proteggeva le frecce: si bagnano e sono perse.")
	if x.has("goat") and round_n == 1:
		x.erase("goat")
		for w in unita:
			if w.vivo and w.lato == "x" and w.hpmax > 0 and w.chip != "geofago":
				p.dico("Troppo tardi per il Geofago.")
				x["goat_perso"] = true
				break
		for w in unita:
			if w.vivo and w.chip == "timid_geophage" and w.lato == "x":
				w.vivo = false
				if not x.get("goat_perso", false):
					p.persist["pastore"] = true
					p.dico("Il Geofago è salvo! Siete il Buon Pastore di Daelore.")
	if x.has("pesca_round"):
		for w in nemici():
			if w.b.get("tipo", "") == "krelln":
				x["pf_pesca"] = x.get("pf_pesca", 0) + w.hpmax - w.hp
				p.rimetti(w.b.id)
				_via(w, "%s si allontana." % w.nome)
		if round_n >= x.pesca_round:
			x["pesca_fine"] = true
			esito = "v"
			return
		var nk := p.pesca3("krelln")
		if nk != "": fila.append({"id": nk})
	if x.has("alleato_bu") and x.alleato_bu.vivo and x.alleato_bu.senza_ini and esito == "":
		await turno_alleato(x.alleato_bu)
	if x.get("prendi_proto", false):
		for w in nemici():
			if w.b.get("id", "") == "abom_prototype": await comanda(w)
	for w in nemici():
		if w.senza_ini and w.fuori_conto and esito == "": await turno_nemico(w)
	if x.get("dormono", false):
		if nemici().any(func(w): return w.b.get("tipo", "") != "mech" and not w.eff.has("stordito")): _sveglia()
		else:
			for w in nemici():
				if w.b.get("tipo", "") != "mech": w.eff["stordito"] = 1
	if round_n in [2, 5]:
		for w in nemici():
			if w.ha("fuga") or (w.b.get("id", "") == "timid_geophage" and p.persist.has("pastore") and false):
				if w.b.id == "timid_geophage" and p.persist.has("pastore"): continue
				var viv := eroi_vivi().filter(func(e): return e.bottini.size() > 0)
				viv.sort_custom(func(a, b): return dist(a.u.pos, w.pos) < dist(b.u.pos, w.pos) if dist(a.u.pos, w.pos) != dist(b.u.pos, w.pos) else a.i < b.i)
				await ev("ko", {"u": w, "via": true})
				if w.b.pt > 0: sconfitti_qui.append(w.b.id)
				if w == tir:
					_via(w, "%s scappa." % w.nome)
					x["scappato"] = true
				else: _via(w, "%s scappa." % w.nome)
				if viv.size() > 0:
					var e2: Eroe = viv[0]
					var o := []
					for b2 in e2.bottini: o.append({"testo": p.nome_bott(b2), "b": b2, "sotto": p.testo_bott(b2)})
					var k2: int = await p.scegli(e2.i, "scarta_bottino", "Nella confusione %s perde un Bottino: quale?" % e2.nome, o)
					if k2 >= 0: p.butta(e2, o[k2].b)
	if x.get("disordine", false):
		x.erase("disordine")
		round_n = maxi(round_n, 5)
	for w in nemici():
		if w.b.get("id", "") == "barnacle" and w.ha("abissi") and fila.any(func(c): return c.id.begins_with("tent")):
			await ev("ko", {"u": w, "via": true})
			_via(w, "Barnacle torna negli abissi.")
			fila.append({"id": "barnacle"})
			x["ferma_barnacle"] = round_n + 1
	if x.has("ferma_barnacle") and x.ferma_barnacle < round_n + 1: x.ferma_barnacle = 0
	for e in p.eroi:
		if e.id == "dusterg" and e.u and e.u.vivo and e.hp < e.max_hp(): await entra_lupa(e)

func _sveglia() -> void:
	if not x.get("dormono", false): return
	x["dormono"] = false
	p.dico("Si sono svegliati tutti!")
	for w in nemici(): w.eff.erase("stordito")

func _scivola() -> void:
	var destra: bool = round_n in [1, 3, 5]
	p.dico("Le rapide spingono tutti verso %s." % ("destra" if destra else "sinistra"))
	for r in 4:
		var l := []
		for c in 4:
			var u := in_pos(r * 4 + c)
			if u and u.lato != "x": l.append(u)
		if destra: l.reverse()
		for k in l.size():
			var q: int = r * 4 + (3 - k if destra else k)
			if l[k].pos != q:
				var da: int = l[k].pos
				l[k].pos = q
				await ev("muovi", {"u": l[k], "da": da, "a": q})

func _rotola() -> void:
	var m: Unita = x.masso
	var l := gruppo()
	if l.is_empty(): return
	l.sort_custom(func(a, b): return dist(m.pos, a.pos) < dist(m.pos, b.pos) if dist(m.pos, a.pos) != dist(m.pos, b.pos) else a.id < b.id)
	var best := m.pos
	for q in vicini(m.pos):
		if dist(q, l[0].pos) < dist(best, l[0].pos): best = q
	var w := in_pos(best)
	if w and w != m and w.vivo:
		p.dico("Il masso travolge %s!" % w.nome)
		w.hp = 0
		await ev("danno", {"u": w, "n": 9})
		await _abbattuto(w, null)
	await _muovi(m, best)

func _entrate_u() -> void:
	if esito != "": return
	if x.has("uno_per_round") and coda_g.size() > 0:
		await entra_eroe(coda_g.pop_front())
	if x.has("capo_fuori") and coda_g.size() > 0 and round_n >= 1:
		x.erase("capo_fuori")
		while coda_g.size() > 0: await entra_eroe(coda_g.pop_front())
	if x.get("koll", false):
		for e in coda_g.duplicate():
			var obb := eroi_vivi().is_empty()
			if obb or await p.si(e.i, "entra_ora", "%s: entri in battaglia adesso?" % e.nome, {"batt": true, "testo": "I nemici normali sul tappeto non superano mai il numero dei Gearloc in campo."}):
				coda_g.erase(e)
				await entra_eroe(e)

# ------------------------------------------------------------------ Guardia della Regina
func _pattuglia() -> void:
	var g: Unita = x.guardia
	if g == null or not g.vivo: return
	if not nemici().any(func(w): return w.b.get("id", "") == "goblin_queen"): return
	var dest := 6 if g.pos == 5 else 5
	await _fai_posto(dest, g)
	if in_pos(dest) != null and in_pos(dest) != g: return
	await _muovi(g, dest)
	var l := gruppo().filter(func(t): return adiac(t.pos, g.pos) and not t.eff.has("intoccabile"))
	if l.is_empty(): return
	var t2: Unita = _ordina(g, l, "f")[0]
	var n := 0
	var dd := []
	for k in dadi_att(g):
		var v: int = p.tira(Dati.D_ATT)
		n += v
		dd.append({"t": "att", "v": v})
	await ev("tiro", {"u": g, "dadi": dd, "titolo": "La Guardia della Regina"})
	if n > 0:
		await danno(t2, n, {"da": g})
		if g.vivo: await _colpito(g, t2)
	_controlla()

func _fai_posto(q: int, g: Unita) -> void:
	var w := in_pos(q)
	if w == null or w == g: return
	var lib := range(16).filter(func(z): return in_pos(z) == null)
	if lib.is_empty(): return
	lib.sort_custom(func(a, b): return dist(q, a) < dist(q, b) if dist(q, a) != dist(q, b) else a < b)
	p.dico("%s viene spostato dalla Guardia." % w.nome)
	await _muovi(w, lib[0])

func metti_guardia(pf := 0) -> void:
	await _fai_posto(5, null)
	var g: Unita = await entra_nemico({"id": "goblin_qguard", "senza_ini": true, "corsia": 1}, 5)
	if g and pf > 0: g.hp = mini(g.hp, pf)
	x["guardia"] = g

# ------------------------------------------------------------------ dadi dei Tiranni di Undertow
func _faccia_u(u: Unita, ft: String, bers: Array, _feriti: Array) -> void:
	var k := ft.split(" ")[0]
	match k:
		"ritira":
			var l := nemici().filter(func(w): return w.b.id.begins_with("tent") and w.hp < w.hpmax)
			if l.size() > 0:
				var t: Unita = _ordina(u, l, "w")[0]
				await ev("ko", {"u": t, "via": true})
				_via(t, "%s si ritira nell'acqua." % t.nome)
				fila.push_front({"id": t.b.id})
		"avvolgi":
			var l2 := gruppo().filter(func(g): return g.pos < 16 and nemici().any(func(w): return w.b.id.begins_with("tent") and adiac(w.pos, g.pos)))
			if l2.size() > 0: await _in_acqua(_ordina(u, l2, "f")[0])
		"adunata":
			if x.get("guardia", null) == null or not x.guardia.vivo: await metti_guardia(4 if p.persist.has("guardia_debole") else 0)
		"bomba":
			if gruppo().is_empty(): return
			var t2: Unita = _ordina(u, gruppo(), "f")[0]
			bombe.append({"pos": t2.pos, "n": int(ft.split(" ")[1])})
			p.dico("Una bomba da %d finisce sotto %s: allontanatevi!" % [int(ft.split(" ")[1]), t2.nome])
			await ev("bomba", {"pos": t2.pos})
		"scaglie": u.eff["rovente"] = 1
		"anello":
			for w in unita.duplicate():
				if w == u or not w.vivo or w.pos < 0 or w.lato == "x" or adiac(w.pos, u.pos): continue
				if w.e and not w.e.ha_bott("corazzadrago").is_empty(): continue
				await danno(w, 2, {"vero": true})
		"incendia":
			var l3 := unita.filter(func(w): return w != u and w.vivo and w.pos >= 0 and w.lato != "x" and adiac(w.pos, u.pos) and not (w.e and not w.e.ha_bott("elmodrago").is_empty()))
			if l3.size() > 0: await effetto(_ordina(u, l3, "f")[0], "incendiato", 1)
		"sinapsi":
			var g := eroi_vivi()
			if g.size() >= 2:
				var deb: Unita = _ordina(u, gruppo().filter(func(w): return w.e), "w")[0]
				var altri := gruppo().filter(func(w): return w.e and w != deb)
				altri.sort_custom(func(a, b): return dist(a.pos, deb.pos) < dist(b.pos, deb.pos))
				var am: Unita = altri[0]
				if not adiac(am.pos, deb.pos):
					var lib := libere(am.pos, deb)
					if lib.is_empty(): return
					await _muovi(deb, lib[0])
				var n := 0
				var dd := []
				for q in deb.e.att_tot():
					var v: int = p.tira(Dati.D_ATT)
					n += v
					dd.append({"t": "att", "v": v})
				await ev("tiro", {"eroe": deb.e.i, "dadi": dd, "titolo": "Sinapsi: %s attacca %s" % [deb.nome, am.nome]})
				await danno(am, n, {"da": deb})
		"sfida":
			while fila.size() < 3:
				var nb := p.pesca_nemico(1, func(z): return z.tipo == "bestia")
				if nb == "": break
				fila.append({"id": nb})

func _in_campo(i: String) -> Unita:
	for w in nemici():
		if w.b.get("id", "") == i: return w
	return null

func _turno_dado(d: Unita) -> void:
	var nob := _in_campo("nobulous")
	var ab := _in_campo("abominio")
	var in_fila := fila.any(func(c): return c.id == "abominio")
	var f: String = p.tira(Dati.TIRANNI.nobulous.dado if d.dado_t == "nobulous" else Dati.DADO_ABOM)
	await ev("tiro", {"dadi": [{"t": "tir", "k": f, "chi": "nobulous" if d.dado_t == "nobulous" else "abominio", "v": 0}], "titolo": d.nome})
	var nf: Array = Dati.TIRANNI.nobulous.facce[f] if d.dado_t == "nobulous" else Dati.FACCE_ABOM[f]
	p.dico("%s: %s." % [d.nome, nf[0]])
	match f:
		"riavvia":
			if ab: await _recupera(ab, 99)
			elif not in_fila: fila.push_front({"id": "abominio"})
		"infarto":
			if nob:
				nob.ispirato += 2
				await turno_nemico(nob)
		"esplode":
			if ab:
				var l := vic(ab.pos)
				ab.hp = 0
				await ev("esplosione", {"pos": ab.pos, "n": 2})
				await _abbattuto(ab, null)
				for q in l:
					var w := in_pos(q)
					if w and w.vivo and w.lato != "x": await danno(w, 2, {})
		"chiave":
			if ab:
				await ev("ko", {"u": ab, "via": true})
				_via(ab, "L'Abominio si riavvia e torna in Fila.")
				fila.push_front({"id": "abominio"})
			elif not in_fila: fila.push_front({"id": "abominio"})
		"codice":
			var g := gruppo()
			if g.size() > 0:
				var t: Unita = _ordina(d, g, "f")[0]
				var s: String = p.tira(Dati.D_STATO)
				await ev("tiro", {"dadi": [{"t": "stato", "k": s, "v": 0}], "titolo": "Codice maligno"})
				if s == "s": await effetto(t, "stordito", 1, nob)
				else: await effetto(t, "veleno" if s[0] == "v" else "debole", int(s[1]), nob)
		"overclock":
			if ab: await turno_nemico(ab)

## Il Gruppo gioca un turno in più per un nemico (Mia per sempre, cervello di Kollossum, Prototipo).
func comanda(u: Unita) -> void:
	p.dico("%s combatte per voi!" % u.nome)
	u.lato = "g"
	await turno_alleato(u)
	if u.vivo: u.lato = "n"
	else: u.lato = "n"
	_controlla()

## Dado Bottino raccolto da un Gearloc
func raccogli(e: Eroe) -> void:
	var v := p.d6()
	await ev("tiro", {"eroe": e.i, "dadi": [{"t": "bott", "v": v}], "titolo": "Dado Bottino"})
	await premio_dado(e, v)
func premio_dado(e: Eroe, v: int) -> void:
	match v:
		1, 2:
			p.cura(e, 2)
			var b := p.pesca_bottino()
			if b != "": await p.dai_bottino(e, p.nuovo_bott(b))
		3:
			p.cura(e, 2)
			await p.scoperta(e)
		4:
			for k in 2:
				var b2 := p.pesca_bottino()
				if b2 != "": await p.dai_bottino(e, p.nuovo_bott(b2))
		5:
			var t := p.pesca_tesoro()
			if t != "": await p.dai_bottino(e, p.nuovo_bott(t, true))
		6:
			p.dico("Un bagliore sott'acqua: la porta d'ebanite!")
			p.aggiungi_speciale("usp9" if p.mondo() == "undertow" else "sp5")

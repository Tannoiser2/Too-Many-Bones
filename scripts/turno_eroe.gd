class_name TurnoEroe
extends RefCounted
## Il turno di un Gearloc: movimento, bersaglio, scelta e tiro dei dadi, uso dei risultati, Piano di riserva.

var b: Battaglia
var e: Eroe
var p: Partita
var u: Unita
var fine := false
var mira_scelta := false
var gratis_mosse := 0       # Movimento costante di Picket
var feriti_att := 0

func _init(bat: Battaglia, er: Eroe) -> void:
	b = bat
	e = er
	p = bat.p
	u = er.u

func dico(t: String) -> void: p.dico(t, e.id)
func pt(w: Unita) -> int: return 99 if w.tiranno else (1 if w.inerte else w.b.get("pt", 1))
func vivi_g() -> Array: return b.eroi_vivi()
func ok() -> bool: return u.vivo and b.esito == "" and not p.fermata

func gioca() -> void:
	b.tiro = []
	e.bers = null
	e.tirato = false
	e.bp_usato = false
	e.ascia_usata = false
	u.eff.erase("intoccabile")
	if u.eff.has("scherno") and e.blocc("scherk") == 0: u.eff.erase("scherno")
	for k in ["duro", "birra", "son"]:
		for s in e.attivi.duplicate():
			if s.k == k:
				s.v -= 1
				if s.v <= 0: b.togli_da(e.attivi, s)
	if e.birra_turni > 0:
		e.birra_turni -= 1
		if e.birra_turni == 0: dico("Finita la Birra orchesca: Picket resta con 1 PF.")
	b.sonica = 0
	for x in p.eroi: b.sonica = maxi(b.sonica, x.att_k("son"))
	var rischio: int = u.eff.get("veleno", 0) + u.eff.get("sangue", 0)
	if e.hp <= rischio: await _cure_inizio()
	await b._inizio_turno_eff(u)
	if not ok(): return
	if not _curato: await _cure_inizio()
	if u.eff.has("stordito"):
		u.eff.erase("stordito")
		dico("%s è Stordito e perde il turno." % e.nome)
		return
	e.dex = e.base("des") + e.dado("des") - u.eff.get("debole", 0) - b.x.get("meno_des", 0)
	if b.x.has("max_des"): e.dex = mini(e.dex, b.x.max_des)
	e.dex = maxi(0, e.dex)
	e.mossa_gratis = 1 if b.tattica() else 0
	gratis_mosse = e.blocc("movk")
	if p.posto(e.i) == "ia" and not p.ospite and p.ia and (p.letti >= p.registro.size()): await p.ia.pianifica(self)
	await corpo()

## Il turno vero e proprio, dopo gli effetti iniziali.
func corpo() -> void:
	# prima del tiro
	var giri := 0
	while ok() and not e.tirato and not fine and giri < 40:
		giri += 1
		_crea_granate()
		var o := opz_mosse() + opz_libere()
		if e.dex > 0 or _dadi_gratis(): o.append({"a": "lancia", "testo": "Scegli bersaglio e dadi", "sotto": "Destrezza rimasta: %d" % e.dex})
		o.append({"a": "fine", "testo": "Fine turno"})
		var k: int = await p.scegli(e.i, "turno", "Turno di %s" % e.nome, o, {"batt": true, "mostra": true, "fase": "prima"})
		if k < 0: return
		await esegui(o[k])
	# dopo il tiro
	giri = 0
	while ok() and e.tirato and not fine and giri < 60:
		giri += 1
		_crea_granate()
		var o2 := opz_tiro() + opz_bp() + opz_libere()
		o2.append({"a": "fine", "testo": "Fine turno"})
		var k2: int = await p.scegli(e.i, "risolvi", "%s: usa i dadi" % e.nome, o2, {"batt": true, "mostra": true, "fase": "dopo"})
		if k2 < 0: return
		await esegui(o2[k2])
	if not p.fermata: await _chiudi()

var _curato := false
func _cure_inizio() -> void:
	if _curato or not u.vivo: return
	_curato = true
	var n := e.blocc("regen") + e.att_k("recu")
	if e.id == "patches":
		if e.piu:
			var fer := vivi_g().filter(func(x): return x.hp < x.max_hp())
			if fer.size() > 0:
				var c: Eroe = await p.scegli_eroe("cura_chi", "Grande recupero: chi cura 1 PF?", fer, {"chi": e.i, "n": 1, "batt": true})
				if c: await cura(c, 1)
		else: n += 1
	if n > 0: await cura(e, n)
	for s in e.attivi:
		if s.k == "boost":
			for z in e.attivi:
				if z.k == "buff":
					var mx: int = z.get("max", z.v)
					z.v = mini(mx, z.v + s.v)
					break

func cura(c: Eroe, n: int) -> void:
	var g := p.cura(c, n)
	if g > 0:
		dico("%s recupera %d PF (%d/%d)." % [c.nome, g, c.hp, c.max_hp()])
		await b.ev("cura", {"u": c.u, "n": g})

func _chiudi() -> void:
	# granate tirate e non risolte: sono obbligatorie
	for k in b.tiro.size():
		if ok() and not b.tiro[k].get("usato", false) and _obbligo(b.tiro[k]): await usa_dado(k, "usa")
	# contrattacchi e Terrore
	for w in b.unita.duplicate():
		if w.lato != "n" or not w.vivo: continue
		if u in w.ferito_da and w.ha("sferzata") and Battaglia.adiac(w.pos, u.pos) and u.vivo:
			p.dico("%s contrattacca!" % w.nome)
			await b.danno(u, w.val("sferzata"), {"da": w})
		if u in w.attaccato_da and w.ha("terrore") and u.vivo: await b.effetto(u, "terrore", 2, w)
	if ok() and b.x.get("toccata", false) and e.tirato:
		var r := b.raggiungi(u.pos, 3, b.diag_ora())
		var o := [{"testo": "Resta qui", "pos": u.pos}]
		for q in r: o.append({"testo": "Posizione", "pos": q})
		var k2: int = await p.scegli(e.i, "sposta", "Toccata e fuga: ti sposti?", o, {"batt": true})
		if k2 > 0: await b._muovi(u, o[k2].pos)
	while e.ossa() > 5 and e.bp.size() > 0: b.togli_da(e.bp, e.bp[-1])
	if e.id == "tantrum" and e.furia == 5 and not e.piu:
		dico("Crollo! La Furia di Tantrum torna a 1.0.")
		_furia_riparti()
	u.eff.erase("debole")
	if u.eff.has("terrore"):
		u.eff.terrore -= 1
		if u.eff.terrore <= 0: u.eff.erase("terrore")
	b.tiro = []
	e.bers = null

# ------------------------------------------------------------------ opzioni prima del tiro
func costo_mossa() -> int: return b.x.get("costo_mossa", 1)

func opz_mosse() -> Array:
	var o := []
	if b.x.get("corsia1", false) or u.eff.has("bloccato"): return o
	var c := costo_mossa()
	var passi := e.dex / c + e.mossa_gratis + gratis_mosse
	var r := b.raggiungi(u.pos, passi, b.diag_ora())
	for q in r:
		var paga: int = maxi(0, r[q] - gratis_mosse - e.mossa_gratis) * c
		o.append({"a": "muovi", "pos": q, "passi": r[q], "costo": paga, "testo": "Muovi (%d Destrezza)" % paga})
	return o

func _muovi_di(q: int, passi: int) -> void:
	if b.x.get("fango", false) and not b.x.get("fango_ok_%d_%d" % [e.i, b.round_n], false):
		var v := p.d6()
		await b.ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": v}], "titolo": "Nel fango"})
		if v <= 3:
			u.eff["bloccato"] = 1
			dico("%s resta impantanato e non si muove in questo round." % e.nome)
			return
		b.x["fango_ok_%d_%d" % [e.i, b.round_n]] = true
	for k in passi:
		if gratis_mosse > 0: gratis_mosse -= 1
		elif e.mossa_gratis > 0: e.mossa_gratis -= 1
		else: e.dex -= costo_mossa()
	await b._muovi(u, q)

func bersagli() -> Array:
	var l := []
	var sch := []
	var mischia := b.nemici().filter(func(w): return w.forma == "m" and not w.inerte)
	for w in b.nemici():
		if w.eff.has("intoccabile") or w.eff.has("volo"): continue
		var ad := Battaglia.adiac(u.pos, w.pos)
		if e.d.forma == "m" and not ad: continue
		if w.ha("ombra") and not ad: continue
		if u.eff.get("terrore", 0) == 1 and w.ha("terrore"): continue
		if b.x.get("prima_mischia", false) and w.forma == "d" and mischia.size() + b.fila.filter(func(c): return Dati.nemico(c.id).forma == "m").size() > 0: continue
		l.append(w)
		if ad and w.eff.has("scherno"): sch.append(w)
	return sch if sch.size() > 0 else l

func _dadi_gratis() -> bool:
	return not e.ha_bott("brocchiere").is_empty() and not b.x.get("no_dif", false)

func puo_abilita() -> bool:
	if b.round_n <= b.x.get("no_ab_fino", 0) or b.round_n <= b.x.get("solo_dif_fino", 0): return false
	if b.round_n <= b.x.get("mischia_solo_dif", 0) and e.d.forma == "m": return false
	if b.x.get("ladri", false) and not b.x.get("corsia1_caduta", false): return false
	return true

func opz_dadi() -> Array:
	var o := []
	var solo_dif: bool = b.round_n <= b.x.get("solo_dif_fino", 0) or (b.round_n <= b.x.get("mischia_solo_dif", 0) and e.d.forma == "m")
	var solo_ab: bool = b.round_n <= b.x.get("solo_ab_fino", 0)
	var dis := u.eff.has("disabile")
	if e.bers and not solo_dif and not solo_ab:
		for k in e.att_tot(b.x.get("no_dado_att", false)): o.append({"t": "att", "testo": "Attacco", "sotto": "1 1 1 1 2 Ossa"})
	if not b.x.get("no_dif", false) and not solo_ab:
		for k in e.dif_disp(): o.append({"t": "dif", "testo": "Difesa", "sotto": "1 1 1 2 Ossa Ossa"})
	if puo_abilita() and not dis:
		for n in e.pronti():
			if not tirabile(n): continue
			o.append({"t": "ab", "n": n, "testo": e.d.ab[n][0], "sotto": Partita.riassunto_ab(e, n)})
	return o

func tirabile(n: int) -> bool:
	var k: String = Dati.faccia(e.id, n, 5)[0]
	if e.id == "tantrum" and n in [1, 2, 3, 8, 16]: return false
	if e.id == "boomer":
		if n == 4: return false
		if n in [5, 6, 7, 8, 9, 10, 11] and e.granate <= 0: return false
		if n == 13 and b.sconfitti_qui.is_empty(): return false
	if e.id == "patches":
		if n == 11 and e.blocc("celle") <= 0: return false
		if n == 12: return false
	if k in ["lama", "vel", "giu"] and e.bers == null: return false
	return true

func granata(n: int) -> bool: return e.id == "boomer" and n in [5, 6, 7, 8, 9, 10, 11]

func _crea_granate() -> void:
	if e.id != "boomer": return
	while e.granate < 3:
		var jolly := e.blocc("parti")
		var manca := 0
		for k in ["el", "cas", "mic"]:
			if e.blocc(k) <= 0: manca += 1
		if manca > jolly: return
		for k in ["el", "cas", "mic"]:
			var kk: String = k if e.blocc(k) > 0 else "parti"
			for s in e.bloccati.duplicate():
				if s.k == kk:
					s.v -= 1
					if s.v <= 0: b.togli_da(e.bloccati, s)
					break
		e.granate += 1
		dico("Boomer costruisce una granata (%d pronte)." % e.granate)

# ------------------------------------------------------------------ tiro
func lancia() -> void:
	var bl := bersagli()
	var neur := not e.ha_bott("impianto").is_empty()
	if bl.size() > 0:
		var o := []
		for w in bl: o.append({"testo": w.nome, "u": w.id, "sotto": "%d/%d PF, Difesa %d" % [w.hp, w.hpmax, w.difesa_tot()]})
		o.append({"testo": "Nessun bersaglio", "sotto": "Solo Difesa e abilità senza bersaglio."})
		var k: int = await p.scegli(e.i, "bersaglio", "%s: chi prendi di mira?" % e.nome, o, {"batt": true, "annulla": true})
		if k < 0: return
		e.bers = bl[k] if k < bl.size() else null
	var od := opz_dadi()
	if od.is_empty() and not _dadi_gratis():
		fine = true
		return
	var mx := mini(e.dex, od.size())
	var sel: Array = []
	if mx > 0: sel = await p.chiedi(e.i, "dadi", "%s: scegli fino a %d dadi" % [e.nome, mx], od, {"min": 0, "max": mx, "batt": true, "mostra": true, "bers": e.bers.id if e.bers else -1})
	if p.fermata: return
	# granate: ognuna vuole la sua
	var gn := 0
	var scelti := []
	for k in sel:
		var c: Dictionary = od[k]
		if c.t == "ab" and granata(c.n):
			gn += 1
			if gn > e.granate: continue
		if c.t == "ab" and e.id == "patches" and c.n == 11: _spendi_cella()
		scelti.append(c)
	e.granate -= mini(gn, e.granate)
	e.dex -= scelti.size()
	var mire := {}
	for c in scelti:
		if c.t == "ab":
			var q = await _mira(c.n)
			if q != null: mire[c.n] = q
	b.tiro = []
	for c in scelti: b.tiro.append(_getta(c.t, c.get("n", 0)))
	for d in b.tiro:
		if d.t == "ab" and mire.has(d.n): d["mira"] = mire[d.n]
	if _dadi_gratis(): b.tiro.append(_getta("dif", 0))
	var co: Dictionary = e.ha_bott("collana")
	if e.bers and not co.is_empty() and co.get("tipo", "") == e.bers.b.get("tipo", "?"):
		for k in co.get("conta", 0): b.tiro.append(_getta("att", 0))
	e.tirato = true
	await b.ev("tiro", {"eroe": e.i, "dadi": b.tiro, "titolo": e.nome, "turno": true})
	await _ossa_tirate(b.tiro)
	if not ok(): return
	if b.tiro.filter(func(d): return d.t == "att").size() > 0: _attaccato()

func _attaccato() -> void:
	if e.bers and not u in e.bers.attaccato_da:
		e.bers.attaccato_da.append(u)
		if e.id == "tantrum": b._furia_su(e, 1)

func _spendi_cella() -> void:
	for s in e.bloccati.duplicate():
		if s.k == "celle":
			s.v -= 1
			if s.v <= 0: b.togli_da(e.bloccati, s)
			return

func _getta(t: String, n: int) -> Dictionary:
	var d := {"t": t, "n": n, "usato": false}
	if t == "att":
		d["v"] = p.tira(Dati.D_ATT)
		d["k"] = "osso" if d.v == 0 else "att"
	elif t == "dif":
		d["v"] = b._dif_dado(e)
		d["k"] = "osso" if d.v == 0 else "dif"
	else:
		d["f"] = p.rng.randi_range(0, 5)
		_leggi(d)
	return d

func _leggi(d: Dictionary) -> void:
	var f := Dati.faccia(e.id, d.n, d.f)
	d["k"] = f[0]
	d["v"] = f[1]
	if e.id == "boomer" and e.piu and d.n in [1, 2, 3]:
		if d.k == "osso":
			d.k = ["", "el", "cas", "mic"][d.n]
			d.v = 1
		else: d.v = mini(3, d.v + 1)

func _ossa_tirate(l: Array) -> void:
	# le Ossa bianche vanno da sole nel Piano di riserva; le Sfere fanno pagare ogni Ossa
	var tot := 0
	for d in l:
		if d.k == "osso" or d.k == "osso!" or d.k == "osso~": tot += 1 if d.t != "ab" else d.v
		if d.t != "ab" and d.k == "osso" and not d.usato and not b.x.get("no_bp", false):
			if e.ossa() < 6:
				e.bp.append({"t": d.t, "n": 0, "di": e.i, "o": 2 if b.x.get("doppie_ossa", false) else 1})
				d.usato = true
				d["bp"] = true
	var sf = b.x.get("ossa_male", false) == true
	if p.batt and b.tir and b.tir.b.get("id", "") == "gendricks" and b.nemici().filter(func(w): return w.chip == "sfera").size() > 0: sf = true
	if sf and tot > 0:
		dico("La Sfera punisce le Ossa.")
		await b.danno(u, tot, {})

func _mira(n: int):
	var t: String = Dati.faccia(e.id, n, 5)[0]
	if e.id != "boomer": return null
	var o := []
	if t == "fr" or t == "sfr":
		for q in 16:
			var w := b.in_pos(q)
			o.append({"testo": w.nome if w else "Posizione vuota", "pos": q})
	elif t in ["stu", "nap", "dis"]:
		for w in b.nemici():
			if not w.inerte: o.append({"testo": w.nome, "u": w.id})
	elif t == "fumo":
		for c in vivi_g(): o.append({"testo": c.nome, "u": c.u.id})
	else: return null
	if o.is_empty(): return null
	var k: int = await p.scegli(e.i, "mira", "Dove tira Boomer: %s?" % e.d.ab[n][0], o, {"batt": true, "gr": t})
	return o[k] if k >= 0 else null

# ------------------------------------------------------------------ opzioni dopo il tiro
func _obbligo(d: Dictionary) -> bool:
	return d.t == "ab" and (granata(d.n) or (e.id == "boomer" and d.n == 16) or d.k == "teschio" or d.k == "osso!")

func danno_att() -> int:
	var t := 0
	for d in b.tiro:
		if d.t == "att" and not d.usato: t += d.v
	return t

func _bonus() -> int:
	var t := e.blocc("dank")
	if b.tattica() and e.bers:
		for w in b.gruppo():
			if w != u and Battaglia.adiac(w.pos, e.bers.pos):
				t += 1
				break
	return t

func opz_tiro() -> Array:
	var o := []
	var da := danno_att()
	if da > 0 and e.bers and e.bers.vivo:
		o.append({"a": "attacco", "testo": "Attacca %s: %d Danni" % [e.bers.nome, da + _bonus()], "n": da + _bonus(), "u": e.bers.id})
	for k in b.tiro.size():
		var d: Dictionary = b.tiro[k]
		if d.usato: continue
		if d.t == "dif" and d.v > 0:
			if e.liberi_attivi() > 0: o.append({"a": "dado", "d": k, "modo": "attivo", "testo": "Difesa %d negli spazi Attivi" % d.v})
			if e.id == "picket" and e.piu and e.liberi_bloccati() > 0: o.append({"a": "dado", "d": k, "modo": "blocca", "testo": "Difesa %d negli spazi Bloccati" % d.v})
		elif d.t == "ab": o += _opz_ab(k, d)
	return o

func _opz_ab(k: int, d: Dictionary) -> Array:
	var nome: String = e.d.ab[d.n][0]
	var tf := Dati.testo_faccia(e.id, d.n, d.f)
	var o := []
	var agg := func(modo: String, t: String): o.append({"a": "dado", "d": k, "modo": modo, "testo": "%s: %s" % [nome, t], "sotto": tf})
	var bv: bool = e.bers != null and e.bers.vivo
	match d.k:
		"osso", "osso~", "osso!":
			if e.ossa() < 6 and not b.x.get("no_bp", false): agg.call("bp", "%d Ossa nel Piano di riserva" % d.v)
		"el", "cas", "mic", "parti", "regen", "movk", "difk", "dank", "scherk", "addif", "e325":
			if e.liberi_bloccati() > 0: agg.call("blocca", "mettilo in uno spazio Bloccato")
		"ricura", "xcura":
			for j in b.tiro.size():
				if not b.tiro[j].usato and b.tiro[j].k == "cura" and b.tiro[j].n in [1, 7]: agg.call("su%d" % j, "usalo su " + e.d.ab[b.tiro[j].n][0])
			if e.liberi_bloccati() > 0: agg.call("blocca", "conservalo in uno spazio Bloccato")
		"ribuff":
			for j in b.tiro.size():
				if not b.tiro[j].usato and b.tiro[j].t == "ab" and b.tiro[j].n in [9, 10, 14, 16]: agg.call("su%d" % j, "rilancia " + e.d.ab[b.tiro[j].n][0])
			if e.liberi_bloccati() > 0: agg.call("blocca", "conservalo in uno spazio Bloccato")
		"fumo", "buff", "buffatt", "difa", "recu", "boost", "inter", "vita":
			var c := vivi_g().filter(func(z): return z.liberi_attivi() > 0 and (d.k != "inter" or z != e) and (e.id != "boomer" or d.k != "buff" or z == e))
			if d.k == "boost": c = c.filter(func(z): return z.att_k("buff") > 0)
			if d.k == "fumo" or c.size() > 0: agg.call("usa", "usa")
			if d.k == "vita":
				for z in p.eroi:
					if z.ko and not _in_rianimati(z):
						agg.call("rianima", "rianima un compagno")
						break
		"cura":
			for z in vivi_g():
				if z.hp < z.max_hp():
					agg.call("usa", "cura %d PF" % d.v)
					break
			for s in e.bloccati:
				if s.k in ["xcura", "ricura"] and d.n in [1, 7]: agg.call("mod_" + s.k, "applica prima " + e.d.ab[s.n][0])
		"rian":
			for z in p.eroi:
				if z.ko and not _in_rianimati(z):
					agg.call("usa", "rianima con %d PF" % d.v)
					break
		"carne":
			if e.hp < e.max_hp(): agg.call("usa", "usa")
		"lama", "vel":
			if bv: agg.call("usa", "usa su " + e.bers.nome)
		"giu":
			if bv: agg.call("usa", "usa su " + e.bers.nome)
		"menoatt", "disa":
			for w in b.nemici():
				if not w.inerte and Battaglia.adiac(w.pos, u.pos) and (d.k == "menoatt" or pt(w) <= d.v):
					agg.call("usa", "usa")
					break
		"arvel", "sfer", "duro", "piuatt", "piuattx", "scher":
			if e.liberi_attivi() > 0: agg.call("usa", "mettilo in uno spazio Attivo")
		"scam", "rush", "rip":
			if d.k != "rip": agg.call("usa", "usa subito")
			if e.liberi_attivi() > 0: agg.call("attivo", "conservalo in uno spazio Attivo")
		"rab":
			if e.furia >= 0:
				if e.furia + d.v <= 5: agg.call("piu", "Furia +0.%d" % (d.v * 2))
				if e.furia - d.v >= 0: agg.call("meno", "Furia -0.%d" % (d.v * 2))
		"avanza":
			if _puo_avanzare(): agg.call("usa", "Avanza")
		"birra":
			if e.liberi_attivi() > 0: agg.call("usa", "bevi")
		"loot", "gran", "hhg", "piu", "bb", "bbp", "fr", "stu", "nap", "napp", "dis", "son", "sbb", "sfr", "teschio", "zap", "perma", "dardo", "ascia", "ispira", "stutti", "salto":
			if d.k == "gran" and e.granate >= 3: pass
			elif d.k == "ascia" and e.asce >= 3: pass
			elif d.k == "piu" and b.tiro.filter(func(z): return z.t == "ab" and z.n in [5, 6] and not z.usato).is_empty(): pass
			else: agg.call("usa", "usa")
			if d.k == "teschio":
				for s in e.bloccati:
					if s.k == "ribuff": agg.call("mod_ribuff", "rilancialo col Distillatore")
	return o

func _in_rianimati(z: Eroe) -> bool:
	for r in b.rianimati:
		if r[0] == z: return true
	return false

func costo_bp(c: int) -> int: return maxi(0, c - (0 if e.ha_bott("funghi").is_empty() else 1))

func opz_bp() -> Array:
	var o := []
	if e.bp_usato or b.x.get("no_bp", false): return o
	var os := e.ossa()
	var bv: bool = e.bers != null and e.bers.vivo
	for c in e.d.bp:
		if costo_bp(c) > os: continue
		var si := true
		match e.id + str(c):
			"boomer1", "boomer4", "patches3": si = bv
			"boomer2": si = b.tiro.filter(func(d): return d.t == "ab" and d.n <= 3 and not d.usato).size() > 0
			"picket2", "picket5": si = bv and (e.difesa() + e.blocc("difk") + _dif_nuova()) > 0
			"picket3": si = b.tiro.filter(func(d): return not d.usato or d.get("bp", false)).size() > 0
			"picket4": si = true
			"patches2": si = vivi_g().filter(func(z): return z.hp < z.max_hp()).size() > 0
			"patches4": si = e.consumabili_fuori().size() > 0
			"patches5": si = e.blocc("celle") > 0 and b.nemici().size() > 0
			"tantrum1": si = e.furia >= 0 and e.furia < 5
			"tantrum2": si = e.furia > 0
			"tantrum4": si = e.asce < 3
			"tantrum5": si = e.hp < e.max_hp()
		if si: o.append({"a": "bp", "c": c, "costo": costo_bp(c), "testo": "Piano di riserva %d: %s" % [costo_bp(c), e.d.bp[c][0]], "sotto": e.d.bp[c][1]})
	if not e.piu and os >= costo_bp(6): o.append({"a": "bp", "c": 6, "costo": costo_bp(6), "testo": "Piano di riserva %d: Innata +1!" % costo_bp(6), "sotto": "%s: %s" % [e.d.innata1[0], e.d.innata1[1]]})
	for t in e.bottini:
		if not t.t or not t.ok: continue
		var c2: int = Dati.TESORI[t.id][2]
		if c2 == 0 or costo_bp(c2) > os or e.usati_batt.has(t.id): continue
		var si2 := true
		match t.id:
			"infusore": si2 = opz_dadi().filter(func(z): return not _gia(z)).size() > 0
			"frecce": si2 = bv and e.bers.difese.size() > 0 and e.liberi_attivi() > 0
			"laser": si2 = bv
			"fulmine": si2 = b.nemici().filter(func(w): return pt(w) <= 5 and not w.inerte).size() > 0
			"stimolante": si2 = e.st.hp > 0 and e.hp < e.max_hp() - 1
			"cerotti": si2 = vivi_g().filter(func(z): return z.hp < z.max_hp()).size() > 0
			"fiale": si2 = bv and b.tiro.filter(func(d): return d.t == "att" and d.v > 0).size() > 0
			"latta": si2 = b.tiro.filter(func(d): return not d.usato or d.get("bp", false)).size() > 0
			"cintura": si2 = _esauriti().size() > 0
			"boomerang": si2 = b.nemici().size() > 0
		if si2: o.append({"a": "est", "b": t, "costo": costo_bp(c2), "testo": "%s (%d Ossa)" % [Dati.TESORI[t.id][0], costo_bp(c2)], "sotto": Dati.TESORI[t.id][1]})
	return o

func _dif_nuova() -> int:
	var t := 0
	for d in b.tiro:
		if not d.usato and (d.t == "dif" or d.k == "difa"): t += d.v
	return t

func _gia(z: Dictionary) -> bool:
	if z.t == "ab":
		for d in b.tiro:
			if d.t == "ab" and d.n == z.n: return true
		return false
	var n := 0
	for d in b.tiro:
		if d.t == z.t: n += 1
	var disp := e.att_tot(b.x.get("no_dado_att", false)) if z.t == "att" else e.dif_disp()
	return n >= disp

func _esauriti() -> Array:
	var o := []
	for z in vivi_g():
		for n in z.ab:
			if z.ab[n].dove == "esausto": o.append({"eroe": z.i, "n": n, "testo": ("" if z == e else z.nome + ": ") + z.d.ab[n][0]})
		if z.es_att > 0: o.append({"eroe": z.i, "s": "att", "testo": z.nome + ": dado Attacco"})
		if z.es_dif > 0: o.append({"eroe": z.i, "s": "dif", "testo": z.nome + ": dado Difesa"})
	return o

# ------------------------------------------------------------------ azioni libere (prima e dopo il tiro)
func opz_libere() -> Array:
	var o := []
	var bv: bool = e.bers != null and e.bers.vivo
	if e.id == "picket":
		if e.tirato and gratis_mosse > 0 and not b.x.get("corsia1", false) and not u.eff.has("bloccato"):
			var r := b.raggiungi(u.pos, gratis_mosse, b.diag_ora())
			for q in r: o.append({"a": "muovi", "pos": q, "passi": r[q], "costo": 0, "testo": "Muovi gratis"})
		for s in e.attivi:
			if s.k in ["scam", "rush"]: o.append({"a": "attivo", "s": s, "testo": "Usa %s (%s)" % [{"scam": "Scambio", "rush": "Carica"}[s.k], e.d.ab[s.n][0]], "sotto": Dati.FACCE[s.k]})
	if e.id == "tantrum":
		if e.asce > 0 and not e.ascia_usata and b.nemici().filter(func(w): return not Battaglia.adiac(w.pos, u.pos)).size() > 0:
			o.append({"a": "ascia", "testo": "Lancia un'ascia (%d)" % e.asce, "sotto": "2 Danni a un nemico non adiacente. Una volta per turno."})
		if e.morti > 0 and e.hp < e.max_hp(): o.append({"a": "morti", "testo": "Conta dei caduti: cura %d PF" % e.morti, "sotto": "Il contatore torna a 0."})
		if e.furia > 0 and e.furia < 4:
			var n: int = e.furia_n
			if n == 1 and e.ossa() < 6: o.append({"a": "furia", "testo": "Furia 1.%d: esaurisci per %d Ossa" % [e.furia * 2, e.furia]})
			if n == 2 and e.hp < e.max_hp(): o.append({"a": "furia", "testo": "Furia 2.%d: esaurisci per curare %d PF" % [e.furia * 2, e.furia]})
			if n == 3 and bv: o.append({"a": "furia", "testo": "Furia 3.%d: esaurisci per 2 Danni" % (e.furia * 2)})
		if e.furia == 4:
			var lim: int = [0, 1, 5, 20][e.furia_n]
			for w in b.nemici():
				if pt(w) <= lim and Battaglia.adiac(w.pos, u.pos): o.append({"a": "esegui", "u": w.id, "testo": "Furia: Esegui %s" % w.nome, "sotto": "Sconfitto subito. Il dado Furia si esaurisce."})
			if _puo_avanzare(): o.append({"a": "avanza", "testo": "Furia: Avanza a %d.0" % (e.furia_n + 1)})
	for bo in e.bottini:
		if bo.t: continue
		var si := false
		match bo.id:
			"carnepalude": si = e.hp < e.max_hp()
			"bacche", "erbe", "acqua": si = e.hp < e.max_hp()
			"semi": si = vivi_g().filter(func(z): return z.hp < z.max_hp()).size() > 0
			"scoperta": si = e.consumabili_fuori().size() > 0
			"asce": si = b.nemici().size() > 0
			"pezzi": si = _esauriti().size() > 0
			"meccanica": si = not e.tirato
			"incenso": si = bv and e.tirato
			"riflessi": si = e.tirato and b.tiro.filter(func(d): return not d.usato or d.get("bp", false)).size() > 0
			"radice": si = not e.usati_batt.has("radice")
		if si: o.append({"a": "bott", "b": bo, "testo": "Usa: " + p.nome_bott(bo), "sotto": p.testo_bott(bo)})
	for s in e.bloccati:
		if e.liberi_bloccati() <= 0 and s.k in ["regen", "movk", "difk", "dank", "scherk", "celle", "parti", "el", "cas", "mic", "addif", "xcura", "ricura", "ribuff", "dif"]: o.append({"a": "libera", "s": s, "testo": "Togli dallo spazio Bloccato: " + b.nome_spazio(s), "piccolo": true})
	for s in e.attivi:
		if s.k != "furia" and e.liberi_attivi() <= 0: o.append({"a": "libera", "s": s, "testo": "Togli dallo spazio Attivo: " + b.nome_spazio(s), "piccolo": true})
	return o

func _puo_avanzare() -> bool:
	return e.furia >= 0 and e.furia < 5 and e.furia_n < 3 and e.ab[e.furia_n + 1].dove != "fuori" and not (e.furia_n + 1) in e.furia_usati

func _furia_set(n: int, f: int) -> void:
	e.furia_n = n
	e.furia = f
	for s in e.attivi:
		if s.k == "furia":
			s.n = n
			s.v = f
			return
	e.attivi.append({"t": "ab", "k": "furia", "v": f, "di": e.i, "n": n})

func _furia_riparti() -> void:
	if 1 in e.furia_usati and e.furia_n != 1:
		_furia_via()
		return
	_furia_set(1, 0)

func _furia_via() -> void:
	e.furia = -1
	for s in e.attivi.duplicate():
		if s.k == "furia": e.attivi.erase(s)

func _furia_esaurisci() -> void:
	var n: int = e.furia_n
	e.furia_usati.append(n)
	if n > 1 and not 1 in e.furia_usati: _furia_set(1, 0)
	else: _furia_via()

# ------------------------------------------------------------------ esecuzione
func trova(idu: int) -> Unita:
	for w in b.unita:
		if w.id == idu: return w
	return null

func scegli_u(chiave: String, titolo: String, l: Array, x := {}) -> Unita:
	var o := []
	for w in l: o.append({"testo": w.nome, "u": w.id, "sotto": "%d/%d PF" % [w.hp, w.hpmax]})
	x["batt"] = true
	var k: int = await p.scegli(e.i, chiave, titolo, o, x)
	return l[k] if k >= 0 else null

func scegli_c(chiave: String, titolo: String, l: Array, x := {}) -> Eroe:
	x["chi"] = e.i
	x["batt"] = true
	return await p.scegli_eroe(chiave, titolo, l, x)

func esegui(o: Dictionary) -> void:
	match o.a:
		"fine": fine = true
		"muovi": await _muovi_di(o.pos, o.passi)
		"lancia": await lancia()
		"attacco": await attacco(o.n)
		"dado": await usa_dado(o.d, o.modo)
		"bp": await piano(o.c)
		"est": await estensione(o.b)
		"libera":
			if o.s in e.attivi: b.togli_da(e.attivi, o.s)
			else: b.togli_da(e.bloccati, o.s)
		"attivo": await _guardiano(o.s.k, o.s)
		"ascia":
			var t: Unita = await scegli_u("bers_danno", "Contro chi lanci l'ascia?", b.nemici().filter(func(w): return not Battaglia.adiac(w.pos, u.pos)), {"n": 2})
			if t:
				e.asce -= 1
				e.ascia_usata = true
				dico("Tantrum lancia un'ascia contro %s." % t.nome)
				await b.danno(t, 2, {"da": u})
		"morti":
			var n: int = e.morti
			e.morti = 0
			await cura(e, n)
		"furia":
			var f: int = e.furia
			var n2: int = e.furia_n
			_furia_esaurisci()
			if n2 == 1: e.bp.append({"t": "fur", "n": 0, "di": e.i, "o": f})
			elif n2 == 2: await cura(e, f)
			else: await b.danno(e.bers, 2, {"da": u})
			dico("Tantrum sfoga la Furia.")
		"esegui":
			var w: Unita = trova(o.u)
			_furia_esaurisci()
			dico("Tantrum esegue %s!" % w.nome)
			w.hp = 0
			await b.ev("danno", {"u": w, "n": 99, "da": u})
			await b._abbattuto(w, u)
		"avanza": _furia_set(e.furia_n + 1, 0)
		"bott": await usa_bott(o.b)

func attacco(tot: int) -> void:
	var t := e.bers
	var vals := []
	for d in b.tiro:
		if d.t == "att" and not d.usato and d.v > 0:
			d.usato = true
			vals.append(d.v)
	vals.sort()
	vals.reverse()
	dico("%s attacca %s: %d Danni." % [e.nome, t.nome, tot])
	await b.ev("attacco", {"da": u, "a": t})
	var per := await b.danno(t, tot, {"da": u, "att": true})
	if per > 0 and t.ha("rompi"):
		var s := 0
		var n := 0
		for v in vals:
			if s >= per: break
			s += v
			n += 1
		e.es_att += n
		dico("Rompi! %d dadi Attacco di %s si esauriscono." % [n, e.nome])

func consuma(d: Dictionary) -> void:
	d.usato = true
	e.ab[d.n].dove = "fuori" if e.cons(d.n) else "esausto"

func metti(c: Eroe, d: Dictionary, k: String, v: int) -> void:
	d.usato = true
	e.ab[d.n].dove = "attivo"
	c.attivi.append({"t": "ab", "k": k, "v": v, "di": e.i, "n": d.n, "max": v})
	dico("%s: %s su %s." % [e.nome, e.d.ab[d.n][0], c.nome])

func blocca(d: Dictionary) -> void:
	d.usato = true
	e.ab[d.n].dove = "bloccato"
	e.bloccati.append({"t": "ab", "k": d.k, "v": d.v, "di": e.i, "n": d.n})

func usa_dado(k: int, modo: String) -> void:
	var d: Dictionary = b.tiro[k]
	if d.usato: return
	if d.t == "dif":
		d.usato = true
		(e.attivi if modo == "attivo" else e.bloccati).append({"t": "dif", "k": "dif", "v": d.v, "di": e.i, "n": 0})
		return
	if modo == "bp" or (d.k.begins_with("osso") and modo == "usa"):
		d.usato = true
		if b.x.get("no_bp", false) or e.ossa() >= 6:
			consuma(d)
			return
		e.ab[d.n].dove = "bp"
		d["bp"] = true
		e.bp.append({"t": "ab", "k": d.k, "n": d.n, "di": e.i, "o": d.v * (2 if b.x.get("doppie_ossa", false) else 1), "riuso": d.k == "osso~"})
		return
	if modo == "blocca":
		blocca(d)
		if d.k == "scherk": u.eff["scherno"] = 9
		return
	if modo.begins_with("su"):
		var j := int(modo.substr(2))
		var z: Dictionary = b.tiro[j]
		if d.k == "xcura":
			z.v *= d.v
			consuma(d)
		else:
			await _rilancia_lista([j])
			d.v -= 1
			if d.v <= 0: consuma(d)
		return
	if modo.begins_with("mod_"):
		var kk := modo.substr(4)
		for s in e.bloccati.duplicate():
			if s.k == kk:
				if kk == "xcura":
					d.v *= s.v
					b.togli_da(e.bloccati, s)
				else:
					s.v -= 1
					if s.v <= 0: b.togli_da(e.bloccati, s)
					await _rilancia_lista([k])
				return
	if modo == "attivo":
		metti(e, d, d.k, d.v)
		return
	if modo == "rianima":
		await _rianima(d)
		return
	var nome: String = e.d.ab[d.n][0]
	var mira = d.get("mira", null)
	match d.k:
		"fr", "sfr":
			var n: int = d.v
			if d.k == "sfr" and _usa325(): n = 5 if n == 2 else 6
			consuma(d)
			if mira == null: return
			dico("%s: %d Danni!" % [nome, n])
			await b.ev("esplosione", {"pos": mira.pos, "n": n})
			var c := b.in_pos(mira.pos)
			if c: await b.danno(c, n, {"da": u})
			for q in Battaglia.vicini(mira.pos):
				var w := b.in_pos(q)
				if w: await b.danno(w, n / 2, {"da": u})
		"bb", "bbp", "sbb":
			var n2: int = d.v
			if d.k == "sbb" and _usa325(): n2 = 4 if n2 == 2 else 2
			consuma(d)
			dico("%s: %d Danni a tutti i nemici!" % [nome, n2])
			await b.ev("esplosione", {"pos": -1, "n": n2})
			for w in b.nemici(): await b.danno(w, n2, {"da": u})
			if d.k == "bbp":
				for w in b.gruppo(): await b.danno(w, d.v, {})
		"stu", "dis":
			consuma(d)
			var t: Unita = trova(mira.u) if mira != null and mira.has("u") else null
			if t and t.vivo and pt(t) <= d.v: await b.effetto(t, "stordito" if d.k == "stu" else "disabile", 1, u)
			else: dico("%s non ha effetto." % nome)
		"nap", "napp":
			var t2: Unita = trova(mira.u) if mira != null and mira.has("u") else null
			if t2 and t2.vivo:
				d.usato = true
				e.ab[d.n].dove = "nemico"
				t2.eff["napalm"] = {"r": d.v}
				t2.azz.append({"t": "ab", "k": "nap", "v": d.v, "di": e.i, "n": d.n})
				dico("Napalm su %s." % t2.nome)
				await b.ev("effetto", {"u": t2, "k": "napalm"})
			else: consuma(d)
			if d.k == "napp": await b.danno(u, 1, {})
		"fumo":
			var c2: Eroe = null
			if mira != null and mira.has("u"):
				var tw := trova(mira.u)
				if tw and tw.vivo: c2 = tw.e
			if c2 and c2.liberi_attivi() > 0: metti(c2, d, "fumo", d.v)
			else: consuma(d)
		"son":
			for w in b.gruppo():
				for k2 in Dati.NEGATIVI: w.eff.erase(k2)
			b.sonica = d.v
			dico("Purga sonica: via tutti gli effetti negativi dal Gruppo.")
			if e.liberi_attivi() > 0: metti(e, d, "son", d.v)
			else: consuma(d)
			await b.ev("effetto", {"u": u, "k": "son"})
		"piu":
			for z in b.tiro:
				if z.t == "ab" and z.n in [5, 6] and not z.usato and z.k in ["fr", "bb", "bbp"]: z.v += d.v
			consuma(d)
			dico("Botto più grosso: +%d Danni." % d.v)
		"gran":
			e.granate = mini(3, e.granate + d.v)
			consuma(d)
			dico("Una granata intatta!")
		"hhg":
			consuma(d)
			p.prendi_cons(e, 16)
		"loot":
			consuma(d)
			var bn := p.pesca_bottino()
			if bn != "": await p.dai_bottino(e, p.nuovo_bott(bn))
		"buff", "buffatt", "recu", "boost", "difa", "inter", "vita":
			var l := vivi_g().filter(func(z): return z.liberi_attivi() > 0 and (d.k != "inter" or z != e) and (e.id != "boomer" or z == e))
			if d.k == "boost": l = l.filter(func(z): return z.att_k("buff") > 0)
			var c3: Eroe = await scegli_c("a_chi", "%s: a chi?" % nome, l, {"k": d.k, "v": d.v})
			if c3: metti(c3, d, d.k, d.v)
		"cura":
			var c4: Eroe = await scegli_c("cura_chi", "Chi curi di %d PF?" % d.v, vivi_g().filter(func(z): return z.hp < z.max_hp()), {"n": d.v})
			if c4:
				consuma(d)
				await cura(c4, d.v)
		"carne":
			consuma(d)
			await cura(e, d.v)
		"rian": await _rianima(d)
		"lama":
			consuma(d)
			await b.danno(e.bers, d.v + e.blocc("dank"), {"da": u})
		"zap":
			var t3: Unita = await scegli_u("bers_danno", "Chi fulmini con %d Danni Puri?" % d.v, b.nemici(), {"n": d.v, "vero": true})
			consuma(d)
			if t3: await b.danno(t3, d.v, {"da": u, "vero": true})
		"vel":
			consuma(d)
			await b.effetto(e.bers, "veleno", d.v, u)
		"dardo":
			var t4: Unita = await scegli_u("bers_effetto", "Chi avveleni con il dardo?", b.nemici().filter(func(w): return not w.inerte), {"k": "veleno", "v": d.v})
			consuma(d)
			if t4: await b.effetto(t4, "veleno", d.v, u)
		"teschio":
			consuma(d)
			dico("Miscela contaminata! Patches si avvelena da solo.")
			await b.danno(u, d.v, {"vero": true})
		"perma":
			var c5: Eroe = await scegli_c("a_chi", "Chi guadagna +%d Salute per sempre?" % d.v, vivi_g().filter(func(z): return z.st.hp < 6), {"k": "perma", "v": d.v})
			consuma(d)
			if c5:
				c5.st.hp = mini(6, c5.st.hp + d.v)
				c5.u.hpmax = c5.max_hp()
				await cura(c5, d.v)
				dico("%s: Salute massima %d." % [c5.nome, c5.max_hp()])
		"scam", "rush": await _guardiano(d.k, d)
		"birra":
			metti(e, d, "birra", d.v)
			e.hp = 1
			u.hp = 1
			e.birra_turni = d.v
			dico("Picket beve la Birra orchesca: niente può ferirlo.")
		"ascia":
			e.asce = mini(3, e.asce + d.v)
			consuma(d)
			dico("Tantrum si procura un'ascia (%d)." % e.asce)
		"arvel", "sfer", "duro": metti(e, d, d.k, d.v)
		"piuatt", "piuattx":
			var extra: bool = d.k == "piuattx"
			metti(e, d, "piuatt", d.v)
			if extra and e.st.att < 6: await p.prova_stat(e, "att")
		"scher":
			metti(e, d, "scher", 1)
			u.eff["scherno"] = 1
		"rab":
			e.furia = clampi(e.furia + (d.v if modo == "piu" else -d.v), 0, 5)
			_furia_set(e.furia_n, e.furia)
			consuma(d)
		"avanza":
			consuma(d)
			_furia_set(e.furia_n + 1, 0)
		"giu":
			consuma(d)
			b.ordini_fine.append([e.bers, d.v])
			dico("%s è intimidito: scenderà nell'Iniziativa." % e.bers.nome)
		"menoatt":
			var t5: Unita = await scegli_u("bers_effetto", "Chi azzoppi?", b.nemici().filter(func(w): return not w.inerte and Battaglia.adiac(w.pos, u.pos)), {"k": "menoatt", "v": 1})
			if t5:
				d.usato = true
				e.ab[d.n].dove = "nemico"
				t5.mod_att += 1
				t5.azz.append({"t": "ab", "k": "menoatt", "v": 1, "di": e.i, "n": d.n})
				dico("%s ha 1 Attacco in meno per la battaglia." % t5.nome)
		"disa":
			var t6: Unita = await scegli_u("bers_effetto", "Chi disabiliti?", b.nemici().filter(func(w): return not w.inerte and Battaglia.adiac(w.pos, u.pos) and pt(w) <= d.v), {"k": "disabile", "v": 1})
			consuma(d)
			if t6: await b.effetto(t6, "disabile", 1, u)
		"ispira":
			consuma(d)
			b.ordini_fine.append(["gruppo", 0])
			dico("Il corno risuona: il Gruppo salirà in cima all'Iniziativa.")
		"stutti":
			consuma(d)
			for w in b.nemici():
				if pt(w) <= d.v: await b.effetto(w, "stordito", 1, u)
		"salto":
			var o := []
			for w in b.nemici():
				for q in Battaglia.vicini(w.pos):
					if b.in_pos(q) == null and o.filter(func(z): return z.pos == q).is_empty(): o.append({"testo": "Accanto a " + w.nome, "pos": q})
			var j2: int = await p.scegli(e.i, "sposta", "Dove salta Tantrum?", o, {"batt": true, "salto": true})
			consuma(d)
			if j2 >= 0:
				await b._muovi(u, o[j2].pos)
				var nb := bersagli()
				if nb.size() > 0:
					var t7: Unita = await scegli_u("bersaglio", "Nuovo bersaglio?", nb)
					if t7:
						e.bers = t7
						if b.tiro.filter(func(z): return z.t == "att").size() > 0: _attaccato()

func _usa325() -> bool:
	for s in e.bloccati.duplicate():
		if s.k == "e325":
			b.togli_da(e.bloccati, s)
			dico("L'Elemento 325 brilla nella Santa Granata!")
			return true
	return false

func _rianima(d: Dictionary) -> void:
	var l := p.eroi.filter(func(z): return z.ko and not _in_rianimati(z))
	var c: Eroe = await scegli_c("rianima_chi", "Chi rianimi con %d PF?" % d.v, l)
	consuma(d)
	if c:
		b.rianimati.append([c, d.v])
		dico("%s tornerà in battaglia a fine round." % c.nome)

func _guardiano(k: String, src: Dictionary) -> void:
	# src: dado tirato (ha "usato") oppure spazio Attivo
	var tirato: bool = src.has("usato")
	var secondo = null
	for s in e.attivi:
		if s.k == k and s != src: secondo = ["att", s]
	if secondo == null:
		for d in b.tiro:
			if d.t == "ab" and d.k == k and not d.usato and d != src: secondo = ["dado", d]
	var doppio := false
	if secondo != null: doppio = await p.si(e.i, "doppio", "Usi anche il secondo simbolo uguale per l'effetto potenziato?", {"batt": true})
	if k == "scam":
		var l := b.unita.filter(func(w): return w.vivo and w != u and w.pos >= 0 and Battaglia.adiac(w.pos, u.pos) and not w.inerte)
		if l.is_empty(): return
		var t: Unita = await scegli_u("scambio", "Con chi scambi posto?", l, {"doppio": doppio})
		if t == null: return
		var q := u.pos
		u.pos = t.pos
		t.pos = q
		dico("Picket scambia posto con %s." % t.nome)
		await b.ev("muovi", {"u": u, "da": q, "a": u.pos})
		if doppio:
			if t.e: await cura(t.e, 3)
			elif t.lato == "n": await b.danno(t, 3, {"da": u})
	else:
		var r := b.raggiungi(u.pos, 3, b.diag_ora())
		var o := [{"testo": "Resta qui", "pos": u.pos}]
		for q2 in r: o.append({"testo": "Posizione", "pos": q2})
		var j: int = await p.scegli(e.i, "sposta", "Carica: dove si sposta Picket?", o, {"batt": true, "doppio": doppio})
		if j > 0: await b._muovi(u, o[j].pos)
		if doppio:
			var ad := b.nemici().filter(func(w): return Battaglia.adiac(w.pos, u.pos))
			if ad.size() > 0:
				var t2: Unita = await scegli_u("bers_danno", "Chi travolgi con 3 Danni?", ad, {"n": 3})
				if t2: await b.danno(t2, 3, {"da": u})
	if tirato: consuma(src)
	else: b.togli_da(e.attivi, src)
	if doppio:
		if secondo[0] == "att": b.togli_da(e.attivi, secondo[1])
		else: consuma(secondo[1])
	if not e.tirato: return
	if e.bers and not e.bers in bersagli(): pass

func paga(c: int) -> void:
	e.bp_usato = true
	var t := 0
	while t < c and e.bp.size() > 0:
		var s: Dictionary = e.bp[0]
		t += s.o
		b.togli_da(e.bp, s)

func piano(c: int) -> void:
	paga(costo_bp(c))
	if c == 6:
		e.piu = true
		dico("%s ottiene l'Innata +1: %s!" % [e.nome, e.d.innata1[0]])
		if e.id == "patches":
			e.st.hp = mini(6, e.st.hp + 1)
			u.hpmax = e.max_hp()
			await cura(e, 1)
		await b.ev("innata", {"eroe": e.i})
		return
	dico("Piano di riserva di %s: %s." % [e.nome, e.d.bp[c][0]])
	match e.id + str(c):
		"boomer1": await b.danno(e.bers, 1, {"da": u})
		"boomer4": await b.danno(e.bers, 3, {"da": u})
		"boomer5": await b.effetto(u, "intoccabile")
		"boomer2":
			var idx := []
			for k in b.tiro.size():
				if b.tiro[k].t == "ab" and b.tiro[k].n <= 3 and not b.tiro[k].usato: idx.append(k)
			await _scegli_rilancio(idx, 1)
		"boomer3":
			var t: Unita = await scegli_u("bluff_chi", "Bomba bluff: chi sposti?", b.unita.filter(func(w): return w.vivo and w.pos >= 0 and not w.inerte))
			if t:
				var o := []
				for q in Battaglia.vicini(t.pos):
					if b.in_pos(q) == null: o.append({"testo": "Posizione", "pos": q})
				var j: int = await p.scegli(e.i, "bluff_dove", "Dove finisce %s?" % t.nome, o, {"batt": true, "chi_u": t.id})
				if j >= 0: await b._muovi(t, o[j].pos)
		"picket2", "picket5":
			var tot := e.blocc("difk")
			for l in [e.attivi, e.bloccati]:
				for s in l.duplicate():
					if s.k in ["dif", "difa", "difk"]:
						if s.k != "difk": tot += s.v
						b.togli_da(l, s)
			for d in b.tiro:
				if not d.usato and (d.t == "dif" or d.k == "difa"):
					tot += d.v
					if d.t == "ab": consuma(d)
					else: d.usato = true
			await b.danno(e.bers, tot + e.blocc("dank"), {"da": u})
			if c == 5 and e.bers.vivo and not e.bers.tiranno: await b.effetto(e.bers, "stordito", 1, u)
		"picket3":
			var idx2 := []
			for k in b.tiro.size():
				if not b.tiro[k].usato: idx2.append(k)
			await _scegli_rilancio(idx2, idx2.size())
		"picket4":
			await cura(e, 2)
			if e.liberi_attivi() > 0: e.attivi.append({"t": "dif", "k": "dif", "v": 2, "di": e.i, "n": 0})
		"patches2":
			var z: Eroe = await scegli_c("cura_chi", "Chi curi di 1 PF?", vivi_g().filter(func(w): return w.hp < w.max_hp()), {"n": 1})
			if z: await cura(z, 1)
		"patches3": await b.danno(e.bers, 2, {"da": u})
		"patches4": await p.scoperta(e)
		"patches5":
			_spendi_cella()
			var t2: Unita = await scegli_u("bers_danno", "Sovraccarico: chi colpisci con 4 Danni Puri?", b.nemici(), {"n": 4, "vero": true})
			if t2: await b.danno(t2, 4, {"da": u, "vero": true})
		"tantrum1": _furia_set(e.furia_n, mini(5, e.furia + 1))
		"tantrum2": _furia_set(e.furia_n, maxi(0, e.furia - 1))
		"tantrum4": e.asce = 3
		"tantrum5": await cura(e, 4)

func _scegli_rilancio(idx: Array, mx: int) -> void:
	if idx.is_empty(): return
	var o := []
	for k in idx: o.append({"testo": nome_dado(b.tiro[k]), "dado": k})
	var r: Array = await p.chiedi(e.i, "rilancia", "Quali dadi rilanci?", o, {"min": 1, "max": mx, "batt": true, "mostra": true})
	var l := []
	for j in r: l.append(idx[j])
	await _rilancia_lista(l)

func nome_dado(d: Dictionary) -> String:
	if d.t == "att": return "Attacco: " + ("Ossa" if d.v == 0 else str(d.v))
	if d.t == "dif": return "Difesa: " + ("Ossa" if d.v == 0 else str(d.v))
	return "%s: %s" % [e.d.ab[d.n][0], Dati.testo_faccia(e.id, d.n, d.f)]

func _rilancia_lista(l: Array) -> void:
	var nuovi := []
	for k in l:
		var d: Dictionary = b.tiro[k]
		if d.get("bp", false):
			# un Ossa bianco già nel Piano di riserva torna a essere un dado
			for s in e.bp:
				if s.t == d.t:
					e.bp.erase(s)
					break
			d["bp"] = false
		d.usato = false
		if d.t == "ab":
			d.f = p.rng.randi_range(0, 5)
			_leggi(d)
		else:
			var z := _getta(d.t, 0)
			d.v = z.v
			d.k = z.k
		nuovi.append(d)
	await b.ev("tiro", {"eroe": e.i, "dadi": b.tiro, "titolo": e.nome, "turno": true, "solo": l})
	await _ossa_tirate(nuovi)

func estensione(t: Dictionary) -> void:
	paga(costo_bp(Dati.TESORI[t.id][2]))
	dico("%s usa %s." % [e.nome, Dati.TESORI[t.id][0]])
	if Dati.TESORI[t.id][4] == 1: e.usati_batt[t.id] = true
	match t.id:
		"infusore":
			var o := opz_dadi().filter(func(z): return not _gia(z))
			o = o.filter(func(z): return z.t != "ab" or not granata(z.n) or e.granate > 0)
			var k: int = await p.scegli(e.i, "dado_extra", "Quale dado in più tiri?", o, {"batt": true})
			if k >= 0:
				var c: Dictionary = o[k]
				var m = null
				if c.t == "ab":
					if granata(c.n): e.granate -= 1
					if e.id == "patches" and c.n == 11: _spendi_cella()
					m = await _mira(c.n)
				var d := _getta(c.t, c.get("n", 0))
				if m != null: d["mira"] = m
				b.tiro.append(d)
				await b.ev("tiro", {"eroe": e.i, "dadi": b.tiro, "titolo": e.nome, "turno": true, "solo": [b.tiro.size() - 1]})
				await _ossa_tirate([d])
				if d.t == "att": _attaccato()
		"frecce":
			for v in e.bers.difese.duplicate():
				if e.liberi_attivi() <= 0: break
				e.bers.difese.erase(v)
				e.attivi.append({"t": "dif", "k": "dif", "v": v, "di": e.i, "n": 0})
		"rampino": await b.effetto(u, "intoccabile")
		"laser": b.sposta_ini(e.bers, 1)
		"induttore": b.sposta_ini(u, -1)
		"fulmine":
			var w: Unita = await scegli_u("bers_effetto", "Chi stordisci?", b.nemici().filter(func(z): return pt(z) <= 5 and not z.inerte), {"k": "stordito", "v": 1})
			if w: await b.effetto(w, "stordito", 1, u)
			var v6 := p.d6()
			await b.ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": v6}], "titolo": "Fulmine su un bastone", "extra": true})
			if v6 == 1: await b.effetto(u, "stordito", 1)
		"stimolante":
			e.st.hp -= 1
			u.hpmax = e.max_hp()
			await cura(e, 3)
		"boomerang":
			var w2: Unita = await scegli_u("bers_danno", "Boomerang: chi colpisci con 2 Danni?", b.nemici(), {"n": 2})
			if w2: await b.danno(w2, 2, {"da": u})
			var v7 := p.d6()
			await b.ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": v7}], "titolo": "Boomerang", "extra": true})
			if v7 >= 4: e.usati_batt[t.id] = true
		"cerotti":
			var c2: Eroe = await scegli_c("cura_chi", "Chi curi di 1 PF?", vivi_g().filter(func(z): return z.hp < z.max_hp()), {"n": 1})
			if c2: await cura(c2, 1)
		"fiale":
			var mx := 0
			for d2 in b.tiro:
				if d2.t == "att": mx = maxi(mx, d2.v)
			await b.effetto(e.bers, "veleno", mx, u)
		"latta":
			var idx := []
			for k3 in b.tiro.size():
				if not b.tiro[k3].usato: idx.append(k3)
			await _scegli_rilancio(idx, 1)
		"cintura": await _recupera_dado()

func _recupera_dado() -> void:
	var o := _esauriti()
	var k: int = await p.scegli(e.i, "recupera_dado", "Quale dado esaurito recuperi?", o, {"batt": true})
	if k < 0: return
	var z: Eroe = p.eroi[o[k].eroe]
	if o[k].has("n"): z.ab[o[k].n].dove = "pronto"
	elif o[k].s == "att": z.es_att -= 1
	else: z.es_dif -= 1

func usa_bott(bo: Dictionary) -> void:
	p.usa_bottino(e, bo)
	match bo.id:
		"carnepalude":
			await cura(e, 5)
			await b.effetto(u, "veleno", 2)
		"bacche": await cura(e, 3)
		"acqua": await cura(e, 2)
		"erbe": await cura(e, 1)
		"semi":
			var c: Eroe = await scegli_c("cura_chi", "Chi curi di 2 PF?", vivi_g().filter(func(z): return z.hp < z.max_hp()), {"n": 2})
			if c: await cura(c, 2)
		"scoperta": await p.scoperta(e)
		"asce":
			var t: Unita = await scegli_u("bers_danno", "Contro chi lanci l'ascia?", b.nemici(), {"n": 1})
			if t:
				var v: int = p.tira(Dati.D_ATT)
				await b.ev("tiro", {"eroe": e.i, "dadi": [{"t": "att", "v": v}], "titolo": "Ascia da lancio", "extra": true})
				await b.danno(t, v, {"da": u, "att": true})
		"pezzi": await _recupera_dado()
		"meccanica": e.dex += 3
		"incenso":
			var n := []
			for q in 2:
				var d := _getta("att", 0)
				b.tiro.append(d)
				n.append(d)
			await b.ev("tiro", {"eroe": e.i, "dadi": b.tiro, "titolo": e.nome, "turno": true, "solo": [b.tiro.size() - 2, b.tiro.size() - 1]})
			await _ossa_tirate(n)
			_attaccato()
		"riflessi":
			var idx := []
			for k in b.tiro.size():
				if not b.tiro[k].usato or (b.tiro[k].get("bp", false) and b.tiro[k].t != "ab"): idx.append(k)
			await _scegli_rilancio(idx, 1)
		"radice":
			e.bottini.append(bo)
			p.sca_bott.erase("radice")
			bo.usi = 1
			e.usati_batt["radice"] = true

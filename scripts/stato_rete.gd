class_name StatoRete
extends RefCounted
## Quello che il tavolo pubblica per i telefoni (stato leggibile e domanda in corso) e per chi gioca da casa (registro).

static func crea(g: Gioco) -> Dictionary:
	var p = g.p
	var d := {"v": 1, "cfg": g.cfg, "reg": p.registro, "remoti": g.remoti(), "S": _stato(p)}
	if not g.req.is_empty(): d["req"] = _domanda(p, g.req, g.voti)
	return d

static func lobby(cfg: Dictionary) -> Dictionary:
	var l := []
	for k in cfg.posti.size():
		if cfg.posti[k] == "rete": l.append(k)
	return {"v": 1, "lobby": true, "cfg": cfg, "remoti": l, "S": {"eroi": cfg.eroi.map(func(x): return {"id": x, "nome": Dati.GEARLOC[x].nome, "ruolo": Dati.GEARLOC[x].ruolo})}}

static func bott(b: Dictionary) -> Dictionary:
	var img := ""
	var x := Stile.carta_bott(b)
	if x: img = x.resource_path.get_file().get_basename()
	var nome: String = "Tesoro chiuso" if b.t and not b.ok else (Dati.TESORI[b.id][0] if b.t else Dati.BOTTINI[b.id][0])
	var s: Array = Dati.TESORI[b.id][3] if b.t else []
	var t: String = ("Serrature: Leva %d, Scatto %d, Forza %d. Aperte: %d su 3." % [s[0], s[1], s[2], b.lock]) if b.t and not b.ok else (Dati.TESORI[b.id][1] if b.t else Dati.BOTTINI[b.id][1])
	return {"img": img, "nome": nome, "testo": t, "chiuso": b.t and not b.ok, "usi": b.usi, "ossa": Dati.TESORI[b.id][2] if b.t else 0}

static func _domanda(p: Partita, r: Dictionary, voti: Dictionary) -> Dictionary:
	var o := []
	for k in r.opz.size():
		var x: Dictionary = r.opz[k]
		var y := {"t": x.testo}
		if x.get("sotto", "") != "": y["s"] = x.sotto
		if x.get("b") is Dictionary: y["b"] = bott(x.b)
		if x.has("pos"): y["pos"] = x.pos
		if x.has("u"): y["u"] = x.u
		if x.has("eroe") and x.eroe is int: y["eroe"] = x.eroe
		if x.has("nem"): y["nem"] = x.nem
		if x.has("a"): y["a"] = x.a
		if x.has("batt") and x.batt is bool: y["batt"] = x.batt
		if x.has("premi") and x.premi is String: y["premi"] = x.premi
		if r.chi >= 0:
			if x.get("t", "") in ["att", "dif"]: y["f"] = [x.t]
			elif x.has("n") and x.n is int and x.n >= 1 and x.n <= 16 and not x.has("a"): y["f"] = [p.eroi[r.chi].id, x.n, Plancia.mostra(p.eroi[r.chi], x.n)]
		if x.has("d") and x.d is int and p.batt and x.d < p.batt.tiro.size():
			var d: Dictionary = p.batt.tiro[x.d]
			y["f"] = [d.t + str(d.v)] if d.t != "ab" else [p.eroi[r.chi].id, d.n, d.f]
			y["d"] = x.d
		o.append(y)
	var v := {}
	for k in voti: v[str(k)] = voti[k]
	return {"n": r.n, "chi": r.chi, "k": r.chiave, "titolo": r.titolo, "testo": r.testo, "min": r.min, "max": r.max, "opz": o, "voti": v}

static func _stato(p: Partita) -> Dictionary:
	var t: Dictionary = Dati.TIRANNI[p.tiranno]
	var s := {"giorno": p.giorno, "giorni": p.giorni_max(), "prog": p.progressi, "serve": p.serve(), "tir": p.tiranno, "tirnome": t.nome, "fase": p.fase, "esito": p.esito, "eroi": [], "diario": p.diario.slice(-14).map(func(x): return x.t)}
	if p.incontro != "":
		var d: Dictionary = Incontri.D[p.incontro]
		s["inc"] = {"n": d.n, "s": d.s}
	for e in p.eroi:
		var pronti := []
		var fermi := []
		for n in range(1, 17):
			if e.ab[n].dove == "pronto": pronti.append(n)
			elif e.ab[n].dove == "esausto": fermi.append(n)
		var att := []
		for x in e.attivi + e.bloccati:
			if x.t == "dif" or x.get("n", 0) == 0: att.append(["dif%d" % clampi(x.v, 0, 2)])
			elif x.k == "furia": att.append(["tantrum", clampi(e.furia_n, 1, 3), clampi(e.furia, 0, 5)])
			elif x.k == "canto": att.append(["stanza", x.n, clampi(x.v - 1, 0, 4) if x.v > 0 else 5])
			else: att.append([p.eroi[x.di].id if x.get("di") is int else e.id, x.n, Plancia.faccia_di(p.eroi[x.di].id if x.get("di") is int else e.id, x.n, x.k, x.v)])
		s.eroi.append({"id": e.id, "nome": e.nome, "ruolo": e.d.ruolo, "hp": maxi(0, e.hp), "mx": e.max_hp(), "des": e.base("des") + e.st.des, "att": e.base("att") + e.st.att, "dif": e.base("dif") + e.st.dif, "piu": e.piu, "ko": e.ko and p.batt != null, "pronti": pronti, "fermi": fermi, "attivi": att, "ossa": e.ossa(), "bottini": e.bottini.map(func(b): return bott(b)), "posto": p.posto(e.i)})
		var fc := {}
		for n in pronti + fermi:
			if Plancia.mostra(e, n) != 5: fc[str(n)] = Plancia.mostra(e, n)
		if fc.size() > 0: s.eroi[-1]["facce"] = fc
		if e.id == "stanza": s.eroi[-1]["nota"] = "Ritmo: %d" % e.ritmo()
		if e.id == "dusterg": s.eroi[-1]["nota"] = "Nightshade: %d PF su %d, Attacco %d" % [maxi(0, e.lupa.hp if e.lupa != null and e.lupa.vivo else e.lupa_hp), e.lupa_max(), e.lupa_att()]
	if p.batt and p.batt.unita.size() > 0:
		var l := []
		for u in p.batt.unita:
			if not u.vivo or u.pos < 0: continue
			if u.coperto:
				l.append({"id": u.id, "l": u.lato, "nome": "Nemico nella nebbia", "chip": "p1", "pos": u.pos, "hp": "?", "eff": [], "dif": 0})
				continue
			l.append({"id": u.id, "l": u.lato, "nome": u.nome, "chip": (u.e.id if u.e else (u.b.id if u.b.has("id") else (u.chip if u.chip != "" and Stile.tex("chip/%s.webp" % u.chip) != null else "figura"))), "pos": u.pos, "hp": maxi(0, u.e.hp if u.e else u.hp), "eff": u.eff.keys().map(func(k): return Dati.EFFETTI.get(k, k)), "dif": u.e.difesa() if u.e else u.difesa_tot()})
		s["batt"] = {"round": p.batt.round_n, "fila": p.batt.fila.size(), "u": l, "terr": p.batt.terreno, "rel": p.batt.relitti.keys(), "bot": p.batt.dadi_bott, "bom": p.batt.bombe.map(func(z): return z.pos), "ora": p.batt.attuale.id if p.batt.attuale else -1}
	return s

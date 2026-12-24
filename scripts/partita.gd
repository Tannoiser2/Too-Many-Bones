class_name Partita
extends RefCounted
## Motore dell'Avventura: giorni, Incontri, ricompense, addestramento, recupero, scassi, freccette.
## Ogni scelta passa da chiedi(): il registro delle scelte più il seme ricostruiscono tutta la partita
## (salvataggi, partita online e replay finale usano lo stesso registro).

var seme := 0
var rng := RandomNumberGenerator.new()
var registro: Array = []
var letti := 0                       # scelte già rilette dal registro
var cfg := {}
var eroi: Array = []
var tiranno := ""
var giorno := 1
var progressi := 0
var mazzo: Array = []                # Incontri da affrontare (in cima: indice 0)
var riserva_inc: Array = []          # Incontri generici non usati
var pile := {1: [], 5: [], 20: []}   # {"id", "su" scoperto}
var sconfitti: Array = []            # id dei nemici sconfitti (in ordine)
var fuori: Array = []                # nemici non in gioco
var maz_bott: Array = []
var sca_bott: Array = []
var maz_tes: Array = []
var sca_tes: Array = []
var tappa := 0                       # Campagna: quanti Tiranni già battuti
var battuti: Array = []
var carte_camp: Array = []
var persist := {}                    # effetti permanenti dell'Avventura
var diario: Array = []
var fase := "inizio"
var incontro := ""
var esito := ""                      # "vinta" / "persa"
var batt: Battaglia = null
var ui = null                        # interfaccia: evento(tipo, dati) e domanda(richiesta)
var ia: IA = null
var ultimi_tipi: Array = []
var usato_oggi := {}
var fermata := false
var replay := false                   # si riguarda la partita finita: gli eventi si vedono, le risposte vengono dal registro
var ospite := false                  # partita di un altro: ogni risposta arriva da chi ospita
var rilettura := false               # sto rileggendo il registro: niente animazioni
var completati: Array = []
var stat := {"battaglie": 0, "vinte": 0, "inc": [], "tir": 0}

signal finita

func prepara(c: Dictionary, reg: Array = []) -> void:
	cfg = c
	seme = int(c.seme)
	rng.seed = seme
	registro = reg.duplicate(true)
	letti = 0
	tiranno = c.tiranno
	ia = IA.new()
	ia.p = self
	for k in c.eroi.size():
		eroi.append(Eroe.new(c.eroi[k], k))
	var t: Dictionary = Dati.TIRANNI[tiranno]
	if mondo() != "base":
		pile["krelln"] = []
		pile["mech"] = []
	for n in Dati.NEMICI:
		if not in_scatola("u" if n.size() > 15 else ""): continue
		for q in n[13]:
			if n[8] in ["krelln", "mech"]:
				pile[n[8]].append({"id": n[0], "su": false})
				continue
			if n[8] in t.tipi: pile[n[2]].append({"id": n[0], "su": false})
			else: fuori.append(n[0])
	for q in pile: mescola(pile[q])
	for b in Dati.BOTTINI:
		if b == "scoperta" and mondo() == "undertow":
			for q in 4: maz_bott.append(b)
			continue
		if not in_scatola("u" if b in Dati.BOTT_U else ""): continue
		for q in Dati.BOTTINI[b][4]: maz_bott.append(b)
	mescola(maz_bott)
	maz_tes = [] if mondo() == "undertow" else Dati.ORDINE_TESORI.duplicate()
	if mondo() != "base": maz_tes += Dati.TESORI_U
	mescola(maz_tes)
	# mazzo Incontri: giorni - 3 generici, più quelli del Tiranno, con i tre Speciali in cima
	var gen: Array = Incontri.elenco("s" if eroi.size() == 1 else "g", mondo())
	mescola(gen)
	var di_u: bool = t.get("set", "") == "u"
	var quanti: int = t.giorni - (2 if di_u else 3)
	for k in quanti:
		if gen.size() > 0: mazzo.append(gen.pop_front())
	riserva_inc = gen
	for k in t.inc: mazzo.append(k)
	mescola(mazzo)
	if di_u: mazzo = ["usp%d" % rng.randi_range(1, 4), "usp%d" % rng.randi_range(5, 8)] + mazzo
	else: mazzo = ["sp1", "sp2", "sp3"] + mazzo

func campagna() -> bool: return cfg.get("campagna", false)
func serve() -> int: return Dati.CAMPAGNA_PROG[mini(2, tappa)] if campagna() else Dati.TIRANNI[tiranno].prog
func giorni_max() -> int: return Dati.CAMPAGNA_GIORNI if campagna() else Dati.TIRANNI[tiranno].giorni

## Campagna: epilogo, carta Campagna, Recupero e nuovo Tiranno. false se era l'ultimo.
func _prossima_tappa() -> bool:
	battuti.append(tiranno)
	await ev("campagna", {"titolo": "Epilogo", "testo": Dati.EPILOGHI[tiranno], "tir": tiranno})
	if tappa >= 2: return false
	tappa += 1
	progressi = 1
	for e in eroi: e.hp = maxi(1, e.hp)
	if carte_camp.is_empty():
		carte_camp = range(Dati.CARTE_CAMPAGNA.size())
		mescola(carte_camp)
	var c: Array = Dati.CARTE_CAMPAGNA[carte_camp.pop_front()]
	dico("Campagna, «%s»: 1 Progresso." % c[0])
	await ev("campagna", {"titolo": c[0], "testo": c[1], "tir": ""})
	if c[5] != "": persist[c[5]] = true
	if c[4]:
		var nb := nuovo_bott(Dati.DADO_TIRANNO[tiranno])
		var e: Eroe = await scegli_eroe("assegna", "A chi va: %s?" % nome_bott(nb), eroi, {"testo": testo_bott(nb), "b": nb})
		if e: await dai_bottino(e, nb)
	match c[2]:
		"": pass
		"tesoro":
			var t := pesca_tesoro()
			if t != "":
				var nt := nuovo_bott(t, true)
				nt.ok = true
				nt.lock = 3
				var e2: Eroe = await scegli_eroe("assegna", "A chi va: %s?" % nome_bott(nt), eroi, {"testo": testo_bott(nt), "b": nt})
				if e2: await dai_bottino(e2, nt)
		"scarti":
			for e3 in eroi:
				if sca_bott.is_empty(): break
				var o := []
				var visti := []
				for b in sca_bott:
					if b in visti: continue
					visti.append(b)
					var x := nuovo_bott(b)
					o.append({"testo": nome_bott(x), "b": x, "sotto": testo_bott(x)})
				o = o.slice(-8)
				var k: int = await scegli(e3.i, "bottino", "%s: quale bottino scartato vuoi? Si potrà usare due volte." % e3.nome, o)
				if k >= 0:
					sca_bott.erase(o[k].b.id)
					o[k].b["ricarica"] = true
					await dai_bottino(e3, o[k].b)
		_:
			var ni := nuovo_bott(c[2])
			var e4: Eroe = await scegli_eroe("assegna", "A chi va: %s?" % nome_bott(ni), eroi, {"testo": testo_bott(ni), "b": ni})
			if e4: await dai_bottino(e4, ni)
	fase = "addestramento"
	await addestra_tutti(c[3], false)
	await recupero(false, false)
	# il nuovo Tiranno: tipi di nemici, mazzo Incontri
	tiranno = "nobulous" if tappa == 2 else ["goblin_queen", "volkesh", "kollossum"][rng.randi_range(0, 2)]
	var tt: Dictionary = Dati.TIRANNI[tiranno]
	for q in pile: pile[q] = []
	fuori = []
	sconfitti = []
	for n in Dati.NEMICI:
		if not in_scatola("u" if n.size() > 15 else ""): continue
		for q in n[13]:
			if n[8] in ["krelln", "mech"]: pile[n[8]].append({"id": n[0], "su": false})
			elif n[8] in tt.tipi: pile[n[2]].append({"id": n[0], "su": false})
			else: fuori.append(n[0])
	for q in pile: mescola(pile[q])
	var gen := riserva_inc.duplicate()
	mescola(gen)
	var nuovo := mazzo.filter(func(k): return k.begins_with("usp"))
	for k in serve():
		if gen.size() > 0: nuovo.append(gen.pop_front())
	riserva_inc = gen
	for k in tt.inc: nuovo.append(k)
	mescola(nuovo)
	mazzo = nuovo
	dico("Il prossimo Tiranno è %s: servono %d Progressi." % [tt.nome, serve()])
	await ev("tiranno", {})
	return true

func mondo() -> String: return cfg.get("mondo", "base")
## un nemico, un bottino o un Incontro fa parte della scatola in gioco?
func in_scatola(di: String) -> bool: return mondo() == "misto" or (di == "u") == (mondo() == "undertow")

func pesca3(tipo: String) -> String:
	var pl: Array = pile[tipo]
	if pl.is_empty():
		for k in range(sconfitti.size() - 1, -1, -1):
			if Dati.nemico(sconfitti[k]).tipo == tipo:
				pl.append({"id": sconfitti[k], "su": false})
				sconfitti.remove_at(k)
		mescola(pl)
	return pl.pop_front().id if pl.size() > 0 else ""

func mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var x = a[i]
		a[i] = a[j]
		a[j] = x

func d6() -> int: return rng.randi_range(1, 6)
func tira(facce: Array): return facce[rng.randi_range(0, facce.size() - 1)]
func np() -> int: return eroi.size()
func grande() -> bool: return eroi.size() >= 3
func capo() -> int:
	# decide per il Gruppo il primo posto umano
	for k in eroi.size():
		if posto(k) != "ia": return k
	return 0
func posto(i: int) -> String: return str(cfg.posti[i]) if i >= 0 and i < cfg.posti.size() else "ia"

## «1 Danni» diventa «1 Danno»
static func singolare(t: String) -> String:
	return (" " + t).replace(" 1 Danni Puri", " 1 Danno Puro").replace(" 1 Danni", " 1 Danno").replace(" 1 Progressi", " 1 Progresso").replace(" 1 Bottini", " 1 Bottino").replace(" 1 volte", " 1 volta").replace(" 1 turni", " 1 turno").replace(" 1 punti", " 1 punto").replace(" 1 Punti ", " 1 Punto ").substr(1)

func dico(t: String, chi := "") -> void:
	t = singolare(t)
	diario.append({"t": t, "g": giorno, "c": chi})

func ev(tipo: String, dati := {}) -> void:
	if ui != null and not rilettura and not fermata:
		await ui.evento(tipo, dati)

# ------------------------------------------------------------------ scelte
## Chiede una scelta: chi = indice del Gearloc, -1 = tutto il Gruppo (votazione). Restituisce gli indici scelti.
func chiedi(chi: int, chiave: String, titolo: String, opz: Array, x := {}) -> Array:
	for o_ in opz:
		o_["testo"] = singolare(o_.testo)
		if o_.has("sotto"): o_["sotto"] = singolare(o_.sotto)
	if opz.is_empty() or fermata: return []
	var mn: int = x.get("min", 1)
	var mx: int = x.get("max", 1)
	if opz.size() == 1 and mn == 1 and not x.get("mostra", false): return [0]
	var ris := []
	if letti < registro.size():
		ris = registro[letti].duplicate()
	else:
		if rilettura:
			rilettura = false
			if ui: await ui.evento("ripresa", {})
		var r := {"chi": chi, "chiave": chiave, "titolo": titolo, "opz": opz, "min": mn, "max": mx, "testo": x.get("testo", ""), "x": x, "n": letti}
		var solo_ia := posto(chi) == "ia" if chi >= 0 else _tutti_ia()
		if x.get("minore", false) and cfg.get("auto_minori", true): solo_ia = true
		if ospite: ris = await ui.domanda(r)
		elif solo_ia or ui == null:
			ris = ia.decidi(r)
			r["ris"] = ris
			if ui: await ui.evento("scelta_ia", r)
		else:
			ris = await ui.domanda(r)
			if fermata: return []
		if fermata: return []
		registro.append(ris.duplicate())
	letti += 1
	# difesa contro risposte fuori misura
	var buoni := []
	for k in ris:
		if int(k) >= 0 and int(k) < opz.size() and not int(k) in buoni: buoni.append(int(k))
	while buoni.size() > mx: buoni.pop_back()
	if buoni.size() < mn:
		for k in opz.size():
			if buoni.size() >= mn: break
			if not k in buoni: buoni.append(k)
	return buoni

func scegli(chi: int, chiave: String, titolo: String, opz: Array, x := {}) -> int:
	var r: Array = await chiedi(chi, chiave, titolo, opz, x)
	return r[0] if r.size() > 0 else -1

func si(chi: int, chiave: String, titolo: String, x := {}) -> bool:
	return await scegli(chi, chiave, titolo, [{"testo": x.get("si", "Sì")}, {"testo": x.get("no", "No")}], x) == 0

func _tutti_ia() -> bool:
	for k in eroi.size():
		if posto(k) != "ia": return false
	return true

func scegli_eroe(chiave: String, titolo: String, quali: Array, x := {}) -> Eroe:
	var o := []
	for e in quali: o.append({"testo": e.nome, "eroe": e.i, "sotto": "%d/%d PF" % [e.hp, e.max_hp()]})
	var k: int = await scegli(x.get("chi", capo()), chiave, titolo, o, x)
	return quali[k] if k >= 0 else null

# ------------------------------------------------------------------ Avventura
func gioca() -> void:
	if registro.size() > 0 and not replay: rilettura = true
	dico(("Comincia la Campagna: il primo Tiranno è %s." if campagna() else "Comincia l'Avventura contro %s.") % Dati.TIRANNI[tiranno].nome)
	var livello: int = cfg.get("livello", 0)
	fase = "preparazione"
	if livello < 2:
		for e in eroi:
			e.st.hp += 2 - livello
			e.hp = e.max_hp()
		await addestra_tutti(1, false)
	while esito == "" and not fermata:
		await _giornata()
	if not fermata:
		fase = "fine"
		await ev("fine", {"esito": esito})
	finita.emit()

func _giornata() -> void:
	usato_oggi = {}
	if persist.get("sentinella", false):
		for q in pile:
			for z in pile[q]: z.su = true
	fase = "giorno"
	if giorno > 1:
		for e in eroi:
			for b in e.bottini.duplicate():
				if b.id == "stufato":
					b.hp -= 1
					if b.hp <= 0: butta(e, b)
	await ev("giorno", {})
	dico("Giorno %d. Progressi %d su %d." % [giorno, progressi, serve()])
	var rec := true
	# affrontare il Tiranno?
	if progressi >= serve():
		var ultimo: bool = giorno >= giorni_max()
		var k := 0
		if not ultimo:
			k = await scegli(-1, "tiranno", "Avete abbastanza Progressi: affrontate %s?" % Dati.TIRANNI[tiranno].nome, [{"testo": "Sì, è il momento!"}, {"testo": "No, un altro Incontro per rinforzarci"}], {"testo": "Restano %d giorni." % (giorni_max() - giorno)})
		if k == 0:
			fase = "tiranno"
			stat.tir += 1
			await ev("tiranno", {})
			var inc := Incontri.new()
			inc.p = self
			if await inc.battaglia_tiranno():
				if campagna() and not fermata:
					dico("%s è sconfitt%s!" % [Dati.TIRANNI[tiranno].nome, Dati.fine_o(tiranno)])
					if await _prossima_tappa():
						await _nuovo_giorno()
						return
					esito = "vinta"
					dico("La Campagna è vinta: Nobulous è caduto e la strada per la Frattura è aperta.")
					return
				esito = "vinta"
				dico("%s è sconfitt%s! Il Gruppo ha vinto." % [Dati.TIRANNI[tiranno].nome, Dati.fine_o(tiranno)])
				return
			await recupero(false, false)
			await _nuovo_giorno()
			return
	await _oggetti_mattina()
	var r := Incontri.new()
	r.p = self
	fase = "incontro"
	rec = await r.affronta()
	if fermata: return
	if rec: await recupero(r.tutte_opzioni, r.meta_cura)
	if r.perdi_giorno: giorno += 1
	await _nuovo_giorno()

func _nuovo_giorno() -> void:
	if fermata: return
	giorno += 1
	if giorno > giorni_max():
		giorno = giorni_max()
		esito = "persa"
		dico("I giorni sono finiti: %s è ancora in piedi." % Dati.TIRANNI[tiranno].nome)

func _oggetti_mattina() -> void:
	for e in eroi:
		var c: Dictionary = e.ha_bott("coltello")
		if not c.is_empty() and ultimi_tipi.size() > 0:
			var o := [{"testo": "Non usarlo"}]
			for t in ultimi_tipi: o.append({"testo": "Sorprendi: " + Dati.TIPI.get(t, t), "tipo": t})
			var k: int = await scegli(e.i, "coltello", "%s: usi il Coltello da scuoio?" % e.nome, o)
			if k > 0:
				persist["scuoio"] = o[k].tipo
				usa_bottino(e, c)
	for e in eroi:
		var m: Dictionary = e.ha_bott("mappa")
		if not m.is_empty() and mazzo.size() >= 2 and giorno > 3:
			if await si(e.i, "mappa", "%s: usi la Mappa sbrindellata per scegliere tra due Incontri?" % e.nome):
				usa_bottino(e, m)
				var a: String = mazzo.pop_front()
				var b: String = mazzo.pop_front()
				var k2: int = await scegli(-1, "mappa_scelta", "Quale Incontro affrontate?", [{"testo": Incontri.titolo(a), "inc": a}, {"testo": Incontri.titolo(b), "inc": b}])
				mazzo.push_front(a if k2 == 0 else b)
				mazzo.append(b if k2 == 0 else a)

func prossimo_incontro() -> String:
	if mazzo.is_empty():
		mescola(riserva_inc)
		mazzo.append(riserva_inc.pop_front() if riserva_inc.size() > 0 else Incontri.elenco("s" if np() == 1 else "g", mondo())[rng.randi_range(0, 11)])
	return mazzo.pop_front()

func rimescola_incontro(k: String) -> void:
	if not k in mazzo: mazzo.append(k)
	mescola(mazzo)

func aggiungi_speciale(k: String) -> void:
	if k in mazzo or k in completati or persist.get("no_" + k, false): return
	mazzo.append(k)
	mescola(mazzo)
	dico("«%s» è ora nel mazzo Incontri." % Incontri.titolo(k))

# ------------------------------------------------------------------ PF
func cura(e: Eroe, n: int) -> int:
	if e.birra_turni > 0: return 0
	var p0: int = e.hp
	e.hp = clampi(e.hp + n, 0, e.max_hp())
	if e.u: e.u.hp = e.hp
	var g: int = e.hp - p0
	e.statistiche.cure += g
	return g

func perdi_hp(e: Eroe, n: int) -> void:
	# perdite fuori battaglia: si può arrivare a 0 (KO)
	e.hp = maxi(0, e.hp - n)
	dico("%s perde %d PF (%d/%d)." % [e.nome, n, e.hp, e.max_hp()])

# ------------------------------------------------------------------ bottini
func nuovo_bott(idb: String, tes := false) -> Dictionary:
	if tes: return {"id": idb, "t": true, "usi": 0, "lock": 0, "ok": false, "hp": 0}
	return {"id": idb, "t": false, "usi": Dati.BOTTINI[idb][2], "lock": 0, "ok": true, "hp": 7 if idb == "stufato" else 0}

func pesca_bottino() -> String:
	if maz_bott.is_empty():
		maz_bott = sca_bott
		sca_bott = []
		mescola(maz_bott)
	return maz_bott.pop_front() if maz_bott.size() > 0 else ""

func pesca_tesoro() -> String:
	if maz_tes.is_empty():
		maz_tes = sca_tes
		sca_tes = []
		mescola(maz_tes)
	return maz_tes.pop_front() if maz_tes.size() > 0 else ""

func nome_bott(b: Dictionary) -> String:
	if b.t: return Dati.TESORI[b.id][0] if b.ok else "Tesoro chiuso"
	return Dati.BOTTINI[b.id][0]

func testo_bott(b: Dictionary) -> String:
	if not b.t: return Dati.BOTTINI[b.id][1]
	if b.ok: return Dati.TESORI[b.id][1]
	var s: Array = Dati.TESORI[b.id][3]
	return "Serrature: Leva %d, Scatto %d, Forza %d. Aperte: %d su 3." % [s[0], s[1], s[2], b.lock]

func butta(e: Eroe, b: Dictionary) -> void:
	e.bottini.erase(b)
	if b.id in Dati.BOTT_X: return
	if b.get("presto", false): return
	if b.t: sca_tes.append(b.id)
	else: sca_bott.append(b.id)

func usa_bottino(e: Eroe, b: Dictionary) -> void:
	dico("%s usa %s." % [e.nome, nome_bott(b)], e.id)
	if b.usi > 0:
		b.usi -= 1
		if b.usi <= 0 and b.get("ricarica", false):
			b.erase("ricarica")
			b.usi = Dati.BOTTINI[b.id][2]
			dico("Il lavoro di Junkette: %s è come nuovo." % nome_bott(b), e.id)
		elif b.usi <= 0: butta(e, b)

func dai_bottino(e: Eroe, b: Dictionary) -> void:
	e.bottini.append(b)
	dico("%s ottiene %s." % [e.nome, nome_bott(b)], e.id)
	await ev("bottino", {"eroe": e.i, "b": b})
	while e.peso() > 4 + e.bottini.filter(func(z): return z.get("presto", false)).size() and not fermata:
		var o := []
		for x in e.bottini: o.append({"testo": nome_bott(x), "b": x, "sotto": testo_bott(x)})
		var k: int = await scegli(e.i, "scarta_bottino", "%s porta troppi bottini (massimo 4): quale scarta?" % e.nome, o)
		if k < 0: break
		butta(e, o[k].b)

func bottino_a_testa(quanti := 1) -> void:
	for e in eroi:
		for q in quanti:
			var b := pesca_bottino()
			if b != "": await dai_bottino(e, nuovo_bott(b))

func tesoro_a_testa() -> void:
	for e in eroi:
		var b := pesca_tesoro()
		if b != "": await dai_bottino(e, nuovo_bott(b, true))

func bottini_gruppo(quanti: int, tes := false) -> void:
	for q in quanti:
		var b := pesca_tesoro() if tes else pesca_bottino()
		if b == "": continue
		var nb := nuovo_bott(b, tes)
		var e: Eroe = await scegli_eroe("assegna", "A chi va: %s?" % nome_bott(nb), eroi, {"testo": testo_bott(nb), "b": nb})
		if e: await dai_bottino(e, nb)

func scoperta(e: Eroe) -> bool:
	var l: Array = e.consumabili_fuori()
	if l.is_empty(): return false
	var o := []
	for n in l: o.append({"testo": e.d.ab[n][0], "n": n, "sotto": Dati.testo_faccia(e.id, n, 3)})
	var k: int = await scegli(e.i, "consumabile", "%s: quale Consumabile prendi?" % e.nome, o)
	if k < 0: return false
	prendi_cons(e, l[k])
	return true

func prendi_cons(e: Eroe, n: int) -> void:
	dico("%s prende %s." % [e.nome, e.d.ab[n][0]], e.id)
	if e.id == "tantrum" and n == 8:
		e.asce = 3
		return
	if e.id == "patches" and n == 12:
		# le Celle si tirano subito e vanno in uno spazio Bloccato
		var v: int = Dati.faccia("patches", 12, rng.randi_range(0, 5))[1]
		if e.liberi_bloccati() > 0:
			e.ab[12].dove = "bloccato"
			e.bloccati.append({"t": "ab", "k": "celle", "v": v, "di": e.i, "n": 12})
			dico("Celle energetiche: %d." % v)
		return
	if e.id == "dusterg" and n in [4, 8]:
		# Radici amare e Lama intinta si tirano subito e vanno in uno spazio Bloccato
		var f := Dati.faccia("dusterg", n, rng.randi_range(0, 5))
		if e.liberi_bloccati() > 0:
			e.ab[n].dove = "bloccato"
			e.bloccati.append({"t": "ab", "k": f[0], "v": f[1], "di": e.i, "n": n})
			dico("%s: %d." % [e.d.ab[n][0], f[1]])
		return
	e.ab[n].dove = "pronto"

# bottini usabili fuori dalla battaglia
func opz_bottini_fuori(e: Eroe) -> Array:
	var o := []
	for b in e.bottini:
		if b.t:
			if b.ok and b.id == "cannocchiale" and not usato_oggi.has("cannocchiale"): o.append({"a": "bott", "b": b})
			if b.ok and b.id == "calamaro" and not usato_oggi.has("calamaro") and mazzo.size() > 1: o.append({"a": "bott", "b": b})
			if b.ok and b.id == "elettrosintesi" and eroi.any(func(z): return z.bottini.any(func(y): return y.t and not y.ok)): o.append({"a": "bott", "b": b})
			continue
		match b.id:
			"scoperta":
				if e.consumabili_fuori().size() > 0: o.append({"a": "bott", "b": b})
			"bacche", "acqua":
				if e.hp < e.max_hp(): o.append({"a": "bott", "b": b})
			"semi", "stufato":
				for x in eroi:
					if x.hp < x.max_hp():
						o.append({"a": "bott", "b": b})
						break
			"gemma", "mappatesoro": o.append({"a": "bott", "b": b})
			"visore", "sensore", "canna", "diario": o.append({"a": "bott", "b": b})
			"unguento":
				if b.get("pf", 0) > 0 and e.hp < e.max_hp(): o.append({"a": "bott", "b": b})
			"kelp":
				if e.hp < e.max_hp(): o.append({"a": "bott", "b": b})
			"mirtilli", "pesce", "desquamatore":
				for x in eroi:
					if x.hp < x.max_hp():
						if b.id != "desquamatore": o.append({"a": "bott", "b": b})
						break
			"birratroll":
				if e.st.hp < 6: o.append({"a": "bott", "b": b})
	for x in o:
		x["testo"] = "Usa: " + nome_bott(x.b)
		x["sotto"] = testo_bott(x.b)
	return o

func usa_fuori(e: Eroe, b: Dictionary) -> void:
	match b.id:
		"scoperta":
			usa_bottino(e, b)
			await scoperta(e)
		"bacche":
			usa_bottino(e, b)
			cura(e, 5)
		"acqua":
			usa_bottino(e, b)
			cura(e, 2)
		"semi":
			var x: Eroe = await scegli_eroe("cura_chi", "Chi curi con i Semi di zelfey?", eroi, {"chi": e.i})
			usa_bottino(e, b)
			if x: cura(x, 2)
		"stufato":
			var fer := []
			for x in eroi:
				if x.hp < x.max_hp(): fer.append(x)
			var y: Eroe = await scegli_eroe("cura_chi", "Chi mangia lo stufato? Restano %d PF." % b.hp, fer, {"chi": e.i})
			if y:
				var g := cura(y, mini(b.hp, y.max_hp() - y.hp))
				b.hp -= g
				dico("%s mangia lo stufato: +%d PF." % [y.nome, g])
				if b.hp <= 0: butta(e, b)
		"gemma":
			usa_bottino(e, b)
			var t := pesca_tesoro()
			if t != "": await dai_bottino(e, nuovo_bott(t, true))
		"mappatesoro":
			usa_bottino(e, b)
			aggiungi_speciale("sp5")
		"birratroll":
			usa_bottino(e, b)
			e.st.hp += 1
			e.meno_hp_poi += 3
		"calamaro":
			usato_oggi["calamaro"] = true
			await _guarda_due(e)
		"sensore":
			usa_bottino(e, b)
			await _guarda_due(e)
		"elettrosintesi":
			dico("L'esplosivo elettrosintetico fa saltare tutte le serrature!")
			butta(e, b)
			for z in eroi:
				for y in z.bottini:
					if y.t and not y.ok:
						y.ok = true
						y.lock = 3
						await ev("tesoro", {"eroe": z.i, "b": y})
		"visore":
			usa_bottino(e, b)
			aggiungi_speciale("usp9" if mondo() == "undertow" else "sp5")
		"diario":
			usa_bottino(e, b)
			mazzo.erase("usp10")
			mazzo.push_front("usp10")
			persist["cura_lab"] = true
		"canna":
			usa_bottino(e, b)
			var vc := d6()
			await ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": vc}], "titolo": "Canna da pesca"})
			var zc: Eroe = await scegli_eroe("cura_chi", "Chi mangia il pesce? %d PF bonus per la prossima battaglia." % vc, eroi, {"chi": e.i, "bonus": true})
			if zc: persist["buff_%d" % zc.i] = persist.get("buff_%d" % zc.i, 0) + vc
		"unguento":
			var gu := cura(e, b.pf)
			dico("Unguento di seta di ragno: %s +%d PF." % [e.nome, gu])
			usa_bottino(e, b)
		"kelp":
			usa_bottino(e, b)
			cura(e, 99 if e.hp <= 1 else 2)
		"mirtilli", "pesce":
			var zm: Eroe = await scegli_eroe("cura_chi", "Chi curi con %s?" % nome_bott(b), eroi, {"chi": e.i, "n": 4})
			usa_bottino(e, b)
			if zm: cura(zm, 3 if b.id == "mirtilli" and zm == e else 4)
		"cannocchiale":
			usato_oggi["cannocchiale"] = true
			await esplora(e, 20)

func _guarda_due(e: Eroe) -> void:
	if mazzo.size() < 2: return
	var a: String = mazzo.pop_front()
	var b: String = mazzo.pop_front()
	var k: int = await scegli(e.i, "mappa_scelta", "Quale Incontro mettete in cima?", [{"testo": Incontri.titolo(a), "inc": a}, {"testo": Incontri.titolo(b), "inc": b}])
	mazzo.push_front(b if k == 0 else a)
	mazzo.push_front(a if k == 0 else b)

# ------------------------------------------------------------------ addestramento
func addestra_tutti(n: int, sicuro: bool) -> void:
	fase = "addestramento"
	for q in n:
		for e in eroi:
			await addestra(e, sicuro)

func addestra(e: Eroe, sicuro := false) -> void:
	var esclusi := []
	while not fermata:
		var o := opz_addestra(e, esclusi)
		if o.is_empty(): return
		var k: int = await scegli(e.i, "addestra", "%s: come spendi il punto Addestramento?" % e.nome, o, {"sicuro": sicuro})
		if k < 0: return
		var x: Dictionary = o[k]
		if x.has("guida"):
			usa_bottino(e, x.guida)
			if x.has("s"):
				e.st[x.s] += 1
				dico("%s: %s sale a %d." % [e.nome, "Attacco" if x.s == "att" else "Difesa", e.base(x.s) + e.st[x.s]], e.id)
				await ev("addestra", {"eroe": e.i, "s": x.s})
				return
		if x.has("liv"):
			e.ab[x.n].dove = "pronto"
			e.ab[x.n].v = x.liv
			if x.n == 16: e.lupa_hp += 1
			dico("%s: %s sale al livello %d." % [e.nome, e.d.ab[x.n][0], x.liv], e.id)
			await ev("addestra", {"eroe": e.i, "n": x.n})
			return
		if x.has("n"):
			e.ab[x.n].dove = "pronto"
			dico("%s impara %s." % [e.nome, e.d.ab[x.n][0]], e.id)
			if e.id == "tantrum": pass
			await ev("addestra", {"eroe": e.i, "n": x.n})
			return
		if x.s in ["hp", "des"]:
			e.st[x.s] += 1
			if x.s == "hp": cura(e, 1)
			dico("%s: %s sale a %d." % [e.nome, "Salute" if x.s == "hp" else "Destrezza", e.base(x.s) + e.st[x.s]], e.id)
			await ev("addestra", {"eroe": e.i, "s": x.s})
			return
		if await prova_stat(e, x.s, sicuro): return
		esclusi.append(x.s)

func opz_addestra(e: Eroe, esclusi: Array) -> Array:
	var o := []
	if e.st.hp < 6: o.append({"testo": "Salute", "s": "hp", "sotto": "%d, diventa %d. Sempre riuscito, e curi 1 PF." % [e.base("hp") + e.st.hp, e.base("hp") + e.st.hp + 1]})
	if e.st.des < 6: o.append({"testo": "Destrezza", "s": "des", "sotto": "%d, diventa %d. Sempre riuscito." % [e.base("des") + e.st.des, e.base("des") + e.st.des + 1]})
	for s in ["att", "dif"]:
		if e.st[s] < 6 and not s in esclusi:
			var n: int = e.base(s) + e.st[s]
			o.append({"testo": "Attacco" if s == "att" else "Difesa", "s": s, "sotto": "%d, diventa %d. Riesce al %d%%: tiri i tuoi dadi, senza Ossa." % [n, n + 1, roundi(100 * prob_addestra(e, s))]})
	for n in e.addestrabili():
		if e.d.ab[n][3] == "sale":
			o += opz_lupa(e, n)
			continue
		o.append({"testo": e.d.ab[n][0], "n": n, "sotto": riassunto_ab(e, n)})
	var gt: Dictionary = e.ha_bott("manualetattico")
	if not gt.is_empty():
		var libere := e.addestrabili()
		for n in range(1, 17):
			if e.ab[n].dove == "fuori" and e.d.ab[n][3] == "" and not n in libere: o.append({"testo": e.d.ab[n][0] + " (con la Guida)", "n": n, "guida": gt, "sotto": riassunto_ab(e, n), "piccolo": true})
		for s in ["att", "dif"]:
			if e.st[s] < 6: o.append({"testo": ("Attacco" if s == "att" else "Difesa") + " (con la Guida)", "s": s, "guida": gt, "sotto": "Sempre riuscito. Consuma la Guida.", "piccolo": true})
	return o

func opz_lupa(e: Eroe, n: int) -> Array:
	var v: int = e.ab[n].v if e.ab[n].dove != "fuori" else 0
	var o := []
	if n == 16: o.append({"testo": "Lupa alfa", "n": n, "liv": v + 1, "sotto": "Nightshade: Salute %d." % (3 + v)})
	elif v == 0:
		o.append({"testo": "Istinto omicida: lupa feroce", "n": n, "liv": 1, "sotto": Dati.ISTINTO[1] + " Al terzo passo si cura colpendo."})
		o.append({"testo": "Istinto omicida: lupa grigia", "n": n, "liv": 5, "sotto": Dati.ISTINTO[5]})
	elif not v in [4, 6]: o.append({"testo": "Istinto omicida %d" % (v + 1), "n": n, "liv": v + 1, "sotto": Dati.ISTINTO[v + 1]})
	return o

static func riassunto_ab(e: Eroe, n: int) -> String:
	var viste := []
	var r := []
	for i in range(5, -1, -1):
		var f := Dati.faccia(e.id, n, i)
		if f[0] in viste or f[0].begins_with("osso"): continue
		viste.append(f[0])
		r.append(Dati.testo_faccia(e.id, n, i))
	return " ".join(r)

func ignora_ossa(e: Eroe) -> int:
	var t := 0
	if not e.ha_bott("bastone").is_empty(): t += 1
	if not e.ha_bott("piploc").is_empty(): t += 1
	return t

func prob_addestra(e: Eroe, s: String) -> float:
	var n: int = e.base(s) + e.st[s]
	var pk := 1.0 / 6 if s == "att" else 1.0 / 9
	var ign := ignora_ossa(e) + (e.blocc("addif") if s == "dif" else 0)
	var tot := 0.0
	for k in range(0, mini(ign, n) + 1):
		var c := 1.0
		for j in k: c = c * (n - j) / (j + 1)
		tot += c * pow(pk, k) * pow(1 - pk, n - k)
	return tot

func prova_stat(e: Eroe, s: String, sicuro := false) -> bool:
	var tentativi := 0
	while not fermata:
		tentativi += 1
		var n: int = e.base(s) + e.st[s]
		var dadi := []
		var oss := 0
		for k in n:
			var v: int = tira(Dati.D_ATT if s == "att" else Dati.D_DIF)
			if v == 0 and s == "dif": v = tira(Dati.D_DIF)
			dadi.append({"t": s, "v": v})
			if v == 0: oss += 1
		await ev("tiro", {"eroe": e.i, "dadi": dadi, "titolo": "Addestramento"})
		var ign := ignora_ossa(e) + (e.blocc("addif") if s == "dif" else 0)
		var ok := sicuro or oss <= ign
		if not ok:
			var mi: Dictionary = e.ha_bott("minotauro")
			if not mi.is_empty() and oss <= ign + 1:
				if await si(e.i, "aiuto_add", "Un Ossa di troppo: bevi il Minotauro Rosso per ignorarlo?"):
					usa_bottino(e, mi)
					ok = true
		if ok:
			e.st[s] += 1
			dico("%s: %s sale a %d." % [e.nome, "Attacco" if s == "att" else "Difesa", n + 1], e.id)
			await ev("addestra", {"eroe": e.i, "s": s})
			return true
		dico("%s fallisce l'addestramento in %s." % [e.nome, "Attacco" if s == "att" else "Difesa"], e.id)
		var br: Dictionary = e.ha_bott("braccio")
		if not br.is_empty() and await si(e.i, "aiuto_add", "Fallito! Usi il Braccio meccanico per ritentare?"):
			usa_bottino(e, br)
			continue
		return false
	return false

# ------------------------------------------------------------------ recupero
func recupero(tutte: bool, meta: bool) -> void:
	fase = "recupero"
	await ev("recupero", {})
	for e in eroi:
		for bu in e.bottini:
			if bu.id == "unguento": bu["pf"] = bu.get("pf", 0) + 1
	for e in eroi:
		var falo_ok := true
		var fatte := []
		var scassi := 1
		while not fermata:
			var o := []
			if tutte or fatte.is_empty():
				if not "riposa" in fatte and e.hp < e.max_hp(): o.append({"a": "riposa", "testo": "Riposa", "sotto": "Recuperi %s." % ("metà dei PF" if meta else "tutti i PF")})
				if e.id == "dusterg" and not "riposa_lupa" in fatte and e.lupa_hp < e.lupa_max(): o.append({"a": "riposa_lupa", "testo": "Riposa Nightshade", "sotto": "La lupa recupera tutti i PF (%d su %d)." % [e.lupa_hp, e.lupa_max()]})
				if not "cerca" in fatte and e.bottini.size() > 0: o.append({"a": "cerca", "testo": "Cerca bottini migliori", "sotto": "Scarti 1 Bottino o Tesoro e tiri 6 dadi Attacco: per ogni Ossa riveli un Bottino e ne tieni 1."})
				if not "esplora" in fatte: o.append({"a": "esplora", "testo": "Esplora la zona", "sotto": "Tiri un D6 e riveli il primo nemico di una pila: puoi lasciarlo o metterlo in fondo."})
			if scassi > 0:
				for x in eroi:
					for b in x.bottini:
						if b.t and not b.ok:
							var s: Array = Dati.TESORI[b.id][3]
							o.append({"a": "scassa", "b": b, "di": x, "testo": "Scassina il Tesoro" + ("" if x == e else " di " + x.nome), "sotto": testo_bott(b), "dif": s})
			o += opz_bottini_fuori(e)
			if persist.get("guida", false) and not usato_oggi.has("guida") and mazzo.size() > 1 and e.bottini.size() > 0: o.append({"a": "guida", "testo": "Consulta la guida Mohlnor", "sotto": "Cedi 1 Bottino o Tesoro: guardi i prossimi 2 Incontri e li riordini."})
			if e.id == "dusterg" and falo_ok and e.ab[2].dove == "pronto" and (e.lupa_hp < e.lupa_max() or eroi.any(func(z): return z.hp < z.max_hp())): o.append({"a": "falo", "testo": "Esca e acciarino", "sotto": "Tira il dado e cura fino a 3 PF a un Gearloc o a Nightshade."})
			if np() > 1:
				for b in e.bottini: o.append({"a": "dai", "b": b, "testo": "Dai a un compagno: " + nome_bott(b), "sotto": testo_bott(b), "piccolo": true})
			o.append({"a": "fine", "testo": "Fine del Recupero", "sotto": "" if (tutte or not fatte.is_empty()) else "Non hai ancora scelto la tua opzione."})
			var k: int = await scegli(e.i, "recupero", "%s: Recupero" % e.nome, o, {"fatte": fatte, "tutte": tutte})
			if k < 0: return
			var c: Dictionary = o[k]
			match c.a:
				"fine": break
				"riposa":
					fatte.append("riposa")
					var g := cura(e, int(ceil((e.max_hp() - e.hp) / 2.0)) if meta else 99)
					dico("%s riposa: +%d PF." % [e.nome, g], e.id)
				"guida":
					usato_oggi["guida"] = true
					var og := []
					for x in e.bottini: og.append({"testo": nome_bott(x), "b": x, "sotto": testo_bott(x)})
					var kg: int = await scegli(e.i, "scarta_bottino", "%s: che cosa dai alla guida?" % e.nome, og)
					if kg >= 0:
						butta(e, og[kg].b)
						await _guarda_due(e)
				"riposa_lupa":
					fatte.append("riposa_lupa")
					e.lupa_hp = e.lupa_max()
					dico("Nightshade riposa.", e.id)
				"falo":
					falo_ok = false
					var fi := rng.randi_range(0, 5)
					var fv: int = Dati.faccia("dusterg", 2, fi)[1]
					await ev("tiro", {"eroe": e.i, "dadi": [{"t": "ab", "n": 2, "f": fi, "v": fv}], "titolo": "Esca e acciarino"})
					var fo := []
					for z in eroi: if z.hp < z.max_hp(): fo.append({"testo": z.nome, "eroe": z.i, "sotto": "%d/%d PF" % [z.hp, z.max_hp()]})
					if e.lupa_hp < e.lupa_max(): fo.append({"testo": "Nightshade", "lupa": true, "sotto": "%d/%d PF" % [e.lupa_hp, e.lupa_max()]})
					var fk: int = await scegli(e.i, "falo", "Chi si scalda al fuoco? %d PF" % fv, fo, {"n": fv})
					if fk >= 0:
						if fo[fk].has("lupa"): e.lupa_hp = mini(e.lupa_max(), e.lupa_hp + fv)
						else: cura(eroi[fo[fk].eroe], fv)
						dico("%s recupera al fuoco." % fo[fk].testo)
				"cerca":
					fatte.append("cerca")
					await cerca_bottini(e)
				"esplora":
					fatte.append("esplora")
					var v := d6()
					await ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": v}], "titolo": "Esplora"})
					await esplora(e, 1 if v <= 3 else (5 if v <= 5 else 20))
				"scassa":
					scassi -= 1
					await scassina_tesoro(e, c.b, c.di)
				"dai":
					var altri := []
					for x in eroi:
						if x != e: altri.append(x)
					var y: Eroe = await scegli_eroe("dai_a", "A chi dai %s?" % nome_bott(c.b), altri, {"chi": e.i, "b": c.b})
					if y:
						e.bottini.erase(c.b)
						await dai_bottino(y, c.b)
				"bott": await usa_fuori(e, c.b)
	# chi è ancora a 0 PF non può combattere: si rialza con 1 PF
	for e in eroi:
		if e.hp <= 0: e.hp = 1

func cerca_bottini(e: Eroe) -> void:
	var o := []
	for x in e.bottini: o.append({"testo": nome_bott(x), "b": x, "sotto": testo_bott(x)})
	var k: int = await scegli(e.i, "scarta_bottino", "%s: quale bottino scarti per cercarne uno migliore?" % e.nome, o)
	if k < 0: return
	butta(e, o[k].b)
	var dadi := []
	var n := 0
	for q in 6:
		var v: int = tira(Dati.D_ATT)
		dadi.append({"t": "att", "v": v})
		if v == 0: n += 1
	if not e.ha_bott("mercante").is_empty(): n += 2
	await ev("tiro", {"eroe": e.i, "dadi": dadi, "titolo": "Cerca bottini"})
	if n == 0:
		dico("%s cerca, ma non trova niente." % e.nome, e.id)
		return
	var viste := []
	for q in n:
		var b := pesca_bottino()
		if b != "": viste.append(nuovo_bott(b))
	var o2 := []
	for b in viste: o2.append({"testo": nome_bott(b), "b": b, "sotto": testo_bott(b)})
	var j: int = await scegli(e.i, "tieni_bottino", "%s: quale Bottino tieni?" % e.nome, o2, {"mostra": true})
	for q in viste.size():
		if q != j: sca_bott.append(viste[q].id)
	if j >= 0: await dai_bottino(e, viste[j])

func esplora(e: Eroe, fino: int) -> void:
	var o := []
	for q in [1, 5, 20]:
		if q <= fino and pile[q].size() > 0: o.append({"testo": "Pila da %d" % q, "pt": q})
	if o.is_empty(): return
	var k: int = await scegli(e.i, "esplora_pila", "%s: quale pila esplori?" % e.nome, o)
	if k < 0: return
	var pl: Array = pile[o[k].pt]
	var j := 0
	while j < pl.size() and pl[j].su: j += 1
	if j >= pl.size(): return
	pl[j].su = true
	var n := Dati.nemico(pl[j].id)
	dico("%s esplora: %s." % [e.nome, n.nome], e.id)
	var r: int = await scegli(e.i, "esplora_scelta", "%s: lo lasciate dov'è?" % n.nome, [{"testo": "Lascialo in cima", "nem": n.id}, {"testo": "Mettilo in fondo alla pila", "nem": n.id}], {"nem": n.id})
	if r == 1:
		var c: Dictionary = pl[j]
		pl.remove_at(j)
		c.su = false
		pl.append(c)

# ------------------------------------------------------------------ scasso
func scassina_tesoro(e: Eroe, b: Dictionary, di: Eroe) -> void:
	var s: Array = Dati.TESORI[b.id][3]
	var l := [["L", s[0]], ["T", s[1]], ["F", s[2]]]
	b.lock = await scassina(e, l, b.lock, "Tesoro di " + di.nome)
	if b.lock >= 3:
		b.ok = true
		dico("%s apre il Tesoro: %s!" % [e.nome, nome_bott(b)], e.id)
		await ev("tesoro", {"eroe": di.i, "b": b})
	else:
		dico("%s apre %d serrature su 3." % [e.nome, b.lock], e.id)

## Tenta le serrature da "aperte" in poi; restituisce quante sono aperte alla fine.
func scassina(e: Eroe, serr: Array, aperte: int, titolo: String) -> int:
	var sconto := 0
	for x in eroi:
		if not x.ha_bott("manuale").is_empty(): sconto = 1
	var dadi := [0, 1, 2]                # dadi Azione disponibili
	var primo := true
	var seconda := true
	while aperte < serr.size() and dadi.size() > 0 and not fermata:
		var tipo: String = serr[aperte][0]
		var serve: int = maxi(0, serr[aperte][1] - sconto)
		var tr := []
		for q in dadi:
			var f: String = tira(Dati.D_SCASSO[q])
			tr.append({"t": "scasso", "q": q, "v": int(f[0]), "k": f[1], "salva": false})
		var giri := 0
		var intu: String = tira(Dati.D_INTUITO)
		while not fermata:
			giri += 1
			await ev("tiro", {"eroe": e.i, "dadi": tr + [{"t": "intuito", "k": intu, "v": 0}], "titolo": "Serratura %s %d" % [NOMI_SERR[tipo], serve]})
			var o := []
			for q in tr.size():
				var nt: String = "%d %s" % [tr[q].v, NOMI_SERR[tr[q].k]]
				if intu == "rilancia": o.append({"testo": "Rilancia " + nt, "q": q, "sotto": "Rilanci anche il dado Intuito."})
				elif intu == "salva": o.append({"testo": "+1 a " + nt, "q": q, "sotto": "Se usato qui, il dado non si esaurisce."})
				elif tr[q].k != tipo: o.append({"testo": "Trasforma %s in %s" % [nt, NOMI_SERR[tipo]], "q": q})
			o.append({"testo": "Niente", "q": -1})
			var k: int = await scegli(e.i, "intuito", "%s, %s: serve %d di %s." % [e.nome, titolo, serve, NOMI_SERR[tipo]], o, {"testo": {"rilancia": "Dado Intuito: Rilancia.", "salva": "Dado Intuito: Salva +1.", "converti": "Dado Intuito: Converti."}[intu], "tiro": tr, "tipo": tipo, "serve": serve, "intu": intu})
			if k < 0 or o[k].q < 0: break
			var dd: Dictionary = tr[o[k].q]
			if intu == "rilancia" and giri < 20:
				var f2: String = tira(Dati.D_SCASSO[dd.q])
				dd.v = int(f2[0])
				dd.k = f2[1]
				intu = tira(Dati.D_INTUITO)
				continue
			if intu == "salva":
				dd.v += 1
				dd.salva = true
			else: dd.k = tipo
			break
		var usa := _minimo(tr, tipo, serve)
		if usa.is_empty() and serve > 0:
			usa = await _aiuti_scasso(e, tr, tipo, serve)
			if usa.size() == 1 and usa[0] is String:
				aperte += 1
				primo = false
				continue
		if usa.is_empty() and serve > 0:
			if primo and seconda:
				seconda = false
				dico("%s fallisce la prima serratura e riprova." % e.nome, e.id)
				continue
			break
		for x in usa:
			if not x.salva: dadi.erase(x.q)
		aperte += 1
		primo = false
	return aperte

const NOMI_SERR := {"L": "Leva", "T": "Scatto", "F": "Forza"}

func _minimo(tr: Array, tipo: String, serve: int) -> Array:
	# usa meno dadi possibile; a parità preferisce il dado salvato e lo spreco minore
	var best := []
	var bv := 999.0
	for m in range(1, 1 << tr.size()):
		var s := 0
		var n := 0.0
		var l := []
		for q in tr.size():
			if m & (1 << q):
				if tr[q].k != tipo:
					s = -99
					break
				s += tr[q].v
				n += 0.1 if tr[q].salva else 1.0
				l.append(tr[q])
		if s >= serve and n + (s - serve) * 0.01 < bv:
			bv = n + (s - serve) * 0.01
			best = l
	return best

func _aiuti_scasso(e: Eroe, tr: Array, tipo: String, serve: int) -> Array:
	var tot := 0
	var l := []
	for x in tr:
		if x.k == tipo:
			tot += x.v
			l.append(x)
	var o := []
	var g: Dictionary = e.ha_bott("grimaldello")
	if not g.is_empty() and serve <= 4: o.append({"b": g, "di": e, "piu": 99})
	var ds: Dictionary = e.ha_bott("desquamatore")
	if not ds.is_empty() and serve <= 4: o.append({"b": ds, "di": e, "piu": 99})
	for x in eroi:
		var pi: Dictionary = x.ha_bott("pipa")
		if not pi.is_empty(): o.append({"b": pi, "di": x, "piu": 98})
	if l.size() > 0:
		for x in eroi:
			for idb in ["multiuso", "palanchino", "martello"]:
				if x != e and idb != "multiuso": continue
				var b: Dictionary = x.ha_bott(idb)
				var piu: int = {"multiuso": 1, "palanchino": 2, "martello": 4}[idb]
				if not b.is_empty() and tot + piu >= serve: o.append({"b": b, "di": x, "piu": piu})
	if o.is_empty(): return []
	for x in o:
		x["testo"] = "Usa " + nome_bott(x.b)
		x["sotto"] = testo_bott(x.b)
	o.append({"testo": "Niente", "piu": 0})
	var k: int = await scegli(e.i, "aiuto_scasso", "La serratura non cede: usi un attrezzo?", o)
	if k < 0 or o[k].piu == 0: return []
	usa_bottino(o[k].di, o[k].b)
	if o[k].piu == 99: return ["grimaldello"]
	if o[k].piu == 98:
		var vp := d6()
		await ev("tiro", {"eroe": e.i, "dadi": [{"t": "d6", "v": vp}], "titolo": "Pipa di mecalabash"})
		return ["pipa"] if vp >= serve else []
	return l

# ------------------------------------------------------------------ Freccette pericolose
func freccette(e: Eroe) -> bool:
	var o := [
		{"testo": "2 Attacco e 1 Veleno", "m": ["att", "att", "vel"]}, {"testo": "2 Attacco e 1 Difesa", "m": ["att", "att", "dif"]},
		{"testo": "1 Attacco, 1 Difesa e 1 Veleno", "m": ["att", "dif", "vel"]}, {"testo": "1 Attacco e 2 Difesa", "m": ["att", "dif", "dif"]}, {"testo": "1 Attacco e 2 Veleno", "m": ["att", "vel", "vel"]}]
	var k: int = await scegli(e.i, "freccette", "%s gioca a Freccette pericolose: scegli 3 dadi" % e.nome, o, {"testo": "10 PF a testa, l'avversario tira per primo. Ossa: 1 toglie un Veleno, 2 stordiscono, 3 vincono subito."})
	if k < 0: return false
	var io := {"hp": 10, "dadi": o[k].m, "vel": 0, "deb": 0, "stu": false, "dif": []}
	var lui := {"hp": 10, "dadi": ["att", "att", "vel"], "vel": 0, "deb": 0, "stu": false, "dif": []}
	var turno := 0
	while io.hp > 0 and lui.hp > 0 and turno < 60 and not fermata:
		var a: Dictionary = lui if turno % 2 == 0 else io
		var b: Dictionary = io if turno % 2 == 0 else lui
		var mio := turno % 2 == 1
		turno += 1
		if a.vel > 0:
			a.hp -= a.vel
			a.vel -= 1
			if a.hp <= 0: break
		if a.stu:
			a.stu = false
			continue
		var dadi := []
		var oss := 0
		var usa: Array = a.dadi.duplicate()
		var occ: int = a.dif.size()
		for q in occ: usa.erase("dif")
		if b.vel > 0: usa.erase("vel")
		for q in a.deb:
			if usa.size() > 0: usa.pop_front()
		a.deb = 0
		var danno := 0
		for t in usa:
			if t == "att":
				var v: int = tira(Dati.D_ATT)
				dadi.append({"t": "att", "v": v})
				if v == 0: oss += 1
				danno += v
			elif t == "dif":
				var v2: int = tira(Dati.D_DIF)
				dadi.append({"t": "dif", "v": v2})
				if v2 == 0: oss += 1
				else: a.dif.append(v2)
			else:
				var s: String = tira(Dati.D_STATO)
				dadi.append({"t": "stato", "k": s, "v": 0})
				if s[0] == "v": b.vel = int(s[1])
				elif s[0] == "d": b.deb = int(s[1])
				else: b.stu = true
		while danno > 0 and b.dif.size() > 0:
			var x: int = mini(danno, b.dif[0])
			b.dif[0] -= x
			danno -= x
			if b.dif[0] <= 0: b.dif.pop_front()
		b.hp -= danno
		if mio and oss >= 3: lui.hp = 0
		elif mio and oss == 2: lui.stu = true
		elif mio and oss == 1 and io.vel > 0: io.vel = 0
		await ev("freccette", {"eroe": e.i, "mio": mio, "dadi": dadi, "io": io.hp, "lui": lui.hp})
	var v: bool = io.hp > 0 and lui.hp <= 0
	dico("Freccette: %s %s." % [e.nome, "vince" if v else "perde"], e.id)
	return v

# ------------------------------------------------------------------ pile dei nemici
func pesca_nemico(pt: int, filtro := Callable()) -> String:
	var pl: Array = pile[pt]
	if pl.is_empty():
		for k in range(sconfitti.size() - 1, -1, -1):
			if Dati.nemico(sconfitti[k]).pt == pt and not persist.get("bando", "-") == Dati.nemico(sconfitti[k]).tipo:
				pl.append({"id": sconfitti[k], "su": false})
				sconfitti.remove_at(k)
		mescola(pl)
	for k in pl.size():
		if not filtro.is_valid() or filtro.call(Dati.nemico(pl[k].id)):
			var x: String = pl[k].id
			pl.remove_at(k)
			return x
	if filtro.is_valid():
		for k in sconfitti.size():
			var n := Dati.nemico(sconfitti[k])
			if n.pt == pt and filtro.call(n):
				var y: String = sconfitti[k]
				sconfitti.remove_at(k)
				return y
	return ""

func cerca_fuori(pt: int, filtro: Callable) -> String:
	for k in fuori.size():
		var n := Dati.nemico(fuori[k])
		if n.pt == pt and filtro.call(n):
			var y: String = fuori[k]
			fuori.remove_at(k)
			return y
	return ""

## Fila di nemici per un totale di Punti, dal più grosso. tipo = preferito; solo = soltanto quel tipo.
func crea_fila(punti: int, x := {}) -> Array:
	var f := []
	var tipo: String = x.get("tipo", "")
	var filtro := func(n): return n.tipo == tipo
	for pt in ([1] if x.get("soli1", false) else [20, 5, 1]):
		while punti >= pt:
			var idn := ""
			if tipo != "":
				idn = pesca_nemico(pt, filtro)
				if idn == "" and x.get("anche_fuori", false): idn = cerca_fuori(pt, filtro)
			if idn == "" and not x.get("solo", false): idn = pesca_nemico(pt)
			if idn == "" : break
			f.append(idn)
			punti -= pt
	return f

func rimetti(idn: String) -> void:
	# nemico non sconfitto: in fondo alla sua pila
	var n := Dati.nemico(idn)
	if n.tipo in ["krelln", "mech"]:
		if n.pt > 0: pile[n.tipo].append({"id": idn, "su": false})
	elif n.pt > 0: pile[n.pt].append({"id": idn, "su": false})

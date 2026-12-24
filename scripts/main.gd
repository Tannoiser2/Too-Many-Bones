extends Control
## Menu, preparazione dell'Avventura, stanza online, tutorial, replay.

var rete: Rete
var gioco: Gioco = null
var pagina: Control = null
var scelta := {"posti": {"boomer": "ia", "picket": "qui", "patches": "ia", "tantrum": "ia", "stanza": "", "dusterg": ""}, "tir": "drellen", "mondo": "base", "campagna": false, "livello": 0, "tattica": false}
var remoto := {}                 # partita salvata su Firebase
var nella_stanza := {}           # posto -> {uid, nome, casa}
var cfg_attesa := {}
var reg_attesa: Array = []
var ospite := -1
var stato_ospite := {}
var dove := ""
var prova_ui = null

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	Stile.f()
	rete = Rete.new()
	add_child(rete)
	rete.evento.connect(_rete_evento)
	add_child(Suoni.new())
	resized.connect(func():
		if gioco == null and dove != "": call("_" + dove))
	var par := rete.parametri()
	if par.has("s"): _entra(str(par.s).to_upper())
	else:
		_home()
		rete.inizia()
	var a := {}
	for x in OS.get_cmdline_user_args():
		if "=" in x: a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	if a.has("prova"):
		var pr := load("res://tests/prova_ui.gd")
		if pr:
			prova_ui = pr.new()
			prova_ui.avvia(self, a)

func _nuova(nome: String) -> Control:
	dove = nome
	if pagina: pagina.queue_free()
	pagina = Control.new()
	pagina.set_anchors_preset(PRESET_FULL_RECT)
	add_child(pagina)
	return pagina

func _tess(t: String, r: Rect2, tit: String, sot := "", f := Callable(), dim := 26) -> Tessera:
	var z := Tessera.new(t, tit, sot)
	z.position = r.position
	z.size = r.size
	z.dim = dim
	if f.is_valid(): z.premuta.connect(func(_t): f.call())
	pagina.add_child(z)
	return z

# ------------------------------------------------------------------ pagina iniziale
func _home() -> void:
	var c := _nuova("home")
	var W := size.x
	var H := size.y
	var salvata = Archivio.leggi("partita", rete)
	if salvata.is_empty(): salvata = remoto
	var ultima = Archivio.leggi("ultima", rete)
	c.draw.connect(func():
		Stile.pelle(c, Rect2(0, 0, W, H))
		var fh := H * 0.88
		var tx := Stile.tex("ui/fig_patches.webp")
		var fw := fh * tx.get_width() / tx.get_height()
		c.draw_texture_rect(tx, Rect2(W * 0.055 + 14, H - fh - 10, fw, fh), false, Color(0, 0, 0, 0.35))
		c.draw_texture_rect(tx, Rect2(W * 0.055, H - fh - 20, fw, fh), false)
		var lt := Stile.tex("ui/logo_targa.webp")
		var lw := minf(W * 0.42, 720)
		var lh := lw * lt.get_height() / lt.get_width()
		c.draw_texture_rect(lt, Rect2(W * 0.66 - lw / 2, 20, lw, lh), false)
		# i Tiranni
		var n := Dati.ORDINE_T.size()
		var l := minf(W * 0.52 / n, 104)
		for k in n: c.draw_texture_rect(Stile.tex("chip/%s_r.webp" % Dati.ORDINE_T[k]), Rect2(W * 0.66 - n * l / 2 + k * l + 3, H - l - 14, l - 6, l - 6), false))
	var lw2 := minf(W * 0.42, 720)
	var y := 20 + lw2 * 336 / 578 + 16
	var voci := []
	if not salvata.is_empty(): voci.append(["oro", "Continua l'Avventura", "%s, giorno %d, %d Progressi" % ["Campagna" if salvata.cfg.get("campagna", false) else Dati.TIRANNI[salvata.cfg.tiranno].nome, salvata.giorno, salvata.prog], func(): _riprendi(salvata)])
	voci.append(["oro" if salvata.is_empty() else "legno", "Nuova Avventura", "Da 1 a 4 Gearloc: qui, da casa, col telefono o col computer", _prepara])
	voci.append(["legno", "Impara a giocare", "Tutorial guidato, passo per passo", _tutorial])
	voci.append(["legno", "Regolamento", "Regole complete, dadi, nemici, bottini, Tiranni", func(): Regole.apri(self)])
	voci.append(["legno", "Entra in una partita", "Con il codice della stanza", _codice])
	if not ultima.is_empty(): voci.append(["legno", "Rivedi l'ultima partita", "Replay continuo dell'Avventura finita", func(): _replay(ultima)])
	var a := Rect2(W * 0.66 - W * 0.26, y, W * 0.52, H - y - minf(W * 0.52 / Dati.ORDINE_T.size(), 104) - 34)
	var g = Gioco.griglia(a, voci.size(), 3.6, Vector2(430, 124), 14)
	for k in voci.size(): _tess(voci[k][0], g[k], voci[k][1], voci[k][2], voci[k][3], 27)

# ------------------------------------------------------------------ preparazione
const POSTI := [["qui", "Qui"], ["rete", "Da remoto"], ["ia", "Computer"], ["", "Non gioca"]]
const MONDI := [["base", "Gioco base"], ["undertow", "Undertow"], ["misto", "Tutto insieme"]]
static func tiranni_di(mondo: String) -> Array:
	return Dati.ORDINE_T.filter(func(t): return mondo == "misto" or (Dati.TIRANNI[t].get("set", "") == "u") == (mondo == "undertow"))
func _prepara() -> void:
	var c := _nuova("prepara")
	var W := size.x
	var H := size.y
	var ng := Dati.ORDINE.size()
	var cw := minf((W - 24) / float(ng), 420)
	var x0 := (W - cw * ng) / 2
	var hc := H * 0.48
	var tanti: bool = Dati.ORDINE.filter(func(g): return scelta.posti[g] != "").size() >= 4
	c.draw.connect(func():
		Stile.pelle(c, Rect2(0, 0, W, H))
		Stile.targa(c, Rect2(W / 2 - 300, 12, 600, 82), "Prepara l'Avventura", 34)
		for k in ng:
			var g: String = Dati.ORDINE[k]
			var d: Dictionary = Dati.GEARLOC[g]
			var on: bool = scelta.posti[g] != ""
			var r := Rect2(x0 + k * cw + 6, 104, cw - 12, hc)
			Stile.foglio(c, r, Color("ecd9ae") if on else Color("a89c84"))
			var l := minf(cw * 0.42, hc * 0.36)
			c.draw_texture_rect(Stile.eroe_tex(g), Rect2(r.position.x + 14, r.position.y + 12, l, l), false, Color.WHITE if on else Color(0.6, 0.6, 0.6))
			Stile.scrivi(c, Rect2(r.position.x + l + 24, r.position.y + 14, r.size.x - l - 38, 36), d.nome, 28, Stile.INCHIOSTRO, "insegna", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
			Stile.scrivi(c, Rect2(r.position.x + l + 24, r.position.y + 50, r.size.x - l - 38, 24), d.ruolo, 17, Stile.colore(g).darkened(0.45), "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 10)
			Stile.scrivi(c, Rect2(r.position.x + l + 24, r.position.y + 78, r.size.x - l - 38, l - 66), "Sal. %d   Des. %d\nAtt. %d   Dif. %d\n%s" % [d.st.hp, d.st.des, d.st.att, d.st.dif, "A distanza" if d.forma == "d" else ("In mischia" if g != "dusterg" else "Mischia o distanza")], 16, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 10)
			Stile.scrivi(c, Rect2(r.position.x + 18, r.position.y + l + 20, r.size.x - 36, hc - l - 130), "%s: %s\nPer cominciare: %s" % [d.innata[0], d.innata[1], Dati.PRIMO_COLPO[g]], 18, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 11)
		var y2 := 104 + hc + 8
		Stile.scrivi(c, Rect2(24, y2, W * 0.6, 30), "Il Tiranno", 24, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12, Color.BLACK)
		Stile.scrivi(c, Rect2(W * 0.62, y2, W * 0.36, 30), "Scatola, difficoltà e regole", 24, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12, Color.BLACK))
	for k in ng:
		var g: String = Dati.ORDINE[k]
		var r := Rect2(x0 + k * cw + 13, 104 + hc - 104, cw - 26, 94)
		for j in 4:
			var z := _tess("legno", Rect2(r.position.x + (j % 2) * r.size.x / 2 + 2, r.position.y + (j / 2) * 47, r.size.x / 2 - 4, 43), POSTI[j][1], "", func():
				scelta.posti[g] = POSTI[j][0]
				_prepara(), 16)
			z.sel = scelta.posti[g] == POSTI[j][0]
			z.attiva = scelta.posti[g] != "" or not tanti or POSTI[j][0] == ""
	var y := 104 + hc + 42
	var bh := H - y - 96
	var lt: Array = tiranni_di(scelta.mondo)
	if not scelta.tir in lt: scelta.tir = lt[0]
	if scelta.mondo == "base": scelta.campagna = false
	elif lt.size() < 13: lt.append("campagna")
	var gt = Gioco.griglia(Rect2(20, y, W * 0.6 - 20, bh), lt.size(), 0.78, Vector2(200, 230), 6)
	for k in lt.size():
		var t: String = lt[k]
		if t == "campagna":
			var zc := _tess("ritratto", gt[k], "Campagna", "3 Tiranni in 18 giorni", func():
				scelta.campagna = true
				_prepara(), 21)
			zc.tx = Stile.tex("ui/campagna.webp")
			zc.sel = scelta.campagna
			continue
		var d: Dictionary = Dati.TIRANNI[t]
		var z := _tess("ritratto", gt[k], d.nome, "%d Progressi in %d giorni" % [d.prog, d.giorni], func():
			scelta.tir = t
			scelta.campagna = false
			_prepara(), 21)
		z.tx = Stile.nemico_tex(t) if scelta.tir == t and not scelta.campagna else Stile.tex("chip/%s_r.webp" % t)
		z.sel = scelta.tir == t and not scelta.campagna
	var gx := W * 0.62
	var gw := W * 0.38 - 20
	var liv := [["Avventuriero", "+2 PF e 1 Addestramento all'inizio"], ["Eroico", "+1 PF e 1 Addestramento"], ["Leggendario", "Nessun aiuto"]]
	for k in 3:
		var z := _tess("legno", Rect2(gx + k * gw / 3, y, gw / 3 - 6, bh * 0.24), MONDI[k][1], "", func():
			scelta.mondo = MONDI[k][0]
			_prepara(), 20)
		z.sel = scelta.mondo == MONDI[k][0]
	for k in 3:
		var z := _tess("legno", Rect2(gx + k * gw / 3, y + bh * 0.24 + 5, gw / 3 - 6, bh * 0.36), liv[k][0], liv[k][1], func():
			scelta.livello = k
			_prepara(), 20)
		z.sel = scelta.livello == k
	var zt := _tess("legno", Rect2(gx, y + bh * 0.60 + 10, gw - 6, bh * 0.40 - 10), "Tappeto più tattico: %s" % ("sì" if scelta.tattica else "no"), "Variante di casa. Ogni turno 1 passo gratis; +1 Danno se un compagno è accanto al bersaglio; i nemici in mischia si aiutano; chi sta dietro un compagno è coperto dai tiri.", func():
		scelta.tattica = not scelta.tattica
		_prepara(), 21)
	zt.sel = scelta.tattica
	_tess("legno", Rect2(110, H - 82, 220, 66), "Indietro", "", _home)
	var n: int = Dati.ORDINE.filter(func(g): return scelta.posti[g] != "").size()
	var rr: int = Dati.ORDINE.filter(func(g): return scelta.posti[g] == "rete").size()
	var s := _tess("oro", Rect2(W / 2 - 230, H - 86, 460, 74), "Apri la stanza" if rr > 0 else "Si parte!", "%d Gearloc contro %s" % [n, "Barnacle, un altro Tiranno e Nobulous" if scelta.campagna else Dati.TIRANNI[scelta.tir].nome], _parti, 30)
	s.attiva = n > 0
	if rr > 0 and not rete.web:
		s.attiva = false
		s.sotto = "Online solo nella versione web"

func _cfg_nuova() -> Dictionary:
	var c := {"seme": randi() % 1000000000, "eroi": [], "posti": [], "tiranno": scelta.tir, "livello": scelta.livello, "tattica": scelta.tattica}
	if scelta.mondo != "base": c["mondo"] = scelta.mondo
	if scelta.campagna and scelta.mondo != "base":
		c["campagna"] = true
		c.tiranno = "barnacle"
	for g in Dati.ORDINE:
		if scelta.posti[g] != "":
			c.eroi.append(g)
			c.posti.append(scelta.posti[g])
	return c

func _parti() -> void:
	cfg_attesa = _cfg_nuova()
	reg_attesa = []
	if "rete" in cfg_attesa.posti: _apri_stanza("")
	else: _avvia(cfg_attesa, [])

func _riprendi(s: Dictionary) -> void:
	cfg_attesa = s.cfg
	reg_attesa = s.reg
	if "rete" in cfg_attesa.posti and rete.web: _apri_stanza(s.codice)
	else: _avvia(s.cfg, s.reg)

# ------------------------------------------------------------------ stanza online
func _apri_stanza(vecchia: String) -> void:
	nella_stanza = {}
	rete.codice = ""
	_attesa_stanza()
	rete.avvia(vecchia)

func _attesa_stanza() -> void:
	var c := _nuova("attesa_stanza")
	var W := size.x
	var H := size.y
	c.draw.connect(func():
		Stile.pelle(c, Rect2(0, 0, W, H))
		if rete.codice == "": Stile.scrivi(c, Rect2(0, H / 2 - 40, W, 80), "Apro la stanza...", 40, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		var l := []
		for k in cfg_attesa.posti.size():
			if cfg_attesa.posti[k] == "rete": l.append(k)
		var w := minf(300, (W - 80) / maxf(1, l.size()))
		for j in l.size():
			var x := W / 2 - l.size() * w / 2 + j * w
			var g: String = cfg_attesa.eroi[l[j]]
			var ok := nella_stanza.has(l[j])
			c.draw_texture_rect(Stile.eroe_tex(g), Rect2(x + 6, H - 206, 84, 84), false, Color.WHITE if ok else Color(0.45, 0.45, 0.45))
			Stile.scrivi(c, Rect2(x + 98, H - 206, w - 104, 84), "%s\n%s" % [Dati.GEARLOC[g].nome, nella_stanza[l[j]].nome if ok else "si aspetta..."], 21, Stile.CREMA if ok else Color(Stile.CREMA, 0.6), "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5))
	if rete.codice != "": Stanza.disegna(c, rete, null, 58)
	_tess("legno", Rect2(110, H - 90, 220, 66), "Indietro", "", _prepara)
	if rete.codice != "":
		var manca: int = cfg_attesa.posti.filter(func(x): return x == "rete").size() - nella_stanza.size()
		_tess("oro", Rect2(W / 2 - 230, H - 96, 460, 76), "Comincia", ("Manca 1 giocatore: lo muovi tu da qui finché non entra" if manca == 1 else "Mancano %d giocatori: li muovi tu da qui finché non entrano" % manca) if manca > 0 else "Ci siete tutti!", func(): _avvia(cfg_attesa, reg_attesa), 30)

func _codice() -> void:
	var c := _nuova("codice")
	var W := size.x
	var H := size.y
	c.draw.connect(func():
		Stile.pelle(c, Rect2(0, 0, W, H))
		Stile.foglio(c, Rect2(W / 2 - 340, 110, 680, 470))
		Stile.targa(c, Rect2(W / 2 - 270, 126, 540, 90), "Entra in una partita", 32)
		Stile.scrivi(c, Rect2(W / 2 - 280, 230, 560, 30), "Codice della stanza (4 lettere)", 22, Stile.INCHIOSTRO)
		Stile.scrivi(c, Rect2(W / 2 - 280, 348, 560, 30), "Il tuo nome", 22, Stile.INCHIOSTRO))
	var campi := []
	for k in 2:
		var e := LineEdit.new()
		e.position = Vector2(W / 2 - 280, 264 + k * 118)
		e.size = Vector2(560, 64)
		e.max_length = 4 if k == 0 else 18
		e.add_theme_font_override("font", Stile.f("titolo"))
		e.add_theme_font_size_override("font_size", 32)
		e.add_theme_stylebox_override("normal", Stile.scatola(Color("fff8e4"), Stile.LEGNO2, 3, 8))
		e.add_theme_stylebox_override("focus", Stile.scatola(Color("ffffff"), Stile.ORO, 4, 8))
		e.add_theme_color_override("font_color", Stile.INCHIOSTRO)
		e.add_theme_color_override("caret_color", Stile.INCHIOSTRO)
		e.alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.virtual_keyboard_enabled = true
		pagina.add_child(e)
		campi.append(e)
	campi[0].text = stato_ospite.get("codice", "")
	campi[1].text = rete.carica("tmb_nome")
	_tess("legno", Rect2(110, H - 90, 220, 66), "Indietro", "", _home)
	_tess("oro", Rect2(W / 2 - 190, 480, 380, 76), "Entra", "", func():
		if campi[0].text.strip_edges().length() != 4: return
		rete.salva("tmb_nome", campi[1].text)
		stato_ospite["nome"] = campi[1].text if campi[1].text != "" else "Ospite"
		_messaggio("Entro nella stanza...")
		rete.entra(campi[0].text.to_upper(), stato_ospite.nome, -1), 32)

func _entra(cod: String) -> void:
	stato_ospite = {"codice": cod}
	_codice()

func _messaggio(t: String, indietro := true) -> void:
	var c := _nuova("nulla")
	c.draw.connect(func():
		Stile.pelle(c, Rect2(Vector2.ZERO, size))
		Stile.foglio(c, Rect2(size.x / 2 - 380, size.y / 2 - 110, 760, 220))
		Stile.scrivi(c, Rect2(size.x / 2 - 340, size.y / 2 - 80, 680, 160), t, 32, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))
	if indietro: _tess("legno", Rect2(110, size.y - 90, 220, 66), "Al menu", "", func():
		ospite = -1
		_home())
func _nulla() -> void: pass

func _rete_evento(e: Dictionary) -> void:
	match e.get("e", ""):
		"pronto":
			remoto = Archivio.decodifica(str(e.get("salvato", "")))
			if gioco == null and dove == "home": _home()
		"stanza":
			if gioco == null: _attesa_stanza()
			rete.stato(StatoRete.lobby(cfg_attesa))
		"posto":
			var k := int(e.s)
			nella_stanza[k] = {"uid": e.uid, "nome": e.nome, "casa": e.get("casa", false)}
			if gioco:
				gioco.posti_rete = nella_stanza
				gioco.nota_volante("%s è entrato: gioca %s" % [e.nome, Dati.GEARLOC[gioco.cfg.eroi[k]].nome if k < gioco.cfg.eroi.size() else ""])
				gioco.aggiorna()
				if not gioco.req.is_empty(): gioco._mostra_domanda()
				gioco.pubblica()
			elif dove == "attesa_stanza": _attesa_stanza()
		"via":
			nella_stanza.erase(int(e.s))
			if gioco:
				gioco.posti_rete = nella_stanza
				gioco.aggiorna()
				if not gioco.req.is_empty(): gioco._mostra_domanda()
			elif dove == "attesa_stanza": _attesa_stanza()
		"atto":
			if gioco: gioco.atto(int(e.s), str(e.k), str(e.v))
		"errore":
			if dove == "attesa_stanza": _messaggio("Non riesco a collegarmi: %s" % e.get("msg", ""))
		"errore_stanza": _messaggio(str(e.get("msg", "")))
		"seduto": ospite = int(e.slot)
		"cacciato":
			if ospite >= 0:
				_chiudi_gioco()
				ospite = -1
				_messaggio("La partita è stata chiusa da chi ospita.")
		"gioco":
			if ospite < 0: return
			var d = JSON.parse_string(str(e.d))
			if not d is Dictionary: return
			if d.get("lobby", false):
				_messaggio("Sei %s. Si aspetta che chi ospita dia il via." % Dati.GEARLOC[d.cfg.eroi[ospite]].nome)
				return
			var reg = Archivio.registro(d.get("reg", []))
			var c = Archivio.cfg(d.cfg)
			if gioco == null or int(gioco.cfg.seme) != int(c.seme):
				_chiudi_gioco()
				_avvia(c, reg, ospite)
			else: gioco.registro_da_casa(reg)

# ------------------------------------------------------------------ partita
func _avvia(cfg: Dictionary, reg: Array, da_casa := -1) -> void:
	_chiudi_gioco()
	if pagina:
		pagina.queue_free()
		pagina = null
	gioco = Gioco.new(cfg, rete)
	gioco.ospite_posto = da_casa
	gioco.reg_casa = reg
	gioco.posti_rete = nella_stanza
	if cfg.get("tutorial", false): gioco.guida = Guida.new()
	gioco.size = size
	add_child(gioco)
	gioco.uscita.connect(_uscita)
	await get_tree().process_frame
	gioco.comincia(reg)

func _chiudi_gioco() -> void:
	if gioco:
		gioco.ferma()
		gioco.queue_free()
		gioco = null

func _uscita(che: String) -> void:
	var u = Archivio.leggi("ultima", rete)
	_chiudi_gioco()
	if che == "replay": _replay(u)
	else: _home()

func _replay(u: Dictionary) -> void:
	if u.is_empty():
		_home()
		return
	if pagina:
		pagina.queue_free()
		pagina = null
	gioco = Gioco.new(u.cfg, null)
	gioco.size = size
	add_child(gioco)
	gioco.uscita.connect(_uscita)
	await get_tree().process_frame
	gioco.rivedi(u.cfg, u.reg)

func _tutorial() -> void: Guida.lezioni(self, func():
	_avvia({"seme": 20241224, "eroi": ["boomer", "picket", "patches", "tantrum"], "posti": ["ia", "qui", "ia", "ia"], "tiranno": "drellen", "livello": 0, "tattica": false, "tutorial": true}, []))

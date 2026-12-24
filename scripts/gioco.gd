class_name Gioco
extends Control
## Lo schermo di gioco: fa girare la Partita, mostra tappeto 3D, plancia, carte e dadi, raccoglie le scelte
## (di chi è qui, dei telefoni e di chi gioca da casa), salva e fa vedere il replay.

signal uscita(che: String)
signal _risposta(r: Array)
signal _tocco_avanti

var p: Partita
var cfg := {}
var rete: Rete
var guida: Guida = null
var vel := 1.0
var replay := false
var ospite_posto := -1               # da casa: il mio posto nella partita di un altro
var reg_casa: Array = []             # da casa: il registro di chi ospita
var visto := 0                       # Gearloc mostrato nella plancia
var req := {}                        # domanda in corso
var scelti: Array = []
var pre_bers := -1
var sotto_menu := ""                 # "bp", "d<k>", "bott"
var barra_giu := false
var chiuso := false
var ultimo_pub := 0.0
var da_pubblicare := false
var voti := {}                       # posto -> indice
var posti_rete := {}                 # posto -> {uid, nome, casa}
var log_visto := 0
var _ultimo_salvato := 0.0

# nodi
var fondo: Control
var cont3d: SubViewportContainer
var sv: SubViewport
var tav: Tavolo3D
var sopra3d: Control
var plancia: Plancia
var gruppo: Control
var bottini: Control
var barra: Control
var scena: Control
var testa: Control
var cronaca: Control
var dadi: Dadi2D
var velo: Control
var numeri: Array = []               # numeri che salgono: {pos3, t, testo, col}
var LW := 1048.0
var BH := 196.0
var PH := 498.0
var in_scena := true
var titolo_barra := ""
var testo_barra := ""

func _init(c := {}, r: Rete = null) -> void:
	cfg = c
	rete = r

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	fondo = _strato(_disegna_fondo)
	cont3d = SubViewportContainer.new()
	cont3d.stretch = true
	add_child(cont3d)
	sv = SubViewport.new()
	sv.msaa_3d = Viewport.MSAA_4X
	sv.handle_input_locally = false
	cont3d.add_child(sv)
	tav = Tavolo3D.new()
	sv.add_child(tav)
	tav.toccato.connect(_tocco3d)
	cont3d.gui_input.connect(func(e):
		if tav.ingresso(e): cont3d.accept_event())
	sopra3d = _strato(_disegna_sopra)
	sopra3d.mouse_filter = MOUSE_FILTER_IGNORE
	scena = Control.new()
	add_child(scena)
	barra = Control.new()
	add_child(barra)
	plancia = Plancia.new()
	add_child(plancia)
	plancia.toccato.connect(_tocco_plancia)
	bottini = Control.new()
	add_child(bottini)
	gruppo = Control.new()
	add_child(gruppo)
	cronaca = _strato(_disegna_cronaca)
	cronaca.mouse_filter = MOUSE_FILTER_STOP
	cronaca.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	cronaca.gui_input.connect(func(e):
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: apri_diario())
	testa = Control.new()
	add_child(testa)
	dadi = Dadi2D.new()
	dadi.visible = false
	add_child(dadi)
	velo = Control.new()
	velo.set_anchors_preset(PRESET_FULL_RECT)
	velo.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(velo)
	resized.connect(disponi)
	disponi()

func _strato(f: Callable) -> Control:
	var c := Control.new()
	c.draw.connect(f)
	add_child(c)
	return c

func disponi() -> void:
	var W := size.x
	var H := size.y
	if W < 10: return
	var PW := clampf(W * 0.345, 420.0, 620.0)
	PH = PW / Plancia.RAP
	LW = W - PW
	BH = clampf(H * 0.225, 190.0, 260.0)
	_metti(fondo, Rect2(0, 0, W, H))
	_metti(testa, Rect2(0, 0, W, 60))
	_metti(cont3d, Rect2(0, 60, LW, H - 60 - BH))
	_metti(sopra3d, Rect2(0, 60, LW, H - 60 - BH))
	_metti(barra, Rect2(0, H - BH, LW, BH))
	_metti(scena, Rect2(0, 60, LW, H - 60))
	_metti(plancia, Rect2(LW, 62, PW, PH))
	var resto := H - 62 - PH
	var hb := clampf(resto * 0.44, 104.0, 260.0)
	var hg := clampf(resto * 0.40, 112.0, 200.0)
	_metti(bottini, Rect2(LW, 62 + PH, PW, hb))
	_metti(gruppo, Rect2(LW, 62 + PH + hb, PW, hg))
	_metti(cronaca, Rect2(LW, 62 + PH + hb + hg, PW, maxf(20, resto - hb - hg)))
	_metti(dadi, Rect2(0, 60, LW, H - 60))
	if tav and not tav.vista_libera: tav.call_deferred("_misura")
	ridisegna()
	if not req.is_empty(): _mostra_domanda()

func _metti(c: Control, r: Rect2) -> void:
	c.set_anchors_preset(PRESET_TOP_LEFT)
	c.position = r.position
	c.size = r.size

func svuota(c: Control) -> void:
	for x in c.get_children():
		c.remove_child(x)
		x.queue_free()

# ------------------------------------------------------------------ avvio
func comincia(registro: Array = []) -> void:
	p = Partita.new()
	p.ui = self
	p.ospite = ospite_posto >= 0
	Plancia.nomi = cfg.eroi
	p.prepara(cfg, registro)
	visto = maxi(0, ospite_posto) if ospite_posto >= 0 else p.capo()
	log_visto = 0
	aggiorna()
	await p.gioca()

func ferma() -> void:
	chiuso = true
	if p: p.fermata = true
	_risposta.emit([])
	_tocco_avanti.emit()

func rivedi(c: Dictionary, registro: Array) -> void:
	cfg = c
	replay = true
	p = Partita.new()
	p.ui = self
	Plancia.nomi = cfg.eroi
	var c2 := c.duplicate(true)
	p.prepara(c2, registro)
	p.replay = true
	aggiorna()
	await p.gioca()

func attesa(t: float) -> void:
	if chiuso or not is_inside_tree(): return
	var v := vel * (3.2 if replay else 1.0)
	await get_tree().create_timer(maxf(0.01, t / v)).timeout

func in_batt() -> bool: return p != null and p.batt != null and p.batt.unita.size() > 0

func umano(i: int) -> bool: return i >= 0 and p.posto(i) != "ia"

# ------------------------------------------------------------------ eventi dal motore
func evento(t: String, d: Dictionary) -> void:
	if chiuso: return
	da_pubblicare = true
	if guida and not replay: await guida.su(t, d, self)
	if chiuso: return
	match t:
		"respiro":
			await get_tree().process_frame
			return
		"ripresa":
			tav.svuota()
			if in_batt(): tav.sincronizza(p.batt)
			in_scena = not in_batt()
			aggiorna()
			return
		"scelta_ia":
			if replay: return
			if d.chi >= 0 and d.ris.size() > 0 and in_batt() and d.chiave in ["turno", "risolvi", "bersaglio", "mira"]:
				visto = d.chi
				var o: Dictionary = d.opz[d.ris[0]]
				nota("%s: %s" % [p.eroi[d.chi].nome, o.testo])
				aggiorna()
				if o.has("pos") or o.has("u"): await attesa(0.12)
				else: await attesa(0.35 if d.chiave == "risolvi" else 0.15)
			elif d.chi >= 0 and d.ris.size() > 0 and d.chiave in ["recupero", "addestra"]:
				visto = d.chi
				aggiorna()
				if not in_batt(): await cartello(p.eroi[d.chi].nome, "%s: %s" % ["Recupero" if d.chiave == "recupero" else "Addestramento", d.opz[d.ris[0]].testo], Stile.eroe_tex(p.eroi[d.chi].id), 0.55)
			return
		"giorno":
			in_scena = true
			tav.svuota()
			tav.pulisci_dadi()
			aggiorna()
			await cartello("Giorno %d" % p.giorno, "Progressi %d su %d.   Ultimo giorno utile: %d." % [p.progressi, p.serve(), p.giorni_max()], null, 1.1)
		"tiranno":
			await cartello(Dati.TIRANNI[p.tiranno].nome, Dati.TIRANNI[p.tiranno].regole, Stile.nemico_tex(p.tiranno), 3.0)
		"campagna":
			in_scena = true
			tav.svuota()
			tav.pulisci_dadi()
			svuota(scena)
			aggiorna()
			await cartello(d.titolo, d.testo, Stile.nemico_tex(d.tir) if d.tir != "" else Stile.icona("prog"), 9.0)
		"incontro":
			in_scena = true
			aggiorna()
			Suoni.fai("carta")
			_scena_incontro(d.k, [])
			await attesa(0.5 if not p._tutti_ia() else 2.2)
		"ricompense":
			in_scena = true
			aggiorna()
			await _scena_ricompense(d)
		"addestra":
			visto = d.eroe
			aggiorna()
			Suoni.fai("cura", 1.3)
			await attesa(0.35)
		"recupero":
			in_scena = true
			aggiorna()
		"bottino", "tesoro":
			visto = d.eroe
			aggiorna()
			Suoni.fai("carta")
			if not replay: await _mostra_bottino(d)
		"tiro": await _tiro(d)
		"freccette": await _freccette(d)
		"battaglia":
			in_scena = false
			svuota(scena)
			tav.svuota()
			if not tav.vista_libera: tav.centra()
			tav.sincronizza(p.batt)
			aggiorna()
			await _spiegazioni()
			await cartello("In guardia!", "Punti Ferita sotto ogni gettone, l'Iniziativa scorre a destra." if p.batt.terreno == "" else ("Si combatte su una zattera! In acqua nuotano i Krelln; al quinto pezzo rotto la battaglia è persa." if p.batt.terreno == "acqua" else "Le sei posizioni laterali sono solo per i Mech."), null, 0.8)
		"entra":
			if in_scena:
				in_scena = false
				svuota(scena)
				tav.svuota()
			tav.sincronizza(p.batt)
			tav.entra(d.u.id, 0.4 / vel)
			aggiorna()
			await attesa(0.22)
		"round":
			tav.pulisci_dadi()
			tav.sincronizza(p.batt)
			aggiorna()
			nota("Round %d" % d.n)
			await attesa(0.35)
		"turno":
			tav.pulisci_dadi()
			tav.sincronizza(p.batt)
			tav.segna(d.u.id)
			if d.u.e: visto = d.u.e.i
			aggiorna()
			await attesa(0.3)
		"muovi":
			tav.muovi(d.u.id, d.a, 0.42 / (vel * (1.6 if replay else 1.0)))
			await attesa(0.44)
			tav.sincronizza(p.batt)
		"danno":
			if d.get("da") is Unita and d.da != null and d.da.id != d.u.id:
				if Battaglia.adiac(d.da.pos, d.u.pos): tav.slancio(d.da.id, d.u.id, 0.28 / vel)
				else: tav.colpo_da_a(d.da.id, d.u.id, Color("f4d06a"), 0.2 / vel)
				if not replay: await attesa(0.14)
			Suoni.fai("colpo")
			tav.scuoti(d.u.id, 0.3 / vel)
			tav.scoppio(tav.quota(d.u.id), Color("a81e18"), clampi(6 + d.n * 4, 6, 26))
			numero(d.u, "-%d" % d.n, Color("ff5a44"))
			tav.sincronizza(p.batt)
			aggiorna()
			await attesa(0.36)
		"parato":
			Suoni.fai("parata")
			numero(d.u, "Parato", Color("ffd36b"))
			tav.sincronizza(p.batt)
			await attesa(0.25)
		"cura":
			Suoni.fai("cura")
			numero(d.u, "+%d" % d.n, Color("7dff8a"))
			tav.sincronizza(p.batt)
			aggiorna()
			await attesa(0.3)
		"effetto":
			numero(d.u, Dati.EFFETTI.get(d.k, "Intercetta!" if d.k == "inter" else str(d.k)), Color("c9a6ff"))
			tav.sincronizza(p.batt)
			aggiorna()
			await attesa(0.28)
		"esplosione":
			Suoni.fai("botto")
			tav.scoppio(Tavolo3D.punto(d.pos) + Vector3(0, 0.6, 0), Color("ff9a2e"), 40, 4.5)
			await attesa(0.35)
		"canto":
			Suoni.fai("cura", 0.8)
			numero(d.u, "In pausa" if d.s == 0 else "Sezione %d" % d.s, Color("7de8da"))
			nota("%s suona «%s». %s" % [d.u.nome, Dati.GEARLOC.stanza.ab[d.n][0], Dati.testo_canto(d.n, d.s)])
			aggiorna()
			await attesa(0.6)
		"relitto":
			Suoni.fai("carta" if d.get("via", false) else "botto")
			if not d.get("via", false): tav.scoppio(Tavolo3D.punto(d.pos) + Vector3(0, 0.3, 0), Color("a0713a"), 34, 3.6)
			tav.sincronizza(p.batt)
			if d.get("fine", false): await cartello("La zattera affonda!", "Quinto pezzo rotto: la battaglia è persa.", Stile.tex("chip/relitto4.webp"), 1.8)
			else: await attesa(0.4)
		"bomba":
			Suoni.fai("chip", 0.6)
			tav.sincronizza(p.batt)
			numeri.append({"p": Tavolo3D.punto(d.pos) + Vector3(0, 1.3, 0), "t": 0.0, "testo": "Tic tac...", "col": Color("ffb347")})
			await attesa(0.7)
		"cambia":
			Suoni.fai("chip")
			tav.sincronizza(p.batt)
			aggiorna()
			await attesa(0.3)
		"ko":
			Suoni.fai("ko")
			numero(d.u, "Via!" if d.get("via", false) else ("KO" if d.u.e else "Sconfitto!"), Color("ffe08a"))
			tav.togli(d.u.id, 0.45 / vel)
			await attesa(0.4)
			if p.batt: tav.sincronizza(p.batt)
			aggiorna()
		"fine_battaglia":
			if p.batt: tav.sincronizza(p.batt)
			aggiorna()
			Suoni.fai("vittoria" if d.esito == "v" else "sconfitta")
			await cartello("Battaglia vinta!" if d.esito == "v" else "Battaglia persa", "", Stile.icona("spade"), 1.3)
			tav.pulisci_dadi()
		"fine":
			aggiorna()
			salva_via()
			pubblica()
			if replay: uscita.emit("fine_replay")
			else: _schermo_fine(d.esito == "vinta")

## la prima volta che compare una novità di Undertow la spiega a chi gioca (si salta con un tocco)
static var spiegate := {}
func _spiega(k: String, t: String, s: String, tx: String) -> void:
	if spiegate.has(k) or replay or chiuso: return
	spiegate[k] = true
	await cartello(t, s + "\n\nTocca per continuare.", Stile.tex(tx), 30.0)
func _spiegazioni() -> void:
	if p._tutti_ia() or p.batt == null: return
	var b := p.batt
	var tipi := {}
	for w in b.unita + b.fila:
		var idn: String = w.b.get("id", "") if w is Unita else str(w.get("id", ""))
		if idn != "": tipi[Dati.nemico(idn).tipo if idn != "nightshade" else "bestia"] = true
	if b.terreno == "acqua": await _spiega("acqua", "Sulla zattera", "I nemici arrivano da sopra e da sotto: guardate i numeri delle corsie. I pezzi rotti costano 1 Destrezza in più a chi ci entra, e al quinto la battaglia è persa. Chi finisce in acqua spende 1 Destrezza in più per risalire.", "chip/relitto4.webp")
	if b.terreno == "terra": await _spiega("terra", "Nella radura", "Le sei posizioni laterali numerate sono riservate ai Mech. Tutto il resto funziona come al solito.", "chip/roccia2.webp")
	if tipi.has("krelln"): await _spiega("krelln", "I Krelln", "Restano in acqua, nelle posizioni numerate. Attaccano chi è accanto; se non trovano nessuno passano alla posizione seguente e, se ancora non c'è nessuno, rompono la zattera. Tenete qualcuno sul bordo.", "chip/pk3.webp")
	if tipi.has("mech"): await _spiega("mech", "I Mech", "Macchine corazzate: la loro Difesa è già in campo e non si ricarica da sola. Veleno, Emorragia, Stordito, Indebolito e Fatica non fanno effetto.", "chip/pm3.webp")
	for e in p.eroi:
		if p.posto(e.i) == "ia": continue
		if e.id == "stanza": await _spiega("stanza", "Le canzoni di Stanza", "A inizio turno scegli che cosa fare di ogni canzone: attaccarla o farla avanzare costa 1 Destrezza e l'effetto è immediato. Il Ritmo, in basso a sinistra sulla plancia, dice quanta musica puoi reggere in tutto.", "chip/stanza.webp")
		if e.id == "dusterg": await _spiega("dusterg", "Duster e Nightshade", "La lupa balza in battaglia quando Duster è ferita, e da lì gioca turni suoi che guidi tu. I suoi PF sono in basso a sinistra sulla plancia.", "chip/nightshade_r.webp")

func numero(u: Unita, t: String, col: Color) -> void:
	numeri.append({"p": Tavolo3D.punto(maxi(0, u.pos)) + Vector3(randf_range(-0.3, 0.3), 1.3, 0), "t": 0.0, "testo": t, "col": col})

func nota(t: String) -> void:
	testo_barra = t
	if req.is_empty(): barra.queue_redraw()
	_barra_quieta()

func _barra_quieta() -> void:
	if not req.is_empty() or in_scena: return
	svuota(barra)
	var c := _pannello_barra()
	var u: Unita = p.batt.attuale if in_batt() else null
	c.draw.connect(func():
		var x := 24.0
		if u and is_instance_valid(u):
			c.draw_texture_rect(tav._texture_u(u), Rect2(18, 18, BH - 40, BH - 40), false)
			x = BH - 4
			Stile.scrivi(c, Rect2(x, 18, LW - x - 30, 40), u.nome, 30, Stile.ORO, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		Stile.scrivi(c, Rect2(x, 60, LW - x - 30, BH - 78), testo_barra, 24, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0))

func _process(d: float) -> void:
	for n in numeri: n.t += d * vel
	numeri = numeri.filter(func(n): return n.t < 1.1)
	if not in_scena: sopra3d.queue_redraw()
	if p and p.diario.size() != log_visto:
		log_visto = p.diario.size()
		cronaca.queue_redraw()
	ultimo_pub += d
	if da_pubblicare and ultimo_pub > 0.7: pubblica()

# ------------------------------------------------------------------ tiri
func _tiro(d: Dictionary) -> void:
	var g := ""
	if d.has("eroe") and d.eroe is int and d.eroe >= 0: g = p.eroi[d.eroe].id
	var tir: String = p.tiranno
	var l := []
	for x in d.dadi: l.append(Stile.dado(x, g, tir))
	if l.is_empty(): return
	if in_batt() and not in_scena and d.titolo != "Addestramento":
		if g != "" and d.get("turno", false): visto = d.eroe
		tav.sincronizza(p.batt)
		nota("%s tira i dadi" % d.titolo if d.has("turno") or d.has("u") else d.titolo)
		var t = tav.tira(l, "g" if g != "" else "n", 0.8 / (vel * (2.2 if replay else 1.0)))
		aggiorna()
		await attesa(t * vel * (1.0 if replay else 1.0) + (0.1 if d.get("turno", false) and umano(d.get("eroe", -1)) else 0.45))
	else:
		if replay: return
		dadi.tira(("%s: %s" % [p.eroi[d.eroe].nome, d.titolo]) if g != "" and d.titolo != p.eroi[d.eroe].nome else d.titolo, l, 0.7 / vel)
		await attesa(1.5)
		dadi.visible = false

func _freccette(d: Dictionary) -> void:
	if replay: return
	var l := []
	for x in d.dadi: l.append(Stile.dado(x))
	dadi.tira("Freccette: %s" % (p.eroi[d.eroe].nome if d.mio else "l'avversario"), l, 0.45 / vel, "%s %d PF, avversario %d PF" % [p.eroi[d.eroe].nome, maxi(0, d.io), maxi(0, d.lui)])
	await attesa(0.95)
	dadi.visible = false

# ------------------------------------------------------------------ cartelli e carte a tutto schermo
func cartello(t: String, s: String, tx: Texture2D, sec: float) -> void:
	if chiuso: return
	var c := Control.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_STOP
	c.draw.connect(func():
		var w := minf(LW - 80, 820)
		var hs := 0.0 if s == "" else Stile.alto(s, w - 90, 24) + 14
		var hi := 0.0 if tx == null else 170.0
		var h := 120 + hs + hi
		var r := Rect2((LW - w) / 2, (size.y - h) / 2, w, h)
		Stile.foglio(c, r)
		if tx: c.draw_texture_rect(tx, Rect2(r.get_center().x - 78, r.position.y + 14, 156, 156), false)
		Stile.targa(c, Rect2(r.get_center().x - 230, r.position.y + hi + 14, 460, 92), t, 38)
		if s != "": Stile.scrivi(c, Rect2(r.position.x + 45, r.position.y + hi + 108, w - 90, hs + 6), s, 24, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_CENTER))
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: _tocco_avanti.emit())
	velo.add_child(c)
	c.modulate.a = 0
	create_tween().tween_property(c, "modulate:a", 1.0, 0.15)
	await _tempo_o_tocco(sec)
	if is_instance_valid(c): c.queue_free()

func _tempo_o_tocco(sec: float) -> void:
	var fatto := [false]
	var f := func(): fatto[0] = true
	_tocco_avanti.connect(f, CONNECT_ONE_SHOT)
	var t := 0.0
	var v := vel * (3.0 if replay else 1.0)
	while not fatto[0] and t < sec / v and not chiuso:
		await get_tree().process_frame
		t += get_process_delta_time()
	if _tocco_avanti.is_connected(f): _tocco_avanti.disconnect(f)

func _mostra_bottino(d: Dictionary) -> void:
	var c := Control.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_STOP
	c.draw.connect(func():
		c.draw_rect(Rect2(0, 60, LW, size.y - 60), Color(0, 0, 0, 0.35))
		var h := minf(size.y - 220, 560)
		var w := h * 480 / 672
		var r := Rect2((LW - w) / 2, 100, w, h)
		Tessera.disegna_bottino(c, r, d.b)
		c.draw_texture_rect(Stile.eroe_tex(p.eroi[d.eroe].id), Rect2(LW / 2 - 200, r.end.y + 14, 80, 80), false)
		Stile.scrivi(c, Rect2(LW / 2 - 105, r.end.y + 14, 400, 80), "%s %s" % [p.eroi[d.eroe].nome, "apre il Tesoro!" if d.b.t and d.b.ok else ("trova un Tesoro chiuso" if d.b.t else "ottiene un Bottino")], 28, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12, Color.BLACK))
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: _tocco_avanti.emit())
	velo.add_child(c)
	await _tempo_o_tocco(1.8 if umano(d.eroe) else 1.0)
	if is_instance_valid(c): c.queue_free()

# ------------------------------------------------------------------ disegni fissi
func _disegna_fondo() -> void:
	Stile.pelle(fondo, Rect2(0, 0, size.x, size.y), false, Color("b9c4bf"))
	fondo.draw_rect(Rect2(LW - 3, 60, 3, size.y), Color(0, 0, 0, 0.5))

func _disegna_sopra() -> void:
	if in_scena or p == null or p.batt == null: return
	var c := sopra3d
	for u in p.batt.unita:
		if not u.vivo or u.pos < 0 or not tav.nodi.has(u.id): continue
		var n: Dictionary = tav.nodi[u.id]
		if n.get("via", false): continue
		var q: Vector3 = n.n.position + Vector3(-0.78, n.chip.position.y + 0.12, 0.72)
		if tav.camera.is_position_behind(q): continue
		var v = tav.camera.unproject_position(q)
		var k := clampf(17.5 / tav.dist, 0.7, 1.5)
		if u.coperto or (u.lato == "x" and u.hpmax <= 0): continue
		Stile.goccia(c, v + Vector2(1, 2), 17 * k, Color(0, 0, 0, 0.6))
		Stile.goccia(c, v, 17 * k)
		var hp = tav._hp(u)
		Stile.scrivi(c, Rect2(v - Vector2(17, 13) * k, Vector2(34, 28) * k), str(hp), int(24 * k), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 9)
		if u.trono > 0:
			Stile.scudo(c, v + Vector2(40, 0) * k, 15 * k, Color("8a5a2a"))
			Stile.scrivi(c, Rect2(v + Vector2(25, -13) * k, Vector2(30, 28) * k), str(u.trono), int(22 * k), Color.WHITE, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 9)
	for n in numeri:
		var q2: Vector3 = n.p + Vector3(0, n.t * 1.4, 0)
		if tav.camera.is_position_behind(q2): continue
		var v2 = tav.camera.unproject_position(q2)
		var a := clampf(1.6 - n.t * 1.5, 0, 1)
		Stile.scrivi(c, Rect2(v2 - Vector2(110, 26), Vector2(220, 52)), n.testo, 40 if n.testo.length() < 4 else 27, Color(n.col, a), "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 12, Color(0, 0, 0, a * 0.8))
	if p.batt.fila.size() > 0: Stile.scrivi(c, Rect2(12, 8, 260, 26), "Fila: %d in arrivo" % p.batt.fila.size(), 20, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12, Color.BLACK)
	if p.batt.round_n >= 6: Stile.scrivi(c, Rect2(LW - 420, 8, 408, 26), "Round 6 o più: Fatica e movimenti in diagonale", 18, Color("ffc27a"), "testo", HORIZONTAL_ALIGNMENT_RIGHT, 0.5, 11, Color.BLACK)

func _disegna_cronaca() -> void:
	var c := cronaca
	var r := Rect2(6, 2, c.size.x - 12, c.size.y - 8)
	c.draw_style_box(Stile.scatola(Color(0, 0, 0, 0.35), Color(Stile.ORO, 0.25), 1, 8), r)
	if p == null: return
	var y := r.end.y - 5
	var k := p.diario.size() - 1
	while k >= 0 and y > r.position.y + 14:
		var h := Stile.alto(p.diario[k].t, r.size.x - 20, 16)
		if y - h < r.position.y + 2: break
		y -= h
		Stile.scrivi(c, Rect2(r.position.x + 10, y, r.size.x - 20, h + 2), p.diario[k].t, 16, Color(Stile.CREMA, 1.0 if k == p.diario.size() - 1 else 0.6))
		y -= 3
		k -= 1

func ridisegna() -> void:
	for c in [fondo, sopra3d, cronaca]: c.queue_redraw()
	if p: aggiorna()

func aggiorna() -> void:
	if p == null or chiuso: return
	visto = clampi(visto, 0, p.eroi.size() - 1)
	cont3d.visible = not in_scena
	sopra3d.visible = not in_scena
	barra.visible = not in_scena
	scena.visible = in_scena
	plancia.in_battaglia = in_batt()
	plancia.e = p.eroi[visto]
	plancia.queue_redraw()
	_testa()
	_gruppo()
	_bottini()
	cronaca.queue_redraw()

func _testa() -> void:
	svuota(testa)
	var t: Dictionary = Dati.TIRANNI[p.tiranno]
	var info := Control.new()
	info.size = testa.size
	info.mouse_filter = MOUSE_FILTER_IGNORE
	testa.add_child(info)
	var W := testa.size.x
	info.draw.connect(func():
		info.draw_rect(Rect2(0, 0, W, 60), Color(0.10, 0.05, 0.02, 0.92))
		info.draw_rect(Rect2(0, 57, W, 3), Color(Stile.ORO, 0.7))
		info.draw_texture_rect(Stile.nemico_tex(p.tiranno), Rect2(8, 3, 52, 52), false)
		Stile.scrivi(info, Rect2(66, 4, 170, 28), t.nome, 22, Stile.ORO, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		Stile.scrivi(info, Rect2(66, 30, 170, 24), "Giorno %d di %d" % [p.giorno, p.giorni_max()], 17, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		var x := 244.0
		for k in p.serve():
			var c2 := Vector2(x + 13, 29)
			info.draw_circle(c2, 12, Stile.ORO if k < p.progressi else Color(0, 0, 0, 0.6), true, -1, true)
			info.draw_arc(c2, 12, 0, TAU, 24, Stile.ORO, 2, true)
			for z in 8: info.draw_line(c2 + Vector2.from_angle(z * PI / 4) * 12, c2 + Vector2.from_angle(z * PI / 4) * 16, Stile.ORO if k < p.progressi else Color(Stile.ORO, 0.4), 4)
			x += 36
		var s := ""
		if in_batt(): s = "Round %d" % p.batt.round_n
		if p.incontro != "": s = Incontri.titolo(p.incontro) + ("   " + s if s != "" else "")
		elif p.fase == "tiranno" or (in_batt() and p.batt.tir): s = "Contro il Tiranno!   " + s
		elif p.fase == "recupero": s = "Recupero"
		elif p.fase in ["addestramento", "ricompense"]: s = "Addestramento e ricompense"
		if replay: s = "REPLAY   " + s
		Stile.scrivi(info, Rect2(x + 12, 6, maxf(60, W - x - 560), 46), s, 22, Stile.CREMA, "insegna", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12))
	var x2 := W - 8
	var bt := [["Menu", _apri_menu], ["Diario", apri_diario], ["Regole", func(): Regole.apri(self)], ["Dall'alto" if tav.pitch < 1.4 else "In 3D", _cambia_vista], ["Consiglio", _consiglia]]
	if replay: bt = [["Esci", func(): uscita.emit("menu")], ["x%d" % int(vel), _cambia_vel]]
	for b in bt:
		var w := 100.0
		var z := Tessera.new("legno", b[0])
		z.dim = 18
		x2 -= w
		z.position = Vector2(x2, 9)
		z.size = Vector2(w - 6, 42)
		z.premuta.connect(func(_t): b[1].call())
		z.name = "tasto_" + b[0].validate_node_name()
		testa.add_child(z)
	var tt := Tessera.new("invisibile")
	tt.position = Vector2(4, 0)
	tt.size = Vector2(236, 58)
	tt.premuta.connect(func(_t): scheda_tiranno())
	testa.add_child(tt)

func _cambia_vista() -> void:
	tav.centra(tav.pitch < 1.4)
	_testa()
func _cambia_vel() -> void:
	vel = {1.0: 2.0, 2.0: 4.0, 4.0: 1.0}.get(vel, 1.0)
	_testa()

func _gruppo() -> void:
	svuota(gruppo)
	var n := p.eroi.size()
	var w := gruppo.size.x / maxi(n, 2)
	for e in p.eroi:
		var z := Control.new()
		z.position = Vector2(e.i * w + 4, 3)
		z.size = Vector2(w - 8, gruppo.size.y - 6)
		z.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		z.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and not ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				visto = e.i
				aggiorna()
				_luci_plancia())
		z.draw.connect(func(): _tessera_eroe(z, e))
		gruppo.add_child(z)

func _tessera_eroe(z: Control, e: Eroe) -> void:
	var r := Rect2(Vector2.ZERO, z.size)
	var col := Stile.colore(e.id)
	var tocca: bool = in_batt() and p.batt.attuale != null and p.batt.attuale.e == e
	z.draw_style_box(Stile.scatola(col.darkened(0.62), Color("fff3b0") if tocca else (col if e.i == visto else Color(col, 0.45)), 4 if tocca or e.i == visto else 2, 10, 4), r)
	var l := minf(r.size.y - 40, r.size.x * 0.44)
	z.draw_texture_rect(Stile.eroe_tex(e.id, e.piu), Rect2(5, 5, l, l), false, Color(0.5, 0.35, 0.35) if e.ko else Color.WHITE)
	Stile.scrivi(z, Rect2(l + 9, 5, r.size.x - l - 14, 24), e.nome, 19, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 11)
	var chi: String = {"ia": "Computer", "qui": "Tu" if p.eroi.size() - _quanti_ia() == 1 else "Al tavolo", "rete": posti_rete.get(e.i, {}).get("nome", "Telefono")}.get(p.posto(e.i), "")
	Stile.scrivi(z, Rect2(l + 9, 28, r.size.x - l - 14, 18), chi, 14, Color(Stile.CREMA, 0.7), "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 9)
	# barra PF
	var y := l + 12
	var bw := r.size.x - 14
	z.draw_style_box(Stile.scatola(Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), 0, 5), Rect2(7, y, bw, 18))
	z.draw_style_box(Stile.scatola(Color("c8281c"), Color(0, 0, 0, 0), 0, 5), Rect2(7, y, bw * clampf(float(maxi(0, e.hp)) / maxi(1, e.max_hp()), 0, 1), 18))
	Stile.scrivi(z, Rect2(7, y - 1, bw, 20), "%s%d su %d PF" % ["KO   " if e.ko and in_batt() else "", maxi(0, e.hp), e.max_hp()], 15, Color.WHITE, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 9)
	var car := [["Des", e.base("des") + e.st.des, Color("8fdc84")], ["Att", e.base("att") + e.st.att, Color("dfe4ea")], ["Dif", e.base("dif") + e.st.dif, Color("ffd07a")]]
	if l < 92:
		# riquadri stretti: le caratteristiche vanno sotto la barra
		var w3 := (r.size.x - 10) / 3
		for k in 3: if r.size.y - y - 22 > 15: Stile.scrivi(z, Rect2(5 + k * w3, y + 21, w3, 18), "%s %d" % [car[k][0], car[k][1]], 15, car[k][2], "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 9)
	elif r.size.x - l > 60:
		var yy := 47.0
		for q in car:
			if yy + 16 > l + 6: break
			Stile.scrivi(z, Rect2(l + 9, yy, r.size.x - l - 12, 17), "%s %d" % [q[0], q[1]], 15, q[2])
			yy += 16

func _quanti_ia() -> int:
	var n := 0
	for k in p.eroi.size():
		if p.posto(k) == "ia": n += 1
	return n

func _bottini() -> void:
	svuota(bottini)
	var e: Eroe = p.eroi[visto]
	var h := bottini.size.y - 8
	var w := h * 480 / 672
	var l := e.bottini
	var usa := {}
	if not req.is_empty() and (req.chi == e.i or req.chi < 0):
		for k in req.opz.size():
			if req.opz[k].get("b") is Dictionary: usa[req.opz[k].b] = k
	if l.is_empty():
		var z := Control.new()
		z.size = bottini.size
		z.mouse_filter = MOUSE_FILTER_IGNORE
		z.draw.connect(func(): Stile.scrivi(z, Rect2(10, 0, z.size.x - 20, z.size.y), "%s non ha bottini" % e.nome, 17, Color(Stile.CREMA, 0.5), "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))
		bottini.add_child(z)
		return
	var passo := minf(w + 8, (bottini.size.x - 12 - w) / maxf(1, l.size() - 1))
	for k in l.size():
		var t := Tessera.new("bottino")
		t.bott = l[k]
		t.position = Vector2(8 + k * passo, 4)
		t.size = Vector2(w, h)
		t.consiglio = usa.has(l[k])
		t.premuta.connect(func(_t): _zoom_bottino(l[k], usa.get(l[k], -1)))
		bottini.add_child(t)

func _zoom_bottino(b: Dictionary, op: int) -> void:
	var s := _schermata()
	var h := minf(size.y - 200, 620)
	var t := Tessera.new("bottino")
	t.bott = b
	t.size = Vector2(h * 480 / 672, h)
	t.position = Vector2((size.x - t.size.x) / 2, 40)
	t.premuta.connect(func(_t): s.queue_free())
	s.add_child(t)
	if op >= 0:
		var u := Tessera.new("oro", req.opz[op].testo)
		u.dim = 26
		u.size = Vector2(460, 84)
		u.position = Vector2((size.x - 460) / 2, 56 + h)
		var n: int = req.n
		u.premuta.connect(func(_t):
			s.queue_free()
			if not req.is_empty() and req.n == n: rispondi([op]))
		s.add_child(u)

func _schermata(chiudi := true) -> Control:
	var s := Control.new()
	s.set_anchors_preset(PRESET_FULL_RECT)
	s.mouse_filter = MOUSE_FILTER_STOP
	s.draw.connect(func(): s.draw_rect(Rect2(Vector2.ZERO, s.size), Color(0.02, 0.06, 0.07, 0.82)))
	if chiudi: s.gui_input.connect(func(e):
		if e is InputEventMouseButton and not e.pressed and e.button_index == MOUSE_BUTTON_LEFT: s.queue_free())
	add_child(s)
	return s

# ------------------------------------------------------------------ schede informative
func scheda_dado(g: String, n: int) -> void:
	var s := _schermata()
	var c := Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.set_anchors_preset(PRESET_FULL_RECT)
	s.add_child(c)
	c.draw.connect(func():
		var d: Dictionary = Dati.GEARLOC[g]
		var w := minf(size.x - 60, 860)
		var viste := []
		for i in 6:
			var f := Dati.faccia(g, n, i)
			var trovato := false
			for v in viste:
				if v[0] == f:
					v[2] += 1
					trovato = true
			if not trovato: viste.append([f, i, 1])
		var h := 190 + viste.size() * 78
		var r := Rect2((size.x - w) / 2, (size.y - h) / 2, w, h)
		Stile.foglio(c, r)
		Stile.targa(c, Rect2(r.position.x + 30, r.position.y + 22, 500, 88), d.ab[n][0], 34)
		var prof := ""
		for q in d.prof:
			if n in d.prof[q][1]: prof = q
		var pre: Array = d.ab[n][2].map(func(x): return d.ab[x][0])
		var tt: String = {"cons": "Consumabile: si usa e torna fuori dalla plancia.", "inizio": "Ce l'hai dall'inizio.", "stella": "Si può imparare subito."}.get(d.ab[n][3], "")
		if pre.size() > 0: tt = "Richiede: " + " o ".join(pre) + "."
		Stile.scrivi(c, Rect2(r.position.x + 550, r.position.y + 26, w - 590, 80), "%s\n%s" % [prof, tt], 20, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		var y := r.position.y + 128
		for v in viste:
			Stile.faccia_in(c, Stile.faccia_ab(g, n, v[1]), Rect2(r.position.x + 40, y, 66, 66))
			Stile.scrivi(c, Rect2(r.position.x + 112, y, 60, 66), "x%d" % v[2], 26, Stile.INCHIOSTRO2, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
			Stile.scrivi(c, Rect2(r.position.x + 182, y, w - 220, 68), Dati.testo_faccia(g, n, v[1]), 20, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
			y += 78
		Stile.scrivi(c, Rect2(r.position.x, r.end.y - 42, w, 28), "Tocca per chiudere", 16, Stile.INCHIOSTRO2, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))

func scheda_unita(u: Unita) -> void:
	if u.e:
		visto = u.e.i
		aggiorna()
		return
	if u.coperto:
		nota_volante("Un nemico nella nebbia: non si sa chi sia.")
		return
	var s := _schermata()
	var c := Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.set_anchors_preset(PRESET_FULL_RECT)
	s.add_child(c)
	c.draw.connect(func():
		var w := minf(size.x - 60, 980)
		var h := 480.0
		var r := Rect2((size.x - w) / 2, (size.y - h) / 2, w, h)
		Stile.foglio(c, r)
		c.draw_texture_rect(tav._texture_u(u), Rect2(r.position.x + 30, r.position.y + 50, 370, 370), false)
		var x := r.position.x + 420
		var ww := w - 460
		Stile.scrivi(c, Rect2(x, r.position.y + 30, ww, 46), u.nome, 34, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		var t := "PF %d su %d.   Dadi Attacco %d.   Dadi Difesa %d.   %s." % [u.hp, u.hpmax, p.batt.dadi_att(u) if p.batt and not u.inerte else 0, u.dif, "A distanza" if u.forma == "d" else "In mischia"]
		if u.di_chi: t += "\nLa lupa di Duster: gioca un suo turno dopo aver tirato il proprio dado Iniziativa, e attacca con %d dadi." % u.di_chi.lupa_att()
		elif u.lato == "x": t = "Un ostacolo: occupa la posizione." + (" %d PF." % u.hp if u.hpmax > 0 else " Non si può distruggere.")
		elif not u.b.is_empty():
			if u.b.get("arm", false): t += "\nCorazza: i suoi dadi Difesa restano da un turno all'altro."
			var m := str(u.b.mira)
			t += "\nBersaglio: %s." % ({"w": "il Gearloc più debole", "f": "il Gearloc più forte"}.get(m, "fino a %s Gearloc diversi" % m))
			for a in u.b.ab: t += "\n%s%s: %s" % [Dati.ABILITA[a[0]][0].replace("#", str(a[1])), " (con %d Ossa)" % a[2] if a[2] > 0 else "", Dati.ABILITA[a[0]][1].replace("#", str(a[1]))]
			if u.tiranno:
				for q in Dati.TIRANNI[p.tiranno].facce: t += "\nDado del Tiranno, %s: %s" % Dati.TIRANNI[p.tiranno].facce[q]
		if not u.eff.is_empty(): t += "\nEffetti: " + ", ".join(u.eff.keys().map(func(k): return Dati.EFFETTI.get(k, k))) + "."
		Stile.scrivi(c, Rect2(x, r.position.y + 84, ww, h - 130), t, 22, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0))

func scheda_tiranno() -> void:
	var s := _schermata()
	var c := Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.set_anchors_preset(PRESET_FULL_RECT)
	s.add_child(c)
	c.draw.connect(func(): Gioco.disegna_tiranno(c, Rect2(Vector2.ZERO, size), p.tiranno))

static func disegna_tiranno(c: Control, a: Rect2, id: String) -> void:
	var t: Dictionary = Dati.TIRANNI[id]
	var h := minf(a.size.y - 60, 700)
	var w := h * 750 / 1050
	var r := Rect2(a.position.x + (a.size.x - w * 2 - 24) / 2, a.position.y + (a.size.y - h) / 2, w, h)
	var k := w / 750.0
	c.draw_texture_rect(Stile.tex("carte/tiranno_%s.webp" % id), r, false)
	Stile.scrivi(c, Rect2(r.position + Vector2(60, 34) * k, Vector2(630, 78) * k), t.nome, int(74 * k), Color("1a2c6a"), "insegna", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
	Stile.scrivi(c, Rect2(r.position + Vector2(110, 122) * k, Vector2(540, 310) * k), t.storia, int(36 * k), Color("16222c"), "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.3)
	r.position.x += w + 24
	c.draw_texture_rect(Stile.tex("carte/scelta.webp"), r, false)
	var y := r.position.y + 34 * k
	Stile.scrivi(c, Rect2(r.position.x + 50 * k, y, 650 * k, 70 * k), t.titolo, int(50 * k), Stile.INCHIOSTRO, "insegna", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
	y += 84 * k
	var n := Dati.nemico(id)
	var tt := "%s\nServono %d Progressi entro il giorno %d.\n" % [t.regole, t.prog, t.giorni]
	for x in n.ab: tt += "\n%s%s: %s" % [Dati.ABILITA[x[0]][0].replace("#", str(x[1])), " (con %d Ossa)" % x[2] if x[2] > 0 else "", Dati.ABILITA[x[0]][1].replace("#", str(x[1]))]
	var ha := (640 if id != "nobulous" else 430) * k
	Stile.scrivi(c, Rect2(r.position.x + 50 * k, y, 650 * k, ha), tt, int(33 * k), Stile.INCHIOSTRO)
	y += ha + 10 * k
	var facce := []
	for q in t.facce: facce.append([id + "_" + q, t.facce[q]])
	if id == "nobulous":
		for q in Dati.FACCE_ABOM: facce.append(["abominio_" + q, Dati.FACCE_ABOM[q]])
	var pz := minf(112.0, (r.end.y - 20 * k - y) / k / facce.size())
	for q in facce:
		Stile.faccia_in(c, Stile.faccia(q[0]), Rect2(r.position.x + 50 * k, y, (pz - 12) * k, (pz - 12) * k))
		Stile.scrivi(c, Rect2(r.position.x + (62 + pz) * k, y, (650 - pz) * k, (pz - 10) * k), "%s: %s" % q[1], int(30 * k), Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		y += pz * k

func apri_diario() -> void:
	var s := _schermata()
	var c := Control.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_IGNORE
	s.add_child(c)
	var pag := [0]
	var righe := int((size.y - 210) / 27) * 2
	var tot := maxi(1, ceili(p.diario.size() / float(righe)))
	c.draw.connect(func():
		var r := Rect2(30, 20, size.x - 60, size.y - 100)
		Stile.foglio(c, r)
		Stile.targa(c, Rect2(size.x / 2 - 220, 30, 440, 80), "Diario", 34)
		var fine: int = p.diario.size() - pag[0] * righe
		var da := maxi(0, fine - righe)
		for k in range(da, fine):
			var j := k - da
			var cw := (r.size.x - 80) / 2
			var x: Dictionary = p.diario[k]
			Stile.scrivi(c, Rect2(r.position.x + 40 + (j / (righe / 2)) * cw, r.position.y + 100 + (j % (righe / 2)) * 27, cw - 20, 25), x.t, 17, (Stile.colore(x.c).darkened(0.55) if x.c != "" else Stile.INCHIOSTRO), "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 9))
	for b in [["Prima", 1, -260], ["Dopo", -1, 60]]:
		var t := Tessera.new("legno", b[0])
		t.size = Vector2(200, 56)
		t.position = Vector2(size.x / 2 + b[2], size.y - 70)
		t.premuta.connect(func(_t):
			pag[0] = clampi(pag[0] + b[1], 0, tot - 1)
			c.queue_redraw())
		s.add_child(t)

# ------------------------------------------------------------------ menu di gioco
func _apri_menu() -> void:
	var s := _schermata()
	var f := Control.new()
	f.mouse_filter = MOUSE_FILTER_STOP
	f.size = Vector2(620, 620)
	f.position = (size - f.size) / 2
	f.draw.connect(func():
		Stile.foglio(f, Rect2(Vector2.ZERO, f.size))
		Stile.targa(f, Rect2(110, 20, 400, 84), "Menu", 34))
	s.add_child(f)
	var voci := [["Continua", func(): pass], ["Velocità: x%d" % int(vel), func():
		_cambia_vel()
		_apri_menu()], ["Suoni: %s" % ("accesi" if Suoni.acceso else "spenti"), func():
		Suoni.acceso = not Suoni.acceso
		_apri_menu()], ["Schermo intero", func():
		if rete and rete.web: rete.schermo_intero()
		else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_WINDOWED)]]
	if rete and rete.codice != "" and ospite_posto < 0: voci.append(["Codice QR della stanza", func(): mostra_stanza()])
	if cfg.get("tutorial", false) or guida: voci.append(["Suggerimenti: %s" % ("accesi" if guida else "spenti"), func():
		guida = null if guida else Guida.new()])
	voci.append(["Salva ed esci", func(): uscita.emit("menu")])
	for k in voci.size():
		var t := Tessera.new("legno" if k < voci.size() - 1 else "rosso", voci[k][0])
		t.size = Vector2(440, 58)
		t.position = Vector2(90, 122 + k * 67)
		t.premuta.connect(func(_t):
			s.queue_free()
			voci[k][1].call())
		f.add_child(t)

func mostra_stanza() -> void:
	var s := _schermata()
	Stanza.disegna(s, rete, self)

# ------------------------------------------------------------------ domande
func domanda(r: Dictionary) -> Array:
	if chiuso: return []
	if ospite_posto >= 0: return await _domanda_ospite(r)
	req = r
	scelti = []
	voti = {}
	sotto_menu = ""
	visto = r.chi if r.chi >= 0 else p.capo()
	if r.chiave == "bersaglio" and pre_bers >= 0:
		for k in r.opz.size():
			if r.opz[k].get("u", -1) == pre_bers:
				pre_bers = -1
				req = {}
				return [k]
	pre_bers = -1
	in_scena = not in_batt()
	aggiorna()
	pubblica()
	if guida and not replay: await guida.su("d:" + r.chiave, r, self)
	if chiuso: return []
	_mostra_domanda()
	var ris: Array = await _risposta
	req = {}
	voti = {}
	tav.evidenzia({})
	plancia.luci = {}
	plancia.scelti = {}
	plancia.consigli = {}
	plancia.queue_redraw()
	svuota(barra)
	svuota(scena)
	if not chiuso:
		call_deferred("salva")
		_barra_quieta()
	return ris

func _domanda_ospite(r: Dictionary) -> Array:
	if reg_casa.size() > r.n: return reg_casa[r.n]
	req = r
	scelti = []
	voti = {}
	sotto_menu = ""
	visto = r.chi if r.chi >= 0 else ospite_posto
	in_scena = not in_batt()
	aggiorna()
	_mostra_domanda()
	while reg_casa.size() <= r.n and not chiuso:
		var ris: Array = await _risposta
		if chiuso: return []
		if reg_casa.size() > r.n: break
		if ris.is_empty() and r.min > 0: continue
		if r.chi == ospite_posto or r.chi < 0:
			rete.atto(ospite_posto, "r", JSON.stringify({"n": r.n, "ris": ris}))
			req = {}
			_attendi("Risposta inviata" if r.chi >= 0 else "Voto inviato: aspettiamo gli altri")
			while reg_casa.size() <= r.n and not chiuso: await get_tree().create_timer(0.15).timeout
	req = {}
	tav.evidenzia({})
	plancia.luci = {}
	plancia.scelti = {}
	svuota(barra)
	svuota(scena)
	return reg_casa[r.n] if reg_casa.size() > r.n else []

## arriva il registro aggiornato di chi ospita
func registro_da_casa(l: Array) -> void:
	reg_casa = l
	if not req.is_empty() and reg_casa.size() > req.n: _risposta.emit([])

func _attendi(t: String) -> void:
	var c := scena if in_scena else barra
	svuota(c)
	var q := Control.new()
	q.size = c.size
	q.mouse_filter = MOUSE_FILTER_IGNORE
	q.draw.connect(func():
		var r := Rect2(c.size.x / 2 - 330, c.size.y / 2 - 60, 660, 120)
		Stile.foglio(q, r)
		Stile.scrivi(q, r.grow(-22), t, 30, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))
	c.add_child(q)

func rispondi(r: Array) -> void:
	if req.is_empty(): return
	if req.chi < 0 and _voto_diffuso() and ospite_posto < 0:
		_vota(-1, r[0] if r.size() > 0 else 0)
		return
	_risposta.emit(r)

# ---- votazioni: contano solo le persone; il computer dice la sua ma non vota
func votanti() -> Array:
	var l := []
	var qui := false
	for k in p.eroi.size():
		if p.posto(k) == "rete" and posti_rete.has(k): l.append(k)
		elif p.posto(k) == "qui": qui = true
	if qui: l.push_front(-1)
	return l
func _voto_diffuso() -> bool:
	return votanti().filter(func(k): return k >= 0).size() > 0
func _vota(chi: int, k: int) -> void:
	voti[chi] = k
	var v := votanti()
	if v.all(func(x): return voti.has(x)): _conta_voti()
	else:
		_mostra_domanda()
		pubblica()
func _conta_voti() -> void:
	var c := {}
	for x in voti: c[voti[x]] = c.get(voti[x], 0) + 1
	var mx: int = c.values().max()
	var primi := c.keys().filter(func(k): return c[k] == mx)
	var s: int = primi[0]
	if primi.size() > 1:
		# parità: decide il capo del Gruppo (il primo posto umano)
		var capo := p.capo()
		var vc: int = voti.get(capo if p.posto(capo) == "rete" else -1, primi[0])
		s = vc if vc in primi else primi[0]
	nota("Votazione: " + req.opz[s].testo)
	_risposta.emit([s])

## risposta arrivata da un telefono o da casa
func atto(posto: int, k: String, v: String) -> void:
	if k != "r" or req.is_empty(): return
	var d = JSON.parse_string(v)
	if not d is Dictionary or int(d.get("n", -1)) != req.n: return
	var ris := []
	for x in d.get("ris", []): ris.append(int(x))
	if req.chi >= 0:
		if req.chi == posto and p.posto(posto) == "rete": _risposta.emit(ris)
	elif p.posto(posto) == "rete" and ris.size() > 0 and ris[0] < req.opz.size(): _vota(posto, ris[0])

# ------------------------------------------------------------------ mostra la domanda
func _mostra_domanda() -> void:
	if req.is_empty() or chiuso: return
	var c := scena if in_scena else barra
	svuota(c)
	var mia: bool = req.chi < 0 or p.posto(req.chi) == "qui"
	if ospite_posto >= 0: mia = req.chi < 0 or req.chi == ospite_posto
	if not mia and p.posto(req.chi) == "rete" and not posti_rete.has(req.chi) and ospite_posto < 0: mia = true
	if not mia:
		var chi: String = posti_rete.get(req.chi, {}).get("nome", p.eroi[req.chi].nome)
		_attendi("Tocca a %s%s" % [p.eroi[req.chi].nome, " (%s)" % chi if chi != p.eroi[req.chi].nome else ""])
		if ospite_posto < 0:
			var z := Tessera.new("legno", "Rispondi da qui")
			z.size = Vector2(220, 46)
			z.position = Vector2(c.size.x - 236, c.size.y - 56)
			z.premuta.connect(func(_t):
				cfg.posti[req.chi] = "rete"
				_domanda_qui())
			c.add_child(z)
		tav.evidenzia({})
		return
	_domanda_qui()

func _domanda_qui() -> void:
	var c := scena if in_scena else barra
	svuota(c)
	if in_scena:
		if req.chiave == "incontro": _scena_incontro(req.x.inc, req.opz)
		else: _scena_scelte()
	else: _barra_scelte()
	_luci_plancia()
	_bottini()

func _tess(par: Control, tipo: String, r: Rect2, t: String, s := "", dati = null) -> Tessera:
	var z := Tessera.new(tipo, t, s)
	z.position = r.position
	z.size = r.size
	z.dati = dati
	par.add_child(z)
	return z

## griglia che riempie il riquadro senza scorrimento
static func griglia(r: Rect2, n: int, rap := 2.6, mx := Vector2(420, 130), sp := 10.0) -> Array:
	var best := [1, 0.0]
	for col in range(1, n + 1):
		var rig := ceili(n / float(col))
		var w := minf(mx.x, (r.size.x - sp * (col - 1)) / col)
		var h := minf(mx.y, (r.size.y - sp * (rig - 1)) / rig)
		var a := minf(w, h * rap) * minf(h, w / rap)
		if a > best[1] + 1: best = [col, a]
	var c: int = best[0]
	var rg := ceili(n / float(c))
	var w2 := minf(mx.x, (r.size.x - sp * (c - 1)) / c)
	var h2 := minf(mx.y, (r.size.y - sp * (rg - 1)) / rg)
	var l := []
	var y0 := r.position.y + (r.size.y - rg * h2 - (rg - 1) * sp) / 2
	for k in n:
		var inr := mini(c, n - (k / c) * c)
		var x0 := r.position.x + (r.size.x - inr * w2 - (inr - 1) * sp) / 2
		l.append(Rect2(x0 + (k % c) * (w2 + sp), y0 + (k / c) * (h2 + sp), w2, h2))
	return l

func _pannello_barra() -> Control:
	var c := Control.new()
	c.size = barra.size
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.10, 0.05, 0.02, 0.9))
		c.draw_rect(Rect2(0, 0, c.size.x, 3), Color(Stile.ORO, 0.7)))
	barra.add_child(c)
	return c

func _vesti(z: Tessera, o: Dictionary, k: int) -> void:
	z.dati = k
	if o.get("b") is Dictionary: z.bott = o.b
	if o.has("u") and in_batt():
		for u in p.batt.unita:
			if u.id == o.u: z.tx = tav._texture_u(u)
	if o.has("eroe") and o.eroe is int: z.tx = Stile.eroe_tex(p.eroi[o.eroe].id)
	if o.has("nem"): z.tx = Stile.nemico_tex(o.nem)
	if o.has("n") and req.chi >= 0 and not o.has("a") and o.n is int and o.n > 0 and o.n <= 16:
		var fi := Plancia.mostra(p.eroi[req.chi], o.n)
		if req.chiave == "canzoni": fi = {"nuova": 0, "attacco": 0, "avanza": clampi(o.s.v, 0, 4) if o.has("s") else 0, "pausa": 5}.get(o.get("c", ""), clampi(o.s.v - 1, 0, 5) if o.has("s") and o.s.v > 0 else 5)
		z.facce = [Stile.faccia_ab(p.eroi[req.chi].id, o.n, fi)]
	if o.has("premi") and o.premi is Dictionary: z.premi = o.premi

func _barra_scelte() -> void:
	var c := _pannello_barra()
	var r := req
	var e: Eroe = p.eroi[r.chi] if r.chi >= 0 else null
	var tit: String = r.titolo
	var W := barra.size.x
	var H := barra.size.y
	c.draw.connect(func():
		Stile.scrivi(c, Rect2(14, 6, W * 0.62, 30), tit, 23, Stile.ORO, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5)
		var t: String = r.testo
		if t == "" and r.chiave == "turno": t = "Destrezza %d.  Tocca un cerchio verde per muoverti, un nemico per attaccarlo." % e.dex
		elif t == "" and r.chiave == "dadi": t = "Ogni dado costa 1 Destrezza. Tocca i dadi qui o sulla plancia."
		elif t == "" and r.chiave == "risolvi": t = "Tocca un dado per usarlo."
		Stile.scrivi(c, Rect2(W * 0.63, 6, W * 0.36, 32), t, 16, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_RIGHT, 0.5, 11))
	var area := Rect2(12, 42, W - 24, H - 52)
	var ev := {}
	var voci := []            # [indice o -1, tipo, titolo, sotto, extra]
	match r.chiave:
		"dadi":
			_barra_dadi(area)
			return
		"turno", "risolvi":
			_barra_turno(area)
			return
	for k in r.opz.size():
		var o: Dictionary = r.opz[k]
		if o.has("pos"): ev[o.pos] = Color("7dff8a")
		elif o.has("u"):
			for u in p.batt.unita:
				if u.id == o.u: ev[u.pos] = Color("ff6a4a") if u.lato == "n" else Color("7dff8a")
		if o.has("pos") and r.opz.size() > 6 and not o.has("a"): continue
		voci.append(k)
	tav.evidenzia(ev)
	if r.max > 1:
		_multi(barra, area, voci)
		return
	if r.opz.size() > 0 and r.opz[0].get("b") is Dictionary and voci.size() <= 8:
		_file_bottini(barra, area, voci)
		return
	var g := griglia(area, maxi(1, voci.size()), 2.7, Vector2(400, 128))
	for j in voci.size():
		var o: Dictionary = r.opz[voci[j]]
		var z := _tess(barra, "legno", g[j], o.testo, o.get("sotto", ""))
		_vesti(z, o, voci[j])
		z.dim = 20
		z.voti = _voti_di(voci[j])
		z.premuta.connect(func(t): rispondi([t.dati]))
	if voci.is_empty(): c.draw.connect(func(): Stile.scrivi(c, area, "Tocca una posizione illuminata sul tappeto.", 24, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))

func _voti_di(k: int) -> Array:
	var l := []
	for x in voti:
		if voti[x] == k: l.append(p.eroi[x].id if x >= 0 else p.eroi[p.capo()].id)
	return l

func _file_bottini(par: Control, area: Rect2, voci: Array) -> void:
	var g := griglia(area, voci.size(), 0.72, Vector2(330, 470), 14)
	for j in voci.size():
		var o: Dictionary = req.opz[voci[j]]
		if not o.get("b") is Dictionary:
			var z0 := _tess(par, "legno", Rect2(g[j].get_center() - Vector2(100, 40), Vector2(200, 80)), o.testo, "", voci[j])
			z0.premuta.connect(func(t): rispondi([t.dati]))
			continue
		var z := _tess(par, "bottino", g[j], o.testo, "", voci[j])
		z.bott = o.b
		z.premuta.connect(func(t): rispondi([t.dati]))

func _multi(par: Control, area: Rect2, voci: Array) -> void:
	var g := griglia(Rect2(area.position, Vector2(area.size.x - 190, area.size.y)), voci.size(), 1.0 if req.opz[0].has("d") else 2.4, Vector2(300, 110))
	for j in voci.size():
		var o: Dictionary = req.opz[voci[j]]
		var fa := _faccia_opz(o)
		var z := _tess(par, "dado" if fa.size() > 0 else "legno", g[j], o.testo, o.get("sotto", ""), voci[j])
		if fa.size() > 0: z.facce = [fa]
		z.sel = voci[j] in scelti
		z.premuta.connect(func(t):
			if t.dati in scelti: scelti.erase(t.dati)
			elif scelti.size() < req.max: scelti.append(t.dati)
			elif req.max == 1: scelti = [t.dati]
			_domanda_qui())
	var f := _tess(par, "oro", Rect2(area.end.x - 176, area.position.y + 6, 176, minf(110, area.size.y - 12)), "Conferma", "%d scelti" % scelti.size())
	f.attiva = scelti.size() >= req.min
	f.premuta.connect(func(_t): rispondi(scelti.duplicate()))

func _facce_attacco() -> Array:
	var l := []
	for d in p.batt.tiro:
		if d.t == "att" and d.v > 0 and not d.usato: l.append(Stile.faccia("att%d" % d.v))
	return l.slice(0, 6)

func _faccia_opz(o: Dictionary) -> Array:
	if o.has("d") and o.d is int and p.batt and o.d < p.batt.tiro.size() and req.chi >= 0:
		var q := Stile.dado(p.batt.tiro[o.d], p.eroi[req.chi].id)
		return q[0][q[1]]
	return []

# ---- scelta dei dadi da tirare
func _barra_dadi(area: Rect2) -> void:
	var o: Array = req.opz
	var e: Eroe = p.eroi[req.chi]
	var a := Rect2(area.position, Vector2(area.size.x - 214, area.size.y))
	var g := griglia(a, o.size(), 0.82, Vector2(112, 138), 8)
	for k in o.size():
		var t = "Attacco" if o[k].t == "att" else ("Difesa" if o[k].t == "dif" else o[k].testo)
		var z := _tess(barra, "dado", g[k], t, "", k)
		z.dim = 16
		z.facce = [Stile.faccia("att2") if o[k].t == "att" else (Stile.faccia("dif2") if o[k].t == "dif" else Stile.faccia_ab(e.id, o[k].n, Plancia.mostra(e, o[k].n)))]
		z.sel = k in scelti
		z.attiva = z.sel or scelti.size() < req.max
		z.premuta.connect(func(t2): _alterna(t2.dati))
	var f := _tess(barra, "oro", Rect2(area.end.x - 204, area.position.y + 4, 204, area.size.y * 0.62), "Tira!", "%d dadi scelti su %d" % [scelti.size(), req.max])
	f.dim = 30
	f.name = "tira"
	f.premuta.connect(func(_t): rispondi(scelti.duplicate()))
	var w := _tess(barra, "legno", Rect2(area.end.x - 204, area.position.y + 10 + area.size.y * 0.62, 204, area.size.y * 0.38 - 12), "Togli tutti")
	w.dim = 17
	w.attiva = scelti.size() > 0
	w.premuta.connect(func(_t):
		scelti = []
		_domanda_qui())
	if req.x.get("bers", -1) >= 0:
		for u in p.batt.unita:
			if u.id == req.x.bers: tav.evidenzia({u.pos: Color("ff6a4a")})

func _alterna(k: int) -> void:
	if k in scelti: scelti.erase(k)
	elif scelti.size() < req.max: scelti.append(k)
	_domanda_qui()

# ---- turno: prima e dopo il tiro
func _barra_turno(area: Rect2) -> void:
	var o: Array = req.opz
	var ev := {}
	var gruppi := {"d": {}, "bp": [], "bott": [], "altro": []}
	for k in o.size():
		if o[k].has("pos") and o[k].get("a", "") == "muovi": ev[o[k].pos] = Color("7dff8a")
		elif o[k].get("a", "") == "dado":
			if not gruppi.d.has(o[k].d): gruppi.d[o[k].d] = []
			gruppi.d[o[k].d].append(k)
		elif o[k].get("a", "") in ["bp", "est"]: gruppi.bp.append(k)
		elif o[k].get("b") is Dictionary: gruppi.bott.append(k)
		else: gruppi.altro.append(k)
	tav.evidenzia(ev)
	var voci := []
	if sotto_menu == "bp": voci = gruppi.bp.duplicate()
	elif sotto_menu == "bott": voci = gruppi.bott.duplicate()
	elif sotto_menu.begins_with("d"): voci = gruppi.d.get(int(sotto_menu.substr(1)), []).duplicate()
	var l := []       # {"t","s","tipo","az","tx","fa"}
	if voci.size() > 0:
		for k in voci: l.append({"t": o[k].testo, "s": o[k].get("sotto", ""), "k": k, "fa": _faccia_opz(o[k])})
		l.append({"t": "Indietro", "s": "", "menu": ""})
	else:
		sotto_menu = ""
		for k in gruppi.altro:
			var a: String = o[k].get("a", "")
			if a == "fine": continue
			l.append({"t": o[k].testo, "s": o[k].get("sotto", ""), "k": k, "tipo": "oro" if a in ["lancia", "attacco"] else "legno", "fa": Stile.faccia("att2") if a == "lancia" else [], "fas": _facce_attacco() if a == "attacco" else []})
		if req.chiave == "risolvi" and p.batt:
			for d in p.batt.tiro.size():
				if not gruppi.d.has(d): continue
				var ks: Array = gruppi.d[d]
				if ks.size() == 1: l.append({"t": o[ks[0]].testo, "s": o[ks[0]].get("sotto", ""), "k": ks[0], "fa": _faccia_opz(o[ks[0]])})
				else: l.append({"t": o[ks[0]].testo.split(":")[0], "s": "%d modi di usarlo" % ks.size(), "menu": "d%d" % d, "fa": _faccia_opz(o[ks[0]])})
		if gruppi.bp.size() == 1: l.append({"t": o[gruppi.bp[0]].testo, "s": o[gruppi.bp[0]].get("sotto", ""), "k": gruppi.bp[0], "fa": Stile.faccia("att0")})
		elif gruppi.bp.size() > 1: l.append({"t": "Piano di riserva", "s": "%d possibilità con %d Ossa" % [gruppi.bp.size(), p.eroi[req.chi].ossa()], "menu": "bp", "fa": Stile.faccia("att0")})
		if gruppi.bott.size() == 1: l.append({"t": o[gruppi.bott[0]].testo, "s": o[gruppi.bott[0]].get("sotto", ""), "k": gruppi.bott[0], "tx": Stile.icona("bottino")})
		elif gruppi.bott.size() > 1: l.append({"t": "Bottini", "s": "Tocca le carte sotto la plancia, o qui", "menu": "bott"})
	var fine := -1
	for k in o.size():
		if o[k].get("a", "") == "fine": fine = k
	var ar := area
	if fine >= 0:
		ar.size.x -= 150
		var f := _tess(barra, "rosso", Rect2(area.end.x - 140, area.position.y + 4, 140, area.size.y - 8), "Fine turno", "", fine)
		f.name = "fine"
		f.premuta.connect(func(t): rispondi([t.dati]))
	if l.is_empty(): return
	var g := griglia(ar, l.size(), 2.6, Vector2(400, 128), 8)
	for j in l.size():
		var x: Dictionary = l[j]
		var z := _tess(barra, x.get("tipo", "legno"), g[j], x.t, x.s, x.get("k", -1))
		z.dim = 20
		if x.get("fa", []).size() > 0: z.facce = [x.fa]
		if x.get("fas", []).size() > 0: z.facce = x.fas
		if x.get("tx"): z.tx = x.tx
		if x.has("menu"): z.premuta.connect(func(_t):
			sotto_menu = x.menu
			_domanda_qui())
		else: z.premuta.connect(func(t): rispondi([t.dati]))

func _luci_plancia() -> void:
	plancia.luci = {}
	plancia.scelti = {}
	if req.is_empty() or req.chi != visto:
		plancia.queue_redraw()
		return
	for k in req.opz.size():
		var o: Dictionary = req.opz[k]
		var c = null
		if req.chiave == "dadi": c = o.t if o.t != "ab" else o.n
		elif req.chiave == "addestra": c = o.n if o.has("n") else o.s
		elif o.get("a", "") in ["bp"]: c = "bp"
		elif req.chiave in ["consumabile", "recupera_dado"] and o.has("n"): c = o.n
		if c != null:
			plancia.luci[c] = k
			if k in scelti: plancia.scelti[c] = plancia.scelti.get(c, 0) + 1
	plancia.queue_redraw()

func _tocco_plancia(k) -> void:
	var e: Eroe = p.eroi[visto]
	if not req.is_empty() and plancia.luci.has(k):
		if req.chiave == "dadi":
			# scorre i dadi uguali: prima li aggiunge, poi li toglie
			var ug := []
			for j in req.opz.size():
				var o: Dictionary = req.opz[j]
				if (o.t if o.t != "ab" else o.n) == k: ug.append(j)
			for j in ug:
				if not j in scelti and scelti.size() < req.max:
					_alterna(j)
					return
			for j in ug: scelti.erase(j)
			_domanda_qui()
			return
		if k is String and k == "bp":
			sotto_menu = "bp"
			_domanda_qui()
			return
		rispondi([plancia.luci[k]])
		return
	if k is int: scheda_dado(e.id, k)
	elif k is String and k == "bp": Regole.apri(self, "riserva")
	else: Regole.apri(self, "plancia")

func _tocco3d(che: String, v: int) -> void:
	if p == null or p.batt == null: return
	var u: Unita = null
	if che == "u":
		for x in p.batt.unita:
			if x.id == v: u = x
	var mio: bool = not req.is_empty() and barra.get_child_count() > 0 and (req.chi < 0 or p.posto(req.chi) != "ia")
	if ospite_posto >= 0 and not req.is_empty() and req.chi != ospite_posto and req.chi >= 0: mio = false
	if mio:
		for k in req.opz.size():
			var o: Dictionary = req.opz[k]
			if u and (o.get("u", -1) == u.id or (o.has("eroe") and u.e and o.eroe == u.e.i)) and o.get("a", "") in ["", "attacco", "esegui"]:
				rispondi([k])
				return
			var q := v if che == "pos" else (u.pos if u else -1)
			if o.get("pos", -2) == q:
				rispondi([k])
				return
		if u and req.chiave == "turno" and u.lato == "n":
			var t := TurnoEroe.new(p.batt, p.eroi[req.chi])
			if u in t.bersagli():
				for k in req.opz.size():
					if req.opz[k].get("a", "") == "lancia":
						pre_bers = u.id
						rispondi([k])
						return
	if u: scheda_unita(u)

# ------------------------------------------------------------------ scene fuori dalla battaglia
func _scena_incontro(k: String, opz: Array) -> void:
	svuota(scena)
	var W := scena.size.x
	var H := scena.size.y
	var d: Dictionary = Incontri.D[k]
	var ch := minf(H - 40, (W * 0.36) * 1050 / 750)
	var cw := ch * 750 / 1050
	var c := Control.new()
	c.size = scena.size
	c.mouse_filter = MOUSE_FILTER_IGNORE
	scena.add_child(c)
	var r := Rect2(24, (H - ch) / 2, cw, ch)
	c.draw.connect(func():
		var z := cw / 750.0
		c.draw_texture_rect(Stile.tex("carte/incontro.webp"), r, false)
		Stile.scrivi(c, Rect2(r.position + Vector2(112, 195) * z, Vector2(526, 110) * z), d.n, int(52 * z), Stile.INCHIOSTRO, "insegna", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 10)
		var piu := 0.0
		if d.get("g", {}).size() > 0: piu = 86.0
		Stile.scrivi(c, Rect2(r.position + Vector2(118, 320) * z, Vector2(514, 560 - piu) * z), d.s, int(38 * z), Color("1c1c1c"), "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.1, 10)
		if piu > 0:
			Stile.scrivi(c, Rect2(r.position + Vector2(118, 786) * z, Vector2(514, 30) * z), "Ricompensa, qualunque scelta", int(24 * z), Stile.INCHIOSTRO2, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 8)
			Tessera.disegna_premi(c, Rect2(r.position + Vector2(130, 820) * z, Vector2(500, 62) * z), d.g)
		if opz.size() > 0 and _voto_diffuso(): Stile.scrivi(c, Rect2(r.end.x + 20, 6, W - r.end.x - 40, 30), "Votate: ognuno dal suo telefono, il tavolo da qui", 20, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))
	if opz.is_empty(): return
	var a := Rect2(r.end.x + 22, 40, W - r.end.x - 44, H - 60)
	var n := opz.size()
	var g := griglia(a, n, 1.25 if n > 1 else 0.9, Vector2(620, 470), 16)
	for j in n:
		var z := _tess(scena, "carta", g[j], opz[j].testo, opz[j].get("sotto", ""), j)
		z.batt = opz[j].batt
		z.premi = d.c[opz[j].j][3]
		z.dim = 21
		z.voti = _voti_di(j)
		z.name = "carta%d" % j
		z.premuta.connect(func(t): rispondi([t.dati]))

func _scena_scelte() -> void:
	var r := req
	var W := scena.size.x
	var H := scena.size.y
	var c := Control.new()
	c.size = scena.size
	c.mouse_filter = MOUSE_FILTER_IGNORE
	scena.add_child(c)
	var y := 20.0
	var t: String = r.titolo
	var tt: String = r.testo
	var e: Eroe = p.eroi[r.chi] if r.chi >= 0 else null
	var ht := 0.0 if tt == "" else Stile.alto(tt, W - 200, 20) + 12
	c.draw.connect(func():
		Stile.targa(c, Rect2(60, 16, W - 120, 92), t, 30)
		if e: c.draw_texture_rect(Stile.eroe_tex(e.id, e.piu), Rect2(24, 8, 108, 108), false)
		if ht > 0: Stile.scrivi(c, Rect2(100, 112, W - 200, ht), tt, 20, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.0, 12, Color(0, 0, 0, 0.5)))
	y = 122 + ht
	var a := Rect2(30, y, W - 60, H - y - 20)
	if r.x.has("tiro"):
		_scena_scasso(a)
		return
	var voci := range(r.opz.size())
	if r.max > 1:
		_multi(scena, a, voci)
		return
	if r.opz[0].get("b") is Dictionary and not r.chiave in ["recupero", "razzo"] and r.opz.size() <= 10:
		_file_bottini(scena, a, voci)
		return
	if r.x.get("b") is Dictionary:
		# a chi va un bottino: carta grande e ritratti
		var hh := minf(a.size.y, 520)
		var b := _tess(scena, "bottino", Rect2(a.position.x, a.position.y + (a.size.y - hh) / 2, hh * 480 / 672, hh), "")
		b.bott = r.x.b
		b.attiva = true
		a.position.x += hh * 480 / 672 + 30
		a.size.x -= hh * 480 / 672 + 30
	var rit: bool = r.opz[0].has("eroe") and r.opz.all(func(o): return o.has("eroe") and o.eroe is int)
	var pochi: bool = r.opz.size() <= 4
	var g := griglia(a, r.opz.size(), 0.85 if rit else 3.0, Vector2(230, 280) if rit else Vector2(620 if pochi else 480, 150 if pochi else 122), 14)
	for k in voci:
		var o: Dictionary = r.opz[k]
		var z := _tess(scena, "ritratto" if rit else "legno", g[k], o.testo, o.get("sotto", ""), k)
		_vesti(z, o, k)
		z.dim = 25 if pochi else 21
		z.voti = _voti_di(k)
		if r.chiave == "addestra" and o.has("n"):
			z.facce = []
			for i in 6: z.facce.append(Stile.faccia_ab(e.id, o.n, i))
		elif r.chiave == "addestra" and o.has("s"):
			z.stemma = [Color(Plancia.STX[o.s][2]), "+1"]
		if o.get("b") is Dictionary and z.tx == null: z.tx = Stile.icona("bottino" if not o.b.t else "tesoro")
		if o.get("a", "") == "fine": z.tipo = "rosso"
		z.premuta.connect(func(t2): rispondi([t2.dati]))

func _scena_scasso(a: Rect2) -> void:
	var r := req
	var c := Control.new()
	c.size = scena.size
	c.mouse_filter = MOUSE_FILTER_IGNORE
	scena.add_child(c)
	var n: int = r.x.tiro.size()
	var l := minf(170, (a.size.x - 260) / 3 - 20)
	var x0 := a.position.x + 240
	c.draw.connect(func():
		Stile.foglio(c, Rect2(a.position, Vector2(210, 260)))
		Stile.scrivi(c, Rect2(a.position + Vector2(20, 18), Vector2(170, 50)), "Serve", 28, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		Stile.scrivi(c, Rect2(a.position + Vector2(20, 64), Vector2(170, 100)), str(r.x.serve), 92, Stile.ROSSO, "dado", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		Stile.scrivi(c, Rect2(a.position + Vector2(20, 170), Vector2(170, 60)), Partita.NOMI_SERR[r.x.tipo], 34, Stile.INCHIOSTRO, "insegna", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		Stile.scrivi(c, Rect2(x0, a.position.y + 10, 160, 30), "Dado Intuito", 20, Stile.CREMA)
		Stile.faccia_in(c, Stile.faccia(r.x.intu), Rect2(x0, a.position.y + 44, 110, 110))
		Stile.scrivi(c, Rect2(x0 + 126, a.position.y + 44, a.size.x - 380, 110), {"rilancia": "Rilancia: puoi ritirare un dado Azione (e con lui l'Intuito).", "salva": "Salva: +1 a un dado Azione, che non si esaurisce se lo usi qui.", "converti": "Converti: un dado Azione cambia tipo e diventa quello giusto."}[r.x.intu], 22, Stile.CREMA, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.5))
	for q in n:
		var d: Dictionary = r.x.tiro[q]
		var op := -1
		for k in r.opz.size():
			if r.opz[k].get("q", -1) == q: op = k
		var z := _tess(scena, "dado", Rect2(x0 + q * (l + 22), a.position.y + 180, l, l * 1.32), r.opz[op].testo if op >= 0 else "%d %s" % [d.v, Partita.NOMI_SERR[d.k]], "", op)
		z.dim = 20
		var f := Stile.dado({"t": "scasso", "q": d.q, "v": d.v, "k": d.k})
		z.facce = [f[0][f[1]]]
		z.attiva = op >= 0
		if d.v > 3: z.numero = str(d.v)
		z.premuta.connect(func(t): rispondi([t.dati]))
	var no := _tess(scena, "legno", Rect2(x0, a.position.y + 210 + l * 1.32, 420, 76), "Lascia i dadi così", "Si usano per la serratura, se bastano", r.opz.size() - 1)
	no.premuta.connect(func(t): rispondi([t.dati]))

func _scena_ricompense(d: Dictionary) -> void:
	svuota(scena)
	var ok: bool = d.tot.values().any(func(x): return x > 0)
	var c := Control.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_STOP
	c.draw.connect(func():
		var r := Rect2(LW / 2 - 380, size.y / 2 - 170, 760, 340)
		Stile.foglio(c, r)
		Stile.targa(c, Rect2(r.position.x + 130, r.position.y + 20, 500, 96), "Ricompense" if ok else "Niente ricompense", 34)
		if ok: Tessera.disegna_premi(c, Rect2(r.position.x + 90, r.position.y + 140, 600, 84), d.tot)
		Stile.scrivi(c, Rect2(r.position.x + 50, r.position.y + 238, 660, 80), d.testo, 25, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.3))
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: _tocco_avanti.emit())
	velo.add_child(c)
	if ok: Suoni.fai("vittoria", 1.2)
	await _tempo_o_tocco(2.4)
	c.queue_free()

# ------------------------------------------------------------------ consiglio del computer
func _consiglia() -> void:
	if req.is_empty() or req.chi >= 0 and p.posto(req.chi) == "ia": return
	var c := scena if in_scena else barra
	var l := consiglio(req)
	if req.max > 1 or req.min == 0:
		scelti = l
		_domanda_qui()
		return
	if l.is_empty(): return
	var o: Dictionary = req.opz[l[0]]
	if o.has("pos"): tav.evidenzia({o.pos: Color("ffe27a")})
	nota_volante("Consiglio: " + o.testo)
	for z in c.get_children():
		if z is Tessera and z.dati is int and z.dati == l[0]: z.consiglio = true

func consiglio(r: Dictionary) -> Array:
	var ia: IA = p.ia
	if r.chiave in ["turno", "risolvi"] and r.chi >= 0 and p.batt:
		# prova il turno con il pianificatore e guarda la prima mossa
		pass
	return ia.decidi(r).filter(func(k): return k >= 0 and k < r.opz.size())

func nota_volante(t: String) -> void:
	var c := Control.new()
	c.mouse_filter = MOUSE_FILTER_IGNORE
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.draw.connect(func():
		var r := Rect2(LW / 2 - 330, 74, 660, 66)
		Stile.foglio(c, r)
		Stile.scrivi(c, r.grow(-12), t, 23, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))
	velo.add_child(c)
	await get_tree().create_timer(2.6).timeout
	if is_instance_valid(c): c.queue_free()

# ------------------------------------------------------------------ fine
func _schermo_fine(vinta: bool) -> void:
	Suoni.fai("vittoria" if vinta else "sconfitta")
	var s := _schermata(false)
	var c := Control.new()
	c.set_anchors_preset(PRESET_FULL_RECT)
	c.mouse_filter = MOUSE_FILTER_IGNORE
	s.add_child(c)
	c.draw.connect(func():
		Stile.pelle(c, Rect2(Vector2.ZERO, size))
		var r := Rect2(size.x / 2 - 560, 60, 1120, size.y - 210)
		Stile.foglio(c, r)
		Stile.targa(c, Rect2(size.x / 2 - 330, 78, 660, 116), "Avventura vinta!" if vinta else "Avventura persa", 46)
		c.draw_texture_rect(Stile.nemico_tex(p.tiranno), Rect2(r.position.x + 60, 220, 220, 220), false, Color(0.55, 0.5, 0.5) if vinta else Color.WHITE)
		Stile.scrivi(c, Rect2(r.position.x + 310, 220, 760, 110), ("%s è sconfitto al giorno %d. Daelore vi deve un favore." if vinta else "%s è ancora in piedi dopo il giorno %d. Tornate con più ossa... cioè, con meno.") % [Dati.TIRANNI[p.tiranno].nome, p.giorno], 26, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.3)
		Stile.scrivi(c, Rect2(r.position.x + 310, 330, 760, 90), "Progressi %d, Incontri riusciti %d, battaglie vinte %d su %d." % [p.progressi, p.completati.size(), p.stat.vinte, p.stat.battaglie], 22, Stile.INCHIOSTRO2)
		var w := (r.size.x - 80) / p.eroi.size()
		for e in p.eroi:
			var x: float = r.position.x + 40 + e.i * w
			c.draw_texture_rect(Stile.eroe_tex(e.id, e.piu), Rect2(x + w / 2 - 65, 450, 130, 130), false)
			Stile.scrivi(c, Rect2(x, 584, w, 34), e.nome, 26, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
			Stile.scrivi(c, Rect2(x, 618, w, 66), "%d Danni, %d nemici sconfitti\n%d volte KO" % [e.statistiche.danni, e.statistiche.sconfitti, e.statistiche.ko], 17, Stile.INCHIOSTRO2, "testo", HORIZONTAL_ALIGNMENT_CENTER))
	var b := [["Rivedi la partita", "oro", func():
		s.queue_free()
		uscita.emit("replay")], ["Diario", "legno", apri_diario], ["Torna al menu", "legno", func(): uscita.emit("menu")]]
	for k in 3:
		var t := _tess(s, b[k][1], Rect2(size.x / 2 - 510 + k * 345, size.y - 120, 330, 78), b[k][0])
		t.dim = 26
		t.premuta.connect(func(_t): b[k][2].call())

# ------------------------------------------------------------------ salvataggi e rete
func dati_salvati() -> Dictionary: return {"v": 1, "cfg": cfg, "reg": p.registro, "giorno": p.giorno, "prog": p.progressi, "codice": rete.codice if rete else ""}

func salva() -> void:
	if replay or ospite_posto >= 0 or p == null or p.esito != "" or chiuso: return
	var j := JSON.stringify(dati_salvati())
	Archivio.scrivi("partita", j, rete)
	var t := Time.get_ticks_msec() / 1000.0
	if rete and rete.uid != "" and t - _ultimo_salvato > 6:
		_ultimo_salvato = t
		rete.salva_remoto(j)

func salva_via() -> void:
	if replay or ospite_posto >= 0: return
	Archivio.scrivi("ultima", JSON.stringify(dati_salvati()), rete)
	Archivio.scrivi("partita", "", rete)
	if rete and rete.uid != "": rete.salva_remoto("")

func remoti() -> Array:
	var l := []
	for k in cfg.posti.size():
		if cfg.posti[k] == "rete": l.append(k)
	return l

func pubblica() -> void:
	ultimo_pub = 0.0
	da_pubblicare = false
	if replay or ospite_posto >= 0 or rete == null or rete.codice == "" or p == null: return
	rete.stato(StatoRete.crea(self))

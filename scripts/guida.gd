class_name Guida
extends RefCounted
## Tutorial: lezioni illustrate prima di cominciare, poi una vera Avventura guidata passo per passo.

# ------------------------------------------------------------------ lezioni illustrate
const LEZ := [
["Benvenuto a Daelore", "Sei un Gearloc: piccolo, orecchie enormi, parecchio testardo. Il Consiglio manda il tuo Gruppo a nord a fermare un Tiranno.\n\nToo Many Bones è un gioco di ruolo in cui il personaggio si costruisce coi dadi. Ogni giorno affronti un Incontro, guadagni un Addestramento e aggiungi un dado nuovo alla tua plancia. Quando siete pronti andate a cercare il Tiranno.\n\nSi gioca tutti insieme contro il gioco.", "tiranni"],
["La giornata", "Ogni giorno: un Incontro con una scelta, le ricompense, il Recupero.\n\nI simboli in fondo alle carte sono le ricompense: l'ingranaggio col numero sono i Progressi, il cerchio con le tre teste un Addestramento, le casse i Bottini, le casse viola i Tesori.\n\nLe spade indicano una battaglia, il ragno una scelta senza combattere.", "incontro"],
["La tua plancia", "Qui stanno tutti i tuoi dadi. In alto a sinistra le quattro caratteristiche: Salute, Attacco, Destrezza e Difesa.\n\nSotto, la griglia delle sedici abilità: quelle sbiadite sono ancora da imparare.\n\nIn alto a destra gli spazi Attivi e Bloccati, dove si appoggiano scudi ed effetti, e il Piano di riserva.\n\nToccando un dado leggi tutte le sue facce.", "plancia"],
["I dadi", "Il dado grigio è l'Attacco: quattro 1, un 2 e un Ossa. Il giallo è la Difesa: tre 1, un 2 e due Ossa.\n\nLe Ossa sembrano tiri falliti, ma vanno nel Piano di riserva e pagano colpi speciali. Con sei Ossa ottieni l'Innata +1, per sempre.\n\nOgni dado che tiri costa 1 punto di Destrezza, come ogni passo sul tappeto. La Destrezza è il tuo tempo: quasi nessuno ne ha abbastanza.", "dadi"],
["Il tappeto", "Le due file in alto sono dei nemici, le due in basso vostre. I dischi rossi sotto ogni gettone sono i Punti Ferita.\n\nChi combatte in mischia deve stare accanto al bersaglio, mai in diagonale. Chi combatte a distanza colpisce ovunque.\n\nSulla destra scorre l'Iniziativa, dall'alto in basso.\n\nPuoi girare, inclinare e ingrandire il tappeto col mouse o con le dita.", "tappeto"],
["I nemici", "Rosso: i PF. Verde: l'Iniziativa. Grigio: i dadi Attacco. Giallo: i dadi Difesa. Al centro le abilità: quelle in blu servono Ossa nel tiro.\n\nNon devi muoverli tu: seguono regole fisse. Chi cerca il più debole e chi il più forte lo dice la freccia in basso.\n\nTocca un gettone per leggere la sua scheda in ogni momento.", "nemico"],
["Si comincia", "Ora giochi una vera Avventura contro Drellen, il signore della palude. Tu sei Picket, lo scudo del Gruppo. Il computer muove Boomer con le sue granate, Patches il medico e Tantrum il berserker.\n\nA ogni novità ti fermo e te la spiego. Se non sai che cosa fare, tocca Consiglio.\n\nLa partita è vera e si salva: puoi continuarla fino alla fine. I suggerimenti si spengono dal Menu.", "coppia"],
]

static func lezioni(m: Control, fine: Callable) -> void:
	var s := Control.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	m.add_child(s)
	s.set_deferred("size", m.size)
	var k := [0]
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(c)
	var pl := Plancia.new()
	pl.e = Eroe.new("picket")
	pl.e.st = {"hp": 2, "des": 1, "att": 0, "dif": 0}
	pl.e.hp = 7
	pl.e.ab[1].dove = "pronto"
	pl.visible = false
	pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(pl)
	c.draw.connect(func():
		var W := s.size.x
		var H := s.size.y
		c.draw_texture_rect(Stile.tex("ui/libro_v.webp"), Rect2(0, 0, W, H), false)
		var l: Array = LEZ[k[0]]
		var tw := W * 0.40
		var r := Rect2(50, 40, tw, H - 150)
		Stile.foglio(c, r)
		Stile.targa(c, Rect2(r.position.x + 30, r.position.y + 16, tw - 60, 88), l[0], 32)
		Stile.scrivi(c, Rect2(r.position.x + 44, r.position.y + 122, tw - 88, r.size.y - 160), l[1], 25, Stile.INCHIOSTRO)
		for j in LEZ.size(): c.draw_circle(Vector2(W / 2 - LEZ.size() * 13 + j * 26, H - 60), 8 if j != k[0] else 11, Stile.ORO if j <= k[0] else Color(0, 0, 0, 0.4), true, -1, true)
		_figura(c, l[2], Rect2(tw + 90, 40, W - tw - 140, H - 150)))
	var agg := func():
		pl.visible = LEZ[k[0]][2] == "plancia"
		pl.position = Vector2(s.size.x * 0.40 + 80, 60)
		pl.size = Vector2(s.size.x * 0.6 - 120, s.size.y - 190)
		c.queue_redraw()
	agg.call()
	var tasti := [["Al menu", "legno", 60.0, func(): s.queue_free()], ["Indietro", "legno", m.size.x - 560, func():
		k[0] = maxi(0, k[0] - 1)
		agg.call()], ["Avanti", "oro", m.size.x - 330, func():
		if k[0] == LEZ.size() - 1:
			s.queue_free()
			fine.call()
		else:
			k[0] += 1
			agg.call()]]
	for t in tasti:
		var z := Tessera.new(t[1], t[0])
		z.dim = 26
		z.position = Vector2(t[2], m.size.y - 92)
		z.size = Vector2(270 if t[0] == "Avanti" else 200, 70)
		z.premuta.connect(func(_t): t[3].call())
		z.name = "lez_" + t[0].validate_node_name()
		s.add_child(z)

static func _figura(c: Control, q: String, r: Rect2) -> void:
	var m := r.get_center()
	match q:
		"tiranni":
			var l := minf(r.size.x / 3.3, r.size.y / 3.0)
			for k in 7:
				var riga: int = [0, 0, 1, 1, 1, 2, 2][k]
				var x: float = [-0.55, 0.55, -1.1, 0, 1.1, -0.55, 0.55][k]
				c.draw_texture_rect(Stile.tex("chip/%s_r.webp" % Dati.ORDINE_T[k]), Rect2(m + Vector2(x * l - l / 2, (riga - 1) * l * 0.98 - l / 2), Vector2(l, l)).grow(-6), false)
		"incontro":
			var h := minf(r.size.y, r.size.x * 0.62)
			var w := h * 750 / 1050
			var a := Rect2(m.x - w * 0.95, m.y - h / 2, w, h)
			c.draw_texture_rect(Stile.tex("carte/incontro.webp"), a, false)
			var z := w / 750
			Stile.scrivi(c, Rect2(a.position + Vector2(112, 195) * z, Vector2(526, 90) * z), "Un bivio nel bosco", int(50 * z), Stile.INCHIOSTRO, "insegna", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
			Stile.scrivi(c, Rect2(a.position + Vector2(118, 310) * z, Vector2(514, 400) * z), "Da una parte odore di stufato. Dall'altra odore di troll. Chi ha il raffreddore scelga per primo.", int(38 * z), Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_CENTER)
			for j in 2:
				var b := Rect2(m.x + w * 0.02, m.y - h / 2 + j * h * 0.52, w * 0.98, h * 0.48)
				c.draw_texture_rect(Stile.tex("carte/scelta.webp"), b, false)
				c.draw_texture_rect(Stile.icona("spade" if j else "ragno"), Rect2(b.end.x - 74, b.position.y + 14, 58, 58), false)
				Stile.scrivi(c, Rect2(b.position + Vector2(22, 18), Vector2(b.size.x - 110, 60)), ["Seguiamo lo stufato", "Meglio il troll"][j], 26, Stile.INCHIOSTRO, "insegna")
				Tessera.disegna_premi(c, Rect2(b.position.x + 22, b.end.y - 78, b.size.x - 40, 60), [{"p": 1, "b": 1}, {"p": 1, "a": 1, "t": 1}][j])
		"dadi":
			var l2 := minf(r.size.x / 7, 110)
			for x in [["att1", "att1", "att1", "att1", "att2", "att0"], ["dif1", "dif1", "dif1", "dif2", "dif0", "dif0"]].size():
				var fa: Array = [["att1", "att1", "att1", "att1", "att2", "att0"], ["dif1", "dif1", "dif1", "dif2", "dif0", "dif0"]][x]
				Stile.scrivi(c, Rect2(m.x - l2 * 3.2, r.position.y + 30 + x * (l2 + 74), l2 * 6.4, 34), ["Attacco", "Difesa"][x], 27, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12, Color.BLACK)
				for i in 6: Stile.faccia_in(c, Stile.faccia(fa[i]), Rect2(m.x - l2 * 3.2 + i * l2 * 1.07, r.position.y + 68 + x * (l2 + 74), l2, l2))
			Stile.scrivi(c, Rect2(m.x - l2 * 3.2, r.position.y + 30 + 2 * (l2 + 74), l2 * 6.4, 34), "Un'abilità: Granata a frammentazione di Boomer", 27, Stile.CREMA, "titolo", HORIZONTAL_ALIGNMENT_LEFT, 0.5, 12, Color.BLACK)
			for i in 6: Stile.faccia_in(c, Stile.faccia_ab("boomer", 5, i), Rect2(m.x - l2 * 3.2 + i * l2 * 1.07, r.position.y + 68 + 2 * (l2 + 74), l2, l2))
		"tappeto":
			var t := Stile.tex("mat/tappeto.webp")
			var w2 := minf(r.size.x, r.size.y * 1600 / 1419)
			var a2 := Rect2(m - Vector2(w2, w2 * 1419 / 1600) / 2, Vector2(w2, w2 * 1419 / 1600))
			c.draw_texture_rect(t, a2, false)
			for x in [["orc_peon", 500, 585], ["goblin_bomber", 802, 285], ["picket", 500, 880], ["tantrum", 802, 880]]:
				var s := w2 / 1600 * 210
				c.draw_texture_rect(Stile.tex("chip/%s.webp" % x[0]), Rect2(a2.position + Vector2(x[1], x[2]) * w2 / 1600 - Vector2(s, s) / 2, Vector2(s, s)), false)
		"nemico":
			var s2 := minf(r.size.x * 0.62, r.size.y * 0.9)
			var a3 := Rect2(m - Vector2(s2, s2) / 2, Vector2(s2, s2))
			c.draw_texture_rect(Stile.nemico_tex("orc_warmonger"), a3, false)
			for x in [["PF", -0.62, -0.36, "ff8a7a"], ["Iniziativa", -0.70, 0.04, "8fdc84"], ["Attacco", 0.66, -0.36, "e8ecf0"], ["Difesa", 0.66, 0.02, "ffd07a"], ["Forma e bersaglio", -0.56, 0.44, "f3e6c4"], ["Tipo", 0.56, 0.44, "f3e6c4"]]:
				Stile.scrivi(c, Rect2(m.x + x[1] * s2 - 110, m.y + x[2] * s2 - 24, 220, 56), x[0], 28, Color(x[3]), "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5, 12, Color.BLACK)
		"coppia":
			var s3 := minf(r.size.x * 0.34, r.size.y * 0.40)
			for k in 4: c.draw_texture_rect(Stile.eroe_tex(["picket", "boomer", "patches", "tantrum"][k]), Rect2(m.x + (k % 2) * (s3 + 10) - s3 * 1.55, r.position.y + 6 + (k / 2) * (s3 + 10), s3, s3), false)
			c.draw_texture_rect(Stile.nemico_tex("drellen"), Rect2(m.x + s3 * 0.48, r.position.y + s3 * 0.55, s3 * 0.98, s3 * 0.98), false)

# ------------------------------------------------------------------ avventura guidata
# innesco -> [[zona, titolo, testo], ...]
const PASSI := {
"d:addestra": [["plancia", "Il primo Addestramento", "Hai un punto da spendere. Salute e Destrezza riescono sempre. Attacco e Difesa vanno provate: tiri i tuoi dadi e non deve uscire nessuna Ossa."],
	["scena", "Scegli un dado", "Ogni scheda è una scelta: puoi toccare anche il dado sulla plancia, dove lampeggia. Per Picket il consiglio di chi lo conosce è la Destrezza: con 2 soli punti fa poco, con 3 può muoversi e tirare."]],
"giorno": [["testa", "Il giorno e i Progressi", "In alto vedi il Tiranno, il giorno e gli ingranaggi da riempire. Contro Drellen servono 6 Progressi entro 10 giorni. Tocca il ritratto per leggere la sua carta."]],
"d:incontro": [["scena", "L'Incontro", "A sinistra la storia, a destra le scelte. Ogni scheda dice le regole e le ricompense. Le ricompense in fondo alla carta di sinistra si ricevono qualunque cosa scegliate."],
	["scena", "Decide il Gruppo", "Questa scelta è di tutti: se giocate in più persone si vota, anche dal telefono. Tocca la scheda che preferisci."]],
"ricompense": [["scena", "Ricompense", "L'Incontro è riuscito. Ecco Progressi, Addestramenti e Bottini. Un Addestramento lo riceve ogni Gearloc."]],
"bottino": [["bottini", "Un Bottino", "Le carte ottenute stanno sotto la plancia. Si illuminano quando puoi usarle. Toccale per leggerle in grande. Ne porti al massimo quattro."]],
"d:recupero": [["scena", "Il Recupero", "Dopo ogni Incontro ognuno sceglie una cosa: riposare, cercare o esplorare. Se hai perso PF riposare è quasi sempre giusto. Se sei sano, esplora: puoi mandare un nemico scomodo in fondo alla pila. Poi tocca Fine del Recupero."]],
"d:intuito": [["scena", "Lo scasso", "Un Tesoro ha tre serrature. A sinistra leggi che cosa serve per questa. I tre dadi grandi sono i dadi Azione: contano solo quelli con la lettera giusta. Il dado Intuito ti lascia ritoccarne uno."]],
"d:piazza": [["tappeto", "Prendi posizione", "La battaglia sta per cominciare. Scegli la corsia: i cerchi illuminati sono le posizioni libere. Mettiti davanti al nemico che vuoi fermare."]],
"battaglia": [["tappeto", "Il campo", "I dischi rossi sotto ai gettoni sono i PF, e il numero nella goccia li conta. I nemici in attesa stanno in Fila, oltre il bordo. Trascina per spostare la vista, usa la rotella o due dita per ingrandire e girare."],
	["iniziativa", "L'Iniziativa", "La colonna di destra è l'ordine dei turni, dall'alto in basso. Chi tocca adesso è cerchiato d'oro. L'ordine resta uguale in tutti i round."],
	["attivi", "Muro di scudi", "Picket comincia tirando tutta la sua Difesa: gli scudi usciti sono già negli spazi Attivi e pareranno i primi Danni."]],
"d:turno": [["barra", "Il tuo turno", "Hai la tua Destrezza da spendere: ogni passo costa 1, ogni dado costa 1. I cerchi verdi sul tappeto sono i posti che puoi raggiungere."],
	["tappeto", "Prima muoviti, poi tira", "Picket combatte in mischia: deve stare accanto al bersaglio. Tocca un cerchio verde vicino a un nemico, poi tocca il nemico. Dopo il tiro non ci si muove più."]],
"d:bersaglio": [["tappeto", "Il bersaglio", "Tocca chi vuoi colpire. Il bersaglio è uno solo per tutto il turno. Senza bersaglio puoi comunque tirare la Difesa."]],
"d:dadi": [["barra", "Scegli i dadi", "Tocca i dadi da tirare, qui o sulla plancia. Uno scudo in più adesso può salvarti dopo. Quando sei pronto premi Tira!"]],
"d:risolvi": [["barra", "Usa i risultati", "Ogni risultato è un tasto. Attacca per fare i Danni, metti gli scudi negli spazi Attivi. Quello che non usi non va perso: il dado torna pronto."],
	["bp", "Le Ossa", "Le Ossa tirate sono finite nel Piano di riserva. Una volta per turno puoi spenderle per l'abilità scritta sotto allo spazio. Oppure mettile da parte: a sei prendi l'Innata +1."]],
"turno_nemico": [["tappeto", "Tocca al nemico", "Si avvicina, sceglie il bersaglio e tira i suoi dadi: li vedi rotolare sul bordo del tappeto. Le tue difese assorbono i Danni da sole. Tocca il suo gettone per leggere le abilità."]],
"turno_tantrum": [["gruppo", "I compagni", "Qui sotto vedi tutto il Gruppo. Tocca un ritratto per guardare la sua plancia. Tantrum si arrabbia attaccando: il suo dado Furia sale e gli dà dadi Attacco in più."]],
"round2": [["testa", "Un altro round", "Il round riparte dall'alto dell'Iniziativa. Dal sesto round arriva la Fatica: 1 PF in meno a tutti, ogni round. Meglio chiudere prima."]],
"fine_battaglia": [["plancia", "Dopo la battaglia", "Spazi Attivi e Piano di riserva si svuotano, i dadi esauriti tornano pronti. I PF invece restano quelli che hai."]],
"d:tiranno": [["testa", "È il momento", "Avete i Progressi per affrontare Drellen. Nella sua palude ogni passo costa 2 Destrezza, e finché ci sono nemici della Palude non subisce Danni: prima loro, poi lui. Se avete giorni di scorta e pochi PF, meglio un altro Incontro. Se perdete, si riprova il giorno dopo."]],
"giorno3": [["cronaca", "Ora sai giocare", "Da qui i giorni si assomigliano: scegli, combatti, cresci. Il riquadro in basso a destra racconta ogni tiro, toccalo per il Diario intero. Il Regolamento ha tutte le regole nel dettaglio. Buona caccia!"]],
}

var fatti := {}
signal _avanti
var aperta := false

func su(t: String, d: Dictionary, g: Gioco) -> void:
	var k := t
	if t == "turno":
		if d.u.lato == "n": k = "turno_nemico"
		elif d.u.e and d.u.e.id == "tantrum": k = "turno_tantrum"
	elif t == "round" and d.n == 2: k = "round2"
	elif t == "giorno" and g.p.giorno == 3: k = "giorno3"
	elif t == "bottino" and g.p.posto(d.eroe) == "ia": return
	elif t.begins_with("d:") and d.chi >= 0 and g.p.posto(d.chi) == "ia": return
	if t == "ricompense" and d.tot.is_empty(): return
	if not PASSI.has(k) or fatti.has(k): return
	fatti[k] = true
	if t == "battaglia":
		g.in_scena = false
		g.svuota(g.scena)
		g.tav.svuota()
		g.tav.sincronizza(g.p.batt)
		g.aggiorna()
	elif t.begins_with("d:"): g._mostra_domanda()
	await g.get_tree().process_frame
	for x in PASSI[k]:
		if g.chiuso: return
		await _passo(g, x)

func _zona(g: Gioco, z: String) -> Rect2:
	match z:
		"plancia": return Rect2(g.plancia.position, g.plancia.size)
		"scena": return Rect2(8, 66, g.LW - 16, g.size.y - 74)
		"testa": return Rect2(0, 0, 244 + 36 * Dati.TIRANNI[g.p.tiranno].prog, 60)
		"bottini": return Rect2(g.bottini.position, g.bottini.size)
		"gruppo": return Rect2(g.gruppo.position, g.gruppo.size)
		"cronaca": return Rect2(g.cronaca.position, g.cronaca.size)
		"tappeto": return Rect2(g.cont3d.position, g.cont3d.size)
		"barra": return Rect2(g.barra.position, g.barra.size)
		"iniziativa":
			var a = g.tav.camera.unproject_position(Vector3(5.2, 0, -5.4))
			var b = g.tav.camera.unproject_position(Vector3(7.5, 0, 5.6))
			return Rect2(a + g.cont3d.position, b - a).abs().grow(8)
		"attivi", "bp":
			var r = g.plancia.sede_di(z)
			return Rect2(r.position + g.plancia.position, r.size).grow(6)
	return Rect2()

func _passo(g: Gioco, x: Array) -> void:
	var z := _zona(g, x[0])
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.name = "lezione"
	g.add_child(c)
	c.set_deferred("size", g.size)
	var W = g.size.x
	var H = g.size.y
	var bw := 560.0
	var ht := Stile.alto(x[2], bw - 70, 22)
	var bh := ht + 190
	# il fumetto sta dove non copre la zona spiegata
	var p := Vector2((W - bw) / 2, (H - bh) / 2)
	if z.position.x > W * 0.45: p.x = maxf(20, z.position.x - bw - 26)
	elif z.end.x < W * 0.55: p.x = minf(W - bw - 20, z.end.x + 26)
	elif z.position.y > H * 0.5: p.y = maxf(20, z.position.y - bh - 24)
	elif z.end.y < H * 0.4: p.y = z.end.y + 24
	else: p = Vector2(W - bw - 30, H - bh - 30)
	p.y = clampf(p.y if absf(p.y - (H - bh) / 2) > 1 else z.get_center().y - bh / 2, 16, H - bh - 16)
	c.draw.connect(func():
		var o := Color(0.02, 0.05, 0.06, 0.66)
		c.draw_rect(Rect2(0, 0, W, z.position.y), o)
		c.draw_rect(Rect2(0, z.end.y, W, H - z.end.y), o)
		c.draw_rect(Rect2(0, z.position.y, z.position.x, z.size.y), o)
		c.draw_rect(Rect2(z.end.x, z.position.y, W - z.end.x, z.size.y), o)
		c.draw_style_box(Stile.scatola(Color(0, 0, 0, 0), Color("ffe27a"), 5, 10), z)
		Stile.foglio(c, Rect2(p, Vector2(bw, bh)), Color("f4e6c0"))
		Stile.targa(c, Rect2(p.x + 40, p.y + 12, bw - 80, 78), x[1], 28)
		Stile.scrivi(c, Rect2(p.x + 35, p.y + 100, bw - 70, ht + 8), x[2], 22, Stile.INCHIOSTRO))
	var b := Tessera.new("oro", "Ho capito")
	b.dim = 24
	b.position = p + Vector2(bw / 2 - 120, bh - 72)
	b.size = Vector2(240, 54)
	b.name = "capito"
	c.add_child(b)
	b.premuta.connect(func(_t): _avanti.emit())
	aperta = true
	await _avanti
	aperta = false
	c.queue_free()

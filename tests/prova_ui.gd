extends RefCounted
## Prove dell'interfaccia: godot --path . -- prova=<nome> foto=<file.png> [n=..] ; risponde da sola e fotografa.
var m
var a := {}
func avvia(main, arg: Dictionary) -> void:
	m = main
	a = arg
	await m.get_tree().create_timer(0.6).timeout
	match a.prova:
		"home": pass
		"prepara":
			m.scelta.mondo = a.get("mondo", "base")
			m._prepara()
		"regole": Regole.apri(m, a.get("cap", "scopo")).pag = int(a.get("pag", "0"))
		"lezioni":
			m._tutorial()
			for k in int(a.get("n", "0")): await premi("lez_Avanti")
		"tutorial":
			m._tutorial()
			for k in 7: await premi("lez_Avanti")
			await gioca()
		"partita":
			seed(1)
			m._avvia({"seme": int(a.get("seme", "77")), "eroi": Array(a.get("eroi", "picket,tantrum").split(",")), "posti": Array(a.get("posti", "qui,ia").split(",")), "tiranno": a.get("tir", "nom"), "livello": 0, "tattica": a.get("tattica", "0") == "1", "mondo": a.get("mondo", "undertow" if Dati.TIRANNI[a.get("tir", "nom")].get("set", "") == "u" else "base")}, [])
			await gioca()
		"replay":
			m._replay(Archivio.leggi("ultima"))
			await m.get_tree().create_timer(float(a.get("t", "6"))).timeout
	await m.get_tree().create_timer(0.5).timeout
	await scatta(a.get("foto", "/tmp/foto.png"))
	m.get_tree().quit()

func scatta(f: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	m.get_viewport().get_texture().get_image().save_png(f)

func premi(n: String) -> bool:
	for k in 60:
		var z = m.find_child(n, true, false)
		if z:
			z.premuta.emit(z)
			await m.get_tree().process_frame
			await m.get_tree().process_frame
			return true
		await m.get_tree().process_frame
	return false

## risponde col consiglio del computer finché non arriva la domanda cercata (ferma=<chiave>, dopo <salta> volte) o n domande
func gioca() -> void:
	var g = null
	while g == null:
		g = m.gioco
		await m.get_tree().process_frame
	g.vel = float(a.get("vel", "30"))
	var n := 0
	var salta := int(a.get("salta", "0"))
	var foto_ogni := a.has("tutte")
	var t0 := Time.get_ticks_msec()
	while n < int(a.get("n", "99999")) and Time.get_ticks_msec() - t0 < int(a.get("max", "240")) * 1000:
		await m.get_tree().process_frame
		if not is_instance_valid(g) or g.p == null: return
		if g.p.esito != "":
			print("FINE ", g.p.esito, " giorno ", g.p.giorno, " progressi ", g.p.progressi, " risposte ", n)
			return
		if g.guida and g.guida.aperta:
			if a.get("lezione", "") != "" and a.lezione in g.guida.fatti: return
			if foto_ogni:
				await scatta("%s_lez%02d.png" % [a.foto.get_basename(), g.guida.fatti.size()])
			g.guida._avanti.emit()
			await m.get_tree().process_frame
			continue
		if g.req.is_empty() or g._risposta.get_connections().is_empty(): continue
		var pos = g.scena if g.in_scena else g.barra
		if pos.get_child_count() == 0: continue
		if a.get("ferma", "") == g.req.chiave:
			if salta <= 0:
				if a.has("menu"): g.sotto_menu = a.menu; g._domanda_qui()
				if a.has("scelti"): g.scelti = Array(a.scelti.split(",")).map(func(x): return int(x)); g._domanda_qui()
				await m.get_tree().create_timer(0.4).timeout
				return
			salta -= 1
		n += 1
		if a.has("voce"): print(Time.get_ticks_msec() / 1000, " ", g.p.giorno, " ", g.req.chiave)
		g.rispondi(g.consiglio(g.req))

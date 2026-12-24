extends SceneTree
class Spia:
	var p: Partita
	func evento(t: String, d: Dictionary) -> void:
		if t == 'tiro': p.dico('      dadi %s: %s' % [d.get('titolo', ''), d.dadi.map(func(z): return z.t + (str(z.n) if z.t == 'ab' else '') + '=' + (str(z.get('k', '')) + str(z.v)))])
		if t == 'turno': p.dico('   > %s hp%d pos%d dif%d eff%s' % [d.u.nome, d.u.hp, d.u.pos, d.u.e.difesa() if d.u.e else d.u.difesa_tot(), d.u.eff] + ((' oss%d gran%d att%s bl%s' % [d.u.e.ossa(), d.u.e.granate, d.u.e.attivi.map(func(z): return z.k + str(z.v)), d.u.e.bloccati.map(func(z): return z.k + str(z.v))]) if d.u.e else ''))

## Partite automatiche: godot --headless -s tests/sim.gd -- partite=100 eroi=boomer,picket tiranno=nom livello=0
func _init() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args():
		var k := s.split("=")
		a[k[0]] = k[1] if k.size() > 1 else "1"
	var n := int(a.get("partite", "20"))
	var lista: Array = Array(a.get("eroi", "boomer,picket").split(","))
	var tir := str(a.get("tiranno", "tutti"))
	var tot := {}
	var t0 := Time.get_ticks_msec()
	var inc := {}
	for i in n:
		var t: String = Dati.ORDINE_T[i % 7] if tir == "tutti" else tir
		var p := Partita.new()
		p.prepara({"seme": int(a.get("seme", "1000")) + i, "eroi": lista, "posti": lista.map(func(z): return "ia"), "tiranno": t, "livello": int(a.get("livello", "0")), "tattica": a.get("tattica", "0") == "1", "campagna": a.has("campagna"), "mondo": a.get("mondo", "undertow" if Dati.TIRANNI[t].get("set", "") == "u" else "base")})
		p.ia.budget = int(a.get("budget", "0"))
		if a.has("margine"): p.ia.par["margine"] = int(a.margine)
		if a.has("nom"): p.ia.par["nom"] = int(a.nom)
		if a.has('vedi'):
			var sp := Spia.new()
			sp.p = p
			p.ui = sp
		await p.gioca()
		var r: Array = tot.get(t, [0, 0, 0, 0, 0])
		r[0] += 1
		r[1] += 1 if p.esito == "vinta" else 0
		r[2] += p.giorno
		r[3] += p.stat.vinte
		r[4] += p.stat.battaglie
		tot[t] = r
		if a.has("campagna"): print("tappa ", p.tappa, " giorno ", p.giorno, " ", p.esito, " battuti ", p.battuti)
		if a.has("diario") and i == 0:
			for d in p.diario: print("  [G%d] %s" % [d.g, d.t])
		if a.has("ripeti"):
			var q := Partita.new()
			q.prepara(p.cfg, p.registro)
			await q.gioca()
			if q.diario != p.diario: print("ERRORE replay diverso, seme ", p.seme)
	for t in tot:
		var r: Array = tot[t]
		print("%-12s partite %d, vinte %d%%, giorno medio %.1f, battaglie vinte %d%%" % [t, r[0], 100 * r[1] / r[0], float(r[2]) / r[0], 100 * r[3] / maxi(1, r[4])])
	print("ms per partita: ", (Time.get_ticks_msec() - t0) / n)
	quit()

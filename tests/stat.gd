extends SceneTree
## Statistiche per Incontro e scelta (scelte a caso). -- partite=300 np=2
func _init() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args(): a[s.split("=")[0]] = s.split("=")[1]
	var n := int(a.get("partite", "200"))
	var np := int(a.get("np", "2"))
	var mo: String = a.get("mondo", "base")
	var tot := {}
	var prog := 0.0
	var tir := 0
	for i in n:
		var l: Array = Dati.ORDINE.duplicate()
		var r := RandomNumberGenerator.new()
		r.seed = i
		while l.size() > np: l.remove_at(r.randi_range(0, l.size() - 1))
		var p := Partita.new()
		p.prepara({"seme": 5000 + i, "eroi": l, "posti": l.map(func(z): return "ia"), "tiranno": Dati.ORDINE_T[(7 + i % 5) if mo == "undertow" else i % 7], "livello": 0, "mondo": mo})
		p.ia.budget = 0
		p.ia.par["caso"] = true
		await p.gioca()
		prog += p.progressi / float(Dati.TIRANNI[p.tiranno].prog)
		tir += p.stat.tir
		for q in p.stat.inc:
			var k: String = "%s/%d" % [q[0], q[1]]
			var t: Array = tot.get(k, [0, 0, 0.0])
			t[0] += 1
			if q[2] != "no": t[1] += 1
			t[2] += q[4]
			tot[k] = t
	var ks := tot.keys()
	ks.sort()
	for k in ks: print("%-10s n=%3d riesce %3d%%  PF rimasti %2d%%" % [k, tot[k][0], 100 * tot[k][1] / tot[k][0], 100 * tot[k][2] / tot[k][0]])
	print("progressi medi %.2f del necessario, battaglie col Tiranno %d" % [prog / n, tir])
	quit()

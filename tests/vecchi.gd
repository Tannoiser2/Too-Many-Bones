extends SceneTree
## Compatibilità dei salvataggi: "scrivi=file" registra partite, "leggi=file" le rigioca e confronta il diario.
func _init() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args(): a[s.split("=")[0]] = s.split("=")[1]
	if a.has("scrivi"):
		var l := []
		for i in int(a.get("partite", "28")):
			var gr: Array = [["boomer", "picket"], ["patches", "tantrum"], ["boomer", "picket", "patches", "tantrum"], ["tantrum"], ["picket", "patches", "tantrum"]][i % 5]
			var p := Partita.new()
			p.prepara({"seme": 900 + i, "eroi": gr, "posti": gr.map(func(_z): return "ia"), "tiranno": Dati.ORDINE_T[i % 7], "livello": i % 3, "tattica": i % 4 == 3})
			p.ia.budget = 0
			await p.gioca()
			l.append({"cfg": p.cfg, "reg": p.registro, "dia": impronta(p.diario), "n": p.diario.size(), "esito": p.esito})
		var f := FileAccess.open(a.scrivi, FileAccess.WRITE)
		f.store_string(var_to_str(l))
		f.close()
		print("scritte ", l.size())
	else:
		var l: Array = str_to_var(FileAccess.get_file_as_string(a.leggi))
		var ok := 0
		for z in l:
			var q := Partita.new()
			q.prepara(z.cfg, z.reg)
			q.ia.budget = 0
			await q.gioca()
			if impronta(q.diario) == z.dia: ok += 1
			else: print("DIVERSA ", z.cfg.eroi, " ", z.cfg.tiranno, " voci ", z.n, " contro ", q.diario.size())
		print("uguali %d su %d" % [ok, l.size()])
	quit()

## il diario senza differenze di sole parole (genere, righe aggiunte dopo)
static func impronta(l: Array) -> String:
	return "\n".join(l.map(func(d): return d.t).filter(func(t): return not "sparisce: Intoccabile" in t)).replace("sconfitta", "sconfitto").md5_text()

extends SceneTree
## Confronta ordini di addestramento per un Gearloc: -- chi=boomer partite=400
const T := {
"boomer": ["", "hp,5,hp,hp,13,des,dif,att,hp,7,dif,des,14,att,9,hp,des,dif,att,6,10", "5,13,hp,hp,14,6,des,hp,9,des,hp,7,dif,att,10,15,des", "hp,hp,dif,des,att,hp,att,des,dif,hp,5,att,des,13,hp,7,att", "hp,att,des,hp,att,hp,des,att,hp,dif,att,des,hp,dif,5,13,7", "hp,hp,att,5,hp,des,hp,att,7,13,des,att,hp,14,9,dif"],
"picket": ["", "des,hp,dif,hp,dif,des,hp,dif,des,hp,dif,des,att,hp,11,12,16", "des,11,12,16,des,hp,dif,hp,des,dif,hp,1,2,att,des,dif", "des,hp,att,des,hp,att,hp,des,att,hp,att,dif,des,hp,11,12", "hp,des,hp,dif,11,hp,des,12,hp,dif,des,16,hp,dif,att,13", "des,1,2,hp,5,des,hp,11,12,dif,hp,16,des,dif,hp"],
"patches": ["", "des,hp,att,1,hp,des,att,hp,att,6,des,hp,dif,2,7,att", "des,att,hp,att,des,hp,att,hp,des,att,hp,1,6,dif,des", "1,des,9,hp,14,10,des,hp,15,16,6,att,des,hp,2,7", "des,hp,hp,1,dif,hp,6,des,dif,hp,2,7,att,des,hp", "1,des,hp,6,2,7,des,hp,att,hp,3,11,att,dif,des"],
"tantrum": ["", "hp,hp,7,att,hp,des,att,hp,dif,des,2,att,hp,dif,10,des", "hp,des,att,hp,att,des,hp,att,des,hp,att,7,dif,hp,2", "hp,7,2,hp,des,hp,att,3,hp,dif,des,4,att,hp,des", "hp,hp,dif,hp,des,dif,hp,att,des,att,hp,7,dif,2,des", "7,hp,des,6,hp,att,hp,10,2,des,att,hp,dif,des,att"]}
func _init() -> void:
	var a := {}
	for s in OS.get_cmdline_user_args(): a[s.split("=")[0]] = s.split("=")[1]
	var chi: String = a.chi
	for q in T[chi].size():
		var som := 0.0
		var vin := 0
		var n := int(a.partite)
		for i in n:
			var r := RandomNumberGenerator.new()
			r.seed = i
			var alt: Array = Dati.ORDINE.filter(func(z): return z != chi)
			var np := 1 + i % 4
			while alt.size() > np - 1: alt.remove_at(r.randi_range(0, alt.size() - 1))
			var l: Array = [chi] + alt
			var p := Partita.new()
			p.prepara({"seme": 9000 + i, "eroi": l, "posti": l.map(func(_z): return "ia"), "tiranno": Dati.ORDINE_T[i % 7], "livello": 0})
			p.ia.budget = 0
			if T[chi][q] != "": p.ia.par["crescita_" + chi] = Array(T[chi][q].split(","))
			await p.gioca()
			som += p.progressi / float(Dati.TIRANNI[p.tiranno].prog)
			if p.esito == "vinta": vin += 1
		print("%s %d: progressi %.3f vinte %.1f%%" % [chi, q, som / n, 100.0 * vin / n])
	quit()

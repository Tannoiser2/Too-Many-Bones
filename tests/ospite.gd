extends SceneTree
## La partita di chi gioca da casa segue passo per passo quella di chi ospita: godot --headless -s tests/ospite.gd -- partite=20
class Ui:
	var reg: Array
	var eventi := 0
	func evento(_t: String, _d: Dictionary) -> void: eventi += 1
	func domanda(r: Dictionary) -> Array: return reg[r.n] if r.n < reg.size() else []
func _init() -> void:
	var n := 20
	for s in OS.get_cmdline_user_args(): if s.begins_with("partite="): n = int(s.get_slice("=", 1))
	var male := 0
	for i in n:
		var l: Array = Dati.ORDINE.slice(0, 1 + i % 4) if i % 2 == 0 else Dati.ORDINE.slice(3 - i % 4)
		var c := {"seme": 500 + i, "eroi": l, "posti": l.map(func(_z): return "ia"), "tiranno": Dati.ORDINE_T[i % 7], "livello": i % 3, "tattica": i % 5 == 0}
		var a := Partita.new()
		a.prepara(c, [])
		a.ia.budget = 40 if i % 3 == 0 else 0
		await a.gioca()
		for modo in 2:
			var b := Partita.new()
			var u := Ui.new()
			u.reg = a.registro
			b.ui = u
			if modo == 0: b.ospite = true
			b.prepara(c, [] if modo == 0 else a.registro)
			if modo == 1: b.replay = true
			await b.gioca()
			if str(b.diario) != str(a.diario):
				male += 1
				print("DIVERSA ", i, " modo ", modo, " ", b.registro.size(), "/", a.registro.size())
	print("partite %d, diverse %d" % [n, male])
	quit()

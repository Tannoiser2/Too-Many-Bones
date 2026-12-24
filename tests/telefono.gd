extends SceneTree
## Salva lo stato letto dal telefono a metà di una battaglia di Undertow, per provare telefono.html?prova=...
class Ui:
	var p: Partita
	var out := ""
	var n := 0
	func evento(t: String, _d: Dictionary) -> void:
		if t != "turno" or p.batt.terreno != "acqua" or n > 14: return
		n += 1
		var e: Eroe = p.eroi[0]
		var r := {"n": 1, "chi": 0, "chiave": "turno", "titolo": "Stanza: il tuo turno", "testo": "", "min": 1, "max": 1, "opz": [{"testo": "Vai", "pos": 16}, {"testo": "Vai", "pos": 9}, {"testo": "Avanza: Mia per sempre", "n": 7, "sotto": "Prova"}]}
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string(JSON.stringify({"v": 1, "cfg": p.cfg, "remoti": [0], "S": StatoRete._stato(p), "req": StatoRete._domanda(p, r, {})}))
		f.close()
		assert(e != null)
func _init() -> void:
	var p := Partita.new()
	p.prepara({"seme": 5, "eroi": ["stanza", "dusterg", "picket"], "posti": ["ia", "ia", "ia"], "tiranno": "barnacle", "livello": 0, "mondo": "undertow"})
	p.ia.budget = 0
	var u := Ui.new()
	u.p = p
	u.out = "build/web/prova.json"
	p.ui = u
	await p.gioca()
	quit()

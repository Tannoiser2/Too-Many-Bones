class_name Eroe
extends RefCounted
## Un Gearloc con la sua plancia: caratteristiche, dadi abilità, spazi, Piano di riserva, bottini.

var id := ""
var i := 0                 # posto nel Gruppo
var d := {}                # Dati.GEARLOC
var nome := ""
var st := {"hp": 0, "des": 0, "att": 0, "dif": 0}   # dadi Caratteristica
var hp := 0
var piu := false           # Innata +1
var ab := {}               # n -> {"dove": fuori/pronto/attivo/bloccato/bp/esausto/nemico, "v": valore}
var attivi: Array = []     # {"t": "dif"/"ab", "k", "v", "di" (indice eroe), "n"}
var bloccati: Array = []
var bp: Array = []         # {"t", "n", "o", "riuso"}
var buff := 0              # PF bonus senza dado (Incontri, critter)
var bottini: Array = []    # {"id", "t" (tesoro), "usi", "lock" serrature aperte, "ok" aperto, "hp", ...}
var granate := 0
var asce := 0
var morti := 0
# stato della battaglia
var u: Unita = null
var ko := false
var es_att := 0
var es_dif := 0
var mod_att := 0
var tolti := {}            # caratteristiche tolte da Limita
var furia := -1            # -1 esaurita, altrimenti faccia 0-5
var furia_n := 1           # dado furia attivo 1-3
var furia_usati := []      # dadi furia esauriti
var usati_batt := {}       # bottini già usati in questa battaglia
# stato del turno
var dex := 0
var mossa_gratis := 0
var bp_usato := false
var ascia_usata := false
var bers: Unita = null
var tirato := false
var vittoria_gg := 0
var statistiche := {"danni": 0, "sconfitti": 0, "ko": 0, "cure": 0}
var birra_turni := 0
var esaurisci_poi := 0     # Incontro solitario 12
var meno_hp_poi := 0       # Birra dei troll
# Stanza
var prep: Array = []       # dadi Ritmo nell'area di preparazione: {"n", "v"}
var bis := false           # un altro turno subito dopo questo
# Duster e Nightshade
var lupa: Unita = null
var lupa_hp := 2
var lupa_giu := false
var artiglio := false
var nido := false
var intinta := false
var acqua_batt := {}       # bottini «per tutta la battaglia»

func _init(quale := "", posto := 0) -> void:
	if quale == "": return
	id = quale
	i = posto
	d = Dati.GEARLOC[quale]
	nome = d.nome
	for n in range(1, 17):
		ab[n] = {"dove": "pronto" if d.ab[n][3] == "inizio" else "fuori", "v": 0}
	hp = max_hp()
	if id == "dusterg": lupa_hp = 2

func istinto() -> int: return ab[12].v if id == "dusterg" and ab[12].dove != "fuori" else 0
func alfa() -> int: return ab[16].v if id == "dusterg" and ab[16].dove != "fuori" else 0
func lupa_max() -> int: return 2 + alfa()
func lupa_att() -> int: return 2 + maxi(0, istinto() - 4)
func ritmo() -> int:
	var t := 0
	for x in prep: t += x.v
	return t
func ritmo_usato() -> int:
	var t := 0
	for x in attivi:
		if x.k == "canto": t += maxi(1, x.v)
	return t
func prep_via() -> void:
	for x in prep: ab[x.n].dove = "fuori" if cons(x.n) else ("pronto" if x.n == 6 else "esausto")
	prep = []
func fine_batt() -> void:
	prep_via()
	acqua_batt = {}
	artiglio = false
	lupa_giu = false
	if id == "dusterg":
		if lupa and lupa.vivo: lupa_hp = clampi(lupa.hp, 1, lupa_max())
		lupa_hp = maxi(1, lupa_hp)
		lupa = null
func base(s: String) -> int: return d.st[s]
func dado(s: String) -> int: return 0 if tolti.has(s) else st[s]
func max_hp() -> int: return base("hp") + dado("hp")
func att_tot(ignora_dado := false) -> int:
	var t: int = base("att") + (0 if ignora_dado else dado("att")) + mod_att - es_att
	for s in attivi:
		if s.k == "buffatt" or s.k == "piuatt": t += s.v
	return maxi(0, t)
func dif_tot() -> int: return maxi(0, base("dif") + dado("dif") - es_dif)
func dif_disp() -> int:
	var n := 0
	for s in attivi:
		if s.t == "dif": n += 1
	return maxi(0, dif_tot() - n)
func ossa() -> int:
	var t := 0
	for x in bp: t += x.o
	return t
func liberi_attivi() -> int: return d.a - attivi.size()
func liberi_bloccati() -> int: return d.l - bloccati.size()
func blocc(k: String) -> int:
	var t := 0
	for s in bloccati:
		if s.k == k: t += s.v
	return t
func att_k(k: String) -> int:
	var t := 0
	for s in attivi:
		if s.k == k: t += s.v
	return t
func trova_attivo(k: String) -> Dictionary:
	for s in attivi:
		if s.k == k: return s
	return {}
func buff_tot() -> int: return buff + att_k("buff")
func difesa() -> int:
	var t := 0
	for s in attivi + bloccati:
		if s.k == "dif" or s.k == "difa": t += s.v
	return t
func cons(n: int) -> bool: return d.ab[n][3] == "cons"
func ha_bott(idb: String) -> Dictionary:
	for b in bottini:
		if b.id == idb and (not b.t or b.ok): return b
	return {}
func peso() -> int:
	var t := 0
	for b in bottini:
		t += 3 if (not b.t and Dati.BOTTINI[b.id][3] == 1) else 1
	return t
func pronti() -> Array:
	var r := []
	for n in ab:
		if ab[n].dove == "pronto": r.append(n)
	return r
func addestrabili() -> Array:
	var r := []
	for n in range(1, 17):
		if d.ab[n][3] == "sale" and ab[n].dove != "fuori":
			if not ab[n].v in ([4, 6] if n == 12 else [6]): r.append(n)
			continue
		if ab[n].dove != "fuori" or d.ab[n][3] in ["cons", "inizio"]: continue
		var pre: Array = d.ab[n][2]
		if pre.is_empty(): r.append(n)
		else:
			for p in pre:
				if ab[p].dove != "fuori":
					r.append(n)
					break
	return r
func consumabili_fuori() -> Array:
	var r := []
	for n in range(1, 17):
		if d.ab[n][3] == "cons" and ab[n].dove == "fuori": r.append(n)
	if id == "tantrum" and asce < 3: r.append(8)
	return r

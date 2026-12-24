class_name Unita
extends RefCounted
## Un'unità sul tappeto: Gearloc, nemico, alleato o oggetto (sfera, ratti, trono).

var id := 0
var lato := "n"          # "g" Gruppo, "n" nemici
var nome := ""
var e: Eroe = null       # per i Gearloc
var b := {}              # per i nemici: scheda
var chip := ""
var pos := -1
var corsia := 0
var hp := 0
var hpmax := 0
var att := 0
var dif := 0
var forma := "m"
var inerte := false      # non gioca turni (sfera, ratti, figure)
var tiranno := false
var eff := {}            # effetti: nome -> valore
var difese: Array = []   # dadi Difesa attivi (nemici)
var trono := 0           # PF del Trono del Re Goblin
var richiami := 0        # Richiamo già usati
var rinato := false      # Non morto rientrato
var ispirato := 0        # dadi Attacco in più per questo turno
var mod_att := 0         # modifiche permanenti all'Attacco (Azzoppare)
var azz: Array = []      # dadi abilità dei Gearloc appoggiati sul nemico
var trappola := 0        # round di stordimento della trappola
var di_chi: Eroe = null  # Nightshade: la sua Gearloc
var senza_ini := false   # non ha un dado Iniziativa (Guardia della Regina)
var senza_conta := false # non serve sconfiggerlo per vincere
var fuori_conto := false # non occupa una corsia
var coperto := false     # a faccia in giù nella nebbia
var dado_t := ""         # dado Tiranno con un turno proprio
# contatori del turno in corso
var ignorati := 0
var persi := 0
var ferito_da: Array = []
var attaccato_da: Array = []
var vivo := true

func riga() -> int: return pos / 4 if pos < 16 else (pos - 16) / 2
func col() -> int: return pos % 4 if pos < 16 else (0 if pos % 2 == 0 else 3)
func ha(ab: String) -> bool:
	if eff.has("disabile") or inerte: return false
	for a in b.get("ab", []):
		if a[0] == ab and a[2] == 0: return true
	return false
func val(ab: String) -> int:
	for a in b.get("ab", []):
		if a[0] == ab: return a[1]
	return 0
func azzera_turno() -> void:
	ignorati = 0
	persi = 0
	ferito_da = []
	attaccato_da = []
func difesa_tot() -> int:
	var t := 0
	for d in difese: t += d
	return t

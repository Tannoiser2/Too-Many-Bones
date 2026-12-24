class_name Dati
extends RefCounted
## Dati del gioco base: Gearloc, dadi, nemici, Tiranni, bottini, abilità dei nemici. Testi in italiano.

const TIPI := {"troll": "Troll", "orco": "Orchi", "squame": "Squame", "goblin": "Goblin", "palude": "Palude", "bestia": "Bestie", "krelln": "Krelln", "mech": "Mech"}

# ------------------------------------------------------------------ dadi comuni (dalle immagini dei dadi)
const D_ATT := [1, 1, 1, 1, 2, 0]      # 0 = Ossa
const D_DIF := [0, 0, 1, 1, 1, 2]
const D_SCASSO := [["2T", "1L", "3L", "1T", "3T", "2F"], ["2L", "1F", "3F", "1L", "3L", "2T"], ["2F", "1T", "3T", "1F", "3F", "2L"]]
const D_INTUITO := ["converti", "converti", "salva", "rilancia", "rilancia", "salva"]
const D_STATO := ["d1", "v1", "v2", "s", "d2", "v3"]

# ------------------------------------------------------------------ Gearloc
# facce: "tipo valore"; pre = abilità richieste (ne basta una); ini = dado Iniziativa
const GEARLOC := {
"boomer": {"nome": "Boomer", "ruolo": "Granatiera", "forma": "d", "st": {"hp": 3, "des": 3, "att": 1, "dif": 2}, "ini": [2, 3, 4, 4, 5, 6], "col": "e8c81e", "a": 3, "l": 3, "diff": 2,
	"motto": "Prima si lancia, poi si parla.",
	"innata": ["Rovistatrice", "Comincia con Elemento, Involucro, Miccia e Contagranate."],
	"innata1": ["Rovistatrice ingegnosa", "+1 a ogni tiro di Elemento, Involucro e Miccia; se esce Ossa vale 1."],
	"prof": {"Rovistatrice": ["4cb84a", [1, 2, 3, 4]], "Granatiera": ["ee2a2e", [5, 6, 9, 10]], "Artificiera di supporto": ["4cc6e0", [7, 8, 11]], "Occhio di lince": ["f79a1e", [13, 14, 15]], "Consumabili": ["f5ea14", [12, 16]]},
	"bp": {1: ["Lancia cianfrusaglie", "1 Danno al bersaglio."], 2: ["Cerca meglio", "Rilancia un dado Rovistatrice tirato in questo turno e non usato."], 3: ["Bomba bluff", "Scegli un'unità: la sposti in una posizione adiacente a tua scelta."], 4: ["Lancia tutto", "3 Danni al bersaglio."], 5: ["Nasconditi", "Boomer diventa Intoccabile fino al suo prossimo turno."]},
	"ab": {
	1: ["Elemento", ["osso 1", "el 1", "el 1", "el 2", "el 2", "el 3"], [], "inizio"],
	2: ["Involucro", ["osso 1", "cas 1", "cas 1", "cas 2", "cas 2", "cas 3"], [], "inizio"],
	3: ["Miccia", ["osso 1", "mic 1", "mic 1", "mic 2", "mic 2", "mic 3"], [], "inizio"],
	4: ["Contagranate", ["conta 0", "conta 1", "conta 2", "conta 3", "conta 3", "conta 3"], [], "inizio"],
	5: ["Granata a frammentazione", ["osso! 1", "fr 3", "fr 3", "fr 3", "fr 3", "fr 4"], [], "stella"],
	6: ["Gran botto", ["bbp 1", "bb 1", "bb 1", "bbp 2", "bb 2", "bb 2"], [5], ""],
	7: ["Cortina fumogena", ["osso! 1", "fumo 1", "fumo 1", "fumo 1", "fumo 2", "fumo 2"], [], "stella"],
	8: ["Purga sonica", ["son 1", "son 1", "son 1", "son 2", "son 2", "son 2"], [], "stella"],
	9: ["Stordente", ["osso! 1", "stu 5", "stu 5", "stu 5", "stu 5", "stu 5"], [], "stella"],
	10: ["Napalm", ["osso! 1", "napp 1", "nap 1", "nap 2", "nap 2", "nap 3"], [9], ""],
	11: ["Accecante", ["dis 1", "dis 1", "dis 1", "dis 5", "dis 5", "dis 5"], [], "stella"],
	12: ["Sacca di botti", ["gran 1", "parti 1", "parti 1", "parti 2", "parti 2", "parti 3"], [], "cons"],
	13: ["Perquisisci", ["osso 1", "osso 1", "buff 3", "loot 1", "parti 1", "parti 2"], [], "stella"],
	14: ["Botto più grosso", ["osso 1", "osso 1", "piu 1", "piu 1", "piu 1", "piu 2"], [13], ""],
	15: ["Cerca il 325", ["osso 2", "osso 2", "osso 2", "hhg 1", "gran 1", "e325 1"], [14], ""],
	16: ["Santa Granata", ["sbb 1", "sbb 1", "sbb 2", "sfr 2", "sfr 3", "sfr 3"], [], "cons"]}},
"picket": {"nome": "Picket", "ruolo": "Scudiero", "forma": "m", "st": {"hp": 5, "des": 2, "att": 1, "dif": 2}, "ini": [2, 2, 3, 3, 3, 5], "col": "2f62d8", "a": 3, "l": 3, "diff": 3,
	"motto": "Rimettiamo in riga questi orecchioni... e in fretta!",
	"innata": ["Muro di scudi", "A inizio battaglia tira tutti i suoi dadi Difesa e li mette negli spazi Attivi."],
	"innata1": ["Muro di Gearloc", "Può mettere i dadi Difesa anche negli spazi Bloccati."],
	"prof": {"Capitano": ["ee2a2e", [1, 2, 5, 6]], "Eroe": ["8a4fa8", [11, 12, 15, 16]], "Protettore": ["f79a1e", [3, 7]], "Guardiano": ["4cc6e0", [9, 10, 13, 14]], "Consumabili": ["f5ea14", [4, 8]]},
	"bp": {2: ["Colpo di scudo", "Togli tutta la tua Difesa: altrettanti Danni al bersaglio."], 3: ["Da capo", "Rilancia una volta quanti dadi tirati vuoi."], 4: ["Benevolenza", "Cura 2 PF e aggiunge un dado Difesa 2 agli spazi Attivi."], 5: ["Scossa di scudo", "Come Colpo di scudo, e il bersaglio non Tiranno è Stordito."]},
	"ab": {
	1: ["Tieni la posizione", ["osso~ 1", "osso~ 1", "osso~ 1", "osso~ 1", "regen 1", "regen 1"], [], "stella"],
	2: ["Forma a scudo", ["osso~ 1", "osso~ 1", "osso~ 1", "movk 2", "difk 1", "difk 1"], [1], ""],
	3: ["Maglia rossa", ["osso 1", "osso 1", "inter 1", "inter 1", "inter 1", "inter 2"], [], "stella"],
	4: ["Birra orchesca", ["birra 1", "birra 1", "birra 1", "birra 2", "birra 2", "birra 2"], [], "cons"],
	5: ["Avanzata di spada", ["osso~ 1", "osso~ 1", "osso~ 1", "movk 2", "dank 1", "dank 1"], [1], ""],
	6: ["Blocco totale", ["osso~ 1", "osso~ 1", "osso~ 1", "osso~ 1", "scherk 1", "scherk 1"], [2], ""],
	7: ["Intercettare", ["osso 1", "inter 1", "inter 1", "inter 2", "inter 2", "inter 3"], [3], ""],
	8: ["Carne di goblin", ["carne 2", "carne 3", "carne 3", "carne 3", "carne 4", "carne 4"], [], "cons"],
	9: ["Scambio", ["scam 1", "scam 1", "scam 1", "rush 1", "rush 1", "rip 1"], [], "stella"],
	10: ["Carica", ["scam 1", "rush 1", "rush 1", "rush 1", "rip 1", "rip 1"], [], "stella"],
	11: ["Sicurezza", ["osso 1", "difa 1", "difa 1", "difa 1", "difa 2", "difa 2"], [], "stella"],
	12: ["Tenacia", ["osso 1", "difa 1", "difa 2", "difa 2", "difa 2", "difa 3"], [11], ""],
	13: ["Risposta", ["scam 1", "scam 1", "rush 1", "rip 1", "rip 1", "rip 1"], [], "stella"],
	14: ["Colpo d'occhio", ["scam 1", "scam 1", "rush 1", "rush 1", "rip 1", "rip 1"], [], "stella"],
	15: ["Spavalderia", ["osso 2", "osso 2", "osso 2", "osso 4", "addif 1", "addif 1"], [11], ""],
	16: ["Rinomanza", ["osso 1", "difa 1", "difa 2", "difa 3", "difa 3", "difa 4"], [12], ""]}},
"patches": {"nome": "Patches", "ruolo": "Medico da campo", "forma": "m", "st": {"hp": 5, "des": 2, "att": 1, "dif": 1}, "ini": [3, 3, 3, 3, 4, 4], "col": "d8261e", "a": 3, "l": 3, "diff": 1,
	"motto": "Ho calcolato le probabilità: dovrei riportarne in vita solo due.",
	"innata": ["Recupero", "All'inizio del suo turno si cura di 1 PF."],
	"innata1": ["Grande recupero", "Subito e per sempre +1 al dado Salute. All'inizio del suo turno cura 1 PF a un Gearloc a scelta."],
	"prof": {"Medico da campo": ["ee2a2e", [1, 2, 3, 7, 11]], "Uomo dei boschi": ["4cb84a", [5, 6]], "Miscelatore di stimolanti": ["4cc6e0", [9, 10, 13, 14, 15, 16]], "Consumabili": ["f5ea14", [4, 8, 12]]},
	"bp": {2: ["Cura un Gearloc", "Cura 1 PF a un Gearloc."], 3: ["Colpo d'ago", "2 Danni al bersaglio."], 4: ["Scoperta fortunata", "Prende un dado Consumabile a scelta."], 5: ["Sovraccarico", "Spende 1 Cella: 4 Danni Puri a un nemico qualsiasi."]},
	"ab": {
	1: ["Kit medico", ["cura 1", "cura 2", "cura 2", "cura 2", "cura 3", "cura 3"], [], "stella"],
	2: ["Mani veloci", ["osso 1", "xcura 2", "xcura 2", "xcura 2", "xcura 3", "xcura 3"], [1], ""],
	3: ["Sega da ossa", ["lama 1", "lama 1", "lama 2", "lama 2", "lama 3", "lama 3"], [2], ""],
	4: ["Vita liquida", ["vita 1", "vita 2", "vita 2", "vita 2", "vita 3", "vita 3"], [], "cons"],
	5: ["Nutrienti", ["osso 2", "cura 2", "cura 3", "ricura 1", "ricura 2", "loot 1"], [], "stella"],
	6: ["Tossine", ["osso 2", "osso 2", "vel 1", "vel 2", "vel 2", "vel 3"], [], "stella"],
	7: ["Zaino medico", ["cura 3", "cura 3", "cura 4", "cura 4", "cura 5", "cura 5"], [2], ""],
	8: ["Dardo velenoso", ["dardo 1", "dardo 2", "dardo 2", "dardo 2", "dardo 3", "dardo 3"], [], "cons"],
	9: ["Kit stimolanti", ["osso 1", "teschio 1", "buff 2", "buff 3", "buff 4", "buff 5"], [], "stella"],
	10: ["Kit chimico", ["osso 1", "teschio 1", "buffatt 2", "buffatt 2", "buffatt 3", "buffatt 3"], [9], ""],
	11: ["Zappatore", ["zap 3", "zap 4", "rian 3", "rian 4", "rian 4", "rian 5"], [7], ""],
	12: ["Celle energetiche", ["celle 1", "celle 2", "celle 2", "celle 3", "celle 3", "celle 3"], [], "cons"],
	13: ["Distillatore", ["osso 1", "ribuff 1", "ribuff 1", "ribuff 1", "ribuff 2", "ribuff 2"], [14], ""],
	14: ["Cintura di stimolanti", ["osso 1", "teschio 1", "buff 3", "buff 4", "buff 4", "buff 5"], [9], ""],
	15: ["Reattore a catena", ["osso 1", "osso 1", "recu 1", "recu 1", "boost 1", "boost 2"], [14], ""],
	16: ["Stimolante letale", ["teschio 1", "teschio 2", "perma 1", "perma 1", "perma 1", "perma 2"], [15], ""]}},
"tantrum": {"nome": "Tantrum", "ruolo": "Berserker", "forma": "m", "st": {"hp": 4, "des": 3, "att": 3, "dif": 0}, "ini": [3, 4, 4, 4, 5, 5], "col": "9aa4ae", "a": 4, "l": 2, "diff": 4,
	"motto": "Scrivere mi aiuta a restare calm... calm... GRAAAH!",
	"innata": ["Furia", "Prima della battaglia mette il dado FURIA! negli spazi Attivi, a 1.0."],
	"innata1": ["Furia senza paura", "Ignora tutti i Crolli."],
	"prof": {"Furioso": ["ee2a2e", [1, 2, 3, 4]], "Imitatore": ["4cb84a", [5, 6, 7]], "Schermagliatore": ["f79a1e", [9, 10, 11, 13, 14, 15]], "Consumabili": ["f5ea14", [8, 12, 16]]},
	"bp": {1: ["Arrabbiati", "Furia +0.2."], 2: ["Calmati", "Furia -0.2."], 4: ["Collezionista di asce", "Porta le Asce a 3."], 5: ["Riprendi fiato", "Cura 4 PF."]},
	"ab": {
	1: ["FURIA!", ["furia 0", "furia 1", "furia 2", "furia 3", "furia 4", "furia 5"], [], "inizio"],
	2: ["FUUURIA!", ["furia 0", "furia 1", "furia 2", "furia 3", "furia 4", "furia 5"], [1], ""],
	3: ["FUUUUURIA!", ["furia 0", "furia 1", "furia 2", "furia 3", "furia 4", "furia 5"], [2], ""],
	4: ["Gestione della rabbia", ["rab 1", "rab 1", "rab 2", "rab 2", "rab 3", "avanza 1"], [], "stella"],
	5: ["Come una viverna", ["osso 1", "ascia 1", "arvel 1", "arvel 2", "arvel 2", "arvel 2"], [], "stella"],
	6: ["Come un lupo", ["osso 1", "ascia 1", "sfer 2", "sfer 2", "sfer 2", "sfer 3"], [], "stella"],
	7: ["Come un coboldo", ["osso 1", "ascia 1", "duro 1", "duro 1", "duro 1", "duro 2"], [], "stella"],
	8: ["Asce", ["asce 0", "asce 1", "asce 2", "asce 3", "asce 3", "asce 3"], [], "inizio"],
	9: ["Intimidire", ["osso 1", "osso 1", "giu 3", "giu 3", "giu 7", "giu 7"], [], "stella"],
	10: ["Azzoppare", ["osso 1", "osso 1", "menoatt 1", "menoatt 1", "menoatt 1", "menoatt 1"], [], "stella"],
	11: ["Via selvaggia", ["osso 1", "osso 1", "disa 5", "disa 5", "disa 5", "disa 5"], [], "stella"],
	12: ["Corno del furioso", ["osso~ 1", "osso~ 1", "osso~ 1", "osso~ 1", "ispira 1", "stutti 5"], [], "cons"],
	13: ["Innervare", ["osso 1", "osso 1", "salto 1", "salto 1", "salto 1", "salto 1"], [9], ""],
	14: ["Rafforzare", ["osso 1", "osso 1", "piuatt 1", "piuatt 1", "piuatt 1", "piuattx 1"], [10], ""],
	15: ["Via degli Ebon", ["osso 1", "osso 1", "scher 1", "scher 1", "scher 1", "scher 1"], [11], ""],
	16: ["Conta dei caduti", ["morti 0", "morti 1", "morti 2", "morti 3", "morti 4", "morti 5"], [], "inizio"]}},
"stanza": {"nome": "Stanza", "ruolo": "Musicista", "set": "u", "forma": "m", "st": {"hp": 5, "des": 3, "att": 1, "dif": 1}, "ini": [2, 3, 4, 4, 4, 5], "col": "35b0a0", "a": 5, "l": 1, "diff": 4,
	"motto": "Quando chi comanda cancella la storia, niente conta più di una canzone.",
	"innata": ["Cantautrice", "Prima della battaglia tira il dado Liuta: è il suo Ritmo di partenza."],
	"innata1": ["Tessitrice di canzoni", "Dopo aver tirato il dado Liuta può alzarlo di 1."],
	"prof": {"Cantastorie": ["ee2a2e", [1, 11, 8]], "Musicoterapeuta": ["f79a1e", [6, 2, 5, 7, 10]], "Urlatrice": ["8a4fa8", [3, 4, 9]], "Metallara": ["4cc6e0", [13, 14, 15]], "Consumabili": ["f5ea14", [12, 16]]},
	"bp": {1: ["Accordatura", "+1 al dado Liuta o Amplificatore."], 3: ["Distorsione", "Attacca, avanza o sospendi una canzone negli spazi Attivi, senza spendere Destrezza."], 5: ["Schianto di liuta", "Danni al bersaglio pari a metà del Ritmo. Tutti i dadi Professione si esauriscono."]},
	"ab": {
	1: ["Ritmo e movimento", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 2", "nulla 0"], [], "stella"],
	2: ["Seconda occasione", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 3", "nulla 0"], [], "stella"],
	3: ["Il fiume profondo", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 2", "nulla 0"], [], "stella"],
	4: ["La Frattura di Daelore", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 2", "nulla 0"], [3], ""],
	5: ["Bellezza stordente", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 3", "nulla 0"], [], "stella"],
	6: ["Liuta", ["fuoco 2", "fuoco 3", "fuoco 3", "fuoco 4", "fuoco 4", "fuoco 5"], [], "inizio"],
	7: ["Mia per sempre", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 3", "fuoco 4", "nulla 0"], [], "stella"],
	8: ["Solo il tempo lo dirà", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 2", "nulla 0"], [11], ""],
	9: ["Dissenso dissonante", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "epico 1", "nulla 0"], [], "stella"],
	10: ["Sotto il vecchio zelfey", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 2", "nulla 0"], [], "stella"],
	11: ["L'assedio di Caron", ["fuoco 1", "fuoco 1", "fuoco 1", "fuoco 2", "fuoco 2", "nulla 0"], [], "stella"],
	12: ["Corde di liuta", ["osso 3", "osso 3", "osso 3", "osso 4", "osso 4", "osso 4"], [], "cons"],
	13: ["Lama della liuta", ["osso 2", "osso 2", "infetta 1", "infetta 1", "infetta 2", "infetta 2"], [], "stella"],
	14: ["Colpo elettrico", ["osso 2", "osso 2", "elettro 1", "elettro 1", "elettro 2", "elettro 3"], [13], ""],
	15: ["Fendente furioso", ["osso 2", "fende 1", "fende 1", "fende 1", "fende 2", "fende 2"], [14], ""],
	16: ["Amplificatore", ["fuoco 2", "fuoco 2", "fuoco 3", "fuoco 3", "fuoco 4", "fuoco 4"], [], "cons"]}},
"dusterg": {"nome": "Duster", "ruolo": "Sorella dei lupi", "set": "u", "forma": "m", "st": {"hp": 3, "des": 3, "att": 2, "dif": 1}, "ini": [3, 3, 4, 5, 5, 6], "col": "c81e64", "a": 4, "l": 2, "diff": 1,
	"motto": "Resta solo da capire se il colpo mortale lo do io o Nightshade.",
	"innata": ["Abitante dell'ombra", "Può schierarsi in qualunque posizione. Quando è ferita la lupa Nightshade balza in battaglia."],
	"innata1": ["Tessitrice d'ombre", "A inizio battaglia può diventare Intoccabile."],
	"prof": {"Assassina": ["ee2a2e", [1, 6, 7]], "Sopravvissuta": ["8a4fa8", [2, 3]], "Inventrice": ["f79a1e", [5, 9, 10, 11]], "Sorella dei lupi": ["4cc6e0", [13, 14, 15, 12, 16]], "Consumabili": ["f5ea14", [4, 8]]},
	"bp": {1: ["Istinto del branco", "Duster o Nightshade si sposta accanto all'altra. Duster può cambiare bersaglio."], 2: ["Pugnalata alle spalle", "2 Danni a un nemico adiacente sia a Duster sia a Nightshade."], 3: ["Al lupo, al lupo", "2 Danni Puri a Duster, che diventa Intoccabile."], 4: ["Scoperta fortunata", "Prende un dado Consumabile a scelta."]},
	"ab": {
	1: ["Pugnale di Duster", ["osso 1", "taglio 0", "taglio 0", "taglio 0", "taglio 1", "taglio 2"], [], "stella"],
	2: ["Esca e acciarino", ["falo 1", "falo 1", "falo 2", "falo 2", "falo 3", "falo 3"], [], "stella"],
	3: ["Finta morte", ["curas 2", "curas 2", "finta 1", "finta 1", "finta 1", "finta 1"], [2], ""],
	4: ["Radici amare", ["radici 1", "radici 1", "radici 2", "radici 2", "radici 2", "radici 3"], [], "cons"],
	5: ["Fumo in bottiglia", ["osso 1", "osso 1", "nebbia 1", "nebbia 1", "nebbia 1", "nebbia 1"], [], "stella"],
	6: ["Coltelli da lancio", ["osso 1", "lancio 1", "lancio 1", "lancio 2", "lancio 2", "lancio 2"], [1], ""],
	7: ["Vibrolama", ["osso 1", "vibro 1", "vibro 2", "vibro 2", "vibro 2", "vibro 3"], [6, 3], ""],
	8: ["Lama intinta", ["intinta 1", "intinta 1", "intinta 1", "intinta 2", "intinta 2", "intinta 2"], [], "cons"],
	9: ["Bracciali a infusione", ["osso 1", "osso 1", "bracc 2", "bracc 2", "bracc 2", "bracc 2"], [], "stella"],
	10: ["Micro impulsi", ["osso 1", "osso 1", "emp 5", "emp 5", "emp 5", "emp 5"], [9], ""],
	11: ["Celle D", ["osso 1", "cellad 1", "cellad 1", "cellad 2", "cellad 2", "cellad 3"], [10], ""],
	12: ["Istinto omicida", ["istinto 1", "istinto 2", "istinto 3", "istinto 4", "istinto 5", "istinto 6"], [15], "sale"],
	13: ["Nightshade", ["lupa 3", "lupa 3", "lupa 3", "lupa 6", "lupa 6", "lupa 6"], [], "inizio"],
	14: ["Promessa di preda", ["osso 1", "osso 1", "preda 2", "preda 2", "preda 2", "preda 2"], [], "stella"],
	15: ["Ferocia", ["osso! 2", "osso! 2", "osso! 2", "osso! 2", "feroce 1", "feroce 1"], [14], ""],
	16: ["Lupa alfa", ["alfa 1", "alfa 2", "alfa 3", "alfa 4", "alfa 5", "alfa 6"], [15], "sale"]}},
}

const ORDINE := ["boomer", "picket", "patches", "tantrum", "stanza", "dusterg"]

## Canzoni di Stanza: sezioni [effetto, valore, chi]. Chi: S Stanza, P Gruppo, T bersaglio, B nemici, A tutti, - nessuno.
const CANZONI := {
1: [["mov", 2, "S"], ["mov", 2, "P"], ["des", 1, "S"], ["des", 1, "P"], ["des", 2, "P"]],
2: [["ossa", 1, "S"], ["ossa", 1, "A"], ["ossa", 1, "S"], ["ossa", 1, "P"]],
3: [["frena", 1, "A"], ["disab", 1, "T"], ["frena", 1, "B"], ["disab", 5, "T"], ["frena", 2, "B"]],
4: [["danno", 1, "T"], ["danno", 1, "A"], ["danno", 2, "T"], ["danno", 1, "B"], ["danno", 4, "T"]],
5: [["scarica", 1, "-"], ["ferma", 1, "-"], ["stord", 1, "T"], ["stord", 5, "T"]],
7: [["trance", 1, "-"], ["trance", 3, "-"], ["trance", 5, "-"]],
8: [["cura", 1, "P"], ["rian", 1, "P"], ["cura", 2, "P"], ["rian", 2, "P"], ["cura", 3, "A"]],
9: [["inciampa", 1, "B"], ["inciampa", 1, "A"], ["inciampa", 1, "A"], ["inciampa", 2, "B"]],
10: [["buff", 1, "S"], ["cura", 1, "A"], ["buff", 1, "P"], ["buff", 2, "S"], ["buff", 2, "P"]],
11: [["pulisci", 1, "P"], ["dif", 1, "S"], ["pulisci", 1, "P"], ["dif", 1, "S"], ["bis", 1, "S"]]}
const CHI_CANTA := {"S": "Stanza", "P": "il Gruppo", "T": "il bersaglio", "B": "tutti i nemici", "A": "tutti", "-": ""}
const EFF_CANTO := {"mov": "muove di # posizioni gratis nel suo turno", "des": "+# Destrezza nel suo turno", "ossa": "mette 1 Ossa nel Piano di riserva a ogni turno", "frena": "-# al movimento nel suo turno", "disab": "Disabilita un nemico da # Punti o meno", "danno": "# Danni Puri", "scarica": "il nemico con meno Punti torna in cima alla Fila", "ferma": "nessun nemico entra dalla Fila", "stord": "Stordisce un nemico da # Punti o meno", "trance": "fai giocare un nemico da # Punti o meno come vuoi", "cura": "cura # PF", "rian": "rianima i KO con # PF", "inciampa": "# Danni Puri a chi tira Ossa nel suo turno", "buff": "+# PF bonus", "pulisci": "toglie e impedisce gli effetti negativi", "dif": "un dado Difesa #", "bis": "un altro turno subito dopo questo"}

static func testo_canto(n: int, sez: int) -> String:
	if sez <= 0: return "In pausa: nessun effetto."
	var c: Array = CANZONI[n][sez - 1]
	var t: String = EFF_CANTO[c[0]].replace("#", str(c[1]))
	var chi: String = CHI_CANTA[c[2]]
	return "%d: %s%s." % [sez, t, "" if chi == "" else " (%s)" % chi]

# spiegazione breve di ogni simbolo dei dadi (# = valore)
const FACCE := {
"osso": "Ossa: # nel Piano di riserva.", "osso!": "Ossa obbligatorie: # nel Piano di riserva, il dado si esaurisce.", "osso~": "Ossa riusabili: # nel Piano di riserva; dopo l'uso il dado torna pronto.",
"el": "# Elementi per le granate (spazio Bloccato).", "cas": "# Involucri per le granate (spazio Bloccato).", "mic": "# Micce per le granate (spazio Bloccato).", "conta": "Granate pronte: #.",
"fr": "# Danni alla posizione scelta e metà (per difetto) a tutte le unità adiacenti.", "bb": "# Danni a tutti i nemici.", "bbp": "# Danni a tutti i nemici e a tutto il Gruppo.",
"fumo": "Le prossime # volte che un nemico prende di mira questo Gearloc, lo manca.", "son": "Per # turni toglie gli effetti negativi al Gruppo e ne impedisce di nuovi.", "stu": "Stordisce un nemico da # Punti o meno.",
"nap": "All'inizio del turno del nemico: 2 Danni, per # round.", "napp": "Napalm 2 Danni per # round, ma 1 Danno anche a Boomer.", "dis": "Disabilita un nemico da # Punti o meno: le sue abilità sono sospese.",
"gran": "+# granate pronte.", "parti": "# componenti a scelta per le granate.", "buff": "# PF bonus.", "loot": "Pesca subito # Bottini.", "piu": "+# Danni a Frammentazione e Gran botto di questo turno.",
"hhg": "Prende la Santa Granata.", "e325": "Elemento 325: potenzia la Santa Granata.", "sbb": "Santa Granata: Danni a tutti i nemici.", "sfr": "Santa Granata: Danni alla posizione e metà alle adiacenti.",
"regen": "All'inizio di ogni turno cura # PF, per tutta l'Avventura.", "movk": "In ogni turno muovi di # posizioni gratis, per tutta l'Avventura.", "difk": "Riduce ogni Danno subito di #, per tutta l'Avventura.", "dank": "+# ai Danni contro il bersaglio, per tutta l'Avventura.", "scherk": "Scherno permanente: i nemici adiacenti devono attaccare Picket.",
"inter": "Le prossime # volte che questo alleato è preso di mira, Danni ed effetti vanno a Picket.", "birra": "PF a 1 per # round: non si perdono né si guadagnano PF.", "carne": "Cura # PF a Picket.", "difa": "Difesa speciale: para # Danni.", "addif": "Durante l'addestramento in Difesa ignori un Ossa.",
"scam": "Scambia posto con un'unità adiacente. Con un secondo Scambio: cura 3 l'alleato o 3 Danni al nemico.", "rush": "Muovi fino a 3 posizioni. Con una seconda Carica: 3 Danni a un nemico adiacente.", "rip": "Se un nemico adiacente ti prende di mira eviti tutto. Con una seconda Risposta: 3 Danni.",
"cura": "Cura # PF a un Gearloc.", "xcura": "Moltiplica per # un Kit medico o uno Zaino medico.", "lama": "# Danni al bersaglio.", "zap": "# Danni Puri a un nemico qualsiasi.", "rian": "Rianima un Gearloc KO con # PF.", "ricura": "Rilancia # volte un Kit medico o uno Zaino medico.",
"vel": "Veleno # al bersaglio.", "teschio": "# Danni Puri a Patches (obbligatorio).", "buffatt": "+# Attacco a un Gearloc per la battaglia.", "ribuff": "Rilancia # volte un dado stimolante.", "recu": "All'inizio del suo turno il Gearloc scelto cura # PF.", "boost": "All'inizio del suo turno il Gearloc scelto ricarica # PF bonus.",
"perma": "+# permanente al dado Salute di un Gearloc.", "vita": "Rianima un KO con # PF, o protegge un Gearloc dal prossimo KO.", "dardo": "Veleno # a un nemico qualsiasi.", "celle": "# Celle per Zappatore e Sovraccarico.",
"furia": "Furia.", "rab": "Furia più o meno.", "avanza": "Avanza al dado Furia successivo.", "ascia": "+# Asce.", "arvel": "Se un nemico adiacente ti colpisce: Veleno # a lui.", "sfer": "Se un nemico adiacente ti colpisce: # Danni a lui.", "duro": "Tempra per # round: perdi al massimo 1 PF per turno.",
"asce": "Asce pronte: #.", "giu": "A fine round il bersaglio scende di # posti nell'Iniziativa.", "menoatt": "Un nemico adiacente ha -# Attacco per la battaglia.", "disa": "Disabilita un nemico adiacente da # Punti o meno.", "ispira": "A fine round tutti i Gearloc salgono in cima all'Iniziativa.", "stutti": "Stordisce tutti i nemici da # Punti o meno.",
"salto": "Salta accanto a un nemico qualsiasi; puoi cambiare bersaglio.", "piuatt": "+# Attacco per la battaglia.", "piuattx": "+# Attacco per la battaglia e subito un tentativo di addestramento in Attacco.", "scher": "Scherno: i nemici adiacenti devono attaccarti.", "morti": "Nemici sconfitti: #. Si spendono per curarsi.",
"fuoco": "# Ritmo per questa battaglia: serve a suonare le canzoni.", "nulla": "Pausa: nessun effetto.", "epico": "Finale epico: tira il dado Bottino e ne prende il risultato.", "infetta": "1 Danno al bersaglio e Veleno #.", "elettro": "1 Danno al bersaglio e # Danni a un'unità adiacente al bersaglio.", "fende": "# Danni Puri al bersaglio.",
"taglio": "# Danni al bersaglio, che subisce Emorragia.", "lancio": "# Danni a un nemico non adiacente.", "vibro": "# Danni al bersaglio, 1 in più contro Krelln e Mech. Con una Cella D: Stordito (fino a 5 Punti).", "falo": "Solo nel Recupero: cura fino a # PF a un Gearloc o a Nightshade.", "curas": "Cura # PF a Duster.", "finta": "La prossima volta che Duster andrebbe KO resta a 2 PF e diventa Intoccabile.", "nebbia": "Quando vuoi nel tuo turno: Duster diventa Intoccabile.",
"bracc": "Il prossimo nemico che attacca Duster subisce # Danni. Con una Cella D: Stordito (fino a 5 Punti).", "emp": "Disabilita un nemico da # Punti o meno. Con una Cella D: anche Stordito.", "cellad": "# Celle D: potenziano Vibrolama, Bracciali e Micro impulsi.", "lupa": "Iniziativa di Nightshade.", "preda": "Su un nemico: Nightshade può saltargli accanto, e il suo prossimo attacco fa il doppio dei Danni.", "feroce": "Con Nightshade in campo: migliora subito Istinto omicida o Lupa alfa.",
"istinto": "Nightshade più forte.", "alfa": "+# Salute di Nightshade.", "radici": "Le prossime # volte Duster evita un effetto negativo.", "intinta": "Prima di tirare ne spendi 1: se nessun dado Attacco fa Ossa, il bersaglio prende Veleno pari ai dadi tirati (massimo 3)."}
const ISTINTO := {1: "Se un nemico adiacente ferisce Nightshade: 1 Danno a lui.", 2: "Se un nemico adiacente ferisce Nightshade: 2 Danni a lui.", 3: "Contrattacco 1, e Nightshade si cura dei Danni che fa.", 4: "Contrattacco 2, e Nightshade si cura dei Danni che fa.", 5: "+1 Attacco a Nightshade.", 6: "+2 Attacco a Nightshade."}

const PRIMO_COLPO := {
"boomer": "Prima la Salute, poi prova l'Attacco. Tra le abilità: Frammentazione subito, poi Perquisisci per avere sempre componenti. Cortina fumogena per stare tranquilla.",
"picket": "Destrezza a 3 prima di tutto, poi Salute, Attacco e Difesa. Linea Capitano all'inizio, poi Eroe: la sua Difesa è anche la sua arma migliore.",
"patches": "Un punto in Destrezza e uno in Attacco, poi Salute. Kit medico per primo, poi Nutrienti o Tossine (il Veleno passa la Pelle dura).",
"tantrum": "Salute a 5-6, Destrezza a 4, poi Attacco. Come un coboldo per resistere, poi Azzoppare o Via selvaggia; FUUURIA! quando hai preso la mano.",
"stanza": "Destrezza subito: le canzoni la spendono a ogni turno. Poi Attacco e ancora Destrezza. Mia per sempre è un'ottima prima canzone; Sotto il vecchio zelfey se fatichi a restare in piedi; La Frattura di Daelore per fare Danni.",
"dusterg": "Due punti Salute presto, poi Destrezza e un Attacco. Fumo in bottiglia per sopravvivere, Pugnale e linea Assassina per colpire. Verso il giorno 5 comincia a far crescere Nightshade."}

# ------------------------------------------------------------------ nemici
# [id, nome, punti, PF, ini, att (-1 = round), dif, forma m/d, tipo, bersaglio (w debole, f forte, n numero), abilità [[nome, valore, costo Ossa]], diagonale, nemici extra, copie]
const NEMICI := [
["orc_peon", "Orco bracciante", 1, 3, 3, 1, 0, "m", "orco", "w", [["rabbia", 1, 0]], 0, 0, 2],
["orc_grunt", "Orco fante", 1, 4, 2, 1, 1, "m", "orco", "f", [["razzia", 0, 0]], 0, 0, 1],
["clay_golem", "Golem d'argilla", 1, 5, 2, 1, 0, "m", "palude", "f", [["rompi", 0, 0]], 0, 0, 2],
["goblin_rioter", "Goblin facinoroso", 1, 3, 4, 1, 0, "m", "goblin", "w", [["dispetto", 1, 0]], 0, 0, 1],
["kobold_tracker", "Coboldo segugio", 1, 2, 6, -1, 0, "d", "squame", "w", [["tempra", 0, 0], ["crescendo", 0, 0]], 0, 0, 2],
["goblin_bomber", "Goblin bombarolo", 1, 3, 5, 1, 0, "d", "goblin", "2", [["dispetto", 1, 0], ["maldestro", 1, 1]], 0, 0, 2],
["troll_romper", "Troll scavezzacollo", 1, 3, 2, 1, 0, "m", "troll", "w", [["pelle", 1, 0], ["maldestro", 1, 1]], 0, 0, 2],
["kobold_greenthumb", "Coboldo giardiniere", 1, 3, 4, 1, 0, "m", "squame", "f", [["tempra", 0, 0]], 0, 0, 1],
["orc_scout", "Orco esploratore", 1, 3, 4, 1, 0, "d", "orco", "w", [["razzia", 0, 0]], 0, 0, 2],
["bog_pole", "Girino di palude", 1, 3, 3, 0, 0, "d", "palude", "2", [["veleno", 1, 0]], 0, 0, 1],
["dragon_whelp", "Cucciolo di drago", 1, 2, 5, 2, 1, "d", "squame", "f", [["indebolisci", 1, 0]], 0, 0, 1],
["troll_young", "Trollino", 1, 4, 3, 1, 1, "m", "troll", "w", [["maldestro", 1, 1]], 0, 0, 1],
["griffin_yearling", "Giovane grifone", 1, 2, 5, 2, 0, "m", "bestia", "w", [["volo", 0, 0]], 0, 0, 2],
["dragon_hatchling", "Draghetto", 1, 3, 6, 1, 0, "d", "squame", "w", [["vampa", 0, 0]], 0, 0, 1],
["bog_frog", "Rana di palude", 1, 4, 3, 0, 0, "m", "palude", "f", [["veleno", 2, 0]], 0, 0, 2],
["troll_brute", "Troll bruto", 1, 3, 1, 1, 1, "m", "troll", "f", [["pelle", 1, 0], ["maldestro", 1, 1]], 0, 0, 2],
["dire_pup", "Lupetto feroce", 1, 3, 3, 1, 0, "m", "bestia", "w", [["sferzata", 1, 0]], 0, 0, 2],
["goblin_sandbagger", "Goblin scansafatiche", 1, 2, 4, 1, 1, "d", "goblin", "w", [["dispetto", 1, 1]], 0, 0, 1],
["stone_golem", "Golem di pietra", 5, 7, 3, 3, 2, "m", "palude", "w", [["rompi", 0, 0], ["corrosivo", 0, 1]], 0, 0, 1],
["orc_warmonger", "Orco guerrafondaio", 5, 6, 4, 3, 2, "m", "orco", "f", [["razzia", 0, 0], ["scherno", 0, 1]], 0, 0, 1],
["griffin_howler", "Grifone urlatore", 5, 5, 5, 3, 0, "m", "bestia", "w", [["picchiata", 0, 0], ["volo", 0, 0], ["richiamo", 1, 0]], 0, 0, 2],
["kobold_elite", "Coboldo scelto", 5, 5, 3, -1, 0, "m", "squame", "2", [["tempra", 0, 0], ["crescendo", 0, 0]], 0, 0, 1],
["dragon_delinquent", "Drago teppista", 5, 7, 6, 2, 2, "d", "squame", "w", [["vampa", 0, 0], ["indebolisci", 2, 1]], 0, 0, 1],
["dire_wolf", "Lupo feroce", 5, 6, 4, 4, 0, "m", "bestia", "w", [["sferzata", 2, 0]], 0, 0, 1],
["orc_rager", "Orco furioso", 5, 5, 3, 2, 0, "m", "orco", "w", [["razzia", 0, 0], ["rabbia", 2, 0]], 0, 0, 2],
["goblin_alarmist", "Goblin allarmista", 5, 6, 6, 1, 2, "d", "goblin", "w", [["richiamo", 3, 0]], 0, 0, 2],
["troll_enforcer", "Troll picchiatore", 5, 5, 2, 3, 2, "m", "troll", "f", [["pelle", 1, 0], ["scherno", 0, 1]], 0, 0, 2],
["kobold_fanatic", "Coboldo fanatico", 5, 6, 3, 3, 0, "m", "squame", "f", [["tempra", 0, 0], ["ispira", 1, 0]], 0, 0, 1],
["goblin_sapper", "Goblin guastatore", 5, 5, 4, 3, 0, "m", "goblin", "w", [["dispetto", 2, 0], ["richiamo", 1, 0]], 0, 0, 2],
["owlbear", "Orsogufo", 5, 6, 4, 4, 0, "m", "bestia", "w", [["ispira", 1, 0], ["terrore", 0, 0]], 0, 0, 1],
["bog_lurk", "Acquattato di palude", 5, 6, 4, 0, 0, "d", "palude", "3", [["veleno", 2, 0]], 0, 0, 1],
["troll_sage", "Troll saggio", 5, 6, 4, 2, 1, "m", "troll", "f", [["pelle", 1, 0], ["ispira", 1, 1]], 0, 0, 1],
["manticore", "Manticora", 5, 6, 3, 0, 0, "d", "palude", "2", [["veleno", 2, 0], ["rabbia", 2, 0]], 0, 0, 1],
["bog_wyrm", "Verme di palude", 20, 9, 6, 1, 0, "d", "palude", "3", [["corrosivo", 0, 0], ["veleno", 2, 0]], 0, 0, 1],
["bone_dragon", "Drago d'ossa", 20, 8, 4, 3, 0, "d", "squame", "2", [["tempra", 0, 0], ["nonmorto", 0, 0]], 0, 0, 1],
["dire_alpha", "Capobranco feroce", 20, 7, 5, 4, 0, "m", "bestia", "w", [["sferzata", 3, 0], ["terrore", 0, 0], ["pelle", 2, 0]], 1, 1, 1],
["ferocious_owlbear", "Orsogufo inferocito", 20, 8, 6, 5, 0, "m", "bestia", "w", [["ispira", 2, 0], ["terrore", 0, 0], ["pelle", 2, 0]], 1, 1, 1],
["golden_golem", "Golem d'oro", 20, 9, 5, 5, 3, "m", "palude", "f", [["rompi", 0, 0], ["recupera", 2, 1]], 1, 1, 1],
["dragon_elder", "Drago anziano", 20, 8, 5, 3, 2, "d", "squame", "2", [["indebolisci", 2, 0], ["volo", 0, 0]], 0, 0, 1],
["honor_griffin", "Grifone d'onore", 20, 8, 5, 5, 0, "m", "bestia", "f", [["picchiata", 0, 0], ["volo", 0, 0], ["stordisci", 0, 2]], 1, 2, 1],
["nom", "Nom, il Capotroll", 0, 6, 2, 1, 1, "m", "troll", "f", [["pelle", 3, 0], ["recupera", 1, 0]], 1, 0, 0],
["drellen", "Drellen", 0, 8, 5, 3, 2, "m", "palude", "2", [["signorepalude", 0, 0]], 0, 0, 0],
["mulmesh", "Mulmesh", 0, 8, 6, 2, 0, "m", "bestia", "w", [["frenesia", 2, 0], ["ritirata", 0, 0], ["ombra", 0, 0]], 1, 0, 0],
["goblin_king", "Il Re Goblin", 0, 9, 5, 2, 3, "d", "goblin", "2", [["bum", 0, 0], ["kabum", 0, 1]], 0, 0, 0],
["gendricks", "Gendricks", 0, 9, 4, 3, 2, "d", "squame", "2", [["tempra", 0, 0], ["limita", 0, 1]], 0, 0, 0],
["marrow", "Marrow, Signore degli orchi", 0, 9, 5, 3, 3, "m", "orco", "f", [["razzia", 0, 0], ["chiamaorchi", 0, 1]], 0, 0, 0],
["duster", "Duster", 0, 9, 7, 3, 2, "m", "nessuno", "2", [["ombra", 0, 0], ["limita", 0, 0], ["nascondi", 0, 2]], 1, 0, 0],
["chimp_acrobat", "Scimpanzé acrobata", 1, 2, 4, 1, 0, "m", "bestia", "w", [["cieco", 1, 0], ["schiva", 0, 0]], 0, 0, 2, 0, "u"],
["chimp_halfwit", "Scimpanzé tontolone", 1, 3, 3, 0, 1, "m", "bestia", "f", [["cieco", 1, 0], ["branco", 0, 0]], 0, 0, 1, 0, "u"],
["minikin_monkey", "Scimmietta", 1, 3, 4, 1, 1, "d", "bestia", "w", [["sparisce", 0, 1]], 0, 0, 2, 0, "u"],
["timid_geophage", "Geofago timido", 1, 6, 2, 0, 1, "m", "bestia", "w", [["tesoro", 0, 0], ["fuga", 0, 0]], 0, 0, 1, 0, "u"],
["goblin_devastator", "Goblin devastatore", 1, 3, 4, 1, 1, "m", "goblin", "w", [["detona", 2, 0], ["maldestro", 1, 1]], 0, 0, 2, 0, "u"],
["goblin_broadcaster", "Goblin radiotelegrafista", 1, 1, 6, 1, 1, "d", "goblin", "w", [["richiamo", 2, 0]], 0, 0, 2, 0, "u"],
["goblin_dabbler", "Goblin dilettante", 1, 3, 2, 1, 0, "m", "goblin", "2", [["dispetto", 1, 0]], 0, 0, 1, 0, "u"],
["goblin_mutant", "Goblin mutante", 1, 4, 3, 1, 0, "m", "goblin", "f", [["dispetto", 1, 0]], 0, 0, 1, 0, "u"],
["plated_kobold", "Coboldo corazzato", 1, 3, 2, 1, 1, "m", "squame", "w", [["tempra", 0, 0]], 0, 0, 1, 0, "u"],
["dragon_bitty", "Draghino", 1, 3, 4, 1, 0, "m", "squame", "f", [["indebolisci", 1, 0]], 0, 0, 2, 0, "u"],
["kobold_tenderfoot", "Coboldo novellino", 1, 2, 2, -1, 0, "m", "squame", "w", [["tempra", 0, 0], ["crescendo", 0, 0]], 0, 0, 1, 0, "u"],
["kobold_collector", "Coboldo collezionista", 1, 3, 3, 1, 1, "m", "squame", "2", [["equip", 0, 0]], 0, 0, 2, 0, "u"],
["primate_trapsmith", "Primate trappolaio", 5, 6, 4, 3, 1, "m", "bestia", "f", [["trappola", 0, 0], ["cieco", 1, 0]], 0, 0, 2, 0, "u"],
["ape_impostor", "Scimmione impostore", 5, 5, 3, 2, 1, "d", "bestia", "2", [["sparisce", 0, 1], ["branco", 0, 0]], 0, 0, 1, 0, "u"],
["chimp_sentinel", "Scimpanzé sentinella", 5, 4, 6, 2, 1, "m", "bestia", "w", [["schiva", 0, 0], ["branco", 0, 0]], 0, 0, 1, 0, "u"],
["goblin_qguard", "Guardia della Regina", 5, 6, 3, 3, 1, "m", "goblin", "f", [["veleno", 1, 0], ["richiamo", 1, 0]], 0, 0, 1, 0, "u"],
["goblin_artificer", "Goblin artefice", 5, 4, 5, 2, 0, "m", "goblin", "w", [["equip", 0, 0], ["dispetto", 2, 0]], 0, 0, 2, 0, "u"],
["goblin_demolitionist", "Goblin demolitore", 5, 6, 3, 2, 1, "d", "goblin", "2", [["dispetto", 1, 0]], 0, 0, 1, 0, "u"],
["dragon_grounder", "Drago da terra", 5, 7, 5, 3, 2, "m", "squame", "w", [["indebolisci", 2, 0]], 0, 0, 2, 0, "u"],
["dragon_breecher", "Drago sfondatore", 5, 6, 5, -1, 1, "d", "squame", "3", [["crescendo", 0, 0], ["maldestro", 2, 1]], 0, 0, 1, 0, "u"],
["dragon_juvenile", "Drago adolescente", 5, 5, 4, 3, 2, "d", "squame", "f", [["sangue", 0, 0], ["maldestro", 1, 0]], 0, 0, 1, 0, "u"],
["guru_toblin", "Guru goblin Toblin", 20, 8, 5, 3, 2, "m", "goblin", "f", [["inganno", 0, 0], ["detona", 5, 0], ["maldestro", 1, 1]], 1, 0, 1, 0, "u"],
["guru_gwins", "Guru goblin Gwins", 20, 6, 6, 2, 1, "d", "goblin", "2", [["inganno", 0, 0], ["dispetto", 2, 0], ["equip", 0, 0]], 0, 0, 1, 0, "u"],
["abrogator", "Abrogatore", 20, 6, 5, -2, 2, "m", "squame", "f", [["tempra", 0, 0], ["assalto", 0, 0]], 0, 1, 1, 0, "u"],
["mechorilla", "Mechorilla", 20, 8, 5, 3, 5, "m", "bestia", "w", [["trappola", 0, 0], ["ripara", 2, 0], ["disordine", 0, 1]], 1, 1, 1, 1, "u"],
["furious_gorilla", "Gorilla furioso", 20, 9, 4, 4, 2, "m", "bestia", "f", [["sangue", 0, 0], ["schiva", 0, 0]], 1, 1, 1, 0, "u"],
["kobold_ironclad", "Coboldo di ferro", 20, 8, 4, -1, 2, "m", "squame", "2", [["tempra", 0, 0], ["crescendo", 0, 0]], 1, 0, 1, 0, "u"],
["krelln_largemouth", "Krelln boccalone", 3, 2, 4, 2, 0, "m", "krelln", "2", [["sommergi", 0, 0]], 0, 0, 1, 0, "u"],
["krelln_lurer", "Krelln lampara", 3, 4, 4, 2, 0, "m", "krelln", "w", [["scossa", 1, 0]], 0, 0, 1, 0, "u"],
["krelln_skittish", "Krelln fifone", 3, 5, 2, 1, 0, "m", "krelln", "w", [["tesoro", 0, 0], ["fuga", 0, 0]], 0, 0, 1, 0, "u"],
["krelln_undertoad", "Krelln rospo di fondo", 3, 5, 2, 1, 1, "m", "krelln", "f", [["veleno", 2, 0]], 0, 0, 1, 0, "u"],
["krelln_waterwraith", "Krelln spettro d'acqua", 3, 4, 3, 1, 0, "m", "krelln", "2", [["veleno", 1, 0]], 0, 0, 1, 0, "u"],
["mech_swarm", "Sciame mech", 3, 4, 1, -2, 1, "m", "mech", "w", [["assalto", 0, 0], ["ripara", 1, 0]], 0, 0, 1, 1, "u"],
["mech_darter", "Mech guizzante", 3, 2, 4, 1, 3, "m", "mech", "w", [["ripara", 1, 0], ["scambia", 0, 0]], 0, 0, 1, 1, "u"],
["abom_prototype", "Prototipo dell'Abominio", 3, 3, 3, 1, 2, "m", "mech", "f", [["ripara", 2, 0], ["disordine", 0, 1]], 0, 0, 1, 1, "u"],
["spiderbot", "Ragnobot 4.0", 3, 3, 2, 1, 2, "d", "mech", "f", [["equip", 0, 0], ["sangue", 0, 0]], 0, 0, 1, 1, "u"],
["mech_hound", "Segugio mech", 3, 3, 3, 2, 2, "m", "mech", "w", [["scambia", 0, 0], ["disordine", 0, 1]], 0, 0, 1, 1, "u"],
["tent1", "Tentacolo 1", 0, 1, 3, 1, 0, "m", "krelln", "w", [], 0, 0, 0, 0, "u"],
["tent2", "Tentacolo 2", 0, 2, 2, 1, 0, "m", "krelln", "f", [["sommergi", 0, 0], ["maldestro", 1, 1]], 0, 0, 0, 0, "u"],
["tent3", "Tentacolo 3", 0, 3, 3, 1, 1, "m", "krelln", "w", [["maldestro", 1, 1]], 0, 0, 0, 0, "u"],
["tent4", "Tentacolo 4", 0, 4, 4, 2, 1, "m", "krelln", "f", [["scossa", 1, 0]], 0, 0, 0, 0, "u"],
["tent5", "Tentacolo 5", 0, 5, 3, 2, 2, "m", "krelln", "f", [["sommergi", 0, 0]], 0, 0, 0, 0, "u"],
["tent6", "Tentacolo 6", 0, 6, 3, 2, 1, "m", "krelln", "2", [["veleno", 2, 0]], 0, 0, 0, 0, "u"],
["tent7", "Tentacolo 7", 0, 7, 4, 3, 0, "m", "krelln", "2", [["scossa", 1, 0], ["sommergi", 0, 0]], 0, 0, 0, 0, "u"],
["tent8", "Tentacolo 8", 0, 8, 5, 3, 2, "m", "krelln", "w", [["scossa", 1, 0], ["veleno", 2, 0]], 0, 0, 0, 0, "u"],
["barnacle", "Barnacle", 0, 8, 4, 1, 1, "m", "krelln", "f", [["abissi", 0, 0]], 0, 0, 0, 0, "u"],
["goblin_queen", "La Regina Goblin", 0, 6, 5, 1, 1, "d", "goblin", "2", [["dispetto", 1, 0], ["scortata", 0, 0]], 0, 0, 0, 0, "u"],
["volkesh", "Vol'Kesh", 0, 7, 5, 3, 2, "m", "squame", "f", [["pelle", 1, 0], ["trespolo", 0, 0]], 1, 0, 0, 0, "u"],
["kollossum", "Kollossum", 0, 8, 6, 1, 1, "m", "bestia", "f", [["cieco", 3, 0], ["regiungla", 0, 0], ["recupera", 1, 0]], 1, 0, 0, 0, "u"],
["nobulous", "Nobulous", 0, 5, 2, 1, 1, "d", "mech", "w", [["tempra", 0, 0]], 0, 0, 0, 0, "u"],
["abominio", "L'Abominio", 0, 5, 4, 2, 2, "m", "mech", "f", [["ripara", 2, 0], ["scambia", 0, 0]], 0, 0, 0, 1, "u"],
]

const ABILITA := {
"rabbia": ["Rabbia #", "Se non ha tutti i PF, tira # dadi Attacco in più."], "razzia": ["Razzia", "+1 dado Attacco per ogni altro Orco sul tappeto."], "rompi": ["Rompi", "I dadi Attacco che gli tolgono PF si esauriscono per la battaglia."],
"dispetto": ["Dispetto #", "Toglie # dadi dagli spazi Attivi del bersaglio."], "tempra": ["Tempra", "Perde al massimo 1 PF per turno, anche dai Danni Puri."], "crescendo": ["Crescendo", "Il suo Attacco è uguale al numero del round (Fatica: 5)."],
"maldestro": ["Maldestro #", "Si infligge # Danni Puri."], "pelle": ["Pelle dura #", "Ignora i primi # Danni di ogni turno (non quelli Puri)."], "veleno": ["Veleno #", "Il bersaglio subisce # Danni Puri a inizio turno, poi il Veleno cala di 1."],
"indebolisci": ["Indebolisci #", "-# Destrezza nel prossimo turno del bersaglio."], "volo": ["Volo", "A fine turno prende il volo (o atterra): in volo non può essere preso di mira."], "vampa": ["Vampa", "I suoi Danni colpiscono anche tutte le unità adiacenti al bersaglio."],
"sferzata": ["Sferzata #", "Se un'unità adiacente gli toglie PF, le infligge # Danni."], "corrosivo": ["Corrosivo", "A fine turno i dadi Difesa Attivi rimasti al bersaglio si esauriscono."], "scherno": ["Scherno", "Fino al suo prossimo turno i Gearloc adiacenti devono attaccare lui."],
"picchiata": ["Picchiata", "Se è in volo a inizio turno, piomba accanto al Gearloc più debole."], "richiamo": ["Richiamo #", "A inizio turno, per # round, aggiunge un nemico inferiore in fondo alla Fila."], "ispira": ["Ispira #", "Il nemico successivo gioca subito dopo di lui con # dadi Attacco in più."],
"terrore": ["Terrore", "Chi lo attacca non può prenderlo di mira nel turno successivo."], "nonmorto": ["Non morto", "La prima volta che è sconfitto torna in cima alla Fila: rientra con 2 PF e Attacco doppio."], "recupera": ["Recupera #", "Recupera # PF."], "stordisci": ["Stordisci", "Il bersaglio perde il prossimo turno."],
"signorepalude": ["Signore della palude", "Non perde PF finché ci sono altri nemici della Palude. Il Veleno non ha effetto."], "frenesia": ["Frenesia 2", "Se tutti i dadi Attacco colpiscono, li ritira e somma i Danni."], "ritirata": ["Ritirata", "Se inizia il turno con 3 PF o meno torna in cima alla Fila e recupera tutti i PF."],
"ombra": ["Nell'ombra", "Può essere preso di mira solo da unità adiacenti."], "bum": ["Bum", "I suoi Danni colpiscono per metà anche le unità adiacenti al bersaglio."], "kabum": ["Kabum", "Prima dei Danni scaglia i Gearloc nelle posizioni più lontane da lui."],
"limita": ["Limita", "Il bersaglio toglie un dado Caratteristica per il resto della battaglia."], "chiamaorchi": ["Chiama gli orchi", "1 Ossa: un Orco da 1 Punto in cima alla Fila. 2 Ossa: uno da 5 Punti."], "nascondi": ["Nasconditi", "Intoccabile fino al suo prossimo turno."],
"cieco": ["Colpo cieco #", "A inizio turno fa # Danni all'unità adiacente più forte."], "schiva": ["Schivata", "I dadi Attacco non gli tolgono PF: servono abilità, bottini o Piani di riserva."], "branco": ["Una sola mente", "Nel suo turno ogni altra Bestia tira 1 dado Attacco contro i suoi bersagli."], "sparisce": ["Intoccabile", "Diventa Intoccabile fino al suo prossimo turno."],
"tesoro": ["Tesoro", "Quando è sconfitto lascia il dado Bottino nella sua posizione: chi gli è accanto lo raccoglie con 1 Destrezza."], "fuga": ["Fuga", "Alla fine dei round 2 e 5 scappa, e il Gearloc più vicino con un Bottino ne scarta uno."], "detona": ["Detona #", "Dopo essersi mosso, se ha perso PF esplode: # Danni Puri a tutte le unità adiacenti."], "equip": ["Equipaggiamento", "Quando entra tira un D6. 1-2: +2 PF. 3-4: +1 Attacco. 5-6: +2 Iniziativa."],
"assalto": ["Assalto", "Il suo Attacco è uguale ai PF che ha."], "ripara": ["Si ripara #", "A inizio turno rimette # di Corazza, fino al suo valore."], "scambia": ["Scambio", "A fine turno scambia posto con l'unità avversaria più vicina."], "disordine": ["Disordine", "A fine round si passa subito alla Fatica."], "sangue": ["Emorragia", "Il bersaglio subisce 1 Danno Puro a ogni inizio turno, per tutta la battaglia."],
"sommergi": ["Sommersione", "Invece di muoversi tira un D6 e riemerge in quella posizione d'acqua."], "scossa": ["Scossa #", "Il bersaglio esaurisce # dadi abilità pronti."], "trappola": ["Trappola", "Quando entra (non in acqua) un Gearloc tira un D6. 1-2: Veleno. 3-4: niente abilità nel round 1. 5-6: scende di 2 posti nell'Iniziativa."], "inganno": ["Inganno", "Quando entra, l'altro Guru va in cima alla Fila. Con tutti e due in campo i Danni a uno colpiscono l'altro."],
"abissi": ["Negli abissi", "A fine round, se in Fila ci sono ancora Tentacoli, torna in fondo alla Fila con tutti i PF."], "scortata": ["Scortata", "Può essere presa di mira solo da unità adiacenti e non può essere sconfitta finché c'è la sua Guardia."], "trespolo": ["Trespolo di pietra", "Non può essere presa di mira prima del round uguale al numero di Gearloc."], "regiungla": ["Re della giungla", "Può essere preso di mira solo quando non ci sono altri nemici sul tappeto."]}

const EFFETTI := {"rovente": "Pelle rovente", "incendiato": "In fiamme", "preda": "Promessa di preda", "perla": "Spaventato", "fermo": "Bloccato", "veleno": "Veleno", "sangue": "Emorragia", "debole": "Indebolito", "stordito": "Stordito", "disabile": "Disabilitato", "terrore": "Atterrito", "scherno": "Scherno", "intoccabile": "Intoccabile", "volo": "In volo", "napalm": "Napalm", "argento": "Manto d'argento"}
const NEGATIVI := ["veleno", "sangue", "debole", "stordito", "disabile", "terrore"]

# ------------------------------------------------------------------ Tiranni
const TIRANNI := {
"nom": {"nome": "Nom", "titolo": "A mazzate con Nom", "prog": 6, "giorni": 8, "tipi": ["troll", "orco", "squame"], "durata": 1, "inc": ["nom1"],
	"storia": "Il Capotroll della regione di Shalefist non è un genio, ma nessuno ha mai osato dirglielo. Rinchiude in gabbia chi lo fa arrabbiare e lo affronta, uno alla volta.",
	"regole": "Fila: Punti Nemico (in solitario nessuno), Nom in fondo. Sul tappeto c'è un solo Gearloc alla volta: quando va KO entra il prossimo.",
	"dado": ["mangia", "clava", "clava", "mangia", "clava", "clava"], "facce": {"mangia": ["Om Nom", "Toglie tutti i dadi Difesa al bersaglio prima dei Danni."], "clava": ["Mazza del tuono", "Dopo l'attacco scaglia il bersaglio il più lontano possibile: 1 Danno Puro."]}},
"drellen": {"nome": "Drellen", "titolo": "La battaglia della palude", "prog": 6, "giorni": 10, "tipi": ["palude", "goblin", "bestia"], "durata": 2, "inc": ["drellen1"],
	"storia": "Esiliato da Obendar nelle paludi velenose per ragioni che nessuno vuole ricordare. Non è morto: è pelle, ossa e rancore, e nella palude prospera.",
	"regole": "Drellen in corsia 1, due nemici della Palude in corsia 2 e 3 (da 1 Punto in 1-2, da 5 in 3-4). Fila: Punti Nemico (in solitario nessuno). Muoversi costa 2 Destrezza.",
	"dado": ["ampolla", "veleno", "veleno", "ampolla", "ampolla", "veleno"], "facce": {"ampolla": ["Potenzia veleno", "Il Veleno già presente sui bersagli sale a 3."], "veleno": ["Veleno 2", "Avvelena i bersagli con Veleno 2."]}},
"mulmesh": {"nome": "Mulmesh", "titolo": "Guerra a mezzanotte", "prog": 6, "giorni": 9, "tipi": ["bestia", "palude", "squame"], "durata": 2, "inc": ["mulmesh1"],
	"storia": "Un tempo era umano. Ora è un mannaro divorato dalla fame di ciò che era, e la sfoga su chiunque gli capiti a tiro.",
	"regole": "Fila: Punti Nemico (in solitario nessuno), con in cima le bestie raccolte lungo il viaggio e Mulmesh in fondo.",
	"dado": ["argento", "argento", "ululato", "ululato", "argento", "ululato"], "facce": {"argento": ["Manto d'argento", "Fino al suo prossimo turno i dadi Attacco non gli fanno Danni."], "ululato": ["Ululato", "I suoi compagni salgono di 1 posto nell'Iniziativa, mai sopra di lui."]}},
"goblin_king": {"nome": "Il Re Goblin", "titolo": "Il gioco del trono", "prog": 8, "giorni": 12, "tipi": ["goblin", "troll", "palude", "bestia"], "durata": 4, "inc": ["re1", "re2"],
	"storia": "Governa Warspire col terrore. I suoi seguaci sono fedelissimi: chi sgarra trova una bomba nello zaino.",
	"regole": "Il Re siede su un Trono da 3 PF nella posizione a distanza della corsia 1. Il Trono subisce Danni solo da unità adiacenti e va distrutto prima di ferire il Re. Fila: Punti Nemico (in solitario nessuno).",
	"dado": ["corno", "corno", "bomba", "corno", "corno", "bomba"], "facce": {"corno": ["Aiuto!", "Aggiunge un nemico in fondo alla Fila (da 1 Punto in 1-2, da 5 in 3-4)."], "bomba": ["Bomba sbadata", "3 Danni al nemico più forte e a tutte le unità adiacenti."]}},
"gendricks": {"nome": "Gendricks", "titolo": "La statua di squame", "prog": 8, "giorni": 10, "tipi": ["squame", "palude", "orco", "troll"], "durata": 3, "inc": ["gend1", "gend2"],
	"storia": "Brucerebbe i suoi stessi simili pur di vincere. Si dice che nella sua tana ci siano pilastri misteriosi comandati dal suo bastone. Nessuno è tornato a confermarlo.",
	"regole": "Fila: Punti Nemico (in solitario nessuno), più un coboldo da 1 Punto e Gendricks in cima.",
	"dado": ["sfera 2", "sfera 4", "mander", "sfera 1", "sfera 3", "mander"], "facce": {"sfera": ["Attiva la Sfera", "Compare una Sfera da 4 PF nella corsia indicata. Finché c'è, ogni Ossa tirato da un Gearloc gli costa 1 Danno."], "mander": ["Coboldo flambé", "1 Danno al coboldo più debole, che balza sul Gearloc più vicino e gli fa 2 Danni."]}},
"marrow": {"nome": "Marrow", "titolo": "L'ascia di fuoco", "prog": 10, "giorni": 12, "tipi": ["orco", "goblin", "palude", "squame"], "durata": 5, "inc": ["marrow1", "marrow2"],
	"storia": "Non ha mai perso una battaglia. Maneggia senza fatica un'ascia grande quanto un Gearloc arrabbiato e aspetta il momento giusto per scatenare i suoi.",
	"regole": "Marrow nella posizione a distanza della corsia 3. Fila: Punti Nemico (in solitario nessuno).",
	"dado": ["rabbia", "cranio", "cranio", "rabbia", "rabbia", "cranio"], "facce": {"cranio": ["Spaccacrani", "In questo turno i Danni di Marrow sono Puri."], "rabbia": ["Furia di sangue", "Toglie gli effetti da Marrow, che arretra di 2 posizioni verso la corsia 3 e recupera 3 PF."]}},
"duster": {"nome": "Duster", "titolo": "Lo scontro finale", "prog": 10, "giorni": 13, "tipi": ["goblin", "troll", "palude", "bestia", "squame"], "durata": 6, "inc": ["duster1", "duster2", "duster3"],
	"storia": "Salita al potere eliminando in silenzio il vecchio signore di Ebonhart. Cerca qualcosa, e nessuno sa che cosa.",
	"regole": "Fila: tanti nemici quanti siete (da 1 Punto in 1-2, da 5 in 3-4), Duster in cima. Duster gioca per prima.",
	"dado": ["mantello", "mantello", "pugnale", "mantello", "mantello", "pugnale"], "facce": {"mantello": ["Cappa e spada", "Con 2 o più Gearloc sul tappeto toglie il prossimo nell'Iniziativa e prende il suo posto. Rientra quando un compagno va KO."], "pugnale": ["Pugnale di Duster", "Emorragia ai bersagli feriti in questo turno."]}},
"barnacle": {"nome": "Barnacle", "titolo": "La marea dei tentacoli", "set": "u", "prog": 5, "giorni": 8, "tipi": ["squame", "bestia", "goblin"], "durata": 1, "inc": ["barn1", "barn2"],
	"storia": "Di chi abita gli abissi di Daelore si sa poco. Nelle taverne si mormora che Barnacle protegga qualcosa di grande valore, ma dopo la terza birra lo dicono di tutti.",
	"regole": "Battaglia in acqua. Tentacoli 1-4 nelle posizioni d'acqua; in Fila i Tentacoli 5-6 (2 Gearloc), 5-7 (3) o 5-8 (4), con Barnacle in fondo.",
	"dado": ["ritira", "avvolgi", "avvolgi", "ritira", "ritira", "avvolgi"], "facce": {"ritira": ["Recupero", "Un Tentacolo ferito lascia il tappeto e torna in Fila."], "avvolgi": ["Stretta", "Il Gearloc più forte accanto a un Tentacolo finisce in acqua."]}},
"goblin_queen": {"nome": "La Regina Goblin", "titolo": "Bombe, salvate la Regina", "set": "u", "prog": 6, "giorni": 9, "tipi": ["squame", "goblin"], "durata": 2, "inc": ["regina1"],
	"storia": "Conosce bene la natura dei suoi goblin, e per questo si fa proteggere da altri. Morto il marito, trama da sola nelle grotte del sud.",
	"regole": "Fila: Punti Nemico (in solitario nessuno). La Regina sta nella posizione a distanza della corsia 3. La sua Guardia pattuglia al centro, tra due rocce: dopo il turno di ogni unità si sposta di 1, scansa chi trova e attacca.",
	"dado": ["adunata", "bomba 2", "bomba 4", "adunata", "adunata", "bomba 6"], "facce": {"adunata": ["Adunata reale", "Se la Guardia non c'è, torna sul tappeto."], "bomba": ["Bomba a orologeria", "Finisce sotto l'unità più forte ed esplode all'inizio del round dopo: Danni pieni lì e metà attorno."]}},
"volkesh": {"nome": "Vol'Kesh", "titolo": "La vetta di cenere", "set": "u", "prog": 7, "giorni": 11, "tipi": ["squame", "bestia"], "durata": 3, "inc": ["volk1", "volk2"],
	"storia": "Prima voci, poi villaggi in cenere. La dragonessa regna dall'alto di Elder Point con un esercito di coboldi e vuole la fine di ogni altra razza.",
	"regole": "Fila: Punti Nemico (in solitario nessuno), Vol'Kesh in cima. All'inizio di ogni round tira un D6: una palla di fuoco cade su quella posizione laterale, 1 Danno lì e a ogni posizione adiacente.",
	"dado": ["scaglie", "anello", "anello", "scaglie", "anello", "incendia"], "facce": {"scaglie": ["Pelle rovente", "Fino al suo prossimo turno, chi la ferisce da adiacente subisce gli stessi Danni."], "anello": ["Anello di fuoco", "2 Danni Puri a tutte le unità non adiacenti."], "incendia": ["Dare fuoco", "L'unità adiacente più forte subirà 3 Danni Puri all'inizio del suo turno."]}},
"kollossum": {"nome": "Kollossum", "titolo": "Il peso di due cervelli", "set": "u", "prog": 5, "giorni": 7, "tipi": ["bestia", "goblin"], "durata": 1, "inc": ["koll1"],
	"storia": "Un gorilla enorme con un secondo cervello in un barattolo sulla schiena. Chi comanda chi? Nessuno è rimasto abbastanza a lungo per chiederlo.",
	"regole": "Fila: Punti Nemico (in solitario nessuno), più un nemico da 1 Punto per Gearloc, Kollossum in cima. I Gearloc scelgono quando entrare, e i nemici normali sul tappeto non superano mai il numero dei Gearloc in campo.",
	"dado": ["sinapsi", "sfida", "sfida", "sinapsi", "sinapsi", "sfida"], "facce": {"sinapsi": ["Sinapsi", "Il Gearloc più debole si sposta accanto al compagno più vicino e lo attacca con tutti i suoi dadi Attacco."], "sfida": ["Sfida", "Bestie da 1 Punto in Fila finché sono tre."]}},
"nobulous": {"nome": "Nobulous", "titolo": "Spezzare l'immortale", "set": "u", "prog": 7, "giorni": 10, "tipi": ["squame", "bestia", "goblin"], "durata": 4, "inc": ["nob1", "nob2"],
	"storia": "Il più anziano del Consiglio dei Gearloc, e a sentire lui il più anziano di sempre. Cerca l'immortalità e non gli importa sulla pelle di chi.",
	"regole": "Fila: Punti Nemico e due Mech (in solitario nessuno), con l'Abominio in fondo. Quando l'Abominio cade la prima volta arriva Nobulous, e l'Abominio con lui. I loro dadi Tiranno giocano turni propri in fondo all'Iniziativa. Sconfitto Nobulous, avete vinto.",
	"dado": ["riavvia", "infarto", "esplode", "riavvia", "infarto", "esplode"], "facce": {"riavvia": ["Aggiorna", "Se l'Abominio è sconfitto torna in cima alla Fila; se è in campo recupera tutti i PF."], "infarto": ["Attaccocardia", "Nobulous gioca subito un turno con 2 dadi Attacco in più."], "esplode": ["Detonazione", "L'Abominio salta in aria: 2 Danni a ogni unità adiacente."]}},
}
const DADO_ABOM := ["overclock", "codice", "chiave", "overclock", "codice", "chiave"]
const FACCE_ABOM := {"chiave": ["Riavvio", "L'Abominio torna in cima alla Fila."], "codice": ["Codice maligno", "Il Gearloc più forte tira un dado Veleno e ne subisce l'effetto."], "overclock": ["Overclock", "L'Abominio gioca subito un turno."]}
const ORDINE_T := ["nom", "drellen", "mulmesh", "gendricks", "goblin_king", "marrow", "duster", "barnacle", "kollossum", "goblin_queen", "volkesh", "nobulous"]

# ------------------------------------------------------------------ bottini: id -> [nome, testo, usi (0 = permanente), pesante, copie, indice immagine]
const BOTTINI := {
"razzo": ["Razzo diversivo", "Prima di una battaglia con Punti Nemico: riducili di 3.", 1, 0, 1, 0],
"scoperta": ["Scoperta fortunata", "Prendi un tuo dado Consumabile e mettilo sulla plancia.", 1, 0, 7, 1],
"carnepalude": ["Carne fresca di palude", "In battaglia: cura 5 PF, poi Veleno 2 su di te.", 1, 0, 1, 7],
"braccio": ["Braccio meccanico", "Se un addestramento fallisce puoi ritentare.", 2, 0, 1, 8],
"incenso": ["Incenso infuso", "Nel tuo turno tira 2 dadi Attacco in più (senza Destrezza).", 1, 0, 1, 9],
"stufato": ["Stufato dell'ultima battaglia", "7 PF nella pentola, 1 si guasta ogni giorno. Fuori battaglia ogni Gearloc può mangiarne quanti ne vuole.", 0, 0, 1, 10],
"grimaldello": ["Grimaldello automatico", "Durante uno scasso superi una serratura da 4 o meno senza dadi.", 1, 0, 1, 11],
"bacche": ["Bacche miste", "Cura 3 PF in battaglia, 5 fuori.", 1, 0, 2, 12],
"multiuso": ["Attrezzo multiuso", "Durante uno scasso, di chiunque: +1 a un dado Azione.", 3, 0, 1, 14],
"erbe": ["Erbe di oggot", "Cura 1 PF in battaglia.", 3, 0, 2, 15],
"palanchino": ["Palanchino", "Durante uno scasso: +2 a un dado Azione.", 2, 0, 1, 17],
"minotauro": ["Minotauro Rosso", "Ignora 1 Ossa in un addestramento.", 1, 0, 1, 18],
"riflessi": ["Polvere dei riflessi", "Rilancia un dado nel tuo turno.", 2, 0, 1, 19],
"brocchiere": ["Brocchiere rinforzato", "A ogni tiro aggiungi 1 dado Difesa gratis. Pesante.", 0, 1, 1, 20],
"occhiali": ["Occhiali arrugginiti", "A fine round guadagni 3 posti nell'Iniziativa.", 2, 0, 1, 21],
"coltello": ["Coltello da scuoio", "Scegli il tipo di un nemico appena sconfitto: nella prossima battaglia quel tipo è Sorpreso.", 3, 0, 1, 22],
"bastone": ["Bastone d'allenamento", "Ignora 1 Ossa in ogni tuo addestramento. Pesante.", 0, 1, 1, 23],
"martello": ["Martello di pietra", "Durante uno scasso: +4 a un dado Azione.", 1, 0, 1, 24],
"mappa": ["Mappa sbrindellata", "A inizio giornata pesca un Incontro in più: ne scegli uno, l'altro va in fondo.", 1, 0, 1, 25],
"gemma": ["Gemma di Tewaren", "Durante il Recupero scambiala con un Tesoro.", 1, 0, 2, 26],
"asce": ["Asce da lancio", "Nel tuo turno tira 1 dado Attacco contro un'unità qualsiasi (senza Destrezza).", 2, 0, 1, 28],
"mappatesoro": ["Mappa del tesoro", "Mescola «La porta d'ebanite» nel mazzo Incontri, se non è già stata completata.", 1, 0, 1, 29],
"pezzi": ["Pezzi di ricambio", "Nel tuo turno recupera 1 dado esaurito, anche di un compagno.", 1, 0, 2, 30],
"radice": ["Radice di zelfey", "Per tutta la battaglia cura 1 PF all'inizio di ogni round. Poi si scarta.", 1, 0, 1, 32],
"semi": ["Semi di zelfey", "Cura 2 PF a un Gearloc qualsiasi.", 1, 0, 2, 33],
"birratroll": ["Birra dei troll", "Fuori battaglia: +1 permanente al dado Salute, ma inizi la prossima battaglia con 3 PF in meno.", 1, 0, 1, 35],
"spiriti": ["Spiriti di Ebon", "Quando un nemico ti applicherebbe un effetto, lo impedisci.", 1, 0, 1, 36],
"armatura": ["Armatura da predone", "Sui tuoi dadi Difesa gli 1 diventano 2 e le Ossa diventano 1. Pesante.", 0, 1, 1, 37],
"meccanica": ["Assistenza meccanica", "+3 Destrezza per questo turno.", 1, 0, 1, 38],
"acqua": ["Acqua miracolosa", "Contiene 2 PF: curati in battaglia o fuori.", 1, 0, 0, 12],
"bombaRe": ["La bomba del Re", "All'inizio della battaglia contro il Re Goblin distrugge subito il Trono.", 1, 0, 0, 1],
"canna": ["Canna da pesca avanzata", "Nel Recupero, opzione in più: tira un D6, altrettanti PF bonus a un Gearloc per la prossima battaglia.", 1, 0, 1, 100],
"scarponi": ["Scarponi potenziati", "Per tutta la battaglia: a ogni turno muovi di 1 posizione gratis.", 1, 0, 1, 101],
"banane": ["Bananananane", "Cura PF pari al numero del round (Fatica: 5).", 1, 0, 1, 102],
"desquamatore": ["Desquamatore", "2 PF bonus a un Gearloc. Oppure, durante uno scasso, supera una serratura da 4 o meno.", 1, 0, 1, 103],
"scaglie": ["Scaglie di drago", "Puoi mettere i dadi Difesa anche negli spazi Bloccati.", 0, 0, 1, 104],
"pesce": ["Cena di pesce", "Fuori battaglia: cura 4 PF a un Gearloc.", 2, 0, 1, 105],
"manualetattico": ["Guida alla tattica avanzata", "In un addestramento: impari un'abilità qualsiasi, anche senza i requisiti, oppure Attacco o Difesa riescono da soli.", 1, 0, 1, 109],
"lama": ["Lama col manico", "Nel tuo turno: 2 dadi Attacco contro un'unità adiacente. Se esce Ossa non fa niente e si rompe. Una volta per turno.", 2, 0, 1, 110],
"arpione": ["Pistola arpione", "Porta un nemico non Tiranno accanto a te. Se è un Krelln, è sconfitto subito.", 1, 0, 1, 111],
"mirtilli": ["Mirtilli", "Cura 4 PF a un Gearloc adiacente, o 3 a te.", 1, 0, 1, 112],
"rete": ["Rete da caccia", "Toglie dalla battaglia un nemico da 1 o 5 Punti. Tornerà nella Fila della prossima battaglia.", 1, 0, 1, 113],
"lancia": ["Lancia della giungla", "Nel tuo turno: 2 dadi Attacco contro un'unità non adiacente (senza Destrezza).", 1, 0, 1, 114],
"nido": ["Nido di kakler", "Cura 2 PF, ma in questo turno non puoi tirare dadi Difesa.", 3, 0, 1, 115],
"alga": ["Polvere d'alga", "Toglie un effetto a te o a un'unità adiacente.", 2, 0, 1, 116],
"caviale": ["Caviale di krelln", "Per tutta la battaglia: cura 1 PF all'inizio di ogni tuo turno.", 1, 0, 1, 117],
"mechrotto": ["Mech difettoso", "+2 Destrezza per questo turno. Se nel turno ferisci un Mech non si consuma.", 1, 0, 1, 118],
"pipa": ["Pipa di mecalabash", "Durante uno scasso tira un D6: supera una serratura di valore uguale o minore.", 2, 0, 1, 119],
"visore": ["Visore notturno", "Mescola «La porta d'ebanite» nel mazzo Incontri, se non c'è già stata.", 1, 0, 1, 120],
"oli": ["Oli non essenziali", "Rilancia il tuo dado Iniziativa a inizio battaglia.", 3, 0, 1, 121],
"teschiocor": ["Teschio corazzato", "All'inizio di un round: un dado Difesa 1 nei tuoi spazi Attivi.", 3, 0, 1, 122],
"cella": ["Cella di potenza", "Rilancia fino a 2 dadi nel tuo turno.", 2, 0, 1, 123],
"kelp": ["Alga del Sibron", "Se hai 1 PF ti cura del tutto, altrimenti cura 2 PF.", 1, 0, 1, 124],
"laccio": ["Laccio semplice", "Nel tuo turno: il prossimo nemico che si muove si ferma dopo 1 posizione.", 2, 0, 1, 125],
"dardi": ["Dardi soporiferi", "Prima di una battaglia con Punti Nemico: riducili di 2.", 2, 0, 1, 126],
"unguento": ["Unguento di seta di ragno", "Guadagna 1 PF in ogni Recupero. Quando lo usi ti cura di tutti i PF che contiene.", 1, 0, 1, 127],
"catrame": ["Catrame, resina e spago", "In acqua: ripara fino a 3 posizioni rotte accanto a te. A terra: mette una roccia accanto a te.", 1, 0, 1, 128],
"defibrillatore": ["Defibrillatore programmabile", "Rianima un compagno KO con 3 PF, ma il suo dado Salute cala di 1 per sempre.", 1, 0, 1, 129],
"fili": ["Fili scoperti", "+1 Destrezza per tutta la battaglia.", 1, 0, 1, 130],
"sensore": ["Sensore acustico", "Fuori battaglia: guardi i prossimi 2 Incontri e scegli l'ordine.", 1, 0, 1, 131],
"freccebomba": ["Frecce esplosive", "2 Danni a una posizione e 1 a quelle adiacenti.", 2, 0, 0, 1],
"mercante": ["Mercante scontento", "Nel Recupero, quando cerchi bottini migliori ne riveli 2 in più. Pesante.", 0, 1, 0, 5],
"uniforme": ["Divisa della Guardia", "Contro la Regina Goblin: non ti prende di mira finché non la attacchi.", 1, 0, 0, 104],
"corazzadrago": ["Corazza di pelle di drago", "Contro Vol'Kesh: immune all'Anello di fuoco. Pesante.", 0, 1, 0, 104],
"elmodrago": ["Elmo di pelle di drago", "Contro Vol'Kesh: immune a Dare fuoco.", 0, 0, 0, 104],
"soffiata": ["Dove stanno i Mohlnor", "In battaglia (non contro i Tiranni): un nemico se ne va. Poi «Una montagna per un Mohlnor» entra nel mazzo.", 1, 0, 0, 1],
"diario": ["Diario di Synchro", "Nel Recupero: «Laboratori: ricerca e sviluppo» va in cima al mazzo.", 1, 0, 0, 109],
"proto05": ["MW-PROTO-05", "Quando vai KO tiri i tuoi dadi Attacco contro un nemico.", 2, 0, 0, 118],
"appunti": ["Appunti neurologici", "A inizio battaglia: le Bestie hanno 1 Iniziativa in meno.", 2, 0, 0, 109],
"bombarotta": ["Esplosivo difettoso", "Una volta per battaglia: scegli un'unità e tira un D6. Con 5-6 fa altrettanti Danni e si scarta.", 0, 0, 0, 123],
"tuta": ["Tuta da meccanico", "I nemici con Corazza entrano con 1 in meno. Pesante.", 0, 1, 0, 101],
"mappazona": ["Mappa della zona", "Prima di una battaglia non di Tiranno: Sorpresa per il Gruppo.", 1, 0, 0, 131],
"occhio": ["L'Occhio di Barnacle", "In battaglia, una volta, 1 Destrezza: blocca un nemico per un turno, o -1 PF a tutti i Krelln.", 0, 0, 0, 104],
"corona": ["La Corona della Regina", "In battaglia, una volta, 1 Destrezza: nessun nemico entra in questo round, o una bomba da 2, 4 o 6 Danni su un nemico.", 0, 0, 0, 104],
"cervello": ["L'altro cervello di Kollossum", "In battaglia, una volta, 1 Destrezza: fai giocare una Bestia, o un altro turno subito (poi si scarta).", 0, 0, 0, 104],
"artiglio": ["L'Artiglio di Vol'Kesh", "Prima di ogni battaglia: evita il primo attacco, o i nemici entrano con 1 PF in meno.", 0, 0, 0, 104]}
## bottini della scatola Undertow
const BOTT_U := ["canna", "scarponi", "banane", "desquamatore", "scaglie", "pesce", "manualetattico", "lama", "arpione", "mirtilli", "rete", "lancia", "nido", "alga", "caviale", "mechrotto", "pipa", "visore", "oli", "teschiocor", "cella", "kelp", "laccio", "dardi", "unguento", "catrame", "defibrillatore", "fili", "sensore"]
## bottini che vengono dagli Incontri: non tornano nel mazzo
const BOTT_X := ["acqua", "bombaRe", "freccebomba", "mercante", "uniforme", "corazzadrago", "elmodrago", "soffiata", "diario", "proto05", "appunti", "bombarotta", "tuta", "mappazona", "occhio", "corona", "cervello", "artiglio"]

# tesori: [nome, testo, costo Ossa (0 = nessuna estensione), serrature L T F, una volta per battaglia]
const TESORI := {
"infusore": ["Infusore di Destrezza", "Tira un altro dado disponibile non tirato in questo turno.", 1, [2, 3, 3], 0],
"funghi": ["Funghi esplosivi", "Ogni Piano di riserva (ed estensione) ti costa 1 Ossa in meno.", 0, [3, 3, 6], 0],
"frecce": ["Frecce abbaglianti", "Rubi i dadi Difesa Attivi del bersaglio e li metti nei tuoi spazi Attivi.", 2, [4, 2, 2], 0],
"rampino": ["Pistola rampino", "Diventi Intoccabile fino al prossimo turno. Una volta per battaglia.", 3, [3, 5, 2], 1],
"collana": ["Collana del cacciatore", "Il primo nemico che sconfiggi fissa un tipo: contro quel tipo tiri 1 dado Attacco gratis per ogni nemico del tipo già sconfitto da te.", 0, [1, 6, 1], 0],
"laser": ["Puntatore laser", "Il bersaglio scende di 1 posto nell'Iniziativa.", 1, [4, 3, 2], 0],
"fulmine": ["Fulmine su un bastone", "Stordisci un nemico da 1 o 5 Punti. Tira un D6: con 1 sei Stordito anche tu.", 3, [3, 2, 3], 0],
"manuale": ["Manuale del fabbro", "Tutte le serrature del Gruppo sono più facili di 1.", 0, [3, 3, 3], 0],
"stimolante": ["Stimolante estremo", "-1 permanente al dado Salute e cura 3 PF.", 1, [4, 1, 1], 0],
"boomerang": ["Boomerang meccanico", "2 Danni a un nemico qualsiasi. Tira un D6: con 4-6 è perso fino a fine battaglia.", 2, [5, 3, 1], 0],
"scoiattolo": ["Scoiattolo meccanico", "Prima della battaglia scegli una corsia: il nemico che vi compare arriva con un round di ritardo.", 0, [3, 2, 4], 1],
"impianto": ["Microimpianto neurale", "Puoi scegliere il bersaglio dopo aver tirato i dadi.", 0, [1, 4, 3], 0],
"cerotti": ["Kit di cerotti", "Cura 1 PF a un Gearloc.", 1, [1, 2, 5], 0],
"piploc": ["Pip-Loc 2000", "Ignora 1 Ossa in ogni tuo addestramento.", 0, [2, 6, 4], 0],
"fiale": ["Kit di fiale velenose", "Scegli un tuo dado Attacco tirato: Veleno dello stesso valore al bersaglio.", 2, [3, 1, 3], 0],
"latta": ["Latta di polvere dei riflessi", "Rilancia un dado di questo turno.", 1, [2, 3, 5], 0],
"induttore": ["Induttore di scosse", "Sali di 1 posto nell'Iniziativa.", 1, [5, 2, 3], 0],
"fionda": ["Lanciasassi da spalla", "Se un nemico non adiacente ti attacca, tiri 1 dado Attacco contro di lui.", 0, [4, 4, 4], 0],
"cannocchiale": ["Piccolo cannocchiale", "Una volta al giorno, fuori battaglia: riveli il primo nemico di una pila e puoi metterlo in fondo.", 0, [3, 6, 3], 0],
"cintura": ["Cintura multiuso", "Recupera 1 dado esaurito, anche di un compagno. Una volta per battaglia.", 2, [5, 2, 5], 1],
"cannone": ["Cannone ad acqua", "Muovi un nemico di 1 o 2 posizioni. In acqua butta giù dalla zattera un nemico da 1 Punto e lo sconfigge.", 3, [3, 3, 3], 0],
"energizzatore": ["Energizzatore da braccio", "Cura 3 PF a te. Non si usa accanto all'acqua o ai bordi del campo.", 2, [3, 3, 4], 0],
"perla": ["Perla nera", "Un nemico da 5 Punti o meno non può attaccarti nel prossimo giro. Una volta per battaglia.", 0, [6, 1, 1], 1],
"scagliacentro": ["Scaglia centrale di drago", "Un dado Difesa 2 nei tuoi spazi Attivi.", 1, [4, 5, 4], 0],
"drone": ["Drone", "Trasforma la scelta di un Incontro in una battaglia semplice: Punti Nemico e nient'altro. Due usi.", 0, [2, 2, 5], 0],
"elettrosintesi": ["Esplosivo elettrosintetico", "2 Danni a tutti i Krelln, o toglie la Difesa a tutti i Mech, o (fuori battaglia) apre tutti i Tesori del Gruppo. Un solo uso.", 0, [2, 3, 2], 0],
"gadget": ["Armatura multiuso", "A scelta: cura 1 PF a te, muovi di 1 posizione, o 1 Danno a un'unità.", 1, [1, 3, 5], 0],
"calamaro": ["Calamaro meccanico", "Nel Recupero: guardi i prossimi 2 Incontri e ne scegli l'ordine.", 0, [1, 2, 4], 0],
"cassetta": ["Cassetta da pesca", "Recupera 1 dado esaurito. Una volta per battaglia.", 2, [5, 3, 2], 1],
"maschera": ["Maschera da sub", "Posizioni rotte e uscita dall'acqua ti costano solo 1 Destrezza. In acqua sei immune al Veleno.", 0, [2, 3, 3], 0],
"nebbiogena": ["Macchina della nebbia", "A fine round il bersaglio scende di 2 posti nell'Iniziativa.", 2, [4, 2, 2], 0],
"catapulta": ["Catapulta", "All'inizio di un round scarti 1 Bottino o Tesoro: 1 PF in meno a tutti i nemici. Pesante.", 0, [3, 4, 2], 0]}
const ORDINE_TESORI := ["infusore", "funghi", "frecce", "rampino", "collana", "laser", "fulmine", "manuale", "stimolante", "boomerang", "scoiattolo", "impianto", "cerotti", "piploc", "fiale", "latta", "induttore", "fionda", "cannocchiale", "cintura"]
const TESORI_U := ["cannone", "energizzatore", "perla", "scagliacentro", "drone", "elettrosintesi", "gadget", "calamaro", "cassetta", "maschera", "nebbiogena", "catapulta"]

static func nemico(id: String) -> Dictionary:
	for n in NEMICI:
		if n[0] == id:
			return {"id": n[0], "nome": n[1], "pt": n[2], "hp": n[3], "ini": n[4], "att": n[5], "dif": n[6], "forma": n[7], "tipo": n[8], "mira": n[9], "ab": n[10], "diag": n[11] == 1, "extra": n[12], "copie": n[13], "arm": n.size() > 14 and n[14] == 1, "set": n[15] if n.size() > 15 else ""}
	return {}

static func faccia(g: String, n: int, i: int) -> Array:
	var p: PackedStringArray = GEARLOC[g].ab[n][1][i].split(" ")
	return [p[0], int(p[1])]

static func testo_faccia(g: String, n: int, i: int) -> String:
	var f := faccia(g, n, i)
	if f[0] == "furia":
		return FURIA[n - 1][i]
	if f[0] == "rab":
		return "Furia su o giù di 0.%d." % (f[1] * 2)
	if f[0] == "sbb":
		return "%d Danni a tutti i nemici (%d con l'Elemento 325)." % [f[1], 4 if f[1] == 2 else 2]
	if f[0] == "sfr":
		return "%d Danni alla posizione e metà attorno (%d con l'Elemento 325)." % [f[1], 5 if f[1] == 2 else 6]
	return str(FACCE.get(f[0], "")).replace("#", str(f[1]))

const FURIA := [
["1.0: nessun beneficio.", "1.2: esaurisci per 1 Ossa.", "1.4: esaurisci per 2 Ossa.", "1.6: esaurisci per 3 Ossa.", "1.8: Esegui un nemico adiacente da 1 Punto, o Avanza.", "2.0: Crollo a fine turno."],
["2.0: nessun beneficio.", "2.2: esaurisci per curare 1 PF.", "2.4: esaurisci per curare 2 PF.", "2.6: esaurisci per curare 3 PF.", "2.8: Esegui un nemico adiacente fino a 5 Punti, o Avanza.", "3.0: Crollo a fine turno."],
["3.0: nessun beneficio.", "3.2: esaurisci per 2 Danni al bersaglio.", "3.4: esaurisci per 2 Danni al bersaglio.", "3.6: esaurisci per 2 Danni al bersaglio.", "3.8: Esegui un nemico adiacente fino a 20 Punti.", "4.0: Crollo a fine turno."]]

static func nome_ab(a: Array) -> String:
	return str(ABILITA[a[0]][0]).replace("#", str(a[1]))

# ------------------------------------------------------------------ Campagna di Undertow: tre Tiranni, 18 giorni
const CAMPAGNA_PROG := [5, 3, 4]
const CAMPAGNA_GIORNI := 18
const DADO_TIRANNO := {"barnacle": "occhio", "goblin_queen": "corona", "kollossum": "cervello", "volkesh": "artiglio"}
const EPILOGHI := {
"barnacle": "Barnacle si trascina verso le caverne che ha difeso così a lungo, poi l'acqua lo inghiotte. All'ingresso trovate casse di libri, asciutti e ordinati: sono testi dell'Accademia dei Gearloc. I Krelln leggevano, e imparavano. Nessuno se l'era mai chiesto.",
"goblin_queen": "La Regina ride fino all'ultimo. «Troppo tardi: la vostra gente ha già acceso la miccia. Esperimenti nell'ombra, e ora marcisce tutto.» Poi chiude gli occhi, ancora sorridendo.",
"kollossum": "Il barattolo va in pezzi e il liquido si perde tra le radici. Le scimmie scendono dagli alberi, confuse, come svegliate da un sogno. In fondo ai loro occhi, però, resta accesa una piccola luce.",
"volkesh": "Il fuoco della dragonessa si rivolta contro di lei. I coboldi giurano che voleva solo riportare il mondo a com'era prima degli esperimenti del Consiglio. Il confine tra giusto e sbagliato non è mai stato così sottile.",
"nobulous": "Nobulous ha speso secoli per non morire mai, e giace rotto su una roccia. Da una grotta esce una figura: «Finalmente ci incontriamo. Sono Mirawatt.» Dai suoi racconti capite che cosa ha spezzato Daelore, e che cosa resta da fare."}
# [titolo, storia, bottino ("" nessuno, "scarti", "tesoro"), Addestramenti, dado del Tiranno, effetto persistente]
const CARTE_CAMPAGNA := [
["Messaggio misterioso", "Un biglietto inchiodato a un albero: «Ho quello che vi serve. Portate Nobulous alla Frattura.» Sul retro, una mappa degli accampamenti nemici.", "mappazona", 1, true, ""],
["La furia di Vol'Kesh", "Un edificio di ferro fuso come cera. Dentro, sotto la cenere, qualcuno nascondeva cose di valore.", "tesoro", 1, false, ""],
["Tombe senza nome", "Un campo di sepolture frettolose. Ve ne andate in silenzio, con una promessa: mai più.", "", 3, false, "tenacia"],
["Chiuso per fallimento", "Una fabbrica di mech abbandonata. Alle pareti, tute da lavoro a misura di Gearloc.", "tuta", 1, true, ""],
["Una sola mente", "Scimmie identiche dondolano in un recinto elettrico. In una capanna, fogli e fogli di appunti sul loro sistema nervoso.", "appunti", 1, true, ""],
["Nobulous se la svigna", "Un suo mech ha provato a portarsi via il corpo del Tiranno. L'esplosivo che trasportava non è scoppiato: ora è vostro.", "bombarotta", 2, true, ""],
["Salvezza a pezzi", "Un drone lascia cadere una cassa dal cielo. Dentro c'è una macchina del Consiglio, ammaccata ma utile.", "proto05", 1, true, ""],
["Il prototipo di Gasket", "Quello che sembrava un masso è una tuta di ottone corroso, costruita da una certa M.H. Dentro c'è un diario: parla dei laboratori.", "diario", 1, false, ""],
["Trattare coi Mohlnor", "Un villaggio di baracche sugli alberi, sempre in fuga da qualcuno. In cambio del vostro silenzio vi danno una mano.", "soffiata", 1, true, ""],
["La baracca di Junkette", "Una Gearloc scappata dalla fabbrica dei mech fa miracoli coi rottami. Vi rimette in sesto quello che avevate buttato.", "scarti", 1, true, ""]]

const FEMMINE := ["goblin_queen", "goblin_qguard", "minikin_monkey", "manticore", "volkesh", "nightshade"]
static func fine_o(idn: String) -> String: return "a" if idn in FEMMINE else "o"

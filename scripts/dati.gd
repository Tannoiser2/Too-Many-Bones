class_name Dati
extends RefCounted
## Dati del gioco base: Gearloc, dadi, nemici, Tiranni, bottini, abilità dei nemici. Testi in italiano.

const TIPI := {"troll": "Troll", "orco": "Orchi", "squame": "Squame", "goblin": "Goblin", "palude": "Palude", "bestia": "Bestie"}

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
}

const ORDINE := ["boomer", "picket", "patches", "tantrum"]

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
"salto": "Salta accanto a un nemico qualsiasi; puoi cambiare bersaglio.", "piuatt": "+# Attacco per la battaglia.", "piuattx": "+# Attacco per la battaglia e subito un tentativo di addestramento in Attacco.", "scher": "Scherno: i nemici adiacenti devono attaccarti.", "morti": "Nemici sconfitti: #. Si spendono per curarsi."}

const PRIMO_COLPO := {
"boomer": "Prima la Salute, poi prova l'Attacco. Tra le abilità: Frammentazione subito, poi Perquisisci per avere sempre componenti. Cortina fumogena per stare tranquilla.",
"picket": "Destrezza a 3 prima di tutto, poi Salute, Attacco e Difesa. Linea Capitano all'inizio, poi Eroe: la sua Difesa è anche la sua arma migliore.",
"patches": "Un punto in Destrezza e uno in Attacco, poi Salute. Kit medico per primo, poi Nutrienti o Tossine (il Veleno passa la Pelle dura).",
"tantrum": "Salute a 5-6, Destrezza a 4, poi Attacco. Come un coboldo per resistere, poi Azzoppare o Via selvaggia; FUUURIA! quando hai preso la mano."}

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
"limita": ["Limita", "Il bersaglio toglie un dado Caratteristica per il resto della battaglia."], "chiamaorchi": ["Chiama gli orchi", "1 Ossa: un Orco da 1 Punto in cima alla Fila. 2 Ossa: uno da 5 Punti."], "nascondi": ["Nasconditi", "Intoccabile fino al suo prossimo turno."]}

const EFFETTI := {"veleno": "Veleno", "sangue": "Emorragia", "debole": "Indebolito", "stordito": "Stordito", "disabile": "Disabilitato", "terrore": "Atterrito", "scherno": "Scherno", "intoccabile": "Intoccabile", "volo": "In volo", "napalm": "Napalm", "argento": "Manto d'argento"}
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
}
const ORDINE_T := ["nom", "drellen", "mulmesh", "gendricks", "goblin_king", "marrow", "duster"]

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
"bombaRe": ["La bomba del Re", "All'inizio della battaglia contro il Re Goblin distrugge subito il Trono.", 1, 0, 0, 1]}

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
"cintura": ["Cintura multiuso", "Recupera 1 dado esaurito, anche di un compagno. Una volta per battaglia.", 2, [5, 2, 5], 1]}
const ORDINE_TESORI := ["infusore", "funghi", "frecce", "rampino", "collana", "laser", "fulmine", "manuale", "stimolante", "boomerang", "scoiattolo", "impianto", "cerotti", "piploc", "fiale", "latta", "induttore", "fionda", "cannocchiale", "cintura"]

static func nemico(id: String) -> Dictionary:
	for n in NEMICI:
		if n[0] == id:
			return {"id": n[0], "nome": n[1], "pt": n[2], "hp": n[3], "ini": n[4], "att": n[5], "dif": n[6], "forma": n[7], "tipo": n[8], "mira": n[9], "ab": n[10], "diag": n[11] == 1, "extra": n[12], "copie": n[13]}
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

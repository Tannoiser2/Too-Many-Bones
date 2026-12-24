class_name Incontri
extends RefCounted
## Gli Incontri: storia in breve, scelte, regole speciali, ricompense. Minigiochi e battaglie dei Tiranni.
## Scelta: [titolo, battaglia, testo delle regole, ricompense della scelta]; ricompense: p progressi, a addestramenti,
## b Bottini a testa, B Bottini del Gruppo, t Tesori a testa, T Tesori del Gruppo.

var p: Partita
var tutte_opzioni := false
var meta_cura := false
var perdi_giorno := false
var salta_recupero := false

static var D: Dictionary = D0.merged(IncontriU.D)
var tesori_aperti := false

const D0 := {
# ---------------------------------------------------------------- Speciali
"sp1": {"n": "Partenza da Obendar", "img": "spec0_0", "s": "Mancano dodici ore all'alba e alla cerimonia di saluto. Nessuno dormirà. Un ultimo allenamento, o un giro nei vicoli dai venditori loschi?", "g": {"p": 1}, "c": [
	["Un po' di allenamento dell'ultimo minuto", false, "2 punti Addestramento a testa.", {"a": 2}],
	["Torchiamo un venditore ambulante!", false, "1 punto Addestramento a testa. Ognuno pesca 2 Bottini e ne tiene 1.", {"a": 1}]]},
"sp2": {"n": "Appena fuori dal cancello", "img": "spec0_1", "s": "Quindici passi, e uno stivale è già trafitto da una freccia. Sagome sul limitare del bosco. In cima alle mura le guardie tendono gli archi: basta un cenno.", "g": {"p": 1, "a": 1, "b": 1}, "dopo": "Se perdete, questo Incontro torna in cima al mazzo.", "c": [
	["Chiamiamo le guardie in aiuto", true, "Fila: Punti Nemico. All'inizio di ogni round le frecce dalle mura fanno 1 Danno Puro a ogni nemico. Consigliato alla prima avventura.", {}],
	["Mostriamo a Obendar di che pasta siamo fatti", true, "Fila: Punti Nemico.", {"a": 1}]]},
"sp3": {"n": "La traversata del Sibron", "img": "spec0_2", "s": "Il fiume Sibron luccica, ma i ponti sono pochi e sorvegliati. Orecchie basse e passo da gente comune, oppure una barca al tramonto dei Mohlnor, che non fanno mai niente per niente.", "g": {"p": 1}, "c": [
	["Orecchie giù e camminate come gente comune", false, "Tirate un D6 a testa: con almeno un 1-2 siete scoperti e il primo Incontro del Tiranno va in cima al mazzo. L'Incontro riesce comunque.", {"p": 1, "a": 1}],
	["Assoldiamo i Mohlnor", false, "«I mercanti Mohlnor» entra nel mazzo Incontri.", {"t": 1}]]},
"sp4": {"n": "A caccia dei cacciatori", "img": "spec_00", "s": "Non è un caso: ogni volta che cade un nemico grosso ne arriva uno più grosso ancora. Prima o poi converrà affrontare tutta la famiglia.", "g": {}, "c": [
	["Giù la testa, prendete quel che potete e via!", false, "Tirate un D6. 1-3: ognuno perde 2 PF. 4-6: il Gruppo scarta 1 Bottino. Poi pescate un altro Incontro e rimescolate questo.", {}],
	["Adesso basta! Finiamola qui.", true, "Fila: Punti Nemico, più un nemico da 5 Punti (1-2 Gearloc) o da 20 (3-4) in fondo, che entra con 3 PF in più.", {"p": 2, "a": 2, "t": 1}]]},
"sp5": {"n": "La porta d'ebanite", "img": "spec_01", "s": "La leggendaria porta d'ebanite esiste davvero. Pietre premute nell'ordine giusto, torce accese, e l'oro abbaglia. Ma ai Gearloc l'oro non interessa: c'è qualcosa di utile?", "g": {}, "c": [
	["Sento il profumo dei Tesori da qui!", false, "Ognuno pesca 2 Tesori e ne tiene 1, poi può fare subito uno scasso.", {"a": 1}],
	["Una sala d'armi? Adesso si ragiona!", false, "I tentativi di addestramento in Attacco e Difesa riescono sempre.", {"b": 1, "a": 2}]]},
"sp6": {"n": "I mercanti Mohlnor", "img": "spec_02", "s": "Rieccoli, appiccicosi come sempre. Sanno della vostra missione e se ne approfittano: vogliono un'altra gara truccata a loro favore.", "g": {}, "c": [
	["Un'altra sfida. Quanto tempo perso!", false, "Ogni Gearloc gioca a Freccette pericolose: chi vince pesca 2 Bottini, chi perde ne scarta 1. Poi rimescolate questo Incontro.", {}],
	["Basta giochetti!", true, "Fila: Punti Nemico. A inizio battaglia ogni Gearloc subisce Danni pari al numero di Gearloc. Se perdete, l'Incontro si rimescola.", {"p": 1, "a": 2, "b": 1}]]},
# ---------------------------------------------------------------- Generici
"g1": {"n": "La temuta palude", "img": "gen_28", "s": "La scorciatoia era una pessima idea. Fango fino al collo, morale a terra e, più avanti, un gracidio tutt'altro che amichevole.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Morte alle creature della palude!", true, "Fila: Punti Nemico +3 (1-2 Gearloc) o +6 (3-4), con più nemici della Palude possibile.", {"p": 1}],
	["La puzza mi sta crescendo addosso. Letteralmente!", true, "Fila: Punti Nemico. Ognuno tira un D6: se i suoi PF non lo superano, comincia con Veleno 2.", {}]]},
"g2": {"n": "Fuoco nel cielo", "img": "gen_10", "s": "Odore di zolfo, poi qualcosa brucia: siete voi. Un drago sputa fuoco dall'alto e nella radura arrivano altri ospiti indesiderati.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Un drago! Rispondiamo!", true, "Fila: Punti Nemico, più un drago da 5 Punti (1-2 Gearloc) o da 20 (3-4) in cima. Nel round 1 giocano solo i Gearloc a distanza. Se cade un drago da 20, «A caccia dei cacciatori» entra nel mazzo.", {"a": 1}],
	["Teste basse! Combattiamo a terra.", true, "Fila: Punti Nemico. All'inizio di ogni round il fuoco fa 1 Danno Puro a ogni Gearloc.", {}]]},
"g3": {"n": "Come maiali al macello", "img": "gen_25", "s": "Tutto il giorno spinti su un sentiero preciso. E ora un cartello, vernice ancora fresca: a sinistra Divertimento, a destra Brutte Cose.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Divertimento, ovviamente!", true, "Fila: Punti Nemico. Per ogni nemico che entra con 5 o più PF aggiungete un nemico da 1 Punto in fondo.", {"a": 2}],
	["Vediamo se bluffano", true, "C'è un Tesoro incustodito: un Gearloc fa uno scasso; se lo apre è suo, altrimenti si perde. Poi battaglia. Fila: Punti Nemico.", {}]]},
"g4": {"n": "Mai fidarsi di una ballerina nel bosco", "img": "gen_13", "s": "Una compagnia di ballerine nel cuore della foresta, alcune con la barba lunga. Bisognava capirlo prima. Ora avete le catene ai polsi e alle caviglie.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Tentiamo la fuga", true, "Serrature: Leva 3, Scatto 4, Forza 5, Scatto 2. Uno scasso a testa, i progressi restano. Se ne aprite tante quanti siete, Sorpresa e Fila: Punti Nemico. Altrimenti 2 PF in meno a testa e l'altra scelta.", {}],
	["Le suoniamo loro con le mani legate!", true, "Fila: Punti Nemico. In questa battaglia i dadi Caratteristica di Attacco non contano.", {}]]},
"g5": {"n": "Il dilemma del coboldo", "img": "gen_26", "s": "Un urlo: un coboldo legato mani e piedi, e la banda responsabile che si avvicina per finirlo. Un disertore? Un possibile alleato? O solo un coboldo in meno?", "g": {"p": 1, "a": 1}, "c": [
	["Bene! Un coboldo in meno.", false, "Il Gruppo si allontana in silenzio.", {}],
	["La curiosità è una maledizione. Salviamolo!", true, "Fila: Punti Nemico, più due nemici da 1 Punto (1-2 Gearloc) o da 5 (3-4) in cima. Sorpresa.", {"a": 1, "b": 1}]]},
"g6": {"n": "Qui qualcosa puzza", "img": "gen_18", "s": "Un bivio. A sinistra una palude che sa di morte, a destra un sentiero silenzioso. Fin troppo silenzioso.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Venga la palude!", true, "Fila: Punti Nemico. Destrezza massima 3. All'inizio di ogni round tirate un D6: con 1-3 ogni Gearloc subisce 1 Danno Puro.", {}],
	["Il sentiero sospettosamente tranquillo", true, "Fila: Punti Nemico. Ogni Gearloc tira i suoi dadi Difesa prima della battaglia (le Ossa non contano). I nemici a distanza hanno 1 dado Attacco in più.", {}]]},
"g7": {"n": "Il fango non ha mai ucciso nessuno", "img": "gen_12", "s": "La strada sulla collina è veloce ma stretta: finirete a panino. Quella a ovest è aperta, e coperta di fango fino alle orecchie.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["In fila indiana! Chi sta davanti?", true, "Fila: Punti Nemico. Si combatte solo in corsia 1: chi entra occupa prima la posizione in mischia, poi quella a distanza; chi è dietro avanza. Nessun altro movimento.", {"p": 1}],
	["Facciamoci un bel peeling!", true, "Fila: Punti Nemico. -1 Destrezza. Prima di muovervi tirate un D6: con 1-3 restate bloccati per il round.", {"a": 1}]]},
"g8": {"n": "O la va o la spacca", "img": "gen_11", "s": "Due bande in arrivo, e non si possono affrontare entrambe. La prima è più grossa ma ha bottini migliori.", "g": {"p": 1, "a": 1}, "c": [
	["Il piano è fare da sacco da boxe... sul serio?", true, "Fila: Punti Nemico, più un nemico da 5 Punti (1-2 Gearloc) o due (3-4) in cima.", {"b": 2}],
	["Spero che i miei stivali da sfracella-nemici mi vadano ancora!", true, "Fila: Punti Nemico -2.", {"B": 1}]]},
"g9": {"n": "Gli oggetti possono sembrare lontani", "img": "gen_21", "s": "«Mi sta guardando?» Nel cannocchiale una vedetta nemica, a ventuno tiri d'arco. Sì, vi guarda. E sta per suonare la tromba.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Proviamo a colpirlo da qui!", true, "Un Gearloc tira quanti dadi Attacco vuole (esauriti per questa battaglia). Con 2 o più Danni: Punti Nemico -2. Altrimenti la tromba suona e tocca all'altra scelta.", {"b": 1}],
	["Lasciamolo andare", true, "Fila: Punti Nemico. All'inizio dei round 2-5 un nemico da 1 Punto si aggiunge in fondo.", {}]]},
"g10": {"n": "Un ceppo sulla strada", "img": "gen_07", "s": "Un ceppo cavo pieno di gemme in mezzo al nulla, fili sottili che spariscono nel bosco. Una trappola evidente. Eppure, con un po' di mano svelta...", "g": {"p": 1, "a": 2}, "c": [
	["Arraffa e scappa!", true, "Scegliete un numero da 1 a 6 e tirate un D6. Se esce di più: altrettanti Bottini per il Gruppo. Altrimenti quel numero si aggiunge ai Punti Nemico. Poi battaglia.", {}]]},
"g11": {"n": "Perché non possiamo essere amici?", "img": "gen_22", "s": "Una freccia vi sfiora l'orecchio. L'intruso ride: dietro di lui si ammassa un muro di nemici. Servirà la forza bruta.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Prima linea... carica!", true, "Fila: Punti Nemico. Bisogna eliminare tutti i nemici in mischia prima di prendere di mira quelli a distanza.", {}],
	["Teniamo le distanze e aspettiamo", true, "Fila: Punti Nemico. Nei round 1-2 i Gearloc in mischia possono tirare solo dadi Difesa.", {}]]},
"g12": {"n": "Caverne o torta?", "img": "gen_08", "s": "L'esploratore torna con due idee: una grotta a nord piena di bottini, stretta e buia, oppure un accampamento di predoni che dormono accanto a una torta.", "g": {"p": 1, "a": 2}, "c": [
	["Uuuh, luccica! Andiamo!", true, "Fila: Punti Nemico +6 (1-2 Gearloc) o +12 (3-4).", {"T": 2}],
	["Mai dire di no a una torta!", true, "Fila: Punti Nemico. Sorpresa.", {}]]},
"g13": {"n": "Il libero scambio non è mai gratis", "img": "gen_23", "s": "Mercanti dall'aria amichevole vi fanno cenno. Un attimo dopo siete circondati da quattro figure incappucciate. Forse è il loro modo di salutare.", "g": {"p": 1, "a": 2}, "c": [
	["Corrompiamo i Mohlnor!", false, "Il Gruppo cede tanti Bottini quanti sono i Gearloc. «I mercanti Mohlnor» entra nel mazzo.", {}],
	["È una prova? Vortice!", false, "Un Gearloc ha 5 round per sconfiggere 4 figure immobili (3, 5, 4 e 4 PF).", {"b": 1}]]},
"g14": {"n": "Qualcosa di luccicante si avvicina", "img": "gen_20", "s": "Due figure con una lanterna camminano verso un grande fuoco. I Gearloc si distraggono facilmente con le cose che brillano, e siete già in piedi.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Seguiamoli e tendiamo un agguato!", true, "Due battaglie di fila con i PF che avete: prima due nemici da 5 Punti, poi Punti Nemico -8. Se ne perdete una, niente ricompense.", {}],
	["Fermi! Li attacchiamo tutti al tramonto!", true, "Fila: Punti Nemico più la somma di due D6. Sorpresa.", {"a": 1}]]},
"g15": {"n": "Troppo pochi, troppo lontani", "img": "gen_27", "s": "Predoni a destra, predoni a sinistra, e in mezzo una carovana di poveri mercanti. Chi si salva per primo?", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Non possiamo salvarli da tutti. Trappole per il gruppo grosso!", true, "Fila: Punti Nemico, più due nemici da 1 Punto (1-2 Gearloc) o da 5 (3-4) in cima. Ogni nemico entra con 2 PF in meno.", {}],
	["Tutti insieme! Suonate il corno!", true, "Fila: Punti Nemico, più due da 1 Punto e uno da 5 (1-2 Gearloc) o tre da 5 (3-4) in cima. Se vincete, potete fare tutte le opzioni del Recupero.", {"t": 1}]]},
"g16": {"n": "È una trappola!", "img": "gen_15", "s": "Le foglie sotto i vostri piedi non sono quelle degli alberi sopra. Troppo tardi: CLICK. «Che nessuno si muova.»", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Trovatela e disinnescatela!", true, "I nemici hanno Sorpresa. Un Gearloc scassina l'esplosivo: Leva 4, Scatto 3. Se fallisce tocca all'altra scelta, sempre con la Sorpresa nemica. Fila: Punti Nemico.", {"a": 1}],
	["Occhi aperti! La trappola è una trappola!", true, "Tirate un D6: il Gearloc con i PF più vicini al risultato perde 3 PF. Fila: Punti Nemico.", {}]]},
"g17": {"n": "Una sfida sfacciata", "img": "gen_16", "s": "Una figura gigantesca vi sbarra la strada e tuona: «Scegliete il vostro campione, e poi morite!»", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Ciao, Golia...", true, "Fila: Punti Nemico. Un solo Gearloc affronta il primo nemico in corsia 1 per 3 round. Gli altri entrano alla fine del round in cui cade uno dei due, o alla fine del round 3.", {}],
	["Ignoriamo la sfida, tutti addosso!", true, "Fila: Punti Nemico +4 (1-2 Gearloc) o +8 (3-4).", {}]]},
"g18": {"n": "Il mistero nella montagna", "img": "gen_02", "s": "Una miniera scavata nella roccia. Un passaggio segreto? Una camera del tesoro? Il forno di un drago? Le sentinelle hanno armi splendide.", "g": {"p": 2, "a": 2, "b": 1}, "c": [
	["Vediamo quanto è profonda la tana...", true, "Fila: Punti Nemico, più un nemico da 5 Punti per Gearloc in fondo.", {"t": 1}],
	["Limitiamoci alle sentinelle", true, "Fila: Punti Nemico +6, più un nemico da 1 Punto per Gearloc in fondo.", {"a": 1}],
	["Esploriamo e torniamo", false, "Rivelate 2 nemici delle pile. L'Incontro torna in cima al mazzo: nessuna ricompensa.", {}]]},
"g19": {"n": "Bastoni e pietre", "img": "gen_29", "s": "Un risveglio brusco: vi hanno rubato le armi. Un ramoscello si spezza nel buio e l'unica difesa è quel che trovate per terra.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Bastoni e pietre vi spezzeranno le ossa!", true, "Fila: Punti Nemico. Niente dadi abilità, ma ogni Ossa vale 2 nel Piano di riserva.", {}],
	["Dividiamoci e troviamo i ladri!", true, "Fila: Punti Nemico. Niente dadi abilità finché non cade il primo nemico della corsia 1.", {}]]},
"g20": {"n": "Finalmente cielo aperto!", "img": "gen_01", "s": "Sole, aria fresca, il morale risale. Dura poco: grida di guerra. L'istinto dice di correre al riparo, ma si rischia una freccia nella schiena.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Combattiamo qui e ora!", true, "Fila: Punti Nemico. Niente dadi Difesa in questa battaglia.", {}],
	["Al bosco!", true, "Fila: Punti Nemico. Nei primi 2 round potete tirare solo dadi Difesa.", {}]]},
"g21": {"n": "Un letto di ossa", "img": "gen_04", "s": "Le impronte portano a una caverna piena di armature squarciate e ossa rosicchiate di avventurieri troppo entusiasti. Nel buio, due occhi.", "g": {"p": 1, "a": 2}, "c": [
	["Correte in tutte le direzioni!", true, "Fila: Punti Nemico, più un nemico da 20 Punti in cima. Scegliete da 1 a 6 dadi Attacco e Difesa del Gruppo da esaurire: a ogni round, se un D6 non supera quel numero, il nemico da 20 è Stordito. Se vincete, «A caccia dei cacciatori» entra nel mazzo.", {"t": 1, "a": 1}],
	["SCAPPIAMO!", true, "Fila: Punti Nemico. Ogni Gearloc subisce 2 Danni prima della battaglia.", {}]]},
"g22": {"n": "Un incontro spinoso", "img": "gen_19", "s": "Un goblin tra le fauci di un lupo feroce, morti tutti e due. Nella borsa del goblin una mappa: un nascondiglio nel roveto e un forziere d'oro.", "g": {"p": 2, "a": 2, "b": 1}, "dopo": "Se vincete, «A caccia dei cacciatori» entra nel mazzo.", "c": [
	["Una mappa del tesoro! Non c'è nemmeno da decidere!", true, "Fila: Punti Nemico, più un nemico da 20 Punti in cima.", {"t": 1, "a": 1}],
	["Diamo fuoco al roveto e colpiamo ciò che esce!", true, "Fila: Punti Nemico, più un nemico da 20 Punti in cima. Alla fine di ogni round tutti i nemici sul tappeto subiscono 2 Danni Puri.", {"a": 1}]]},
"g23": {"n": "Terreno instabile", "img": "gen_03", "s": "Un fuoco, un pasto caldo, un po' di grog. Ma perché tutto sembra diventare più alto? Dove sono finite le pentole? SABBIE MOBILI!", "g": {}, "c": [
	["Corde alle frecce! Mirate a un albero!", false, "Prova di mira: un Gearloc scocca una freccia per corsia (in digitale: un D6 a freccia, colpisce con 3+). Servono almeno 3 centri su 4.", {"p": 1, "a": 1}],
	["L'aiuto dei Mohlnor... il più caro che ci sia", false, "Ogni Gearloc gioca a Freccette pericolose: deve vincere almeno uno; ogni vincitore pesca 1 Bottino. «I mercanti Mohlnor» entra nel mazzo.", {"p": 1}]]},
"g24": {"n": "Un incontro fortuito", "img": "gen_09", "s": "Musica dalla radura. Dopo aver controllato di non essere impazziti, trovate mercanti che offrono amicizia, un pasto e una sfida.", "g": {"p": 1}, "c": [
	["Sfida allo scasso! Chi lo apre se lo tiene!", false, "Un Tesoro con almeno una serratura da 5. Uno scasso a testa, i progressi restano: dovete aprirlo.", {"b": 1}],
	["Freccette pericolose... di nuovo", false, "Ogni Gearloc gioca: deve vincere almeno uno; ogni vincitore pesca 1 Bottino.", {}]]},
"g25": {"n": "Tutti in fila", "img": "gen_17", "s": "Una fattoria nel nulla e un contadino disperato: ha i topi in cantina. Non è un'impresa epica, ma nessuna storia è completa senza.", "g": {}, "c": [
	["Aiutiamo il contadino, via quei topi!", false, "Tanti topi quanti siete, più uno, con PF tirati con un D6. Avete 1 round per sconfiggerli: ne può scappare al massimo 1. Se li prendete tutti, «La porta d'ebanite» entra nel mazzo.", {"p": 1, "a": 1}]]},
"g26": {"n": "Accecati dalla luce", "img": "gen_00", "s": "Una caverna contro il temporale, barili polverosi tutt'intorno e, al centro, uno scrigno dalla serratura elaborata illuminato dall'unico raggio di sole.", "g": {"p": 1, "a": 1}, "dopo": "L'Incontro riesce comunque vada.", "c": [
	["Proviamo ad aprirlo!", false, "Un Gearloc fa uno scasso sul primo Tesoro del mazzo: se lo apre è suo, altrimenti si perde.", {}],
	["Controlliamo quei barili!", false, "Scegliete da 1 a 4 barili, con PF tirati con un D6. Ogni Gearloc ne attacca uno con tutti i suoi dadi Attacco. Un Bottino per ogni barile distrutto.", {}]]},
"g27": {"n": "Luci spente", "img": "gen_06", "s": "Torce giù: ecco i predoni che vi hanno rubato l'attrezzatura. Dormono. Spegnete le lanterne attorno al campo e riprendetevi tutto.", "g": {}, "dopo": "L'Incontro riesce comunque vada.", "c": [
	["Spegniamo le lanterne!", false, "Un D6 a testa dà la distanza delle lanterne. Ognuno ne spegne una se il suo dado Iniziativa la raggiunge: 1 Bottino per ogni lanterna spenta.", {"p": 1, "a": 1}]]},
"g28": {"n": "I Gearloc hanno una gran fame!", "img": "gen_24", "s": "Il cibo della foresta vuole avvelenarvi. Meglio pensare un po' meno ai nemici e un po' più alla pancia.", "g": {}, "c": [
	["A caccia di bestiole!", false, "Il tappeto si riempie di bestiole da 1 PF che si ammassano. A turno i Gearloc ne cacciano una con Destrezza e dadi Attacco: va presa in un colpo solo. I PF raccolti diventano PF bonus per la prossima battaglia.", {"p": 1, "a": 1}]]},
"g29": {"n": "Attenzione... si fa esplodere!", "img": "gen_14", "s": "Una frana enorme blocca il passo, e dietro di voi c'è un pasticcio di orchi e lupi. Una situazione esplosiva. O almeno, lo diventerà.", "g": {}, "c": [
	["Si fa saltare tutto!", false, "2 mucchi di macerie da 3 PF e 2 esplosivi per Gearloc. Ogni esplosivo tira 2 dadi Attacco: Danni alla posizione e metà a quelle adiacenti. Bisogna sgombrare tutto.", {"p": 1, "a": 2}]]},
"g30": {"n": "Oggetti smarriti", "img": "gen_05", "s": "Vi siete persi. Nati nella foresta, persi nel bosco. Un'anziana gentile vi offre una bussola che indica ciò che più desiderate, in cambio di qualcosa di caro.", "g": {}, "c": [
	["Ma sì, che può succedere?", false, "Date fino a 4 Bottini: un D6 per ciascuno (in solitario ognuno vale doppio). Totale 0: perdete un giorno. 1-6: 1 Progresso e 1 Addestramento. 7-12: 1 e 2. 13-18: anche 1 Tesoro. 19+: anche un Tesoro a testa.", {}]]},
# ---------------------------------------------------------------- Solitario
"s1": {"n": "Il ponte nel cielo", "img": "solo_00", "s": "Mille tiri d'arco sopra il vuoto, un ponte di corde marce e qualcuno alle spalle. Combattere qui o correre e tagliare le corde?", "g": {"p": 1, "a": 2}, "c": [
	["Uno alla volta... e cerca di non vomitare", true, "Fila: Punti Nemico +2. Si combatte solo in corsia 1, contro un nemico alla volta.", {"b": 1}],
	["Corri dall'altra parte e taglia il ponte", false, "Rivela la Fila (Punti Nemico): per ogni nemico a distanza tira 2 dadi Attacco e perdi altrettanti PF. Devi sopravvivere.", {}]]},
"s2": {"n": "Appena fuori portata", "img": "solo_01", "s": "Una gola assolata con un ruscello: perfetta per bere, e per un'imboscata. La parete si può scalare, con calma.", "g": {"a": 1, "b": 1}, "c": [
	["Allo scoperto!", true, "Fila: Punti Nemico +2. I nemici a distanza partono in cima all'Iniziativa.", {"p": 1, "a": 1}],
	["Prepara le corde e arrampicati", true, "Fila: Punti Nemico +2. Hai Sorpresa e nel primo round i nemici non si muovono. Questa scelta non dà Progressi.", {"a": 1}]]},
"s3": {"n": "Tra l'incudine e il martello", "img": "solo_02", "s": "La roccia alle tue spalle ti sta guardando. Pezzi di parete si staccano, occhi vuoti si accendono: un golem.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Combattilo adesso!", true, "Fila: un Golem di pietra.", {}],
	["Portalo dai predoni!", true, "Fila: Punti Nemico. Per 3 round comandi il Golem d'oro contro i nemici. Alla fine del round 3 entri tu, e il Golem si unisce agli altri contro di te.", {"a": 1, "t": 1}]]},
"s4": {"n": "Una situazione feroce", "img": "solo_03", "s": "Le torce si spengono, tu ti addormenti, e due grandi occhi gialli coprono la luna. L'arma? Lo zaino? Buio.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Devo trovare la mia arma!", true, "Fila: un Lupetto e un Lupo feroce. Niente dadi abilità nei primi 2 round.", {}],
	["Devo trovare il mio zaino!", true, "Fila: un Lupetto e un Lupo feroce. Nei primi 2 round puoi usare solo dadi abilità.", {}]]},
"s5": {"n": "Invitato a cena", "img": "solo_04", "s": "Ti svegli appeso a testa in giù sopra un pentolone. Due troll discutono su cosa aggiungere allo stufato. Di Gearloc.", "g": {"p": 1, "a": 1}, "c": [
	["Scassina e scappa!", false, "Serrature: Forza 3, Leva 2. Se ci riesci, scarti i tuoi Bottini (non i Tesori) e ne peschi 2. Se fallisci perdi 2 PF e tocca all'altra scelta.", {}],
	["Imbroglia i troll", false, "Le formiche rosse danno sapore: perdi 3 PF e stanotte recuperi solo metà dei PF.", {}]]},
"s6": {"n": "Una trappola tutta mia", "img": "solo_05", "s": "Troppo grossi e troppo numerosi. Il piano: una buca, dei pali e un'esca. L'esca sei tu.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Sii l'esca. Sii l'esca.", true, "Fila: due nemici da 5 Punti. Per ognuno un D6: con 3-6 resta Stordito per i primi 2 round.", {}],
	["Forse è meglio non fare l'esca", true, "Fila: due nemici da 5 Punti. Hai Sorpresa. I nemici subiscono 1 Danno Puro ogni volta che entrano o si muovono.", {}]]},
"s7": {"n": "Un affare rischioso", "img": "solo_06", "s": "Le creature degli Ebon hanno quasi sempre un prezzo. Quella che ti viene incontro accetterà qualcosa di luccicante? E i suoi amici nei cespugli?", "g": {"p": 1, "a": 1}, "c": [
	["Resta e combatti!", true, "Fila: Punti Nemico. Alla fine dei round 3-5 tira un D6: con 1-3 arriva un nemico da 1 Punto.", {"a": 1, "b": 1}],
	["Magari un'offerta di pace?", false, "Dai 1 Bottino e tira un D6. 1-3: se lo tiene, ma non basta, e scegli di nuovo. 4-6: se ne va.", {"a": 1}]]},
"s8": {"n": "Acqua non proprio comune", "img": "solo_07", "s": "Un filo d'acqua dalla roccia: la bevi e la ferita smette di sanguinare. Accamparsi qui o riempire la borraccia e andare?", "g": {"p": 1, "a": 1}, "c": [
	["Resta qui per oggi", true, "Fila: Punti Nemico, più un nemico da 5 Punti. Cominci con 5 PF bonus.", {"a": 1, "b": 1}],
	["Riempi la borraccia e riparti", false, "Tieni l'Acqua miracolosa come Bottino: cura 2 PF in battaglia o fuori.", {}]]},
"s9": {"n": "Chi la fa l'aspetti", "img": "solo_11", "s": "Predoni che derubano un mercante Mohlnor. Una volta tanto è successo a lui. Aspettare che finiscano o averlo in debito?", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Lascia che se la vedano, poi attacca!", true, "Fila: Punti Nemico, più uno da 5 Punti in cima. Tutti i nemici entrano con 2 PF in meno.", {"b": 2}],
	["Difendilo", true, "Fila: Punti Nemico, più uno da 5 Punti in cima. Il Mercante (4 PF, 2 Movimento, 2 Attacco) combatte con te e deve sopravvivere. «I mercanti Mohlnor» non comparirà più.", {"t": 1}]]},
"s10": {"n": "Questione di polmoni", "img": "solo_09", "s": "34... 35... 36... Sott'acqua nella palude, loro sulla riva con ogni genere di oggetti appuntiti. La tua roba è dietro quel masso.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["66... 67... 68. Afferrala!", true, "Fila: Punti Nemico. Il primo nemico in corsia 1 ha Indebolito 2 e tu hai +1 Attacco. Niente dadi abilità nei primi 2 round.", {}],
	["Prendi l'attrezzatura!", true, "Fila: Punti Nemico. Niente dadi abilità nel primo round.", {}]]},
"s11": {"n": "Fidati dell'istinto", "img": "solo_10", "s": "Due accampamenti sbarrano la strada: uno pieno di reclute, l'altro con pochi veterani. L'istinto dice qualcosa, ma è anche molto affamato.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Adoro menare le mani", true, "Fila: Punti Nemico, solo nemici da 1 Punto. Nei primi 3 round chi viene sconfitto torna in fondo alla Fila.", {}],
	["Sono veloce: toccata e fuga!", true, "Fila: due nemici da 5 Punti in mischia. Dopo il tuo attacco puoi muoverti fino a 3 posizioni gratis.", {}]]},
"s12": {"n": "Affetto non richiesto", "img": "solo_08", "s": "Hai riportato a casa un piccolo Gearloc rapito. Ora i genitori insistono perché lo porti con te. I predoni, dal canto loro, ti hanno pagato per riprenderlo.", "g": {"p": 1, "a": 1}, "c": [
	["Le mie abilità sono la mia compagnia. No, grazie.", false, "Ti senti in colpa: -1 al dado Salute.", {}],
	["Porta sfortuna, eh? E dire di no non la porta?", false, "Lo zaino finisce nel pozzo: all'inizio della prossima battaglia esaurisci 3 dadi abilità.", {}]]},
# ---------------------------------------------------------------- Tiranni
"nom1": {"n": "Il problema della pelle dura", "img": "tir_Nom_2006", "s": "Eccolo in mezzo al sentiero, grande come una capanna: Nom, il Capotroll, con i suoi scagnozzi. È troppo presto per questa battaglia. Per tutti e due.", "g": {}, "c": [
	["Non sembra poi così terribile...", true, "Fila: Punti Nemico, più due nemici da 1 Punto (1-2 Gearloc) o da 5 (3-4), e Nom in cima. Nom se ne va alla fine del round 3 o quando scende a 5 PF.", {"a": 1, "p": 1, "b": 1}],
	["Indietro piano... anzi, veloce!", false, "Nom vi insegue giorno e notte: ognuno perde 2 PF e saltate il Recupero. L'Incontro si rimescola.", {"a": 1}]]},
"drellen1": {"n": "In cerca di un antidoto", "img": "tir_Drellen_2124", "s": "Una lista d'ingredienti disgustosi, passata sottobanco in una birreria: con quelli si prepara un antidoto contro Drellen.", "g": {}, "c": [
	["Raccogliamo un po' d'ingredienti!", true, "Fila: sei nemici da 1 Punto o tre da 5, al posto dei Punti Nemico. Poi rimescolate questo Incontro.", {"a": 2}],
	["Prepariamo l'antidoto!", false, "Servono, tra i nemici sconfitti, un Girino o una Rana e un Golem d'argilla; in 3-4 anche un Acquattato e un Golem di pietra. Il Gruppo diventa immune a Potenzia veleno di Drellen.", {"p": 1, "a": 1}]]},
"mulmesh1": {"n": "Odore di Gearloc", "img": "tir_Mulmesh_2050", "s": "Non serve essere un ranger per capire che vi seguono. Più occhi a ogni passo, sagome tra gli alberi. Che cosa aspettano?", "g": {}, "c": [
	["Un altro nodo allo stomaco...", false, "Una Bestia (da 1 Punto in 1-2 Gearloc, da 5 in 3-4) si unirà alla battaglia contro Mulmesh. Pescate un altro Incontro e rimescolate questo.", {}]]},
"re1": {"n": "Un pacco regalo", "img": "tir_GoblinKing_2115", "s": "Tre casse in mezzo alla strada. Due contengono roba utile. La terza puzza di goblin e porta scritto: con i saluti del Re Goblin.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Niente scatole puzzolenti con teste di goblin!", true, "Fila: Punti Nemico.", {}],
	["Proviamo a disinnescarla!", true, "Ognuno nomina una serratura e deve raggiungere 3 di quel tipo con uno scasso. Se ci riuscite tutti, la bomba è vostra e distruggerà il Trono del Re. Altrimenti 2 PF in meno a testa. Poi Fila: Punti Nemico.", {}]]},
"re2": {"n": "Abbiamo un problema di goblin", "img": "tir_GoblinKing_2116", "s": "Goblin ovunque, come locuste. Più ne abbattete e più ne arrivano. L'unica è puntare dritti al Re.", "g": {}, "c": [
	["Avanti! Il Re Goblin è vicino!", true, "Fila: Punti Nemico, più un Goblin da 1 Punto (1-2 Gearloc) o da 5 (3-4) in cima. Permanente: in ogni battaglia futura con Punti Nemico si aggiunge l'ultimo Goblin sconfitto.", {"p": 1, "a": 1, "b": 1}]]},
"gend1": {"n": "La sala e la Sfera", "img": "tir_Gendricks_2121", "s": "Marmo, avorio, oro. Al centro della sala una Sfera pulsa piano e osserva tutto. Distruggere una cosa così bella sembra un crimine. Pazienza.", "g": {}, "c": [
	["Abbattiamo quel pilastro!", true, "Fila: Punti Nemico. Una Sfera con 3 PF per Gearloc fa 1 Danno, alla fine di ogni round, a chi non le è adiacente. Va distrutta con tutti i nemici. Permanente: le Sfere di Gendricks avranno 3 PF.", {"p": 1, "a": 1, "b": 1}]]},
"gend2": {"n": "La lingua della Sfera", "img": "tir_Gendricks_2122", "s": "La Sfera appare dal nulla e parla in una lingua che nessuno conosce e tutti capiscono. Le sue richieste costeranno care.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Non c'è un piano B!", true, "Fila: Punti Nemico. Niente Piani di riserva in questa battaglia.", {}],
	["E un piano C?", true, "Fila: Punti Nemico. Ogni Ossa tirato da un Gearloc gli costa 1 Danno.", {"a": 1}]]},
"marrow1": {"n": "La cosa ci sfugge di mano", "img": "tir_Marrow_2046", "s": "Due bande di orchi convergono sull'unico passo tra le montagne e montano il campo proprio lì. Sanno del vostro arrivo.", "g": {}, "c": [
	["Comunque vada, farà male", true, "Fila: Punti Nemico, con più Orchi possibile. Nei primi 3 round gli Orchi sconfitti tornano in fondo alla Fila.", {"p": 1, "a": 2, "b": 1}]]},
"marrow2": {"n": "La guerra civile di Marrow", "img": "tir_Marrow_2047", "s": "Creature della palude contro l'élite dei coboldi, e voi nel mezzo. Chi sceglie la parte giusta se ne libera per sempre.", "g": {"p": 1, "a": 2, "b": 1}, "dopo": "Se vincete, il tipo sconfitto sparisce dal resto dell'Avventura.", "c": [
	["Coi coboldi. Abbasso la palude!", true, "Fila: Punti Nemico, solo nemici della Palude.", {}],
	["Con la palude. Sistemiamo i lucertoloni!", true, "Fila: Punti Nemico, solo nemici con le Squame.", {}]]},
"duster1": {"n": "Il branco nell'ombra", "img": "tir_Duster_2031", "s": "«Tornate a Obendar e bruciatela.» Duster esce dall'ombra, poi svanisce. I suoi lupi restano.", "g": {"p": 1, "a": 1}, "c": [
	["Non si scappa!", true, "Fila: Punti Nemico, più una Bestia da 5 Punti (1-2 Gearloc) o due (3-4) in cima.", {"b": 1}],
	["Magari sono amichevoli?", false, "Un Gearloc porge la mano e tira un D6. 1-2: il lupo se la porta via, -3 al dado Salute. 3-6: il branco se ne va. L'Incontro riesce comunque.", {"a": 1}]]},
"duster2": {"n": "Nella nebbia", "img": "tir_Duster_2030", "s": "Nebbia fitta, sussurri, e il volto di Duster ovunque. Poi la nebbia si alza: siete dentro una tana di lupi.", "g": {}, "c": [
	["Qualcuno ha avanzato un po' di carne?", true, "Fila: Punti Nemico, con più Bestie possibile. I nemici compaiono alle vostre spalle e hanno Sorpresa.", {"p": 1, "a": 2, "b": 1}]]},
"duster3": {"n": "Pietà per chi è perduto", "img": "tir_Duster_2041", "s": "In fondo a una scia di sangue c'è Duster, piegata in due. «Andatevene! Siete solo pedine del Consiglio!»", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["È una Gearloc. Aiutiamo i nostri.", false, "Usate Bottini curativi per ridarle 2 PF per ogni Gearloc. Se non potete, tocca all'altra scelta.", {"a": 1}],
	["E se fosse il suo piano fin dall'inizio?", true, "Fila: Punti Nemico.", {}]]},
}

static func elenco(tipo: String, mondo := "base") -> Array:
	var r := []
	if mondo != "base":
		for k in IncontriU.D:
			if k.substr(1).is_valid_int() and k[0] == ("u" if tipo == "g" else "v"): r.append(k)
		if mondo == "undertow": return r
	for k in D0:
		if tipo == "g" and k[0] == "g" and k.substr(1).is_valid_int(): r.append(k)
		if tipo == "s" and k[0] == "s" and k[1] != "p": r.append(k)
	return r
static func titolo(k: String) -> String: return D[k].n
static func testo_premi(r: Dictionary) -> String:
	var l := []
	if r.get("p", 0) > 0: l.append("%d %s" % [r.p, "Progresso" if r.p == 1 else "Progressi"])
	if r.get("a", 0) > 0: l.append("%d Addestramento" % r.a if r.a == 1 else "%d Addestramenti" % r.a)
	if r.get("b", 0) > 0: l.append("%d Bottino a testa" % r.b if r.b == 1 else "%d Bottini a testa" % r.b)
	if r.get("B", 0) > 0: l.append("%d Bottino per il Gruppo" % r.B if r.B == 1 else "%d Bottini per il Gruppo" % r.B)
	if r.get("t", 0) > 0: l.append("un Tesoro a testa")
	if r.get("T", 0) > 0: l.append("%d Tesori per il Gruppo" % r.T)
	return ", ".join(l)

# ------------------------------------------------------------------ svolgimento
func punti() -> int: return p.giorno * p.np()
func gr(a: int, b: int) -> int: return b if p.grande() else a

## Affronta l'Incontro del giorno. Restituisce true se si fa il Recupero.
func affronta() -> bool:
	for giro in 12:
		if p.fermata: return false
		var k: String = p.prossimo_incontro()
		p.incontro = k
		p.dico("Incontro: %s." % D[k].n)
		await p.ev("incontro", {"k": k})
		var ris: String = await _scegli_e_gioca(k)
		p.persist.erase("sorpresa_nemici")
		p.incontro = ""
		if ris == "altro": continue
		return not salta_recupero
	return true

func _scegli_e_gioca(k: String) -> String:
	var escluse := []
	var forzata := -1
	for giro in 12:
		if p.fermata: return "no"
		var o := []
		var idx := []
		for j in D[k].c.size():
			if j in escluse or (k == "sp6" and false): continue
			var c: Array = D[k].c[j]
			if k == "drellen1" and j == 1 and not _ingredienti(): continue
			if k == "duster3" and j == 0 and not _cure_duster(): continue
			if k == "s7" and j == 1 and p.eroi[0].bottini.is_empty(): continue
			if k == "g13" and j == 0 and _quanti_bott() < p.np(): continue
			if not IncontriU.possibile(self, k, j): continue
			if k == "g30" and _quanti_bott() == 0: pass
			o.append({"testo": c[0], "sotto": c[2], "premi": testo_premi(c[3]), "batt": c[1], "j": j})
			idx.append(j)
		for e in p.eroi:
			var dr: Dictionary = e.ha_bott("drone")
			if not dr.is_empty() and escluse.is_empty() and k[0] in ["u", "v", "g", "s"] and not k.begins_with("sp") and not k.begins_with("usp") and D[k].c.any(func(c): return not c[1]):
				o.append({"testo": "Manda il Drone", "sotto": "La prima scelta senza battaglia diventa una battaglia semplice: Punti Nemico e nient'altro. Stesse ricompense.", "premi": testo_premi(D[k].g), "batt": true, "j": 90})
				idx.append(90)
				break
		var s := 0
		if forzata >= 0: s = idx.find(forzata)
		else: s = await p.scegli(-1, "incontro", D[k].n, o, {"inc": k, "mostra": true})
		if s < 0 or p.fermata: return "no"
		var j2: int = idx[s]
		if j2 == 90:
			for e in p.eroi:
				var dr2: Dictionary = e.ha_bott("drone")
				if not dr2.is_empty():
					dr2["volte"] = dr2.get("volte", 0) + 1
					if dr2.volte >= 2: p.butta(e, dr2)
					break
			for q in D[k].c.size():
				if not D[k].c[q][1]: j2 = q
			p.dico("Il Drone disturba l'Incontro: si combatte.")
			var rd := ris(await bat({"terreno": "terra"} if p.mondo() != "base" else {}))
			await _conclusione(k, j2, rd)
			return rd
		p.dico("Scelta: %s" % D[k].c[j2][0])
		var r: String = await _gioca(k, j2)
		if p.fermata: return "no"
		if r.begins_with("altra"):
			# tocca all'altra scelta
			forzata = 1 - j2
			continue
		if r == "ripeti": continue
		await _conclusione(k, j2, r)
		return r
	return "no"

func _conclusione(k: String, j: int, r: String) -> void:
	var tot_hp := 0.0
	for e in p.eroi: tot_hp += float(e.hp) / e.max_hp() / p.np()
	p.stat.inc.append([k, j, r, p.giorno, tot_hp])
	if r == "ok":
		p.fase = "ricompense"
		var g: Dictionary = D[k].g
		var c: Dictionary = D[k].c[j][3]
		var tot := {}
		for q in ["p", "a", "b", "B", "t", "T"]: tot[q] = g.get(q, 0) + c.get(q, 0)
		if k == "s2" and j == 1: tot.p = 0
		p.progressi += tot.p
		p.completati.append(k)
		if testo_premi(tot) != "": p.dico("Incontro riuscito: %s." % testo_premi(tot))
		await p.ev("ricompense", {"tot": tot, "k": k, "testo": testo_premi(tot)})
		if tot.b > 0: await p.bottino_a_testa(tot.b)
		if tot.B > 0: await p.bottini_gruppo(tot.B)
		var chiusi := []
		for e in p.eroi: for bz in e.bottini: if bz.t and not bz.ok: chiusi.append(bz)
		if tot.t > 0: await p.tesoro_a_testa()
		if tot.T > 0: await p.bottini_gruppo(tot.T, true)
		if tesori_aperti:
			for e in p.eroi:
				for bz in e.bottini:
					if bz.t and not bz.ok and not bz in chiusi:
						bz.ok = true
						bz.lock = 3
						await p.ev("tesoro", {"eroe": e.i, "b": bz})
		if tot.a > 0: await p.addestra_tutti(tot.a, k == "sp5" and j == 1)
		if k == "sp5" and j == 0: pass
	elif r == "no":
		p.dico("Incontro fallito: nessuna ricompensa.")
		await p.ev("ricompense", {"tot": {}, "k": k, "testo": "Incontro fallito: nessuna ricompensa."})

# ------------------------------------------------------------------ battaglie
func _fila(ids: Array) -> Array: return ids.map(func(i): return {"id": i})

func _razzi(pt: int) -> int:
	for e in p.eroi:
		var b: Dictionary = e.ha_bott("razzo")
		if not b.is_empty() and pt > 1:
			if await p.si(e.i, "razzo", "Battaglia da %d Punti Nemico: %s usa il Razzo diversivo (-3)?" % [pt, e.nome], {"pt": pt}):
				p.usa_bottino(e, b)
				pt = maxi(1, pt - 3)
		var dd: Dictionary = e.ha_bott("dardi")
		if not dd.is_empty() and pt > 1:
			if await p.si(e.i, "razzo", "Battaglia da %d Punti Nemico: %s usa i Dardi soporiferi (-2)?" % [pt, e.nome], {"pt": pt + 1}):
				p.usa_bottino(e, dd)
				pt = maxi(1, pt - 2)
	return pt

## Battaglia con Punti Nemico. x: regole; o: composizione della Fila.
func bat(x := {}, o := {}) -> bool:
	var pt: int = punti() + o.get("piu", 0)
	pt = await _razzi(maxi(1, pt))
	var f: Array = p.crea_fila(pt, o)
	if p.persist.has("goblin_sempre") and p.persist.has("ultimo_goblin"):
		var g: String = p.persist.ultimo_goblin
		var quale := g
		if g in p.sconfitti: p.sconfitti.erase(g)
		else: quale = p.pesca_nemico(Dati.nemico(g).pt, func(n): return n.tipo == "goblin")
		if quale != "": f = _inserisci(f, quale)
	for q in p.persist.get("in_rete", []): f.append(q)
	p.persist.erase("in_rete")
	if p.mondo() != "base" and not x.has("terreno"): x["terreno"] = "terra"
	return await bat_fila(_fila(f), x, o)

func _inserisci(f: Array, idn: String) -> Array:
	# al posto giusto: i più grossi in cima
	var k := 0
	while k < f.size() and Dati.nemico(f[k]).pt >= Dati.nemico(idn).pt: k += 1
	f.insert(k, idn)
	return f

func bat_fila(f: Array, x := {}, o := {}) -> bool:
	for c in o.get("cima", []):
		var n: String = p.pesca_nemico(c, o.get("filtro", Callable()))
		if n == "" and o.has("filtro"): n = p.cerca_fuori(c, o.filtro)
		if n == "": n = p.pesca_nemico(c)
		if n != "":
			var d := {"id": n}
			if c == 20: d["stella"] = true
			f.push_front(d)
	for c in o.get("fondo", []):
		var n2: String = p.pesca_nemico(c)
		if n2 != "":
			var d2 := {"id": n2}
			if o.has("piu_hp"): d2["piu_hp"] = o.piu_hp
			f.append(d2)
	for c in o.get("cima_id", []): f.push_front({"id": c})
	for c in o.get("fondo_id", []): f.append({"id": c})
	if x.get("solo_due", false):
		while f.size() > 2:
			var via: Dictionary = f.pop_back()
			p.rimetti(via.id)
	if p.persist.get("sorpresa_nemici", false) and not x.has("sorpresa"): x["sorpresa"] = "nemici"
	for e in p.eroi:
		if p.persist.has("buff_%d" % e.i):
			e.buff += p.persist["buff_%d" % e.i]
			p.persist.erase("buff_%d" % e.i)
	var b = Battaglia.new()
	b.p = p
	b.x = x
	b.fila = f
	return await b.combatti()

func ris(v: bool) -> String: return "ok" if v else "no"
func ripeti_n(v: int, n: int) -> Array:
	var r := []
	for k in n: r.append(v)
	return r

func _uno(chiave: String, titolo: String) -> Eroe: return await p.scegli_eroe(chiave, titolo, p.eroi)

func _quanti_bott() -> int:
	var t := 0
	for e in p.eroi: t += e.bottini.size()
	return t

func _cedi_bottini(n: int, motivo: String) -> int:
	var dati := 0
	for q in n:
		var o := []
		for e in p.eroi:
			for b in e.bottini: o.append({"testo": "%s (%s)" % [p.nome_bott(b), e.nome], "b": b, "di": e, "sotto": p.testo_bott(b)})
		if o.is_empty(): break
		var k: int = await p.scegli(p.capo(), "cedi", motivo, o)
		if k < 0: break
		p.butta(o[k].di, o[k].b)
		dati += 1
	return dati

func _d6(titolo: String, n := 1) -> Array:
	var d := []
	for q in n: d.append({"t": "d6", "v": p.d6()})
	await p.ev("tiro", {"dadi": d, "titolo": titolo})
	return d.map(func(z): return z.v)

func _gioca(k: String, j: int) -> String:
	if IncontriU.D.has(k): return await IncontriU.gioca(self, k, j)
	match k + "/" + str(j):
		"sp1/0": return "ok"
		"sp1/1":
			for e in p.eroi:
				var l := []
				for q in 2:
					var b := p.pesca_bottino()
					if b != "": l.append(p.nuovo_bott(b))
				var o := []
				for b in l: o.append({"testo": p.nome_bott(b), "b": b, "sotto": p.testo_bott(b)})
				var s: int = await p.scegli(e.i, "tieni_bottino", "%s: quale Bottino tieni?" % e.nome, o, {"mostra": true})
				for q in l.size():
					if q == s: await p.dai_bottino(e, l[q])
					else: p.sca_bott.append(l[q].id)
			return "ok"
		"sp2/0", "sp2/1":
			var v: bool = await bat({"frecce": j == 0})
			if not v: p.mazzo.push_front("sp2")
			return ris(v)
		"sp3/0":
			var d: Array = await _d6("Vi hanno visti?", p.np())
			if d.min() <= 2:
				for q in p.mazzo.size():
					if p.mazzo[q] in Dati.TIRANNI[p.tiranno].inc:
						var t: String = p.mazzo[q]
						p.mazzo.remove_at(q)
						p.mescola(p.mazzo)
						p.mazzo.push_front(t)
						p.dico("Vi hanno scoperti! Domani vi aspetta «%s»." % titolo(t))
						break
			return "ok"
		"sp3/1":
			p.aggiungi_speciale("sp6")
			return "ok"
		"sp4/0":
			if (await _d6("Fuga!"))[0] <= 3:
				for e in p.eroi: p.perdi_hp(e, mini(2, maxi(0, e.hp - 1)))
			else: await _cedi_bottini(1, "Quale Bottino perdete nella fuga?")
			p.mazzo.append("sp4")
			var alt: String = p.mazzo.pop_front()
			p.mescola(p.mazzo)
			p.mazzo.push_front(alt)
			return "altro"
		"sp4/1": return ris(await bat({}, {"fondo": [gr(5, 20)], "piu_hp": 3}))
		"sp5/0":
			for e in p.eroi:
				var l2 := []
				for q in 2:
					var b2 := p.pesca_tesoro()
					if b2 != "": l2.append(p.nuovo_bott(b2, true))
				var o2 := []
				for b in l2: o2.append({"testo": p.nome_bott(b), "b": b, "sotto": p.testo_bott(b)})
				var s2: int = await p.scegli(e.i, "tieni_bottino", "%s: quale Tesoro tieni?" % e.nome, o2, {"mostra": true})
				for q in l2.size():
					if q == s2: await p.dai_bottino(e, l2[q])
					else: p.sca_tes.append(l2[q].id)
				await _scasso_libero(e)
			return "ok"
		"sp5/1": return "ok"
		"sp6/0":
			for e in p.eroi:
				if await p.freccette(e):
					for q in 2:
						var b3 := p.pesca_bottino()
						if b3 != "": await p.dai_bottino(e, p.nuovo_bott(b3))
				elif e.bottini.size() > 0:
					var o3 := []
					for b in e.bottini: o3.append({"testo": p.nome_bott(b), "b": b, "sotto": p.testo_bott(b)})
					var s3: int = await p.scegli(e.i, "scarta_bottino", "%s ha perso: quale Bottino scarta?" % e.nome, o3)
					if s3 >= 0: p.butta(e, o3[s3].b)
			p.rimescola_incontro("sp6")
			return "fatto"
		"sp6/1":
			var v2: bool = await bat({"danno_inizio": p.np()})
			if not v2: p.rimescola_incontro("sp6")
			return ris(v2)
		"g1/0": return ris(await bat({}, {"piu": gr(3, 6), "tipo": "palude", "anche_fuori": true}))
		"g1/1":
			var vel := []
			for e in p.eroi:
				if (await _d6("Prova di Salute: " + e.nome))[0] >= e.hp:
					vel.append(e.i)
					p.dico("%s non regge la puzza: Veleno 2." % e.nome, e.id)
			return ris(await bat({"veleno_paluda": vel}))
		"g2/0":
			var c := {"solo_distanza_r1": true, "drago20": "dragon_elder"}
			var f2 := func(n): return n.id.begins_with("dragon") or n.id == "bone_dragon"
			if p.grande(): c["drago20"] = "?"
			var v3: bool = await bat(c, {"cima": [gr(5, 20)], "filtro": f2})
			if v3:
				for q in p.sconfitti:
					if q in ["dragon_elder", "bone_dragon"]:
						p.aggiungi_speciale("sp4")
						break
			return ris(v3)
		"g2/1": return ris(await bat({"fuoco": true}))
		"g3/0": return ris(await bat({"rinforzo5": true}))
		"g3/1":
			await _tesoro_al_volo()
			return ris(await bat())
		"g4/0":
			var ap := 0
			var ser := [["L", 3], ["T", 4], ["F", 5], ["T", 2]]
			for e in p.eroi:
				if ap < p.np(): ap = await p.scassina(e, ser, ap, "Catene")
			if ap >= p.np():
				p.dico("Le catene cadono: Sorpresa!")
				return ris(await bat({"sorpresa": "gruppo"}))
			for e in p.eroi: p.perdi_hp(e, mini(2, maxi(0, e.hp - 1)))
			return "altra"
		"g4/1": return ris(await bat({"no_dado_att": true}))
		"g5/0": return "ok"
		"g5/1": return ris(await bat({"sorpresa": "gruppo"}, {"cima": ripeti_n(gr(1, 5), 2)}))
		"g6/0": return ris(await bat({"max_des": 3, "miasmi": true}))
		"g6/1": return ris(await bat({"difesa_prima": true, "arcieri": true}))
		"g7/0": return ris(await bat({"corsia1": true, "fila_indiana": true, "max_n": 2, "max_g": 2}))
		"g7/1": return ris(await bat({"meno_des": 1, "fango": true}))
		"g8/0": return ris(await bat({}, {"cima": ripeti_n(5, gr(1, 2))}))
		"g8/1": return ris(await bat({}, {"piu": -2}))
		"g9/0":
			var e2: Eroe = await _uno("tiratore", "Chi tira alla vedetta?")
			var o4 := []
			for q in range(1, e2.att_tot() + 1): o4.append({"testo": "%d dad%s" % [q, "o" if q == 1 else "i"], "n": q})
			if o4.is_empty(): return "altra"
			var s4: int = await p.scegli(e2.i, "quanti_dadi", "%s: quanti dadi Attacco usi? Saranno esauriti in battaglia." % e2.nome, o4)
			var n4: int = o4[maxi(0, s4)].n
			var tt := []
			var tot := 0
			for q in n4:
				var vv: int = p.tira(Dati.D_ATT)
				tot += vv
				tt.append({"t": "att", "v": vv})
			await p.ev("tiro", {"eroe": e2.i, "dadi": tt, "titolo": "Il tiro alla vedetta"})
			p.persist["vedetta"] = [e2.i, n4]
			if tot >= 2:
				p.dico("Centro! La vedetta non suonerà.")
				p.persist.erase("vedetta")
				return ris(await bat({"meno_att_%d" % e2.i: n4}, {"piu": -2}))
			p.dico("Mancato: la tromba suona!")
			return "altra"
		"g9/1":
			var xx := {"bugle": true}
			if p.persist.has("vedetta"):
				xx["meno_att_%d" % p.persist.vedetta[0]] = p.persist.vedetta[1]
				p.persist.erase("vedetta")
			return ris(await bat(xx))
		"g10/0":
			var o5 := []
			for q in range(1, 7): o5.append({"testo": str(q), "sotto": "%d%% di riuscita: %d Bottini. Altrimenti +%d Punti Nemico." % [roundi((6 - q) * 100 / 6.0), q, q]})
			var n5: int = await p.scegli(p.capo(), "ceppo", "Quanti oggetti arraffate dal ceppo?", o5) + 1
			var piu := 0
			if (await _d6("Mano svelta"))[0] > n5:
				p.dico("Arraffati %d Bottini!" % n5)
				await p.bottini_gruppo(n5)
			else:
				p.dico("La trappola scatta: +%d Punti Nemico." % n5)
				piu = n5
			return ris(await bat({}, {"piu": piu}))
		"g11/0": return ris(await bat({"prima_mischia": true}))
		"g11/1": return ris(await bat({"mischia_solo_dif": 2}))
		"g12/0": return ris(await bat({}, {"piu": gr(6, 12)}))
		"g12/1": return ris(await bat({"sorpresa": "gruppo"}))
		"g13/0":
			await _cedi_bottini(p.np(), "Quale Bottino cedete ai Mohlnor?")
			p.aggiungi_speciale("sp6")
			return "ok"
		"g13/1":
			var e3: Eroe = await _uno("campione", "Chi affronta le quattro figure incappucciate?")
			var st := []
			var hp := [3, 5, 4, 4]
			for q in 4: st.append({"inerte": true, "nome": "Incappucciato", "chip": "figura", "hp": hp[q], "pos": 4 + q})
			return ris(await bat_fila([], {"sul_tappeto": st, "solo_eroe": e3.i, "limite_round": 5}))
		"g14/0":
			var ids := []
			for q in 2: ids.append(p.pesca_nemico(5))
			if not await bat_fila(_fila(ids.filter(func(z): return z != ""))): return "no"
			if punti() - 8 <= 0: return "ok"
			p.dico("Adesso il resto della banda!")
			return ris(await bat({}, {"piu": -8}))
		"g14/1":
			var dd: Array = await _d6("Quanti sono?", 2)
			return ris(await bat({"sorpresa": "gruppo"}, {"piu": dd[0] + dd[1]}))
		"g15/0": return ris(await bat({"meno_hp": 2}, {"cima": ripeti_n(gr(1, 5), 2)}))
		"g15/1":
			var v4: bool = await bat({}, {"cima": [1, 1, 5] if not p.grande() else [5, 5, 5]})
			tutte_opzioni = v4
			return ris(v4)
		"g16/0":
			var e4: Eroe = await _uno("scassinatore", "Chi disinnesca l'esplosivo? Leva 4, Scatto 3")
			p.persist["sorpresa_nemici"] = true
			if await p.scassina(e4, [["L", 4], ["T", 3]], 0, "Esplosivo") < 2: return "altra"
			return ris(await bat({"sorpresa": "nemici"}))
		"g16/1":
			var v5: int = (await _d6("Chi l'ha calpestata?"))[0]
			var bd := 99
			var chi := []
			for e in p.eroi:
				if absi(e.hp - v5) < bd:
					bd = absi(e.hp - v5)
					chi = [e]
				elif absi(e.hp - v5) == bd: chi.append(e)
			var e5: Eroe = await p.scegli_eroe("perde", "Chi subisce la trappola (3 PF)?", chi)
			p.perdi_hp(e5, 3)
			return ris(await bat())
		"g17/0":
			var e6: Eroe = await _uno("campione", "Chi è il vostro campione?")
			return ris(await bat({"solo_eroe": e6.i, "duello": true, "max_n": 1}))
		"g17/1": return ris(await bat({}, {"piu": gr(4, 8)}))
		"g18/0": return ris(await bat({}, {"fondo": ripeti_n(5, p.np())}))
		"g18/1": return ris(await bat({}, {"piu": 6, "fondo": ripeti_n(1, p.np())}))
		"g18/2":
			for q in 2: await p.esplora(p.eroi[p.capo()], 20)
			p.mazzo.push_front(k)
			return "fatto"
		"g19/0": return ris(await bat({"no_ab_fino": 99, "doppie_ossa": true}))
		"g19/1": return ris(await bat({"ladri": true}))
		"g20/0": return ris(await bat({"no_dif": true}))
		"g20/1": return ris(await bat({"solo_dif_fino": 2}))
		"g21/0":
			var tot2 := 0
			for e in p.eroi: tot2 += e.att_tot() + e.dif_tot()
			var o6 := []
			for q in range(1, mini(6, tot2 - 1) + 1): o6.append({"testo": "%d dad%s" % [q, "o" if q == 1 else "i"], "sotto": "Il nemico da 20 è Stordito %d volte su 6." % q})
			var n6: int = maxi(0, await p.scegli(p.capo(), "corsa", "Quanti dadi Attacco e Difesa esaurisce il Gruppo?", o6)) + 1
			var cfgx := {"dadi_ossa": n6}
			var tolti := {}
			for q in n6:
				var o7 := []
				for e in p.eroi:
					var ta: int = tolti.get("a%d" % e.i, 0)
					var td: int = tolti.get("d%d" % e.i, 0)
					if e.att_tot() - ta > 0: o7.append({"testo": "%s: 1 Attacco" % e.nome, "k": "a%d" % e.i})
					if e.dif_tot() - td > 0: o7.append({"testo": "%s: 1 Difesa" % e.nome, "k": "d%d" % e.i})
				var s7: int = await p.scegli(p.capo(), "corsa_dado", "Quale dado si esaurisce? (%d di %d)" % [q + 1, n6], o7)
				if s7 >= 0: tolti[o7[s7].k] = tolti.get(o7[s7].k, 0) + 1
			for q in tolti: cfgx[("meno_att_" if q[0] == "a" else "meno_dif_") + q.substr(1)] = tolti[q]
			var v6: bool = await bat(cfgx, {"cima": [20]})
			if v6: p.aggiungi_speciale("sp4")
			return ris(v6)
		"g21/1": return ris(await bat({"danno_inizio": 2}))
		"g22/0", "g22/1":
			var v7: bool = await bat({"incendio": j == 1}, {"cima": [20]})
			if v7: p.aggiungi_speciale("sp4")
			return ris(v7)
		"g23/0":
			var e7: Eroe = await _uno("tiratore", "Chi scocca le frecce?")
			var c7 := 0
			for z in await _d6("%s tira 4 frecce: colpisce con 3+" % e7.nome, 4):
				if z >= 3: c7 += 1
			p.dico("%d centri su 4." % c7)
			return ris(c7 >= 3)
		"g23/1":
			p.aggiungi_speciale("sp6")
			return ris(await _torneo())
		"g24/1": return ris(await _torneo())
		"g24/0":
			var id5 := ""
			for q in p.maz_tes + p.sca_tes:
				if (Dati.TESORI[q][3] as Array).max() >= 5:
					id5 = q
					break
			if id5 == "": return "ok"
			p.maz_tes.erase(id5)
			p.sca_tes.erase(id5)
			var tz := p.nuovo_bott(id5, true)
			var sr: Array = Dati.TESORI[id5][3]
			var ser2 := [["L", sr[0]], ["T", sr[1]], ["F", sr[2]]]
			for e in p.eroi:
				tz.lock = await p.scassina(e, ser2, tz.lock, "Il Tesoro dei mercanti")
				if tz.lock >= 3: break
			if tz.lock < 3:
				p.sca_tes.append(id5)
				return "no"
			tz.ok = true
			var e8: Eroe = await p.scegli_eroe("assegna", "Aperto! A chi va %s?" % p.nome_bott(tz), p.eroi, {"testo": p.testo_bott(tz), "b": tz})
			await p.dai_bottino(e8, tz)
			return "ok"
		"g25/0":
			var st2 := []
			var pos := [5, 6, 4, 7, 1]
			var dv: Array = await _d6("PF dei topi", p.np() + 1)
			for q in p.np() + 1: st2.append({"inerte": true, "nome": "Topo", "chip": "topo", "hp": dv[q], "pos": pos[q]})
			var xr := {"sul_tappeto": st2, "limite_round": 1, "ammessi": 1}
			var v8: bool = await bat_fila([], xr)
			if v8 and xr.get("rimasti", 0) == 0: p.aggiungi_speciale("sp5")
			return ris(v8)
		"g26/0":
			await _tesoro_al_volo()
			return "ok"
		"g26/1":
			var o8 := []
			for q in range(1, 5): o8.append({"testo": "%d baril%s" % [q, "e" if q == 1 else "i"]})
			var nb: int = await p.scegli(p.capo(), "barili", "Quanti barili attaccate? Al massimo uno a testa.", o8) + 1
			var bh: Array = await _d6("PF dei barili", nb)
			bh.sort()
			bh.reverse()
			var presi := 0
			var er := p.eroi.duplicate()
			er.sort_custom(func(a, b): return a.att_tot() > b.att_tot())
			for q in mini(nb, er.size()):
				var dn := 0
				var tl := []
				for z in er[q].att_tot():
					var w: int = p.tira(Dati.D_ATT)
					dn += w
					tl.append({"t": "att", "v": w})
				await p.ev("tiro", {"eroe": er[q].i, "dadi": tl, "titolo": "%s contro un barile da %d PF" % [er[q].nome, bh[q]]})
				if dn >= bh[q]: presi += 1
			p.dico("Barili distrutti: %d." % presi)
			if presi > 0: await p.bottini_gruppo(presi)
			return "ok"
		"g27/0":
			var la: Array = await _d6("Distanza delle lanterne", p.np())
			la.sort()
			var it := []
			var pr2 := []
			for e in p.eroi:
				var z2: int = p.tira(e.d.ini)
				it.append(z2)
				pr2.append({"t": "ini", "v": z2})
			await p.ev("tiro", {"dadi": pr2, "titolo": "I vostri lanci"})
			it.sort()
			var sp := 0
			for z in it:
				if sp < la.size() and z >= la[sp]: sp += 1
			p.dico("Lanterne spente: %d." % sp)
			if sp > 0: await p.bottini_gruppo(sp)
			return "ok"
		"g28/0":
			await _bestiole()
			return "ok"
		"g29/0": return ris(await _macerie())
		"g30/0":
			var mx := mini(4, _quanti_bott())
			var o9 := [{"testo": "Nessuno"}]
			for q in range(1, mx + 1): o9.append({"testo": "%d Bottin%s" % [q, "o" if q == 1 else "i"]})
			var nq: int = await p.scegli(p.capo(), "vecchina", "Quanti Bottini date alla vecchina?", o9, {"mostra": true})
			var dati: int = await _cedi_bottini(maxi(0, nq), "Che cosa date alla vecchina?")
			if p.np() == 1: dati *= 2
			var so := 0
			if dati > 0:
				for z in await _d6("La bussola", dati): so += z
			if so == 0:
				p.dico("La vecchina se ne va: perdete un giorno.")
				perdi_giorno = true
				return "no"
			p.progressi += 1
			p.completati.append(k)
			p.dico("Totale %d: 1 Progresso." % so)
			if so >= 19: await p.tesoro_a_testa()
			elif so >= 13: await p.bottini_gruppo(1, true)
			await p.addestra_tutti(1 if so <= 6 else 2, false)
			return "fatto"
		"s1/0": return ris(await bat({"corsia1": true, "max_n": 1}, {"piu": 2}))
		"s1/1":
			var fl: Array = p.crea_fila(punti())
			var dist := 0
			for q in fl:
				if Dati.nemico(q).forma == "d": dist += 1
				p.rimetti(q)
			var pd := 0
			var td2 := []
			for q in dist * 2:
				var z3: int = p.tira(Dati.D_ATT)
				pd += z3
				td2.append({"t": "att", "v": z3})
			p.dico("Nemici a distanza: %d." % dist)
			if dist > 0: await p.ev("tiro", {"dadi": td2, "titolo": "Frecce alle spalle"})
			if pd > 0: p.perdi_hp(p.eroi[0], pd)
			return ris(p.eroi[0].hp > 0)
		"s2/0": return ris(await bat({"distanza_prima": true}, {"piu": 2}))
		"s2/1": return ris(await bat({"sorpresa": "gruppo", "fermi_r1": true}, {"piu": 2}))
		"s3/0":
			var sg := p.pesca_nemico(5, func(n): return n.id == "stone_golem")
			if sg == "": sg = p.cerca_fuori(5, func(n): return n.id == "stone_golem")
			return ris(await bat_fila([{"id": "stone_golem"}]))
		"s3/1": return ris(await bat({"gol": true}))
		"s4/0", "s4/1":
			for q in [[1, "dire_pup"], [5, "dire_wolf"]]:
				if p.pesca_nemico(q[0], func(n): return n.id == q[1]) == "": p.cerca_fuori(q[0], func(n): return n.id == q[1])
			return ris(await bat_fila([{"id": "dire_wolf"}, {"id": "dire_pup"}], {"no_ab_fino": 2} if j == 0 else {"solo_ab_fino": 2}))
		"s5/0":
			var e9: Eroe = p.eroi[0]
			if await p.scassina(e9, [["F", 3], ["L", 2]], 0, "Corde e catene") >= 2:
				for b in e9.bottini.duplicate():
					if not b.t: p.butta(e9, b)
				for q in 2:
					var b4 := p.pesca_bottino()
					if b4 != "": await p.dai_bottino(e9, p.nuovo_bott(b4))
				return "ok"
			p.perdi_hp(e9, mini(2, maxi(0, e9.hp - 1)))
			return "altra"
		"s5/1":
			p.perdi_hp(p.eroi[0], mini(3, maxi(0, p.eroi[0].hp - 1)))
			meta_cura = true
			return "ok"
		"s6/0", "s6/1":
			var i5 := []
			for q in 2: i5.append(p.pesca_nemico(5))
			return ris(await bat_fila(_fila(i5.filter(func(z): return z != "")), {"trappola": true} if j == 0 else {"sorpresa": "gruppo", "spuntoni": true}))
		"s7/0": return ris(await bat({"rinforzo_d6": true}))
		"s7/1":
			await _cedi_bottini(1, "Quale Bottino offri?")
			if (await _d6("Accetterà?"))[0] <= 3:
				p.dico("Si tiene il Bottino, ma non è soddisfatto.")
				return "ripeti"
			return "ok"
		"s8/0":
			p.eroi[0].buff += 5
			return ris(await bat({}, {"cima": [5]}))
		"s8/1":
			await p.dai_bottino(p.eroi[0], p.nuovo_bott("acqua"))
			return "ok"
		"s9/0": return ris(await bat({"meno_hp": 2}, {"cima": [5]}))
		"s9/1":
			var v9: bool = await bat({"alleato": true}, {"cima": [5]})
			if v9:
				p.persist["no_sp6"] = true
				p.mazzo.erase("sp6")
			return ris(v9)
		"s10/0": return ris(await bat({"debole_corsia1": true, "piu_att": 1, "no_ab_fino": 2}))
		"s10/1": return ris(await bat({"no_ab_fino": 1}))
		"s11/0": return ris(await bat({"ritorno": true}, {"soli1": true}))
		"s11/1":
			var im := []
			for q in 2: im.append(p.pesca_nemico(5, func(n): return n.forma == "m"))
			return ris(await bat_fila(_fila(im.filter(func(z): return z != "")), {"toccata": true}))
		"s12/0":
			p.eroi[0].st.hp = maxi(0, p.eroi[0].st.hp - 1)
			p.eroi[0].hp = mini(p.eroi[0].hp, p.eroi[0].max_hp())
			return "ok"
		"s12/1":
			p.eroi[0].esaurisci_poi = 3
			return "ok"
		"nom1/0":
			var f3: Array = p.crea_fila(await _razzi(punti()))
			for q in 2:
				var nn := p.pesca_nemico(gr(1, 5))
				if nn != "": f3 = _inserisci(f3, nn)
			return ris(await bat_fila([{"id": "nom"}] + _fila(f3), {"nom_scappa": true}))
		"nom1/1":
			for e in p.eroi: p.perdi_hp(e, mini(2, maxi(0, e.hp - 1)))
			await p.addestra_tutti(1, false)
			salta_recupero = true
			p.rimescola_incontro("nom1")
			return "fatto"
		"drellen1/0":
			var sd: int = await p.scegli(-1, "ingredienti", "Chi affrontate?", [{"testo": "Sei nemici da 1 Punto"}, {"testo": "Tre nemici da 5 Punti"}])
			var l3 := []
			for q in (6 if sd == 0 else 3): l3.append(p.pesca_nemico(1 if sd == 0 else 5))
			var va: bool = await bat_fila(_fila(l3.filter(func(z): return z != "")))
			p.rimescola_incontro("drellen1")
			return ris(va)
		"drellen1/1":
			p.persist["antidoto"] = true
			p.dico("L'antidoto è pronto!")
			return "ok"
		"mulmesh1/0":
			var bs := p.pesca_nemico(gr(1, 5), func(n): return n.tipo == "bestia")
			if bs != "":
				p.persist["bestie"] = p.persist.get("bestie", []) + [bs]
				p.dico("%s vi segue: sarà con Mulmesh." % Dati.nemico(bs).nome)
			p.mazzo.append("mulmesh1")
			if p.mazzo[0] == "mulmesh1" and p.mazzo.size() == 1:
				p.mescola(p.riserva_inc)
				if p.riserva_inc.size() > 0: p.mazzo.push_front(p.riserva_inc.pop_front())
			var a3: String = p.mazzo.pop_front()
			p.mescola(p.mazzo)
			p.mazzo.push_front(a3)
			return "altro"
		"re1/0": return ris(await bat())
		"re1/1":
			var tutti := true
			for e in p.eroi:
				var o10 := []
				for t in ["L", "T", "F"]: o10.append({"testo": Partita.NOMI_SERR[t], "t": t})
				var s10: int = await p.scegli(e.i, "tipo_serratura", "%s: quale tipo di serratura tenti (serve 3)?" % e.nome, o10)
				if await p.scassina(e, [[o10[maxi(0, s10)].t, 3]], 0, "La bomba") < 1: tutti = false
			if tutti:
				p.dico("Disinnescata! La bomba è vostra.")
				var eb: Eroe = await p.scegli_eroe("assegna", "Chi porta la bomba del Re?", p.eroi)
				await p.dai_bottino(eb, p.nuovo_bott("bombaRe"))
			else:
				p.dico("BOOM!")
				for e in p.eroi: p.perdi_hp(e, mini(2, maxi(0, e.hp - 1)))
			return ris(await bat())
		"re2/0":
			var vb: bool = await bat({}, {"cima": [gr(1, 5)], "filtro": func(n): return n.tipo == "goblin"})
			if vb: p.persist["goblin_sempre"] = true
			return ris(vb)
		"gend1/0":
			var vc: bool = await bat({"sul_tappeto": [{"inerte": true, "nome": "Sfera", "chip": "sfera", "hp": 3 * p.np(), "pos": 3}], "sfera_dan": true})
			if vc: p.persist["sfera3"] = true
			return ris(vc)
		"gend2/0": return ris(await bat({"no_bp": true}))
		"gend2/1": return ris(await bat({"ossa_male": true}))
		"marrow1/0": return ris(await bat({"ritorno_orchi": true}, {"tipo": "orco"}))
		"marrow2/0", "marrow2/1":
			var tp := "palude" if j == 0 else "squame"
			var vd: bool = await bat({}, {"tipo": tp, "solo": true})
			if vd:
				p.persist["bando"] = tp
				for q in p.pile: p.pile[q] = p.pile[q].filter(func(z): return Dati.nemico(z.id).tipo != tp)
				p.sconfitti = p.sconfitti.filter(func(z): return Dati.nemico(z).tipo != tp)
				p.dico("%s: spariti dal resto dell'Avventura." % Dati.TIPI[tp])
			return ris(vd)
		"duster1/0": return ris(await bat({}, {"cima": ripeti_n(5, gr(1, 2)), "filtro": func(n): return n.tipo == "bestia"}))
		"duster1/1":
			var ea: Eroe = await _uno("mano", "Chi porge la mano al lupo?")
			if (await _d6("Il lupo annusa..."))[0] <= 2:
				ea.st.hp = maxi(0, ea.st.hp - 3)
				ea.hp = mini(ea.hp, ea.max_hp())
				p.dico("Il lupo se ne va. Con la mano di %s." % ea.nome, ea.id)
			else: p.dico("Il branco se ne va in silenzio.")
			return "ok"
		"duster2/0": return ris(await bat({"nebbia": true, "sorpresa": "nemici"}, {"tipo": "bestia"}))
		"duster3/0":
			var serve := 2 * p.np()
			while serve > 0 and not p.fermata:
				var oc := []
				for e in p.eroi:
					for b in e.bottini:
						var cu := _cura_di(b)
						if cu > 0: oc.append({"testo": "%s di %s (%d PF)" % [p.nome_bott(b), e.nome, cu], "b": b, "di": e, "n": cu})
				if oc.is_empty(): break
				var sc: int = await p.scegli(p.capo(), "cedi", "Duster ha bisogno ancora di %d PF: quale Bottino usate?" % serve, oc)
				if sc < 0: break
				serve -= oc[sc].n
				p.butta(oc[sc].di, oc[sc].b)
			return "ok"
		"duster3/1": return ris(await bat())
	return "ok"

func _cura_di(b: Dictionary) -> int:
	if b.t: return 0
	match b.id:
		"bacche", "carnepalude": return 5
		"semi", "acqua": return 2
		"stufato": return b.hp
		"erbe": return b.usi
	return 0

func _cure_duster() -> bool:
	var t := 0
	for e in p.eroi:
		for b in e.bottini: t += _cura_di(b)
	return t >= 2 * p.np()

func _ingredienti() -> bool:
	var s := p.sconfitti
	if not ("bog_pole" in s or "bog_frog" in s) or not "clay_golem" in s: return false
	return not p.grande() or ("bog_lurk" in s and "stone_golem" in s)

func _torneo() -> bool:
	var v := 0
	for e in p.eroi:
		if await p.freccette(e):
			v += 1
			var b := p.pesca_bottino()
			if b != "": await p.dai_bottino(e, p.nuovo_bott(b))
	return v > 0

func _tesoro_al_volo() -> void:
	var t := p.pesca_tesoro()
	if t == "": return
	var b := p.nuovo_bott(t, true)
	var e: Eroe = await p.scegli_eroe("scassinatore", "Chi tenta lo scasso?", p.eroi, {"testo": p.testo_bott(b), "b": b})
	await p.scassina_tesoro(e, b, e)
	if b.ok: await p.dai_bottino(e, b)
	else:
		p.sca_tes.append(t)
		p.dico("Il Tesoro resta chiuso ed è perso.")

func _scasso_libero(e: Eroe) -> void:
	var o := []
	for x in p.eroi:
		for b in x.bottini:
			if b.t and not b.ok: o.append({"testo": "Tesoro di " + x.nome, "sotto": p.testo_bott(b), "b": b, "di": x})
	if o.is_empty(): return
	var k: int = await p.scegli(e.i, "scasso_quale", "%s: quale Tesoro scassini?" % e.nome, o)
	if k >= 0: await p.scassina_tesoro(e, o[k].b, o[k].di)

# ------------------------------------------------------------------ minigiochi sul tappeto
func _macerie() -> bool:
	var mu := {}
	var ord := [5, 6, 4, 7, 1, 2, 0, 3]
	for q in 2 * p.np(): mu[ord[q]] = 3
	for giro in 2:
		for e in p.eroi:
			if mu.is_empty(): return true
			var o := []
			for q in 8: o.append({"testo": ("Macerie: %d PF" % mu[q]) if mu.has(q) else "Posizione vuota", "pos": q, "hp": mu.get(q, 0)})
			var k: int = await p.scegli(e.i, "esplosivo", "%s: dove lanci l'esplosivo?" % e.nome, o, {"griglia": mu.duplicate(), "batt": true})
			if k < 0: return false
			var n := 0
			var dd := []
			for z in 2:
				var v: int = p.tira(Dati.D_ATT)
				n += v
				dd.append({"t": "att", "v": v})
			await p.ev("tiro", {"eroe": e.i, "dadi": dd, "titolo": "Esplosivo"})
			var c: int = o[k].pos
			for q in [c] + Battaglia.vicini(c):
				if mu.has(q):
					mu[q] -= n if q == c else n / 2
					if mu[q] <= 0: mu.erase(q)
	p.dico("Il passaggio è libero!" if mu.is_empty() else "Restano macerie: non si passa.")
	return mu.is_empty()

func _bestiole() -> void:
	var pos := {}
	var post := [9, 10, 8, 11]
	var postd := [13, 14, 12, 15]
	for e in p.eroi: pos[e.i] = (post if e.d.forma == "m" else postd)[e.i]
	var be := {}
	for q in 16:
		if not q in pos.values(): be[q] = 1
	var presi := {}
	var turno := 0
	while be.size() > 0 and turno < 80 and not p.fermata:
		# le bestiole si ammassano
		var l: int = (await _d6("Le bestiole scappano"))[0]
		l = {5: 1, 6: 2}.get(l, l)
		var col: int = Battaglia.COL_CORSIA[l]
		var mie := []
		for q in be:
			if q % 4 == col: mie.append(q)
		if mie.is_empty():
			var mn := -1
			for q in be:
				if mn < 0 or be[q] < be[mn]: mn = q
			be.erase(mn)
		else:
			var nuovo := be.duplicate()
			for q in mie: nuovo.erase(q)
			for q in mie:
				var vv = Battaglia.vicini(q).filter(func(z): return be.has(z))
				if vv.is_empty(): continue
				vv.sort_custom(func(a, b): return be[a] > be[b] if be[a] != be[b] else a < b)
				nuovo[vv[0]] = nuovo.get(vv[0], 0) + be[q]
			be = nuovo
		if be.is_empty(): break
		var e: Eroe = p.eroi[turno % p.np()]
		turno += 1
		var des: int = e.base("des") + e.st.des
		var o := []
		for q in be:
			var pa := 0
			if e.d.forma == "m":
				pa = _passi(pos[e.i], q, be, pos)
				if pa < 0: continue
			var dadi := mini(e.att_tot(), des - pa)
			if dadi <= 0: continue
			o.append({"testo": "Bestiola da %d PF: %d dadi" % [be[q], dadi], "pos": q, "n": dadi, "hp": be[q]})
		if o.is_empty():
			continue
		var k: int = await p.scegli(e.i, "bestiola", "%s: quale bestiola cacci?" % e.nome, o, {"griglia": be.duplicate(), "eroi": pos.duplicate(), "batt": true, "mostra": true})
		if k < 0: return
		var tot := 0
		var dd := []
		for z in o[k].n:
			var v: int = p.tira(Dati.D_ATT)
			tot += v
			dd.append({"t": "att", "v": v})
		await p.ev("tiro", {"eroe": e.i, "dadi": dd, "titolo": "Caccia"})
		if tot >= be[o[k].pos]:
			presi[e.i] = presi.get(e.i, 0) + be[o[k].pos]
			p.dico("%s cattura una bestiola da %d PF!" % [e.nome, be[o[k].pos]], e.id)
		else: p.dico("La bestiola scappa!")
		be.erase(o[k].pos)
	for i in presi:
		p.persist["buff_%d" % i] = p.persist.get("buff_%d" % i, 0) + presi[i]
		p.dico("%s: %d PF bonus per la prossima battaglia." % [p.eroi[i].nome, presi[i]], p.eroi[i].id)

func _passi(da: int, a: int, be: Dictionary, pos: Dictionary) -> int:
	var v := {da: 0}
	var fr := [da]
	while fr.size() > 0:
		var q: int = fr.pop_front()
		if Battaglia.adiac(q, a): return v[q]
		for z in Battaglia.vicini(q):
			if not v.has(z) and not be.has(z) and not z in pos.values():
				v[z] = v[q] + 1
				fr.append(z)
	return -1

# ------------------------------------------------------------------ battaglia del Tiranno
func battaglia_tiranno() -> bool:
	var t := p.tiranno
	p.incontro = ""
	p.dico("È l'ora della verità: %s." % Dati.TIRANNI[t].titolo)
	if Dati.TIRANNI[t].get("set", "") == "u": return await IncontriU.tiranno(self)
	var f: Array = [] if p.np() == 1 or t == "duster" else _fila(p.crea_fila(punti()))
	var x := {"tiranno_batt": true}
	match t:
		"nom":
			f.append({"id": "nom"})
			x["gabbia"] = true
			x["max_g"] = 1
		"drellen":
			x["costo_mossa"] = 2
			var l := [{"id": "drellen", "corsia": 1, "pos": 5}]
			for c in [2, 3]:
				var fl := func(n): return n.tipo == "palude"
				var n := p.pesca_nemico(gr(1, 5), fl)
				if n == "": n = p.cerca_fuori(gr(1, 5), fl)
				if n != "":
					var nn := Dati.nemico(n)
					l.append({"id": n, "corsia": c, "pos": (4 if nn.forma == "m" else 0) + Battaglia.COL_CORSIA[c]})
			x["sul_tappeto"] = l
		"mulmesh":
			for b in p.persist.get("bestie", []): f.push_front({"id": b})
			f.append({"id": "mulmesh"})
		"goblin_king":
			x["sul_tappeto"] = [{"id": "goblin_king", "corsia": 1, "pos": 1, "trono": 3}]
			for e in p.eroi:
				var bo: Dictionary = e.ha_bott("bombaRe")
				if not bo.is_empty():
					x["bomba_trono"] = true
					p.butta(e, bo)
		"gendricks":
			var cb := func(n): return n.id.begins_with("kobold")
			var kb := p.pesca_nemico(1, cb)
			if kb != "": f.push_front({"id": kb})
			f.push_front({"id": "gendricks"})
		"marrow": x["sul_tappeto"] = [{"id": "marrow", "corsia": 3, "pos": 0}]
		"duster":
			for q in p.np():
				var n2 := p.pesca_nemico(gr(1, 5))
				if n2 != "": f.append({"id": n2})
			f.push_front({"id": "duster"})
	return await bat_fila(f, x)

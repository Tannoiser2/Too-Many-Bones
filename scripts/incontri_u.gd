class_name IncontriU
extends RefCounted
## Gli Incontri di Undertow: zattera, laboratori del Consiglio, Mohlnor. Stesse regole di scrittura di Incontri.D;
## "acqua": la battaglia si combatte sulla zattera (0 = prima scelta, 1 = seconda).

const D := {
"usp1": {"n": "Mangiare o ritirarsi", "s": "Fuori da Obendar, finalmente. Ma lo stomaco brontola più forte dei droni che ronzano sopra la testa, e le guardie urlano a due passi.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Avanti, non ci si ferma", false, "Ogni Gearloc guadagna 1 Destrezza.", {}],
	["Qualche minuto per studiare la zona", false, "Rivelate il primo nemico di ogni pila.", {"b": 1}]]},
"usp2": {"n": "Gli attrezzi della mercante", "s": "Luce, finalmente! Una mercante Mohlnor scappa dalle fogne seminando bottini, con le guardie alle calcagna. Un ottimo diversivo. O una futura amica.", "g": {"p": 1, "a": 1}, "c": [
	["Diamole una mano", false, "«La guida dei Mohlnor» entra nel mazzo Incontri.", {}],
	["Mah, chi ha fretta spreca", false, "Raccogliete quel che ha perso. «Una montagna per un Mohlnor» entra nel mazzo Incontri.", {"t": 1}]]},
"usp3": {"n": "Tocca a voi", "s": "Respirate. Mech, guardie, altri mech. Una guardia vi dà le spalle e ha lo zaino aperto. Un tetto lì vicino offre un'ottima vista.", "g": {"p": 1, "b": 1}, "c": [
	["Troviamo un punto d'osservazione", false, "Rivelate il primo nemico di ogni pila: potete metterlo in fondo e vedere il successivo.", {"a": 1}],
	["C'è una tasca da alleggerire", false, "Lo zaino della guardia è ricamato. E pieno.", {"b": 2}]]},
"usp4": {"n": "La capra sbagliata", "s": "Un geofago timido trotterella verso nord-est su un sentiero ben nascosto. Dalla parte opposta alla vostra. Però, con cinque stomaci, chissà che cosa ha mangiato.", "g": {"p": 1, "a": 2}, "c": [
	["Seguite quella capra!", false, "Saltate il Recupero di oggi. Nella prossima battaglia il Geofago timido è in cima alla Fila e avete Sorpresa.", {}],
	["Le capre sono sciocche. Concentriamoci", false, "Un'uscita pulita, e uno zaino dimenticato.", {"b": 1}]]},
"usp5": {"n": "Pesce e Gearloc puzzano dopo due giorni", "s": "Le fogne sono alle spalle, il fiume è davanti, e i vestiti gridano vendetta. C'è una zattera legata a un alberello. Lavarsi o salpare?", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0], "c": [
	["Alla zattera", true, "In acqua. Fila: Punti Nemico, compreso un Krelln ferito: entra con metà dei PF.", {}],
	["Una bella lavata", true, "Fila: Punti Nemico, compreso un Mech colto a guardia bassa: entra senza Corazza.", {}]]},
"usp6": {"n": "Resto o remo?", "s": "La zattera è pronta, dopo ore di sudore. Una freccia infuocata si pianta in un'asse: aspiranti pirati, appollaiati sugli alberi.", "g": {"p": 1, "a": 2}, "acqua": [0], "c": [
	["Se remo saranno guai", true, "In acqua, con un pezzo di zattera già rotto. Fila: Punti Nemico, più un Krelln. Tutti i nemici entrano con 2 PF.", {}],
	["Se resto saranno doppi", true, "Fila: Punti Nemico, più due Mech. Tutti i nemici entrano con 2 PF.", {"b": 1}]]},
"usp7": {"n": "Pirati ai pirati", "s": "Costruire una zattera richiede tempo. Rubarla ai «signori dei rottami» no: hanno già fatto tutto il lavoro. Alla luce del giorno, o quando cala il buio?", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [1], "c": [
	["Pirateria sfacciata, in pieno giorno", true, "Sorpresa. Fila: Punti Nemico. Ogni Gearloc pesca un Bottino prima della battaglia.", {}],
	["Pirateria col favore delle tenebre", true, "In acqua. Sorpresa. Fila: Punti Nemico. I Gearloc cominciano in acqua, attorno alla zattera.", {"a": 1}]]},
"usp8": {"n": "Coloni di Daelore", "s": "Barbari litigiosi, cataste di mattoni, legna, grano e tanta lana. Discutono su come costruire una catapulta. Con un po' di rumore se ne attira via qualcuno.", "g": {"p": 1, "a": 2}, "c": [
	["Il diversivo ha funzionato", true, "Sorpresa. Fila: Punti Nemico -1.", {}],
	["La strada più lunga porta alla vittoria. Tutti!", true, "Fila: Punti Nemico.", {"b": 1}]]},
"usp9": {"n": "La porta d'ebanite", "s": "Brilla sotto le onde come l'ingresso del paradiso. È profonda, e il fiato è poco.", "g": {"p": 1, "a": 2}, "c": [
	["Trattenete il fiato e riempitevi le tasche!", false, "Ognuno sceglie fino a 4 tra Bottini (2 dadi Difesa l'uno) e Tesori (3 l'uno). In 3 tiri nessun dado deve restare su Ossa, o non prende niente.", {}],
	["I miei polmoni sono delicati!", false, "Un'incisione antica, letta da lontano, insegna qualcosa.", {"a": 1}]]},
"usp10": {"n": "Laboratori: ricerca e sviluppo", "s": "Formaldeide, letti d'acciaio con cinghie di cuoio, barattoli di occhi e ingranaggi. Qualcosa di terribile è successo qui. La porta in fondo si spalanca.", "g": {}, "c": [
	["Ricacciateli indietro!", true, "Fila: Punti Nemico, compreso il Prototipo dell'Abominio. Se vincete scendete subito al livello successivo, coi PF che avete.", {"b": 2}],
	["Coda tra le gambe e via!", false, "Meglio tornare più preparati.", {}]]},
"usp11": {"n": "Laboratori: rischio biologico", "s": "CLANG. La torcia mostra uno scimmione. O era un goblin? CLANG. Adesso è un coboldo. Una cosa sola, o una stanza piena di cose?", "g": {}, "c": [
	["Che cosa c'è quaggiù?", true, "Fila: Punti Nemico, compresi due Mech. A fine round ogni nemico da 5 Punti cambia forma (PF e Iniziativa restano). Se vincete scendete subito all'ultimo livello.", {"b": 2}],
	["Queste... cose... restino quaggiù per sempre", false, "Richiudete la porta. Con cura.", {"p": 1}]]},
"usp12": {"n": "Laboratori: la fabbrica dell'orrore", "s": "Eccola: seghe, siringhe, ganci. Il Consiglio ha davvero usato la vostra gente come cavia? Una creatura enorme blocca l'uscita.", "g": {"p": 1, "a": 2}, "c": [
	["Distruggiamo il laboratorio", true, "Battaglia contro l'Abominio, senza Nobulous. Fila: Punti Nemico e due Mech (in solitario nessuno), Abominio in fondo. Vincete appena cade. Permanente: contro Nobulous il dado dell'Abominio non si usa.", {"t": 1}],
	["Nella macchina!", false, "Un Gearloc si fa fondere con la tecnologia del Consiglio: +2 Salute, +1 Attacco e +1 Difesa per sempre, ma -1 Destrezza e il suo ultimo dado abilità imparato è perso.", {}]]},
"usp13": {"n": "Una montagna per un Mohlnor", "s": "La vendetta di un Mohlnor è come la morte: arriva. In fondo a quella lancia non c'è spazio per trattare.", "g": {"p": 1, "a": 2, "T": 1}, "c": [
	["Una partita a Freccette per decidere", true, "Un Gearloc gioca a Freccette pericolose, poi un Gearloc affronta da solo un Gorilla furioso. Se la partita è vinta ha Sorpresa. Il Tesoro è già aperto.", {}]]},
"usp14": {"n": "La guida dei Mohlnor", "s": "Un mercante elegante vi offre due compagni scontrosi: una guida e una sentinella. L'occasione di una vita, giura.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Assumiamo la guida", false, "Permanente: in ogni Recupero potete cedere 1 Bottino o Tesoro per guardare i prossimi 2 Incontri e riordinarli.", {}],
	["Scegliamo la sentinella", false, "Permanente: tutte le pile dei nemici restano scoperte.", {}]]},
# ---------------------------------------------------------------- Generici
"u1": {"n": "Giro giro tondo", "s": "La zattera è scappata nella notte. Per fortuna ne arriva un'altra, con due cadaveri a bordo. A sinistra un mulinello, a destra sagome sospette sulla riva.", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [0, 1], "c": [
	["Sfidiamo il mulinello", true, "In acqua. Fila: Punti Nemico, più un Krelln (1-2 Gearloc) o due (3-4).", {"a": 1}],
	["Evitiamolo, e in guardia!", true, "In acqua. Fila: Punti Nemico. Ogni Gearloc tira i suoi dadi Difesa prima della battaglia.", {}]]},
"u2": {"n": "Spiaggiati", "s": "Nessun Gearloc pensa di guidare male una zattera. Eppure eccovi su un banco di sabbia, e qualcosa di metallico cigola tra i cespugli.", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0], "c": [
	["Liberate la zattera!", true, "In acqua. Fila: metà dei Punti Nemico, compresi due Mech, che arrivano dai lati. Due Ostacoli con PF pari ai Gearloc: a fine round, se ne resta uno, arriva un Mech (1-2) o due (3-4).", {}]]},
"u3": {"n": "Chi russa non piglia pesci", "s": "Qualcuno ha scambiato lo snorbin per oggot, e avete dormito tutti. La zattera è quasi a riva, dove aspetta una banda. Al largo, una testa gelatinosa.", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [1], "c": [
	["Troppo tardi! Terra!", true, "Fila: Punti Nemico. I dadi Difesa dei Gearloc non parano: ogni 1 vale 1 Ossa e ogni 2 ne vale due.", {"b": 1}],
	["Afferra un remo!", true, "In acqua. Fila: Punti Nemico, compresi due Krelln.", {}]]},
"u4": {"n": "Un passaggio gratis", "s": "Ha abboccato! Un krelln enorme traina la zattera verso una riva piena di nemici. Tagliare la lenza o godersi il giro?", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0, 1], "c": [
	["Infilzate il krelln!", true, "In acqua. Fila: Punti Nemico, compreso un Krelln per Gearloc. Se a inizio round 3 ce n'è ancora uno, il primo Gearloc nell'Iniziativa finisce in acqua.", {}],
	["Godiamoci il giro!", true, "In acqua. Fila: Punti Nemico +1 per Gearloc, più un Krelln in fondo che non si può prendere di mira prima della Fatica.", {"p": 1}]]},
"u5": {"n": "La capra allungata", "s": "Un geofago timido imbrigliato nelle liane, stirato in tutte le direzioni. «Poverino, liberiamolo.» «E i nemici che arrivano dal bosco?»", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [0], "c": [
	["Una capra in barca", true, "In acqua. Fila: Punti Nemico. Due liane (PF pari ai Gearloc) legano il Geofago: distruggetele nel round 1 e sarà salvo. Permanente: i Geofagi timidi non scapperanno più.", {}]]},
"u6": {"n": "La rapina delle bombe", "s": "Una cassa di frecce esplosive goblin, tutta vostra. Purché non si bagni. Pinne tutt'intorno e urla dalla riva.", "g": {"p": 1, "a": 2}, "acqua": [0], "c": [
	["Proteggete le frecce... o anche no!", true, "In acqua. Fila: Punti Nemico, compresi due Krelln. Le frecce stanno in una posizione dei Gearloc: chi ci comincia il turno ha al massimo 2 Destrezza. Se a fine round non c'è nessuno, sono perse. Altrimenti sono vostre: 2 Danni e 1 attorno, 2 usi.", {}]]},
"u7": {"n": "Dritti nel mezzo", "s": "Le «isole cave»: caverne d'acqua piene di ricchezze da cui i coraggiosi non tornano. Girarci attorno, vicino alla riva, non sembra più sicuro.", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0, 1], "c": [
	["Rema a destra!", true, "In acqua. Fila: Punti Nemico, compresi due Krelln.", {}],
	["Dritti in mezzo!", true, "In acqua. Fila: Punti Nemico, più un Krelln per Gearloc. Se vincete, «La porta d'ebanite» entra tra i prossimi 4 Incontri. In ogni caso le prossime 2 battaglie hanno +2 Punti Nemico (1-2) o +4 (3-4).", {"T": 1}]]},
"u8": {"n": "Ops", "s": "«Oh, accidenti!»", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0, 1], "c": [
	["Mi hanno colpito! (una freccia nell'elmo)", true, "In acqua. Fila: Punti Nemico. I nemici a distanza hanno Sorpresa.", {}],
	["Mi hanno colpito! (una cacca di drago)", true, "In acqua. Fila: Punti Nemico. I nemici in mischia hanno Sorpresa.", {}]]},
"u9": {"n": "Rapide bestiali", "s": "Rapide. Passarci in mezzo costa ferite, portare la zattera a spalla costa ore. E dalla riva un gruppo di scimmie affamate vi fissa.", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [0], "c": [
	["Pensa rapido!", true, "In acqua. Fila: Punti Nemico, compresi due Krelln. A fine round le rapide spingono tutti sul bordo destro (round dispari) o sinistro (round pari e Fatica).", {}],
	["Meglio le scimmie dei denti aguzzi", true, "Fila: Punti Nemico, con più Bestie possibile.", {}]]},
"u10": {"n": "Dove il fiume si stringe", "s": "Il crepuscolo inganna la vista, e i nemici aspettano su tutte e due le rive della strettoia. Piano, per farli saltare a bordo pochi alla volta? O di corsa?", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0, 1], "c": [
	["Due alla volta!", true, "In acqua. Sul tappeto ci sono al massimo 2 nemici. Fila: Punti Nemico, più quattro nemici da 1 Punto (1-2 Gearloc) o tre da 5 (3-4).", {"T": 1}],
	["Ai remi!", true, "In acqua. Fila: Punti Nemico. A ogni round ogni Gearloc tira un D6: con 5-6 un nemico da 1 Punto salta a bordo. Non si muove dal suo turno e gioca a fine round.", {}]]},
"u11": {"n": "Pesci e relitti", "s": "Il fiume è cristallino e il sole picchia. Una mattinata di pesca all'ombra, o un tuffo verso quel relitto sul fondo?", "g": {"p": 1, "a": 1}, "acqua": [0], "dopo": "L'Incontro riesce comunque vada.", "c": [
	["A pesca!", true, "In acqua, per tanti round quanti siete. Un Krelln alla volta: a fine round se ne va e ne arriva un altro. Ogni PF tolto ai Krelln diventa 1 PF bonus per la prossima battaglia.", {}],
	["Un tesoro! Trattenete il fiato!", false, "Ognuno pesca un Tesoro. Ogni scasso costa PF pari al numero del tentativo. I Tesori aperti restano, gli altri si perdono.", {}]]},
"u12": {"n": "Buongiorno, Mohlnor", "s": "Alba, serenità, l'aroma inconfondibile di Mohlnor. La loro nave blocca tutto il fiume. Non si passa senza un accordo.", "g": {"p": 1, "a": 2}, "dopo": "L'Incontro riesce comunque vada.", "c": [
	["Oh, che gioia: le Freccette", false, "Un Gearloc gioca a Freccette pericolose. Se perde, il Gruppo cede 1 Bottino.", {}],
	["Un regalino", false, "Cedete una Pipa di mecalabash o delle Scaglie di drago. «La guida dei Mohlnor» entra nel mazzo Incontri.", {}]]},
"u13": {"n": "Pieni come otri", "s": "«Sapete che cosa mangerei? Del pesce palla.» Il sarcasmo è denso come la sua pelle. Sopra di voi passano dei kakler belli grassi.", "g": {"p": 1, "a": 2}, "dopo": "L'Incontro riesce comunque vada.", "c": [
	["Dolorosamente gonfi", false, "4 PF bonus a ogni Gearloc per la prossima battaglia, che però comincia con Veleno 2.", {}],
	["Abbattiamo un kakler!", false, "Ogni Gearloc tira i suoi dadi Attacco contro un kakler da 2 PF. Chi lo prende dà 2 PF bonus al Gruppo; chi lo manca non avrà dadi Attacco nella prossima battaglia.", {}]]},
"u14": {"n": "Il piede bollente", "s": "Tre regole per il sud di Daelore: un machete, il repellente e scarpe che non prendano fuoco. A proposito della terza...", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Il pavimento è lava!", true, "Fila: Punti Nemico +1 per Gearloc. All'inizio di ogni round la lava fa 1 Danno Puro a tutti tranne i Mech. Dove cade un nemico resta un sasso sicuro.", {"a": 1}],
	["Indietro, scotta!", true, "Fila: Punti Nemico. Prima del round 1 i nemici in campo tirano tutti i loro dadi Attacco e i Gearloc tutti i dadi Difesa: la differenza è il Danno da dividervi.", {}]]},
"u15": {"n": "Sotto pressione", "s": "Cavi sepolti, terra smossa. TUNC: il terreno cede sotto un piede. Una piastra a pressione, e altre due con numeri incisi accanto.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Apriamo quella porta!", true, "Fila: Punti Nemico, compresi due Mech. Tre piastre ai lati del campo: premetele in ordine, stando accanto e spendendo 2 Destrezza. Alla terza avete vinto, e «Laboratori: ricerca e sviluppo» entra nel mazzo.", {}],
	["Lasciamo stare la porta. Abbiamo visite", true, "Fila: Punti Nemico, compresi due Mech.", {"B": 1}]]},
"u16": {"n": "Indiana Ossa", "s": "Serpenti sul pavimento del tempio. «Perché proprio i serpenti?» Su un piedistallo, una reliquia che brilla. La mappa era troppo facile da trovare.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Scegliete... male. Prendete il tesoro!", true, "Fila: Punti Nemico, più un nemico da 5 Punti per Gearloc in fondo. Un masso rotola a ogni fine round verso il Gearloc più vicino e travolge chiunque. I Tesori vinti sono già aperti.", {"t": 1}],
	["Scegliete... con saggezza. Lasciatelo lì", true, "Un'altra squadra di cacciatori di tesori vi aspetta fuori. Fila: Punti Nemico +1 per Gearloc.", {}]]},
"u17": {"n": "Uno di questi non è come gli altri", "s": "Un antico villaggio di Gearloc, qui, dove non dovrebbe esserci. In mezzo alla piazza, uno scimmione meccanico che sembra quasi vero.", "g": {"p": 1, "a": 1, "t": 1}, "c": [
	["Tocchiamo la Mechorilla...", true, "Fila: Punti Nemico, più la Mechorilla in cima. In questa battaglia attacca chiunque le stia vicino, anche i nemici.", {"a": 1}],
	["Neanche per tutte le banananane del mondo!", true, "Fila: Punti Nemico. Se a fine round 5 resta qualche nemico, la Mechorilla si sveglia e va in fondo alla Fila.", {}]]},
"u18": {"n": "Butta giù la casa", "s": "Sopra la vostra testa una piattaforma piena di goblin invasati che ballano attorno a un trono. Quattro pilastri la reggono. Forse.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Chi vive in case di vetro...", true, "Fila: Punti Nemico +1 per Gearloc. Quattro pilastri ai lati, PF pari ai Gearloc. Vincete abbattendo tutti i pilastri, oppure tutti i nemici.", {}]]},
"u19": {"n": "I re delle liane", "s": "Tra gli alberi di solito siete voi in vantaggio. Oggi no: le scimmie volteggiano, e la trappola è scattata proprio dove volevano loro.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Aggrappatevi alle liane!", true, "I nemici hanno Sorpresa. Fila: Punti Nemico. I Gearloc stanno solo sulle posizioni laterali e con 1 Destrezza volano da un lato all'altro: chi si è mosso può colpire chiunque.", {}],
	["In picchiata!", true, "Fila: Punti Nemico -2. Entra un solo Gearloc per volta, uno a fine round, in una posizione qualsiasi.", {}]]},
"u20": {"n": "Non è un trapezio", "s": "Il vostro capo, quello che sa tutto, penzola per le caviglie a tre metri da terra. Le altre trappole aspettano voi.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Liberiamo il capo", true, "Fila: Punti Nemico. Il capo del Gruppo entra solo alla fine del round 1.", {}],
	["Lasciamolo lì ancora un po'!", true, "Fila: Punti Nemico. Il capo ha Destrezza 2 nei primi 2 round.", {}]]},
"u21": {"n": "Che mech è successo?", "s": "Tutta la notte inseguiti dai mech. Finalmente una porta abbastanza robusta, con un pannello semplice. Dentro sarà meglio. Vero?", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Il pannello di oggi", true, "Fila: Punti Nemico, compresi due Mech. Un pannello a lato: chi gli sta accanto spende 1 Destrezza per uno scasso (Scatto 3, Forza 3). Aperto il pannello si entra con 1 Destrezza. Se entrano tutti l'Incontro riesce e «Laboratori: ricerca e sviluppo» va in cima al mazzo.", {}]]},
"u22": {"n": "Origini inquietanti", "s": "Mech a due a due, mech a quattro a quattro. Escono da una porta idraulica identica a quelle del Consiglio. Poi inciampate in un filo, e suona una sirena.", "g": {"p": 1, "a": 2, "b": 1}, "dopo": "Se vincete, «Laboratori: ricerca e sviluppo» può andare in cima al mazzo.", "c": [
	["Spegnete quella sirena!", true, "Fila: Punti Nemico, compresi due Mech. -1 Destrezza nel round 1.", {}],
	["Ignoriamo la sirena", true, "Fila: Punti Nemico, più un Mech per Gearloc.", {"p": 1}]]},
"u23": {"n": "Sento le voci", "s": "Voci familiari dalla foresta. In fondo c'è solo una botola, dei mech, e un forte odore d'olio. Le porte si chiudono alle vostre spalle.", "g": {}, "c": [
	["Massacro di mech", true, "Fila: Punti Nemico +6, compresi quattro Mech. I Gearloc cominciano al centro del campo. Se vincete, «Laboratori: ricerca e sviluppo» può andare in cima al mazzo.", {"p": 1, "a": 2, "b": 2}],
	["Ci arrendiamo ai robot", false, "Ogni Gearloc perde 2 PF e vi portano subito alla «Fabbrica dell'orrore».", {}]]},
"u24": {"n": "Amalgamech", "s": "Un gigante di mech saldati insieme alla meno peggio cammina verso di voi perdendo bulloni. Sembra sul punto di cadere a pezzi. Ma non cade.", "g": {"p": 1, "a": 1, "b": 2}, "dopo": "Se vincete, «Laboratori: ricerca e sviluppo» può andare in cima al mazzo.", "c": [
	["Abbassiamogli la cresta", true, "Fila: metà dei Punti Nemico. L'Amalgamech in corsia 1: un Mech per Gearloc, uno sull'altro. Sconfitto uno, compare il successivo.", {}]]},
"u25": {"n": "Non è come sembra!", "s": "Un mucchio di tronchi, una runa Mohlnor, e sotto un deposito di merce di contrabbando. Poi un rametto si spezza: guardie armate.", "g": {"p": 1, "a": 2}, "c": [
	["Fermi, possiamo spiegare!", true, "Fila: Punti Nemico, più un nemico da 5 Punti per Gearloc. Potete prendere i Bottini del deposito: 3 a testa. Se li prendete, «Una montagna per un Mohlnor» entra nel mazzo; altrimenti, se vincete, «La guida dei Mohlnor».", {}]]},
"u26": {"n": "Grigliata di krelln", "s": "Una carcassa di krelln sulla riva. L'avete infilzata, punzecchiata e annientata, prima di capire che era già morta. Ora: a chi la sfiletta per primo.", "g": {"p": 1, "a": 1}, "dopo": "L'Incontro riesce comunque vada.", "c": [
	["Coltelli pronti? Uno, due... via!", false, "Tutti tirano e ritirano i propri dadi Attacco e Difesa finché mostrano solo Ossa. Chi finisce prima ha 5 PF bonus per la prossima battaglia, gli altri 2.", {}]]},
"u27": {"n": "Nuova gestione", "s": "Uno sciame di mech giace a terra, spento da un segnale misterioso. Neanche il genio di Nobulous è infinito. Con qualche ora di lavoro uno potrebbe servire a voi.", "g": {"p": 1, "a": 1}, "dopo": "L'Incontro riesce comunque vada.", "c": [
	["Officina fai da te", false, "Date 1, 2 e 3 a PF, Attacco e Difesa del bot, poi tirate un D6 quante volte volete. 4-6: +1 a una caratteristica. 2-3: -1. 1: il bot si rompe. Combatterà con voi nella prossima battaglia.", {}]]},
"u28": {"n": "Ricordatevi di sorridere", "s": "Dei mercanti sono scappati appena li avete salutati. Sarà stato il sorriso. O le armi. Le provviste però servono.", "g": {"p": 1, "a": 1}, "c": [
	["Inseguiamoli con fare amichevole", false, "Potete scambiare 1 Bottino o Tesoro con un nuovo Bottino.", {}],
	["Hanno lasciato una rete da caccia...", false, "Il mercante in trappola diventa un Bottino pesante: quando cercate bottini migliori ne rivelate 2 in più.", {}]]},
"u29": {"n": "Un tifone tiranno", "s": "La pioggia non smette e la zattera affonda. C'è una sola cosa da fare: buttare a mare tutto ciò che pesa.", "g": {"p": 2, "a": 2}, "c": [
	["Alleggerite o affondate!", false, "La zattera regge un peso pari ai Punti Nemico di oggi. Bottini e Tesori, PF e dadi abilità pesano 1 l'uno: scartate, perdete PF o esaurite dadi (per il prossimo Incontro) finché basta. Oggi niente Recupero.", {}]]},
# ---------------------------------------------------------------- Solitario
"v1": {"n": "Balla come se nessuno remasse", "s": "Il primo remo l'ha mangiato un krelln. Il secondo è volato via durante una piroetta impeccabile. E ora si avvicinano le rapide.", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [1], "c": [
	["Un pezzo di zattera farà da remo", false, "Permanente: la prossima battaglia in acqua comincia con 2 pezzi di zattera rotti.", {}],
	["Ecco chi mi ha preso il remo!", true, "In acqua. Fila: Punti Nemico, compresi due Krelln.", {"B": 1}]]},
"v2": {"n": "Un molo troppo umido", "s": "Un po' di legno, qualche corda, un po' di catrame. Tutti gli insegnanti dell'Accademia avrebbero bocciato questa zattera. E infatti eccola a pezzi.", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [1], "c": [
	["Qui, sul molo!", true, "Fila: Punti Nemico, compreso un Mech.", {}],
	["Massacro sull'acqua!", true, "In acqua. Fila: Punti Nemico, compreso un Krelln. Quattro pezzi di zattera sono già rotti, ma con 1 Destrezza ne ripari uno accanto a te.", {"a": 1}]]},
"v3": {"n": "Mezza zattera", "s": "Mezza zattera galleggia ancora, ma è lenta, e la riva è vicinissima. Per andare più veloce ci sarebbero le tue gambe. In acqua. Coi krelln.", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [0, 1], "c": [
	["Mi bagno i piedi", true, "In acqua. Fila: Punti Nemico, compresi due Krelln. Solo corsie 1 e 3, al massimo 2 nemici, Krelln solo sul lato sinistro. Cominci in acqua.", {}],
	["Pronto all'azione", true, "In acqua. Fila: Punti Nemico, più tre nemici da 1 Punto. Solo corsie 1 e 3, al massimo 2 nemici.", {"a": 1}]]},
"v4": {"n": "Lezioni di nuoto per coboldi", "s": "I coboldi del sud adorano le armature pesanti. Quello sulla zattera laggiù ha il sole negli occhi, e una corazza che lo porterebbe dritto sul fondo.", "g": {"p": 1, "a": 1, "b": 1}, "acqua": [0], "c": [
	["Al bagno!", true, "In acqua contro un Coboldo di ferro, al centro della zattera. Cominci in acqua, Intoccabile fino a fine round 3 o finché non lo attacchi. Piano di riserva 4: butta in acqua un'unità adiacente al bordo. Vinci sconfiggendolo o buttandolo in acqua.", {"a": 1}],
	["Troppo rischioso", true, "Fila: Punti Nemico, compreso un Mech.", {}]]},
"v5": {"n": "Stagione di pesca", "s": "È la stagione delle uova dei krelln, e nessun almanacco l'aveva segnalata. Sono ancora piccoli. Ogni lancia ben tirata oggi è un problema in meno domani.", "g": {"p": 1, "a": 1}, "c": [
	["Infilziamo un po' di krelln", false, "Cinque Krelln coperti, 10 dadi Attacco e 4 dadi Difesa. Per ogni Krelln decidi quanti dadi usare, poi lo scopri e tiri: se il totale raggiunge i suoi PF è preso. 2 PF bonus per la prossima battaglia per ciascuno.", {}]]},
"v6": {"n": "Una mano nella nebbia", "s": "La nebbia sul Sibron all'alba dà un senso di pace. Finché non ti accorgi che non vedi a una spanna, e che qualcuno ti ha appena sfiorato.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Guerra nella nebbia", true, "Fila: Punti Nemico +2. I nemici compaiono coperti nelle posizioni a distanza e stanno fermi. Quando arrivi accanto a uno lo scopri: va in fondo all'Iniziativa e combatte normalmente.", {"a": 1}],
	["Aspetto che si alzi", true, "Fila: Punti Nemico -2.", {}]]},
"v7": {"n": "Dormi sepolto", "s": "Da piccolo ti saresti vergognato di colpire un nemico nel sonno. Poi hai conosciuto i predoni. Russano. E il bottino è lì accanto.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Veloce e in punta di piedi", true, "Fila: Punti Nemico +3, più un Mech. Tutti tranne i Mech dormono: i Danni dei tuoi dadi Attacco sono doppi. Chi perde PF si sveglia. Se tiri 2 o più Ossa in un turno, o se qualcuno è sveglio a fine round, si svegliano tutti.", {}],
	["Diamo loro una possibilità", true, "Sorpresa. Fila: Punti Nemico, più un Mech.", {}]]},
"v8": {"n": "Appeso con gli amici", "s": "A testa in giù, accanto a due Mohlnor sboccati, per il gioco preferito di due coboldi: «Chi perde è il pranzo». Il sangue ti va alla testa.", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Un combattimento a testa in giù", true, "Fila: Punti Nemico, al massimo due nemici, già accanto a te. Non puoi muoverti finché non hai speso 3 Destrezza per liberarti: si scalano da sole a inizio turno.", {"a": 1}],
	["Offriamo qualcosa ai Mohlnor", false, "Scassina le corde (Scatto 4, Forza 2, Leva 3) in 3 tentativi, o tocca all'altra scelta. Se hai Scaglie di drago o una Pipa puoi regalarle: entra nel mazzo «La guida dei Mohlnor», altrimenti «Una montagna per un Mohlnor».", {}]]},
"v9": {"n": "Tanto mech per nulla", "s": "La bestiola nel mirino sembrava gustosa. CLANG: era di metallo, e ha svegliato un intero posto di blocco. Per fortuna qualcuno ha lasciato lì un arsenale.", "g": {"p": 1, "a": 2, "b": 1}, "dopo": "Se vinci, «Laboratori: ricerca e sviluppo» può andare in cima al mazzo.", "c": [
	["La tempesta a impulsi", true, "Sorpresa. Fila: Punti Nemico, più quattro Mech. Con 1 Destrezza puoi «lanciare» un dado abilità pronto contro un Mech: è sconfitto subito e fa 2 Danni a chi gli sta attorno.", {}],
	["La commedia delle barriere", true, "Fila: quattro Mech. Una barriera assorbe 1 Danno da ogni attacco dei nemici, per tutta la battaglia.", {}]]},
"v10": {"n": "Il dardo di tutto ciò che è bello", "s": "Arti staccati, giroscopi scoperti, fumo. Ma il mech guizzante è tuo, e scoppietta di vita. Che cosa ne facciamo?", "g": {"p": 1, "a": 2}, "c": [
	["Quel mech è mio!", true, "Sorpresa. Fila: Punti Nemico +5. Un Mech guizzante combatte con te. Scegli un potenziamento: +1 Attacco oppure 3 PF in più.", {}]]},
"v11": {"n": "Scommetti la fattoria", "s": "Il contadino è finito nel fiume e i goblin portano via la sua capra. Salvare lui o lei? Tutti e due è un po' troppo anche per te.", "g": {"p": 1, "a": 1}, "acqua": [1], "c": [
	["Salviamo la capra!", true, "Sorpresa. Fila: Punti Nemico, tutti Goblin finché ce ne sono. Il Geofago timido gioca con te a fine round e deve sopravvivere.", {"b": 2}],
	["Salviamo il contadino!", true, "In acqua. Fila: Punti Nemico, compresi due Krelln.", {"a": 1}]]},
"v12": {"n": "La miglior difesa è l'attacco", "s": "Una caverna di Gearloc spaventati che costruiscono macchine per Nobulous. E i mech che sfondano la parete. Sul banco c'è un braccio meccanico...", "g": {"p": 1, "a": 2}, "c": [
	["Sembra una specie di arma", true, "Fila: Punti Nemico, compresi due Mech. Attacco e Difesa sono collegati: per questa battaglia ognuno dei due vale la loro somma, ma i dadi tirati non possono superarla.", {}],
	["Sembra una specie di telecomando", true, "Fila: Punti Nemico, più il Prototipo dell'Abominio in fondo. A fine round lo comandi tu.", {"b": 1}]]},
# ---------------------------------------------------------------- Tiranni
"barn1": {"n": "Tentacolare", "s": "Il tentacolo ha dato una spintarella, e la zattera è già in secca. In mezzo a una rissa tra cacciatori di tesori, che adesso guardano tutti voi.", "g": {"p": 1, "a": 2}, "acqua": [1], "c": [
	["Una giornata in spiaggia", true, "Fila: Punti Nemico, più due nemici da 1 Punto per Gearloc in cima. Chi sconfigge un nemico pesca un Bottino da usare in questa battaglia.", {"b": 1}],
	["Pugni sulle ventose!", true, "In acqua. Fila: due Tentacoli per Gearloc, dal numero 1 in su. Se vincete, permanente: contro Barnacle i Tentacoli 3 e 4 hanno 2 PF in meno.", {}]]},
"barn2": {"n": "Non stuzzicate il polpo", "s": "«Ne ho preso uno!» Un pesce con le ventose, che continua a uscire dall'acqua. E continua. E adesso si è arrotolato attorno a una gola.", "g": {"p": 1, "a": 2, "b": 1}, "acqua": [0], "c": [
	["Eliminiamo queste ventose", true, "In acqua. Fila: Punti Nemico, più un Tentacolo per Gearloc in cima, dal numero 1. Un Gearloc comincia in acqua.", {}]]},
"regina1": {"n": "Nuove opportunità di lavoro", "s": "Una guardia della Regina è caduta, e si cerca un sostituto. La prova: distruggere un'effigie del defunto marito. Con questi travestimenti ridicoli, magari...", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Guardia della Regina, Re alla brace", true, "Fila: Punti Nemico (in solitario nessuno), più la Guardia della Regina. Un'effigie da 9 PF: la attaccano anche i nemici. Il Gearloc che la distrugge ottiene la Divisa della Guardia, utile contro la Regina.", {}]]},
"volk1": {"n": "Attraverso il fuoco e le fiamme", "s": "Vol'Kesh brucia tutto ciò che si muove, dall'alto del suo picco. Lo scheletro di un cavaliere indossava un'armatura intatta. Un po' grande, ma...", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Forgiati nelle fiamme", true, "Fila: Punti Nemico +1 per Gearloc. In questa battaglia gli attacchi dei nemici colpiscono anche chi sta accanto al bersaglio. Un Gearloc indossa l'armatura ed è immune: se resta in piedi la tiene, contro l'Anello di fuoco di Vol'Kesh.", {}]]},
"volk2": {"n": "La forza del drago", "s": "La coda di Vol'Kesh ha spedito un cavaliere tra le rocce. Resta solo l'elmo. Non siete gli unici ad averlo notato.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Occupiamoci della concorrenza", true, "Fila: Punti Nemico, più un Mech per Gearloc. A inizio round un D6 indica una corsia (5 = 1, 6 = 2): a fine round il fuoco fa 3 Danni a tutti quelli che ci stanno.", {}],
	["All'elmo!", true, "Fila: Punti Nemico, più un Mech per Gearloc. A inizio round le 2 unità più forti perdono 2 PF. Un Gearloc porta l'elmo ed è immune: se resta in piedi lo tiene, contro Dare fuoco di Vol'Kesh.", {}]]},
"koll1": {"n": "Legati alla mente", "s": "Un dardo, un cavo, e in fondo al cavo lo scimmione più grande che abbiate mai visto. Improvvisa voglia di banananane. KOLLOSSUM RE. KOLLOSSUM MEGLIO.", "g": {"p": 1, "a": 2, "b": 1}, "c": [
	["Fuori dalla mia testa!", true, "Fila: Punti Nemico. A ogni round un ordine per i Gearloc, o 2 Danni Puri a chi non obbedisce. 1: finisci in un'altra posizione. 2: attacca. 3: usa un Piano di riserva. 4: non attaccare. 5: al massimo 3 dadi. Fatica: non tirare dadi.", {}]]},
"nob1": {"n": "La scienza dell'immortalità", "s": "«Non temete, non voglio uccidervi nel senso tradizionale. Vorrei riutilizzare i vostri recipienti. Le generazioni future vi ringrazieranno.»", "g": {"p": 1, "a": 1}, "c": [
	["Restiamo a combattere", true, "Fila: Punti Nemico, più un Mech per Gearloc. A fine round chi ha 1 solo PF viene catturato: è sconfitto, e Nobulous avrà 1 PF in più nella battaglia finale.", {"t": 1, "a": 1}],
	["Tentiamo la fuga", false, "Un arnese vi colpisce tra le scapole: ogni Gearloc perde 1 PF e Nobulous ne guadagna altrettanti per la battaglia finale.", {}]]},
"nob2": {"n": "Il monologo di Nobulous", "s": "«Che peccato. Ho sempre cercato di aiutare la nostra gente, e in cambio solo intralci. Vivo da centinaia d'anni e mi trattate come un bambino...»", "g": {"p": 1, "a": 1, "b": 1}, "c": [
	["Perché i cattivi fanno sempre il monologo?", true, "Finché parla, mirate con calma. Fila: Punti Nemico, più un nemico da 5 Punti e un Mech per Gearloc. In questa battaglia i vostri dadi mostrano sempre la faccia migliore.", {"a": 1}],
	["Monologhiamo noi, e cerchiamo l'uscita", false, "Un solo Gearloc fa il monologo, e solo lui riceve Addestramento e Bottino.", {}]]},
}

static func terreno(k: String, j: int) -> String: return "acqua" if j in D[k].get("acqua", []) else "terra"

# ------------------------------------------------------------------ battaglie
## Fila con i Punti Nemico: "incl_k"/"incl_m" Krelln e Mech compresi nei punti, "piu_k"/"piu_m" in aggiunta.
static func fila(i: Incontri, o := {}) -> Array:
	var p := i.p
	var pt: int = int(ceil(i.punti() / 2.0)) if o.get("meta", false) else i.punti()
	pt += o.get("piu", 0)
	if p.persist.get("rapide_poi", 0) > 0:
		p.persist.rapide_poi -= 1
		pt += i.gr(2, 4)
	pt = await i._razzi(maxi(1, pt))
	var kr := []
	var me := []
	for q in o.get("incl_k", 0):
		if pt >= 3:
			pt -= 3
			kr.append("")
	for q in o.get("incl_m", 0):
		if pt >= 3:
			pt -= 3
			me.append("")
	if o.get("proto", false) and pt >= 3: pt -= 3
	for q in o.get("piu_k", 0): kr.append("")
	for q in o.get("piu_m", 0): me.append("")
	var f: Array = p.crea_fila(pt, o)
	for q in p.persist.get("in_rete", []): f.append(q)
	p.persist.erase("in_rete")
	var r := []
	for q in kr:
		var n := p.pesca3("krelln")
		if n != "": r.append({"id": n})
	r += i._fila(f)
	if o.get("proto", false):
		p.pile.mech = p.pile.mech.filter(func(z): return z.id != "abom_prototype")
		r.append({"id": "abom_prototype"})
	for q in me:
		var n2 := p.pesca3("mech")
		if n2 != "": r.append({"id": n2})
	return r

static func bat(i: Incontri, k: String, j: int, x := {}, o := {}) -> bool:
	var p := i.p
	if not x.has("terreno"): x["terreno"] = terreno(k, j)
	if x.terreno == "acqua" and p.persist.get("zattera_rotta", 0) > 0:
		p.persist.erase("zattera_rotta")
		x["relitti"] = x.get("relitti", []) + [5, 10]
	if p.persist.get("capra", false):
		p.persist.erase("capra")
		x["sorpresa"] = "gruppo"
		o["capra"] = true
	var f: Array = await fila(i, o)
	if o.has("capra"): f.push_front({"id": "timid_geophage"})
	if not x.has("sorpresa"):
		for e in p.eroi:
			var m: Dictionary = e.ha_bott("mappazona")
			if not m.is_empty() and await p.si(e.i, "occhiali", "%s: usi la Mappa della zona per avere Sorpresa?" % e.nome):
				p.usa_bottino(e, m)
				x["sorpresa"] = "gruppo"
				break
	return await i.bat_fila(f, x, o)

static func _in_cima(i: Incontri, k: String) -> void:
	var p := i.p
	if k in p.completati: return
	if await p.si(-1, "lab", "Mettete «%s» in cima al mazzo Incontri?" % Incontri.titolo(k), {"testo": "I laboratori sono difficili: fino a tre battaglie nello stesso giorno, ma con ottime ricompense."}):
		p.mazzo.erase(k)
		p.mazzo.push_front(k)

static func _buff(i: Incontri, e: Eroe, n: int) -> void:
	i.p.persist["buff_%d" % e.i] = i.p.persist.get("buff_%d" % e.i, 0) + n
	i.p.dico("%s: %d PF bonus per la prossima battaglia." % [e.nome, n], e.id)

static func _regali(p: Partita) -> Array:
	var o := []
	for e in p.eroi:
		for b in e.bottini:
			if not b.t and b.id in ["pipa", "scaglie"]: o.append({"testo": "%s (%s)" % [p.nome_bott(b), e.nome], "b": b, "di": e})
	return o

static func _rivela(p: Partita, q, cicla: bool) -> void:
	var pl: Array = p.pile[q]
	if pl.is_empty(): return
	for giro in 2:
		pl[0].su = true
		var n := Dati.nemico(pl[0].id)
		p.dico("In cima: %s." % n.nome)
		if not cicla or giro == 1: return
		var r: int = await p.scegli(p.capo(), "esplora_scelta", "%s: lo lasciate dov'è?" % n.nome, [{"testo": "Lascialo in cima", "nem": n.id}, {"testo": "Mettilo in fondo e scopri il prossimo", "nem": n.id}], {"nem": n.id})
		if r != 1: return
		var c: Dictionary = pl.pop_front()
		c.su = false
		pl.append(c)

static func possibile(i: Incontri, k: String, j: int) -> bool:
	if k == "u12" and j == 1: return _regali(i.p).size() > 0
	return true

static func gioca(i: Incontri, k: String, j: int) -> String:
	var p := i.p
	var np := p.np()
	match k + "/" + str(j):
		"usp1/0":
			for e in p.eroi:
				if e.st.des < 6: e.st.des += 1
			return "ok"
		"usp1/1":
			for q in p.pile: await _rivela(p, q, false)
			return "ok"
		"usp2/0":
			p.aggiungi_speciale("usp14")
			return "ok"
		"usp2/1":
			p.aggiungi_speciale("usp13")
			return "ok"
		"usp3/0":
			for q in p.pile: await _rivela(p, q, true)
			return "ok"
		"usp3/1", "usp4/1", "usp9/1", "usp10/1", "usp11/1": return "ok" if k != "usp10" else "fatto"
		"usp4/0":
			i.salta_recupero = true
			p.persist["capra"] = true
			return "ok"
		"usp5/0": return i.ris(await bat(i, k, j, {"mezzi_krelln": true}, {"incl_k": 1}))
		"usp5/1": return i.ris(await bat(i, k, j, {"no_corazza": true}, {"incl_m": 1}))
		"usp6/0": return i.ris(await bat(i, k, j, {"due_pf": true, "relitti": [10]}, {"piu_k": 1}))
		"usp6/1": return i.ris(await bat(i, k, j, {"due_pf": true}, {"piu_m": 2}))
		"usp7/0":
			await p.bottino_a_testa(1)
			return i.ris(await bat(i, k, j, {"sorpresa": "gruppo"}))
		"usp7/1": return i.ris(await bat(i, k, j, {"sorpresa": "gruppo", "posti_g": [16, 17, 18, 19, 20, 21]}))
		"usp8/0": return i.ris(await bat(i, k, j, {"sorpresa": "gruppo"}, {"piu": -1}))
		"usp8/1": return i.ris(await bat(i, k, j))
		"usp9/0":
			for e in p.eroi: await _apnea(p, e)
			return "ok"
		"usp10/0":
			if not await bat(i, k, j, {}, {"proto": true}): return "no"
			return await _scendi(i, k, j, "usp11")
		"usp11/0":
			if not await bat(i, k, j, {"cambia5": true}, {"incl_m": 2}): return "no"
			return await _scendi(i, k, j, "usp12")
		"usp12/0":
			var f12: Array = [] if np == 1 else await fila(i, {"piu_m": 2})
			f12.append({"id": "abominio"})
			var v12: bool = await i.bat_fila(f12, {"terreno": "terra", "nob": true, "laboratorio": true, "tiranno_batt": true})
			if v12:
				p.persist["dado_abom_rotto"] = true
				p.dico("Il cuore dell'Abominio è distrutto: contro Nobulous sarà più debole.")
			return i.ris(v12)
		"usp12/1":
			var ez: Eroe = await p.scegli_eroe("campione", "Chi entra nella macchina?", p.eroi)
			ez.st.hp = mini(6, ez.st.hp + 2)
			ez.st.att = mini(6, ez.st.att + 1)
			ez.st.dif = mini(6, ez.st.dif + 1)
			ez.st.des = maxi(0, ez.st.des - 1)
			p.cura(ez, 2)
			for n in range(16, 0, -1):
				if ez.d.ab[n][3] == "" and ez.ab[n].dove == "pronto":
					ez.ab[n].dove = "fuori"
					p.dico("%s perde %s, ma ora ha muscoli d'acciaio." % [ez.nome, ez.d.ab[n][0]], ez.id)
					break
			return "ok"
		"usp13/0":
			var ef: Eroe = await p.scegli_eroe("campione", "Chi gioca a Freccette per il Gruppo?", p.eroi)
			var vf: bool = await p.freccette(ef)
			var eg: Eroe = await p.scegli_eroe("campione", "Chi affronta da solo il Gorilla furioso?", p.eroi)
			var xg := {"terreno": "terra", "solo_eroe": eg.i}
			if vf: xg["sorpresa"] = "gruppo"
			for q in p.pile[20]:
				if q.id == "furious_gorilla":
					p.pile[20].erase(q)
					break
			var vg: bool = await i.bat_fila([{"id": "furious_gorilla", "extra": 0}], xg)
			i.tesori_aperti = true
			return i.ris(vg)
		"usp14/0":
			p.persist["guida"] = true
			return "ok"
		"usp14/1":
			p.persist["sentinella"] = true
			for q in p.pile:
				for z in p.pile[q]: z.su = true
			return "ok"
		"u1/0": return i.ris(await bat(i, k, j, {}, {"piu_k": i.gr(1, 2)}))
		"u1/1": return i.ris(await bat(i, k, j, {"difesa_prima": true}))
		"u2/0": return i.ris(await bat(i, k, j, {"mech_acqua": true, "arenati": true, "ostacoli": [{"nome": "Banco di sabbia", "hp": np, "pos": 16}, {"nome": "Banco di sabbia", "hp": np, "pos": 21}]}, {"meta": true, "incl_m": 2}))
		"u3/0": return i.ris(await bat(i, k, j, {"dif_ossa": true}))
		"u3/1", "u7/0", "v1/1", "v11/1": return i.ris(await bat(i, k, j, {}, {"incl_k": 2}))
		"u4/0": return i.ris(await bat(i, k, j, {"ripesca": true}, {"incl_k": np}))
		"u4/1":
			var f4: Array = await fila(i, {"piu": np})
			var k4 := p.pesca3("krelln")
			if k4 != "": f4.append({"id": k4})
			return i.ris(await i.bat_fila(f4, {"terreno": "acqua", "krelln_giu": true}))
		"u5/0": return i.ris(await bat(i, k, j, {"goat": true, "ostacoli": [{"nome": "Geofago timido", "chip": "timid_geophage", "hp": 0, "pos": 18}, {"nome": "Liane", "hp": np, "pos": 4}, {"nome": "Liane", "hp": np, "pos": 8}]}))
		"u6/0":
			var o6 := []
			for q in range(4, 12): o6.append({"testo": "Posizione", "pos": q})
			var x6 := {"frecce_pos": 5 + (p.d6() - 1) % 2 + 4 * (p.d6() % 2)}
			p.dico("Le frecce stanno in mezzo alla zattera: qualcuno ci si metta sopra.")
			var v6: bool = await bat(i, k, j, x6, {"incl_k": 2})
			if v6 and x6.has("frecce_pos"):
				var e6: Eroe = await p.scegli_eroe("assegna", "Chi prende le Frecce esplosive?", p.eroi)
				await p.dai_bottino(e6, p.nuovo_bott("freccebomba"))
			return i.ris(v6)
		"u7/1":
			var v7: bool = await bat(i, k, j, {}, {"piu_k": np})
			if v7 and not "usp9" in p.mazzo and not "usp9" in p.completati: p.mazzo.insert(p.rng.randi_range(0, mini(3, p.mazzo.size())), "usp9")
			p.persist["rapide_poi"] = 2
			return i.ris(v7)
		"u8/0", "u8/1": return i.ris(await bat(i, k, j, {"prima_forma": "d" if j == 0 else "m"}))
		"u9/0": return i.ris(await bat(i, k, j, {"scivola": true}, {"incl_k": 2}))
		"u9/1": return i.ris(await bat(i, k, j, {}, {"tipo": "bestia"}))
		"u10/0": return i.ris(await bat(i, k, j, {"max_n": 2}, {"fondo": i.ripeti_n(1, 4) if not p.grande() else i.ripeti_n(5, 3)}))
		"u10/1": return i.ris(await bat(i, k, j, {"remi": true}))
		"u11/0":
			var k11 := p.pesca3("krelln")
			var x11 := {"terreno": "acqua", "pesca_round": np}
			await i.bat_fila([{"id": k11}], x11)
			if x11.get("pf_pesca", 0) > 0:
				for q in x11.pf_pesca:
					var e11: Eroe = p.eroi[q % np]
					p.persist["buff_%d" % e11.i] = p.persist.get("buff_%d" % e11.i, 0) + 1
				p.dico("Pescati %d PF bonus per la prossima battaglia, divisi tra voi." % x11.pf_pesca)
			return "ok"
		"u11/1":
			for e in p.eroi:
				var t11 := p.pesca_tesoro()
				if t11 == "": continue
				var b11 := p.nuovo_bott(t11, true)
				for tent in range(1, 6):
					if b11.ok or e.hp <= tent: break
					if tent > 1 and not await p.si(e.i, "apnea", "%s: un altro tentativo? Costa %d PF (ne hai %d)." % [e.nome, tent, e.hp], {"testo": p.testo_bott(b11), "costo": tent}): break
					p.perdi_hp(e, tent)
					await p.scassina_tesoro(e, b11, e)
				if b11.ok: await p.dai_bottino(e, b11)
				else: p.sca_tes.append(t11)
			return "ok"
		"u12/0":
			var e12: Eroe = await p.scegli_eroe("campione", "Chi gioca a Freccette per il Gruppo?", p.eroi)
			if not await p.freccette(e12): await i._cedi_bottini(1, "Quale Bottino cedete ai Mohlnor?")
			return "ok"
		"u12/1":
			var o12 := _regali(p)
			var s12: int = await p.scegli(p.capo(), "cedi", "Che cosa regalate ai Mohlnor?", o12)
			p.butta(o12[maxi(0, s12)].di, o12[maxi(0, s12)].b)
			p.aggiungi_speciale("usp14")
			return "ok"
		"u13/0":
			for e in p.eroi: _buff(i, e, 4)
			p.persist["veleno_poi"] = true
			return "ok"
		"u13/1":
			var pr13 := 0
			for e in p.eroi:
				var n13 := 0
				var t13 := []
				for q in e.att_tot():
					var v13: int = p.tira(Dati.D_ATT)
					n13 += v13
					t13.append({"t": "att", "v": v13})
				await p.ev("tiro", {"eroe": e.i, "dadi": t13, "titolo": "%s contro un kakler" % e.nome})
				if n13 >= 2: pr13 += 1
				else: p.persist["kakler"] = p.persist.get("kakler", []) + [e.i]
			for q in pr13: _buff(i, await p.scegli_eroe("a_chi", "Un kakler arrosto! A chi vanno 2 PF bonus?", p.eroi, {"k": "buff", "v": 2}), 2)
			return "ok"
		"u14/0": return i.ris(await bat(i, k, j, {"lava": true}, {"piu": np}))
		"u14/1": return i.ris(await bat(i, k, j, {"lava_colpo": true}))
		"u15/0":
			var ps := []
			var os := []
			for v in await i._d6("Dove sono le piastre?", 3):
				var q15 = 15 + v
				while q15 in ps: q15 = 16 + (q15 - 15) % 6
				ps.append(q15)
				os.append({"nome": "Piastra %d" % ps.size(), "hp": 0, "pos": q15, "chip": "roccia%d" % ps.size()})
			var x15 := {"piastre": ps, "ostacoli": os}
			var v15: bool = await bat(i, k, j, x15, {"incl_m": 2})
			if v15 and ps.is_empty(): p.aggiungi_speciale("usp10")
			return i.ris(v15)
		"u15/1", "u21/0":
			if k == "u15": return i.ris(await bat(i, k, j, {}, {"incl_m": 2}))
			var x21 := {"pannello": 17, "ostacoli": [{"nome": "Pannello", "hp": 0, "pos": 17, "chip": "roccia2"}]}
			var v21: bool = await bat(i, k, j, x21, {"incl_m": 2})
			if v21: await _in_cima(i, "usp10")
			return i.ris(v21)
		"u16/0":
			var x16 := {"masso_pos": 1}
			i.tesori_aperti = true
			return i.ris(await bat(i, k, j, x16, {"fondo": i.ripeti_n(5, np)}))
		"u16/1", "u18/1": return i.ris(await bat(i, k, j, {}, {"piu": np}))
		"u17/0":
			_prendi(p, 20, "mechorilla")
			return i.ris(await bat(i, k, j, {"rabbia_mech": true}, {"cima_id": ["mechorilla"]}))
		"u17/1":
			_prendi(p, 20, "mechorilla")
			return i.ris(await bat(i, k, j, {"sveglia_mech": true}))
		"u18/0":
			var o18 := []
			for q in [16, 17, 20, 21]: o18.append({"nome": "Pilastro", "hp": np, "pos": q, "chip": "roccia3"})
			return i.ris(await bat(i, k, j, {"ostacoli": o18, "vince_se": func(b): return b.round_n >= 1 and b.ini.size() > 0 and not b.unita.any(func(w): return w.lato == "x" and w.vivo and w.nome == "Pilastro")}, {"piu": np}))
		"u19/0": return i.ris(await bat(i, k, j, {"sorpresa": "nemici", "liane": true, "posti_g": [16, 17, 18, 19, 20, 21]}))
		"u19/1": return i.ris(await bat(i, k, j, {"max_g": 1, "uno_per_round": true, "posti_g": range(16)}, {"piu": -2}))
		"u20/0":
			if np == 1: return i.ris(await bat(i, k, j, {"des_r1": [p.capo(), 1, 2]}))
			return i.ris(await bat(i, k, j, {"capo_fuori": p.capo()}))
		"u20/1": return i.ris(await bat(i, k, j, {"des_r1": [p.capo(), 2, 2]}))
		"u22/0":
			var v22: bool = await bat(i, k, j, {"des_r1": [-1, 1, -1]}, {"incl_m": 2})
			if v22: await _in_cima(i, "usp10")
			return i.ris(v22)
		"u22/1":
			var w22: bool = await bat(i, k, j, {}, {"piu_m": np})
			if w22: await _in_cima(i, "usp10")
			return i.ris(w22)
		"u23/0":
			var v23: bool = await bat(i, k, j, {"posti_g": [5, 6, 9, 10], "riservate": [5, 6, 9, 10]}, {"piu": 6, "incl_m": 4})
			if v23: await _in_cima(i, "usp10")
			return i.ris(v23)
		"u23/1":
			for e in p.eroi: p.perdi_hp(e, mini(2, maxi(0, e.hp - 1)))
			p.mazzo.erase("usp12")
			p.mazzo.push_front("usp12")
			return "altro"
		"u24/0":
			var l24 := []
			for q in np:
				var m24 := p.pesca3("mech")
				if m24 != "": l24.append(m24)
			var x24 := {"amalgama_l": l24.slice(1), "amalgama_id": l24[0]}
			var v24: bool = await bat(i, k, j, x24, {"meta": true})
			if v24: await _in_cima(i, "usp10")
			return i.ris(v24)
		"u25/0":
			var presi := await p.si(-1, "deposito", "Prendete i Bottini del deposito? 3 a testa.", {"testo": "Se li prendete, i Mohlnor vi cercheranno."})
			if presi: await p.bottino_a_testa(3)
			var v25: bool = await bat(i, k, j, {}, {"fondo": i.ripeti_n(5, np)})
			if presi: p.aggiungi_speciale("usp13")
			elif v25: p.aggiungi_speciale("usp14")
			return i.ris(v25)
		"u26/0":
			var giri := {}
			for e in p.eroi:
				var res := {"att": e.att_tot(), "dif": e.dif_tot()}
				var g26 := 0
				while res.att + res.dif > 0 and g26 < 60:
					g26 += 1
					for t in ["att", "dif"]:
						for q in res[t]:
							if p.tira(Dati.D_ATT if t == "att" else Dati.D_DIF) == 0: res[t] -= 1
				giri[e.i] = g26
			var best := 99
			for q in giri: best = mini(best, giri[q])
			var primo := true
			for e in p.eroi:
				p.dico("%s finisce in %d tiri." % [e.nome, giri[e.i]], e.id)
				if giri[e.i] == best and primo:
					primo = false
					_buff(i, e, 5)
				else: _buff(i, e, 2)
			return "ok"
		"u27/0":
			await _bot(p)
			return "ok"
		"u28/0":
			var o28 := [{"testo": "Niente scambio"}]
			for e in p.eroi:
				for b in e.bottini: o28.append({"testo": "%s (%s)" % [p.nome_bott(b), e.nome], "b": b, "di": e, "sotto": p.testo_bott(b)})
			var s28: int = await p.scegli(p.capo(), "scambia_bott", "Quale Bottino scambiate con uno nuovo?", o28, {"mostra": true})
			if s28 > 0:
				p.butta(o28[s28].di, o28[s28].b)
				var n28 := p.pesca_bottino()
				if n28 != "": await p.dai_bottino(o28[s28].di, p.nuovo_bott(n28))
			return "ok"
		"u28/1":
			var e28: Eroe = await p.scegli_eroe("assegna", "Chi porta il Mercante scontento? Conta come 3 bottini.", p.eroi, {"b": p.nuovo_bott("mercante")})
			await p.dai_bottino(e28, p.nuovo_bott("mercante"))
			return "ok"
		"u29/0":
			await _tifone(i)
			i.salta_recupero = true
			return "ok"
		"v1/0":
			p.persist["zattera_rotta"] = 2
			return "ok"
		"v2/0", "v4/1": return i.ris(await bat(i, k, j, {}, {"incl_m": 1}))
		"v2/1": return i.ris(await bat(i, k, j, {"relitti": [0, 4, 15, 11], "togli_relitti": true}, {"incl_k": 1}))
		"v3/0": return i.ris(await bat(i, k, j, {"max_n": 2, "due_corsie": true, "lati_soli": [16, 18, 20], "posti_g": [17, 19, 21, 16, 18, 20]}, {"incl_k": 2}))
		"v3/1": return i.ris(await bat(i, k, j, {"max_n": 2, "due_corsie": true}, {"fondo": [1, 1, 1]}))
		"v4/0":
			_prendi(p, 20, "kobold_ironclad")
			return i.ris(await i.bat_fila([], {"terreno": "acqua", "sul_tappeto": [{"id": "kobold_ironclad", "corsia": 1, "pos": 5}], "posti_g": [16, 17, 18, 19, 20, 21], "invisibile": 3, "tuffo": true}))
		"v5/0":
			var at := 10
			var di := 4
			var pr := 0
			for q in 5:
				if at + di <= 0: break
				var k5: String = ["krelln_largemouth", "krelln_lurer", "krelln_skittish", "krelln_undertoad", "krelln_waterwraith"][q]
				var o5 := []
				for z in range(0, mini(6, at + di) + 1):
					var na := mini(z, at)
					o5.append({"testo": "%d dadi" % z if z != 1 else "1 dado", "n": z, "sotto": "%d Attacco, %d Difesa" % [na, z - na]})
				var s5: int = await p.scegli(0, "arpioni", "Krelln %d di 5: quanti dadi usi? Ne restano %d." % [q + 1, at + di], o5, {"restano": at + di, "mancano": 5 - q})
				var z5: int = o5[maxi(0, s5)].n
				var a5 := mini(z5, at)
				at -= a5
				di -= z5 - a5
				var n5 := 0
				var t5 := []
				for w in a5:
					var v5: int = p.tira(Dati.D_ATT)
					n5 += v5
					t5.append({"t": "att", "v": v5})
				for w in z5 - a5:
					var v6_: int = p.tira(Dati.D_DIF)
					n5 += v6_
					t5.append({"t": "dif", "v": v6_})
				var hp5: int = Dati.nemico(k5).hp
				if t5.size() > 0: await p.ev("tiro", {"eroe": 0, "dadi": t5, "titolo": "%s: %d PF" % [Dati.nemico(k5).nome, hp5]})
				if n5 >= hp5: pr += 1
			p.dico("Krelln infilzati: %d." % pr)
			if pr > 0: _buff(i, p.eroi[0], pr * 2)
			return "ok"
		"v6/0": return i.ris(await bat(i, k, j, {"coperti": true}, {"piu": 2}))
		"v6/1": return i.ris(await bat(i, k, j, {}, {"piu": -2}))
		"v7/0": return i.ris(await bat(i, k, j, {"dormono": true}, {"piu": 3, "piu_m": 1}))
		"v7/1": return i.ris(await bat(i, k, j, {"sorpresa": "gruppo"}, {"piu_m": 1}))
		"v8/0": return i.ris(await bat(i, k, j, {"legato": 3, "max_n": 2, "solo_due": true, "accanto": true, "posti_g": [9, 5]}))
		"v8/1":
			var ap := 0
			for q in 3:
				ap = await p.scassina(p.eroi[0], [["T", 4], ["F", 2], ["L", 3]], ap, "Corde")
				if ap >= 3: break
			if ap < 3: return "altra"
			var r8 := _regali(p)
			if r8.size() > 0 and await p.si(0, "deposito", "Regali %s ai Mohlnor?" % r8[0].testo):
				p.butta(r8[0].di, r8[0].b)
				p.aggiungi_speciale("usp14")
			else: p.aggiungi_speciale("usp13")
			return "ok"
		"v9/0", "v9/1":
			var v9: bool
			if j == 0: v9 = await bat(i, k, j, {"sorpresa": "gruppo", "lancia_ab": true}, {"piu_m": 4})
			else:
				var l9 := []
				for q in 4:
					var m9 := p.pesca3("mech")
					if m9 != "": l9.append({"id": m9})
				v9 = await i.bat_fila(l9, {"terreno": "terra", "barriera": true})
			if v9: await _in_cima(i, "usp10")
			return i.ris(v9)
		"v10/0":
			var s10: int = await p.scegli(0, "dardo", "Che cosa monti sul Mech guizzante?", [{"testo": "Lanciafiamme", "sotto": "+1 Attacco."}, {"testo": "Piastre in più", "sotto": "3 PF in più."}])
			return i.ris(await bat(i, k, j, {"sorpresa": "gruppo", "alleato_b": {"id": "mech_darter", "att": 1 if s10 == 0 else 0, "hp": 3 if s10 == 1 else 0}}, {"piu": 5}))
		"v11/0": return i.ris(await bat(i, k, j, {"sorpresa": "gruppo", "alleato_b": {"id": "timid_geophage", "senza_ini": true, "deve_vivere": true}}, {"tipo": "goblin"}))
		"v12/0": return i.ris(await bat(i, k, j, {"collegati": true}, {"incl_m": 2}))
		"v12/1":
			p.pile.mech = p.pile.mech.filter(func(z): return z.id != "abom_prototype")
			return i.ris(await bat(i, k, j, {"prendi_proto": true}, {"fondo_id": ["abom_prototype"]}))
		"barn1/0": return i.ris(await bat(i, k, j, {"bott_ko": true}, {"cima": i.ripeti_n(1, 2 * np)}))
		"barn1/1":
			var vb: bool = await i.bat_fila(tentacoli(1, mini(8, 2 * np)), {"terreno": "acqua"})
			if vb:
				p.persist["tent_deboli"] = true
				p.dico("I Tentacoli 3 e 4 di Barnacle avranno 2 PF in meno.")
			return i.ris(vb)
		"barn2/0":
			var eb: Eroe = await p.scegli_eroe("perde", "Chi comincia in acqua?", p.eroi)
			var fb: Array = tentacoli(1, np) + await fila(i)
			return i.ris(await i.bat_fila(fb, {"terreno": "acqua", "un_g_acqua": eb.i}))
		"regina1/0":
			_prendi(p, 5, "goblin_qguard")
			var fr: Array = [] if np == 1 else await fila(i)
			fr.push_front({"id": "goblin_qguard"})
			var xr := {"terreno": "terra", "ostacoli": [{"nome": "Effigie del Re Goblin", "hp": 9, "pos": 9, "chip": "goblin_king_r"}], "effigie": true}
			var vr: bool = await i.bat_fila(fr, xr)
			if xr.has("effigie_di"): await p.dai_bottino(p.eroi[xr.effigie_di], p.nuovo_bott("uniforme"))
			return i.ris(vr)
		"volk1/0":
			var ev1: Eroe = await p.scegli_eroe("campione", "Chi indossa l'armatura di pelle di drago?", p.eroi)
			var vv: bool = await bat(i, k, j, {"vampa_tutti": true, "ignifugo": ev1.i}, {"piu": np})
			if ev1.hp > 0: await p.dai_bottino(ev1, p.nuovo_bott("corazzadrago"))
			return i.ris(vv)
		"volk2/0": return i.ris(await bat(i, k, j, {"corsia_fuoco": true}, {"piu_m": np}))
		"volk2/1":
			var ev2: Eroe = await p.scegli_eroe("campione", "Chi indossa l'elmo di pelle di drago?", p.eroi)
			var vw: bool = await bat(i, k, j, {"elmo": ev2.i}, {"piu_m": np})
			if ev2.hp > 0: await p.dai_bottino(ev2, p.nuovo_bott("elmodrago"))
			return i.ris(vw)
		"koll1/0": return i.ris(await bat(i, k, j, {"comandi": true}))
		"nob1/0": return i.ris(await bat(i, k, j, {"cattura": true}, {"piu_m": np}))
		"nob1/1":
			for e in p.eroi: p.perdi_hp(e, mini(1, maxi(0, e.hp - 1)))
			p.persist["nob_pf"] = p.persist.get("nob_pf", 0) + np
			return "ok"
		"nob2/0": return i.ris(await bat(i, k, j, {"facce_scelte": true}, {"cima": i.ripeti_n(5, np), "piu_m": np}))
		"nob2/1":
			var em: Eroe = await p.scegli_eroe("assegna", "Chi fa il monologo? Solo lui avrà Addestramento e Bottino.", p.eroi)
			p.progressi += 1
			p.completati.append(k)
			var bm := p.pesca_bottino()
			if bm != "": await p.dai_bottino(em, p.nuovo_bott(bm))
			await p.addestra(em)
			return "fatto"
	return "ok"

static func tentacoli(da: int, a: int) -> Array:
	var r := []
	for n in range(da, a + 1): r.append({"id": "tent%d" % n})
	return r

static func _prendi(p: Partita, pt: int, quale: String) -> void:
	for z in p.pile[pt]:
		if z.id == quale:
			p.pile[pt].erase(z)
			return
	p.sconfitti.erase(quale)
	p.fuori.erase(quale)

## laboratori: vinta una battaglia si incassa e si scende subito al livello dopo
static func _scendi(i: Incontri, k: String, j: int, poi: String) -> String:
	var p := i.p
	await i._conclusione(k, j, "ok")
	if p.persist.get("cura_lab", false):
		for e in p.eroi: p.cura(e, 1)
	for e in p.eroi:
		if e.hp <= 0: e.hp = 1
	p.mazzo.erase(poi)
	p.mazzo.push_front(poi)
	return "altro"

static func _apnea(p: Partita, e: Eroe) -> void:
	var o := []
	for nb in range(0, 5):
		for nt in range(0, 5 - nb):
			if nb + nt == 0: continue
			var d := nb * 2 + nt * 3
			var pr := pow(1.0 - 1.0 / 27.0, d)
			o.append({"testo": "%d Bottin%s e %d Tesor%s" % [nb, "o" if nb == 1 else "i", nt, "o" if nt == 1 else "i"], "b": nb, "t": nt, "sotto": "%d dadi Difesa: riesci al %d%%." % [d, roundi(100 * pr)], "pr": pr})
	var k: int = await p.scegli(e.i, "apnea_quanto", "%s: quanto provi a prendere?" % e.nome, o)
	if k < 0: return
	var n: int = o[k].b * 2 + o[k].t * 3
	for giro in 3:
		var dd := []
		var os := 0
		for q in n:
			var v: int = p.tira(Dati.D_DIF)
			dd.append({"t": "dif", "v": v})
			if v == 0: os += 1
		await p.ev("tiro", {"eroe": e.i, "dadi": dd, "titolo": "In apnea: tiro %d di 3" % (giro + 1)})
		n = os
		if n == 0: break
	if n > 0:
		p.dico("%s resta senza fiato e lascia tutto sul fondo." % e.nome, e.id)
		return
	for q in o[k].b:
		var b := p.pesca_bottino()
		if b != "": await p.dai_bottino(e, p.nuovo_bott(b))
	for q in o[k].t:
		var t := p.pesca_tesoro()
		if t != "": await p.dai_bottino(e, p.nuovo_bott(t, true))

static func _bot(p: Partita) -> void:
	var o := []
	for c in [[3, 2, 1], [2, 3, 1], [3, 1, 2], [1, 3, 2], [2, 1, 3], [1, 2, 3]]: o.append({"testo": "%d PF, %d Attacco, %d Difesa" % c, "c": c})
	var k: int = await p.scegli(p.capo(), "bot", "Come costruite il bot?", o)
	var s: Array = o[maxi(0, k)].c.duplicate()
	var nomi := ["PF", "Attacco", "Difesa"]
	for giro in 12:
		if not await p.si(p.capo(), "bot_ancora", "Bot: %d PF, %d Attacco, %d Difesa. Provate a migliorarlo?" % s, {"testo": "D6: 4-6 +1 a una caratteristica, 2-3 -1, 1 si rompe.", "giro": giro}): break
		var v := p.d6()
		await p.ev("tiro", {"dadi": [{"t": "d6", "v": v}], "titolo": "Officina"})
		if v == 1:
			p.dico("Fumo, scintille, silenzio. Il bot è da buttare.")
			return
		var o2 := []
		for q in 3:
			if v >= 4 or s[q] > (1 if q == 0 else 0): o2.append({"testo": "%s %s1" % [nomi[q], "+" if v >= 4 else "-"], "q": q})
		if o2.is_empty(): continue
		var j: int = await p.scegli(p.capo(), "bot_stat", "Quale caratteristica cambia?", o2, {"piu": v >= 4})
		s[o2[maxi(0, j)].q] += 1 if v >= 4 else -1
	p.persist["bot"] = {"hp": s[0], "att": s[1], "dif": s[2]}
	p.dico("Il bot è pronto: %d PF, %d Attacco, %d Difesa." % s)

static func _tifone(i: Incontri) -> void:
	var p := i.p
	var regge := i.punti()
	for giro in 80:
		var peso := 0
		for e in p.eroi: peso += e.bottini.size() + e.hp + e.pronti().size() - e.esaurisci_poi
		if peso <= regge or p.fermata: break
		var o := []
		for e in p.eroi:
			if e.hp > 1: o.append({"testo": "%s: 1 PF" % e.nome, "a": "hp", "e": e.i, "sotto": "Restano %d PF." % (e.hp - 1)})
			if e.pronti().size() > e.esaurisci_poi: o.append({"testo": "%s: 1 dado abilità" % e.nome, "a": "ab", "e": e.i, "sotto": "Lo esaurisci all'inizio della prossima battaglia."})
			for b in e.bottini: o.append({"testo": "%s: %s" % [e.nome, p.nome_bott(b)], "a": "b", "e": e.i, "b": b, "sotto": p.testo_bott(b)})
		if o.is_empty(): break
		var k: int = await p.scegli(p.capo(), "tifone", "Peso %d, la zattera regge %d. Che cosa va a mare?" % [peso, regge], o)
		if k < 0: break
		var e2: Eroe = p.eroi[o[k].e]
		match o[k].a:
			"hp": e2.hp -= 1
			"ab": e2.esaurisci_poi += 1
			"b": p.butta(e2, o[k].b)
	p.dico("La zattera regge. Domani si vedrà.")

# ------------------------------------------------------------------ battaglie dei Tiranni di Undertow
static func tiranno(i: Incontri) -> bool:
	var p := i.p
	var np := p.np()
	match p.tiranno:
		"barnacle":
			var st := []
			for n in range(1, 5): st.append({"id": "tent%d" % n, "pos": 15 + n})
			var f: Array = tentacoli(5, {1: 4, 2: 6, 3: 7, 4: 8}[np])
			f.append({"id": "barnacle"})
			return await i.bat_fila(f, {"tiranno_batt": true, "terreno": "acqua", "sul_tappeto": st, "ferma_barnacle": 0})
		"goblin_queen":
			_prendi(p, 5, "goblin_qguard")
			var f2: Array = [] if np == 1 else await fila(i)
			var x := {"tiranno_batt": true, "terreno": "terra", "ostacoli": [{"nome": "Roccia", "hp": 0, "pos": 4, "chip": "roccia1"}, {"nome": "Roccia", "hp": 0, "pos": 7, "chip": "roccia2"}],
				"sul_tappeto": [{"id": "goblin_queen", "corsia": 3, "pos": 0}], "regina": true}
			for e in p.eroi:
				var u: Dictionary = e.ha_bott("uniforme")
				if not u.is_empty():
					p.butta(e, u)
					x["divisa"] = e.i
			return await i.bat_fila(f2, x)
		"volkesh":
			var f3: Array = [] if np == 1 else await fila(i)
			f3.push_front({"id": "volkesh"})
			return await i.bat_fila(f3, {"tiranno_batt": true, "terreno": "terra", "palla": true})
		"kollossum":
			var f4: Array = [] if np == 1 else await fila(i)
			for q in np:
				var n4 := p.pesca_nemico(1)
				if n4 != "": f4.append({"id": n4})
			f4.push_front({"id": "kollossum"})
			return await i.bat_fila(f4, {"tiranno_batt": true, "terreno": "terra", "koll": true})
		"nobulous":
			var f5: Array = [] if np == 1 else await fila(i, {"piu_m": 2})
			f5.append({"id": "abominio"})
			return await i.bat_fila(f5, {"tiranno_batt": true, "terreno": "terra", "nob": true})
	return false

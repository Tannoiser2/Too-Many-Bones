class_name Regole
extends Control
## Il regolamento sfogliabile: capitoli a sinistra, pagine a destra, senza barre di scorrimento.

# [chiave, titolo, testo]  ## = titoletto, - = punto
const CAP := [
["scopo", "Lo scopo del gioco", "Il Consiglio dei Gearloc vi ha mandati a nord, oltre i confini di Obendar, a fermare un Tiranno. Siete da uno a quattro Gearloc e giocate tutti insieme: si vince o si perde in Gruppo.
## Si vince
Sconfiggendo il Tiranno scelto. Per affrontarlo servono i Progressi scritti sulla sua carta, e si guadagnano riuscendo negli Incontri.
## Si perde
Se passa l'ultimo giorno del Tiranno e lui è ancora in piedi. Perdere una battaglia non fa finire l'Avventura: si perde solo quella giornata.
## Il cuore del gioco
Ogni Gearloc parte con pochi dadi e ne aggiunge altri con l'Addestramento. Ogni Addestramento è un dado in più sulla plancia: una caratteristica che sale o un'abilità nuova. Scegliere bene come far crescere il personaggio conta quanto combattere bene.
## Da soli
Con un solo Gearloc si usano Incontri pensati per il solitario, e contro il Tiranno si affronta meno compagnia. Qui puoi anche affidare al computer gli altri Gearloc: decidono da soli i loro turni e la loro crescita, ma nelle scelte del Gruppo contano solo i voti delle persone."],
["giornata", "La giornata", "Ogni giorno si svolge nello stesso ordine.
## 1. Nuovo giorno
Il contatore dei giorni avanza. Se avete abbastanza Progressi potete affrontare il Tiranno al posto dell'Incontro. All'ultimo giorno utile lo scontro è obbligatorio.
## 2. Incontro
Si scopre la prima carta del mazzo, si legge la storia e il Gruppo sceglie una delle opzioni. Alcune portano a una battaglia (spade), altre si risolvono senza combattere (ragno).
## 3. Ricompense
Se l'Incontro riesce si ricevono le ricompense comuni della carta e quelle dell'opzione scelta: Progressi, Addestramenti, Bottini, Tesori. Se fallisce, niente ricompense.
## 4. Recupero
Ogni Gearloc sceglie una sola cosa tra riposare, cercare bottini migliori ed esplorare. In più può sempre scambiare bottini, usarne e tentare di scassinare un Tesoro.
## I primi tre giorni
I primi tre Incontri sono sempre gli stessi e fanno da introduzione. Poi il mazzo mescola Incontri generali e Incontri del Tiranno."],
["plancia", "La plancia del Gearloc", "La plancia tiene tutti i tuoi dadi. I numeri stampati sono i valori di partenza, i dadi colorati quelli guadagnati.
## Salute (rosso)
I Punti Ferita massimi. Sul tappeto stanno impilati sotto il gettone.
## Destrezza (verde)
I punti da spendere nel tuo turno: ogni passo costa 1 e ogni dado tirato costa 1.
## Attacco (grigio)
Quanti dadi Attacco puoi tirare al massimo in un turno. Dopo il tiro tornano disponibili.
## Difesa (giallo)
Quanti dadi Difesa possiedi. Quelli fermi negli spazi Attivi non si possono ritirare finché restano lì.
## Spazi Attivi e Bloccati
In alto a destra. Gli Attivi (viola) tengono Difesa ed effetti della battaglia in corso e si svuotano alla fine. I Bloccati (blu) tengono i dadi che durano: restano anche dopo la battaglia, ma se la perdi si svuotano (non nella difficoltà Avventuriero).
## Abilità
La griglia dei sedici dadi. Una stella indica le abilità che si imparano subito; le frecce e le linee dicono che cosa serve prima. Tocca un dado per leggere tutte le sue facce.
## Dadi esauriti
Un'abilità usata si esaurisce e torna pronta dopo la battaglia. I Consumabili invece si perdono finché non ne trovi un altro."],
["dadi", "I dadi", "## Dado Attacco
Quattro facce da 1, una da 2 e una di Ossa. Serve un bersaglio, e i Danni si sommano.
## Dado Difesa
Tre facce da 1, una da 2 e due di Ossa. Gli scudi vanno negli spazi Attivi e assorbono i Danni, dal più piccolo al più grande.
## Dadi abilità
Ogni Gearloc ha i suoi, con facce tutte diverse. Se la faccia uscita non ti serve puoi non usarla: il dado torna pronto e non si esaurisce. Fanno eccezione le granate e le facce obbligatorie.
## Le Ossa
Sono i tiri storti, ma non si buttano: vanno nel Piano di riserva.
## Dado Iniziativa
Si tira una volta all'inizio della battaglia. I nemici hanno il valore stampato sul gettone.
## Dado del Tiranno
Il Tiranno lo tira insieme agli altri: ogni faccia è un colpo speciale.
## Dadi degli effetti
Veleno, Emorragia, Stordito e gli altri: stanno accanto al gettone di chi li subisce."],
["riserva", "Il Piano di riserva", "Ogni Ossa tirato va nel Piano di riserva, la fila di cinque spazi sotto quelli Attivi. Una volta per turno, dopo il tiro, puoi spendere le Ossa per un'abilità della fila: il costo è il numero dello spazio.
- Le Ossa rimaste restano da un turno all'altro, fino a 5.
- Con 6 Ossa puoi ottenere la tua abilità Innata +1, che resta per tutta l'Avventura. È quasi sempre il miglior investimento del gioco.
- Alcuni Tesori aggiungono altre possibilità: si chiamano estensioni e usano anch'esse la spesa del turno.
- Finita la battaglia le Ossa si perdono.
## In questa versione
Le Ossa dei dadi bianchi (Attacco e Difesa) vanno nel Piano da sole. Quelle dei dadi abilità le decidi tu: metterle nel Piano esaurisce il dado."],
["tappeto", "Il tappeto di battaglia", "Sedici posizioni, quattro per lato. Le due file in alto sono dei nemici, le due in basso dei Gearloc.
## Dove si entra
I nemici entrano nella corsia col numero più basso: chi combatte in mischia nella seconda fila, chi tira da lontano nella prima. Se il posto è occupato prendono quello libero più vicino. I Gearloc scelgono una corsia: in mischia nella terza fila, a distanza nell'ultima. Boomer è l'unica del gioco base che combatte a distanza.
## Movimento
Si va in orizzontale e in verticale, mai attraverso un'altra unità. Dal round 6 si può andare anche in diagonale. Alcuni nemici da 20 Punti e Tiranni lo fanno sempre.
## Adiacente
Vuol dire accanto, in orizzontale o in verticale. In diagonale non si è adiacenti, nemmeno dal round 6.
## La Fila
Sul tappeto stanno al massimo quattro nemici. Gli altri aspettano in Fila, in alto, ed entrano appena si libera una corsia, in fondo all'Iniziativa."],
["preparazione", "Preparare la battaglia", "## Punti Nemico
Quasi tutte le battaglie dicono «Fila: Punti Nemico». Il totale è il numero del giorno moltiplicato per i Gearloc. In tre al giorno 4 fanno 12 Punti.
## Comporre la Fila
Si prendono i nemici più grossi possibili: prima quelli da 20 Punti, poi quelli da 5, poi quelli da 1. Dodici Punti fanno due nemici da 5 e due da 1. In cima alla Fila stanno i più grossi.
## Tipi di nemici
Le pile contengono solo i tipi legati al Tiranno scelto. Quando finiscono si rimescolano gli sconfitti.
## Iniziativa
Ogni Gearloc tira il suo dado. A parità con un nemico passa prima il Gearloc; tra nemici passa prima la corsia più bassa. L'ordine è la colonna a destra del tappeto, dall'alto in basso, e resta uguale per tutta la battaglia.
## Picket
Tira subito tutta la sua Difesa prima che la battaglia cominci."],
["turno", "Il turno di un Gearloc", "## 1. Inizio del turno
Agiscono Veleno, Emorragia e cure. Se sei Stordito perdi il turno.
## 2. Muoviti
Prima di tirare spendi Destrezza per spostarti: 1 per posizione. Dopo il tiro non ci si muove più, salvo abilità.
## 3. Scegli il bersaglio
In mischia colpisci solo chi è adiacente. A distanza chiunque. Un solo bersaglio per turno.
## 4. Tira i dadi
Scegli quanti ne vuoi tra Attacco, Difesa e abilità: ognuno costa 1 Destrezza. Si tirano tutti insieme, una volta sola.
## 5. Usa i risultati
Nell'ordine che preferisci: attacca, metti gli scudi negli spazi Attivi, usa le abilità, spendi il Piano di riserva.
## Con questa versione
- I cerchi verdi sul tappeto sono le posizioni raggiungibili: toccane una.
- Tocca un nemico per prenderlo di mira e passare subito alla scelta dei dadi.
- I dadi si scelgono sulla plancia o nella fascia in basso.
- Il tasto Consiglio propone la mossa che farebbe il computer."],
["nemici", "Il turno dei nemici", "I nemici seguono sempre le stesse regole. Il computer le applica da solo.
## 1. Inizio del turno
Agiscono Veleno, Napalm e simili, poi il Richiamo.
## 2. Bersaglio e movimento
Chi combatte in mischia si sposta fino a 2 posizioni per arrivare accanto a un Gearloc. Chi combatte a distanza resta fermo.
- Freccia in basso: cerca il Gearloc con meno PF.
- Freccia in alto: cerca quello con più PF.
- Un numero: colpisce fino a quel numero di Gearloc diversi.
A parità scegliete voi.
## 3. Tiro
Tira tutti i suoi dadi Attacco contro ogni bersaglio e rimette in gioco i dadi Difesa che gli mancano. La sua Difesa resta fino a quando la consumate.
## 4. Abilità
Quelle in nero agiscono sempre. Quelle in blu con le Ossa solo se nel tiro escono abbastanza Ossa.
## Leggere il gettone
Rosso i PF, verde l'Iniziativa, grigio i dadi Attacco, giallo i dadi Difesa. In basso forma d'attacco, bersaglio e tipo. Una X nell'Attacco significa: tanti dadi quanti sono i round. Tocca un nemico per la sua scheda."],
["danni", "Danni, Difesa ed effetti", "## Danni
Prima li assorbe la Difesa Attiva, a partire dal dado più piccolo: un dado consumato in parte resta col valore che avanza. Il resto toglie PF. I PF bonus (azzurri) si perdono prima dei PF normali.
## Danni Puri
Ignorano Difesa e Pelle dura. La Tempra invece vale anche per loro.
## Effetti
- Veleno: a inizio turno tanti Danni Puri quanto il valore, che poi cala di 1. Un nuovo Veleno sostituisce il vecchio se è più alto.
- Emorragia: 1 Danno Puro a ogni inizio turno, finché una cura la ferma.
- Indebolito: meno Destrezza nel prossimo turno (per un nemico, meno dadi Attacco).
- Stordito: perde il prossimo turno.
- Disabilitato: non può usare abilità.
- Atterrito: nel prossimo turno non può prendere di mira chi lo spaventa.
- Scherno: chi gli è adiacente deve attaccare lui.
- Intoccabile o in volo: non può essere preso di mira.
## Fatica
All'inizio di ogni round dal sesto in poi tutte le unità perdono 1 PF, che nessuna Difesa può parare. Una battaglia lunga si chiude da sé, spesso male."],
["ko", "KO, vittoria e sconfitta", "## KO
Un Gearloc a 0 PF esce dal tappeto. Le sue abilità in gioco si perdono, i bottini restano. Alcune abilità di Patches possono rianimarlo: rientra all'inizio del round dopo.
## Battaglia vinta
Quando non restano nemici né sul tappeto né in Fila. Chi è KO è a 0 PF e riceve comunque le ricompense.
## Battaglia persa
Quando tutti i Gearloc sono KO. L'Incontro fallisce, non ci sono ricompense, ma si fa il Recupero e l'Avventura continua il giorno dopo.
## Dopo la battaglia
Spazi Attivi e Piano di riserva si svuotano, i dadi esauriti tornano pronti. I PF restano quelli che avete: per curarvi c'è il Recupero.
## Contro il Tiranno
Vale la stessa regola: se perdete potete riprovare il giorno dopo, finché ci sono giorni."],
["addestramento", "L'Addestramento", "Ogni punto Addestramento si spende subito in uno di questi modi.
## Salute o Destrezza
Sempre riuscito: +1 al dado. Con la Salute curi anche 1 PF.
## Attacco o Difesa
Va guadagnato: tiri tanti dadi quanti ne hai già di quel tipo. Se non esce nessuna Ossa sali di 1. Per la Difesa le Ossa si ritirano una volta. Se fallisci provi l'altra caratteristica o scegli qualcos'altro: il punto non va perso. La scheda ti dice la probabilità.
## Un'abilità
Prendi un dado della griglia: uno con la stella, oppure uno collegato a un'abilità che hai già.
## Limiti
Ogni caratteristica può salire al massimo di 6.
## Come cominciare
- Boomer: Salute, poi Granata a frammentazione e Perquisisci.
- Picket: Destrezza, poi Salute, Tieni la posizione e la linea del Capitano.
- Patches: Destrezza e Attacco, poi Kit medico e le Tossine.
- Tantrum: Salute, Destrezza e Attacco, poi FUURIA!"],
["bottini", "Bottini e Tesori", "## Bottini (carte gialle)
Alcuni si usano una volta, altri due o tre, altri sono permanenti. Ogni Gearloc ne porta al massimo quattro; quelli pesanti contano per tre. Se ne hai troppi scegli che cosa scartare.
## Quando si usano
La carta lo dice: in battaglia nel tuo turno, nel Recupero, durante uno scasso, durante un Addestramento. Quando puoi usarla la carta si illumina: toccala.
## Tesori (carte rosse)
Arrivano chiusi, con tre serrature da aprire in ordine. Finché sono chiusi non servono a niente ma occupano posto.
## Estensioni
Molti Tesori aperti aggiungono una possibilità al Piano di riserva, col costo in Ossa scritto sulla carta.
## Scambi
Nel Recupero puoi dare un bottino a un compagno."],
["scasso", "Lo scasso", "Un tentativo per Gearloc in ogni Recupero. Si tirano tre dadi Azione e il dado Intuito.
## L'obiettivo
Aprire le serrature nell'ordine: Leva (L), Scatto (T), Forza (F). Ognuna chiede un numero: servono dadi della sua lettera che sommati ci arrivino.
## Il dado Intuito
Va usato, se vuoi, su un solo dado Azione.
- Rilancia: ritiri quel dado e l'Intuito.
- Salva: +1 al dado, e se lo usi per questa serratura non si esaurisce.
- Converti: il dado cambia lettera e diventa quella giusta.
## Avanti il prossimo
I dadi usati per aprire una serratura sono spesi: per quella dopo tiri solo i rimasti. Se la primissima serratura non riesce puoi riprovare una volta. Le serrature aperte restano aperte per il prossimo tentativo."],
["recupero", "Il Recupero", "Dopo ogni Incontro, riuscito o no, ogni Gearloc sceglie una opzione.
- Riposa: recuperi tutti i PF.
- Cerca bottini migliori: scarti un Bottino o un Tesoro e tiri sei dadi Attacco. Per ogni Ossa scopri un Bottino, e ne tieni uno.
- Esplora: tiri un D6 e guardi il primo nemico di una pila. Con 1-3 solo quella da 1 Punto, con 4-5 anche quella da 5, con 6 anche quella da 20. Puoi mandarlo in fondo.
In più, senza limiti: scambiare bottini, usarli e tentare uno scasso."],
["freccette", "Freccette pericolose", "Una gara che compare in alcuni Incontri. Tu e l'avversario avete 10 PF a testa.
Scegli tre dadi tra Attacco, Difesa e Veleno. L'avversario ha due Attacco e un Veleno e tira per primo. Si tira a turno: gli attacchi tolgono PF, gli scudi parano, il dado degli effetti avvelena, indebolisce o stordisce.
Con le Ossa: una toglie il Veleno che hai addosso, due stordiscono l'avversario, tre ti fanno vincere all'istante."],
["tiranno", "I Tiranni", "Il Tiranno si affronta quando avete i Progressi richiesti. Ognuno ha una battaglia con regole tutte sue, abilità proprie e un dado speciale.
Per cominciare in tre o quattro va bene Drellen: è breve e la sua regola si capisce subito. Nom è il più rapido ma è duro, perché si combatte uno alla volta: in solitario però è una buona scelta. Il Re Goblin, Marrow e Duster sono avventure lunghe; tra queste Marrow è la più abbordabile.
Durante la partita tocca il ritratto in alto a sinistra per rileggere la carta del Tiranno.
## Quando affrontarlo
Non appena potete, se siete in salute e avete giorni di scorta: se perdete si riprova. Ma ogni giorno in più porta un Addestramento, e anche più Punti Nemico in Fila."],
["difficolta", "Difficoltà e variante", "## Avventuriero
+2 PF a testa e un Addestramento prima di cominciare. Se perdi una battaglia i dadi Bloccati restano.
## Eroico
+1 PF e un Addestramento.
## Leggendario
Nessun aiuto.
## Variante: tappeto più tattico
Non fa parte del gioco originale. Serve a chi trova che sul tappeto ci si muova troppo poco. È spenta di serie.
- Ogni Gearloc ha 1 passo gratis in ogni turno.
- +1 Danno se un compagno è adiacente al tuo bersaglio.
- Un nemico in mischia tira 1 dado Attacco in più se un altro nemico è adiacente allo stesso Gearloc.
- Un nemico a distanza tira 1 dado Attacco in meno se un tuo compagno sta davanti a te nella stessa colonna.
Così chi tiene la prima fila, chi copre e chi accerchia fanno davvero la differenza."],
["online", "Telefoni e partita da casa", "## Col telefono
Nella preparazione metti «Da remoto» ai Gearloc degli altri. Si apre una stanza con due codici QR: col primo il telefono diventa la plancia personale, con voti, carte, dadi e mosse. Il tavolo resta sullo schermo grande.
## Da casa
Il secondo codice apre il gioco completo su un altro computer o iPad. Si può entrare anche dal menu, con le quattro lettere della stanza.
## Votazioni
Le scelte del Gruppo si votano: un voto per ogni persona collegata e uno per chi sta al tavolo. In parità decide il primo giocatore umano. Il computer non vota.
## Salvataggi
La partita si salva da sola a ogni scelta, sul dispositivo e online. Chi ospita la ritrova con «Continua l'Avventura», e la stanza riapre con lo stesso codice.
## Se qualcuno esce
Chi ospita può rispondere al suo posto con «Rispondi da qui»."],
["undertow", "Undertow: che cosa cambia", "Undertow è un'avventura completa nel sud di Daelore. Si può giocare da sola o mescolata al gioco base: lo scegli nella preparazione.
## Le tre scatole
- Gioco base: i sette Tiranni del nord, con i loro nemici, Incontri e bottini.
- Undertow: i cinque Tiranni del sud, con nemici, Incontri, Bottini e Tesori propri.
- Tutto insieme: dodici Tiranni e tutti i mazzi mescolati.
I sei Gearloc si possono usare in tutte e tre; in partita ce ne stanno al massimo quattro.
## L'inizio
Nel sud gli Incontri fissi sono due invece di tre: uno pescato tra quattro per il primo giorno e uno tra altri quattro per il secondo. Dal terzo giorno si pesca dal mazzo.
## Due campi di battaglia
Ogni Incontro dice se si combatte sulla zattera (onde) o in una radura (foglie). Tutti e due i tappeti hanno sei posizioni laterali numerate: 1, 3 e 5 a sinistra, 2, 4 e 6 a destra. Ognuna tocca le due posizioni del bordo che le stanno accanto e le altre laterali vicine.
## Il dado Bottino
Certi nemici, quando cadono, lasciano un dado nero. Chi gli è adiacente lo raccoglie con 1 Destrezza e lo tira: 2 PF e un Bottino, 2 PF e un Consumabile, due Bottini, un Tesoro, oppure la mappa di un luogo segreto.
## È difficile
Il sud è più duro del nord. Se è la prima volta scegli Avventuriero, tre o quattro Gearloc e Barnacle o Kollossum."],
["zattera", "In acqua: zattera e Krelln", "## Le corsie
Sulla zattera i nemici non arrivano tutti dallo stesso lato: ogni corsia ha un posto in alto e uno in basso, uno per chi combatte in mischia e uno per chi tira da lontano. I Gearloc partono nelle due file centrali.
## I Krelln
Nemici da 3 Punti che vivono nell'acqua. Quando uno arriva tira un D6 e prende quella posizione laterale; se è occupata, la successiva libera. Stanno sempre in cima alla Fila.
- Non salgono mai sulla zattera di loro volontà.
- Attaccano solo chi è adiacente. Se non hanno nessuno passano alla posizione seguente e riprovano.
- Se ancora non trovano nessuno mordono la zattera: con almeno 1 Danno un pezzo si rompe.
- Se li trascini sulla zattera fanno un passo solo per turno, verso l'acqua, e finché non ci tornano non attaccano.
## I pezzi rotti
Entrare in una posizione rotta costa 1 Destrezza in più. Ai nemici non importa. Al quinto pezzo rotto la battaglia è persa: non lasciate soli i Krelln.
## Finire in acqua
Un Gearloc non può tuffarsi da solo, ma può esserci buttato. Per risalire spende 1 Destrezza in più, e finché è in acqua non può spenderla in altro modo.
## Punti
«Più» dei Krelln vuol dire in aggiunta ai Punti Nemico; «con» vuol dire al loro posto, togliendo 3 Punti per ognuno."],
["radura", "A terra: Mech e ostacoli", "## I Mech
Macchine da 3 Punti. Tirano un D6 per la posizione laterale come i Krelln, ma poi si muovono dove vogliono, dentro e fuori dai lati. Stanno in fondo alla Fila.
- Sono immuni a Veleno, Indebolito, Atterrito, Stordito, Emorragia e Fatica.
- Corazza: entrano già con i dadi Difesa in campo, e quelli consumati non tornano a ogni turno. Solo «Si ripara» ne rimette.
## Le posizioni laterali
Sono solo per i Mech. Chi ci finisce spinto da qualcuno esce col primo passo.
## Ostacoli
Rocce, pilastri e simili occupano una posizione e non ci si passa attraverso. Se hanno PF si possono abbattere con i dadi Attacco; se non ne hanno restano lì. I nemici li ignorano.
## Nella nebbia
In qualche Incontro i nemici sono a faccia in giù: si vede il colore del dorso, non chi sono. Si scoprono quando qualcuno ci arriva accanto o li colpisce."],
["canzoni", "Stanza e le canzoni", "Stanza combatte con la musica. Le canzoni restano negli spazi Attivi e agiscono turno dopo turno.
## Il Ritmo
Prima della battaglia tira il dado Liuta: il risultato è il suo Ritmo, e resta in basso sulla plancia. È la somma di musica che riesce a reggere: ogni canzone in corso ne occupa quanto il numero della sezione a cui è arrivata. Con Ritmo 4 può tenere una canzone alla sezione 3 e un'altra alla 1.
Il Ritmo cresce con le note che escono dai dadi delle canzoni tirati nel turno e con l'Amplificatore.
## A inizio turno
Prima di muoversi Stanza decide per ogni canzone, una alla volta. L'effetto della sezione agisce subito.
- Attacca: comincia una canzone pronta dalla sezione 1. Costa 1 Destrezza.
- Avanza: passa alla sezione seguente, se il Ritmo basta. Costa 1 Destrezza.
- Sospendi: un turno di pausa, gratis. Poi si riattacca dalla sezione 1.
- Chiudi: il dado si esaurisce e lo spazio si libera.
Una canzone non può restare ferma sulla stessa sezione. Se il Ritmo cala sotto quello usato, l'ultima canzone si interrompe.
## Chi ne gode
Ogni sezione dice a chi va: Stanza, il Gruppo, il suo bersaglio, i nemici o proprio tutti, nemici compresi.
## La linea Metallara
Per chi vuole usare la liuta come un'ascia: Danni con Veleno, scosse che stordiscono, fendenti."],
["lupa", "Duster e Nightshade", "Duster può schierarsi in qualunque posizione, anche in mezzo ai nemici, e colpisce sia in mischia sia a distanza.
## Nightshade
La lupa aspetta nell'ombra: balza in battaglia quando Duster è ferita. Se Duster comincia già con dei PF in meno, c'è dal primo round. Scegli tu dove compare.
- Ha un posto suo nell'Iniziativa e gioca turni propri: la guidi tu.
- Parte con 2 PF e 2 dadi Attacco. Lupa alfa le dà fino a 6 PF in più.
- I nemici possono prenderla di mira. Se cade non torna in quella battaglia.
- I suoi PF restano da una battaglia all'altra; si cura nel Recupero o col falò di Esca e acciarino.
## Istinto omicida
Cresce per gradi e prende uno di due sentieri. Il primo (gradi da 1 a 4) fa contrattaccare Nightshade quando un nemico adiacente la ferisce, e poi la cura; il secondo (gradi 5 e 6) le dà 1 o 2 dadi Attacco in più.
## Celle D
Potenziano Vibrolama, Bracciali e Micro impulsi: tirale prima, usale quando serve.
## Consigli
Attaccare lo stesso nemico in due accende la Pugnalata alle spalle. Promessa di preda raddoppia il morso di Nightshade."],
["campagna", "La Campagna", "Tre Tiranni di fila, con gli stessi Gearloc che continuano a crescere: è il modo in cui Undertow racconta la sua storia.
## Il percorso
- Primo Tiranno: Barnacle, con 5 Progressi.
- Secondo: uno a caso tra la Regina Goblin, Vol'Kesh e Kollossum, con 3 Progressi.
- Terzo: Nobulous, con 4 Progressi.
In tutto avete 18 giorni. Se non battete Barnacle entro il decimo sarà molto dura.
## Tra un Tiranno e l'altro
Si legge l'epilogo e si scopre una carta Campagna: vale già il primo Progresso verso il prossimo, dà Addestramenti e spesso un bottino unico. Molte consegnano anche il dado del Tiranno appena battuto, da usare in battaglia.
Poi c'è un Recupero, si cambiano i nemici e si prepara un mazzo nuovo, più corto. Gli Incontri speciali in sospeso restano nel mazzo.
## I dadi dei Tiranni
- L'Occhio di Barnacle blocca un nemico o ferisce tutti i Krelln.
- La Corona della Regina ferma i nemici in arrivo o piazza una bomba.
- L'altro cervello di Kollossum fa giocare una Bestia, o ti dà un altro turno.
- L'Artiglio di Vol'Kesh si tira prima di ogni battaglia."],
["differenze", "Precisazioni", "Alcuni dettagli sono semplificati rispetto alla scatola, per non fermare il gioco.
- Le granate di Boomer si costruiscono da sole quando ci sono un Elemento, un Involucro e una Miccia.
- Le Ossa dei dadi Attacco e Difesa vanno subito nel Piano di riserva.
- «Terreno instabile» si gioca facendo scivolare i dadi sul tappeto: qui sono quattro D6 che colpiscono con 3 o più.
- Le parità minori tra due bersagli uguali le decide il computer.
- Le storie degli Incontri sono raccontate di nuovo, più brevi; le regole di ogni carta sono complete.
- In Undertow, chi si fa fondere nella macchina dei laboratori ottiene un cambiamento permanente delle caratteristiche, invece di giocare l'Abominio con la sua scheda.
- In solitario Nobulous si affronta senza Punti Nemico in più, come dice la sua carta.
- Ci sono il gioco base (4 Gearloc, 7 Tiranni, 60 Incontri, 40 Bottini, 20 Tesori) e Undertow (2 Gearloc, 5 Tiranni, 12 Tesori, la Campagna)."],
]

const DATI := [["d_boomer", "Boomer"], ["d_picket", "Picket"], ["d_patches", "Patches"], ["d_tantrum", "Tantrum"], ["d_stanza", "Stanza"], ["d_dusterg", "Duster"], ["d_nemici", "Nemici"], ["d_abilita", "Abilità dei nemici"], ["d_bottini", "Bottini"], ["d_tesori", "Tesori"], ["d_tiranni", "I Tiranni"]]

var cap := "scopo"
var pag := 0
var pagine: Array = []
var corpo: Control
var rm := Rect2()

static func apri(par: Node, quale := "scopo") -> Regole:
	var r := Regole.new()
	r.cap = quale
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	par.add_child(r)
	r.size = par.size
	return r

func _ready() -> void:
	resized.connect(_disponi)
	_disponi()

func _draw() -> void: draw_texture_rect(Stile.tex("ui/libro.webp"), Rect2(Vector2.ZERO, size), false)

func _disponi() -> void:
	for c in get_children(): c.queue_free()
	queue_redraw()
	var W := size.x
	var H := size.y
	var iw := clampf(W * 0.26, 330, 460)
	var n := CAP.size() + DATI.size()
	var h := (H - 100) / ceilf(n / 2.0)
	var j := 0
	for x in CAP + DATI:
		var t := Tessera.new("legno" if j < CAP.size() else "piatto", x[1])
		t.dim = 16
		t.sel = x[0] == cap
		t.position = Vector2(34 + (j % 2) * iw / 2, 22 + (j / 2) * h)
		t.size = Vector2(iw / 2 - 5, h - 5)
		t.premuta.connect(func(_t):
			cap = x[0]
			pag = 0
			_disponi())
		add_child(t)
		j += 1
	var via := Tessera.new("rosso", "Chiudi")
	via.position = Vector2(34, H - 70)
	via.size = Vector2(iw - 5, 52)
	via.dim = 22
	via.premuta.connect(func(_t): queue_free())
	add_child(via)
	rm = Rect2(iw + 56, 18, W - iw - 92, H - 36)
	corpo = Control.new()
	corpo.position = rm.position
	corpo.size = rm.size
	corpo.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(corpo)
	pagine = []
	var tit := ""
	for x in CAP + DATI:
		if x[0] == cap: tit = x[1]
	if cap.begins_with("d_"): _pagine_dati()
	else:
		for x in CAP:
			if x[0] == cap: _impagina(x[2])
	pag = clampi(pag, 0, maxi(0, pagine.size() - 1))
	corpo.draw.connect(func():
		Stile.foglio(corpo, Rect2(Vector2.ZERO, rm.size), Color("f0e2bd"))
		Stile.targa(corpo, Rect2(rm.size.x / 2 - 290, 16, 580, 86), tit, 34)
		if pagine.size() > 0: pagine[pag].call()
		if pagine.size() > 1: Stile.scrivi(corpo, Rect2(rm.size.x / 2 - 100, rm.size.y - 58, 200, 34), "%d di %d" % [pag + 1, pagine.size()], 20, Stile.INCHIOSTRO2, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5))
	if pagine.size() > 1:
		for b in [["Indietro", -1, 40.0], ["Avanti", 1, rm.size.x - 200]]:
			var t := Tessera.new("legno", b[0])
			t.position = rm.position + Vector2(b[2], rm.size.y - 66)
			t.size = Vector2(160, 48)
			t.dim = 20
			t.attiva = pag + b[1] >= 0 and pag + b[1] < pagine.size()
			t.premuta.connect(func(_t):
				pag += b[1]
				_disponi())
			add_child(t)

## divide il testo in blocchi e li mette su una o due colonne, pagina dopo pagina
func _impagina(t: String) -> void:
	var due := rm.size.x > 900
	var cw := (rm.size.x - 110 - (40 if due else 0)) / (2 if due else 1)
	var hh := rm.size.y - 116 - 74
	var blocchi := []
	for riga in t.split("\n"):
		if riga.strip_edges() == "": continue
		if riga.begins_with("## "): blocchi.append([riga.substr(3), "titolo", 25, 0.0, Color("7a2c12")])
		elif riga.begins_with("- "): blocchi.append([riga.substr(2), "testo", 20, 24.0, Stile.INCHIOSTRO])
		else: blocchi.append([riga, "testo", 20, 0.0, Stile.INCHIOSTRO])
	var col := 0
	var y := 0.0
	var pp := []
	var tutte := [pp]
	for k in blocchi.size():
		var b: Array = blocchi[k]
		var h := Stile.alto(b[0], cw - b[3], b[2], b[1]) + (6 if b[1] == "titolo" else 9)
		if b[1] == "titolo" and y > 0: y += 8
		var serve := h
		if b[1] == "titolo" and k + 1 < blocchi.size(): serve += Stile.alto(blocchi[k + 1][0], cw - blocchi[k + 1][3], 20)
		if y + serve > hh and y > 0:
			col += 1
			y = 0
			if col >= (2 if due else 1):
				col = 0
				pp = []
				tutte.append(pp)
		pp.append([b, Rect2(50 + col * (cw + 40) + b[3], 116 + y, cw - b[3], h + 4)])
		y += h
	for q in tutte:
		pagine.append(func():
			for x in q:
				if x[0][3] > 0: Stile.osso(corpo, x[1].position + Vector2(-14, 12), 8, Color("7a2c12"))
				Stile.scrivi(corpo, x[1], x[0][0], x[0][2], x[0][4], x[0][1]))

func _pagine_dati() -> void:
	var a := Rect2(44, 112, rm.size.x - 88, rm.size.y - 112 - 74)
	var g := cap.substr(2)
	if Dati.GEARLOC.has(g):
		var per := maxi(3, int(a.size.y / 128))
		var col := 2 if a.size.x > 860 else 1
		pagine.append(func():
			var d: Dictionary = Dati.GEARLOC[g]
			corpo.draw_texture_rect(Stile.eroe_tex(g), Rect2(a.position, Vector2(200, 200)), false)
			var t := "«%s»\n%s, %s. Salute %d, Destrezza %d, Attacco %d, Difesa %d.\n%d spazi Attivi e %d Bloccati." % [d.motto, d.ruolo, "a distanza" if d.forma == "d" else ("in mischia o a distanza" if g == "dusterg" else "in mischia"), d.st.hp, d.st.des, d.st.att, d.st.dif, d.a, d.l]
			Stile.scrivi(corpo, Rect2(a.position.x + 220, a.position.y + 6, a.size.x - 220, 190), t, 23, Stile.INCHIOSTRO)
			var tt := "Innata, %s: %s\nInnata +1, %s: %s" % [d.innata[0], d.innata[1], d.innata1[0], d.innata1[1]]
			for c in d.bp: tt += "\nPiano di riserva %d, %s: %s" % [c, d.bp[c][0], d.bp[c][1]]
			tt += "\nPer cominciare: " + Dati.PRIMO_COLPO[g]
			Stile.scrivi(corpo, Rect2(a.position.x, a.position.y + 214, a.size.x, a.size.y - 214), tt, 21, Stile.INCHIOSTRO))
		var tot := ceili(16.0 / (per * col))
		for q in tot:
			pagine.append(func():
				var h := a.size.y / per
				var w := a.size.x / col
				for k in per * col:
					var n: int = q * per * col + k + 1
					if n > 16: break
					var p0 := a.position + Vector2((k / per) * w, (k % per) * h)
					Stile.scrivi(corpo, Rect2(p0, Vector2(w - 16, 26)), "%d. %s" % [n, Dati.GEARLOC[g].ab[n][0]], 20, Color("7a2c12"), "titolo")
					var l := minf(38, h - 62)
					for i in 6: Stile.faccia_in(corpo, Stile.faccia_ab(g, n, i), Rect2(p0.x + i * (l + 3), p0.y + 27, l, l))
					var x0 := p0.x + 6 * (l + 3) + 8
					Stile.scrivi(corpo, Rect2(x0, p0.y + 26, w - (x0 - p0.x) - 20, h - 32), Partita.riassunto_ab(Eroe.new(g), n), 16, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 10))
		return
	match g:
		"nemici":
			var l := Dati.NEMICI.filter(func(n): return n[2] > 0)
			var c2 := maxi(3, int(a.size.x / 190))
			var r2 := maxi(2, int(a.size.y / 190))
			_griglia(l, a, c2, r2, func(n, r):
				var s := minf(r.size.x, r.size.y) - 6
				corpo.draw_texture_rect(Stile.nemico_tex(n[0]), Rect2(r.get_center() - Vector2(s, s) / 2, Vector2(s, s)), false))
		"abilita":
			_griglia(Dati.ABILITA.keys(), a, 2 if a.size.x > 800 else 1, maxi(5, int(a.size.y / 74)), func(k, r):
				Stile.scrivi(corpo, Rect2(r.position, Vector2(r.size.x - 20, 26)), Dati.ABILITA[k][0].replace(" #", " (numero)"), 20, Color("7a2c12"), "titolo")
				Stile.scrivi(corpo, Rect2(r.position + Vector2(0, 26), Vector2(r.size.x - 20, r.size.y - 28)), Dati.ABILITA[k][1].replace("#", "quel numero di"), 17, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_LEFT, 0.0, 11))
		"bottini", "tesori":
			var tes := g == "tesori"
			var r3 := maxi(1, int(a.size.y / 300))
			var ch := a.size.y / r3
			_griglia((Dati.TESORI if tes else Dati.BOTTINI).keys(), a, maxi(3, int(a.size.x / (ch * 0.74))), r3, func(k, r):
				var z := minf(r.size.x / 480, r.size.y / 672) * 0.97
				Tessera.disegna_bottino(corpo, Rect2(r.get_center() - Vector2(480, 672) * z / 2, Vector2(480, 672) * z), {"id": k, "t": tes, "ok": true, "usi": 0 if tes else Dati.BOTTINI[k][2], "lock": 0, "hp": 7}))
		"tiranni":
			for t in Dati.ORDINE_T: pagine.append(func(): Gioco.disegna_tiranno(corpo, Rect2(0, 80, rm.size.x, rm.size.y - 130), t))

func _griglia(l: Array, a: Rect2, col: int, rig: int, f: Callable) -> void:
	var per := col * rig
	for q in ceili(l.size() / float(per)):
		pagine.append(func():
			for k in per:
				var i: int = q * per + k
				if i >= l.size(): break
				f.call(l[i], Rect2(a.position + Vector2((k % col) * a.size.x / col, (k / col) * a.size.y / rig), Vector2(a.size.x / col, a.size.y / rig))))

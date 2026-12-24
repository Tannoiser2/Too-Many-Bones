# Too Many Bones

Versione digitale in italiano di Too Many Bones, gioco base ed espansione autonoma Undertow (Chip Theory Games), fatta in Godot 4.7.
Si gioca nel browser: https://tannoiser2.github.io/Too-Many-Bones/

## Che cosa c'è
- Gioco base completo: Boomer, Picket, Patches e Tantrum con i loro 64 dadi abilità, 48 nemici, 7 Tiranni con battaglia propria, 60 Incontri (12 per il solitario), 40 Bottini, 20 Tesori, scasso, Freccette pericolose, tre difficoltà.
- **Undertow** completa: Stanza con le canzoni, Duster con la lupa Nightshade, zattera e radura con le sei posizioni laterali, Krelln e Mech, 50 nuovi tipi di nemico (Tentacoli e Tiranni compresi), Barnacle, Kollossum, la Regina Goblin, Vol'Kesh e Nobulous, Incontri, Bottini, Tesori e dado Bottino. Si gioca da sola o mescolata al gioco base.
- **Campagna** di Undertow: tre Tiranni in 18 giorni, epiloghi, carte Campagna e dadi dei Tiranni.
- Tappeto 3D con i gettoni originali, dadi che rotolano, plance con i testi in italiano. Vista libera con mouse o dita (sposta, ingrandisci, ruota, inclina).
- Da 1 a 4 Gearloc, ognuno mosso da chi è al tavolo, da un telefono, da casa o dal computer.
- Tutorial: 7 lezioni illustrate e un'Avventura vera guidata passo per passo. Regolamento sfogliabile di 26 capitoli più i cataloghi di dadi, nemici, bottini e Tiranni.
- Variante facoltativa «tappeto più tattico», spenta di serie: posizione, copertura e accerchiamento contano di più.
- Salvataggio a ogni scelta, sul dispositivo e su Firebase. Replay continuo a fine partita.

## Come è fatto
- `scripts/partita.gd`, `battaglia.gd`, `turno_eroe.gd`, `incontri.gd`: le regole. Ogni scelta passa da `Partita.chiedi` e finisce nel `registro`: seme + registro ricostruiscono tutta la partita (salvataggi, partita da casa e replay usano questo).
- `scripts/dati.gd`: personaggi, facce dei dadi, nemici, Tiranni, carte.
- `scripts/ia.gd`: i compagni del computer. Provano a mente i turni possibili (`budget` in millisecondi) e seguono ordini di crescita scelti con migliaia di partite automatiche.
- `scripts/gioco.gd`, `tavolo3d.gd`, `plancia.gd`, `tessera.gd`, `stile.gd`: lo schermo. `guida.gd` è il tutorial, `regole.gd` il regolamento.
- `web/`: pagina d'avvio, pagina del telefono, collegamento a Firebase (`toomanybones/rooms`, `toomanybones/salvataggi`). `?rete=locale` prova stanza e telefoni in schede dello stesso browser.

## Quanto è difficile
Partite automatiche da 60, tutti i Gearloc al computer, difficoltà Avventuriero, senza il ragionamento a mente:

| Gruppo | Tiranno | Vinte |
|---|---|---|
| 4 Gearloc | Marrow | 75% |
| 4 Gearloc | Drellen | 58% |
| 4 Gearloc | Mulmesh | 43% |
| 4 Gearloc | Nom | 13% |
| 3 Gearloc | Marrow | 26-40% |
| 2 Gearloc | Marrow | 4-14% |

Undertow, 12 partite per riga: con Stanza, Duster, Picket e Patches Barnacle si batte l'83% delle volte, Kollossum e Vol'Kesh il 75%, Nobulous il 33%, la Regina Goblin l'8% (il 32% se il computer ragiona sui turni). La Campagna in quattro riesce circa una volta su due.

## Differenze dalla scatola
Chi entra nella macchina dei laboratori (Undertow) ottiene un cambiamento permanente delle caratteristiche, non la scheda dell'Abominio. Le granate si costruiscono da sole; le Ossa dei dadi bianchi vanno subito nel Piano di riserva; «Terreno instabile» usa quattro D6 al posto dei dadi fatti scivolare; le storie degli Incontri sono riraccontate in breve.

## Strumenti
- `tools/costruisci_web.sh`: versione web in `build/web`.
- `tools/foto.sh`, `tools/lunga.sh`: fotografie dell'interfaccia e partite intere automatiche.
- `tests/sim.gd`, `tests/ospite.gd`: partite di massa, confronto tra chi ospita e chi gioca da casa.
- `tools/controlla_glifi.py`: ogni carattere usato deve esistere nei font.
- `tools/immagini.py`, `tools/immagini_u.py`: grafica ricavata dal modulo.
- `tests/vecchi.gd`: le partite salvate con una versione precedente devono rigiocarsi uguali.

Si pubblica con un commit che contiene `[pubblica]`, o a mano da Actions. La ludoteca legge `ludoteca/`.

# Stato dei lavori (1 dicembre 2026)

## Fatto: prima versione giocabile dell'Atto 1 di Into the Whitewell
Progetto Godot 4.7 (gl_compatibility) alla radice del repository. Si gioca dall'inizio (voce 1) alla fine dell'Atto 1 (voce 85):
Storybook, tiri, inseguimento sulla Scheda 1, combattimento sulla Scheda 2, da 2 a 5 Personaggi pregenerati.

- `scripts/motore.gd`: stato della campagna, interprete del copione, tiri (Fato, Favori, aiuti), Terrore, inseguimento.
- `scripts/scontro.gd`: combattimento (sacchetto dell'Iniziativa, attivazioni, carte Azione, Nemici automatici, copertura, Primo Soccorso).
- `scripts/tavolo.gd`: tavolo 3D con la Scheda, sagome ferme sul tavolo, caselle da toccare; mouse e tocco (un dito sposta, due dita zoom e rotazione).
- `scripts/main.gd`: interfaccia in una pagina senza scorrimento (testo impaginato, corpo che si adatta), menu, diario.
- `scripts/net.gd`: salvataggi su Firebase, radice `evershade/campagne` (regole in `firebase/regole_evershade.json`, da caricare nella console); in più salvataggio locale a ogni voce.
- `data/atto1.json`: il copione, costruito da `tools/copione.py` (struttura dalla fonte inglese, testo narrativo dalla revisione 03).
- `tests/prova.gd`: 60 partite automatiche complete; `tests/Schermate.tscn`: gioca con l'interfaccia vera e salva le schermate.
- `tools/controlla_glifi.py`: ogni carattere usato esiste nei font (Cinzel, EB Garamond).

Termini del gioco allineati alla revisione: Foglio, Tracciato della Storia, Nemico.

Comandi: `python3 tools/revisione.py tools/libro/voci_itw_rev03.json`; `godot --headless --path . -s tests/prova.gd`; `python3 tools/copione.py`; `python3 tools/controlla_glifi.py`.

## Pedine
- Personaggi: sagome in piedi con i ritratti del modulo (`assets/img/pg_*.webp`, ritagliati dalle texture dei segnalini Personaggio; ci sono anche Nal, Havra, Thoga, Daglar, Vylnir, Alaric, Droana, Raalan, Chiri, Ekket, Sylphael).
- Gruppo e Pericolo sulla Scheda 1: miniature 3D del modulo (`assets/modelli/*.obj`, estratte dai file Unity con UnityPy, saldate e ridotte a 22.000 facce). C'è anche la miniatura Missione (Quest), non ancora usata.
- Nemici: sagome numerate del modulo.

## Da controllare sul regolamento (interpretazioni mie)
- Carte Resistenza (B01, B02, B03): lette come «previene danni pari ai successi», «successi +1», «1 danno senza tiro».
- Sacchetto: 1 doppio per Personaggio, 2 bianchi, 2 neri; il Round finisce quando esce un segnalino per chi si è già attivato tutto.
- Copertura: 2 danni in meno se il bersaglio è accanto a una casella chiusa e l'attaccante sta da quella parte.
- Adiacenze della Scheda 1: riviste sull'immagine, aggiunti i collegamenti della Torre Campanaria; se il Nemico non ha accanto uno spazio col simbolo tirato, resta fermo.
- Favori: usati come +1 dado in un tiro.

## Non ancora fatto
- Testi: lo Storybook viene dalla revisione 03 (`Into_the_Whitewell_revisione_03.pdf`), estratta in `tools/libro/voci_itw_rev03.json` e ripulita da `tools/revisione.py` in `data/libro_itw.json` (733 voci). Nel PDF della revisione le icone delle righe di regole (difficoltà, esiti, numero di Personaggi) non ci sono: per questo tiri, scelte e rimandi si prendono dalla fonte inglese e dalla revisione solo il testo narrativo. Restano 13 paragrafi in parte in inglese (voci 13, 182, 402, 421, 468, 479, 603, 681, 755, 906, 999) e, nel testo narrativo, 11 paragrafi senza punteggiatura finale e 9 con virgolette spaiate.
- Libro intero: il motore interpreta per ora solo l'Atto 1 (71 voci). Sulle 733 voci, 345 non hanno righe sconosciute; le altre contengono 1.125 righe di regole in 652 forme che il motore non conosce ancora (azioni dei Fogli 3-8, segnalino Tempo, oggetti, Missioni, altri combattimenti).
- Voci di tutorial (10, 20, 21, 25, 27, 79) saltate: il gioco fa da solo quello che spiegano.
- Schede con le scritte in inglese (nomi dei luoghi, regole speciali); carte mostrate in originale.
- Carte di Professione (PP) e oggetti senza effetto; segnalino Decisione solo annotato.
- Replay finale continuo (i movimenti e i colpi sono già registrati in `scontro.registro`).
- Solitario con il Compagno (voce 17), Atto 2 e seguenti.
- Pubblicazione: `pages.yml` è solo manuale e non è stato lanciato; scheda in `ludoteca/`.

## Dati dell'Atto 1
Vedi `scripts/dati.gd` (Personaggi, carte, Schede, tabella del Terrore).

## Atto 2 (Capitolo I): in lavorazione, non ancora giocabile
Fatto:
- `tools/libro/atto2_ids.json`: le 119 voci dell'Atto 2 (dalla 94 alla 83). I rimandi passano dal Foglio 3, che riporta la voce di ogni spazio.
- `python3 tools/copione.py 2` scrive `data/atto2.json`. Il costruttore ora capisce: Foglio 3 a sinistra, segnalino Tempo (imposta, avanza, riduce, toglie, giorni rimasti),
  segnalini contati per spazio (fino a due), Missioni, brill, oggetti, dado Divinum, condizioni fra parentesi delle opzioni (paga brill, Missione in uno spazio, uno o più segnalini, segno nel Tracciato),
  segni in «e», movimento del Pericolo col D8, Fase di Accampamento come passo `campo`, azione di Foglio come passo `foglio`.
- Nessun paragrafo narrativo in inglese; 8 voci hanno paragrafi narrativi che il costruttore non sa dove mettere (93, 114, 129 e altre: vedi l'uscita del comando).

Foglio 3, «Viaggio verso Whitewell» (letto dall'immagine `carte/ItW/3_11.webp`):
- Azioni: Esplora (vai alla voce dello spazio); Riposa (Tempo +1; se è a Fine vai a 128, altrimenti 125); Viaggia (sposta il Gruppo in uno spazio collegato; Pericolo nello spazio: 144;
  segnalino nello spazio: scegli di nuovo; nessun segnalino: Tempo +1, se è a Fine 128; poi 125).
- Voci degli spazi: Nightbloom Crossing 160, Foothills Camp 165, Mountain Pass 170 (Oscurità), Abandoned Township 175, Bear Peak 180 (cerchio), Ruined Mansion 185, Bolgrim Grounds 190,
  The Old Road 195, Decrepit Inn 215 (cerchio), Lakeside Village 220, Crossroads 225 (triangolo), New Inn 230 (triangolo, Taverna), Upper Riverland 240, Lower Riverland 245, Whitewell 130.
- Collegamenti fra gli spazi: NON ancora rilevati (sull'immagine i confini sottili collegano, le linee dorate spesse no): da leggere con cura prima di scrivere il viaggio.

Da fare, nell'ordine:
1. Motore: i passi nuovi (`tempo*`, `se_giorni`, `se_senza_tempo`, `missione*`, `se_missione`, `segnalino` con `se_zero`, `se_due`, `segnalini_via`, `brill`, `divinum`, `se_piu`, `se_luogo`, `se_ha`, `perde`,
   `pericolo_dado`, `se_pericolo`, `foglio`, `campo`, `segreto`) e le condizioni nuove delle opzioni; dati e tavolo del Foglio 3.
2. Combattimento sul Foglio 4 (voci 143, 146, 154, 203): Canaglia (E03), Capo dei Fuorilegge (E10), Salva di Frecce (E11), Scagnozzi (E05, modello 29), Sprone (EC02) con 4 o più Personaggi;
   sacchetto con 1 bianco e 3 o 4 neri; vanno lette le carte Nemico, le loro carte di Attivazione e la griglia del Foglio 4, e `scripts/scontro.gd` va reso guidato dai dati.
3. Fase di Accampamento (voci 109, 114): Foglio dell'Accampamento, carte C01, C07, C10, C24 e ItW C01; Avanzamento dei Personaggi (Manuale del Giocatore, capitolo 9).
4. Segreti Personali (voci 150, 155, 161; Manuale del Giocatore, capitolo 10) e rimandi alle voci P del Manuale.
5. Voci singole ancora da scrivere a mano: 74, 83, 93, 108, 140, 160, 176, 182, 187, 188, 192, 197, 213, 217, 222, 244 (108 righe non interpretate in tutto: `python3 tools/copione.py 2`).
6. Prove: partite automatiche sull'Atto 2, schermate, poi collegare l'Atto 2 alla fine dell'Atto 1 (ora la campagna si ferma alla voce 85).

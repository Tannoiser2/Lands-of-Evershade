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

# Stato dei lavori (1 dicembre 2026, sera)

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

Comandi: `python3 tools/revisione.py tools/libro/voci_itw_rev03.json`; `python3 tools/copione.py` e `python3 tools/copione.py 2`; `godot --headless --path . -s tests/prova.gd` (Atto 1) e `-s tests/prova2.gd` (Atto 2); `python3 tools/controlla_glifi.py`; schermate: `LOE_FOTO=cartella xvfb-run -a godot --path . res://tests/Schermate2.tscn`.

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
- Solitario con il Compagno (voce 17), Atto 3 e seguenti.
- Pubblicazione: `pages.yml` è solo manuale e non è stato lanciato; scheda in `ludoteca/`.

## Struttura del libro (verificata sul testo inglese)
- 6 Atti in 3 Capitoli, 733 voci. Capitolo I: Atto 1 (fine voce 85) e Atto 2 (fine voce 83). Capitolo II: Atto 3 (fine voce 366) e Atto 4 (fine voce 95). Capitolo III: Atto 5 (fine voce 393) e Atto 6 (fine voce 999, fine dell'avventura).
- Fatti: Atti 1 e 2 (197 voci). Restano circa 536 voci per gli Atti 3-6, con le regole nuove (Fogli 4-8, Missioni, altri combattimenti).
- Etichette delle opzioni dell'Atto 2 riviste contro l'inglese: corrette.

## Atto 3 (Capitolo II): in corso
- Punti di ripresa dal libro: Atto 3 voce 90, Atto 4 voce 380, Atto 5 voce 800, Atto 6 voce 408.
- Fogli dell'Atto 3: Foglio 5 «Città di Whitewell» (anello di 8 spazi, voci 300/350/400/450/500/550/600, Villa di Cazad senza voce), Foglio 6 «Magazzino» (combattimento, vittoria 211, sconfitta 212, con azioni ambientali Casse e Botti), Foglio 7 «Discesa» (combattimento sulla piattaforma, caduta oltre i bordi rossi, «Taglia la catena» 358/359, vittoria 362, sconfitta 229). Immagini dei Fogli 1-8 dal modulo: `estratto/out/carte/ItW/N_(N+8).webp`, copiate in `assets/img/scheda5-8.webp`.
- Fatto: voci 90-123 (colloquio con Cazad), tradotte in `tools/libro/tr3_0.json`, copione a mano in `tools/mano3.py`, `data/atto3.json`. `copione.py 3` emette solo le voci già riviste (quelle in `TR3` o `MANO3`).
- Motore: segnalino Ora del giorno (`ora_imposta`, `ora`, `se_ora`; sequenza Mattina, Mezzogiorno, Pomeriggio, Sera, Notte, Alba, DA VERIFICARE sul segnalino: all'Alba si va alla voce 700), `pista` (le «New Lead»), `brill_succ`, Azioni del Foglio 5 (Esplora, Viaggia 2 spazi o 3 con Cittadino, Riposa con Accampamento).
- Le voci non ancora pronte riportano alle Azioni del Foglio 5 con una nota nel diario. La partita si ferma alla voce 700.
- Prove: `tests/prova3.gd` (60 partite a caso, tutte fino alla 700), `tests/Schermate3.tscn`.
- Da fare nell'Atto 3: voci 200-212 (Magazzino, Foglio 6), 293-317 (Mercato), 350-367 e 357-366 (Area di Raduno, Discesa sul Foglio 7), 400-403, 450-455, 500-506, 550-554, 600-608, 700; combattimenti dei Fogli 6 e 7; rimando 209 → 194 e 366 → 380 (inizio Atto 4).

## Dati dell'Atto 1
Vedi `scripts/dati.gd` (Personaggi, carte, Schede, tabella del Terrore).

## Atto 2 (Capitolo I): giocabile dalla voce 94 alla 83
La campagna prosegue dalla fine dell'Atto 1 (voce 85: «Continuate» o «Fermatevi»); una campagna salvata ferma all'Atto 1 riparte dalla 94.
130 voci in `data/atto2.json` (`python3 tools/copione.py 2`); 53 sono scritte a mano in `tools/mano2.py`, con le etichette delle opzioni corrette.

- Foglio 3, «Viaggio verso Whitewell»: Azioni Esplora, Viaggia, Riposa (`motore._azione_foglio`); la voce «Azioni del Foglio» è salvata come voce -3.
  Segnalino Tempo (`giorni`), Missioni, segnalini anche doppi, offerte alla Signora, Pericolo che si muove col D8 fra Bear Peak, Crocevia, Locanda Nuova e Locanda Decadente.
  Collegamenti fra gli spazi in `Dati.ADIACENZE3`, letti dall'immagine (confini sottili sì, linee dorate no): da ricontrollare sul Foglio vero.
- Combattimento sul Foglio 4 (voci 143, 146, 154, 203), guidato dai dati: `Dati.FOGLIO4`, `Dati.NEMICI`, `Dati.ATTIVAZIONI` (carte A04-A08 e A12 lette dalle immagini),
  Canaglia, Capo dei Fuorilegge, Scagnozzi, Salva di Frecce col segnalino Effetto, Sprone con 4 o più Personaggi, Armatura, spinta, attacchi ad area.
  I Nemici scelgono il bersaglio dalle icone sole e luna delle carte nella Barra (lato chiaro o scuro), lette dalle carte di base.
- Fase di Accampamento (`motore._campo`): Avanzamenti, cura e ricarica, carte C01, C07, C10, C24 e Lioreth (voci 250, 251, 261, 271, 158, 216 lette dentro l'Accampamento).
- Segreti Personali (voci 150, 155): pesca, parola chiave e introduzione, riscritte in italiano corretto in `data/segreti.json`.
- Prove: `tests/prova2.gd`, 150 partite automatiche dalla 94 alla 83, nessuna voce senza seguito. Voci mai raggiunte dalle partite a caso: 91, 92, 93, 100, 142, 151, 171, 187, 193, 197, 198, 216, 219, 248.

### Interpretazioni mie da controllare (Atto 2)
- Icone delle carte Nemico: stendardo pieno = numero di Personaggi, stendardo vuoto = metà per eccesso (PF 5 o 6 per Personaggio, danni «metà + N», Armatura della Canaglia = metà).
- Rombo 1 = Canaglia, rombo 2 = Capo dei Fuorilegge; «spazi col numero più alto» = triangoli 8 e 7.
- Salva di Frecce: colpisce entro 2 caselle dal segnalino Effetto, poi il segnalino va nella casella libera più vicina a chi mostra più lune.
- A parità di icone il Nemico sceglie il più vicino e poi chi ha più PF (il regolamento lascia la scelta ai giocatori).
- Turbine di Lame (A08): 2 danni alle due caselle ai lati del bersaglio e alle tre dietro di lui.
- Esperienza: primo Avanzamento a 2, i successivi a 3 (dall'esempio del regolamento conosco solo il primo).
- Favori: un solo tipo di Favore, non uno per Attributo. I brill sono dei singoli Personaggi ma si paga dalla cassa comune.
- Voce 127: il Pericolo si muove col D8 come nelle altre voci (il testo dice «in uno spazio collegato col cerchio»).
- Il combattimento è molto duro: nelle partite a caso il Gruppo vince di rado. Mancano ancora gli effetti di Oggetti e carte di Professione, che nel gioco vero aiutano molto.

### Non ancora fatto (Atto 2)
- Avanzamenti: solo i primi 4 spazi dell'albero Primario dei cinque pregenerati (`Dati.AVANZAMENTI`); le carte ottenute (P04, P05, P10, P12, P19, P20, P25, P26, P31, P32...) sono solo annotate, senza effetto.
  Mancano gli alberi Secondari. Il capitolo 9 della revisione 02 del Manuale ha errori (per esempio «PEP» al posto di un Attributo): i guadagni vanno ricontrollati sull'originale.
- Voci P del Manuale (Segreti: P1 Fratello, P3 Passato, P6 Morte, P9 Patto): il gioco avvisa e rimanda al Manuale. `tools/manuale.py` ne estrae per ora 68 fino a P81, con colonne a volte mescolate (`tools/libro/manuale_p_rev02.json`).
- Oggetti: quelli comprati o trovati sono nomi senza effetto (`Dati.OGGETTI_COMUNI` è una lista provvisoria, non le tessere del gioco).
- Debolezze e Resistenze dei Nemici (Fuoco, Tuono, Ghiaccio, Oscurità), Oscurità del Passo della Montagna, Taverna della Locanda Nuova.
- Carta Ilsi (ItW C02): si ottiene e si perde, ma non ha Azioni.
- Schermata del replay finale; Fogli e carte ancora con le scritte in inglese.

## Testi italiani
- Into the Whitewell, Atto 2: il testo narrativo è ritradotto dall'inglese da Claude (decisione di Stefano: più affidabile della revisione 03, piena di errori).
  File `tools/libro/tr2_0.json` … `tr2_6.json` (id voce → paragrafi); `tools/copione.py 2` li usa al posto della revisione (una voce senza ritraduzione dà un avviso).
  Criteri: voi plurale, nomi propri lasciati in inglese (Whitewell, Nightbloom Crossing, Bear Peak, Graywatch, Broken Sun, Grain Ring, Fadelands, Divinum), «Ora delle Streghe», Vecchia Strada, Campo ai Piedi dei Monti.
  Nei paragrafi sono tenute solo le frasi di storia: le righe di regole (segna, scarta, guadagna, «vai a») le esegue il copione, non compaiono più nel testo.
  I pezzi di testo spezzati a metà frase nelle opzioni (voci 131, 140, 141, 156, 159, 165, 196, 218, 221, 222, 251) restano nelle etichette scritte a mano in `tools/mano2.py`.
  Corretti per strada: voce 100 (mancavano i 2 Favori ATT) e voce 124 (non scartava la carta Lioreth). Le etichette delle opzioni dell'Atto 2 sono ancora quelle scritte a mano la volta scorsa: da rileggere (quelle dell'Atto 1 vengono dal glossario, tranne 8 e 80).
- Into the Whitewell, Atto 1: ritradotto allo stesso modo (`tools/libro/tr1_0.json` … `tr1_4.json`, voce 9 con i sei brani di Professione in «tu», le etichette delle voci 8 e 80 in `ETICHETTE1` di `copione.py`). Il guardiano di Inid (housecarl) è «il guardiano».
  Gli Atti successivi vanno ritradotti allo stesso modo quando li si collega al gioco.
- Ashes of Heavens (revisione 02) e Song of Luada (revisione 01): estratte e ripulite in `data/libro_aoh.json` (683 voci su 685; mancano 335 e 950) e `data/libro_sol.json` (630 su 632; mancano 140 e 320).
  Restano paragrafi in inglese: AoH voci 96, 102, 206, 281, 305, 564, 762, 813, 817, 895; SoL voci 72, 128, 161, 529, 543, 799. Non sono ancora collegate al gioco.
- Manuale del Giocatore (revisione 02): usati i capitoli 9 e 10; il testo è stato corretto a mano dove entra nel gioco.


## Atto 3 (Capitolo II): COMPLETO e giocabile
- Voci: 90-123, 200-212, 229, 293-317, 350, 357-367, 400-403, 450-455, 500-506, 550-554, 600-608, 700 (voci 203/209 appartengono all'Atto 2 e non servono). 60 partite casuali (`tests/prova3.gd`) arrivano tutte alla voce 380 (inizio Atto 4, non ancora scritto: la partita si ferma con il codice di salvataggio).
- Combattimento generico (`scripts/scontro.gd`): Foglio 6 «Magazzino» (Canaglia, Mago, Scagnozzi, Barili che esplodono a ogni attivazione, azione «Rovesciare le Casse»; vittoria quando cadono Canaglia e Mago) e Foglio 7 «Discesa» (due piattaforme con assi, vuoto = caduta, «Spingere giù», «Tagliare la catena», assi pericolanti -5 PF). Parametri passati dalle voci con il passo `tmp` (bianchi_piu, neri_piu, goons, goons_meno, barili_bloccati, pericolo_alto/basso).
- Nuovi passi: `p_se_ha`, `perdi_pf_att`, `togli_segno`, `tmp`, `tmp_succ`, effetto `scarta_terrore`.
- Da fare: azione «Accendere il Barile» (richiede Fuoco), pesi/resistenze del Mago, effetti degli Oggetti, voci P del Manuale (segnaposto), 122/454 (Brigi) poco coperte dai test; verificare ordine delle ore e termine «Demoniaco».
- Prossimo: Atto 4 (da 380, Foglio 8), poi Atti 5 (800) e 6 (408, fine 999); poi Ashes of Heavens e Song of Luada.
- Immagini nuove: `ItW_E04`, `ItW_E06`, sagoma `mago`. Screenshot: `tests/Schermate3b.tscn` con `LOE_VOCE`, `LOE_NOME`, `LOE_FOTO`.

## Atto 4: giocabile (sotterranei, Foglio 8)
- `data/atto4.json` generato da `tools/copione.py 4` (mano4.py + tr4_0.json, tutte le voci 380-770 tradotte in italiano).
- Foglio 9 (portone a rilievi, codice Offerta-Penitenza-Esercizio-Cura dell'orto) e Foglio 10 (Archivista, scheda10.webp è il Foglio 10 reale (Archivio, 9x8 caselle, Mosaico A-D); carte A13-A15 semplificate).
- Test: `godot --headless --path . -s tests/prova4.gd` (LOE_START=voce, LOE_N=partite): 120 partite arrivano tutte alla voce 800.
- Da fare: seconda fase Figmento Ritornato (voce 747), Mosaico/Anomalia di Canale/Frenzy, debolezza Luce e resistenza Oscurità del boss, Atto 5 (da 800) e Atto 6.

## Atto 5 — Città in rivolta (Foglio 11), stato al 2 dicembre
- Motore del Foglio 11 (Esplora/Viaggia/Riposa, modelli Pericolo, Tempo a riposi, voce 432), passi nuovi: pericoli, pericoli_sposta, se_brill_max, viaggio11, vola11, se_uno, segnalini_via_qui, segnalini_due_se_zero, manuale_p.
- Voci tradotte e codificate: prologo 800-830, 340-344, 370-378, 390-392, 410-447, 460-499, 507-513, 521-522, 530-549, 561-566 (135 voci in data/atto5.json). Fogli originali 5, 9 integrati.
- Traduzioni: tools/libro/tr5_0..5.json; override a mano: tools/mano5.py; test: tests/prova5.gd (60 partite senza errori).
- DA FARE: Palazzo (393-408, 847-956, Foglio 12 con marcatori-servitori, Tempo Candele, 10 spazi di sostegno ai patrizi), Atto 6 (torre di Valerius 803-809, 815, 817, 824, 829, 957-999; Sala del Trono Foglio 15), poi Ashes of Heavens e Song of Luada.
- Approssimazioni da verificare giocando: adiacenze Foglio 11 dedotte dalla mappa; voce 541 (tiro per ciascuno semplificato a una Ferita); voci P del Manuale come segnaposto; "Lascia" al Cancello deve andare alla 750.

## Aggiornamento: Palazzo (Foglio 12) e fine Atto 5
- Foglio 12 implementato: spazi (Atrio, Cucina, Sala del Banchetto, Sala da Ballo, Salotto, Biblioteca, Terrazza), servitori come segnalini, Muovi/Esplora, Gettone Tempo a candele (0 candele -> voce 901), regola 3/2 servitori -> voce 950, sostegni dei patrizi 1-10 come segni, calcolo del sostegno (se_sostegno) per 862/959/872.
- Voci 393-408 e 815-960 tradotte e codificate (273 voci in data/atto5.json). 393 chiude l'Atto 5 e porta alla 408 (inizio Atto 6).
- Semplificazioni: il Gruppo si muove unito (non i singoli modelli); la fuga armata dal palazzo (953, Fogli 13/16) è una prova di gruppo che porta a 951 o 955.
- DA FARE (Atto 6): voci 255-275 e Foglio 14 (palazzo che crolla, serve l'immagine del Foglio 14), torre di Valerius (803-809, 957-958), Sala del Trono (Foglio 15, 960-999), 747 (Archivista fase 2), 750 (Cancello: Lascia). Poi Ashes of Heavens e Song of Luada.

## Foglio 14 (Il Palazzo che Crolla, ItW 6)
- Voci 255-275 e 320-331 tradotte (tools/libro/tr5_9.json) e codificate (tools/mano5.py). 255 prepara il Foglio, 330 conta i Sopravvissuti, applica gli esiti e porta al 805.
- Motore: Dati.LUOGHI14 (20 spazi), ADIACENZE14 (passaggi aperti), BORDI14 (8 bordi tratteggiati: si aprono con un segnalino Spazio Vuoto); `_azione_foglio14` (Muovi di 2 + Tempo, Interagisci, Aiuta i Sopravvissuti, uscita dal Cortile), candele a 0 -> 265 (crollo), regola dei marcatori -> 260.
- Semplificazioni: lo spazio-modello deriva dalle linee bianche dell'immagine; 322 chiede quante carte Incantesimo ha il Personaggio; i Benefici sono resi con i Favori.
- Prova: `LOE_START=255 LOE_N=40 godot --headless --path . -s tests/prova5.gd` (tutte le partite arrivano a 805).
- DA FARE: torre di Valerius (805-809, 957-958), Sala del Trono (Foglio 15), 747, 750, poi Ashes of Heavens e Song of Luada.

## Torre, Sala del Trono ed epilogo (voci 803-999)
- Voci 803-809 (villa), 961 (scontro Foglio 15 con fase 2 e Trono), 966-967, 968-999 (processo, finali, epilogo) tradotte in `tools/libro/tr5_10.json` e codificate in `tools/mano5.py`.
- 999: passo `fine_avventura` (+2 Esp, scarta Terrore/Favori/Condizioni, PF al massimo, scarta gli Oggetti di Whitewell, cancella i segni) e schermata finale.
- Passi nuovi: `div_piu` (migliora il dado Divinum), `fine_avventura`. Le Imprese (Achievement) sono registrate come segni «Impresa: ...».
- Test: `LOE_START=961` e `LOE_DEBOLE=1` (Valerius con 3 PF) per provare la vittoria; tutte le partite arrivano a 999.
- Voce 747: Figmento Ritornato (E17: 8 PF per PG, Armatura 2, Terrore extra) implementato nel motore dello scontro (Foglio 10). Voce 750 (Cancello): uscita dal portone con costo di Tempo, poi mappa del Foglio 8.

## Fuga dal Palazzo (Fogli 13 e 16, voce 953)
- Tavolo unico 16x9 (`assets/img/scheda13.webp`, Fogli 16+13 affiancati); Dati.FOGLIO13: caselle chiuse (colonne, statue), vasi, triangoli 1-9 (Guardie), rombi 1-6 (Servitori), uscite, partenza.
- Nemici: Servitori (A17/A18), Guardie (A19, danni C+2), Tentativi di Cattura (tiro FOR/AGI D9, altrimenti eliminati; compare un Servitore), Raduno con 4+ Personaggi.
- Regole: Approccio violento (963, rinforzi di Guardie), porta sigillata (958, segno H, esplosione dei glifi spinge verso ovest), azione «Rovesciare il Vaso». Vittoria: tutti i Personaggi in piedi a 1 casella da un'uscita e segno H → 951; sconfitta → 955.
- Interpretazioni: ☾ = Personaggio con più icone luna, ☼ = più icone sole; i Servitori vanno verso l'uscita più vicina; le statue sono caselle chiuse, i vasi percorribili finché non si rovesciano; i rinforzi compaiono sui triangoli più vicini alle uscite.
- Test: `LOE_START=953`, con `LOE_DEBOLE=1` i Personaggi partono accanto alle uscite.

## Semplificazioni risolte (Foglio 15 e finale)
- Trono: accanto al Trono si può guadagnare 1 Terrore per +2 dadi o 3 Terrore per il Divinum D12; reazione «Tenere la Posizione» contro le spinte; Valerius debole all'Oscurità (+3), attraversa i Personaggi; icona segnalibro = numero di Personaggi (danni e Divling), Colpo Maldestro con difficoltà +2, Pugnalata Potente ignora l'Armatura.
- Imprese vere (passi `impresa`, `se_impresa`), elencate nella schermata finale.
- Restano: mappa del Foglio 14 dedotta dalle linee bianche; «Favori» per i Boons.

## Interfaccia rinnovata (3 dic 2026)
- Font: Cinzel Decorative (titoli), Cinzel Bold (nomi, etichette, numeri), Cardo (testo del libro, cifre lining leggibili).
- Texture generate da `tools/grafica.py` in `assets/ui/`: pergamena, pietra, cornici a 9 fette, bottoni, icone (PF, Fato, Terrore, Favori, Ferite, Mobilità), divisore, schermata del titolo (Luada e Pozzo Bianco).
- Schede Personaggio con ritratto e icone; libro su pergamena con scelte numerate (tasti 1-9, Invio/Spazio per l'unica scelta); menu con carte Personaggio; Diario su pergamena.

## Carte in italiano
- `tools/carte_it.py` + `tools/carte_specs.py`: cancellano il testo inglese dalle carte originali, mantengono le icone e compongono il testo italiano (Cinzel Bold / Cardo). Originali inglesi in `tools/libro/carte_en/`.
- Fatte: tutte le carte di combattimento, luoghi, nemici, ambiente e le ItW_* estratte (A, C, E). `carte_it2.py` usa bande di testo rilevate o `bas` manuali. Restano: carte ItW non ancora estratte.
- Mappe del tavolo (`scheda1`–`scheda15`) tradotte con `tools/mappe_it.py` + `tools/mappe_specs.py` (maschere, testi, sprite delle icone; originali in `tools/libro/mappe_en/`). Uso: `python3 tools/mappe_it.py scheda5`, poi reimport. Non tradotte: le linguette ruotate «Azione Offensiva/di Supporto» sulle carte incorporate (schede 6, 7, 13, 15).
- Uso: `PYTHONPATH=tools python3 tools/carte_it.py B00 B01 …` poi `godot --headless --path . --import`.

## Stato di Into the Whitewell (4 dic 2026)
- ItW è completo e giocabile dall'Atto 1 alla voce 999. Le righe «DA FARE (Atto 6)» nelle sezioni precedenti sono superate: torre di Valerius, Sala del Trono, voci 747 e 750, Fogli 14 e 15 sono già implementati.
- Verifica: `LOE_START=255 LOE_N=10 godot --headless --path . -s tests/prova5.gd` e lo stesso con `LOE_START=961 LOE_DEBOLE=1`: tutte le partite arrivano a 999.
- Voci del libro non presenti nei dati: 10, 11, 20, 21, 25, 27, 79 (tutorial), 234-238, 747, 958, 960, 962, 963, 965 (gestite dal motore degli scontri o non usate).
- Prossimo: Ashes of Heavens (683 voci in `data/libro_aoh.json`; Fogli più citati: 2, 9, 6, 4, 14, 13). Carte estratte sul Mac in `estratto/out/carte/AoH`.

## Ashes of Heavens — avvio (4 dic 2026)
- Atti per intervalli di voci: Atto 1 = 1-132 (103 voci esistenti, `tools/libro/aoh_atto1_ids.json`), Atto 2 = 133-324, Atto 3 = 325-504, Atto 4 = 505-704, Atto 5 = 705-809, Atto 6 = 810-999.
- Il testo italiano della revisione 02 è molto approssimativo (traduzione automatica): va ritradotto voce per voce come per ItW (`tools/libro/trA1_*.json`).
- Atto 1: ~65.000 caratteri inglesi. Meccaniche nuove: Foglio 1 (Fadelands, azione «Crawl Further», ombre che si accorciano), traccia Esposizione al Sole, ricordi A-F nel Tracciatore, Scavatori (Burrowers) con Frenesia, condizione «Sunbleached».
- Miniature (stima del 4 dic): ItW 14 nemici (Assassino, Melmosi, Canaglia, Mago, Scagnozzi, Vestigiali, Archivista, Figmento Ritornato, Capo Fuorilegge, Guardie, Servitori, Valerius fasi 1-2, Divling); AoH ~15 nuovi; SoL ~20 nuovi; totale ~49 (fino a ~54). Le carte EC01-03 e molte E sono Ambiente/Effetti, senza miniatura. Giocatori: 5 pregenerati (Borvik, Kaida, Malah, Oruhn, Yerael).
- AoH Atto 1: ritradotte le voci 1-8 in `tools/libro/trA1_0.json` (id voce -> paragrafi di storia; le righe di regole le codificherà il copione).
- AoH Atto 1: ritradotte anche le voci 10-132 in `tools/libro/trA1_1.json` (liste allineate ai paragrafi «n» di `voci_aoh.json`; stringa vuota = frammento di opzione/regola da codificare a mano). Prossimo: copione AoH (tiri, scelte, segni, Foglio 1 «Crawl Further»).

## AoH — Foglio 1 «Abbandonati nelle Fadelands» (letto dall'immagine, 4 dic 2026)
Immagini originali dei Fogli 1-3 in `tools/libro/fogli_aoh/` (1_9, 2_10, 3_11; gli altri cinque sono sul Mac in `estratto/out/carte/AoH/`).
- Griglia irregolare di spazi sulla sabbia; numeri cerchiati 1, 2, 3, 4 e ∞ = «ombre» (le rocce): `Sun Exposure` ha 4 caselle. Voci sul foglio: 15 (in basso), 20 (carro, ovest), 30 (baratro, centro), 40 (cavallo, nord), 50 (Faderay, est). Partenza: triangolo in basso a sinistra (spazio «10x9_19»); Missione in alto. Due caselle Riposo.
- Azioni: **Riposare all'ombra** (serve casella Riposo libera; se nel tuo spazio c'è un segnalino, azzera la traccia Esposizione al Sole, segnalino in Riposo, vai all'11). **Cercare** (se nello spazio non ci sono segnalini +1 Esposizione; vai alla voce indicata). **Strisciare oltre**: ogni Personaggio tira FOR o AGI d10 (d7 con Mappa); somma i successi + 1 per ogni membro con Brillanza, Fadelands, Orientamento, Tempra o Sopravvivenza; 2 successi+libro = muovi di 2, 1 = muovi di 1, X = ognuno guadagna 1 Fatica; se lo spazio non ha segnalini +2 Esposizione; scarta segnalini dagli spazi col numero più alto (mai gli ∞); se la traccia è piena vai al 10, altrimenti scegli di nuovo.

## AoH Atto 1 – stato (aggiornamento)
- Motore: campagne separate (`Dati.usa`), Foglio 1 (101: ombre, Esposizione al Sole, Sunbleached) e Foglio 2 (102: caverna, anello Scavatori, traccia 1-4).
- Codificate a mano 164 voci (Fadelands, caverna, avamposto della miniera, stagno, pozzo, organo). Voce 85 chiude l’Atto 1 (provvisorio); 117/128 portano a 150 e quindi alla chiusura.
- Scontro con la Femmina di Scavatore (Foglio 3): versione ASTRATTA (round, attacco, rumore, polvere; PF e danni stimati da me, niente griglia né carte attivazione). Mancano: Avamposto Foglio 4, viaggio della carovana (voci 86-131 e 148-173), Atti 2-6. Ipotesi: Vantaggi/Benedizioni non tracciati; effetti dell’organo (169) non tracciati.
- Ipotesi mie: posizioni di partenza del Foglio 2 (Gruppo a Stagno 220, Scavatori a Pendio Est 80), geometria approssimata, termini (Scavatori = Burrowers, ecc.) modificabili in blocco.

## AoH Foglio 3 - combattimento tattico (Scavatori)
- Implementato in scontro.gd (modalita' burrowers, scheda 103, griglia 8x8): Femmina Scavatrice (boss), Giovani Scavatori (token), Altri Scavatori, mazzi H01-H04, azioni Fai Rumore / Crollo del Terreno, Terrore, Spaventati, esiti 66/84/87/228, trigger 89.
- Non verificato visivamente nel renderer reale (screenshot 3D in timeout su xvfb).
- Immagini AoH_E01-E03 ancora in inglese; sprite femmina/piccolo sono segnaposto.
- Assunzioni: cura 2xC per Tempra, spawn meta'+1 per Altri Scavatori, R1 = raggio Chebyshev 1, Fai Rumore richiede casella rumore entro R1, trigger 89 sulla casella (7,4).

## AoH Atto 2 - Avamposto del Pellicano (in corso)
- Atto 1 ora prosegue con la voce 133: viaggio della carovana (86, 95, 96, 101, 104, 106, 113, 131, 134, 145, 148, 150, 155, 173...), poi l'Avamposto.
- Foglio 4 (giorno, scheda 104) e Foglio 6 (notte, scheda 106): dati in `data/aoh_foglio4.json` e `aoh_foglio6.json` (generati da `tools/aoh_foglio4.py`; adiacenze lette a occhio dalla mappa). Azioni Viaggia / Esplora / Aspetta (+ Accampati di notte), traccia Sole 7 caselle, fine giornata -> voce 275 (notte) o 365 (alba), Tempo in giorni.
- Copione `tools/mano_aoh2.py` -> `data/aoh2.json` (testi italiani scritti a mano): ~140 voci. Scontri dell'Atto 2 (Taskmaster/Foglio 5, Faderay/Foglio 7, taverna e cantina/Foglio 8) per ora ASTRATTI (`scontro_astratto`, tre round di tiri), poi da fare tattici.
- Non implementati: rimandi al Manuale del Giocatore (P1, P3, P14, P22...: storie legate a origini/parole chiave), Vittorie/Obiettivi alternativi, Vantaggi e Benedizioni, Atto 3 in poi (voci 325+, 505+ non presenti: il gioco si ferma con un messaggio).
- Ipotesi mie: la sconfitta del Faderay (293) torna alla 291; 359 = un Oggetto piccolo a 4 brill (senza il D6); i nomi dei luoghi (Ala Destra/Sinistra, Posatoio, Sottofilone, Formicaio...) sono miei.

### Atto 2 – lotto F/G/H (notte, Becco Assetato, Nivril/Caleb, dwerg)
- Codificate: 390–396, 386, 383/385, 366/368/371, 400/403/405/407/409, 410/411, 420, 428/430, 433/293 (scontro astratto), 440–447, 272/285/287/292/294/299, 333/341/348–357/377–379, 344/364.
- Nuovo passo `se_senza_oggetto`. Da fare: 382/384, 355, 435/442/445/446, 448, 401, 444 (900 poker), Atti 3–6.
- Lotto I: 382/384/389/392/355, Faderay Keepers (435–446, 900 poker astratto con prova CAR), 401. Nuovi passi: `brill_perdi`, `divinum:tutti`. Lotto J: 448, 452, 454. Da fare: Atti 3–6.
- Lotto K: 303, 313, 317, 325–329, 331, 332, 347, 376. Taskmaster (334/346/363/369/375) e Foglio 5/7 restano da fare.

### Foglio 8 «Nascondiglio» (cantina / taverna di Logbor) – combattimento tattico (voce 267)
- Nuovo foglio 108: Combattente Pesante, Plasmavita, Sgherri Armati e Infetti con segnalini fungo, bordo Entresol, rinforzi, Sprone con 4+ PG. Carte E12–E15, A27–A34 trascritte (tools/libro/note/foglio8_cantina.md).
- **Ipotesi mie da verificare**: la mappatura dei simboli del Foglio (cerchi = rinforzi Sgherri, pentagoni = Infetti, rombi = Élite, triangoli = partenza Gruppo), il significato di {C2} (metà dei PG), il simbolo «C» = numero di PG nei danni, il muro/arredi bloccati (tavolo e cassa). Sprite dei nemici ritagliati dalle carte. L'azione offensiva «Tussle» del Foglio non è ancora disponibile ai PG.

## Foglio 7 — Nido dei Faderay (foglio 107, voce 293)
- Combattimento tattico: Faderay Ribelle (E10, 10C+15 PF, Resistenza mischia −3, Ghiaccio +3, attraversa i PG), carte AoH_A12/AoH_A13 (ID rinominati per non collidere con ItW), Rodeo (E11/A14) quando qualcuno è sul dorso.
- Azioni PG: Saltare sul dorso (rombo + Faderay su cerchio), Fischietto, Saltare giù, Attirarlo giù (segno O), voce 372 (Scudo di Brillanza).
- Ipotesi: bordi invalicabili, danni delle caselle pericolo e simboli letti a mano da 7_15.webp; non verificato visivamente in 3D.
- Foglio 5 (Taskmaster) ancora bloccato: manca la Scheda 16 di AoH (quella inviata era di SoL).

## Atto 4 – Filone (Foglio 9)
- Foglio 9 (scheda 109): spazi, Allerta 0–9 (9 → voce 542), Esplora/Riposa. Dati in data/aoh_foglio9.json.
- Voci 498–640 e 651 in tools/mano_aoh3.py (rigenera data/aoh3.json). Mancano 652–704 (rifugio di Elmonero, Foglio 10), Atto 5, Atto 6.
- Passi nuovi: mob_max in perdi_pf_att, allerta in tiro_ciascuno, togli_segni.

## Atto 4 fine e Atto 5 (inizio)
- Voci 651–685: rifugio di Elmonero; Foglio 10 (Officina) SEMPLIFICATO a 3 round di tiri (attacco / ricerca di chiave, appunti, attrezzi), poi riparazione; non è il combattimento tattico con carte.
- Voci 701–734: fuga con la Corazza. Nuovo stato: Pericolo (Basso/Moderato/Alto/Critico, s["dng"]) e cariche della Corazza (s["cariche"]); passi dng_set/dng_prog/dng_riduci/dng_stress/cariche/carica_o_dng; rich cariche_paga/cariche_max; tiro extra_carica.
- Foglio 12 (Enigma) SEMPLIFICATO (4 case, sequenza spingi-spingi-tira con tiro Divinum, Tempo Fugace) e voce 735 fatti. Mancano: Foglio 11 (serve immagine; voci 740–809), Atto 6 (810–999, Fogli 13–15).

## Atto 6 (Fadelands) e fine di AoH
- Fogli 13+14 (viaggio): scheda 113 in data/aoh_foglio13.json + assets/img/scheda113.webp (i due fogli affiancati). Griglia 9x5 (righe A–E); le icone d'ombra (S sole pieno = Ferita, P mezz'ombra = 1 Terrore + 1 PF, M luna = sicuro, X bloccato) e i rombi (Gazewraith due volte) sono lette dall'immagine e vanno verificate; i bordi invalicabili NON sono modellati. Regola «Il tempo passa» in _tempo_passa (motore.gd): ombra, Inseguimento (traccia S..9), Gazewraith, Sguardo Maligno.
- Foglio 15 (Faderay) SEMPLIFICATO a round (3 colpi alla Capogilda / 3 fallimenti), non tattico.
- Voci 802–950 fatte, compreso l'epilogo (fine_avventura). Mancano ancora: Foglio 11 (voci 740–809), Foglio 5 tattico (Caposquadra) e le voci 334/346/363/369/375.
- Foglio 11 (Fuga dal Filone, scheda 111): data/aoh_foglio11.json (10 stanze) + assets/img/scheda111.webp; voci 740–799 fatte. Azione = Esplora automatico (_azione_foglio111), Pericolo Critico → 799, Inseguimento a 3 segnalini → 787 (passo pers111). Semplificazioni: tiri «Personaggio con la Corazza» e danni «senza la Corazza» valgono per tutto il Gruppo; il Terrore da Oggetti «Splendore» (753/769) non è conteggiato.

## Foglio 5 / 16 (Pozzo Minerario e Sovrintendente) — tattico
- scontro.gd modo `miniera` (schede 105 e 116): Integrità del Tunnel, Servitori (salto/pungiglione), Minatori da guidare all'uscita (0,0), Tremblor, Tuffo Rapido, Raduno (C≥4); fase 2 con Sovrintendente (Rattoppo/Evocazione/Tuono, Tentacoli), Spingere la Roccia, Strappare i Tentacoli.
- Semplificazioni: mappa (pendii, pericoli, cerchi) approssimata dalla Scheda; Obiettivo alternativo «sconfiggere più Nemici» (voci 363/375/376) non implementato; Sovrintendente = una sola casella.
- Voci 334, 346, 369 scritte; 306 ora porta al combattimento reale.

## Song of Luada (anteprima, avv «sol»)
- Pulsante nel menu; copione `data/sol1.json` da `tools/mano_sol1.py` (voci 1-5, 7, 8, 10-16, 18, 20, 23-28, 33, 99); test `tests/prova_sol.gd`.
- Foglio 1 «Cuore Piangente» = scheda 201 (`data/sol_foglio1.json`, immagine `assets/img/scheda201.webp`): Esplora, Riposa, Aspetta, Viaggia; segnalino Tempo (8 caselle), Meteo, Giorni; Terreno Alto/Basso con pioggia e tempesta.
- PROVVISORIO: il Tracciato della Storia non è tra i materiali estratti, quindi la sequenza del meteo (`METEO_SLOT`), l'avanzamento dei Giorni (`GIORNI_SOL`: caselle 1-4, voce 11, casella 5, voce 99), il Terreno Alto/Basso degli spazi e le adiacenze sono stime. Servono l'immagine del Tracciato della Storia e il Foglio del Campo.
- Imprese di partenza scelte a mano (nomi italiani miei); Doni (Boon) solo annotati; il combattimento della voce 95 (Foglio 2) non c'è ancora.

### Song of Luada: correzioni dal Foglio 1 e dai segnalini (25/12)
- Segnalino Meteo (8 caselle): 1 Sereno, 2 Tempesta, 3 Pioggia, 4 Pioggia, 5 Sereno, 6 Pioggia, 7 Tempesta, 8 Pioggia (letto dal segnalino). Tracciato dei Giorni 1-2-3-4, voce 11, 5, voce 99: confermato dal Foglio 1.
- Terreno Alto/Basso letto dalle icone del Foglio 1 (Nuovo Monastero, Ponte di Corda e Diga: nessuna icona, solo fulmine). Pioggia in Terreno Basso: -1 PF; tempesta in Terreno Alto: 3 Tuono + 1 Terrore.
- Ancora stimate: adiacenze tra gli spazi (dai confini della mappa); Foglio del Campo (carte C01 ecc.).

### Song of Luada: Atto 1 completo (25/12)
- 108 voci (tools/mano_sol1.py + mano_sol2.py): tutto il Foglio 1, la scalata, la voce 89. L'Atto 2 comincia dalla 115 e non c'è ancora.
- Icona del fulmine (Ponte di Corda, Diga, Nuovo Monastero, Bosco Infestato) = «Trigger icon» del regolamento: entrando si legge subito la voce. Adiacenze rilette dai bordi della Scheda (oro = invalicabile).
- Preparazione del Gruppo (pag. 5): gli alberi del gioco hanno solo 4 spazi, gli altri 3 Avanzamenti restano da parte. Carte Accampamento C09, C20, C21, C26 aggiunte. I Doni sono i Favori.
- Foglio 2 (scheda 202, modo `agguato` in scontro.gd): la carta delle Radici si risolve una volta sola per tutte; nessuna copertura dai bordi. Versione «Adattata»: PF 4C+2, Armatura 2, colpi -3. Prove con tests/prova_sol.gd (LOE_FURBO, LOE_PREP, LOE_LUOGO, LOE_STAMPA): come stampato 0 vittorie su 40, adattata circa 1 su 3.
- AoH Foglio 5/16: Pendii, caselle rosse, Minatori (6), Servitori (lettere) riletti dalla griglia; il Foglio 16 prolunga il 5 verso est (griglia 16x7, immagine composta). Mancavano le carte Nemico in Dati.NEMICI. Da verificare: lettere di partenza dei Servitori (usate A e C) e casella del Sovrintendente (15,2).
- Barra in alto su due righe con a capo: prima le etichette spingevano fuori schermo il pannello dei comandi. Schermate: tests/SchermateSol.tscn (LOE_QUALE, LOE_FOTO).

### Song of Luada: Atto 2 (25/12)
- tools/mano_sol3.py: enigma della mappa (115-119, 129, 885) e Foglio 3 «Seguendo il Canto» (scheda 203, 40 spazi esagonali in Dati.TERRENI203). 182 voci in tutto. L'Atto 3 comincia dalla 201 (Fogli 5 e 4).
- Viaggio: ogni destinazione raggiungibile su un solo tipo di terreno, fino al numero di spazi della tabella. Settimane: 4 caselle in tondo, superata la quarta si legge la 127.
- Interpretazione da verificare: nella 105/106 il segnalino dei Giorni dell'enigma conta in avanti (il libro dice «riducete» partendo da 1); fino al giorno 4 nessuna spia.
- Rimandi al Manuale del giocatore (P18, P20, P22, P24, P26, P29, P48, P63) omessi: dipendono da parole chiave personali non presenti. L'Armatura non riduce i danni del Fungo (nel gioco gli Oggetti non hanno ancora effetti).
- Tocco sulla mappa: ora vince il luogo più vicino al dito (prima il primo dell'elenco entro il raggio).

### Song of Luada: Atto 3 (25/12)
- tools/mano_sol4.py: Antico Dungeon (Fogli 5 e 4 affiancati = scheda 205). 253 voci in tutto. L’Atto 4 comincia dalla 400 (Foglio 8).
- s["segni"] contiene anche i segni 1-9 e «Leva 1-5»; s["varchi"] = passaggi aperti (brill sui muri); s["candele_sol"], s["mente_sol"] = Candele e Mente che Cerca; s["pericolo"] = servitori.
- Foglio 6 (scheda 206, modo `officina`): altari in ordine 355-361-357-352, pilastri, Statica Arcana che gira. Foglio 7 (scheda 207, modo `corrotto`): Vestigiali e Demone sotto il vetro, poi fase 2 con il Seme (_fase_seme). Gli eventi in coda si risolvono in _dopo_corrotto.
- Versione «Adattata» (taratura in _prepara_officina, _prepara_corrotto, _fase_seme): il giocatore automatico vince circa 1 volta su 3; come stampato quasi mai.
- Interpretazioni: voce 254 presa alla lettera (statue bloccate se il 2 è segnato o la Leva 3 non lo è); Vortice di Lame una volta per attivazione, non per ogni Servitore; un segnalino che ruota su un Personaggio fermo non fa danni; il danno degli spazi pericolosi vale solo nella casella d'arrivo; Riconoscere gli Schemi = 2 dadi in più invece di ritirare un dado fino a 2 volte; Accampamento della 265 separato da quello del Foglio (segno 3). Oggetti di 276, 353: rarità illeggibile, scelta da me. P24 omesso.

### Song of Luada: Atto 4 (25/12)
- tools/mano_sol5.py: scelta F/G/H (400-415), Foglio 8 «Viaggio verso Veilkeep» (scheda 208, esagoni 8xx in Dati.TERRENI208, VOCI208, NOMI208, SOLE208), Skeev all'Accampamento (840-850), arrivo a Veilkeep (575-585). 318 voci in tutto. L'Atto 5 comincia dalla 590 (Foglio 10).
- s["caccia"], s["ignoto"], s["riposi_sol8"], s["scavato_sol"]. Voce 412: si chiedono tre Imprese in più.
- Foglio 9 (scheda 209, modo `blorc`): taratura «Adattato» in _prepara_blorc; il giocatore automatico vince poco più di 1 volta su 2, come stampato mai (0 su 60).
- Le campagne di Song of Luada finite a un Atto ora riprendono da quello dopo (Motore.DOPO_ATTO_SOL, da aggiornare a ogni Atto insieme a ULTIMA_SOL). Prima, chi ricaricava una partita finita saltava per errore alla voce 94.
- Omessi: P18, P24, P31, P40, P42, P65. Danni da Schiacciamento dei Blorc non distinti. Rarità degli Oggetti non leggibile: scelta «U».

### Song of Luada: Atto 5 (25/12)
- tools/mano_sol6.py: Foglio 10 «Negoziati» (scheda 210, voci 590-697, 730-760, 830-838). 463 voci in tutto. L'Atto 6 comincia dalla 730 (Fogli 11 e 12, assedio).
- Motore: passi *10, condizioni in _c10, _evento690, _azione_foglio210. s["fiducia"] (0-4 per fazione), s["tensione"], s["ev10"], s["effetti10"], s["terrori10"], s["missioni"], s["segnalini"].
- Preparativi (696): s["pronti"] segnalini Attivazione; i risultati restano in s["sacca6"] (barricate, scale, imboscate, difensori, scudo, passaggio, trappole) per l'Atto 6.
- Interpretazioni: il segnalino Eventi gira Inizio, -, Evento, -, -, Evento, -, Evento; il bonus dello scudo guarda il segno 2 com'era prima di toglierlo; condizioni della 598 prese alla lettera. Omessi: P20, P40, P41, P44, P51, dono dell'Oggetto Vestigiale (691), parola chiave Veleno. Rarità degli Oggetti scelta da me.
- Atto 4, regola della casa: con il segno I, dopo l'attacco dei Blorc i segnalini del Pericolo Ignoto tornano a zero. Alla lettera Shimmerpass restava irraggiungibile e, senza brill né Oggetti, la partita non finiva più (circa 1 partita casuale su 20).
- Prove: 80 partite casuali su 80 dalla voce 400 alla 697; prova_sol.gd ora dice dove si ferma una partita non finita; LOE_F10=1 prepara il Foglio 10.

### Song of Luada: Atto 6 (25/12)
- tools/mano_sol7.py: assedio di Veilkeep (Fogli 11 e 12 affiancati = scheda 211, modo `assedio` in scontro.gd) e Foglio 13 «Sulle sue tracce» (scheda 213, esagoni 501-566, colonne pari in alto). 542 voci in tutto. L'Atto 7 comincia dalla 775 (Foglio 14). Fine dell'Atto: 716 o 712 (ULTIMA_SOL ora è un elenco).
- Assedio: usa s["sacca6"] dell'Atto 5; Cripta (Resistenza 8), ondate, Polarità (colonna 7), Zone, Catapulta, tre condottieri + alleato della fazione scelta (tipo «minatore» con chiave "alleato": non è bersaglio dei Nemici). Voci 726, 727, 729, 736 in scontro.gd.
- Taratura «Adattato» in _prepara_assedio: il giocatore automatico vince circa 1 volta su 2 senza preparativi, 2 su 3 con barricate, imboscate e scudo; come stampato 0 su 30.
- Interpretazioni: Catapulta attiva a ogni Round; il Gigante Marcio occupa una casella; le macerie da sgombrare si scelgono (tutte o solo le mura: toglierle tutte apre la strada a sud alla Fanteria); il Dardo Perforamura non si può fermare (nessuna parola chiave Incantesimo sulle carte); la galleria segreta costa un'Azione.
- Foglio 13: segni 1-8 azzerati all'inizio; brill = s["effetti10"], Terrore = s["terrori10"], Missioni = s["missioni"]. Doni = Favori (Maggiore = 2). Dove uno spazio ha più terreni si sceglie quale esplorare. Omessi P31, P42, P48, P63, P65. La 561 (Scudi della Luna) è presa alla lettera, anche se sulla mappa il campo è disegnato nella 562.
- Prove: 60 partite su 60 dalla voce 590 alla fine dell'Atto 6; tutte le voci del Foglio 13 lette senza errori. prova_sol.gd: LOE_SOLO=1 (solo assedio), LOE_SACCA, LOE_F13=<spazio>.

### Song of Luada: Atto 7, fine della campagna (25/12)
- tools/mano_sol8.py: Foglio 14 «Infiltrazione» (scheda 214), due battaglie finali alternative ed epilogo. 610 voci in sol1.json, più le voci 861-887 delle battaglie in scontro.gd. ULTIMA_SOL = 945.
- Battaglie (`drago` in scontro.gd): scheda 215 = Fogli 15+16 (fermare il rituale, voce 852), scheda 217 = Fogli 17+18 (difenderlo, `difesa`, voce 857). La Zona del Dracolich usa caselle fittizie x = 100-105, con distanze in _dist7: da fuori non si colpisce chi è dentro.
- Versione «Adattato» (_prepara_drago): il giocatore automatico vince circa 23 volte su 40 la 852 e circa 16 su 20 la 857; come stampata la 852 0 su 20. Cambiano anche le soglie di Disturbare il Rituale (1/3/5), i segnalini sugli altari (2) e il numero di Cultisti.
- Interpretazioni: 779 corretta (se la Missione è ancora nella 791 si va alla 814, il libro dice il contrario); 791 con i cancelli incustoditi solo con l'Allarme sul triangolo; chi va a terra nella Zona del Dracolich viene portato fuori; i Nemici non entrano negli spazi rossi.
- Prove: 100 partite su 100 dalla 775 alla 945, 16 su 16 dalla 590 alla 945. prova_sol.gd: LOE_F14=<spazio>, LOE_IMPRESE, LOE_POSTI, LOE_DIARIO, LOE_VIVO.

### Song of Luada in italiano: Fogli e carte (25/12)
- `tools/sol_it.py` + `tools/sol_specs.py`: 13 Fogli (201-217; il 214 non ha scritte), 32 carte E, 4 carte O e Skeev (C01). Cancella il testo in un riquadro, va a capo e si adatta da solo; icone in `tools/libro/icone_sol/`, originali inglesi in `carte_en/SoL_*` e `mappe_en/scheda2*`. Uso: `python3 tools/sol_it.py E09 scheda202`, poi reimport.
- Nelle schede unite (205, 211, 215, 217) i riquadri tagliati a metà dal ritaglio hanno un testo riassunto, non tradotto parola per parola.
- Carte di combattimento comuni: parole chiave ora in italiano (Mischia, Distanza, Comando) e «Esplosione di Divinum».

### Ashes of Heavens in italiano: Fogli e carte (25/12)
- `tools/aoh_specs.py` (usato da `tools/sol_it.py`): 12 Fogli (101-116), 15 carte E e il retro delle 16 carte di combattimento comuni. Opzioni nuove di sol_it: `angolo` (testo inclinato), `pieno` (titolo con ombra larga), `ruota` -1.
- Parole chiave inglesi rimaste nelle carte di Into the Whitewell e dell'accampamento: ora in italiano (`carte_specs2.py`).
- Foglio 5/16 verificato sul libro inglese (pdf5, voci 306 e 369): Servitori su A e C giusti; Sovrintendente sull'esagono 1 = (13, 3), prima era in (15, 2). Aggiunti i bordi invalicabili del Foglio 16; i Servitori li ignorano. RISOLTA la nota «da verificare» sopra.

### Mappa di Evershade (25/12)
- `tools/mappa_evershade.py <pdf4.pdf>`: dalla prima pagina del manuale, nomi in italiano ricomposti con il font del PDF. scheda298 = mappa con l'anello del Gran Maestro (voci 115, 116, 129), scheda299 = anche la linea Albatria - Baia del Corno (voce 885). Nessun segnalino; tavolo.gd la inquadra dall'alto e poi ripristina l'inclinazione.

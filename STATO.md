# Stato dei lavori (30 novembre 2026)

Materiale già estratto sul Mac in `Desktop/Ludoteca/Lands of Evershade/estratto/`:
`out/` (1.910 immagini webp: carte, Schede, sagome, segnalini), `pdf/`, `libro/voci_*.json` (Storybook in voci e paragrafi), `manifest.json`.
Niente da rifare: il gioco si costruisce da lì. Il repository è privato: immagini e testi possono entrare in `web/` e `data/`.

## Prima versione decisa
Atto 1 di Into the Whitewell (voci in `libro/atto1_ids.json`, fine alla voce 85), 2-5 personaggi pregenerati, tutto automatizzato.
Testi narrativi tradotti per intero in italiano (non riassunti), un Atto alla volta: `tools/libro/it_itw.json`,
per ogni voce l'elenco dei soli paragrafi non di formula, nell'ordine (`python3 tools/costruisci_dati.py -r` segnala i conteggi sbagliati).

## Dati dell'Atto 1 già ricavati
Personaggi pregenerati (Manuale cap. 8): 
- Yerael: Alf, Moonshield, Arcane Academy; FOR1 AGI2 INT3 CAR3; MOB6 D4 PF6; B00 B03 B04 B08 B10 B15 PP17; Spellbook, Blessed Charm; 1 brill
- Borvik: Dwerg, Barbarian, Midlands Citizen; 4/2/2/1; MOB4 D4 PF8; B00 B02 B04 B07 B12 PP07; Death Whistle, Fancy Poulaines; 3 brill
- Kaida: Human, Hunter, Vagabond (+1 Skill fra Pathfinding, Resilience, Survival); 2/3/2/2; MOB6 D4 PF6; B00 B01 B04 B07 B10 B15 PP01; Reliable Boots, Prayer Bell; 1 brill
- Oruhn: Bolgrim, Druid, Orphanage; 3/1/2/2; MOB6 D6 PF8; B00 B02 B06 B07 B10 B15 PP05; Stone of Nivar, Moon Pendant; 1 brill
- Malah: Blank, Mage, Midlands Aristocrat; 2/2/3/2; MOB6 D6 PF6; B00 B01 B06 B07 B10 B15 PP11; Heirloom, Orb; 2 brill
Tutti hanno Club / Staff Sling (Club: Mischia, +1 danno; Staff Sling: Distanza).
Parole chiave dei segnalini: Alf (Elder, Subterranean); Dwerg (Small, Subterranean); Bolgrim (Large, Wild); Blank (Large); Human (nessuna);
Moonshield (Battle Magic, Leadership, Warfare); Barbarian (Athletics, Close Combat, Marksmanship); Hunter (Marksmanship, Nature, Vigilance);
Druid (Battle Magic, Nature, Survival); Mage (Arcana, Battle Magic, Support Magic); Arcane Academy (Arcana, Cityborn, Investigation);
Midlands Citizen (Artistry, Cityborn, Midlands); Vagabond (Rural, Stealth, Wild); Orphanage (Clergy, Lore, Rural); Midlands Aristocrat (Diplomacy, Midlands, Noble).

Carte di base: B00 Bash (FOR contro Difficoltà del Nemico, 1+: danni = successi, richiede Mischia, R1); B15 Shoot (AGI, R2+, richiede Distanza);
B01 Endurance (FOR, previene successi danni o 1 Terrore), B02 Exceptional (successi+1 e 1 Terrore), B03 Limited (1 danno o 1 Terrore);
B04 Dodge (AGI, -1 dado con Armatura, 1+: previene 3), B05 Nimble (5), B06 Clumsy (2+: previene 3); reazioni difensive: 1 Fato per ricaricarle in qualsiasi momento;
B07 Combat Insight (supporto 1 dado), B08 Crucial (2 dadi), B09 Minor (1 dado, solo tiri di Reazione);
B10 Command (CAR 8, +1 dado Leadership, 2+: segnalino bianco a un Personaggio non attivato entro R4, fine attivazione), B11 Inspiring (qualsiasi distanza), B12 Pitiful (R1); non si ricarica senza 1 Fato.

Scheda 1 (inseguimento). «Muovi il Nemico»: se il Pericolo è su uno spazio con segnalino, scarta il segnalino; altrimenti D8: 1-5 spazio adiacente con triangolo
più vicino alla Porta, 6-8 spazio adiacente con cerchio più vicino alla Porta; se arriva alla Porta: voce 65.
Triangolo: Rooftops, Town Walls, Market Stalls, River, Bridge, Tollhouse, Town Gate. Cerchio: Main Street, Plaza, Stables, Crossroads, Town Gate.
Adiacenze: House-Cattle Pens, House-Dark Alleyways, Cattle Pens-Rooftops, Cattle Pens-Market Stalls, Cattle Pens-Main Street, Dark Alleyways-Main Street,
Dark Alleyways-River, Main Street-Market Stalls, Main Street-Crossroads, Market Stalls-Rooftops, Market Stalls-Plaza, Rooftops-Town Walls, Rooftops-Stables,
Plaza-Crossroads, Plaza-Stables, Plaza-Tollhouse, Crossroads-River, Crossroads-Bridge, Crossroads-Tollhouse, River-Bridge, Bridge-Tollhouse,
Tollhouse-Town Gate, Stables-Town Gate, Stables-Town Walls, Town Walls-Town Gate (da ricontrollare sull'immagine).

Scheda 2 (combattimento, griglia 6x6, colonna e riga da 0, origine in alto a sinistra; nell'immagine 1500 px la griglia va da x 390 a 1240 e da y 315 a 1130).
Caselle chiuse (ostacoli, doppia linea): (1,3) (1,4) (4,3). Assassino: (2,0). Melmosi nell'ordine 1-6: (2,1) (5,3) (3,1) (1,2) (5,2) (5,1).
Partenza del Gruppo ed evocazioni (triangoli): (2,3) (3,3) (3,4) (4,4) (1,5) (2,5). Vittoria: voce 75. Sconfitta: voce 78.
Divinum Blast (una volta per attivazione): INT e DIV, Difficoltà 10; 2+: (DIV+1) danni Divinum a 1 Nemico a qualsiasi distanza e 1 Terrore; fallimento: metà DIV danni e 1 Terrore.
Nemici: Assassino Misterioso (Élite, PF 6 per Personaggio, Difficoltà 9; carte A02 poi A03), Melmosi (Gregari, 1 PF, Difficoltà 6; carta A01), Rally EC01 se i Personaggi sono 4 o più.
A01: muove 2 verso il più vicino; attacco in mischia adiacente, 3 danni. A02: si allontana di 2; attacco a distanza al più vicino, (metà Personaggi + 2) danni, +2 contro Large, Difficoltà 7; evoca 1 Melmoso sul triangolo libero più vicino all'Assassino.
A03: si allontana di 4; stesso attacco a Difficoltà 9; evoca 1 Melmoso. Sacchetto: 1 doppio per Personaggio, 2 bianchi, 2 neri.
Effetti del Terrore (al 4° Terrore, D12 +4 per Trauma): 1-2 cura 2, -3 PF; 3-4 cura 2, -2 brill; 5-6 cura 3, 1 carta Azione nella Sacca; 7-8 cura 3, -2 Fato; 9-12 cura 4, Trauma;
13-14 cura 3, -6 PF; 15-16 cura 4, 1 Oggetto Mano nella Sacca; 17-18 cura 4, 2 carte nella Sacca; 19-20 cura 4, Trauma, scarta tutto il Fato; 21+ morte.

## Da fare
Progetto Godot 4.7 (tavolo 3D con sagome in piedi, Storybook, tiri, combattimento, salvataggi Firebase radice `evershade/campagne`), traduzione dell'Atto 1, prove, build web, scheda ludoteca.

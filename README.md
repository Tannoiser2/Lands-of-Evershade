# Lands of Evershade — versione digitale (in lavorazione)

Strumenti per preparare il materiale del modulo Tabletop Simulator di *Lands of Evershade*.
Testi e immagini del gioco originale non sono in questo repository: restano nella cartella del gioco sul computer.

## Strumenti (`tools/`)
- `estrai_libro.py`: legge uno Storybook in PDF e produce le righe con stili e icone vettoriali riconosciute.
- `paragrafi_libro.py`: raggruppa le righe in voci e paragrafi con una marcatura compatta (tiri, esiti, segni, parole chiave).
- `glossario.py`: glossario inglese-italiano di parole chiave, luoghi e termini di gioco.
- `traduci.py`: traduce in italiano le righe di regole (tiri, scelte, spostamenti, segni) in una forma che il gioco sa interpretare.
- `costruisci_dati.py`: unisce voci e traduzioni nei dati del gioco.
- `manifest.py`, `estrai_dev.py`: elencano e ritagliano carte, Schede, sagome e segnalini dal file `.ttsmod`.

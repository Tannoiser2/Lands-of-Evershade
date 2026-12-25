# Testi italiani delle carte. 'I' = icona originale (nell'ordine di lettura); *testo* = corsivo.
# Terminologia dalla bozza del Regolamento: Azione Offensiva, Reazione Difensiva, Previene, Tira per, CH, PM, Sé.
SCURO = (62, 34, 18)
def tab(*r, col=None): return {"tab": list(r), **({"tab_col": col} if col else {})}
DIF = tab("Reazione", "Difensiva", col=SCURO)
SUP_R = tab("Reazione di", "Supporto", col=SCURO)
OFF = tab("Azione", "Offensiva")
SUP_A = tab("Azione di", "Supporto")
ATT = ["*Attacco*"]
def attacco(titolo, req, corpo, destra, **k):
    return {"titolo": titolo, "sub": ["*Attacco*", req], **OFF, "destra": destra, "corpo": corpo, **k}
def difesa(titolo, corpo, **k):
    return {"titolo": titolo, "sub": ["Contro *Attacco*"], **DIF, "destra": ["Sé"], "corpo": corpo, **k}
def comando(titolo, destra, **k):
    return {"titolo": titolo, **SUP_A, "destra": destra, "y_corpo": 147,
            "size": 25, "pitch": 26,
            "corpo": [{"t": ["Tira per CAR", "I", ","], "h": 29},
                      {"t": ["+1 dado: *Comando*,"], "h": 37},
                      {"t": ["I", ": Piazza un segnalino Attivazione bianco dalla riserva su un Personaggio non ancora Attivato in questo Round. Termina la tua Attivazione, poi Attiva quel Personaggio."], "dx": 26, "ind": 26}], **k}
def tira(stat): return {"t": ["Tira per " + stat, "I", ","], "h": 40}
SPECS = {
 "B00": attacco("Colpo", "Richiede *Mischia*", [tira("FOR"), {"t": ["I", ": Infligge ", "I", "I", "."], "dx": 28, "ind": 28}], ["1 in R1"]),
 "B14": attacco("Colpo Possente", "Richiede *Mischia*", [tira("FOR"), {"t": ["I", ": Infligge (", "I", "+1) ", "I", " ignorando AGI ", "I", "."], "dx": 28, "ind": 28, "h": 30}], ["1 in R1"]),
 "B15": attacco("Tiro", "Richiede *Distanza*", [tira("AGI"), {"t": ["I", ": Infligge ", "I", "I", "."], "dx": 28, "ind": 28}], ["1 in R2+"]),
 "B16": attacco("Tiro Possente", "Richiede *Distanza*", [tira("FOR o AGI"), {"t": ["I", ": Infligge (", "I", "+2) ", "I", "."], "dx": 28, "ind": 28}], ["1 in R2+"]),
 "B01": difesa("Resistenza", [tira("FOR"), {"t": ["I", ": Previene ", "I", "I", " o 1", "I", "."], "dx": 28, "ind": 28}]),
 "B02": difesa("Resistenza Eccezionale", [tira("FOR"), {"t": ["I", ": Previene (", "I", "+1) ", "I", " e 1", "I", "."], "dx": 28, "ind": 28}]),
 "B03": difesa("Resistenza Limitata", [tira("FOR"), {"t": ["I", ": Previene 1", "I", " o 1", "I", "."], "dx": 28, "ind": 28}]),
 "B04": difesa("Schivata", [{"t": ["Tira per AGI", "I", ", –1 dado: *Armatura*,"], "h": 40}, {"t": ["I", ": Previene 3", "I", "."], "dx": 28, "ind": 28}]),
 "B05": difesa("Schivata Agile", [{"t": ["Tira per AGI", "I", ", –1 dado: *Armatura*,"], "h": 40}, {"t": ["I", ": Previene 5", "I", "."], "dx": 28, "ind": 28}]),
 "B06": difesa("Schivata Goffa", [{"t": ["Tira per AGI", "I", ", –1 dado: *Armatura*,"], "h": 40}, {"t": ["I", ": Previene 3", "I", "."], "dx": 28, "ind": 28}]),
 "B07": {"titolo": "Intuito in Combattimento", "sub": ["Durante un Tiro"], **SUP_R, "destra": ["PM", "in qualsiasi", "raggio"], "ydestra": 127, "corpo": [{"t": ["Supporta con 1 dado."]}]},
 "B08": {"titolo": "Intuito Cruciale", "sub": ["Durante un Tiro"], **SUP_R, "destra": ["PM", "in qualsiasi", "raggio"], "ydestra": 127, "corpo": [{"t": ["Supporta con 2 dadi."]}]},
 "B09": {"titolo": "Intuito Minore", "sub": ["Durante un Tiro di Reazione"], **SUP_R, "destra": ["PM", "in qualsiasi", "raggio"], "ydestra": 127, "corpo": [{"t": ["Supporta con 1 dado."]}]},
 "B10": comando("Comando", ["PG in R4"], ydestra=127),
 "B11": comando("Comando Ispiratore", ["PG", "in qualsiasi", "raggio"], ydestra=127, tab_c=(38, 192), tab_z=(10, 104, 66, 262)),
 "B12": comando("Comando Pietoso", ["PG in R1"], ydestra=127),
}

SPECS["DIV"] = {"scala": 560 / 492, "titolo": "Esplosione di Divinum", "cx": 275, "ytit": 46, "sub": ["*Divinum, Incantesimo*", "Una volta per Attivazione"], "sub_step": 27,
    **OFF, "tab_c": (42, 158), "tab_max": 104, "tab_z": (8, 100, 80, 228), "destra": ["1 in qualsiasi", "raggio"], "xdestra": 486, "ydestra": 118,
    "corpo_z": (100, 128, 546, 292), "icone_man": [[345,133,375,161],[150,169,217,199],[285,172,312,197],[443,173,469,196],[328,198,355,225],[150,234,217,264],[278,236,305,263],[313,239,338,261],[457,235,484,262]], "x_corpo": 124, "y_corpo": 165, "size": 25, "pitch": 28,
    "corpo": [{"t": ["Tira per INT e DIV", "I", ","], "h": 35},
              {"t": ["I", " Infligge (", "I", "+1) *Divinum* ", "I", "."], "dx": 24, "ind": 24, "h": 30},
              {"t": ["Ottieni 1", "I", ","], "dx": 50, "h": 40},
              {"t": ["I", " Infligge ", "I", " ", "I", ". Ottieni 1", "I", "."], "dx": 24, "ind": 24}]}

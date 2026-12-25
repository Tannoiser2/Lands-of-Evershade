"""Testi italiani di carte e Fogli di Song of Luada per sol_it.py. {DAN} ecc. = icone; *corsivo*."""
from sol_it import ORO, CR, BRUNO, NERO, ARA, BI, BRONZO
SPECS = {}
def carta(id, y, fine, titolo, sub, *par, righe=1, s=28, yt=None):
    ht = 42 * righe + 6
    b = [{"r": (18, y, 625, y + ht), "p": [t.upper() for t in titolo.split("|")], "s": 38, "f": "t", "col": ORO, "gap": 0, "passo": 1.1, "mk": 21, "soglia": 20},
         {"r": (30, y + ht + 2, 613, y + ht + 40), "p": ["*" + sub + "*"], "s": 27, "mk": 21, "m": [(30, y + ht - 2, 613, min(fine, y + ht + 60))]}]
    if par: b.append({"r": (26, y + ht + 46, 617, fine), "p": list(par), "s": s, "v": "m", "m": [(26, y + ht + 46, 617, fine + (12 if fine == 556 else 0))]})
    SPECS[id] = {"b": b}
HP, AMB = 732, 884
NS = "non si può Spingere né Tirare."
carta("E01", 622, HP, "Radici", "Gregario, Piccolo")
carta("E02", 438, HP, "Lurelight", "Élite, Grande", "L’{SCU} del *Lurelight* si riduce di 1 per ogni segnalino su questa carta.", "Il *Lurelight* " + NS)
carta("E03", 330, AMB, "Morsa della Natura", "Ambiente", "Se c’è un segnalino su questa carta: toglietelo e tirate un D8. Se il segnalino Tempo è su *Sole* il risultato si riduce di 2, altrimenti aumenta di 2:", "1-5 – Risolvete l’Attivazione delle *Radici*", "6-10 – Risolvete l’Attivazione del *Lurelight*", "Altrimenti: mettete un segnalino su questa carta e fate apparire 1 *Radice* in R1 da ogni spazio {CAS}.")
carta("E04", 290, HP, "Servitori", "Automa, Gregario", "All’inizio dell’Attivazione dei *Servitori*:", "Se almeno un *Servitore* è in uno spazio {T1}, {T2}, {T3} o {T4}: scartate tutti i *Servitori* dal Foglio e fatene apparire 4 negli spazi {TRI} vuoti con il numero più alto.", "Altrimenti scartate tutti i *Servitori* dal Foglio e fatene apparire 4 negli spazi {TRI} vuoti con il numero più basso.", s=26)
carta("E05", 398, HP, "Macchinatore|della Forgia", "Automa, Élite", "Il *Macchinatore* ottiene 5 {SCU} per ogni segnalino su questa carta.", "Il *Macchinatore* " + NS, righe=2)
carta("E06", 236, AMB, "Statica Arcana", "Attacco, Ambiente, Incantesimo", "1. Se non ci sono segnalini Spazio Pericoloso o Vuoto negli spazi {CER}: muovete tutti quelli negli spazi {ROM} di 1 spazio in senso orario.", "Altrimenti: muovete tutti quelli negli spazi {CER} di 1 spazio in senso orario.", "2. Mettete un segnalino su questa carta.", "3. Bersaglio: tutti i Membri del Gruppo, a qualsiasi raggio. Infligge {DAN} pari ai segnalini su questa carta {P8}.", s=27)
carta("E07", 396, HP, "Vestigiali Terrificanti", "Gregario, Piccolo, Vestigiale", "Se tutti i *Vestigiali* ({MEZ}+2) sono *Sotto il Vetro*, risolvete l’Attivazione del *Demone del Divinum* invece di questa.", "Questa carta non si può girare.", "Resistenza *Distanza*, *Incantesimo*: +3 {SCU}.")
carta("E08", 266, HP, "Vestigiali Carichi", "Gregario, Piccolo, Vestigiale", "Se tutti i *Vestigiali* ({MEZ}+2) sono *Sotto il Vetro*, risolvete (se possibile) l’Attivazione del *Demone del Divinum* invece di questa.", "Questa carta non si può girare.", "Quando sconfiggete un *Vestigiale* tirate un D4: il *Seme del Vuoto* perde altrettanti PF.", "Resistenza *Distanza*, *Incantesimo*: +3 {SCU}.")
carta("E09", 314, HP, "Demone del Divinum", "Boss, Demoniaco, Grande", "Se il *Demone* è *Sotto il Vetro*, risolvete l’Attivazione dei *Vestigiali* invece di questa.", "Quando il *Demone* subisce {DAN}, risolvete *Spostamento del Demone*.", "Debolezza *Tuono*, *Fuoco*: +3 {DAN}.", "Resistenza *Divinum*: –3 {DAN}.")
carta("E10", 210, HP, "Demone del Divinum|Risorto", "Élite, Demoniaco, Grande", "Se il *Demone* è *Sotto il Vetro*, risolvete l’Attivazione dei *Vestigiali* invece di questa.", "Quando il *Demone* subisce {DAN}, risolvete *Spostamento del Demone*.", "Quando il *Demone Risorto* è sconfitto, andate a 307.", "Debolezza *Fuoco*, *Tuono*: +3 {DAN}.", "Resistenza *Divinum*: –3 {DAN}.", righe=2)
carta("E11", 356, HP, "Seme del Vuoto", "Boss, Piccolo", "Il *Seme del Vuoto* " + NS, "Quando il *Demone Risorto* è *Sotto il Vetro*, l’{SCU} del *Seme* si riduce di 5.", "Debolezza *Oscurità*: +4 {DAN}.", "Resistenza *Divinum*: –4 {DAN}.")
carta("E12", 230, HP, "Blorc", "Gregario, Piccolo", "I *Blorc* ignorano i danni da Schianto.", "Sono rappresentati dai segnalini Effetto Nemico. Non possono entrare negli spazi occupati dai Membri del Gruppo, né attraversarli, e viceversa.", "Quando un *Blorc* è sconfitto, girate il suo segnalino sul lato {GET}. Se era già girato, scartatelo.")
carta("E13", 396, HP, "Capo dei Blorc", "Élite", "All’inizio della sua Attivazione: bersaglio tutti i Membri del Gruppo in R1. Spinge di 1.", "Debolezza *Incantesimo*: +2 {DAN}.", "Resistenza *Mischia*: –2 {DAN}.")
carta("E14", 496, AMB, "Influsso del Seme del Vuoto", "Ambiente", "Se c’è almeno 1 *Blorc* sul Foglio, risolvete l’Attivazione dei *Blorc*.", "Altrimenti tirate un D6 e fate apparire 1 *Blorc* nello spazio {CER} con quel numero. Se è occupato, scegliete il successivo più alto.")
carta("E15", 624, HP, "Scudi della Luna", "Gregario")
carta("E16", 532, HP, "Squadra di Eroi", "Élite", "A ogni Attivazione della *Squadra di Eroi* risolvete due carte Attivazione Nemico.")
carta("E16_r", 444, AMB, "Infermeria Improvvisata", "Ambiente", "Su questa carta ci sono al massimo 4 segnalini Effetto Nemico.", "Se c’è un segnalino sulla carta, gli eroi curano 10{BAN}+30 PF (–10 per ogni segnalino Effetto Nemico sulla carta). Poi andate a 882.", "Altrimenti mettete un segnalino su questa carta.")
LD = ("Gli spazi qui sotto corrispondono a quelli della *Zona del Dracolich* e indicano dove può colpire:",)
carta("E17", 280, 556, "Dracolich", "Boss, Grande", "Il *Dracolich* " + NS, *LD)
carta("E18", 610, AMB, "Abbraccio del Divinum", "Ambiente", "Scegliete un Personaggio. Ottiene 1{TER} e risolve la sua Attivazione seguendo tutte le regole.")
carta("E19", 566, AMB, "Infusione di Divinum", "Ambiente", "Infligge {BAN} {DAN} al *Dracolich* per ogni Personaggio a Terra. Poi Stabilizzate tutti i Personaggi, a qualsiasi raggio.")
carta("E20", 618, HP, "Cultisti", "Gregario")
carta("E21", 478, HP, "Guardiano del Rituale", "Élite, Demoniaco", "Debolezza *Luce*: +3 {DAN}.", "Resistenza *Oscurità*, *Divinum*: +3 {SCU}.")
carta("E22", 484, HP, "Sacerdotessa|degli Scudi della Luna", "Élite", "Debolezza *Oscurità*: +3 {DAN}.", "Resistenza *Luce*, *Divinum*: +3 {SCU}.", righe=2)
SPECS["E22"]["b"][0]["m"] = [(18, 518, 625, 572)]; SPECS["E22"]["b"][1]["m"] = [(200, 578, 430, 616)]; SPECS["E22"]["b"][2]["m"] = [(26, 630, 617, 732)]
carta("E23", 270, 556, "Dracolich", "Boss, Grande", "Il *Dracolich* " + NS, "Ottiene +1 {SCU} per ogni *Altare* attivo.", *LD)
carta("E24", 392, AMB, "Avanzamento del Rituale", "Ambiente", "1. Il tracciato *Rituale* avanza di 1.", "2. Se c’è un *Cultista* in R1 da un *Altare* attivo, il *Rituale* avanza di 1.", "3. Se c’è un *Cultista* in R1 da un *Altare* spezzato, mettete un segnalino su quell’*Altare*.", "4. Se sul Foglio ci sono {BAN} *Cultisti* o meno, fatene apparire 1 nello spazio {CER} con il numero più basso. Ripetete finché i *Cultisti* sono {BAN}+1.", s=26)
carta("E25", 624, HP, "Fanteria Pesante", "Gregario")
carta("E26", 410, AMB, "Catapulta", "Ambiente", "Tirate un D6.", "Se il risultato è 6, andate a 736.", "Altrimenti il bersaglio è lo spazio {CER} con quel numero (se c’è già un segnalino Spazio Vuoto, ritirate). Mettete lì un segnalino Spazio Vuoto e infliggete 5 {DAN} {P12} a chiunque sia in quello spazio.")
carta("E27", 402, HP, "Campione degli|Scudi della Luna", "Élite", "La *Fanteria Pesante* in R2 dal *Campione* ha {PEN} aumentata di 2.", "Il *Campione* ha +4 {SCU} se c’è *Fanteria Pesante* in R2 da lui.", righe=2)
SPECS["E27"]["b"][0]["m"] = [(18, 402, 625, 452)]; SPECS["E27"]["b"][1]["m"] = [(200, 460, 440, 500)]; SPECS["E27"]["b"][2]["m"] = [(26, 504, 617, 732)]
carta("E28", 492, HP, "Gigante Marcio", "Élite, Demoniaco, Grande", "Fine dell’Attivazione del *Gigante Marcio*: se c’è *Marciume Fioco* in R2 da lui, cura 5 PF.")
carta("E29", 624, HP, "Arcimago di Whitewell", "Élite")
carta("E30", 584, HP, "Tiratore delle|Terre di Confine", "Élite", righe=2)
SPECS["E30"]["b"][0]["m"] = [(18, 624, 625, 672)]; SPECS["E30"]["b"][1]["m"] = [(200, 676, 440, 716)]
carta("E31", 506, AMB, "Salva Alleata", "Attacco, Ambiente, Distanza", "Infligge 5 {DAN} {P10}, ignorando 5 {SCU}, a tutti nello spazio con il segnalino Effetto Nemico e in R1 da esso. Il Personaggio con il CAR più alto sposta il segnalino fino a 6 spazi.")

def alleato(id, titolo, sub, st, st1, perde, az, azs, ragg, tipo, corpo):
    S_ = lambda r, p, s, **k: {"r": r, "p": p, "s": s, "scuro": True, "mk": 31, "col": NERO, "al": "l", **k}
    b = [S_((14, 6, 630, 50), [titolo.upper()], 34, f="t", col=BRONZO, m=[(8, 6, 560, 50)]), S_((14, 50, 630, 78), ["*" + sub + "*"], 22, m=[(8, 50, 530, 80)]),
         S_((12, 236, 188, 258), [st1], 19, f="t", passo=1.05), {"r": (70, 340, 184, 368), "p": [perde], "s": 21, "f": "t", "col": BI, "passo": 1.2},
         S_((170, 535, 480, 570), [az.upper()], 26, f="t", col=BRONZO, al="c", m=[(170, 535, 476, 570)]), S_((478, 612, 582, 638), [ragg], 20, al="c"),
         S_((164, 638, 578, 775), corpo, 25, m=[(150, 638, 580, 775)]), {"r": (64, 622, 124, 750), "p": ["Azione", tipo], "s": 20, "gap": 0, "ruota": 1, "col": BI, "v": "m", "mk": 25}]
    if azs: b.append(S_((170, 570, 480, 596), ["*" + azs + "*"], 21, al="c", m=[(170, 570, 476, 596)]))
    if st: b.append(S_((12, 202, 130, 236), [st], 36, f="t", passo=1.05))
    SPECS[id] = {"b": b}
OK1 = "{@191,674,253,704}"
alleato("O02", "Arcimago di Whitewell", "Alf, Arcano, Distanza, Sapere, Tempra", "", "1 FOR, AGI, CAR", "PERDE 2 PF", "Dardi di Ghiaccio", "Attacco, Incantesimo", "2 in R2+", "Offensiva",
    ["Tira per INT e DIV {P10},", (OK1 + ": infligge {@313,673,343,705} {DAN} *Ghiaccio* ignorando 3 {SCU}.", {"dx": 1, "cont": 2.8})])
alleato("O03", "Gigante Marcio", "Atletica, Demoniaco, Grande, Marciume Fioco, Mischia", "6 FOR", "1 AGI, INT, CAR", "PERDE 0 PF", "Fendente Brutale", "Attacco", "1 in R1", "Offensiva",
    ["Tira per FOR {PEN},", (OK1.replace("191", "193").replace("253", "255") + ": infligge ({@323,675,353,705}+3) {DAN}. Poi infligge {@323,675,353,705} {DAN} a tutti in R1 dal *Gigante*.", {"dx": 1, "cont": 2.8})])
SPECS["O03"]["b"].append({"r": (228, 284, 600, 482), "p": [("FURIA INCONTROLLATA", {"f": "t", "col": ORO, "k": .95}), "Alla fine dell’Attivazione del *Gigante* tirate un D6:", "1-4 – Si muove di 4 verso l’*Élite* più vicino.", "5-6 – Si muove di 6 verso il *Gregario* più vicino."], "s": 23, "al": "l", "m": [(222, 284, 580, 484)]})
alleato("O04", "Tiratore delle Terre di Confine", "Alf, Distanza, Furtività, Selvaggio, Sopravvivenza", "", "1 FOR, INT, CAR", "PERDE 2 PF", "Pioggia di Frecce", "Attacco", "1 in R2+", "Offensiva",
    ["Tira per AGI e DIV {P10},", (OK1.replace("191", "193").replace("253", "255") + ": infligge {@322,675,352,705} {DAN}. Poi infligge 2 {DAN} a {@299,702,329,733} altri Nemici in R2 dal bersaglio.", {"dx": 1, "cont": 2.8})])
alleato("O05", "Campione degli Scudi", "Clero, Comando, Divinum, Dwerg, Mischia, Tempra", "5 CAR", "1 FOR, AGI, INT", "PERDE 2 PF", "Guida Illuminata", "", "Sé", "di Supporto",
    ["Tira per CAR {P10},", (OK1.replace("191", "193").replace("253", "255") + ": girate questa carta e mettete {@496,675,528,705} segnalini su di essa.", {"dx": 1, "cont": 2.8})])
SPECS["C01"] = {"b": [{"r": (185, 12, 455, 106), "p": ["SKEEV,", "LA CUSTODE", "CURIOSA"], "s": 27, "f": "t", "col": BI, "gap": 0, "passo": 1.15, "ombra": 1, "mk": 25}, {"r": (500, 24, 632, 50), "p": ["Fino a 1 PG"], "s": 21, "col": BI, "mk": 25},
    {"r": (312, 378, 370, 406), "p": ["Parla"], "s": 24, "col": BI, "al": "l", "grasso": .3, "mk": 25}, {"r": (260, 410, 380, 438), "p": ["Andate a 840."], "s": 21, "col": BI, "mk": 25}]}

# ---------- Fogli ----------
BLU = (92, 128, 208); VER = (112, 158, 84); ARR = (214, 112, 74); GRI = (190, 190, 200)
def T(r, *t, s=27, **k): return {"r": r, "p": list(t), "s": s, "f": "t", "col": ORO, "gap": 0, "passo": 1.1, "mk": 41, "soglia": 20, "v": "m", **k}
def TS(cx, cy, w, h, *t, s=11.5, **k): return T((cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2), *t, s=s, **k)
def L(cx, cy, w, h, *t, s=14, piu=0, **k):
    """etichetta di un luogo: cancella w x h, scrive (anche un po' piu' largo)"""
    return {"r": (cx - w / 2 - piu, cy - h / 2 - 1, cx + w / 2 + piu, cy + h / 2 + 3), "m": [(cx - w / 2, cy - h / 2, cx + w / 2, cy + h / 2)], "p": list(t), "s": s, "col": BI, "gap": 0, "passo": 1.08, "ombra": 3, "grasso": .7, "mk": 21, "soglia": 22, "v": "m", **k}
def R(r, *p, s=11.6, **k): return {"r": r, "p": list(p), "s": s, "al": "l", "passo": 1.2, "gap": .22, "grasso": .2, **k}
def O(r, *p, s=11.5, tit=True): return {"r": r, "p": ([("OBIETTIVO", {"f": "t", "k": 1.05})] if tit else []) + list(p), "s": s, "col": BRUNO, "scuro": True, "v": "m", "gap": .2, "passo": 1.2}
def H1(t): return (t, {"f": "t", "col": ORO, "k": 1.12, "gap": .35})
def H2(t): return (t, {"f": "t", "col": ORO, "k": .9, "gap": .05})
def AZ(t, req=""): return ("{FRE} " + req + t, {"f": "t", "col": ORO, "k": .9, "gap": .05})
def N(*v): return tuple(x / 1600 * 961 for x in v)
def foglio(n, *b, ref=961): SPECS["scheda%d" % n] = {"ref": ref, "b": list(b)}
RIPOSO = "Mettete il *Foglio Accampamento* nella parte destra del Tracciato della Storia e risolvetelo."

foglio(201,
    L(100, 152, 128, 18, "Belvedere di Moonveil", piu=6), L(278, 138, 90, 18, "Giungla Fitta"), L(634, 159, 86, 32, "Bosco", "Carnivoro"), L(750, 182, 106, 18, "Nuovo Monastero", piu=6),
    L(447, 259, 106, 18, "Santuario di Luada"), L(447, 276, 90, 14, "*Benedetto, Saggezza*", s=11.5, col=CR), L(777, 290, 98, 18, "Bosco Infestato"), L(68, 338, 92, 18, "Altopiano Infestato", piu=4), L(68, 355, 50, 14, "*Tuono*", s=11.5, col=CR),
    L(270, 327, 128, 18, "Affluente di Moonveil"), L(596, 327, 100, 18, "Vecchio Monastero", piu=4), L(357, 430, 84, 18, "Ponte di Corda"), L(474, 427, 74, 34, "Altopiano", "Scivoloso"), L(86, 444, 112, 18, "Ossario sulla Scogliera", piu=8),
    L(792, 452, 136, 18, "Strana Macchina"), L(239, 484, 78, 34, "Acque Stagnanti", "di Moonveil", piu=8), L(583, 490, 106, 18, "Borgo sulla Cima"), L(495, 594, 94, 18, "Campi a Terrazze", piu=4), L(302, 619, 100, 18, "Diga di Moonveil"), L(82, 630, 86, 18, "Bosco Umido"), L(621, 637, 98, 18, "Porta dei Dwergen"),
    O((782, 598, 932, 664), "Raggiungete il Nuovo Monastero prima della Stagione delle Tempeste."),
    R((20, 722, 240, 954), H1("AZIONI DEL FOGLIO"), H2("EVENTI SPECIALI"), "Se il segnalino dei *Giorni* è in una casella con un numero di voce non potete fare nuove Azioni: quando dovreste farne una, andate a quella voce.", "", AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", "", AZ("RIPOSATE"), RIPOSO + " Il Tempo avanza di 2. Fate un’Azione del Foglio 1.", "", AZ("ASPETTATE"), "Il Tempo avanza di 1. Fate un’Azione del Foglio 1."),
    R((253, 744, 480, 940), AZ("VIAGGIATE"), "Il Tempo avanza di 1. Muovete il Gruppo di 1. Poi:", ("• Se il Tempo è su *Pioggia* e siete in uno spazio basso: *le piogge torrenziali allagano la zona*. Ogni Personaggio perde 1 PF.", {"dx": 1, "cont": .8}), ("• Se il Tempo è su *Tempesta* e siete in uno spazio alto: *i fulmini colpiscono le cime*. Ogni Personaggio subisce 3 {DAN} da *Tuono* e 1{TER}.", {"dx": 1, "cont": .8}), ("• Altrimenti non succede nulla. Fate un’Azione del Foglio 1.", {"dx": 1, "cont": .8})),
    T((526, 806, 720, 825), "TRACCIATO DEI GIORNI", s=13, al="l", m=[(526, 806, 640, 825)]),
    O((798, 850, 930, 932), "Quando il Tempo arriva alla casella 8, il segnalino dei *Giorni* avanza.", tit=False, s=12))

P9 = "{@223,1428,250,1456}"
foglio(202, T((340, 10, 712, 44), "AGGUATO DEL LURELIGHT"),
    O((790, 382, 936, 452), "Sconfiggete il Lurelight.", "Vittoria: andate a 42.", "Sconfitta: andate a 49."),
    R((796, 494, 948, 652), H1("REGOLE SPECIALI"), H2("FOGLIAME CARNIVORO"), "Le *Radici* si mettono solo in spazi vuoti, non Pericolosi e senza {CAS}. Se non ce ne sono, la *Radice* non si mette.", "Se finite il Movimento in uno spazio con una *Radice*, scartatela dal Foglio.", s=11.5),
    R((45, 709, 452, 838), H1("DIVORATO!"), "Quando siete *Divorati*, mettete un segnalino nella prima casella del tracciato *Divorato!* e il vostro Personaggio nello spazio indicato. Ottenete 1{TER}.", "Se il segnalino arriva in fondo al tracciato, o i vostri PF scendono a 0, siete Eliminati dal Combattimento.", "Invece di attivarsi normalmente, chi è nello spazio *Divorato!*:", ("1. Fa avanzare di 1 il tracciato *Divorato!*", {"dx": .8}), ("2. Ottiene 1{TER} e perde 1 PF.", {"dx": .8}), ("3. Esegue 2 delle Azioni elencate, anche la stessa due volte:", {"dx": .8}), s=11.2),
    R((45, 846, 468, 942), AZ("LIBERARSI"), "Tirate per FOR o AGI " + P9 + ", +1 dado: ogni Membro del Gruppo in R2 dal *Lurelight*, +1 dado: ogni {TER} sul Foglio,", ("{@97,1475,149,1501}: Mettete il Personaggio in R1 dal *Lurelight*, ignorando spazi Pericolosi e *Radici*. Togliete il segnalino dal tracciato e finite l’Attivazione. Non siete più *Divorati*.", {"dx": 1, "cont": 3}), ("{@97,1538,147,1565}: Il tracciato *Divorato!* avanza di 1.", {"dx": 1, "cont": 3}), s=11.2),
    T((604, 714, 720, 738), "DIVORATO!", s=16, al="l", col=BLU), 
    R((490, 846, 905, 930), AZ("INDAGARE A FONDO"), "Tirate per AGI o INT " + P9 + ", +1 dado: *Tempra*, *Piccolo*, *Sopravvivenza*,", ("{@836,1453,885,1479}: Andate alla voce indicata in uno spazio {CAS} senza {TER}.", {"dx": 1, "cont": 3}), "", AZ("SCAVARE A FONDO", "(se è disponibile la carta SoL R05) "), "Risolvete la carta Azione R05. Tirate 2 dadi in più e ignorate i requisiti della carta.", s=11.2))

def tabella(cx, ys, righe, h=True):
    b = [TS(cx[0], 741, 84, 22, "TERRENO", s=13)]
    if len(cx) == 3: b.append(TS(cx[1], 741, 84, 42, "NUMERO", "DI SPAZI", s=13))
    b.append(TS(cx[-1], 741, 70, 22, "BONUS", s=13))
    for y, (t, col, *v) in zip(ys, righe):
        b.append({**TS(cx[0], y, 112, 34, *t, s=11.5), "col": col})
        for x, q in zip(cx[1:], v): b.append({**TS(x, y, 80, 18, q, s=11.5), "col": BI})
    return b
foglio(203, T((235, 12, 628, 46), "SEGUENDO IL CANTO"), L(535, 242, 30, 14, "*Città*", s=12), L(457, 288, 66, 15, "*Covo degli Schiavisti*", s=12, piu=18), L(612, 377, 40, 15, "*Tracce*", s=12), L(612, 464, 30, 14, "*Città*", s=12),
    O((742, 520, 916, 574), "Attraversate il paese e scoprite dov’è nascosto il Seme del Vuoto."), T((800, 628, 880, 652), "RIPOSO", s=14, al="l"),
    *tabella((133, 245, 358), (782, 822, 863, 904), [(["PIANURE"], BI, "2 SPAZI", "+2 SPAZI"), (["VIE D’ACQUA"], BLU, "2 SPAZI", "+2 SPAZI"), (["BOSCHI"], VER, "1 SPAZIO", "+1 SPAZIO"), (["COLLINE", "E MONTAGNE"], ARR, "1 SPAZIO", "+1 SPAZIO")]),
    R((501, 723, 775, 846), H1("AZIONI DEL FOGLIO"), AZ("ESPLORATE"), "Andate a 120.", "", AZ("RIPOSATE", "(se non c’è un segnalino *Riposo*) ".replace("*", "")), "Mettete un segnalino nella casella *Riposo*. " + RIPOSO + " Fate un’Azione del Foglio 3.", s=11.2),
    R((501, 850, 744, 946), AZ("VIAGGIATE"), "Scegliete uno spazio adiacente al Gruppo. Attraversate il suo tipo di terreno per il numero di spazi indicato nella tabella. Il Tempo avanza di 1. Fate un’Azione del Foglio 3.", s=11.2),
    O((812, 850, 922, 930), "Prima di ogni Azione: se il Tempo ha superato la *4ª Settimana*, andate a 127.", tit=False, s=12))

foglio(205, T((160, 2, 780, 38), "ANTICO SOTTERRANEO", s=34, m=[(160, 0, 780, 32)]), L(470, 58, 120, 44, "*Profondità*", s=24, col=CR), T((1755, 2, 2370, 38), "ANTICO SOTTERRANEO", s=34, m=[(1755, 0, 2370, 34)]), L(2068, 60, 130, 44, "*Profondità*", s=24, col=CR),
    *[{**L(x + 52, 1396, 112, 26, "LEVA %d" % (i + 1), s=21), "f": "t", "grasso": 0} for i, x in enumerate((57, 270, 480, 692, 898))], L(1158, 359, 76, 26, "*Benedetto*", s=22, col=CR, piu=14),
    O((2612, 852, 2797, 962), "Raggiungete il cuore del sotterraneo e trovate la Scheggia.", s=20), ref=2800)
SPECS["scheda205"]["b"][-1]["m"] = [(2606, 850, 2800, 942)]; SPECS["scheda205"]["b"][-1]["r"] = (2612, 848, 2797, 944); SPECS["scheda205"]["b"][-1]["s"] = 18

CARTINA = {"scuro": True, "mk": 25, "col": NERO, "grasso": 0}
foglio(206, T((340, 14, 722, 50), "SALA DI MANUTENZIONE"), L(122, 790, 46, 22, "Pilastro", piu=6),
    R((48, 858, 288, 918), H1("AZIONI DEL FOGLIO"), AZ("INTERAGIRE"), "Andate alla voce indicata nel vostro spazio o in uno adiacente."),
    O((750, 844, 942, 918), "Sconfiggete il Macchinatore della Forgia.", "Vittoria: andate a 353.", "Sconfitta: andate a 359."),
    {**T(N(690, 1311, 900, 1353), "RESISTERE ALLO", "SPOSTAMENTO", s=11), **CARTINA, "col": BRONZO}, R(N(690, 1354, 900, 1375), "Una volta per Attivazione Nemica", s=9, al="c", **CARTINA), R(N(912, 1368, 958, 1387), "Sé", s=9, al="c", **CARTINA),
    R(N(683, 1388, 940, 1480), "Tirate per FOR o AGI {@824,1388,846,1409},", "+1 dado: *Atletica*, *Tempra*,", ("{@702,1434,744,1455}: Ignorate l’effetto della Spinta o del Tiro.", {"dx": 1, "cont": 2.6}), s=10.5, **CARTINA),
    R(N(610, 1370, 650, 1464), "Reazione", "di Supporto", s=8.6, al="c", ruota=1, v="m", **{**CARTINA, "gap": 0}))
foglio(207, T((370, 16, 684, 52), "DIO CORROTTO"), O((788, 94, 938, 170), "Sconfiggete il Boss.", "Vittoria: andate a 316.", "Sconfitta: andate a 321."),
    T((800, 204, 926, 240), "SOTTO", "IL VETRO", s=14), R((805, 243, 926, 318), "Se in questo spazio ci sono {MEZ}+2 *Vestigiali*, risolvete lo *Spostamento del Demone*.", m=[(805, 243, 926, 304)]),
    T((792, 549, 945, 570), "INTUIZIONE", s=13, al="l", m=[(792, 549, 928, 570)]), R((794, 628, 946, 678), "Tutti i Nemici in questo Combattimento hanno {@1370,1073,1395,1097} ridotta di 2 per ogni segno *Intuizione*."),
    R((510, 724, 942, 936), H1("REGOLE SPECIALI"), H2("REGOLE DEI VESTIGIALI"), "Quando sconfiggete un *Vestigiale*, toglietelo dal Foglio e mettetelo *Sotto il Vetro*.", "", H2("SPOSTAMENTO DEL DEMONE"), "Tirate un D6 e mettete il *Demone* in:", "1-2 – spazio {@897,1365,921,1389}.", "3-4 – spazio {@897,1393,921,1417}.", "5-6 – spazio {@897,1421,921,1445}.", "Chi si trova negli spazi in cui andrebbe messo il *Demone* viene Spinto nello spazio vuoto più vicino e subisce 2{TER}. Poi mettete il *Demone*.", "Regola {@857,1500,874,1527}: quando un Nemico entra o viene messo in uno spazio con {@857,1500,874,1527}, il suo movimento finisce. Andate alla voce indicata.", s=11.4),
    {**T(N(440, 1272, 620, 1300), "INDAGARE", s=12), **CARTINA, "col": BRONZO}, R(N(436, 1301, 625, 1338), "Richiede il Personaggio", "in uno spazio {CAS}", s=9.4, al="c", **{**CARTINA, "gap": 0}), R(N(650, 1330, 696, 1350), "Sé", s=9, al="c", **CARTINA),
    R(N(420, 1351, 660, 1470), "Tirate per INT {P10}, +2 dadi: {@597,1353,633,1372},", "+1 dado: *Splendore*, *Divinum*, *Indagine*, *Sapere*,", ("{@438,1419,480,1438}: Andate a 309,", {"dx": 1, "cont": 2.6}), ("{@438,1445,480,1464}: Ottenete 2{TER}. Andate a 309.", {"dx": 1, "cont": 2.6}), s=10.2, **CARTINA),
    R(N(346, 1340, 388, 1424), "Azione", "di Supporto", s=8.6, al="c", ruota=1, v="m", col=BI, gap=0, mk=25))

foglio(208, T((225, 12, 622, 46), "VIAGGIO VERSO VEILKEEP"), L(210, 126, 60, 32, "Albero", "Intatto"), L(210, 150, 46, 14, "*Saggezza*", s=11.5, col=CR, piu=6), L(133, 175, 66, 32, "Altopiano", "Infranto"), L(369, 123, 76, 32, "Insediamento", "Raso al Suolo", piu=6), L(601, 187, 92, 18, "Sotterraneo"),
    L(445, 273, 78, 34, "Accampamento", "Abbandonato", piu=8), L(324, 240, 58, 16, "*Luce del Sole*", s=13, piu=12), L(318, 507, 58, 16, "*Luce del Sole*", s=13, piu=12), L(290, 353, 92, 34, "Città di", "Shimmerpass"), L(525, 393, 58, 34, "Locanda della", "Via del Sale", piu=14),
    L(133, 440, 56, 32, "Villaggio", "Infestato"), L(601, 541, 72, 18, "Relitto"), L(289, 623, 74, 32, "Villa Mezza", "Svanita"), L(447, 623, 64, 32, "Rovine della", "Città Portuale", piu=12),
    T((735, 190, 898, 212), "CACCIA ALL’UOMO", s=14), T((735, 315, 898, 336), "PERICOLO IGNOTO", s=14), O((736, 462, 922, 514), "Trovate un ingresso per Veilkeep nell’Altopiano Infranto."), T((845, 568, 920, 590), "RIPOSO", s=14, al="l", m=[(855, 568, 910, 590)]),
    *tabella((153, 265, 379), (780, 821, 862, 903), [(["PIANURE"], BI, "2 SPAZI", "+2 SPAZI"), (["STRADE", "E VIE D’ACQUA"], BLU, "3 SPAZI", "+3 SPAZI"), (["BOSCHI"], VER, "1 SPAZIO", "+2 SPAZI"), (["COLLINE", "E FONDALI"], ARR, "1 SPAZIO", "+1 SPAZIO")]),
    T((570, 655, 760, 676), "AZIONI DEL FOGLIO", s=13, al="l"),
    R((571, 680, 734, 922), AZ("RIPOSATE", "(al massimo 2 segnalini Riposo) "), "Mettete un segnalino in una casella *Riposo*. " + RIPOSO + " Fate un’Azione del Foglio 8.", "", AZ("ESPLORATE"), "*Se il vostro spazio NON è accanto alla Luce del Sole:* andate alla voce indicata nel vostro spazio.", "*Se è accanto alla Luce del Sole:* mettete 2 segnalini nello spazio *Pericolo Ignoto*. Tirate un D8 e aggiungete il numero di quei segnalini. Con 9 o più andate a 449, altrimenti alla voce del vostro spazio.", s=10.6),
    R((744, 680, 912, 800), AZ("VIAGGIATE"), "Scegliete uno spazio adiacente al Gruppo. Attraversate il suo tipo di terreno per il numero di spazi indicato nella tabella. Poi il Tempo avanza di 1. Fate un’Azione del Foglio 8.", s=10.6),
    O((808, 846, 918, 926), "Prima di ogni Azione: se il Tempo ha superato la *4ª Settimana*, andate a 470.", tit=False, s=12))
foglio(209, T((285, 14, 780, 48), "BLORC DELLE CASCATE GEMELLE"),
    R((62, 798, 464, 922), H1("REGOLE SPECIALI"), H2("SPAZI SOLEGGIATI"), "Gli spazi luminosi negli angoli del Foglio sono *Soleggiati*.", "Quando cominciate l’Attivazione in uno spazio *Soleggiato*:", ("• Se avete metà dei PF massimi o meno, ottenete la Condizione *Sbiancato dal Sole*. Se l’avete già, ottenete invece una *Ferita*.", {"dx": 1, "cont": .8}), ("• Se avete più di metà dei PF massimi, perdete 4 PF.", {"dx": 1, "cont": .8})),
    R((768, 748, 948, 808), H1("AZIONI DEL FOGLIO"), AZ("INTERAGIRE"), "Andate alla voce indicata nel vostro spazio."), O((768, 846, 938, 922), "Sconfiggete il Capo dei Blorc.", "Vittoria: andate a 456.", "Sconfitta: andate a 466."))
foglio(210, T((300, 12, 570, 44), "TRATTATIVE"), L(433, 57, 34, 18, "*Città*", s=15), L(562, 188, 36, 18, "Mastio", piu=6), L(705, 244, 44, 18, "Corte"), L(637, 329, 38, 18, "Cripta", piu=4), L(418, 387, 52, 18, "Giardino", piu=4), L(237, 407, 66, 18, "Dintorni"),
    T((20, 314, 148, 336), "TENSIONE", s=14), T((782, 355, 904, 389), "TERRE DI", "CONFINE", s=13), T((466, 478, 592, 512), "TERRE DI", "MEZZO", s=13), T((690, 483, 816, 514), "SCUDI", "DELLA LUNA", s=13), T((80, 591, 206, 624), "MENTE", "SOVRANA", s=13), T((74, 510, 132, 530), "RIPOSO", s=12, m=[(80, 510, 126, 530)]),
    R((21, 724, 205, 916), H1("AZIONI DEL FOGLIO"), AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", "", AZ("SPOSTATEVI"), "Muovetevi in qualsiasi spazio. Scegliete di nuovo.", "", AZ("RIPOSATE", "(se non c’è un segnalino Riposo) "), "Mettete un segnalino nella casella *Riposo*. " + RIPOSO + " Scegliete di nuovo."),
    T((440, 683, 702, 702), "TRACCIATO DELLA FIDUCIA", s=13), R((400, 703, 745, 733), "Quando ottenete la Fiducia di una fazione muovete il segnalino a destra. Quando la perdete, a sinistra.", al="c", gap=0),
    *[{**T((308, y - 10, 430, y + 11), t, s=11.5, al="l"), "col": BI} for y, t in ((766, "TERRE DI MEZZO"), (808, "TERRE DI CONFINE"), (850, "SCUDI DELLA LUNA"), (892, "MENTE SOVRANA"))],
    O((764, 716, 932, 782), "Ottenete la fiducia delle fazioni che assediano Veilkeep, per evitare la battaglia."), O((798, 866, 932, 902), "Quando il Tempo arriva su *Evento*, andate a 690.", tit=False, s=12))
foglio(213, T((310, 10, 642, 42), "SULLE SUE TRACCE"), L(606, 111, 64, 15, "*Covo degli Schiavisti*", s=12, piu=14), L(529, 154, 36, 15, "*Tracce*", s=12, piu=4), L(449, 296, 24, 14, "*Città*", s=12, piu=4), L(606, 286, 72, 48, "Monastero", "di Weeping", "Heart"),
    O((748, 508, 908, 548), "Raggiungete la Madre Superiora."), T((808, 600, 880, 622), "RIPOSO", s=14, al="l", m=[(808, 600, 862, 622)]),
    *[{**b, "r": (b["r"][0], b["r"][1] - 11, b["r"][2], b["r"][3] - 11)} if i < 2 else b for i, b in enumerate(tabella((147, 259), (770, 811, 852, 893, 933), [(["PIANURE"], BI, "+2 SPAZI"), (["STRADE", "E VIE D’ACQUA"], BLU, "+2 SPAZI"), (["BOSCHI"], VER, "+1 SPAZIO"), (["COLLINE", "E MONTAGNE"], ARR, "+1 SPAZIO"), (["MARE"], (96, 176, 160))]))],
    R((415, 697, 918, 830), H1("AZIONI DEL FOGLIO"), AZ("ESPLORATE"), "Andate a 500.", "", AZ("VIAGGIATE"), "Scegliete uno spazio adiacente al Gruppo che non sia *Mare*. Attraversate il suo tipo di terreno fino a 2 spazi (più gli spazi bonus, se segnati). Poi il Tempo avanza di 1. Se il Gruppo è nello spazio 511 o 522, andate a 703. Altrimenti fate un’Azione del Foglio 13."),
    R((415, 838, 742, 940), AZ("NAVIGATE", "(richiede {@815,1402,863,1426} ) "), "Muovetevi di quanti spazi Mare volete. Fate un’Azione del Foglio 13.", "", AZ("RIPOSATE", "(se non c’è un segnalino Riposo) "), "Mettete un segnalino nella casella Riposo. " + RIPOSO + " Fate un’Azione del Foglio 13."),
    O((790, 854, 926, 922), "Prima di ogni Azione: se il Tempo ha superato la *4ª Settimana*, andate a 550.", tit=False, s=12))
foglio(211, T((0, 346, 146, 398), "CAMPO DI", "BATTAGLIA", s=19, col=GRI), {**L(176, 637, 140, 28, "CATAPULTA", s=18), "f": "t", "grasso": 0}, T((1740, 338, 1905, 370), "CRIPTA", s=23),
    {"r": (1640, 606, 2000, 680), "p": [("CRIPTA VIOLATA", {"f": "t", "col": ORO, "k": .9}), "Se il disco è a 0 e c’è almeno 1 Nemico in R1 da uno spazio {ROM}, siete Sconfitti."], "s": 18, "gap": 0, "passo": 1.12, "ombra": 2, "grasso": .4, "mk": 25},
    {"r": (1702, 686, 1938, 776), "p": [("BRECCIA", {"f": "t", "col": ORO, "k": .9}), "Se il Nemico che apre la Breccia è in uno spazio {ROM}: perde 2 PF. Il disco scende di 1."], "s": 18, "gap": 0, "passo": 1.12, "ombra": 2, "grasso": .4, "mk": 25},
    {"r": (2370, 360, 2400, 394), "p": [], "s": 1}, {"r": (2387, 892, 2400, 1046), "p": [], "s": 1}, ref=2400)
foglio(215, T((2070, 160, 2370, 198), "ZONA DEL DRACOLICH", s=24, col=BLU), R((2273, 780, 2400, 943), ("AZIONI", {"f": "t", "col": ORO, "k": 1.2}), ("{FRE} INTERAGIRE", {"f": "t", "col": ORO, "k": .68}), ("{FRE} RIPOSIZIONARSI", {"f": "t", "col": ORO, "k": .68}), s=17), ref=2400)
foglio(217, T((240, 46, 520, 78), "ZONA DEL RITUALE", s=24, col=(226, 146, 84), al="l", m=[(240, 46, 430, 78)]), T((1800, 53, 2085, 88), "ZONA DELLA SCHERMAGLIA", s=22, col=GRI, m=[(1850, 53, 2080, 86)]), T((2110, 262, 2385, 297), "ZONA DEL DRACOLICH", s=22, col=BLU),
    R((2079, 896, 2398, 983), ("REGOLE SPECIALI: ZONE", {"f": "t", "col": ORO, "k": 1.05}), "I {DAN} fra zone diverse sono dimezzati, per difetto.", s=19), ref=2400)

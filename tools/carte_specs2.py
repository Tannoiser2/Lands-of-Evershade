ORO = (196, 156, 88); CR = (234, 222, 192)
def amb(titolo, righe, cx, yt, ys, yb, k, zone):
    L = [{"cx": cx, "y": yt, "tok": [titolo], "font": "CinzelBold", "size": round(28 * k), "col": ORO},
         {"cx": cx, "y": ys, "tok": ["*Ambiente*"], "size": round(21 * k), "col": CR}]
    for i, r in enumerate(righe): L.append({"cx": cx, "y": yb + i * 27.5 * k, "tok": [r], "size": round(23 * k), "col": CR})
    return {"zone": [zone], "linee": L}
G = ["Se ce n'è più di uno,", "Attivali nell'ordine di linea dei Nemici."]
SPECS = {
 "EC01": amb("RADUNO", ["Attiva il Nemico *Gregario*."] + G, 228, 476, 506, 551, 1, (30, 430, 430, 625)),
 "EC02": amb("SPRONE", ["Attiva il Nemico *Élite*."] + G, 228, 476, 506, 551, 1, (30, 430, 430, 625)),
 "EC03": amb("FRENESIA", ["Attiva il Nemico *Boss*."] + G, 321, 672, 712, 770, 1.407, (40, 640, 600, 880)),
 "E01": {"zone": [(30, 435, 430, 510)], "linee": [
     {"cx": 228, "y": 467, "tok": ["ASSASSINO MISTERIOSO"], "font": "CinzelBold", "size": 30, "col": ORO},
     {"cx": 228, "y": 499, "tok": ["*Divinum, Élite*"], "size": 21, "col": CR}]},
 "E02": {"zone": [(30, 435, 430, 510)], "linee": [
     {"cx": 228, "y": 475, "tok": ["MELMOSI"], "font": "CinzelBold", "size": 30, "col": ORO},
     {"cx": 228, "y": 503, "tok": ["*Divinum, Gregario*"], "size": 21, "col": CR}]},
}

def H(y, t, cx=None): return {"cx": cx or 210, "y": y, "tok": [t], "font": "CinzelBold", "size": 23, "col": CR}
def B(y, *t): return {"cx": 210, "y": y, "tok": list(t), "size": 22, "col": CR}
ZA = [(30, 100, 400, 600)]
P = [295, 143, 315, 169]
SPECS["A01"] = {"zone": ZA, "icone": [[295,143,315,169],[282,287,303,313],[210,327,232,345],[242,321,271,348]], "linee": [
    H(127, "1. AVANZA"), B(166, "Muovi di 2 verso", "I", "."),
    H(234, "2. COLPO GOFFO"), B(272, "*Attacco, Mischia*"), B(309, "Bersaglio adiacente", "I", "."), B(342, "Infligge 3", "I", "I", ".")]}
SPECS["A02"] = {"zone": ZA, "icone": [[314,145,334,171],[233,288,253,314],[193,332,211,353],[265,332,287,350],[98,364,120,382],[296,360,325,387],[188,537,215,560]], "linee": [
    H(127, "1. RITIRATA"), B(166, "Muovi di 2 lontano da", "I", "."),
    H(235, "2. SAETTA POTENTE"), B(272, "*Attacco, Distanza, Incantesimo*"), B(309, "Bersaglio", "I", "."), B(347, "Infligge (", "I", "+2)", "I"),
    B(382, "(+2", "I", ": contro *Grande*)", "I", "-2."),
    H(447, "3. EVOCAZIONE"), B(486, "*Incantesimo*"), B(524, "Evoca 1 *Melmoso*"), B(557, "in uno spazio vuoto", "I", "più vicino"), B(590, "all'*Assassino Misterioso*.")]}
SPECS["A03"] = {"zone": ZA, "icone": [[315,140,335,165],[235,285,255,310],[175,329,193,350],[242,328,265,350],[278,323,306,350],[193,501,220,525]], "linee": [
    H(124, "1. RITIRATA"), B(163, "Muovi di 4 lontano da", "I", "."),
    H(230, "2. SAETTA MAGICA"), B(269, "*Attacco, Distanza, Incantesimo*"), B(307, "Bersaglio", "I", "."), B(345, "Infligge (", "I", "+2)", "I", "I", "."),
    H(411, "3. EVOCAZIONE"), B(449, "*Incantesimo*"), B(487, "Evoca 1 *Melmoso*"), B(521, "in uno spazio vuoto", "I", "più vicino"), B(554, "all'*Assassino Misterioso*.")]}

BI = (244, 236, 218)
def Tc(*t, y=36, cx=265): return [{"cx": cx, "y": y + 26 * k, "tok": [r], "font": "CinzelBold", "size": 24, "col": BI} for k, r in enumerate(t)]
def Hd(y, *t, cx=279): return {"cx": cx, "y": y, "tok": list(t), "font": "CinzelBold", "size": 19, "col": BI}
def Bc(y, *t, cx=None, x=None):
    d = {"y": y, "tok": list(t), "size": 20, "col": BI}
    if x: d["x"] = x
    else: d["cx"] = cx or 279
    return d
def UPTO(): return {"x": 418, "y": 41, "tok": ["Fino a", "I", "PG"], "size": 21, "col": BI}
def Sub(y=62): return {"cx": 265, "y": y, "tok": ["*Base*"], "size": 21, "col": BI}
ZH = [(100, 10, 400, 100), (400, 14, 556, 50)]
FL = [475, 20, 494, 44]
SPECS["C07"] = {"zone": [(100, 12, 400, 72), (400, 14, 556, 50), (100, 270, 480, 392)], "soglia": 30, "icone": [FL, [242, 280, 262, 298]], "linee": Tc("RIPARO SEMPLICE") + [Sub(), UPTO(),
    Hd(294, "I", " Cura"), Bc(323, "Tira 1D6 e aggiungi la tua FOR al risultato."),
    Bc(351, "6+ – Scarti 1 Condizione di *Ferita*.", x=130), Bc(378, "1-5 – Non succede nulla.", x=130)]}
SPECS["C01"] = {"zone": ZH + [(100, 225, 500, 392)], "soglia": 30, "icone": [FL, [243, 235, 263, 251], [212, 263, 232, 283], [124, 288, 168, 312], [124, 339, 168, 362], [420, 361, 444, 383]],
  "linee": Tc("INFERMERIA", "IMPROVVISATA") + [Sub(90), UPTO(), Hd(249, "I", " Cura"), Bc(277, "Tira per INT", "I", ", +1 dado: *Medicina*, *Sopravvivenza*,"),
    Bc(304, "I", ": Il Personaggio scelto scarta", x=124), Bc(328, "1 Condizione di *Ferita*,", x=130),
    Bc(355, "I", ": Il Personaggio scelto scarta", x=124), Bc(377, "1 Condizione di *Ferita* e ottiene 1", "I", ".", x=130)]}
SPECS["C10"] = {"zone": [(100, 12, 400, 72), (400, 14, 556, 50), (100, 250, 500, 392)], "soglia": 30, "icone": [FL, [243, 258, 263, 275], [298, 284, 320, 305], [124, 311, 168, 333], [266, 334, 290, 356], [124, 359, 168, 383], [262, 361, 286, 383]],
  "linee": Tc("SANTUARIO VUOTO") + [Sub(), UPTO(), Hd(272, "I", " Prega"), Bc(300, "Tira per INT o CAR", "I", "+1 dado: *Sapere*,"),
    Bc(328, "I", ": Tu e un Personaggio scelto", x=124), Bc(351, "potete curare 1", "I", ",", x=130),
    Bc(377, "I", ": Curi 1", "I", ".", x=124)]}
SPECS["C24"] = {"zone": [(100, 12, 400, 72), (400, 14, 556, 50), (100, 262, 500, 392)], "soglia": 30, "icone": [FL, [232, 273, 251, 291], [175, 338, 194, 356], [302, 364, 326, 386]],
  "linee": Tc("FALÒ") + [Sub(), UPTO(), Hd(287, "I", " Preparati"), Bc(316, "Ottieni 1 Favore ATT a scelta."),
    Hd(352, "I", " Guarda le fiamme"), Bc(380, "Curi 1", "I", ".")]}

def Z(y1=600): return [(30, 100, 400, y1)]
def S2(y, t): return B(y, t)
SPECS["ItW_A04"] = {"zone": Z(), "auto": True, "escludi_y": [(100, 135)], "linee": [H(126, "1. COLPI"), H(156, "SCHIACCIANTI"), B(193, "*Attacco, Mischia*"), B(231, "Bersaglio adiacente", "I", "."),
    B(270, "Infligge (", "I", "+1)", "I", "I", "."), B(307, "Spinge di 2."), H(375, "2. TIRO"), B(413, "*Attacco, Distanza*"),
    B(451, "Bersaglio", "I", "I", "a qualsiasi raggio."), B(488, "Infligge (", "I", "+2)", "I", "I", ".")]}
SPECS["ItW_A05"] = {"zone": Z(315) + [(165, 432, 252, 458)], "auto": True, "escludi_y": [(200, 235)], "linee": [H(127, "1. RITIRATA"), B(166, "Muovi di 4 lontano da", "I", "."),
    H(224, "2. PIOGGIA DI FRECCE"), B(262, "*Attacco, Distanza*"), B(299, "Bersaglio", "I", "a qualsiasi raggio. Infligge", "I", ":"),
    {"cx": 208, "y": 451, "tok": ["Bersaglio"], "size": 19, "col": CR}]}
SPECS["ItW_A06"] = {"zone": Z(), "auto": True, "linee": [H(127, "1. METTITI IN COPERTURA"), B(166, "Bersaglio", "I", ". Muoviti nello spazio"), B(199, "più vicino con Copertura"), B(233, "contro il bersaglio."),
    H(301, "2. TIRO"), B(338, "*Attacco, Distanza*"), B(376, "Bersaglio", "I", "I", "a qualsiasi raggio."), B(414, "Infligge (", "I", "+2)", "I"), B(447, "(+2", "I", ": contro *Grande*)", "I")]}
SPECS["ItW_A07"] = {"zone": Z(), "auto": True, "linee": [H(127, "1. SCATTO"), B(166, "Muovi di 6 verso", "I", "."), H(233, "2. TAGLIO PRECISO"), B(275, "*Attacco, Mischia*"),
    B(313, "Bersaglio adiacente", "I", "."), B(351, "Infligge (", "I", "+2)", "I", "I", "."), H(418, "3. METTITI IN COPERTURA"),
    B(457, "Bersaglio", "I", ". Muoviti nello spazio"), B(491, "più vicino con Copertura"), B(524, "contro il bersaglio.")]}
SPECS["ItW_A08"] = {"zone": Z(315) + [(168, 350, 252, 410), (165, 446, 252, 472)], "auto": True, "escludi_y": [(200, 235)], "linee": [H(128, "1. SCATTO"), B(167, "Muovi di 6 verso", "I", "."),
    H(224, "2. RAFFICA DI LAME"), B(263, "*Attacco, Mischia*"), B(301, "Bersaglio adiacente", "I", ". Infligge", "I", ":"),
    {"cx": 208, "y": 369, "tok": ["Nemico"], "size": 19, "col": CR}, {"cx": 208, "y": 397, "tok": ["Attaccante"], "size": 19, "col": CR},
    {"cx": 208, "y": 465, "tok": ["Bersaglio"], "size": 19, "col": CR}]}
SPECS["ItW_A12"] = {"zone": Z(), "auto": True, "linee": [H(129, "1. AVANZA"), B(168, "Muovi di 3 verso", "I", "."), H(235, "2. TAGLIO GOFFO"), B(274, "*Attacco, Mischia*"),
    B(312, "Bersaglio adiacente", "I", "."), B(349, "Infligge (", "I", "+1)", "I", "I", ".")]}

# --- carte nemici ItW (bande rilevate in automatico) ---
GOLD = (196, 156, 88)
def T(t, k=1): return {"cx": 228 * k, "tok": [t], "font": "CinzelBold", "size": round(30 * k), "col": GOLD, "maxw": 380}
def Sb(t, k=1): return {"cx": 228 * k, "tok": [t], "size": round(21 * k), "col": CR}
def Bn(*t, k=1): return {"cx": 228 * k, "tok": list(t), "size": round(21 * k), "col": CR}
SPECS["ItW_E03"] = {"k": 1, "zone": [(20, 350, 440, 512)], "bande": (20, 350, 440, 512), "auto": True, "izone": [(20, 440, 440, 500)], "linee": [
    T("CANAGLIA"), Sb("*Élite*"), Bn("Debolezza *Fuoco*, *Fulmine*, *Ghiaccio*: +3", "I", "."), Bn("Resistenza *Oscurità*: –3", "I", ".")]}

K = 643 / 457
def Tg(t): return {"cx": 321.5, "tok": [t], "font": "CinzelBold", "size": 42, "col": GOLD, "maxw": 560}
def Sg(t): return {"cx": 321.5, "tok": [t], "size": 29, "col": CR}
def Bg(*t): return {"cx": 321.5, "tok": list(t), "size": 29, "col": CR}
def big(z, linee, iz=None, **k):
    d = {"k": K, "zone": [z], "bande": z, "auto": bool(iz), "linee": linee}
    if iz: d["izone"] = [iz]
    d.update(k); return d
RED = lambda: None
SPECS["ItW_E05"] = {"k": 1, "zone": [(20, 430, 440, 515)], "bande": (20, 430, 440, 515), "linee": [T("SCAGNOZZI"), Sb("*Gregario*")]}
SPECS["ItW_E10"] = {"k": 1, "zone": [(20, 350, 440, 512)], "bande": (20, 350, 440, 512), "auto": True, "izone": [(20, 440, 440, 500)], "linee": [
    T("CAPO DEI FUORILEGGE"), Sb("*Élite*"), Bn("Debolezza *Fuoco*, *Fulmine*, *Ghiaccio*: +3", "I", "."), Bn("Resistenza *Oscurità*: –3", "I", ".")]}
SPECS["ItW_E11"] = {"k": 1, "zone": [(10, 290, 447, 610)], "bande": (10, 290, 447, 610), "auto": True, "izone": [(10, 375, 447, 610)], "linee": [
    T("SALVA DI FRECCE"), Sb("*Attacco, Ambiente, Distanza*"), Bn("Bersaglio: tutti i Membri del Gruppo in R2"), Bn("dal segnalino Effetto Nemico."),
    Bn("Infligge (", "I", "+3)", "I", "I", "."), Bn("Scarta il segnalino Effetto Nemico"), Bn("dalla Scheda."),
    Bn("Bersaglio", "I", "a qualsiasi raggio."), Bn("Piazza il segnalino Effetto Nemico nello"), Bn("spazio vuoto più vicino al bersaglio.")]}
SPECS["ItW_E04"] = big((20, 500, 623, 720), [Tg("MAGO"), Sg("*Élite*"), Bg("Debolezza *Ghiaccio*: +3", "I", "."), Bg("Resistenza *Divinum*: –3", "I", ".")], (20, 610, 623, 720))
SPECS["ItW_E08"] = big((20, 500, 623, 720), [Tg("FIGMENTO DELL'ARCHIVISTA"), Sg("*Boss, Large*"), Bg("Debolezza *Luce*: +3", "I", "."), Bg("Resistenza *Oscurità*: –3", "I", ".")], (20, 610, 623, 720))
SPECS["ItW_E12"] = big((20, 610, 623, 725), [Tg("GUARDIE"), Sg("*Gregario*")])
SPECS["ItW_E13"] = big((20, 610, 623, 725), [Tg("SERVITORI"), Sg("*Gregario*")])
SPECS["ItW_E19"] = big((20, 610, 623, 725), [Tg("DIVLING SOVRACCARICHI"), Sg("*Divinum, Gregario*")])
SPECS["ItW_E06"] = big((10, 490, 633, 880), [Tg("BARILI"), Sg("*Attacco, Ambiente*"), Bg("Piazza un segnalino Spazio Bloccato sul"), Bg("*Barile* di numero più basso senza segnalino."),
    Bg("Questo *Barile* infligge (", "I", "+3)", "I", "I"), Bg("a tutti nel R4 da esso."), Bg("Se tutti i *Barili* hanno un segnalino"), Bg("Spazio Bloccato, gira questa carta.")], (10, 640, 633, 780))
SPECS["ItW_E14"] = big((10, 395, 633, 880), [Tg("TENTATIVI DI CATTURA"), Sg("*Ambiente*"), Bg("Ogni Personaggio con almeno"), Bg("1 Nemico in R1 Tira per FOR o AGI", "I", ","),
    Bg("–1 dado: per ogni Nemico in R1,"), Bg("I", ": Non succede nulla."), Bg("I", ": Sei Eliminato."), Bg("Evoca 1 *Servitore* nello spazio", "I"), Bg("vuoto col numero più alto.")], (10, 450, 633, 880))
SPECS["ItW_E15"] = big((10, 380, 633, 722), [Tg("VALERIUS OLDENBAH"), Sg("*Boss, Divinum*"), Bg("Debolezza *Oscurità*: +3", "I", "."), Bg("Resistenza *Divinum*: –3", "I", "."),
    Bg("Ignora l'effetto degli spazi Pericolosi."), Bg("Può muoversi attraverso gli spazi"), Bg("con i Membri del Gruppo.")], (10, 490, 633, 600))
SPECS["ItW_E16"] = big((10, 565, 633, 880), [Tg("SPINTA DI FORZA"), Sg("*Ambiente*"), Bg("Piazza 1 segnalino su questa carta."), Bg("Bersaglio: tutti i Membri del Gruppo"),
    Bg("a qualsiasi raggio. Spingili a sud"), Bg("di 0 (+1 spazio per segnalino su questa carta).")])
SPECS["ItW_E18"] = big((10, 320, 633, 805), [Tg("VALERIUS SCONFITTO"), Sg("*Boss*"), Bg("NUOVO OBIETTIVO:"), Bg("Attendi che i poteri di *Valerius* si plachino."),
    Bg("Fine del Round:"), Bg("Rimuovi 1 segnalino da questa carta."), Bg("Poi, se non ci sono segnalini"), Bg("su questa carta, vai a 966."),
    Bg("Ignora l'effetto degli spazi Pericolosi."), Bg("Può muoversi attraverso gli spazi"), Bg("con i Membri del Gruppo.")])

SPECS["ItW_E10"]["bas"] = [399, 428, 467, 502]
SPECS["ItW_E11"]["bas"] = [317, 347, 387, 415, 443, 478, 507, 543, 570, 599]
SPECS["ItW_E13"]["bas"] = [666, 708]
SPECS["ItW_E06"]["bas"] = [540, 580, 637, 677, 718, 758, 806, 845]
SPECS["ItW_E18"]["bas"] = [372, 416, 467, 505, 551, 589, 636, 675, 719, 758, 794]
SPECS["ItW_E19"]["bas"] = [670, 711]
SPECS["ItW_E04"]["bas"] = [561, 601, 657, 706]
SPECS["ItW_E08"]["bas"] = [561, 601, 657, 706]
SPECS["ItW_E14"]["bas"] = [449, 490, 546, 586, 627, 675, 723, 805, 845]
SPECS["ItW_E15"]["bas"] = [431, 473, 529, 577, 626, 667, 707]
SPECS["ItW_E16"]["bas"] = [619, 661, 715, 763, 803, 843]
SPECS["ItW_E03"]["bas"] = [397, 427, 467, 501]
SPECS["ItW_C01"] = {"zone": [(170, 10, 400, 96), (440, 20, 556, 52), (230, 325, 420, 392)], "soglia": 30, "icone": [[246, 334, 266, 352]], "linee": [
    {"cx": 280, "y": 34, "tok": ["LIORETH,"], "font": "CinzelBold", "size": 24, "col": BI}, {"cx": 280, "y": 60, "tok": ["L'APPRENDISTA"], "font": "CinzelBold", "size": 24, "col": BI},
    {"cx": 280, "y": 86, "tok": ["FERITA"], "font": "CinzelBold", "size": 24, "col": BI},
    {"x": 432, "y": 40, "tok": ["Fino a 1 PG"], "size": 21, "col": BI},
    Hd(351, "I", " Parla"), Bc(378, "Vai alla voce 250.")]}

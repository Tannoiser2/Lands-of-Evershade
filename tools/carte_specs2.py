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
    H(234, "2. COLPO GOFFO"), B(272, "*Attacco, Melee*"), B(309, "Bersaglio adiacente", "I", "."), B(342, "Infligge 3", "I", "I", ".")]}
SPECS["A02"] = {"zone": ZA, "icone": [[314,145,334,171],[233,288,253,314],[193,332,211,353],[265,332,287,350],[98,364,120,382],[296,360,325,387],[188,537,215,560]], "linee": [
    H(127, "1. RITIRATA"), B(166, "Muovi di 2 lontano da", "I", "."),
    H(235, "2. SAETTA POTENTE"), B(272, "*Attacco, Ranged, Incantesimo*"), B(309, "Bersaglio", "I", "."), B(347, "Infligge (", "I", "+2)", "I"),
    B(382, "(+2", "I", ": contro *Large*)", "I", "-2."),
    H(447, "3. EVOCAZIONE"), B(486, "*Incantesimo*"), B(524, "Evoca 1 *Melmoso*"), B(557, "in uno spazio vuoto", "I", "più vicino"), B(590, "all'*Assassino Misterioso*.")]}
SPECS["A03"] = {"zone": ZA, "icone": [[315,140,335,165],[235,285,255,310],[175,329,193,350],[242,328,265,350],[278,323,306,350],[193,501,220,525]], "linee": [
    H(124, "1. RITIRATA"), B(163, "Muovi di 4 lontano da", "I", "."),
    H(230, "2. SAETTA MAGICA"), B(269, "*Attacco, Ranged, Incantesimo*"), B(307, "Bersaglio", "I", "."), B(345, "Infligge (", "I", "+2)", "I", "I", "."),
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
  "linee": Tc("INFERMERIA", "IMPROVVISATA") + [Sub(90), UPTO(), Hd(249, "I", " Cura"), Bc(277, "Tira per INT", "I", ", +1 dado: *Medicine*, *Survival*,"),
    Bc(304, "I", ": Il Personaggio scelto scarta", x=124), Bc(328, "1 Condizione di *Ferita*,", x=130),
    Bc(355, "I", ": Il Personaggio scelto scarta", x=124), Bc(377, "1 Condizione di *Ferita* e ottiene 1", "I", ".", x=130)]}
SPECS["C10"] = {"zone": [(100, 12, 400, 72), (400, 14, 556, 50), (100, 250, 500, 392)], "soglia": 30, "icone": [FL, [243, 258, 263, 275], [298, 284, 320, 305], [124, 311, 168, 333], [266, 334, 290, 356], [124, 359, 168, 383], [262, 361, 286, 383]],
  "linee": Tc("SANTUARIO VUOTO") + [Sub(), UPTO(), Hd(272, "I", " Prega"), Bc(300, "Tira per INT o CAR", "I", "+1 dado: *Lore*,"),
    Bc(328, "I", ": Tu e un Personaggio scelto", x=124), Bc(351, "potete curare 1", "I", ",", x=130),
    Bc(377, "I", ": Curi 1", "I", ".", x=124)]}
SPECS["C24"] = {"zone": [(100, 12, 400, 72), (400, 14, 556, 50), (100, 262, 500, 392)], "soglia": 30, "icone": [FL, [232, 273, 251, 291], [175, 338, 194, 356], [302, 364, 326, 386]],
  "linee": Tc("FALÒ") + [Sub(), UPTO(), Hd(287, "I", " Preparati"), Bc(316, "Ottieni 1 Favore ATT a scelta."),
    Hd(352, "I", " Guarda le fiamme"), Bc(380, "Curi 1", "I", ".")]}

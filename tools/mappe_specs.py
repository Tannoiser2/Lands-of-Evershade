def L(cx, y, t, s=19, **k): return {"cx": cx, "y": y, "t": t, "s": s, **k}
def M(x0, y0, x1, y1, scuro=False): return ((x0, y0, x1, y1), scuro)
SPECS = {}
SPECS["scheda1"] = {"img": "scheda1", "ref": 1400,
 "maschere": [M(495, 20, 765, 75), M(1190, 186, 1217, 212), M(445, 228, 530, 278), M(85, 282, 180, 330), M(570, 298, 710, 325), M(800, 314, 895, 340), M(1235, 375, 1315, 425),
   M(490, 507, 615, 534), M(690, 507, 825, 534), M(1100, 508, 1190, 535), M(860, 568, 920, 595), M(225, 560, 330, 610), M(685, 687, 795, 714), M(1185, 727, 1295, 754),
   M(330, 777, 392, 805), M(445, 861, 520, 889), M(705, 821, 810, 849), M(32, 1152, 680, 1180), M(60, 1190, 680, 1332), M(1085, 1238, 1335, 1332, True)],
 "icone": [(401, 1262, 421, 1282), (402, 1283, 425, 1306)],
 "testi": [
  L(630, 62, "L'INSEGUIMENTO", 40, font="CinzelBold", col=(196, 156, 88), maxw=360, ombra=False),
  L(1203, 205, "O", 20, col=(206, 168, 100)),
  L(487, 252, "Torre"), L(487, 276, "Campanaria"), L(130, 302, "Casa della"), L(130, 326, "Guarigione"),
  L(638, 318, "Recinti del Bestiame", maxw=170), L(846, 332, "Tetti"), L(1274, 411, "Mura"),
  L(551, 525, "Via Maestra", maxw=112), L(757, 525, "Banchi del Mercato", maxw=135), L(1143, 526, "Stalle"), L(889, 586, "Piazza"),
  L(276, 577, "Vicoli"), L(276, 600, "Bui"), L(739, 705, "Crocevia"), L(1239, 745, "Porta della Città", maxw=108), L(361, 795, "Fiume"),
  L(481, 879, "Ponte"), L(757, 839, "Casa del Dazio", maxw=118),
  {"x": 34, "y": 1173, "t": "REGOLE SPECIALI", "s": 20, "font": "CinzelBold", "col": (232, 200, 140), "ombra": False},
  {"x": 62, "y": 1206, "t": "MUOVI IL NEMICO", "s": 13.5, "font": "CinzelBold", "col": (226, 150, 80), "ombra": False},
  {"x": 62, "y": 1227, "t": "Se il modello Pericolo è in uno spazio con un segnalino, scarta il segnalino.", "s": 14.5, "maxw": 610},
  {"x": 62, "y": 1251, "t": "Se il modello Pericolo è in un qualsiasi altro spazio, tira un D8:", "s": 14.5, "maxw": 610},
  {"x": 62, "y": 1276, "seq": ["1-5 – Muovi il modello Pericolo nello spazio adiacente ", 0, " più vicino alla *Porta della Città*."], "s": 14.5, "maxw": 615},
  {"x": 62, "y": 1299, "seq": ["6-8 – Muovi il modello Pericolo nello spazio adiacente ", 1, " più vicino alla *Porta della Città*."], "s": 14.5, "maxw": 615},
  {"x": 62, "y": 1323, "t": "Poi, se il modello Pericolo ha raggiunto lo spazio *Porta della Città*, vai a 65.", "s": 14.5, "maxw": 610},
  {"cx": 1203, "y": 1255, "t": "OBIETTIVO", "s": 16, "font": "CinzelBold", "col": (70, 50, 32), "ombra": False, "bold": 0},
  {"cx": 1203, "y": 1281, "t": "Cattura l'assassino o impediscigli", "s": 14.5, "col": (70, 50, 32), "ombra": False, "bold": 0, "maxw": 235},
  {"cx": 1203, "y": 1301, "t": "la fuga raggiungendo la", "s": 14.5, "col": (70, 50, 32), "ombra": False, "bold": 0, "maxw": 235},
  {"cx": 1203, "y": 1322, "t": "*Porta della Città*.", "s": 14.5, "col": (70, 50, 32), "ombra": False, "bold": 0, "maxw": 235},
 ]}

SC = (70, 50, 32)
def OBJ(cx, y0, righe, dy=25):
    out = [{"cx": cx, "y": y0, "t": "OBIETTIVO", "s": 16, "font": "CinzelBold", "col": SC, "ombra": False, "bold": 0}]
    for i, r in enumerate(righe): out.append({"cx": cx, "y": y0 + dy * (i + 1), "t": r, "s": 15, "col": SC, "ombra": False, "bold": 0, "maxw": 250})
    return out
SPECS["scheda2"] = {"img": "scheda2", "ref": 1400, "incolla": [("tools/libro/carte_it/DIV.webp", 866, 1600)],
 "maschere": [M(470, 8, 1075, 108), M(72, 170, 97, 194), M(60, 1200, 342, 1312, True)],
 "testi": [L(770, 52, "STRADE DI", 40, font="CinzelBold", col=(196, 156, 88), ombra=False, maxw=420), L(770, 96, "NIGHTBLOOM CROSSING", 40, font="CinzelBold", col=(196, 156, 88), ombra=False, maxw=600),
  L(84, 188, "O", 20, col=(206, 168, 100))] + OBJ(195, 1225, ["Sconfiggi l'*Assassino Misterioso*.", "Vittoria: Vai a 75.", "Sconfitta: Vai a 78."])}

GO = (196, 156, 88); HD = (232, 200, 140); OR = (226, 150, 80)
def R_(x, y, t, s=13.5, **k): return {"x": x, "y": y, "t": t, "s": s, "maxw": k.pop("maxw", 340), **k}
SPECS["scheda3"] = {"img": "scheda3", "ref": 1400,
 "maschere": [M(335, 18, 925, 68), M(1188, 175, 1213, 200), M(900, 208, 995, 256), M(760, 375, 858, 423), M(185, 438, 275, 488), M(490, 459, 585, 509), M(1050, 503, 1165, 553),
   M(65, 590, 175, 640), M(775, 619, 880, 646), M(1155, 748, 1280, 775), M(490, 886, 590, 936), M(700, 980, 792, 1030), M(1000, 1000, 1135, 1028), M(440, 1189, 580, 1240),
   M(35, 120, 300, 142), M(60, 160, 400, 177), M(36, 181, 400, 200), M(60, 214, 400, 232), M(36, 236, 400, 296), M(452, 157, 810, 176), M(425, 180, 810, 200), M(452, 200, 812, 336), M(1040, 1235, 1330, 1310, True)],
 "testi": [L(630, 56, "VIAGGIO VERSO WHITEWELL", 40, font="CinzelBold", col=GO, maxw=560, ombra=False), L(1200, 194, "O", 19, col=(206, 168, 100)),
  L(947, 228, "Basso", 17.5), L(947, 250, "Fiume", 17.5), L(808, 395, "Alto", 17.5), L(808, 417, "Fiume", 17.5), L(229, 459, "Villa in", 17.5), L(229, 482, "Rovina", 17.5),
  L(537, 480, "Villaggio", 17.5), L(537, 503, "sul Lago", 17.5), L(1106, 523, "Locanda Nuova", 17.5, maxw=112), L(1106, 545, "*Taverna*", 14),
  L(120, 611, "Borgo", 17.5), L(120, 634, "Abbandonato", 17.5, maxw=100), L(827, 639, "Crocevia", 17.5), L(1216, 768, "Locanda Decadente", 17.5, maxw=122),
  L(538, 906, "Campo ai Piedi", 17.5, maxw=100), L(538, 929, "dei Monti", 17.5), L(745, 1000, "Terre dei", 17.5), L(745, 1022, "Bolgrim", 17.5), L(1067, 1020, "Vecchia Strada", 17.5, maxw=130),
  L(510, 1209, "Passo della Montagna", 17.5, maxw=140), L(510, 1231, "*Oscurità*", 14),
  {"x": 38, "y": 138, "t": "AZIONI DELLA SCHEDA", "s": 19, "font": "CinzelBold", "col": HD, "ombra": False},
  {"x": 66, "y": 171, "t": "ESPLORA", "s": 13.5, "font": "CinzelBold", "col": OR, "ombra": False},
  R_(38, 192, "Vai alla voce indicata nel tuo spazio.", maxw=360),
  {"x": 66, "y": 226, "t": "RIPOSA", "s": 13.5, "font": "CinzelBold", "col": OR, "ombra": False},
  R_(38, 246, "Avanza il segnalino Tempo di 1. Se il segnalino Tempo", maxw=370), R_(38, 267, "è su *Fine*, vai a 128. Altrimenti, vai a 125", maxw=370), R_(38, 288, "(questo concluderà la tua giornata).", maxw=370),
  {"x": 456, "y": 171, "t": "VIAGGIA", "s": 13.5, "font": "CinzelBold", "col": OR, "ombra": False},
  R_(427, 192, "Muovi il modello Gruppo in uno spazio collegato. Poi:", maxw=375),
  R_(457, 216, "Se c'è un modello Pericolo in questo spazio, vai a 144.", maxw=345), R_(457, 240, "Se c'è un segnalino in questo spazio, scegli di nuovo.", maxw=345),
  R_(457, 264, "Se non c'è nessun segnalino in questo spazio, avanza", maxw=345), R_(457, 285, "il segnalino Tempo di 1. Se il segnalino Tempo è ora", maxw=345), R_(457, 305, "su *Fine*, vai a 128.", maxw=345),
  R_(457, 329, "Vai a 125.", maxw=345)] + OBJ(1183, 1254, ["Raggiungi Whitewell, preferibilmente prima", "che il tempo scada."], 21)}

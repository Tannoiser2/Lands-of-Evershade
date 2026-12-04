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
def OBJ(cx, y0, righe, dy=25, mw=250):
    out = [{"cx": cx, "y": y0, "t": "OBIETTIVO", "s": 16, "font": "CinzelBold", "col": SC, "ombra": False, "bold": 0}]
    for i, r in enumerate(righe): out.append({"cx": cx, "y": y0 + dy * (i + 1), "t": r, "s": 15, "col": SC, "ombra": False, "bold": 0, "maxw": mw})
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

def TIT(t, cx, y, mw=580): return L(cx, y, t, 40, font="CinzelBold", col=GO, maxw=mw, ombra=False)
def W_(x, y): return L(x, y, "O", 19, col=(206, 168, 100))
def base(n, maschere, testi, **k): SPECS[f"scheda{n}"] = {"img": f"scheda{n}", "ref": 1400, "maschere": maschere, "testi": testi, **k}
base(4, [M(480, 18, 1062, 70), M(78, 180, 103, 204), M(45, 1205, 258, 1325, True)],
     [TIT("FUORILEGGE DI BEAR PEAK", 770, 57, 570), W_(90, 198)] + OBJ(152, 1228, ["Sconfiggi tutti i Nemici.", "Vittoria: Vai a 138.", "Sconfitta: Vai a 139."], 24, 195))

def SH(x, y, t, s=19): return {"x": x, "y": y, "t": t, "s": s, "font": "CinzelBold", "col": HD, "ombra": False}
def SB(x, y, t): return {"x": x, "y": y, "t": t, "s": 13.5, "font": "CinzelBold", "col": OR, "ombra": False}
base(5, [M(390, 22, 875, 100), M(1193, 185, 1218, 210), M(495, 296, 572, 344), M(785, 314, 875, 362), M(910, 426, 1068, 452), M(170, 436, 328, 462), M(115, 699, 235, 726), M(1060, 721, 1125, 748),
   M(300, 873, 448, 922), M(655, 941, 810, 968), M(1095, 1030, 1340, 1098, True), M(30, 1198, 300, 1222), M(60, 1236, 300, 1256), M(33, 1255, 330, 1318), M(345, 1236, 600, 1256), M(318, 1255, 600, 1340),
   M(632, 1236, 890, 1256), M(604, 1255, 890, 1280), M(1160, 1250, 1345, 1345, True)],
 [L(630, 62, "CITTÀ DI WHITEWELL", 40, font="CinzelBold", col=GO, maxw=470, ombra=False), L(631, 95, "*Città*", 19), W_(1205, 205),
  L(533, 315, "Mercato", 17.5), L(533, 338, "*Taverna*", 14), L(829, 333, "Villa di", 17.5), L(829, 355, "Cazad", 17.5), L(988, 445, "Area di Raduno", 17.5, maxw=135),
  L(247, 455, "Distretto degli Artigiani", 17.5, maxw=150), L(174, 718, "Magazzini", 17.5), L(1092, 740, "Piazza", 17.5), L(373, 892, "Distretto Squallido", 17.5, maxw=140), L(373, 915, "*Oscurità*", 14),
  L(733, 960, "Manicomio di Dimrot", 17.5, maxw=150),
  SH(35, 1217, "AZIONI DELLA SCHEDA"), SB(64, 1251, "VIAGGIA"), R_(35, 1272, "Avanza il segnalino Tempo di 1.", maxw=270), R_(35, 1293, "Muovi il modello Gruppo di 2", maxw=270), R_(35, 1314, "(+1 spazio: *Cityborn*) e scegli di nuovo.", maxw=270),
  SB(348, 1251, "RIPOSA"), R_(321, 1272, "Piazza la *Scheda Accampamento* nello", maxw=272), R_(321, 1293, "slot destro del Tracciatore della Storia", maxw=272), R_(321, 1314, "e risolvila. Avanza il segnalino Tempo", maxw=272), R_(321, 1335, "di 1 e scegli di nuovo.", maxw=272),
  SB(636, 1251, "ESPLORA"), R_(607, 1272, "Vai alla voce indicata nel tuo spazio.", maxw=265)] +
  OBJ(1212, 1045, ["Preparati e discendi", "nel pozzo."], 21, 270) +
  [L(1260, 1269, "Quando avanzi", 15.5, col=SC, ombra=False, bold=0, maxw=170), L(1260, 1290, "il segnalino Tempo", 15.5, col=SC, ombra=False, bold=0, maxw=170),
   L(1260, 1311, "all'*Alba*,", 15.5, col=SC, ombra=False, bold=0, maxw=170), L(1260, 1333, "vai subito a 700.", 15.5, col=SC, ombra=False, bold=0, maxw=170)])

base(6, [M(600, 18, 945, 70), M(76, 183, 101, 206), M(60, 1232, 345, 1338, True), M(1290, 1148, 1385, 1180), M(1290, 1203, 1385, 1234)],
     [TIT("MAGAZZINO", 770, 59, 300), W_(88, 202), L(1335, 1168, "Barile", 21, maxw=90), L(1323, 1224, "Cassa", 21, maxw=90)] +
     OBJ(201, 1256, ["Sconfiggi il *Mago* e la *Canaglia*.", "Vittoria: Vai a 211.", "Sconfitta: Vai a 212."], 25, 255))

base(7, [M(655, 18, 880, 68), M(70, 182, 95, 206), M(1020, 128, 1210, 155), M(1022, 168, 1075, 186), M(1022, 189, 1370, 252), M(1190, 1232, 1368, 1338, True)],
     [TIT("DISCESA", 766, 58, 300), W_(82, 201), {"x": 1027, "y": 148, "t": "REGOLE SPECIALI", "s": 20, "font": "CinzelBold", "col": HD, "ombra": False},
      {"x": 1027, "y": 183, "t": "CADUTA", "s": 14, "font": "CinzelBold", "col": OR, "ombra": False},
      R_(1027, 204, "Ogni volta che un Membro del Gruppo o un Nemico", maxw=335, s=14.5), R_(1027, 225, "attraversa un bordo rosso o viene piazzato in uno", maxw=335, s=14.5),
      R_(1027, 246, "spazio dietro i bordi, è Eliminato dal Combattimento.", maxw=335, s=14.5)] +
     OBJ(1283, 1254, ["Sconfiggi tutti i Nemici.", "Vittoria: Vai a 362.", "Sconfitta: Vai a 229."], 24.5, 175))

base(8, [M(430, 18, 820, 70), M(570, 70, 680, 100), M(1185, 183, 1210, 207), M(1140, 440, 1305, 470), M(0, 712, 300, 795, True), M(25, 1192, 220, 1218), M(55, 1230, 130, 1250), M(28, 1250, 262, 1335),
         M(316, 1230, 430, 1250), M(288, 1250, 535, 1335), M(578, 1230, 640, 1250), M(552, 1250, 800, 1335), M(1150, 1245, 1360, 1335, True)],
     [TIT("SOTTERRANEO", 622, 58, 380), L(623, 90, "*Oscurità*", 19), W_(1197, 202), SH(1143, 463, "SCOPERTE", 19)] +
     OBJ(150, 740, ["Esplora i corridoi finché", "non trovi una scoperta preziosa."], 21, 255) +
     [SH(27, 1212, "AZIONI DELLA SCHEDA"), SB(55, 1245, "VIAGGIA"),
      R_(27, 1266, "Se non hai *Fuoco*, *Luce*", maxw=250), R_(27, 1287, "o *Sotterraneo*, avanza il segnalino", maxw=250), R_(27, 1308, "Tempo di 1. Poi muovi il modello", maxw=250), R_(27, 1329, "Gruppo in uno spazio adiacente.", maxw=250),
      SB(318, 1245, "VIAGGIO RAPIDO"),
      R_(290, 1266, "Piazza il modello Gruppo in qualsiasi", maxw=245), R_(290, 1287, "spazio con un segnalino. Puoi andare", maxw=245), R_(290, 1308, "alla voce indicata nel tuo spazio.", maxw=245), R_(290, 1329, "Scegli di nuovo.", maxw=245),
      SB(580, 1245, "RIPOSA"),
      R_(552, 1266, "Avanza il segnalino Tempo di 1,", maxw=245), R_(552, 1287, "piazza la *Scheda Accampamento* nello", maxw=245), R_(552, 1308, "slot destro del Tracciatore della Storia,", maxw=245), R_(552, 1329, "risolvila e scegli di nuovo.", maxw=245),
      L(1252, 1263, "Quando avanzi", 15.5, col=SC, ombra=False, bold=0, maxw=170), L(1252, 1284, "il segnalino Tempo", 15.5, col=SC, ombra=False, bold=0, maxw=170),
      L(1252, 1305, "al *Mattino*,", 15.5, col=SC, ombra=False, bold=0, maxw=170), L(1252, 1327, "vai subito a 701.", 15.5, col=SC, ombra=False, bold=0, maxw=170)])

def _lab(cx, y, t, s=19): return L(cx, y, t, s, font="CinzelBold", col=(232, 222, 200), maxw=130 if s > 12 else 44, ombra=s > 12)
_GR = (150, 148, 138)
base(9, [M(670, 12, 910, 62), M(85, 177, 108, 200), M(455, 312, 585, 340), M(462, 470, 578, 498), M(462, 623, 578, 651), M(472, 770, 568, 799),
         M(885, 312, 1008, 340), M(895, 470, 992, 498), M(895, 623, 992, 651),
         M(880, 787, 930, 800), M(880, 845, 930, 858), M(880, 901, 930, 914), M(880, 956, 930, 969), M(1035, 787, 1090, 800), M(1035, 845, 1090, 858), M(1035, 901, 1090, 914), M(1035, 956, 1090, 969),
         M(75, 1068, 300, 1092), M(105, 1105, 260, 1127), M(78, 1128, 320, 1146), M(105, 1160, 360, 1180), M(75, 1182, 410, 1330), M(430, 1103, 790, 1150), M(460, 1150, 780, 1300), M(1100, 1255, 1370, 1335, True)],
     [TIT("IL PORTALE", 790, 50, 230), W_(97, 193),
      _lab(520, 334, "Meditazione"), _lab(519, 492, "Canto"), _lab(519, 645, "Abluzioni"), _lab(519, 793, "Penitenza"),
      _lab(946, 334, "Nutrimento"), _lab(943, 493, "Esercizio"), _lab(943, 646, "Studio"),
      _lab(905, 797, "Meditazione", 7.5), _lab(905, 855, "Canto", 7.5), _lab(905, 911, "Abluzioni", 7.5), _lab(905, 966, "Penitenza", 7.5),
      _lab(1062, 797, "Nutrimento", 7.5), _lab(1060, 855, "Esercizio", 7.5), _lab(1060, 911, "Studio", 7.5), _lab(1060, 966, "Offerta", 7.5),
      SH(78, 1087, "AZIONI DELLA SCHEDA"), SB(107, 1120, "ESCI"), R_(78, 1141, "Scarta questa Scheda e vai a 750.", maxw=300),
      SB(107, 1175, "PROVA UNA NUOVA COMBINAZIONE"),
      R_(78, 1196, "Scegli 3 rilievi diversi da premere dopo", maxw=335), R_(78, 1217, "«Offerta». Usa i 3 numeri accanto a questi", maxw=335),
      R_(78, 1238, "rilievi per formare una combinazione di 3 cifre", maxw=335), R_(78, 1259, "e vai alla voce con quel numero. Se non esiste", maxw=335),
      R_(78, 1280, "tale voce, o non inizia con la parola", maxw=335), R_(78, 1301, "«Corretto!», avanza il segnalino Tempo di 1", maxw=335),
      R_(78, 1322, "e scegli una nuova Azione da questa Scheda.", maxw=335),
      R_(432, 1121, "Se la voce inizia con la parola «Corretto!»,", maxw=345), R_(432, 1142, "continua a leggerla!", maxw=345),
      R_(463, 1166, "Per esempio: se la tua combinazione", maxw=300, col=_GR), R_(463, 1187, "è «Offerta», «Canto», «Esercizio»,", maxw=300, col=_GR),
      R_(463, 1208, "«Studio», la combinazione finale", maxw=300, col=_GR), R_(463, 1229, "è 346 – e dovresti andare alla voce 346.", maxw=300, col=_GR),
      R_(463, 1250, "Tuttavia, questa voce non inizia con", maxw=300, col=_GR), R_(463, 1271, "«Corretto!», il che significa che devi", maxw=300, col=_GR),
      R_(463, 1292, "compiere un'altra Azione da questa Scheda.", maxw=300, col=_GR)] +
     OBJ(1249, 1278, ["Trova la combinazione corretta di 3", "rilievi da premere dopo «Offerta»."], 21, 275))

base(10, [M(655, 12, 880, 55), M(70, 172, 95, 195), M(40, 1215, 255, 1335, True)],
     [TIT("ARCHIVIO", 767, 47, 260), W_(83, 190)] +
     OBJ(148, 1238, ["Sconfiggi il *Boss*.", "Vittoria: Vai a 760.", "Sconfitta: Vai a 768."], 25, 205))

base(11, [M(390, 22, 880, 100), M(1188, 185, 1213, 210),
          M(308, 238, 456, 262), M(333, 264, 434, 284), M(795, 202, 928, 226), M(830, 230, 892, 248), M(538, 300, 608, 324),
          M(725, 318, 802, 342), M(725, 344, 802, 366), M(337, 404, 487, 428), M(865, 380, 940, 404), M(865, 406, 940, 428),
          M(1165, 518, 1255, 542), M(1190, 545, 1230, 565), M(940, 575, 990, 598), M(300, 584, 420, 608), M(100, 603, 198, 628), M(100, 628, 198, 651),
          M(412, 695, 562, 718), M(450, 720, 525, 741), M(648, 766, 790, 790), M(505, 884, 637, 908),
          M(33, 1050, 235, 1075), M(62, 1090, 285, 1108), M(33, 1110, 100, 1130), M(33, 1132, 300, 1215), M(62, 1225, 130, 1248), M(33, 1250, 300, 1310),
          M(333, 1090, 610, 1110), M(360, 1112, 615, 1178), M(360, 1180, 610, 1282), M(333, 1292, 455, 1312),
          M(660, 1090, 780, 1110), M(635, 1112, 925, 1215), M(660, 1217, 925, 1262), M(635, 1265, 925, 1332),
          M(1280, 1068, 1345, 1096), M(1015, 1218, 1340, 1335, True)],
     [TIT("CITTÀ DI WHITEWELL", 630, 62, 470), L(630, 95, "*Città*", 19), W_(1202, 203),
      L(381, 256, "Distretto del Tempio", 17.5, maxw=150), L(383, 278, "*Nivar, Benedetto*", 14), L(860, 221, "Grande Biblioteca", 17.5, maxw=140), L(860, 244, "*Saggezza*", 14),
      L(572, 318, "Mercato", 17.5), L(763, 336, "Villa di", 17.5), L(763, 358, "Cazad", 17.5), L(411, 423, "Distretto degli Artigiani", 17.5, maxw=165),
      L(901, 399, "Area di", 17.5), L(901, 422, "Raduno", 17.5), L(1208, 536, "Centro", 17.5), L(1208, 559, "*Fuoco*", 14), L(962, 592, "Piazza", 17.5),
      L(358, 601, "Magazzini", 17.5), L(148, 624, "Area", 17.5), L(148, 647, "Industriale", 17.5), L(487, 712, "Distretto Squallido", 17.5, maxw=145), L(487, 735, "*Oscurità*", 14),
      L(718, 784, "Manicomio di Dimrot", 17.5, maxw=150), L(570, 902, "Terrazze Fangose", 17.5, maxw=135),
      L(1312, 1090, "RIPOSA", 19, font="CinzelBold", col=HD, ombra=False),
      SH(37, 1070, "AZIONI DELLA SCHEDA"), R_(66, 1103, "(Richiede uno slot *Riposo* vuoto)", col=OR, maxw=240), SB(36, 1124, "RIPOSA"),
      R_(36, 1145, "Piazza un segnalino in uno slot Riposo vuoto.", maxw=265), R_(36, 1166, "Piazza la *Scheda Accampamento* nello slot", maxw=265),
      R_(36, 1187, "destro del Tracciatore della Storia, risolvila", maxw=265), R_(36, 1208, "e scegli di nuovo.", maxw=265),
      SB(66, 1241, "VIAGGIA"), R_(36, 1262, "Muovi il modello Gruppo in uno spazio", maxw=265), R_(36, 1283, "connesso. Se ora sei in uno spazio con un", maxw=265), R_(36, 1304, "modello Pericolo, vai a 432.", maxw=265),
      R_(335, 1102, "Altrimenti, tira un D10 e risolvi:", maxw=275),
      R_(364, 1127, "1-2 – *Dei predoni ti assalgono.*", maxw=245), {"x": 364, "y": 1148, "seq": ["Ogni Personaggio riceve 4", 0], "s": 13.5, "maxw": 245},
      R_(364, 1169, "ridotti dalla sua FOR o AGI.", maxw=245),
      R_(364, 1193, "3-5 – *Vedi scene di carneficina*", maxw=245), R_(364, 1213, "*e caos.* Ogni Personaggio", maxw=245), {"x": 364, "y": 1234, "seq": ["riceve 1", 1, "."], "s": 13.5, "maxw": 245},
      R_(364, 1258, "6-10 – *Le strade sono vuote e*", maxw=245), R_(364, 1278, "*silenziose.* Non succede nulla.", maxw=245), R_(335, 1307, "Scegli di nuovo.", maxw=250),
      SB(666, 1103, "ESPLORA"), R_(637, 1124, "Se non c'è un modello Pericolo sulla Scheda,", maxw=285), R_(637, 1145, "vai alla voce indicata nel tuo spazio.", maxw=285),
      R_(637, 1166, "Altrimenti, tira un D10 e muovi il modello", maxw=285), R_(637, 1187, "Pericolo in uno spazio connesso", maxw=285),
      {"x": 637, "y": 1208, "seq": [2, " con:"], "s": 13.5, "maxw": 285},
      R_(664, 1232, "1-4 – Numero di voce più alto.", maxw=255), R_(664, 1255, "5-10 – Numero di voce più basso.", maxw=255),
      R_(637, 1283, "Se il modello è ora nel tuo spazio,", maxw=285), R_(637, 1304, "vai a 432. Altrimenti, vai alla voce", maxw=285), R_(637, 1325, "indicata nel tuo spazio.", maxw=285)] +
     OBJ(1175, 1238, ["Esplora i luoghi segnati della città", "per sistemare le questioni in sospeso", "e trovare alleati che ti aiutino", "contro Valerius."], 21, 290),
     icone=[(588, 1132, 614, 1156), (436, 1217, 460, 1241), (637, 1192, 656, 1210)])

base(12, [M(540, 8, 720, 52), M(1198, 171, 1222, 192), M(540, 117, 614, 140), M(185, 443, 318, 466), M(522, 443, 618, 466), M(855, 443, 920, 466),
          M(243, 780, 324, 803), M(518, 780, 624, 803), M(826, 780, 904, 803), M(20, 115, 300, 215, True),
          M(15, 1160, 210, 1185), M(46, 1197, 100, 1217), M(15, 1220, 280, 1330), M(322, 1197, 400, 1217), M(291, 1218, 550, 1240),
          M(622, 1160, 805, 1185), M(622, 1197, 785, 1217), M(622, 1218, 925, 1330), M(1160, 1210, 1356, 1335, True)],
     [TIT("PALAZZO", 628, 45, 260), W_(1209, 188), L(576, 132, "Terrazza", 17.5), L(251, 460, "Sala dei Banchetti", 17.5, maxw=135), L(569, 460, "Sala da Ballo", 17.5, maxw=100),
      L(887, 460, "Salotto", 17.5), L(283, 797, "Cucina", 17.5), L(570, 797, "Ingresso", 17.5), L(864, 797, "Biblioteca", 17.5),
      SH(18, 1180, "AZIONI DELLA SCHEDA"), SB(47, 1212, "MUOVI"), R_(18, 1233, "Muovi ogni modello Personaggio in", maxw=250), R_(18, 1254, "qualsiasi spazio.", maxw=250),
      R_(18, 1279, "Poi muovi ogni segnalino di uno spazio", maxw=250), R_(18, 1299, "verso il Personaggio più vicino.", maxw=250), R_(18, 1324, "Scegli di nuovo.", maxw=250),
      SB(323, 1212, "ESPLORA"), R_(293, 1233, "Vai alla voce indicata nel tuo spazio.", maxw=265),
      SH(624, 1180, "REGOLE SPECIALI"), SB(624, 1212, "SERVITORI DEL PALAZZO"),
      R_(624, 1233, "Se dopo aver risolto un'Azione ci sono", maxw=300), R_(624, 1254, "3 o più segnalini in uno spazio con un", maxw=300),
      R_(624, 1275, "Personaggio (2 o più per i Personaggi", maxw=300), R_(624, 1296, "senza *Nobile*), vai a 950.", maxw=300),
      R_(624, 1321, "*Nota:* i segnalini sono i servitori del palazzo.", maxw=305)] +
     OBJ(155, 137, ["Interagisci con gli ospiti ed esplora", "il palazzo finché non compi ciò che", "ti ha condotto qui."], 21, 270) +
     [L(1255, 1229 + i * 19.5, t, 14.5, col=SC, ombra=False, bold=0, maxw=175) for i, t in enumerate(
        ["Se il segnalino Tempo è", "impostato su 0 *Candele*,", "durante i festeggiamenti", "accade qualcosa di inatteso.", "Non puoi compiere nuove", "Azioni. Vai invece a 901."])])

def _c13(x, y, t, s=8, col=(238, 228, 205), **k): return {"x": x, "y": y, "t": t, "s": s, "col": col, "ombra": False, "bold": 0, "maxw": k.pop("maxw", 95), **k}
_D = (50, 38, 26)
base(13, [M(190, 8, 580, 38), M(810, 14, 1220, 44), M(37, 91, 50, 106), M(1293, 94, 1307, 109),
          M(1243, 318, 1370, 336), M(1243, 339, 1372, 351), M(1243, 353, 1372, 377),
          M(1245, 400, 1385, 466, True), M(1312, 503, 1345, 519),
          M(1231, 567, 1334, 581, True), M(1268, 578, 1296, 589, True), M(1333, 590, 1362, 602, True), M(1237, 589, 1362, 668, True)],
     [L(385, 31, "FUGA DAL PALAZZO (SINISTRA)", 27, font="CinzelBold", col=GO, maxw=385, ombra=False),
      L(1015, 36, "FUGA DAL PALAZZO (DESTRA)", 27, font="CinzelBold", col=GO, maxw=395, ombra=False),
      L(43, 103, "O", 11, col=(206, 168, 100)), L(1300, 106, "O", 11, col=(206, 168, 100)),
      {"x": 1244, "y": 331, "t": "REGOLE SPECIALI", "s": 10.5, "font": "CinzelBold", "col": HD, "ombra": False, "maxw": 110},
      {"x": 1244, "y": 347, "t": "APPROCCIO VIOLENTO", "s": 7.5, "font": "CinzelBold", "col": OR, "ombra": False, "maxw": 110},
      _c13(1244, 362, "Quando un Personaggio infligge almeno", 8, maxw=118),
      {"x": 1244, "y": 373, "seq": ["1", 0, " a un Nemico, vai a 963."], "s": 8, "maxw": 118, "col": (238, 228, 205), "ombra": True},
      {"cx": 1298, "y": 410, "t": "OBIETTIVO", "s": 9.5, "font": "CinzelBold", "col": _D, "ombra": False, "bold": 0},
      {"cx": 1298, "y": 421, "t": "Tutti i Membri del Gruppo sono in R1", "s": 8.5, "col": _D, "ombra": False, "bold": 0, "maxw": 118},
      {"x": 1259, "y": 435, "seq": ["da spazi ", 1, " e ", 2, "."], "s": 8.5, "maxw": 90, "col": _D, "ombra": False},
      {"cx": 1298, "y": 447, "t": "Vittoria: Vai a 951.", "s": 8.5, "col": _D, "ombra": False, "bold": 0, "maxw": 100},
      {"cx": 1298, "y": 460, "t": "Sconfitta: Vai a 955.", "s": 8.5, "col": _D, "ombra": False, "bold": 0, "maxw": 100},
      _c13(1315, 515, "Vaso", 9.5, maxw=40),
      {"cx": 1282, "y": 576, "t": "ABBATTI IL VASO", "s": 8, "font": "CinzelBold", "col": (150, 110, 50), "ombra": False, "maxw": 98},
      {"cx": 1282, "y": 585, "t": "*Attacco*", "s": 5.5, "col": _D, "ombra": False, "bold": 0},
      {"cx": 1346, "y": 599, "t": "*Vaso* in R1", "s": 5.5, "col": _D, "ombra": False, "bold": 0, "maxw": 28},
      {"x": 1238, "y": 597, "seq": ["Tira per FOR ", 3, ","], "s": 6.8, "maxw": 60, "col": _D, "ombra": False},
      {"x": 1238, "y": 605, "t": "+1 dado: *Atletica*, *Grande*,", "s": 6.8, "col": _D, "ombra": False, "bold": 0, "maxw": 70},
      {"x": 1245, "y": 617, "seq": [4, ": Piazza un segnalino Spazio"], "s": 6.8, "maxw": 108, "col": _D, "ombra": False},
      {"x": 1266, "y": 625.5, "t": "Bloccato sul *Vaso*. Sconfiggi tutti i", "s": 6.8, "col": _D, "ombra": False, "bold": 0, "maxw": 93},
      {"x": 1266, "y": 633.5, "t": "Nemici nel R1 da quel *Vaso*,", "s": 6.8, "col": _D, "ombra": False, "bold": 0, "maxw": 93},
      {"x": 1245, "y": 646, "seq": [5, ": Piazza un segnalino Spazio"], "s": 6.8, "maxw": 108, "col": _D, "ombra": False},
      {"x": 1266, "y": 654.7, "t": "Bloccato sul *Vaso*. Sconfiggi 1", "s": 6.8, "col": _D, "ombra": False, "bold": 0, "maxw": 93},
      {"x": 1266, "y": 662.5, "t": "Nemico nel R1 da quel *Vaso*.", "s": 6.8, "col": _D, "ombra": False, "bold": 0, "maxw": 93}],
     icone=[(1249, 361, 1259.5, 372), (1272.5, 426, 1285, 438.5), (1328, 424, 1350, 438), (1277, 590, 1285, 599), (1244, 609, 1262.5, 619), (1244, 638.5, 1262.5, 648)])

_C = (238, 228, 205)
base(15, [M(450, 18, 812, 62), M(1195, 180, 1213, 200), M(10, 78, 215, 185, True), M(158, 1110, 340, 1135), M(158, 1148, 235, 1168), M(158, 1172, 560, 1255),
          M(1076, 1139, 1102, 1152, True), M(872, 1090, 1052, 1214, True)],
     [TIT("SALA DEL TRONO", 630, 54, 360), W_(1203, 196), SH(160, 1130, "REGOLE SPECIALI"), SB(160, 1163, "TRONO"),
      R_(160, 1184.5, "Durante il suo Tiro, un Personaggio nel R1 dal", s=14.5, maxw=395),
      {"x": 160, "y": 1206, "seq": ["*Trono* ", 0, " può ottenere 1", 1, " per tirare 2 dadi aggiuntivi."], "s": 14.5, "maxw": 395, "col": _C},
      R_(160, 1229, "Durante il suo Tiro DIV, un Personaggio nel R1 dal", s=14.5, maxw=395),
      {"x": 160, "y": 1251, "seq": ["*Trono* ", 2, " può ottenere 3", 3, " per considerare il suo DIV come D12."], "s": 14.5, "maxw": 395, "col": _C},
      {"cx": 961, "y": 1105, "t": "MANTIENI LA POSIZIONE", "s": 14, "font": "CinzelBold", "col": (150, 110, 50), "ombra": False, "maxw": 142},
      {"cx": 961, "y": 1122, "t": "Quando vieni Spinto", "s": 11, "col": _D, "ombra": False, "bold": 0, "maxw": 112},
      {"cx": 1089, "y": 1149, "t": "*Sé*", "s": 9, "col": _D, "ombra": False, "bold": 0},
      {"x": 872, "y": 1169, "seq": ["Tira per FOR o AGI ", 4, ","], "s": 12, "maxw": 135, "col": _D, "ombra": False},
      {"x": 872, "y": 1186.5, "t": "+1 dado: *Tempra*,", "s": 12, "col": _D, "ombra": False, "bold": 0, "maxw": 135},
      {"x": 887, "y": 1209, "seq": [5, ": Riduci la Spinta di ", 6, "."], "s": 12, "maxw": 160, "col": _D, "ombra": False}] +
     OBJ(115, 98, ["Sconfiggi *Valerius*.", "Vittoria: Vai a 960.", "Sconfitta: Vai a 967."], 25, 195),
     icone=[(242, 1193.5, 262.7, 1209.8), (345, 1191.5, 364.5, 1209.5), (242, 1238.5, 262.7, 1255), (345, 1237.5, 365, 1254.5),
            (992.5, 1157.4, 1009, 1172.4), (887, 1196, 920, 1213), (1027, 1197, 1044, 1213)])

base(14, [M(385, 12, 875, 60), M(1194, 176, 1213, 197), M(625, 232, 730, 274), M(398, 598, 497, 642), M(644, 749, 776, 792),
          M(975, 920, 1345, 1085, True), M(620, 1050, 945, 1125), M(695, 1175, 905, 1200),
          M(33, 1050, 225, 1078), M(60, 1090, 130, 1110), M(32, 1112, 440, 1152), M(60, 1167, 150, 1187), M(32, 1189, 550, 1209),
          M(59, 1224, 470, 1244), M(32, 1245, 560, 1342), M(1160, 1245, 1355, 1315, True)],
     [TIT("IL PALAZZO CHE CROLLA", 630, 50, 490), W_(1203, 192),
      L(677, 246, "Arcimago", 17.5), L(677, 268, "in Difficoltà", 17.5), L(447, 613, "Medico", 17.5), L(447, 636, "Esausto", 17.5),
      L(710, 764, "Guardie", 17.5), L(710, 786, "Sopraffatte", 17.5),
      SH(35, 1071, "AZIONI DELLA SCHEDA"), SB(62, 1104, "MUOVI"),
      R_(34, 1126, "Muovi il modello Gruppo di 2. Avanza il segnalino Tempo di 1", maxw=400), R_(34, 1147, "e scegli di nuovo.", maxw=400),
      SB(62, 1181, "INTERAGISCI"), R_(34, 1203, "Vai alla voce indicata nel tuo spazio o in un bordo adiacente al tuo spazio.", maxw=515),
      R_(61, 1237.5, "(In uno spazio con *Sopravvissuti*)", maxw=190, col=(200, 170, 120)), SB(258, 1237.5, "AIUTA I SOPRAVVISSUTI"),
      {"x": 35, "y": 1256.5, "seq": ["Tira per FOR o CAR ", 0, ", +1 dado: *Fascino*, *Diplomazia*, *Comando*,"], "s": 13.5, "maxw": 505, "col": _C},
      {"x": 52.5, "y": 1284.5, "seq": [1, ": Sposta tutti i *Sopravvissuti* dal tuo spazio alla riserva,"], "s": 13.5, "maxw": 495, "col": _C},
      {"x": 52.5, "y": 1307.5, "seq": [2, ": Sposta tutti i *Sopravvissuti* dal tuo spazio alla riserva. Risolvi ", 3, ","], "s": 13.5, "maxw": 505, "col": _C},
      {"x": 53.7, "y": 1331.5, "seq": [4, ": Avanza il segnalino Tempo di 1."], "s": 13.5, "maxw": 495, "col": _C},
      SH(624, 1072, "REGOLE SPECIALI"), R_(624, 1096, "Quando ti muovi in uno spazio con un segnalino,", maxw=305), R_(624, 1117, "vai a 260.", maxw=305),
      L(798, 1196, "RISERVA DEI SOPRAVVISSUTI", 17, font="CinzelBold", col=HD, ombra=False, maxw=290),
      L(1160, 937, "OBIETTIVO", 16, font="CinzelBold", col=SC, ombra=False, bold=0),
      L(1160, 963, "Salva più *Sopravvissuti* che puoi", 15, col=SC, ombra=False, bold=0, maxw=300), L(1160, 985, "prima che il palazzo crolli.", 15, col=SC, ombra=False, bold=0, maxw=300),
      L(1160, 1009, "Vittoria: se il modello Gruppo è nello", 15, col=SC, ombra=False, bold=0, maxw=300),
      {"x": 1013, "y": 1030, "seq": ["spazio ", 5, " puoi andare a 330 in qualsiasi"], "s": 15, "maxw": 300, "col": SC, "ombra": False},
      L(1160, 1051, "momento (prima di avanzare il segnalino Tempo).", 15, col=SC, ombra=False, bold=0, maxw=300), L(1160, 1075, "Dopo il Tiro, scegli di nuovo.", 15, col=SC, ombra=False, bold=0, maxw=300),
      L(1255, 1266, "Quando il segnalino Tempo", 14.5, col=SC, ombra=False, bold=0, maxw=170), L(1255, 1286, "raggiunge 0 *Candele*,", 14.5, col=SC, ombra=False, bold=0, maxw=170),
      L(1255, 1305, "vai a 265.", 14.5, col=SC, ombra=False, bold=0, maxw=170)],
     icone=[(184.7, 1242.5, 204.6, 1262.7), (52.5, 1269.2, 93, 1288.3), (52.5, 1294.8, 93, 1313.2), (489, 1292, 535, 1312.4), (53.7, 1317, 86, 1336), (1032, 1020, 1052.4, 1033.5)])

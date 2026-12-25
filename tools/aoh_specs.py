"""Testi italiani di Fogli e carte di Ashes of Heavens, e retro delle carte di combattimento comuni, per sol_it.py."""
from sol_it import ORO, CR, BRUNO, NERO, BI, BRONZO
from sol_specs import SPECS, carta, foglio, T, TS, L, R, O, H1, H2, AZ, CARTINA, HP, AMB
def A(id, *a, **k): carta("AoH_" + id, *a, **k)
A("E01", 535, HP, "Femmina di Scavatore", "Boss, Grande", "Debolezza *Distanza*: –2 {PEN}.", "Resistenza *Divinum*, *Incantesimo*: –3 {DAN}.")
A("E02", 500, 816, "Piccoli Scavatori", "Ambiente", "I *Piccoli Scavatori* sono segnalini Effetto Nemico. Possono entrare negli spazi occupati e attraversarli.", "I Membri del Gruppo possono entrare negli spazi con i *Piccoli Scavatori* e attraversarli.")
A("E03", 595, 872, "Altri Scavatori", "Ambiente", "Se sul Foglio ci sono al massimo 7 *Piccoli Scavatori*, fatene apparire {MEZ}+1 negli spazi {TRI} con il numero più basso.")
_A, _B, _C = "{@195,722,231,757}", "{@155,722,191,757}", "{@339,722,375,757}"
A("E04", 446, 866, "Tuffo Rapido", "Ambiente", "Scartate tutti i *Servitori* dal Foglio. Mettete un segnalino su questa carta. Mettete 1 *Servitore* in ogni spazio indicato dal numero di segnalini:", f"1 – {_B}{_A},  2 – {_B}{_C},  3 – {_A}{_C}", "Poi, se su questa carta ci sono 3 segnalini, scartateli.")
A("E05", 451, HP, "Minatori", "Gregario", "I Membri del Gruppo possono attraversare gli spazi con i *Minatori*.", "I *Minatori* possono attraversare gli spazi con altri *Minatori* e con i Membri del Gruppo.")
A("E06", 527, HP, "Sovrintendente", "Automa, Boss, Grande", "Debolezza *Oscurità*, *Tuono*: +3 {DAN}.", "Resistenza *Divinum*, *Luce*: –3 {DAN}.")
A("E07", 712, 818, "Tentacoli|del Sovrintendente", "Ambiente", righe=1)
SPECS["AoH_E07"]["b"][0] = {**SPECS["AoH_E07"]["b"][0], "p": ["TENTACOLI DEL SOVRINTENDENTE"], "s": 31, "v": "m"}
A("E08", 445, HP, "Servitori", "Automa, Gregario", "I *Servitori* ignorano i bordi invalicabili e gli effetti degli spazi Pericolosi.", "Per i bersagli e gli *Attacchi* i *Servitori* considerano i *Minatori* come Membri del Gruppo.")
A("E09", 718, 872, "Scossa", "Ambiente", "L’*Integrità del Tunnel* scende di 2.")
A("E10", 398, HP, "Faderay Ribelle", "Élite, Grande", "Resistenza *Mischia*: +3 {SCU}.", "Debolezza *Ghiaccio*: +3 {DAN}.", "Il *Faderay Ribelle* ignora gli effetti degli spazi Pericolosi e può attraversare gli spazi con i Membri del Gruppo.")
A("E11", 718, 818, "Dorso del Faderay", "Ambiente")
A("E12", 632, HP, "Sgherri Armati", "Gregario")
A("E13", 408, HP, "Combattente Pesante", "Élite", "Se il *Plasmavita* è sconfitto, l’{SCU} del *Combattente Pesante* si riduce di 2 e i suoi *Attacchi in Mischia* infliggono 2 {DAN} in più.", "Il *Combattente Pesante* non si può Spingere.")
A("E14", 405, HP, "Infetti", "Demoniaco, Gregario", "Quando un *Infetto* è sconfitto, mettete un segnalino nel suo spazio.", "Quando qualcuno entra in uno spazio con un segnalino, spostate il segnalino nello spazio vuoto più vicino.")
A("E15", 530, HP, "Plasmavita", "Élite, Demoniaco", "Debolezza *Fuoco*, *Tuono*: +3 {DAN}.", "Resistenza *Oscurità*: –3 {DAN}.")

# ---------- retro delle carte di combattimento (lato scuro) ----------
BLUR = (96, 124, 186); ROS = (206, 62, 54)
for id, nome, tipo in (("B00", "Colpo", 0), ("B14", "Colpo Possente", 0), ("B15", "Tiro", 0), ("B16", "Tiro Possente", 0), ("B01", "Resistenza", 1), ("B02", "Resistenza Eccezionale", 1), ("B03", "Resistenza Limitata", 1), ("B04", "Schivata", 1),
                       ("B05", "Schivata Agile", 1), ("B06", "Schivata Goffa", 1), ("B07", "Intuito in Combattimento", 0), ("B08", "Intuito Cruciale", 0), ("B09", "Intuito Minore", 0), ("B10", "Comando", 2), ("B11", "Comando Ispiratore", 2), ("B12", "Comando Pietoso", 2)):
    b = [{"r": (514, 24, 548, 344), "p": [nome.upper()], "s": 21, "f": "t", "col": (226, 200, 150), "ruota": -1, "v": "m", "gap": 0, "mk": 25}]
    if tipo: b.append({"r": (130, 130, 500, 240), "p": ["In qualsiasi momento:", "paga 1 {FATO} per ricaricare questa carta."] if tipo == 1 else ["Inizio della tua Attivazione:", "ricarica questa carta solo se paghi 1 {FATO}."], "s": 24, "col": BLUR if tipo == 1 else ROS, "v": "m"})
    SPECS[id + "_r"] = {"b": b}

# ---------- Fogli ----------
def X(n, *v):
    k = {105: 1600 / 1200, 109: 2028 / 1200, 111: 1783 / 1200, 113: 3072 / 1800, 116: 2875 / 1800}.get(n, 2048 / 1200)
    return "{@" + ",".join("%d" % round(x * k) for x in v) + "}"
def f(n, *b, ref=1200): foglio(n, *b, ref=ref)
def TT(r, t, **k): return T(r, t, s=k.pop("s", 34), ombra=2, **k)
def LL(cx, cy, w, *t, h=None, **k): return L(cx, cy, w, h or (20 if len(t) == 1 else 40), *t, s=k.pop("s", 17.5), **k)
def LC(cx, cy, w, t, **k): return L(cx, cy + 1, w, 21, "*" + t + "*", s=14.5, col=CR, **k)
def RR(r, *p, s=14.6, **k): return R(r, *p, s=s, **k)
def OO(r, *p, s=15): return O(r, *p, s=s)
def TO(t): return (t, {"f": "t", "k": 1.05, "gap": .3})
PALLA = {"dx": 1, "cont": .8}; ESITO = {"dx": .8, "cont": 2.8}
RIP = "Mettete il *Foglio Accampamento* nella parte destra del Tracciato della Storia e risolvetelo."

f(101, TT((190, 12, 880, 58), "ABBANDONATI NELLE FADELANDS", pieno=9), LC(535, 72, 92, "Fadelands", pieno=9), T((22, 135, 340, 158), "ESPOSIZIONE AL SOLE", s=17, al="l", m=[(18, 135, 180, 158)]), T((1072, 810, 1160, 836), "RIPOSO", s=18, m=[(1080, 810, 1145, 836)]),
  RR((142, 904, 636, 1146), H1("AZIONI DEL FOGLIO"), AZ("RIPOSATE ALL’OMBRA", "(serve una casella Riposo vuota) "), "Se c’è un segnalino nel vostro spazio, scartate tutti i segnalini dal tracciato *Esposizione al Sole*. Mettete un segnalino in una casella *Riposo* vuota. Andate a 11.", "",
     AZ("CERCATE"), "Se nel vostro spazio non ci sono segnalini, aggiungetene 1 al tracciato *Esposizione al Sole*. Andate alla voce indicata nel vostro spazio.", "",
     AZ("AVANZATE STRISCIANDO"), ("1. Ogni Personaggio tira per FOR o AGI {P10} (" + X(101, 423, 1086, 460, 1104) + ": " + X(101, 473, 1087, 491, 1104) + "). Sommate i successi del Gruppo, più uno per ogni Membro con *Splendore*, *Fadelands*, *Orientamento*, *Tempra* o *Sopravvivenza*:", {"dx": .6, "cont": .8}), s=14),
  RR((652, 930, 1140, 1130), (X(101, 652, 936, 700, 956) + ": Muovete il Gruppo di 2,", {}), (X(101, 663, 958, 700, 977) + ": Muovete il Gruppo di 1,", {}), (X(101, 663, 979, 700, 998) + ": Ogni Personaggio ottiene 1 {FATO}.", {}),
     ("2. Se nel vostro spazio non ci sono segnalini, aggiungetene due al tracciato *Esposizione al Sole*.", {"cont": .9}), ("3. Togliete i segnalini dagli spazi con il numero più alto fra quelli che ne hanno. Quelli negli spazi " + X(101, 768, 1038, 786, 1056) + " non si tolgono mai.", {"cont": .9}),
     ("*Esempio:* con segnalini negli spazi " + X(101, 961, 1063, 979, 1081) + ", " + X(101, 990, 1063, 1009, 1081) + ", " + X(101, 1019, 1063, 1037, 1081) + " e " + X(101, 1074, 1063, 1093, 1081) + ", toglieteli da tutti gli spazi " + X(101, 837, 1081, 855, 1099) + ".", {"dx": .9}),
     ("4. Se il tracciato *Esposizione al Sole* è pieno andate a 10, altrimenti scegliete di nuovo.", {"cont": .9}), s=14))
f(102, TT((500, 18, 705, 58), "CAVERNA"), LC(602, 73, 156, "Oscurità, Profondità"), OO((20, 116, 142, 202), "Trovate una via d’uscita dalla caverna."),
  RR((31, 692, 284, 882), H1("AZIONI DEL FOGLIO"), AZ("MUOVETEVI"), "Di 1 (+1 spazio: *Luce*, *Sotterraneo*). Muovete gli *Scavatori*. Scegliete di nuovo.", "", AZ("ASPETTATE"), "Muovete gli *Scavatori*. Scegliete di nuovo.", "", AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", s=14.2),
  RR((82, 930, 470, 982), H1("REGOLE SPECIALI"), H2("TRACCIATO DEGLI SCAVATORI")),
  RR((82, 1062, 520, 1144), "Se dovete far avanzare il tracciato degli *Scavatori* e il segnalino è già nell’ultima casella, scartate il Gruppo dal Foglio e andate a 71.", "La casella con il segnalino indica come si muovono gli *Scavatori*."),
  RR((558, 930, 930, 1140), H2("MOVIMENTO DEGLI SCAVATORI"), "Gli *Scavatori* si muovono lungo il percorso degli spazi {TRI}. Ignorano i bordi invalicabili. Quando passano da " + X(102, 899, 966, 917, 985) + " a {T1} il loro tracciato avanza. Se sul Foglio non c’è il modello Pericolo, ignorate queste regole.", "",
     "Inoltre:", "4 – Muovete in senso orario di D4.", "3 – Muovete in senso orario di D3 (D6 diviso 2).", "2 – Muovete in senso orario di D2 (D6 diviso 3).", "1 – Muovete in senso orario di 1.", s=14.2),
  RR((958, 930, 1156, 1066), H2("INTERAZIONE"), "Se attraversate lo spazio con il modello Pericolo, o se gli *Scavatori* attraversano quello del Gruppo, interrompete il movimento e andate a 59.", s=14.2))
f(103, TT((420, 24, 900, 66), "SCONTRO NELLA CAVERNA"),
  RR((62, 974, 362, 1152), H1("REGOLE SPECIALI"), H2("DEBOLEZZA"), "Per ogni {TER} sulla *Femmina di Scavatore* riducete la sua {SCU} e la sua " + X(103, 90, 1043, 110, 1062) + " di 1 (al massimo di 4). Non può entrare negli spazi {CER}.", "", H2("TERRENO FAMILIARE"), "La *Femmina* e i *Piccoli Scavatori* ignorano gli effetti degli spazi Pericolosi.", s=14.2),
  T((470, 1018, 820, 1044), "SCAVATORI SPAVENTATI", s=18, m=[(530, 1018, 760, 1044)]),
  {**O((926, 960, 1170, 1150), TO("OBIETTIVO"), "Sconfiggete la Femmina di Scavatore.", "Vittoria: andate a 66.", "Sconfitta: andate a 228.", "", TO("OBIETTIVO ALTERNATIVO"), "Spaventate gli Scavatori. Con almeno {BAN}+3 segnalini nello spazio *Scavatori Spaventati*, andate a 87.", s=14.4, tit=False)})
def distesa(n, notte):
    v = [("Formicaio", 219, 427, 60), ("Sabbie Dorate", 687, 381, 110), ("Campi dei Pozzi", 808, 482, 96), ("Il Posatoio", 455, 569, 84), ("Bazar del Relitto Solare", 542, 690, 138), ("Sottofilone", 712, 763, 86), ("Mezzombra", 385, 812, 84), ("Il Becco Assetato", 570, 841, 138), ("Distesa Orientale", 220, 813, 104), ("L’Accesso", 488, 989, 112), ("Terre Sbiadite", 867, 938, 104), ("Filone Madre", 899, 768, 96)] if notte else \
        [("Formicaio", 234, 454, 60), ("Sabbie Dorate", 709, 379, 110), ("Campi dei Pozzi", 809, 481, 100), ("Il Posatoio", 506, 573, 84), ("Bazar del Relitto Solare", 551, 686, 138), ("Sottofilone", 724, 767, 86), ("Mezzombra", 392, 814, 84), ("Il Becco Assetato", 591, 839, 138), ("Distesa Orientale", 236, 857, 104), ("L’Accesso", 529, 992, 112), ("Terre Sbiadite", 865, 949, 104), ("Filone Madre", 920, 740, 96)]
    return [LL(x, y, w, t, piu=20 if len(t) > 14 else 6) for t, x, y, w in v]
def viaggio(fine, voce, extra=()):
    return (H1("REGOLE SPECIALI: " + fine), "Se il segnalino è nell’ultima casella del tracciato *Sole* non potete fare nuove Azioni: quando dovreste farne una, andate a " + voce + ".", "", H1("AZIONI DEL FOGLIO"), AZ("VIAGGIATE"), "Il tracciato *Sole* avanza di 1. Poi:",
        ("• Se siete in uno spazio {CER} e avete *Cittadino* o *Terre di Mezzo*: muovete il Gruppo di 2.", PALLA), ("• Se siete in uno spazio senza {CER} e avete *Fadelands* o *Orientamento*: muovete il Gruppo di 2.", PALLA), ("• Altrimenti: muovete il Gruppo di 1.", PALLA), "Scegliete di nuovo.", "",
        AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", "", AZ("ASPETTATE"), "Il tracciato *Sole* avanza di quanto volete. Scegliete di nuovo.", *extra)
f(104, TT((300, 8, 905, 50), "DISTESA DEL RELITTO SOLARE (GIORNO)", s=30, m=[(335, 8, 875, 50)]), {**LL(242, 131, 118, "Traccia del Sole", h=30, s=20), "angolo": 17}, *distesa(104, False), LL(344, 622, 92, "Ala", "Destra"), LL(703, 606, 92, "Ala", "Sinistra"),
  RR((890, 242, 1156, 634), *viaggio("FINE DEL GIORNO", "275"), s=13.2))
f(106, TT((330, 12, 985, 52), "DISTESA DEL RELITTO SOLARE (NOTTE)", s=30), LC(666, 67, 42, "Città", piu=6), {**LL(384, 1162, 116, "Traccia del Sole", h=30, s=20), "angolo": -5}, *distesa(106, True), LL(340, 615, 92, "Ala", "Destra"), LL(695, 587, 92, "Ala", "Sinistra"),
  LL(510, 375, 74, "Statua di", "Peliago", piu=6), LL(542, 496, 120, "Il Piedistallo"), LC(219, 447, 48, "Profondità", piu=14), LC(455, 590, 52, "Saggezza", piu=8), LC(570, 862, 46, "Taverna", piu=6), LC(219, 834, 78, "Covo degli Schiavisti", piu=30), LC(488, 1010, 46, "Tracce", piu=4),
  RR((897, 191, 1186, 640), *viaggio("FINE DELLA NOTTE", "365", ("", AZ("ACCAMPATEVI"), RIP + " Il tracciato *Sole* arriva alla fine. Andate a 365.")), s=13.4))
POZ = (H1("REGOLE SPECIALI"), H2("MINATORI IN FUGA"), "Quando un *Minatore* raggiunge {T2}, toglietelo dal tabellone e mettete un segnalino sulla carta Nemico *Minatori*.", "", H2("CONTO DEI CADUTI"), "Quando sconfiggete un *Servitore*, mettete un segnalino sulla sua carta.", "", H2("PENDIO"), "I Membri del Gruppo e i *Minatori* non possono mai entrare negli spazi Pendio.")
PEN = (H2("PENDIO"), "Gli spazi con questo bordo sono *Pendio*. Alcune carte Azione vi fanno riferimento.")
f(105, TT((480, 8, 840, 48), "POZZO MINERARIO"), RR((47, 351, 149, 462), *PEN, s=13.4, m=[(47, 351, 147, 458)]), RR((61, 963, 442, 1150), *POZ, s=13.8), RR((458, 963, 780, 1002), H2("INTEGRITÀ DEL TUNNEL"), "Quando l’*Integrità del Tunnel* arriva a 0, andate a 346."),
  O((1008, 958, 1178, 1168), TO("OBIETTIVO"), "Sconfiggete quanti più Nemici potete.", "Sconfitta: andate a 324.", "", TO("OBIETTIVO AGGIUNTIVO"), "Salvate i Minatori. Quando l’ultimo Minatore lascia il tabellone: andate a 334.", s=14.4, tit=False))
f(116, TT((400, 6, 705, 40), "POZZO MINERARIO", s=29), TT((1060, 4, 1460, 38), "CAMERA DISSIGILLATA", s=29), RR((39, 292, 126, 384), *PEN, s=11.4), RR((51, 805, 375, 958), *POZ, s=11.6), RR((383, 805, 660, 838), H2("INTEGRITÀ DEL TUNNEL"), "Quando l’*Integrità del Tunnel* arriva a 0, andate a 346.", s=12),
  LL(1741, 662, 48, "Roccia", s=16, piu=6), O((1552, 782, 1758, 940), TO("OBIETTIVO"), "Sconfiggete il Sovrintendente.", "Vittoria: andate a 315.", "Sconfitta: andate a 324.", "", TO("OBIETTIVO AGGIUNTIVO"), "Salvate i Minatori. Quando l’ultimo Minatore lascia il tabellone: andate a 334.", s=12.6, tit=False), ref=1800)
def cartina(x, titolo, req, corpo, ragg=None):
    b = [{**T((x + 60, 926, x + 235 if ragg else x + 285, 946), titolo, s=15), **CARTINA, "col": BRONZO}, R((x + 66, 993, x + 281, 1074), *corpo, s=12.6, m=[(x + 60, 985, x + 279, 1074)], **CARTINA),
         R((x + 13, 970, x + 43, 1046), "Azione", "di Supporto", s=10.6, al="c", ruota=1, v="m", col=BI, gap=0, mk=25)]
    if req: b.append(R((x + 60, 947, x + 285, 977), *req, s=11.4, al="c", **{**CARTINA, "gap": 0}))
    if ragg: b.append(R((x + 232, 970, x + 288, 1019), *ragg, s=9.8, al="c", m=[(x + 232, 968, x + 279, 1020)], **{**CARTINA, "gap": 0}))
    return b
f(107, TT((250, 14, 826, 60), "NIDO DEI FADERAY"), T((849, 382, 1130, 404), "DORSO DEL FADERAY", s=17, al="l", m=[(849, 382, 1015, 404)]),
  RR((849, 746, 1150, 990), H1("REGOLE SPECIALI"), "I Personaggi in questo spazio possono ignorare tutta l’{SCU} del *Faderay Ribelle* (anche quella da Resistenza) e aggiungono 3 {DAN} ai loro *Attacchi* contro di lui.", "Possono fare solo queste Azioni:", "{FRE} Azioni *Attacco* contro il *Faderay Ribelle*, ignorando il raggio.", "{FRE} Carta Azione del Foglio *Usare il Fischietto*.", "", AZ("SALTARE GIÙ"), "Mettete il Personaggio in uno spazio {ROM} vuoto in R2 dal *Faderay Ribelle*.", s=14.2),
  OO((848, 1050, 1140, 1144), "Sconfiggete il Faderay Ribelle.", "Vittoria: andate a 317.", "Sconfitta: andate a 331."),
  *cartina(30, "SALTARE SUL DORSO", ("Richiede il Personaggio in uno spazio {ROM}", "e il *Faderay Ribelle* in uno spazio {CER}"), ("Tirate per FOR o AGI {P8},", "+1 dado: *Addestrare Animali*, *Tempra*,", "*Furtività*,", (X(107, 110, 1035, 140, 1051) + ": Andate a 361,", {"dx": 1}), (X(107, 110, 1054, 140, 1070) + ": Andate a 362.", {"dx": 1}))),
  *cartina(372, "USARE IL FISCHIETTO", None, ("Tirate per INT o CAR {P10},", "+1 dado: *Addestrare Animali*, *Arte*,", "*Inganno*, *Selvaggio*,", (X(107, 452, 1035, 482, 1051) + ": Il *Faderay* si muove di " + X(107, 627, 1034, 645, 1052) + ",", {"dx": .4}), (X(107, 452, 1054, 482, 1070) + ": Il *Faderay* si muove di 2.", {"dx": .4})), ("*Faderay*", "*Ribelle*", "a qualsiasi", "raggio")))
f(108, TT((500, 10, 820, 50), "NASCONDIGLIO"), OO((50, 1046, 210, 1138), "Sconfiggete entrambi gli Élite.", "Vittoria: andate a 269.", "Sconfitta: andate a 271.", s=14),
  {**T((330, 910, 470, 934), "ZUFFA", s=17), **CARTINA, "col": BRONZO}, R((322, 968, 535, 1046), "Tirate per FOR o AGI " + X(108, 427, 971, 444, 988) + ",", "+1 dado: *Atletica*, *Inganno*,", (X(108, 336, 1005, 366, 1021) + ": Spinge di 1,", {"dx": 1}), (X(108, 336, 1024, 366, 1040) + ": Perdete 2 PF.", {"dx": 1}), s=13.4, **CARTINA),
  R((262, 962, 299, 1026), "Azione", "Offensiva", s=11.6, al="c", ruota=1, v="m", col=BI, gap=0, mk=25),
  RR((932, 1020, 1170, 1148), H1("BORDO SPECIALE:"), H1("AMMEZZATO"), "Vale come un bordo invalicabile.", "Chiunque può essere Spinto oltre questo bordo da est a ovest: in quel caso perde 6 PF.", s=14.2))
def filone(d, extra=()): return [LL(x, y, w, *t, **k) for x, y, w, t, k in d] + list(extra)
f(109, TT((370, 20, 700, 60), "FILONE MADRE"), LC(533, 77, 156, "Oscurità, Profondità"), *filone([(758, 153, 44, ("Pozzo",), {"piu": 4}), (309, 193, 66, ("Balcone",), {}), (994, 253, 110, ("Stanza Dimezzata",), {"piu": 14}), (131, 369, 54, ("Affresco",), {"piu": 8}), (765, 446, 74, ("Scalinata",), {}), (422, 547, 92, ("Base della Statua",), {"piu": 16}), (957, 594, 116, ("Stanza Divisa",), {}), (122, 700, 72, ("Incrocio",), {}), (733, 679, 70, ("Crollo",), {}), (451, 799, 116, ("Stanza", "Semicircolare"), {})],
    (LC(131, 389, 48, "Benedetto", piu=8), )),
  RR((886, 876, 1156, 1034), H1("AZIONI DEL FOGLIO"), AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", "", AZ("RIPOSATE"), RIP + " Il tracciato *Allerta* avanza di 2. Scegliete di nuovo.", s=14.2),
  RR((17, 1034, 730, 1082), H1("TRACCIATO DELL’ALLERTA"), "Quando l’*Allerta* avanza, muovete il segnalino a destra. Quando arriva alla casella 9, andate a 542."), OO((900, 1090, 1140, 1158), "Trovate il covo della banda di Blackhelm."))
f(111, TT((345, 22, 965, 64), "FUGA DAL FILONE MADRE"), *filone([(821, 142, 44, ("Pozzo",), {"piu": 4}), (370, 188, 66, ("Balcone",), {}), (1013, 253, 110, ("Stanza Dimezzata",), {"piu": 14}), (192, 372, 54, ("Affresco",), {"piu": 8}), (821, 440, 74, ("Scalinata",), {}), (495, 548, 92, ("Base della Statua",), {"piu": 16}), (1006, 597, 116, ("Stanza Divisa",), {}), (181, 698, 72, ("Incrocio",), {}), (798, 671, 70, ("Crollo",), {}), (516, 794, 116, ("Stanza", "Semicircolare"), {})]),
  RR((53, 922, 330, 996), H1("AZIONI DEL FOGLIO"), AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", s=14.2), RR((53, 1046, 345, 1092), H1("INSEGUIMENTO"), "Se il segnalino Pericolo arriva a *Critico*, andate a 799.", s=14.2, m=[(53, 1046, 338, 1092)]), OO((1012, 1110, 1178, 1162), "Lasciate il Filone Madre."))
SOLE, META, PB, PN = X(113, 39, 335, 56, 352), X(113, 39, 365, 56, 382), X(113, 41, 284, 72, 299), X(113, 43, 543, 72, 558)
f(113, TT((235, 14, 755, 50), "VIAGGIO VERSO EVERSHADE (SINISTRA)", s=24), TT((1035, 12, 1570, 48), "VIAGGIO VERSO EVERSHADE (DESTRA)", s=24), T((150, 163, 366, 185), "TRACCIATO DELL’INSEGUIMENTO", s=13, al="l", col=BI, m=[(150, 163, 290, 185)]),
  RR((39, 266, 260, 880), H1("REGOLA SPECIALE: PASSA IL TEMPO"), PB + ": Andate a 889.", H2("1) CONTROLLATE L’OMBRA"), "Se il Gruppo è in uno spazio con:", SOLE + ": Ogni Personaggio senza la *Corazza Recuperata* ottiene una Condizione *Ferita*.", META + ": Ogni Personaggio ottiene 1{TER} e perde 1 PF.",
     H2("2) ATTIVATE L’INSEGUIMENTO"), "Se il Gruppo è in una colonna con un modello Pericolo: ogni Personaggio ottiene 2{TER}.", "Se è nella colonna a sinistra del modello Pericolo: ogni Personaggio ottiene una *Ferita*.",
     H2("3) MUOVETE L’INSEGUIMENTO"), "Muovete il modello Pericolo di una casella a destra.", H2("4) MUOVETE IL GAZEWRAITH"), PN + ": Risolvete questo passo due volte.", "Muovete il *Gazewraith* di 1 verso il Gruppo, ignorando i bordi invalicabili.",
     ("Se più spazi sono alla stessa distanza dal Gruppo, scegliete quello nella stessa colonna o riga del Gruppo. Se non ce ne sono, scegliete uno spazio qualsiasi più vicino al Gruppo.", {"dx": 1.2}),
     H2("5) ATTIVATE IL GAZEWRAITH"), "Se è nella stessa colonna o riga del Gruppo, senza bordi invalicabili in mezzo: aggiungete 1 segnalino al tracciato *Sguardo Maligno*. Se è nello stesso spazio, aggiungetene invece 2.", "Se il tracciato *Sguardo Maligno* è pieno: ogni Personaggio ottiene una *Ferita*. Togliete tutti i segnalini dal tracciato.",
     H2("6) CONTINUATE"), "Fate un’Azione del Foglio 13.", s=11.4, gap=.16),
  T((300, 770, 402, 792), "TRASPORTO", s=16, al="l"), T((320, 817, 476, 838), "CARICO", s=15), RR((553, 760, 760, 802), H1("REGOLA SPECIALE"), H2("SGUARDO MALIGNO"), s=13),
  RR((1039, 760, 1204, 830), H1("AZIONI DEL FOGLIO"), AZ("MARCIATE"), "Muovete il Gruppo di 2. Risolvete la regola Passa il Tempo.", s=11.8),
  RR((1212, 763, 1482, 884), AZ("MARCIA FORZATA", "(solo se modelli e segnalini nello spazio Carico non superano i segnalini nelle caselle Trasporto) "), "Muovete il Gruppo di 3. Ogni Personaggio perde 1 PF. Risolvete la regola Passa il Tempo.", "", AZ("LASCIATE IL CARICO"), "Spostate la *Corazza Recuperata* o un modello Missione dallo spazio *Carico* al vostro spazio. Scegliete di nuovo.", s=11.6),
  RR((1490, 763, 1745, 858), AZ("RACCOGLIETE IL CARICO"), "Spostate la *Corazza Recuperata* o un modello Missione dal vostro spazio allo spazio *Carico*. Scegliete di nuovo.", "", AZ("ESPLORATE"), "Andate alla voce indicata nel vostro spazio.", s=11.6), ref=1800)

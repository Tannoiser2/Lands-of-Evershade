## Partite automatiche di Song of Luada: partono dalla voce 1 con risposte a caso.
extends SceneTree

var viste := {}
var conta := {}      # Personaggi -> [vittorie, sconfitte] nell'Agguato
var tot_prima := {}

func _initialize() -> void:
	_avvia.call_deferred()

func _avvia() -> void:
	var M = root.get_node("Motore")
	var N = root.get_node("Net")
	N.offline = true
	M.prove = true
	var rnd := RandomNumberGenerator.new()
	var fermo := [0]
	M.richiesta_cambiata.connect(func():
		fermo[0] += 1
		if OS.get_environment("LOE_V") != "" and fermo[0] < 60: print(fermo[0], " ", M.richiesta.get("tipo",""), " ", M.richiesta.get("titolo",""), " voce ", M.s.get("voce"))
		if M.richiesta.is_empty():
			return
		var o: Array = M.richiesta.get("opzioni", [])
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		if ok.is_empty():
			push_error("richiesta senza opzioni: %s" % str(M.richiesta))
			print("\n".join(M.diario.slice(-14)))
			quit(1)
			return
		var i: int = ok[rnd.randi() % ok.size()]
		if OS.get_environment("LOE_FURBO") != "" and M.scontro != null and M.scontro.agguato:
			i = _furbo(M, o, ok, i)
		if OS.get_environment("LOE_FURBO") != "" and M.scontro != null and (M.scontro.officina or M.scontro.corrotto or M.scontro.blorc or M.scontro.assedio):
			i = _furbo3(M, o, ok, i)
		if OS.get_environment("LOE_POSTI") != "" and M.scontro != null and M.richiesta.get("titolo", "") == "Schieramento":
			M.scontro.celle_gruppo = [Vector2i(6, 0), Vector2i(12, 0), Vector2i(6, 4), Vector2i(12, 5), Vector2i(3, 0)]
		if OS.get_environment("LOE_FURBO") != "" and M.scontro != null and M.scontro.drago:
			i = _furbo7(M, o, ok, i)
		if OS.get_environment("LOE_FURBO") != "" and int(M.s.get("scheda", 0)) == 214 and M.scontro == null:
			i = _furbo14(M, o, ok, i)
		if OS.get_environment("LOE_FURBO") != "" and int(M.s.get("scheda", 0)) == 213 and M.scontro == null:
			i = _furbo13(M, o, ok, i)
		if fermo[0] > (int(OS.get_environment("LOE_MAX")) if OS.get_environment("LOE_MAX") != "" else 500):
			M.s["finito"] = true
			M.s["voce"] = 99999
		M.rispondi.call_deferred(i))
	M.diario_cambiato.connect(func():
		var u: String = M.diario[-1]
		if OS.get_environment("LOE_VIVO") != "": print(u)
		if u.begins_with("Voce "):
			viste[u] = viste.get(u, 0) + 1)
	var fini := 0
	var n_tot: int = int(OS.get_environment("LOE_N")) if OS.get_environment("LOE_N") != "" else 40
	for seme in range(1, n_tot + 1):
		rnd.seed = seme * 104729
		var idx := [0, 1, 2, 3, 4]
		idx.shuffle()
		M.nuova(idx.slice(0, 1 + seme % 5), seme, "sol")
		M.s["voce"] = int(OS.get_environment("LOE_START")) if OS.get_environment("LOE_START") != "" else 1
		for m in OS.get_environment("LOE_SEGNI").split(""):
			if m != "" and not M.s["segni"].has(m): M.s["segni"].append(m)
		if OS.get_environment("LOE_PREP") != "":
			root.get_node("Dati").copione["900"] = [{"preparazione_sol": 1}, {"vai": int(OS.get_environment("LOE_START"))}]
			M.s["voce"] = 900
		if OS.get_environment("LOE_START") in ["730", "731"]:
			for k in "ABCDE": M.s["segni"].erase(k)
			M.s["segni"].append("ABCD"[seme % 4])
			M.s["sacca6"] = Array(OS.get_environment("LOE_SACCA").split(",", false))
		if OS.get_environment("LOE_F13") != "":
			root.get_node("Dati").copione["900"] = [{"setup_sol13": 1}, {"gruppo_spazio8": OS.get_environment("LOE_F13")}, {"brill": 9}, {"vai": int(OS.get_environment("LOE_START"))}]
			M.s["voce"] = 900
		if OS.get_environment("LOE_F14") != "":
			root.get_node("Dati").copione["900"] = [{"setup_sol14": 1}, {"gruppo_spazio8": OS.get_environment("LOE_F14")}, {"oggetto_unico": "Veste dei Cultisti"}, {"oggetto_unico": "Scettro del Sole Infranto"}, {"brill": 9}, {"vai": int(OS.get_environment("LOE_START"))}]
			M.s["voce"] = 900
		if OS.get_environment("LOE_IMPRESE") != "":
			M.s["imprese"] = Array(OS.get_environment("LOE_IMPRESE").split(",", false))
		if OS.get_environment("LOE_F10") != "":
			root.get_node("Dati").copione["900"] = [{"setup_sol10": 1}, {"metti10": ["effetto", "Cripta"]}, {"metti10": ["missione", "Cripta"]}, {"metti10": ["terrore", "Campo di Mezzo"]}, {"metti10": ["segnalino", "Campo della Mente"]}, {"oggetto_unico": "Ceppi del Flusso Luminoso"}, {"gruppo_spazio8": "Cripta"}, {"vai": int(OS.get_environment("LOE_START"))}]
			M.s["voce"] = 900
		if OS.get_environment("LOE_LUOGO") != "":
			M.s["varchi"] = []
			M.s["scheda"] = (208 if int(OS.get_environment("LOE_LUOGO")) >= 800 else 205 if int(OS.get_environment("LOE_LUOGO")) >= 200 else 203) if OS.get_environment("LOE_LUOGO").is_valid_int() else 201
			M.s["settimana"] = 1; M.s["caccia"] = 2
			M.s["imprese"] = Array(OS.get_environment("LOE_IMPRESE").split(",", false))
			M.s["terreni_bonus"] = []
			M.s["tsol"] = 1 + seme % 8
			M.s["gruppo"] = OS.get_environment("LOE_LUOGO")
		if not M.s.has("varchi"): M.s["varchi"] = []
		if OS.get_environment("LOE_START") in ["351", "306"]: M.s["scheda"] = 205; M.s["gruppo"] = "210"
		if OS.get_environment("LOE_START") == "449": M.s["scheda"] = 208; M.s["gruppo"] = "833"; M.s["settimana"] = 1
		if OS.get_environment("LOE_SOLO") != "":
			root.get_node("Dati").copione["740"] = [{"fine": 1}]
			root.get_node("Dati").copione["750"] = [{"fine": 1}]
			for k in ["879", "866", "884", "888"]:
				root.get_node("Dati").copione[k] = [{"fine": 1}]
		fermo[0] = 0
		await M.gioca()
		if not M.ULTIMA_SOL.has(int(M.s["voce"])):
			print("Partita %d ferma alla voce %s (morti tutti: %s, richieste %d): %s" % [seme, M.s["voce"], M.s.get("tutti_morti", false), fermo[0], str(M.diario.slice(-6))])
			var posti := {}
			for r in M.diario.slice(-3000):
				if r.begins_with("Il Gruppo è qui") or r.begins_with("Voce "): posti[r] = posti.get(r, 0) + 1
			print("  segni ", M.s["segni"], " gruppo ", M.s["gruppo"], " imprese ", M.s.get("imprese", []), " ", posti)
		var chi: int = M.s["pg"].size()
		conta[chi] = conta.get(chi, [0, 0])
		for v in [[42, 0], [49, 1], [353, 0], [359, 1], [314, 0], [321, 1], [456, 0], [466, 1], [740, 0], [750, 1]]:
			if M.diario.has("Voce %d" % v[0]) or tot_prima.get(v[0], 0) < viste.get("Voce %d" % v[0], 0):
				conta[chi][v[1]] += 1
			tot_prima[v[0]] = viste.get("Voce %d" % v[0], 0)
		if OS.get_environment("LOE_SOLO") != "" and M.diario.any(func(r): return r in ["Voce 879", "Voce 866", "Voce 884", "Voce 888"]):
			print("Finale: pg %d %s round %d | " % [M.s["pg"].size(), "vinto" if M.diario.has("Voce 879") or M.diario.has("Voce 884") else "perso", int(M.diario.filter(func(r): return r.begins_with("Round ")).slice(-1)[0].substr(6))], M.diario.filter(func(r): return r.contains("Il Rituale avanza") or r.begins_with("Fine del Round")).slice(-1), " ko ", M.s["pg"].filter(func(g): return g["pf"] <= 0).size(), M.diario.filter(func(r): return r.contains("perde") and r.contains("racolich")).size())
			if OS.get_environment("LOE_DIARIO") != "": print("\n".join(M.diario))
		elif OS.get_environment("LOE_SOLO") != "":
			var rr: int = M.diario.filter(func(r): return r.begins_with("Round ")).size()
			print("Assedio: pg %d %s round %d, brecce %d" % [M.s["pg"].size(), "vinto" if M.diario.has("Voce 740") else "perso", rr, M.diario.filter(func(r): return r.contains("la Cripta scende")).size()], " ", M.diario.filter(func(r): return r.contains("la Cripta scende")).slice(-1))
		if M.diario.has("Voce 700"):
			var mesi := 0
			for r in M.diario:
				if r in ["Voce 550", "Voce 560", "Voce 570"]: mesi += 1
			print("Foglio 13: segni ", M.s["segni"], " fine ", M.s["voce"], " traumi ", M.s["pg"].map(func(g): return g["traumi"]), " richieste ", fermo[0], " vivi ", M.vivi().size())
		if M.diario.has("Voce 99999"):
			fini += 1
	print("Partite: %d, arrivate alla voce 85: %d" % [n_tot, fini])
	var k := viste.keys()
	k.sort()
	print("Voci viste: ", ", ".join(k.map(func(x): return "%s x%d" % [x.substr(5), viste[x]])))
	print("Agguato, vittorie e sconfitte per numero di Personaggi: ", conta)
	quit(0)

## Giocatore sensato per l'Agguato: reagisce, esamina le liane, estrae il nucleo, attacca, si avvicina.
func _furbo(M, o: Array, ok: Array, caso: int) -> int:
	var t: String = M.richiesta.get("tipo", "")
	var tit: String = M.richiesta.get("titolo", "")
	var sc = M.scontro
	if tit.begins_with("Agguato"):
		return 1 if OS.get_environment("LOE_STAMPA") != "" else 0
	if t == "casella" and tit.begins_with("Movimento"):
		var lu: Array = sc._lurelight()
		var meta: Vector2i = lu[0]["cella"]
		if not sc.nucleo and sc.tagli < 3:
			var qui: Vector2i = sc.in_piedi().filter(func(u): return u["pg"]["nome"] == M.richiesta["attivo"])[0]["cella"]
			var lib: Array = sc._case_libere(qui, 99)
			lib.sort_custom(func(a, b): return sc.dist(a, qui) < sc.dist(b, qui))
			if not lib.is_empty():
				meta = lib[0]
		var best := caso
		var bd := 99
		for i in ok:
			if o[i].has("cella") and sc.dist(o[i]["cella"], meta) < bd and not sc.danger.has(o[i]["cella"]):
				bd = sc.dist(o[i]["cella"], meta)
				best = i
		return best
	if t == "casella":
		for i in ok:
			if not sc._lurelight().is_empty() and o[i].get("cella") == sc._lurelight()[0]["cella"]:
				return i
	if t == "tiro":
		return ok[-1] if ok.size() > 1 and not M.richiesta.get("successo", false) else ok[0]
	for chiave in ["Primo Soccorso", "Scavare", "Estrarre", "Liberarsi", "Esaminare", "Difficoltà del Nemico", "Esplosione", "Muovi"]:
		if chiave == "Esaminare" and sc.tagli >= 5:
			continue
		if chiave == "Esplosione" and M.rng.randi() % 3 != 0:
			continue
		for i in ok:
			if o[i]["e"].contains(chiave) and not (chiave == "Difficoltà del Nemico" and sc._lurelight()[0]["cella"].distance_to(Vector2i(0, 0)) < -1):
				return i
	return ok[0]


## Giocatore sensato per i Fogli 6 e 7: soccorre, attiva altari e pilastri, attacca, si avvicina al bersaglio utile.
func _furbo3(M, o: Array, ok: Array, caso: int) -> int:
	var t: String = M.richiesta.get("tipo", "")
	var tit: String = M.richiesta.get("titolo", "")
	var sc = M.scontro
	if tit in ["Sala di Manutenzione", "Il Dio Corrotto", "I Blorc delle Cascate Ardenti", "Veilkeep sotto assedio"]:
		return 1 if OS.get_environment("LOE_STAMPA") != "" else 0
	if t == "casella" and tit.begins_with("Movimento"):
		var qui: Vector2i = sc.in_piedi().filter(func(u): return u["pg"]["nome"] == M.richiesta["attivo"])[0]["cella"]
		var mete := []
		if sc.officina:
			var D = root.get_node("Dati")
			for c in D.FOGLIO206["altari"]:
				if int(sc.ALTARI6[D.FOGLIO206["altari"][c]]["n"]) == sc.altari_fatti.size():
					mete.append(c)
			if mete.is_empty() or sc.marc_forgia <= 1:
				mete = [Vector2i(3, 3)]
		else:
			for n in sc.nemici():
				mete.append(n["cella"])
		mete.sort_custom(func(a, b): return sc.dist(a, qui) < sc.dist(b, qui))
		var best := caso
		var bd := 99
		for i in ok:
			if o[i].has("cella") and not mete.is_empty() and not sc.danger.has(o[i]["cella"]):
				var d: int = sc.dist(o[i]["cella"], mete[0])
				if d < bd:
					bd = d
					best = i
		return best
	if tit == "Le macerie":
		return 0
	if t == "casella" and sc.assedio and tit in ["Salva Alleata", "I difensori sulle mura"]:
		var migliore := caso
		var voto := -99
		for i in ok:
			var c: Vector2i = o[i]["cella"]
			var q: int = sc.nemici().filter(func(n): return sc.dist(n["cella"], c) <= 1).size() - 3 * sc.in_piedi().filter(func(n): return sc.dist(n["cella"], c) <= 1).size()
			if q > voto:
				voto = q
				migliore = i
		return migliore
	if t == "casella":
		return caso
	if t == "tiro":
		return ok[-1] if ok.size() > 1 and not M.richiesta.get("successo", false) else ok[0]
	for chiave in ["Primo Soccorso", "Spegnetelo", "Sistemare", "Provare a cal", "Tirare la leva", "Premere", "Resistere", "Difficoltà del Nemico", "Abbattere", "Indagare", "Esplosione", "Muovi"]:
		if chiave == "Esplosione" and M.rng.randi() % 3 != 0:
			continue
		for i in ok:
			if o[i]["e"].contains(chiave):
				return i
	return ok[0]


## Giocatore sensato per il Foglio 13: monastero, poi un Presagio Oscuro, poi i Campi del Dolore.
func _meta13(M) -> String:
	var D = root.get_node("Dati")
	if ["3", "4", "5", "6"].filter(func(k): return M.s["segni"].has(k)).size() >= 2:
		return "512"
	if M.s["missioni"].has("563") or not M.s["effetti10"].has("563"):
		return "563"
	return "555"

func _furbo13(M, o: Array, ok: Array, caso: int) -> int:
	var t: String = M.richiesta.get("tipo", "")
	var tit: String = M.richiesta.get("titolo", "")
	var meta := _meta13(M)
	var D = root.get_node("Dati")
	if t == "tiro":
		return ok[-1] if ok.size() > 1 and not M.richiesta.get("successo", false) else ok[0]
	if tit == "Sulle sue tracce":
		return 0 if M.s["gruppo"] == meta else (3 if ok.has(3) and M.vivi().any(func(g): return g["ferite"] > 0 or g["terrore"] > 2) else 1)
	if t == "casella" and tit in ["Viaggiate", "Spostate il Gruppo", "Dove arrivate?"]:
		var d := {meta: 0}
		var coda := [meta]
		while not coda.is_empty():
			var x: String = coda.pop_front()
			for v in D.esagoni_vicini(x):
				if not d.has(v) and not D.TERRENI213[v].has("mare"):
					d[v] = d[x] + 1
					coda.append(v)
		var best := caso
		for i in ok:
			if o[i].has("luogo") and d.get(o[i]["luogo"], 99) < d.get(o[best].get("luogo", ""), 99):
				best = i
		return best
	for chiave in ["Chiedete della Madre", "ultimi eventi", "Insistete", "Proseguite fino"]:
		for i in ok:
			if o[i]["e"].contains(chiave):
				return i
	return caso


## Giocatore sensato per l'infiltrazione: raccoglie veste e scettro o il passaggio dei cuochi, poi va alla tenda.
func _furbo14(M, o: Array, ok: Array, caso: int) -> int:
	var t: String = M.richiesta.get("tipo", "")
	var tit: String = M.richiesta.get("titolo", "")
	if t == "tiro":
		return ok[-1] if ok.size() > 1 and not M.richiesta.get("successo", false) else ok[0]
	var meta := "Cucina da Campo"
	if M.s.get("passaggio14", false) or M.s["gruppo"] == "Grande Tenda":
		meta = "Grande Tenda"
	elif M.s["terrori10"].has("Cucina da Campo"):
		meta = "Stalla"
	if not M.s["missioni"].has("Grande Tenda"):
		meta = "Sentiero"
	if tit == "Infiltrazione":
		if M.rng.randi() % 4 == 0: return caso
		return 0 if (M.s["gruppo"] in [meta, "Grande Tenda"] and ok.has(0)) or not ok.has(1) else 1
	if t == "casella" and tit == "Spostatevi":
		for i in ok:
			if o[i]["e"] == meta:
				return i
		return caso
	for k in ["Seguite i cuochi", "Sgusciate", "Passate davanti", "Andate al luogo"]:
		for i in ok:
			if o[i]["e"].contains(k):
				return i
	return caso

## Giocatore sensato per le due battaglie finali.
func _furbo7(M, o: Array, ok: Array, caso: int) -> int:
	var t: String = M.richiesta.get("tipo", "")
	var tit: String = M.richiesta.get("titolo", "")
	var sc = M.scontro
	if tit == "Il rituale di Makrash":
		return 1 if OS.get_environment("LOE_STAMPA") != "" else 0
	if t == "tiro":
		return ok[-1] if ok.size() > 1 and not M.richiesta.get("successo", false) else ok[0]
	var att: Array = sc.altari7.filter(func(a): return a["segn"] > 0 and not a["rotto"]) if not sc.difesa else []
	if tit == "Riposizionarsi":
		var d_ranged := false
		for u in sc.in_piedi():
			if u["pg"]["nome"] == M.richiesta.get("attivo", ""):
				d_ranged = u["pg"]["arma"] == "distanza"
		for i in ok:
			if o[i].has("cella") and o[i]["cella"].x >= (100 if d_ranged else 103):
				return i
		for i in ok:
			if o[i].has("cella") and o[i]["cella"].x >= 100:
				return i
		return ok[0]
	if t == "casella" and tit.begins_with("Movimento"):
		var chi: Dictionary = sc.in_piedi().filter(func(u): return u["pg"]["nome"] == M.richiesta["attivo"])[0]
		var qui: Vector2i = chi["cella"]
		var mete := []
		if sc.difesa:
			for a in sc.altari7: mete.append(a["cella"])
			for n in sc.nemici():
				if n["cella"].x < 100: mete.append(n["cella"])
		elif not att.is_empty() and sc.in_piedi().find(chi) % 2 == 0 or qui.x < 6 and not att.is_empty():
			for a in att: mete.append(a["cella"])
		else:
			mete = sc._f7()["accanto"].duplicate()
		mete.sort_custom(func(a, b): return sc.dist(a, qui) < sc.dist(b, qui))
		var campo: Dictionary = sc.cammino(mete[0])
		var best := caso
		for i in ok:
			if o[i].has("cella") and not sc.danger.has(o[i]["cella"]) and int(campo.get(o[i]["cella"], 99)) < int(campo.get(o[best].get("cella", Vector2i(-5, -5)), 99)):
				best = i
		return best
	if tit == "Disturbare il Rituale":
		for i in ok:
			if att.any(func(a): return a["cella"] == o[i]["cella"]): return i
	if t == "casella":
		for i in ok:
			if o[i].get("cella", Vector2i(0, 0)) == Vector2i(105, 0): return i
		return caso
	if tit == "Abbraccio del Divinum":
		return ok[0]
	for chiave in ["Primo Soccorso", "Disturbare", "La ballista", "Assorbire", "Riposizionarsi", "Evocare", "Difficoltà del Nemico", "Esplosione", "Assaltare", "Muovi"]:
		if chiave == "Evocare" and sc.adepti.size() >= 6: continue
		if chiave == "Esplosione" and M.rng.randi() % 3 != 0: continue
		if chiave == "Disturbare" and not sc.in_piedi().any(func(u): return u["pg"]["nome"] == M.richiesta.get("attivo", "") and att.any(func(a): return sc.dist(a["cella"], u["cella"]) <= 2)): continue
		if chiave == "Riposizionarsi":
			var u7: Array = sc.in_piedi().filter(func(u): return u["pg"]["nome"] == M.richiesta.get("attivo", ""))
			if att.size() > 1 or sc.difesa or u7.is_empty() or u7[0]["cella"].x >= 100: continue
		for i in ok:
			if o[i]["e"].contains(chiave):
				return i
	return ok[-1] if o[0]["e"].begins_with("Riposiz") else ok[0]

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
		if OS.get_environment("LOE_FURBO") != "" and M.scontro != null and (M.scontro.officina or M.scontro.corrotto or M.scontro.blorc):
			i = _furbo3(M, o, ok, i)
		if fermo[0] > (int(OS.get_environment("LOE_MAX")) if OS.get_environment("LOE_MAX") != "" else 500):
			M.s["finito"] = true
			M.s["voce"] = 99999
		M.rispondi.call_deferred(i))
	M.diario_cambiato.connect(func():
		var u: String = M.diario[-1]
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
		fermo[0] = 0
		await M.gioca()
		if int(M.s["voce"]) != M.ULTIMA_SOL:
			print("Partita %d ferma alla voce %s (morti tutti: %s, richieste %d): %s" % [seme, M.s["voce"], M.s.get("tutti_morti", false), fermo[0], str(M.diario.slice(-6))])
			var posti := {}
			for r in M.diario.slice(-3000):
				if r.begins_with("Il Gruppo è qui") or r.begins_with("Voce "): posti[r] = posti.get(r, 0) + 1
			print("  segni ", M.s["segni"], " gruppo ", M.s["gruppo"], " imprese ", M.s["imprese"], " ", posti)
		var chi: int = M.s["pg"].size()
		conta[chi] = conta.get(chi, [0, 0])
		for v in [[42, 0], [49, 1], [353, 0], [359, 1], [314, 0], [321, 1], [456, 0], [466, 1]]:
			if M.diario.has("Voce %d" % v[0]) or tot_prima.get(v[0], 0) < viste.get("Voce %d" % v[0], 0):
				conta[chi][v[1]] += 1
			tot_prima[v[0]] = viste.get("Voce %d" % v[0], 0)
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
	if tit in ["Sala di Manutenzione", "Il Dio Corrotto", "I Blorc delle Cascate Ardenti"]:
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

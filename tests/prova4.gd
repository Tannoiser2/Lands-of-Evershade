## Partite automatiche dell'Atto 4 (per ora fino alle voci già pronte): partono dalla voce 90 con risposte a caso.
extends SceneTree

var richieste := 0
var esiti := {}
var viste := {}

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
		richieste += 1
		fermo[0] += 1
		if M.richiesta.is_empty():
			return
		var o: Array = M.richiesta.get("opzioni", [])
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		if ok.is_empty():
			push_error("richiesta senza opzioni: %s" % str(M.richiesta))
			quit(1)
			return
		var i: int = ok[rnd.randi() % ok.size()]
		if o[i]["e"].begins_with("Termina") and ok.size() > 1 and rnd.randf() < 0.85:
			i = ok[rnd.randi() % (ok.size() - 1)]
		if o[i]["e"].begins_with("Riposa") and fermo[0] < 250 and ok.size() > 1:
			i = ok[0]
		if fermo[0] > 300:
			for q in ok:
				if o[q]["e"].begins_with("Riposa"):
					i = q
		# chi viaggia tende ad avvicinarsi a Whitewell, così le partite finiscono
		if fermo[0] > 6000:
			push_error("partita che non finisce: voce %s richiesta %s" % [str(M.s["voce"]), str(M.richiesta.get("titolo", ""))])
			quit(1)
			return
		M.rispondi.call_deferred(i))
	M.diario_cambiato.connect(func():
		var u: String = M.diario[-1]
		if u.begins_with("Voce "):
			viste[u] = viste.get(u, 0) + 1)
	var partite := 0
	for seme in range(1, int(OS.get_environment('LOE_N')) + 1 if OS.get_environment('LOE_N') != '' else 121):
		rnd.seed = seme * 104729
		var n := 1 + seme % 5
		var idx := [0, 1, 2, 3, 4]
		idx.shuffle()
		M.nuova(idx.slice(0, n), seme)
		# stato di fine Atto 1: segni a caso fra quelli che l'Atto 1 può lasciare, 2 Esperienza
		M.s["scheda"] = 8
		M.s["ora"] = 1
		for x in ["D", "S", "M"]:
			if rnd.randf() < 0.4:
				M.s["segni"].append(x)
		for g in M.s["pg"]:
			await M.effetto(g, "esp", 2)
			if seme % 3 == 0:
				# Gruppo molto forte: serve a provare anche le voci dopo una vittoria
				g["att"] = {"FOR": 6, "AGI": 6, "INT": 6, "CAR": 6}
				g["pf"] = 40
				g["pfmax"] = 40
			if seme % 2 == 0:
				g["brill"] = 6
		M.s["voce"] = int(OS.get_environment("LOE_START")) if OS.get_environment("LOE_START") != "" else 380
		M.s["atto"] = 4
		fermo[0] = 0
		var prima := richieste
		await M.gioca()
		partite += 1
		var d: Array = M.diario
		var k := "vinto lo scontro" if d.has("Voce 138") else ("perso lo scontro" if d.has("Voce 139") else "senza scontro")
		esiti[str(M.s["voce"])] = esiti.get(str(M.s["voce"]), 0) + 1
		if not M.buchi.is_empty() and not M.buchi.all(func(x): return x >= 800):
			push_error("voci senza seguito: %s" % str(M.buchi))
			quit(1)
			return
		if seme <= 4:
			print("partita ", seme, " personaggi ", n, " richieste ", richieste - prima, " esito ", k, " giorni ", M.s["giorni"])
	var tutte: Array = root.get_node("Dati").copione.keys()
	var mai := []
	for v in JSON.parse_string(FileAccess.get_file_as_string("res://data/atto4.json")).keys():
		if not viste.has("Voce %s" % v):
			mai.append(int(v))
	mai.sort()
	print("PARTITE ", partite, " RICHIESTE ", richieste, " ", esiti)
	print("voci dell'Atto 4 mai lette: ", mai)
	quit(0)

func _dist(da: String) -> int:
	var D = root.get_node("Dati")
	var d := {da: 0}
	var coda := [da]
	while not coda.is_empty():
		var x: String = coda.pop_front()
		if x == "Whitewell":
			return d[x]
		for v in D.vicini(x, 3):
			if not d.has(v):
				d[v] = d[x] + 1
				coda.append(v)
	return 99

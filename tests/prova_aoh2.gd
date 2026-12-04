## Partite automatiche di Ashes of Heavens (Atto 1): partono dalla voce 1 con risposte a caso.
extends SceneTree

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
			quit(1)
			return
		var i: int = ok[rnd.randi() % ok.size()]
		if fermo[0] > 500:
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
		M.nuova(idx.slice(0, 1 + seme % 5), seme, "aoh")
		M.s["voce"] = int(OS.get_environment("LOE_START")) if OS.get_environment("LOE_START") != "" else 1
		for m in OS.get_environment("LOE_SEGNI").split(""):
			if m != "" and not M.s["segni"].has(m): M.s["segni"].append(m)
		fermo[0] = 0
		await M.gioca()
		if M.diario.has("Voce 99999"):
			fini += 1
	print("Partite: %d, arrivate alla voce 85: %d" % [n_tot, fini])
	var k := viste.keys()
	k.sort()
	print("Voci viste: ", ", ".join(k.map(func(x): return x.substr(5))))
	quit(0)

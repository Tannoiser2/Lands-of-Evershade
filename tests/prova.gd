## Partite automatiche complete dell'Atto 1: risposte a caso, tutti i numeri di Personaggi.
extends SceneTree

var partite := 0
var richieste := 0
var esiti := {}

func _initialize() -> void:
	_avvia.call_deferred()

func _avvia() -> void:
	var M = root.get_node("Motore")
	var N = root.get_node("Net")
	N.offline = true
	M.prove = true
	var rnd := RandomNumberGenerator.new()
	M.richiesta_cambiata.connect(func():
		richieste += 1
		var o: Array = M.richiesta.get("opzioni", [])
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		if ok.is_empty():
			push_error("richiesta senza opzioni: %s" % str(M.richiesta))
			quit(1)
			return
		# la fine dell'attivazione viene scelta di rado, così le partite provano le azioni
		var i: int = ok[rnd.randi() % ok.size()]
		if o[i]["e"].begins_with("Termina") and ok.size() > 1 and rnd.randf() < 0.85:
			i = ok[rnd.randi() % (ok.size() - 1)]
		if M.richiesta.get("titolo", "") == "Fine dell'Atto 1" and o.size() == 2:
			i = 1   # ci si ferma alla fine dell'Atto 1: l'Atto 2 ha le sue prove
		if M.richiesta.get("tipo", "") == "fine":
			esiti["fine"] = esiti.get("fine", 0) + 1
		M.rispondi.call_deferred(i))
	for seme in range(1, 61):
		rnd.seed = seme * 7919
		var n := 1 + seme % 5
		var idx := [0, 1, 2, 3, 4]
		idx.shuffle()
		M.nuova(idx.slice(0, n), seme)
		var prima: int = richieste
		await M.gioca()
		partite += 1
		var k := "vittoria" if M.diario.any(func(x): return x == "Voce 75") else ("sconfitta" if M.diario.any(func(x): return x == "Voce 78") else "senza scontro")
		esiti[k] = esiti.get(k, 0) + 1
		if not M.diario.any(func(x): return x == "Voce 85"):
			push_error("partita %d non arrivata alla voce 85" % seme)
			quit(1)
			return
		if seme <= 3:
			print("partita ", seme, " personaggi ", n, " richieste ", richieste - prima, " esito ", k)
	print("PARTITE ", partite, " RICHIESTE ", richieste, " ", esiti)
	quit(0)

## Gioca l'Atto 2 con l'interfaccia vera e salva schermate: viaggio, Accampamento, Segreti, combattimento sul Foglio 4.
extends Node

var fatte := {}
var passi := 0
var rnd := RandomNumberGenerator.new()

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	rnd.seed = 23
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	main.scelti = [0, 1, 2, 3] if OS.get_environment("LOE_PG") == "4" else [1, 4]
	Motore.rng.seed = 7
	Motore.nuova(main.scelti, 7)
	for g in Motore.s["pg"]:
		await Motore.effetto(g, "esp", 2)
		g["ferite"] = 1
		g["terrore"] = 1
	Motore.s["voce"] = 94
	Motore.s["atto"] = 2
	main._parti()
	var notti := 0
	while true:
		await get_tree().create_timer(0.12).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		passi += 1
		var tipo: String = r.get("tipo", "")
		var titolo := str(r.get("titolo", ""))
		var chiave := ""
		if titolo == "Viaggio verso Whitewell":
			chiave = "a2_viaggio"
		elif titolo == "Viaggia":
			chiave = "a2_viaggia"
		elif titolo.begins_with("Accampamento:"):
			chiave = "a2_campo"
		elif titolo.begins_with("Avanzamento") and tipo == "scelta":
			chiave = "a2_avanzamento"
		elif titolo.begins_with("Segreto di"):
			chiave = "a2_segreto"
		elif titolo == "Schieramento":
			chiave = "a2_schieramento"
		elif tipo == "scelta" and r.get("mano", false) and Motore.scontro != null:
			chiave = "a2_azione" if titolo.contains("azione") else "a2_reazione"
			if chiave == "a2_azione" and Motore.scontro.round_n >= 2 and not fatte.has("a2_azione_round2"):
				chiave = "a2_azione_round2"
		elif tipo == "tiro" and Motore.scontro != null:
			chiave = "a2_tiro"
		if chiave != "" and not fatte.has(chiave):
			fatte[chiave] = true
			await get_tree().create_timer(0.8).timeout
			await _foto(chiave)
		if tipo == "fine" or passi > 700 or (fatte.has("a2_azione_round2") and fatte.has("a2_reazione")):
			break
		var o: Array = r["opzioni"]
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla" and not str(o[i]["e"]).begins_with("Termina"):
				ok.append(i)
		if ok.is_empty():
			ok = [o.size() - 1]
		var i: int = ok[rnd.randi() % ok.size()]
		# si va incontro ai Fuorilegge dopo la prima notte, per fotografare il combattimento
		if titolo == "Viaggio verso Whitewell":
			i = 1
		elif titolo == "Viaggia":
			for k in ok:
				if o[k].get("luogo", "") == "Bear Peak" or (o[k].get("luogo", "") == "Campo ai Piedi dei Monti"):
					i = k
		elif Motore.s["voce"] == 144 and tipo == "scelta" and titolo == "Scegliete":
			i = 0
		Motore.rispondi(i)
	print("SCHERMATE ", fatte.keys(), " passi ", passi)
	get_tree().quit()

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [OS.get_environment("LOE_FOTO"), nome])

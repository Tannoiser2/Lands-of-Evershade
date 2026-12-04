## Combattimento con gli Scavatori (Foglio 3) con l'interfaccia vera: salva schermate.
extends Node

var fatte := {}
var passi := 0

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	main.scelti = [0, 1, 2, 3]
	Motore.rng.seed = 7
	Motore.nuova(main.scelti, 7, "aoh")
	Motore.s["voce"] = 71
	Motore.s["segni"].append("H")
	Motore.s["segni"].append("O")
	main._parti()
	while true:
		await get_tree().create_timer(0.2).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		passi += 1
		var tipo: String = r.get("tipo", "")
		var titolo := str(r.get("titolo", ""))
		var chiave := ""
		if titolo.begins_with("Schieramento") and not fatte.has("sch"):
			chiave = "sch"
		elif titolo.begins_with("%s" % "Movimento") and not fatte.has("mov"):
			chiave = "mov"
		elif titolo.contains("azione 1") and not fatte.has("az"):
			chiave = "az"
		if chiave != "":
			fatte[chiave] = true
			await get_tree().create_timer(0.8).timeout
			await _foto("scav_" + chiave)
		if passi > 40 or fatte.size() >= 3:
			break
		var o: Array = r["opzioni"]
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		if ok.is_empty():
			ok = [o.size() - 1]
		Motore.rispondi(ok[0] if tipo != "scelta" or not titolo.contains("azione") else ok[1] if ok.size() > 1 else ok[0])
	print("SCHERMATE ", fatte.keys(), " passi ", passi)
	get_tree().quit()

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [OS.get_environment("LOE_FOTO"), nome])

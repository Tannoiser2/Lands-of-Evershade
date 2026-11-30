## Gioca da solo con l'interfaccia vera e salva schermate dei momenti principali.
extends Node

var fatte := {}
var passi := 0
var rnd := RandomNumberGenerator.new()

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	rnd.seed = 11
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	await _foto("menu")
	main.scelti = [0, 1, 2, 3] if OS.get_environment("LOE_PG") == "4" else [1, 4]
	Motore.rng.seed = 5
	main._nuova()
	Motore.rng.seed = 5
	while true:
		await get_tree().create_timer(0.12).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		passi += 1
		var tipo: String = r.get("tipo", "")
		var chiave := tipo
		if tipo == "scelta" and r.get("mano", false):
			chiave = "azione" if str(r["titolo"]).contains("azione") else "reazione"
		elif tipo == "scelta" and Motore.s["scheda"] == 1 and r["opzioni"].size() >= 5:
			chiave = "inseguimento"
		elif tipo == "leggi" and str(r["testo"]).length() > 700:
			chiave = "leggi_lungo"
		elif tipo == "scelta" and r["opzioni"].size() == 4 and Motore.s["voce"] == 8:
			chiave = "scelta_lunga"
		if not fatte.has(chiave):
			fatte[chiave] = true
			await get_tree().create_timer(0.7).timeout
			await _foto(chiave)
		if tipo == "fine" or passi > 900:
			break
		var ok := []
		for i in r["opzioni"].size():
			if r["opzioni"][i].get("attiva", true) and r["opzioni"][i]["e"] != "Annulla" and not str(r["opzioni"][i]["e"]).begins_with("Termina"):
				ok.append(i)
		if ok.is_empty():
			ok = [r["opzioni"].size() - 1]
		Motore.rispondi(ok[rnd.randi() % ok.size()])
	print("SCHERMATE ", fatte.keys(), " passi ", passi)
	get_tree().quit()

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [OS.get_environment("LOE_FOTO"), nome])

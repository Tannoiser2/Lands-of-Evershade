## Fotografa il combattimento del Magazzino (Foglio 6) partendo dalla voce 201.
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
	Motore.rng.seed = 11
	Motore.nuova(main.scelti, 11)
	Motore.s["voce"] = int(OS.get_environment("LOE_VOCE")) if OS.get_environment("LOE_VOCE") != "" else 201
	Motore.s["atto"] = 3
	Motore.s["scheda"] = 5
	main._parti()
	while true:
		await get_tree().create_timer(0.15).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		passi += 1
		var tipo: String = r.get("tipo", "")
		if Motore.scontro != null and tipo == "scelta" and r.get("mano", false) and not fatte.has("m1") and Motore.scontro.round_n >= 1 and Motore.scontro.unita.size() > 6:
			fatte["m1"] = true
			await get_tree().create_timer(0.8).timeout
			await _foto(OS.get_environment("LOE_NOME"))
		if fatte.has("m1") or passi > 150 or tipo == "fine":
			break
		var o: Array = r["opzioni"]
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		Motore.rispondi(ok[0] if not ok.is_empty() else o.size() - 1)
	print("FATTO ", fatte.keys(), " passi ", passi)
	get_tree().quit()

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("LOE_FOTO"), nome])

## Gioca l'inizio dell'Atto 3 con l'interfaccia vera e salva schermate: colloquio con Cazad e Foglio 5.
extends Node

var fatte := {}
var passi := 0

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	main.scelti = [0, 1, 2, 3] if OS.get_environment("LOE_PG") == "4" else [1, 4]
	Motore.rng.seed = 7
	Motore.nuova(main.scelti, 7)
	Motore.s["voce"] = 90
	Motore.s["atto"] = 3
	main._parti()
	while true:
		await get_tree().create_timer(0.15).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		passi += 1
		var tipo: String = r.get("tipo", "")
		var titolo := str(r.get("titolo", ""))
		var chiave := ""
		if titolo == "Città di Whitewell":
			chiave = "a3_foglio5"
		elif titolo == "Viaggia":
			chiave = "a3_viaggia"
		elif tipo == "scelta" and int(Motore.s["voce"]) == 112:
			chiave = "a3_scelta112"
		elif tipo == "tiro":
			chiave = "a3_tiro"
		if chiave != "" and not fatte.has(chiave):
			fatte[chiave] = true
			await get_tree().create_timer(0.8).timeout
			await _foto(chiave)
		if tipo == "fine" or passi > 120 or (fatte.has("a3_viaggia") and fatte.has("a3_foglio5")):
			break
		var o: Array = r["opzioni"]
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		if ok.is_empty():
			ok = [o.size() - 1]
		var i: int = ok[0]
		if titolo == "Città di Whitewell" and not fatte.has("a3_viaggia"):
			i = o.size() - 2
		Motore.rispondi(i)
	print("SCHERMATE ", fatte.keys(), " passi ", passi)
	get_tree().quit()

func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [OS.get_environment("LOE_FOTO"), nome])

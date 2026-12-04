## Gioca da solo e segnala ogni schermata in cui qualcosa esce dalla finestra o il testo è tagliato.
extends Node
var rnd := RandomNumberGenerator.new()
var visti := {}

func _fuori(n: Node, w: Vector2, acc: Array) -> void:
	if n is Control and n.is_visible_in_tree() and not (n is SubViewportContainer):
		var r: Rect2 = n.get_global_rect()
		if r.size.x > 0 and (r.end.x > w.x + 2 or r.end.y > w.y + 2) and not (n is TextureRect and n.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and n.get_parent() is Control and false):
			acc.append("%s %s fine=%s" % [n.get_class(), n.name, r.end])
	for c in n.get_children():
		_fuori(c, w, acc)

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	rnd.seed = 3
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	main.scelti = [1, 4]
	Motore.rng.seed = 5
	Motore.nuova([1, 4], 5)
	if OS.get_environment("LOE_START") != "":
		Motore.s["voce"] = int(OS.get_environment("LOE_START"))
		Motore.s["atto"] = int(OS.get_environment("LOE_ATTO"))
		Motore.s["ora"] = 1
	main._parti()
	var passi := 0
	while passi < int(OS.get_environment("LOE_N")):
		await get_tree().create_timer(0.1).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		passi += 1
		await get_tree().process_frame
		await get_tree().process_frame
		var w := get_viewport().get_visible_rect().size
		var acc := []
		_fuori(main.libro if main.libro.visible else main.mano_sotto, w, acc)
		var tagl: bool = main.testo.visible and main.libro.visible and main.testo.get_content_height() > main.testo.size.y + 2
		if (not acc.is_empty() or tagl) and not visti.has(str(r.get("titolo", "")) + str(r.get("tipo", ""))):
			visti[str(r.get("titolo", "")) + str(r.get("tipo", ""))] = true
			print("PROBLEMA voce ", Motore.s["voce"], " tipo ", r.get("tipo", ""), " titolo ", r.get("titolo", ""), " testo_tagliato=", tagl, " fuori=", acc.slice(0, 3), " len=", str(r.get("testo", "")).length())
			get_viewport().get_texture().get_image().save_png("/tmp/problema_%d.png" % passi)
		if r.get("tipo", "") == "fine":
			break
		var ok := []
		for i in r["opzioni"].size():
			if r["opzioni"][i].get("attiva", true) and r["opzioni"][i]["e"] != "Annulla" and not str(r["opzioni"][i]["e"]).begins_with("Termina"):
				ok.append(i)
		if ok.is_empty():
			ok = [r["opzioni"].size() - 1]
		Motore.rispondi(ok[rnd.randi() % ok.size()])
	print("FATTO passi ", passi)
	get_tree().quit()

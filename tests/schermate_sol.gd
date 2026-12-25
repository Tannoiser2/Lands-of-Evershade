## Schermate con l'interfaccia vera: mappa del Foglio 1 e Agguato di Song of Luada, Pozzo Minerario di AoH.
extends Node

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.6).timeout
	if OS.get_environment("LOE_QUALE") == "menu":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/menu_0.png" % OS.get_environment("LOE_FOTO"))
		get_tree().quit()
		return
	var quale := OS.get_environment("LOE_QUALE")
	var max_scontro := 0
	main.scelti = [0, 1, 2, 3]
	Motore.rng.seed = 5
	Motore.nuova(main.scelti, 5, "aoh" if quale in ["105", "116"] else "sol")
	Motore.s["voce"] = {"mappa": -201, "terza": 119, "agguato": 87, "105": 306, "116": 369, "prep": 1}.get(quale, int(quale))
	if quale == "mappa" or quale == "agguato" or quale.begins_with("0"):
		Motore.s["scheda"] = 201
		Motore.s["gruppo"] = "Altopiano Scivoloso" if quale == "mappa" else "Affluente di Moonveil"
		Motore.s["segnalini"] = ["Nuovo Monastero", "Porta dei Dwergen"]
	if quale == "00203":
		Motore.s["voce"] = -203
		Motore.s["scheda"] = 203
		Motore.s["gruppo"] = "155"
		Motore.s["segnalini"] = ["145", "166", "166"]
		Motore.s["settimana"] = 3
		Motore.s["terreni_bonus"] = ["piane", "acque", "boschi", "monti"]
	if quale in ["quarta", "forgia", "dio", "0345", "00205", "blorc", "00208"]:
		Motore.s["voce"] = {"quarta": 201, "forgia": 351, "dio": 306, "0345": 345, "00205": -205, "blorc": 449, "00208": -208}[quale]
		Motore.s["scheda"] = 205
		Motore.s["gruppo"] = "345" if quale == "0345" else "210"
		Motore.s["segnalini"] = ["220", "225"]
		Motore.s["segni"] = ["U", "1", "4", "5", "7", "Leva 2", "Leva 3"]
		Motore.s["varchi"] = [["330", "340"], ["320", "250"], ["210", "310"]]
		Motore.s["pericolo"] = "230"
		Motore.s["candele_sol"] = 2
		Motore.s["mente_sol"] = 1
		if quale in ["blorc", "00208"]:
			Motore.s["scheda"] = 208
			Motore.s["gruppo"] = "843"
			Motore.s["segnalini"] = ["861", "854"]
			Motore.s["segni"] = ["A", "F", "J", "Q"]
			Motore.s["settimana"] = 2
			Motore.s["caccia"] = 3
			Motore.s["pericolo"] = ""
			Motore.s["terreni_bonus"] = ["piane", "acque", "boschi", "monti"]
		if quale == "dio":
			max_scontro = 30
	if quale == "00210":
		Dati.copione["900"] = [{"setup_sol10": 1}, {"fiducia10": "scudi", "n": 2}, {"fiducia10": "mente", "n": -1}, {"metti10": ["effetto", "Cripta"]}, {"metti10": ["missione", "Cripta"]}, {"metti10": ["terrore", "Campo di Mezzo"]}, {"metti10": ["segnalino", "Campo della Mente"]}, {"segnalino": "qui"}, {"foglio": 210}]
		Motore.s["voce"] = 900
		Motore.s["segni"] = ["A", "F", "J", "K", "U", "X", "1", "4"]
	if quale == "00213":
		Dati.copione["900"] = [{"setup_sol13": 1}, {"metti10": ["missione", "555"]}, {"metti10": ["missione", "523"]}, {"metti10": ["effetto", "563"]}, {"metti10": ["terrore", "524"]}, {"segnalino": "546"}, {"marca_sol": "3"}, {"marca_sol": "7"}, {"gruppo_spazio8": "543"}, {"foglio": 213}]
		Motore.s["voce"] = 900
	if quale == "assedio":
		Motore.s["segni"] = ["A", "F", "X"]
		Motore.s["sacca6"] = ["barricate", "imboscate", "trappole", "difensori", "scale"]
		Motore.s["voce"] = 731
	if quale == "00214":
		Dati.copione["900"] = [{"setup_sol14": 1}, {"foglio": 214}]
		Motore.s["voce"] = 900
	if quale in ["finaleA", "finaleB"]:
		Motore.s["voce"] = 852 if quale == "finaleA" else 857
	if quale == "0696":
		Dati.copione["900"] = [{"setup_sol10": 1}, {"metti10": ["effetto", "Cripta"]}, {"metti10": ["effetto", "Giardino"]}, {"preparativi10": 1}, {"vai": 696}]
		Motore.s["voce"] = 900
	main._parti()
	var n := 0
	var foto := 0
	var max_foto := 14 if quale in ["assedio", "finaleA", "finaleB"] else 8
	while n < 60 and foto < max_foto:
		await get_tree().create_timer(0.15).timeout
		var r: Dictionary = Motore.richiesta
		if r.is_empty():
			continue
		n += 1
		var t: String = r.get("tipo", "")
		var tit: String = r.get("titolo", "")
		if (quale in ["mappa", "terza"]) or quale.begins_with("0") or (quale == "prep" and t == "scelta") or tit.begins_with("Agguato") or quale == "quarta" or (quale in ["assedio", "finaleA", "finaleB"] and (n < 6 or n % 3 == 1)) or tit.contains("azione") or tit.contains("Azione") or (t == "casella" and foto < 2):
			await get_tree().create_timer(0.7).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [OS.get_environment("LOE_FOTO"), quale, foto])
			foto += 1
		var o: Array = r["opzioni"]
		var ok := []
		for i in o.size():
			if o[i].get("attiva", true) and o[i]["e"] != "Annulla":
				ok.append(i)
		if quale == "00214" and tit == "Infiltrazione":
			Motore.rispondi(1 if n < 8 else 0)
			continue
		if quale == "00213" and tit == "Sulle sue tracce":
			Motore.rispondi(1)
			continue
		Motore.rispondi(ok[3] if quale == "mappa" and ok.size() == 4 else (ok[-1] if quale in ["terza", "00203", "00208"] and o.size() == 3 and (tit.begins_with("Seguendo") or tit.begins_with("Viaggio")) else ok[0]))
	print("FOTO ", quale, " ", foto)
	get_tree().quit()

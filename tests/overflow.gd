## Controlla che ogni pagina di testo stia nella finestra (eventualmente divisa in parti).
extends Node

var _pagine: Array = []

func _raccogli(x) -> void:
	if x is Array:
		var tutte := true
		for e in x:
			if not (e is String):
				tutte = false
		if tutte and x.size() > 0:
			var cur := ""
			for t in x:
				for pezzo in Motore._spezza(t):
					if cur != "" and cur.length() + pezzo.length() > Motore.PAGINA:
						_pagine.append(cur)
						cur = ""
					cur += ("\n\n" if cur != "" else "") + pezzo
			if cur != "":
				_pagine.append(cur)
		else:
			for e in x:
				_raccogli(e)
	elif x is Dictionary:
		for k in x:
			_raccogli(x[k])

func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	main.scelti = [1, 4]
	main._nuova()
	await get_tree().create_timer(0.5).timeout
	for f in ["atto1", "atto2", "atto3", "atto4", "atto5"]:
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % f))
		_raccogli(d)
	var lunghe: Array = _pagine.filter(func(p): return p.length() > 560)
	lunghe.sort_custom(func(a, b): return a.length() > b.length())
	_pagine = lunghe.slice(0, 40)
	var ko := 0
	var parti_tot := 0
	var peggiore := 0.0
	for i in _pagine.size():
		Motore.richiesta = {"tipo": "leggi", "titolo": "Voce 1", "testo": _pagine[i], "pagina": [1, 1], "opzioni": [{"e": "Continua"}]}
		main._mostra()
		for k in 3:
			await get_tree().process_frame
		var n := 1
		while true:
			await get_tree().process_frame
			var h: float = main.testo.get_content_height()
			var al: float = main.testo.size.y
			if h > al + 2:
				ko += 1
				peggiore = max(peggiore, h - al)
				print("TAGLIATO pagina ", i, " parte ", n, " h=", h, " alto=", al, " :: ", _pagine[i].substr(0, 60))
			if main._resto.is_empty():
				break
			main._avanti(0)
			n += 1
		parti_tot += n - 1
	print("PAGINE ", _pagine.size(), " divise_in_piu: ", parti_tot, " TAGLIATE ", ko, " peggiore ", peggiore)
	get_tree().quit()

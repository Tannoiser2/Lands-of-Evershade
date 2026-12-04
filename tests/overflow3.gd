## Prova di stress: le scelte più lunghe di tutti gli atti devono stare nella pagina.
extends Node
var scelte: Array = []

func _cerca(x) -> void:
	if x is Dictionary:
		if x.has("scelta") and x["scelta"] is Array:
			var ops := []
			var tot := 0
			for o in x["scelta"]:
				if o is Dictionary and o.has("e"):
					ops.append({"e": str(o["e"])})
					tot += str(o["e"]).length()
			if ops.size() > 0:
				scelte.append([tot, ops])
		for k in x:
			_cerca(x[k])
	elif x is Array:
		for e in x:
			_cerca(e)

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
		_cerca(JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % f)))
	scelte.sort_custom(func(a, b): return a[0] > b[0])
	var w := get_viewport().get_visible_rect().size
	print("FINESTRA ", w, " scelte ", scelte.size())
	var ko := 0
	for i in 12:
		var ops: Array = scelte[i][1]
		Motore.richiesta = {"tipo": "scelta", "titolo": "Voce 1", "testo": "Il sacerdote vi guarda a lungo, le mani intrecciate sul grembo. Dietro di lui le candele tremano nella corrente d'aria che sale dalle fosse, e nessuno dei presenti osa parlare. Alla fine alza gli occhi: la somma richiesta è alta, ma non impossibile per chi ha lavorato bene negli ultimi giorni. Che cosa fate?", "opzioni": ops}
		main._mostra()
		for k in 4:
			await get_tree().process_frame
		await get_tree().create_timer(0.3).timeout
		var fine: float = main.opzioni.get_global_rect().end.y
		var min_y: float = main.libro.get_combined_minimum_size().y
		print("testo_h=", main.testo.size.y, " contenuto=", main.testo.get_content_height(), " scelta ", i, " lettere ", scelte[i][0], " n=", ops.size(), " opzioni_fine_y=", fine, " min_libro=", min_y)
		if fine > w.y + 1 or min_y > w.y + 1:
			ko += 1
			get_viewport().get_texture().get_image().save_png("/tmp/scelta_%d.png" % i)
	print("KO ", ko)
	get_tree().quit()

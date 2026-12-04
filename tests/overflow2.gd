extends Node
func _ready() -> void:
	Net.offline = true
	Motore.prove = true
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	main.scelti = [1, 4]
	main._nuova()
	await get_tree().create_timer(0.5).timeout
	var lungo := "Rifiutate di pagare: il sacerdote annuisce cupo e dice che il corpo di Lioreth finirà nelle fosse dove ogni settimana si seppelliscono mendicanti, vagabondi e criminali"
	Motore.richiesta = {"tipo": "scelta", "titolo": "Voce 83", "testo": "Il sacerdote chiede una somma. Che cosa fate? " + lungo, "opzioni": [{"e": lungo}, {"e": lungo}, {"e": "Pagate"}, {"e": lungo}]}
	main._mostra()
	for k in 6:
		await get_tree().process_frame
	var w := get_viewport().get_visible_rect().size
	print("FINESTRA ", w, " libro x=", main.libro.global_position.x, " largo=", main.libro.size.x, " destra=", main.libro.global_position.x + main.libro.size.x)
	print("OPZIONI h=", main.opzioni.size, " testo h=", main.testo.size, " contenuto=", main.testo.get_content_height(), " libro y fine=", main.libro.global_position.y + main.libro.size.y)
	var img := get_viewport().get_texture().get_image()
	img.save_png("/tmp/ov2_%d.png" % int(w.x))
	get_tree().quit()

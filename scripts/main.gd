## Interfaccia: tavolo 3D a sinistra, libro dell'avventura a destra, Gruppo in basso. Tutto in una pagina, senza scorrere.
extends Control

const Tavolo := preload("res://scripts/tavolo.gd")
const ORO := Color("d9b36a")
const PERGAMENA := Color("efe3c8")
const INCHIOSTRO := Color("2a2118")
const NOTTE := Color("10131c")

var f_titoli: Font
var f_testo: Font
var f_corsivo: Font
var tavolo: Node3D
var vista: SubViewportContainer
var sub: SubViewport
var titolo: Label
var pagina: Label
var testo: RichTextLabel
var dadi_box: HBoxContainer
var mano: HBoxContainer
var opzioni: VBoxContainer
var gruppo: HBoxContainer
var barra: Label
var nemici_box: HBoxContainer
var menu: Control
var diario_pannello: PanelContainer
var diario_testo: Label
var diario_pagina := 0
var scelti := [0, 1]
var messaggio: Label
var campo_codice: LineEdit

func _ready() -> void:
	f_titoli = load("res://assets/font/Cinzel.ttf")
	f_testo = load("res://assets/font/EBGaramond.ttf")
	f_corsivo = load("res://assets/font/EBGaramond-Italic.ttf")
	var tema := Theme.new()
	tema.default_font = f_testo
	tema.default_font_size = 24
	theme = tema
	_costruisci()
	Motore.richiesta_cambiata.connect(_mostra)
	Motore.aggiornato.connect(_stato)
	_menu()

func _stile(colore: Color, bordo: Color, raggio := 10, margine := 14) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = colore
	st.border_color = bordo
	st.set_border_width_all(2)
	st.set_corner_radius_all(raggio)
	st.set_content_margin_all(margine)
	return st

func _etichetta(t: String, dim: int, colore: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", dim)
	l.add_theme_color_override("font_color", colore)
	if font:
		l.add_theme_font_override("font", font)
	return l

func _bottone(t: String, dim := 23) -> Button:
	var b := Button.new()
	b.text = t
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(320, 46)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", dim)
	b.add_theme_color_override("font_color", INCHIOSTRO)
	b.add_theme_color_override("font_hover_color", INCHIOSTRO)
	b.add_theme_color_override("font_pressed_color", INCHIOSTRO)
	b.add_theme_color_override("font_focus_color", INCHIOSTRO)
	b.add_theme_color_override("font_disabled_color", Color(0.35, 0.3, 0.25, 0.75))
	b.add_theme_stylebox_override("normal", _stile(Color("d8c59a"), Color("8a6d3b"), 8, 10))
	b.add_theme_stylebox_override("hover", _stile(Color("e6d5ab"), Color("b8894a"), 8, 10))
	b.add_theme_stylebox_override("pressed", _stile(Color("c4ae80"), Color("8a6d3b"), 8, 10))
	b.add_theme_stylebox_override("disabled", _stile(Color("b9ad93"), Color("8c8372"), 8, 10))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b

func _costruisci() -> void:
	var sfondo := ColorRect.new()
	sfondo.color = NOTTE
	sfondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sfondo)
	var riga := HBoxContainer.new()
	riga.set_anchors_preset(Control.PRESET_FULL_RECT)
	riga.add_theme_constant_override("separation", 0)
	add_child(riga)
	# --- sinistra: tavolo, con barra in alto e Gruppo in basso ---
	var sin := VBoxContainer.new()
	sin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sin.size_flags_stretch_ratio = 1.55
	sin.add_theme_constant_override("separation", 0)
	riga.add_child(sin)
	var alto := PanelContainer.new()
	alto.add_theme_stylebox_override("panel", _stile(Color("171b27"), Color("3a3324"), 0, 10))
	sin.add_child(alto)
	var ha := HBoxContainer.new()
	ha.add_theme_constant_override("separation", 18)
	alto.add_child(ha)
	ha.add_child(_etichetta("Lands of Evershade", 30, ORO, f_titoli))
	barra = _etichetta("", 22, PERGAMENA)
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.clip_text = true
	ha.add_child(barra)
	for nome in ["Diario", "Menu"]:
		var b := _bottone(nome, 21)
		b.custom_minimum_size = Vector2(120, 42)
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(_diario if nome == "Diario" else _torna_menu)
		ha.add_child(b)
	vista = SubViewportContainer.new()
	vista.stretch = true
	vista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vista.mouse_filter = Control.MOUSE_FILTER_STOP
	sin.add_child(vista)
	sub = SubViewport.new()
	sub.msaa_3d = Viewport.MSAA_2X
	sub.handle_input_locally = false
	vista.add_child(sub)
	tavolo = Tavolo.new()
	sub.add_child(tavolo)
	tavolo.cella_scelta.connect(func(i): Motore.rispondi(i))
	vista.gui_input.connect(func(ev):
		tavolo.gesto(ev, float(sub.size.x) / max(1.0, vista.size.x)))
	nemici_box = HBoxContainer.new()
	nemici_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	nemici_box.position = Vector2(12, 12)
	nemici_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nemici_box.add_theme_constant_override("separation", 10)
	vista.add_child(nemici_box)
	var basso := PanelContainer.new()
	basso.add_theme_stylebox_override("panel", _stile(Color("171b27"), Color("3a3324"), 0, 8))
	sin.add_child(basso)
	gruppo = HBoxContainer.new()
	gruppo.add_theme_constant_override("separation", 8)
	basso.add_child(gruppo)
	# --- destra: il libro ---
	var libro := PanelContainer.new()
	libro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	libro.custom_minimum_size = Vector2(620, 0)
	libro.add_theme_stylebox_override("panel", _stile(PERGAMENA, Color("8a6d3b"), 0, 22))
	riga.add_child(libro)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	libro.add_child(col)
	var testa := HBoxContainer.new()
	col.add_child(testa)
	titolo = _etichetta("", 30, Color("6b3d14"), f_titoli)
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titolo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titolo.custom_minimum_size = Vector2(300, 0)
	testa.add_child(titolo)
	pagina = _etichetta("", 20, Color("7a6a50"))
	testa.add_child(pagina)
	testo = RichTextLabel.new()
	testo.bbcode_enabled = false
	testo.scroll_active = false
	testo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	testo.custom_minimum_size = Vector2(400, 60)
	testo.add_theme_color_override("default_color", INCHIOSTRO)
	testo.add_theme_font_override("normal_font", f_testo)
	testo.add_theme_constant_override("line_separation", 3)
	col.add_child(testo)
	dadi_box = HBoxContainer.new()
	dadi_box.add_theme_constant_override("separation", 18)
	col.add_child(dadi_box)
	mano = HBoxContainer.new()
	mano.add_theme_constant_override("separation", 6)
	col.add_child(mano)
	opzioni = VBoxContainer.new()
	opzioni.add_theme_constant_override("separation", 7)
	col.add_child(opzioni)
	# --- diario ---
	diario_pannello = PanelContainer.new()
	diario_pannello.visible = false
	diario_pannello.set_anchors_preset(Control.PRESET_CENTER)
	diario_pannello.custom_minimum_size = Vector2(900, 760)
	diario_pannello.position = Vector2(-450, -380)
	diario_pannello.add_theme_stylebox_override("panel", _stile(PERGAMENA, Color("8a6d3b"), 12, 24))
	add_child(diario_pannello)
	var dc := VBoxContainer.new()
	diario_pannello.add_child(dc)
	dc.add_child(_etichetta("Diario", 30, Color("6b3d14"), f_titoli))
	diario_testo = _etichetta("", 22, INCHIOSTRO)
	diario_testo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	diario_testo.custom_minimum_size = Vector2(840, 580)
	diario_testo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	diario_testo.clip_text = true
	dc.add_child(diario_testo)
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 10)
	dc.add_child(dh)
	for nome in ["Precedenti", "Successive", "Chiudi"]:
		var b := _bottone(nome, 21)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(200, 44)
		b.pressed.connect(_diario_tasto.bind(nome))
		dh.add_child(b)
	Motore.diario_cambiato.connect(func():
		if diario_pannello.visible:
			_diario_riempi())

## ---------- menu ----------

func _menu() -> void:
	if menu:
		menu.queue_free()
	menu = ColorRect.new()
	(menu as ColorRect).color = Color(0.04, 0.05, 0.08, 0.93)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(centro)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(1180, 0)
	p.add_theme_stylebox_override("panel", _stile(PERGAMENA, Color("8a6d3b"), 14, 30))
	centro.add_child(p)
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 14)
	p.add_child(c)
	var t := _etichetta("Lands of Evershade", 54, Color("6b3d14"), f_titoli)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(t)
	var st := _etichetta("Into the Whitewell · Capitolo I, Atti 1 e 2", 26, INCHIOSTRO, f_corsivo)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(st)
	c.add_child(_etichetta("Scegliete da 2 a 5 Personaggi", 26, Color("6b3d14"), f_titoli))
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 10)
	c.add_child(riga)
	for i in Dati.PERSONAGGI.size():
		var g: Dictionary = Dati.PERSONAGGI[i]
		var b := _bottone("%s\n%s %s\nFOR %d  AGI %d\nINT %d  CAR %d\nPF %d  MOB %d" % [g["nome"], g["stirpe"], g["prof"], g["att"]["FOR"], g["att"]["AGI"], g["att"]["INT"], g["att"]["CAR"], g["pf"], g["mob"]], 21)
		b.toggle_mode = true
		b.button_pressed = scelti.has(i)
		b.custom_minimum_size = Vector2(200, 190)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		var acceso := _stile(Dati.COLORI[i].lightened(0.55), Dati.COLORI[i].darkened(0.2), 8, 10)
		acceso.set_border_width_all(4)
		b.add_theme_stylebox_override("pressed", acceso)
		b.toggled.connect(func(on):
			if on and not scelti.has(i):
				scelti.append(i)
			elif not on:
				scelti.erase(i))
		riga.add_child(b)
	var nuova := _bottone("Nuova avventura", 26)
	nuova.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nuova.pressed.connect(_nuova)
	c.add_child(nuova)
	c.add_child(_etichetta("Riprendi una campagna", 26, Color("6b3d14"), f_titoli))
	var cfg := ConfigFile.new()
	cfg.load("user://campagne.cfg")
	var salvate := []
	if cfg.has_section("c"):
		for k in cfg.get_section_keys("c"):
			var v: Dictionary = cfg.get_value("c", k)
			salvate.append([int(v.get("aggiornata", 0)), k, v])
	salvate.sort_custom(func(a, b): return a[0] > b[0])
	var rs := HBoxContainer.new()
	rs.add_theme_constant_override("separation", 10)
	c.add_child(rs)
	for e in salvate.slice(0, 3):
		var b := _bottone("%s\n%s · voce %d" % [e[1], e[2].get("nome", ""), int(e[2].get("voce", 1))], 20)
		b.custom_minimum_size = Vector2(300, 70)
		b.pressed.connect(_riprendi.bind(e[1]))
		rs.add_child(b)
	var rc := HBoxContainer.new()
	rc.add_theme_constant_override("separation", 10)
	c.add_child(rc)
	campo_codice = LineEdit.new()
	campo_codice.placeholder_text = "Codice di una campagna salvata online"
	campo_codice.custom_minimum_size = Vector2(520, 50)
	campo_codice.max_length = 6
	campo_codice.add_theme_font_size_override("font_size", 24)
	rc.add_child(campo_codice)
	var carica := _bottone("Carica dal codice", 22)
	carica.alignment = HORIZONTAL_ALIGNMENT_CENTER
	carica.pressed.connect(func(): _riprendi(campo_codice.text.strip_edges().to_upper()))
	rc.add_child(carica)
	messaggio = _etichetta("", 22, Color("8a2a1a"))
	messaggio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	messaggio.custom_minimum_size = Vector2(900, 30)
	c.add_child(messaggio)

func _nuova() -> void:
	if scelti.size() < 2:
		messaggio.text = "Servono almeno 2 Personaggi."
		return
	scelti.sort()
	Motore.nuova(scelti)
	_parti()

func _riprendi(cod: String) -> void:
	if cod.length() != 6:
		messaggio.text = "Il codice è di 6 caratteri."
		return
	var dati = null
	var f := FileAccess.open("user://campagna_%s.json" % cod, FileAccess.READ)
	if f:
		dati = JSON.parse_string(f.get_as_text())
	if not (dati is Dictionary):
		messaggio.text = "Cerco la campagna online..."
		dati = await Net.carica_campagna(cod)
	if not (dati is Dictionary):
		messaggio.text = "Campagna non trovata."
		return
	if dati.get("fine_avventura", false):
		messaggio.text = "Questa campagna ha già concluso l'avventura Into the Whitewell."
		return
	if dati.get("finito", false) and int(dati.get("atto", 1)) > 1:
		messaggio.text = "Questa campagna ha già concluso l'Atto 2: l'Atto 3 non è ancora disponibile."
		return
	Motore.carica(dati, cod)
	_parti()

func _parti() -> void:
	menu.queue_free()
	menu = null
	_stato()
	tavolo.aggiorna()
	await Motore.gioca()
	_menu()

func _torna_menu() -> void:
	if menu == null and not Motore.in_corso:
		_menu()
	elif menu == null:
		get_tree().reload_current_scene()

## ---------- richieste del motore ----------

func _mostra() -> void:
	var r: Dictionary = Motore.richiesta
	for n in opzioni.get_children() + dadi_box.get_children() + mano.get_children():
		n.queue_free()
	if r.is_empty():
		return
	titolo.text = r.get("titolo", "")
	var pg: Array = r.get("pagina", [])
	pagina.text = "pagina %d di %d" % [pg[0], pg[1]] if pg.size() == 2 and pg[1] > 1 else ""
	testo.text = r.get("testo", "")
	testo.visible = testo.text != ""
	var narr: bool = r.get("tipo", "") == "leggi"
	testo.add_theme_font_size_override("normal_font_size", 28 if narr else 24)
	for d in r.get("dadi", []):
		dadi_box.add_child(_dadi(d, int(r.get("diff", 7))))
	if r.get("mano", false):
		_mano(str(r.get("attivo", "")))
	var o: Array = r.get("opzioni", [])
	var dim := 23 if o.size() <= 6 else 20
	for i in o.size():
		var b := _bottone(o[i]["e"], dim)
		b.disabled = not o[i].get("attiva", true)
		b.pressed.connect(Motore.rispondi.bind(i))
		opzioni.add_child(b)
	_stato()
	_adatta.call_deferred()

## Riduce il corpo del testo finché sta nella pagina: niente barre di scorrimento.
func _adatta() -> void:
	if not testo.visible:
		return
	await get_tree().process_frame
	var dim: int = testo.get_theme_font_size("normal_font_size")
	while dim > 17 and testo.get_content_height() > testo.size.y:
		dim -= 1
		testo.add_theme_font_size_override("normal_font_size", dim)
		await get_tree().process_frame

func _dadi(d: Dictionary, diff: int) -> Control:
	var v := VBoxContainer.new()
	v.add_child(_etichetta(d["nome"], 20, INCHIOSTRO, f_titoli))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	v.add_child(h)
	for x in d["valori"]:
		var p := PanelContainer.new()
		var ok: bool = x >= diff or x == 12
		var st := _stile(d["colore"] if ok else Color("9c927f"), Color("f4d98a") if x == 12 else (Color("7a1f14") if x == 1 else INCHIOSTRO), 9, 4)
		st.set_border_width_all(4 if x == 12 or x == 1 else 2)
		p.add_theme_stylebox_override("panel", st)
		p.custom_minimum_size = Vector2(46, 46)
		var l := _etichetta(str(x), 24, Color.WHITE if ok else INCHIOSTRO, f_titoli)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		h.add_child(p)
	return v

## Le carte Azione del Personaggio attivo: quelle usate sono sul lato scuro.
func _mano(nome: String) -> void:
	if Motore.scontro == null:
		return
	for g in Motore.vivi():
		if g["nome"] != nome:
			continue
		for c in g["carte"]:
			var k: Dictionary = Dati.CARTE[c]
			if k["tipo"] == "att" and k["arma"] != g["arma"]:
				continue
			var scura: bool = Motore.scontro.usate.get(nome, []).has(c)
			var t := TextureRect.new()
			var percorso := "res://assets/img/%s%s.webp" % [c, "_r" if scura else ""]
			if not ResourceLoader.exists(percorso):
				percorso = "res://assets/img/%s.webp" % c
			t.texture = load(percorso)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.custom_minimum_size = Vector2(110, 104)
			t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mano.add_child(t)

## ---------- stato: barra in alto, Gruppo, Nemici ----------

func _stato() -> void:
	var s: Dictionary = Motore.s
	for n in gruppo.get_children() + nemici_box.get_children():
		n.queue_free()
	if s.is_empty():
		barra.text = ""
		return
	var segni: Array = s["segni"]
	var pezzi := ["Voce %d" % s["voce"] if int(s["voce"]) >= 0 else "Foglio %d" % -int(s["voce"])]
	if int(s.get("scheda", 0)) == 5 or int(s.get("scheda", 0)) == 8:
		if int(s.get("ora", -1)) >= 0:
			pezzi.append("Ora: %s" % Dati.ORE[clampi(int(s["ora"]), 0, 6)])
		pezzi.append("Brill: %d" % Motore.brill_totali())
	elif int(s.get("scheda", 0)) == 3:
		pezzi.append("Tempo: Fine" if int(s.get("giorni", -1)) == 0 else ("Giorni: %d" % int(s["giorni"]) if int(s.get("giorni", -1)) > 0 else "Senza Tempo"))
		pezzi.append("Brill: %d" % Motore.brill_totali())
	pezzi.append("Segni: %s" % (", ".join(segni) if not segni.is_empty() else "nessuno"))
	pezzi.append(Motore.codice)
	barra.text = "   ·   ".join(pezzi)
	var attivo: String = str(Motore.richiesta.get("attivo", ""))
	for g in s["pg"]:
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.custom_minimum_size = Vector2(190, 0)
		var col: Color = Dati.COLORI[g["i"]]
		var st := _stile(Color("20253300") if false else Color("202533"), col if g["nome"] != attivo else ORO, 8, 8)
		st.set_border_width_all(4 if g["nome"] == attivo else 2)
		p.add_theme_stylebox_override("panel", st)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		p.add_child(v)
		var n := _etichetta(g["nome"], 24, col.lightened(0.45), f_titoli)
		n.clip_text = true
		n.custom_minimum_size = Vector2(170, 0)
		v.add_child(n)
		var r1 := _etichetta("PF %d/%d   Fato %d" % [g["pf"], g["pfmax"], g["fato"]], 21, PERGAMENA)
		r1.clip_text = true
		r1.custom_minimum_size = Vector2(170, 0)
		v.add_child(r1)
		var extra := "Terrore %d   Favori %d" % [g["terrore"], g["favori"]]
		if g["ferite"] + g["traumi"] > 0:
			extra += "   Ferite %d" % (g["ferite"] + g["traumi"])
		var r2 := _etichetta(extra, 19, Color("b9ad93"))
		r2.clip_text = true
		r2.custom_minimum_size = Vector2(170, 0)
		v.add_child(r2)
		var r3 := _etichetta("%s · %s" % ["Clava" if g["arma"] == "mischia" else "Fionda", g["prof"]], 18, Color("8f8672"))
		r3.clip_text = true
		r3.custom_minimum_size = Vector2(170, 0)
		v.add_child(r3)
		gruppo.add_child(p)
	if Motore.scontro != null:
		var sc = Motore.scontro
		for e in sc.linea:
			var img: String = Dati.NEMICI[e]["carta"] if sc.generico else {"melmosi": "E02", "assassino": "E01", "raduno": "EC01"}[e]
			var b := VBoxContainer.new()
			b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var t := TextureRect.new()
			t.texture = load("res://assets/img/%s.webp" % img)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.custom_minimum_size = Vector2(120, 168)
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if sc.nemici_attivi.has(e):
				t.modulate = Color(0.55, 0.55, 0.6)
			b.add_child(t)
			var d := ""
			if sc.generico:
				var vivi_e: Array = sc.unita.filter(func(u): return u["tipo"] == "nemico" and u["id"] == e)
				if e == "barili":
					d = "barili usati: %d di 4" % sc.barili_bloccati
				elif e == "valerius2":
					d = "marcatori: %d" % sc.marcatori
				elif Dati.NEMICI[e].get("elite", false):
					d = "PF %d/%d" % [vivi_e[0]["pf"], vivi_e[0]["pfmax"]] if not vivi_e.is_empty() else "sconfitto"
				elif e == "scagnozzo" or e == "divling" or e == "servitore" or e == "guardia":
					d = "in campo: %d" % vivi_e.size()
				elif e == "spinta":
					d = "marcatori: %d" % sc.spinte
				if not Dati.NEMICI[e].get("ambiente", false) and vivi_e.is_empty():
					t.modulate = Color(0.35, 0.35, 0.38)
			elif e == "assassino":
				d = "PF %d di %d" % [max(0, sc.pf_assassino), sc.pf_assassino_max]
			elif e == "melmosi":
				d = "%d in campo" % sc.unita.filter(func(u): return u["tipo"] == "melmoso").size()
			var l := _etichetta(d, 20, PERGAMENA, f_titoli)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.custom_minimum_size = Vector2(120, 0)
			b.add_child(l)
			nemici_box.add_child(b)

## ---------- diario ----------

func _diario() -> void:
	diario_pannello.visible = not diario_pannello.visible
	diario_pagina = 0
	_diario_riempi()

func _diario_riempi() -> void:
	var per := 16
	var tot: int = Motore.diario.size()
	var fine: int = max(0, tot - diario_pagina * per)
	var inizio: int = max(0, fine - per)
	diario_testo.text = "\n".join(Motore.diario.slice(inizio, fine)) if tot > 0 else "Ancora nessun evento."

func _diario_tasto(nome: String) -> void:
	if nome == "Chiudi":
		diario_pannello.visible = false
	elif nome == "Precedenti" and (diario_pagina + 1) * 16 < Motore.diario.size():
		diario_pagina += 1
	elif nome == "Successive" and diario_pagina > 0:
		diario_pagina -= 1
	_diario_riempi()

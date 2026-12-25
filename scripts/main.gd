## Interfaccia: tavolo 3D a sinistra, libro dell'avventura a destra, Gruppo in basso. Tutto in una pagina, senza scorrere.
## Stile: pietra scura e oro per il tavolo, pergamena e inchiostro per il libro, luce pallida di Divinum.
extends Control

const Tavolo := preload("res://scripts/tavolo.gd")
const ORO := Color("d9b36a")
const ORO_CHIARO := Color("f0d38a")
const ORO_SCURO := Color("78592c")
const PERGAMENA := Color("efe3c8")
const INCHIOSTRO := Color("2a2118")
const INCH_ROSSO := Color("6e1f14")
const NOTTE := Color("0d0f16")
const DIVINUM := Color("8fe3d8")
const UI := "res://assets/ui/"

var f_titoli: Font      # Cinzel Decorative: titoli e logo
var f_maiusc: Font      # Cinzel: nomi ed etichette
var f_testo: Font       # Cardo: testo del libro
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
var barra: HFlowContainer
var nemici_box: HBoxContainer
var libro: PanelContainer
var dorso: ColorRect
var _bottoni: Array = []
var compatto := false
var _resto: Array = []
var _gen := 0
var _n_parti := 0
var _parte := 0
var _pagina_base := ""
var mano_sotto: PanelContainer
var mano_sotto_box: HBoxContainer
var carte_sotto := false
var btn_carte: Button
var menu: Control
var diario_pannello: Control
var diario_testo: Label
var diario_pagina := 0
var scelti := [0, 1]
var messaggio: Label
var campo_codice: LineEdit
var _tex_cache := {}

func _ready() -> void:
	f_titoli = load("res://assets/font/CinzelDeco.woff2")
	f_maiusc = load("res://assets/font/CinzelBold.woff2")
	f_testo = load("res://assets/font/Cardo.woff2")
	f_corsivo = load("res://assets/font/CardoItalic.woff2")
	var cf := ConfigFile.new()
	cf.load("user://impostazioni.cfg")
	carte_sotto = bool(cf.get_value("ui", "carte_sotto", false)) or OS.get_environment("LOE_CARTE_SOTTO") == "1"
	var tema := Theme.new()
	tema.default_font = f_testo
	tema.default_font_size = 24
	tema.set_stylebox("normal", "LineEdit", _piatto(Color("14161f"), ORO_SCURO, 6, 10))
	tema.set_stylebox("focus", "LineEdit", _piatto(Color("1b1e2a"), ORO_CHIARO, 6, 10))
	tema.set_color("font_color", "LineEdit", PERGAMENA)
	tema.set_color("font_placeholder_color", "LineEdit", Color("8f8672"))
	tema.set_color("caret_color", "LineEdit", ORO_CHIARO)
	theme = tema
	_costruisci()
	Motore.richiesta_cambiata.connect(_mostra)
	Motore.aggiornato.connect(_stato)
	_menu()

## ---------- mattoncini grafici ----------

func _tx(nome: String) -> Texture2D:
	if not _tex_cache.has(nome):
		_tex_cache[nome] = load(UI + nome)
	return _tex_cache[nome]

func _piatto(colore: Color, bordo: Color, raggio := 8, margine := 12, spessore := 2) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = colore
	st.border_color = bordo
	st.set_border_width_all(spessore)
	st.set_corner_radius_all(raggio)
	st.set_content_margin_all(margine)
	return st

## Riquadro a 9 fette dalle texture generate (tools/grafica.py).
func _fetta(nome: String, m := 34, cm_o := 16, cm_v := 10) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = _tx(nome)
	st.set_texture_margin_all(m)
	st.content_margin_left = cm_o
	st.content_margin_right = cm_o
	st.content_margin_top = cm_v
	st.content_margin_bottom = cm_v
	return st

func _etichetta(t: String, dim: int, colore: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", dim)
	l.add_theme_color_override("font_color", colore)
	if font:
		l.add_theme_font_override("font", font)
	return l

func _ombra(l: Label, colore := Color(0, 0, 0, 0.8), d := 2) -> Label:
	l.add_theme_color_override("font_shadow_color", colore)
	l.add_theme_constant_override("shadow_offset_x", d)
	l.add_theme_constant_override("shadow_offset_y", d)
	return l

func _icona(nome: String, lato := 24) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _tx("i_%s.png" % nome)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(lato, lato)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

## Icona + numero (PF, Fato, Terrore...).
func _stat(icona: String, valore: String, colore := PERGAMENA, dim := 22) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 3)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_icona(icona, dim))
	var l := _etichetta(valore, dim, colore, f_maiusc)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(l)
	return h

func _divisore() -> TextureRect:
	var t := TextureRect.new()
	t.texture = _tx("divisore.png")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(200, 24)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

## Bottone su pergamena (scelte del libro) o su pietra (comandi del tavolo).
func _bottone(t: String, dim := 25, scuro := false) -> Button:
	var b := Button.new()
	b.text = t
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(320, 52)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", dim)
	var base: Color = ORO_CHIARO if scuro else INCHIOSTRO
	for c in ["font_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, base)
	b.add_theme_color_override("font_hover_color", Color.WHITE if scuro else Color("000000"))
	b.add_theme_color_override("font_disabled_color", Color(0.38, 0.32, 0.26, 0.8) if not scuro else Color(0.5, 0.48, 0.42))
	if scuro:
		b.add_theme_stylebox_override("normal", _fetta("btn_scuro.png", 30, 18, 6))
		b.add_theme_stylebox_override("hover", _fetta("btn_scuro_hover.png", 30, 18, 6))
		b.add_theme_stylebox_override("pressed", _fetta("btn_scuro_hover.png", 30, 18, 6))
		b.add_theme_stylebox_override("disabled", _fetta("btn_scuro.png", 30, 18, 6))
	else:
		b.add_theme_stylebox_override("normal", _fetta("btn.png", 30, 22, 8))
		b.add_theme_stylebox_override("hover", _fetta("btn_hover.png", 30, 22, 8))
		b.add_theme_stylebox_override("pressed", _fetta("btn_press.png", 30, 22, 8))
		b.add_theme_stylebox_override("disabled", _fetta("btn_off.png", 30, 22, 8))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return b

func _costruisci() -> void:
	var sfondo := TextureRect.new()
	sfondo.texture = _tx("pietra.webp")
	sfondo.stretch_mode = TextureRect.STRETCH_TILE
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
	var sa := StyleBoxTexture.new()
	sa.texture = _tx("pietra.webp")
	sa.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sa.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sa.content_margin_left = 16
	sa.content_margin_right = 12
	sa.content_margin_top = 8
	sa.content_margin_bottom = 8
	alto.add_theme_stylebox_override("panel", sa)
	sin.add_child(alto)
	var ha := HBoxContainer.new()
	ha.add_theme_constant_override("separation", 14)
	# due righe: titolo e pulsanti sopra, etichette sotto
	var righe_alto := VBoxContainer.new()
	righe_alto.add_theme_constant_override("separation", 6)
	alto.add_child(righe_alto)
	righe_alto.add_child(ha)
	var logo := _ombra(_etichetta("Lands of Evershade", 30, ORO_CHIARO, f_titoli))
	logo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ha.add_child(logo)
	# le etichette vanno a capo: non devono mai allargare la barra e spingere fuori il pannello dei comandi
	barra = HFlowContainer.new()
	barra.add_theme_constant_override("h_separation", 8)
	barra.add_theme_constant_override("v_separation", 6)
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	righe_alto.add_child(barra)
	btn_carte = _bottone("", 20, true)
	btn_carte.custom_minimum_size = Vector2(190, 44)
	btn_carte.size_flags_horizontal = Control.SIZE_SHRINK_END
	btn_carte.alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn_carte.tooltip_text = "Sposta le carte tra il libro e la mano sotto il tavolo"
	btn_carte.pressed.connect(_sposta_carte)
	ha.add_child(btn_carte)
	_aggiorna_btn_carte()
	for nome in ["Diario", "Menu"]:
		var b := _bottone(nome, 22, true)
		b.custom_minimum_size = Vector2(110, 44)
		b.size_flags_horizontal = Control.SIZE_SHRINK_END
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(_diario if nome == "Diario" else _torna_menu)
		ha.add_child(b)
	_filo(sin)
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
	# velo scuro ai bordi del tavolo, per fondere la vista con la cornice
	var velo := TextureRect.new()
	var gr := GradientTexture2D.new()
	gr.fill = GradientTexture2D.FILL_RADIAL
	gr.fill_from = Vector2(0.5, 0.5)
	gr.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0.03, 0.03, 0.06, 0.55)])
	g.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	gr.gradient = g
	velo.texture = gr
	velo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vista.add_child(velo)
	nemici_box = HBoxContainer.new()
	nemici_box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	nemici_box.position = Vector2(12, 12)
	nemici_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nemici_box.add_theme_constant_override("separation", 10)
	vista.add_child(nemici_box)
	mano_sotto = PanelContainer.new()
	mano_sotto.visible = false
	mano_sotto.add_theme_stylebox_override("panel", sa)
	mano_sotto_box = HBoxContainer.new()
	mano_sotto_box.alignment = BoxContainer.ALIGNMENT_CENTER
	mano_sotto_box.add_theme_constant_override("separation", 10)
	mano_sotto.add_child(mano_sotto_box)
	sin.add_child(mano_sotto)
	_filo(sin)
	var basso := PanelContainer.new()
	basso.add_theme_stylebox_override("panel", sa)
	sin.add_child(basso)
	gruppo = HBoxContainer.new()
	gruppo.add_theme_constant_override("separation", 6)
	basso.add_child(gruppo)
	# --- destra: il libro ---
	dorso = ColorRect.new()
	dorso.color = ORO_SCURO
	dorso.custom_minimum_size = Vector2(5, 0)
	riga.add_child(dorso)
	libro = PanelContainer.new()
	libro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	libro.custom_minimum_size = Vector2(620, 0)
	var sl := StyleBoxTexture.new()
	sl.texture = _tx("pergamena.webp")
	sl.content_margin_left = 40
	sl.content_margin_right = 36
	sl.content_margin_top = 28
	sl.content_margin_bottom = 26
	libro.add_theme_stylebox_override("panel", sl)
	riga.add_child(libro)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	libro.add_child(col)
	var testa := HBoxContainer.new()
	col.add_child(testa)
	titolo = _etichetta("", 32, INCH_ROSSO, f_titoli)
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titolo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titolo.custom_minimum_size = Vector2(300, 0)
	testa.add_child(titolo)
	pagina = _etichetta("", 20, Color("7a6a50"), f_corsivo)
	testa.add_child(pagina)
	col.add_child(_divisore())
	testo = RichTextLabel.new()
	testo.bbcode_enabled = false
	testo.scroll_active = false
	testo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	testo.custom_minimum_size = Vector2(400, 60)
	testo.add_theme_color_override("default_color", INCHIOSTRO)
	testo.add_theme_font_override("normal_font", f_testo)
	testo.add_theme_constant_override("line_separation", 4)
	col.add_child(testo)
	dadi_box = HBoxContainer.new()
	dadi_box.add_theme_constant_override("separation", 18)
	col.add_child(dadi_box)
	mano = HBoxContainer.new()
	mano.add_theme_constant_override("separation", 6)
	col.add_child(mano)
	opzioni = VBoxContainer.new()
	opzioni.add_theme_constant_override("separation", 8)
	col.add_child(opzioni)
	# --- diario ---
	diario_pannello = ColorRect.new()
	(diario_pannello as ColorRect).color = Color(0.02, 0.03, 0.05, 0.8)
	diario_pannello.visible = false
	diario_pannello.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(diario_pannello)
	var cen := CenterContainer.new()
	cen.set_anchors_preset(Control.PRESET_FULL_RECT)
	diario_pannello.add_child(cen)
	var dp := PanelContainer.new()
	dp.custom_minimum_size = Vector2(860, 0)
	var sd := StyleBoxTexture.new()
	sd.texture = _tx("pergamena.webp")
	sd.content_margin_left = 40
	sd.content_margin_right = 40
	sd.content_margin_top = 28
	sd.content_margin_bottom = 28
	dp.add_theme_stylebox_override("panel", sd)
	cen.add_child(dp)
	var dc := VBoxContainer.new()
	dc.add_theme_constant_override("separation", 8)
	dp.add_child(dc)
	var dt := _etichetta("Diario", 34, INCH_ROSSO, f_titoli)
	dt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dc.add_child(dt)
	dc.add_child(_divisore())
	diario_testo = _etichetta("", 23, INCHIOSTRO)
	diario_testo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	diario_testo.custom_minimum_size = Vector2(780, 520)
	diario_testo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	diario_testo.clip_text = true
	dc.add_child(diario_testo)
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 10)
	dc.add_child(dh)
	for nome in ["Precedenti", "Successive", "Chiudi"]:
		var b := _bottone(nome, 22)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(200, 48)
		b.pressed.connect(_diario_tasto.bind(nome))
		dh.add_child(b)
	Motore.diario_cambiato.connect(func():
		if diario_pannello.visible:
			_diario_riempi())

func _aggiorna_btn_carte() -> void:
	btn_carte.text = "Carte a destra" if carte_sotto else "Carte sotto"

func _sposta_carte() -> void:
	carte_sotto = not carte_sotto
	_aggiorna_btn_carte()
	var cf := ConfigFile.new()
	cf.load("user://impostazioni.cfg")
	cf.set_value("ui", "carte_sotto", carte_sotto)
	cf.save("user://impostazioni.cfg")
	if not Motore.richiesta.is_empty():
		_mostra()

func _filo(dove: Control) -> void:
	var f := ColorRect.new()
	f.color = ORO_SCURO
	f.custom_minimum_size = Vector2(0, 2)
	dove.add_child(f)

## Tasti 1-9 scelgono l'opzione corrispondente; Invio/Spazio scelgono quella unica.
func _unhandled_key_input(ev: InputEvent) -> void:
	if menu != null or not (ev is InputEventKey) or not ev.pressed or ev.echo:
		return
	var n := -1
	if ev.keycode >= KEY_1 and ev.keycode <= KEY_9:
		n = ev.keycode - KEY_1
	elif ev.keycode == KEY_ENTER or ev.keycode == KEY_SPACE or ev.keycode == KEY_KP_ENTER:
		n = 0
	var bs := _bottoni.filter(func(x): return is_instance_valid(x))
	if n >= 0 and n < bs.size() and not bs[n].disabled and (n > 0 or bs.size() == 1 or ev.keycode == KEY_1):
		bs[n].pressed.emit()

## ---------- menu ----------

func _carta_pg(i: int) -> Button:
	var g: Dictionary = Dati.PERSONAGGI[i]
	var col: Color = Dati.COLORI[i]
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = scelti.has(i)
	b.custom_minimum_size = Vector2(212, 346)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var n := _fetta("cornice.png", 40, 14, 14)
	var h := _fetta("cornice_viva.png", 40, 14, 14)
	var p := _fetta("cornice_viva.png", 40, 14, 14)
	p.modulate_color = col.lightened(0.35)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("hover_pressed", p)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 16
	v.offset_right = -16
	v.offset_top = 16
	v.offset_bottom = -14
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var ritratto := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = load("res://assets/img/pg_%s.webp" % g["nome"])
	var sz: Vector2 = at.atlas.get_size()
	at.region = Rect2(0, 0, sz.x, sz.y)
	ritratto.texture = at
	ritratto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ritratto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ritratto.custom_minimum_size = Vector2(0, 150)
	ritratto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(ritratto)
	var nome := _ombra(_etichetta(str(g["nome"]).to_upper(), 24, col.lightened(0.5), f_maiusc))
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(nome)
	var cl := _etichetta("%s %s" % [g["stirpe"], g["prof"]], 20, Color("c9bda0"), f_corsivo)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(cl)
	for coppia in [["FOR", "AGI"], ["INT", "CAR"]]:
		var at_l := _etichetta("%s %d    %s %d" % [coppia[0], g["att"][coppia[0]], coppia[1], g["att"][coppia[1]]], 18, PERGAMENA, f_maiusc)
		at_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		at_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(at_l)
	var r := HBoxContainer.new()
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 14)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_child(_stat("pf", str(g["pf"]), PERGAMENA, 22))
	r.add_child(_stat("mob", str(g["mob"]), PERGAMENA, 22))
	v.add_child(r)
	b.toggled.connect(func(on):
		if on and not scelti.has(i):
			scelti.append(i)
		elif not on:
			scelti.erase(i))
	return b

func _menu() -> void:
	if menu:
		menu.queue_free()
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var bg := TextureRect.new()
	bg.texture = _tx("titolo.webp")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(bg)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(centro)
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(1120, 0)
	c.add_theme_constant_override("separation", 10)
	centro.add_child(c)
	var t := _ombra(_etichetta("Lands of Evershade", 76, ORO_CHIARO, f_titoli), Color(0, 0, 0, 0.9), 4)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(t)
	var st := _ombra(_etichetta("Into the Whitewell  ·  Ashes of Heavens  ·  Song of Luada", 30, Color("d8dcec"), f_corsivo))
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(st)
	c.add_child(_divisore())
	var sc := _ombra(_etichetta("SCEGLIETE DA 2 A 5 PERSONAGGI", 22, ORO, f_maiusc))
	sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(sc)
	var riga := HBoxContainer.new()
	riga.add_theme_constant_override("separation", 12)
	c.add_child(riga)
	for i in Dati.PERSONAGGI.size():
		riga.add_child(_carta_pg(i))
	var riga_av := HBoxContainer.new()
	riga_av.add_theme_constant_override("separation", 14)
	riga_av.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(riga_av)
	var nuova := _bottone("Into the Whitewell", 28, true)
	nuova.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nuova.custom_minimum_size = Vector2(430, 64)
	nuova.pressed.connect(_nuova.bind("itw"))
	riga_av.add_child(nuova)
	var nuova_aoh := _bottone("Ashes of Heavens", 28, true)
	nuova_aoh.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nuova_aoh.custom_minimum_size = Vector2(500, 64)
	nuova_aoh.pressed.connect(_nuova.bind("aoh"))
	riga_av.add_child(nuova_aoh)
	var nuova_sol := _bottone("Song of Luada (completa)", 28, true)
	nuova_sol.alignment = HORIZONTAL_ALIGNMENT_CENTER
	nuova_sol.custom_minimum_size = Vector2(500, 64)
	nuova_sol.pressed.connect(_nuova.bind("sol"))
	riga_av.add_child(nuova_sol)
	messaggio = _ombra(_etichetta("", 22, Color("ff9c86")))
	messaggio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	messaggio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	messaggio.custom_minimum_size = Vector2(900, 28)
	c.add_child(messaggio)
	var sr := _ombra(_etichetta("RIPRENDETE UNA CAMPAGNA", 20, ORO, f_maiusc))
	sr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_child(sr)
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
	rs.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(rs)
	for e in salvate.slice(0, 3):
		var b := _bottone("%s · %s · voce %d" % [e[1], e[2].get("nome", ""), int(e[2].get("voce", 1))], 20, true)
		b.custom_minimum_size = Vector2(300, 48)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(_riprendi.bind(e[1]))
		rs.add_child(b)
	var rc := HBoxContainer.new()
	rc.add_theme_constant_override("separation", 10)
	rc.alignment = BoxContainer.ALIGNMENT_CENTER
	c.add_child(rc)
	campo_codice = LineEdit.new()
	campo_codice.placeholder_text = "Codice di una campagna salvata online"
	campo_codice.custom_minimum_size = Vector2(520, 50)
	campo_codice.max_length = 6
	campo_codice.add_theme_font_size_override("font_size", 24)
	rc.add_child(campo_codice)
	var carica := _bottone("Carica dal codice", 22, true)
	carica.alignment = HORIZONTAL_ALIGNMENT_CENTER
	carica.custom_minimum_size = Vector2(260, 50)
	carica.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	carica.pressed.connect(func(): _riprendi(campo_codice.text.strip_edges().to_upper()))
	rc.add_child(carica)

func _nuova(avv := "itw") -> void:
	if scelti.size() < 2:
		messaggio.text = "Servono almeno 2 Personaggi."
		return
	scelti.sort()
	Motore.nuova(scelti, 0, avv)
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
	mano.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	for n in mano_sotto_box.get_children():
		n.queue_free()
	mano_sotto.visible = false
	_bottoni.clear()
	_gen += 1
	if r.is_empty():
		return
	# Con le carte sotto il tavolo e in combattimento il libro sparisce: il tavolo occupa tutta la larghezza
	# e titolo, tiri e comandi stanno accanto alle carte.
	var tipo: String = r.get("tipo", "")
	compatto = carte_sotto and Motore.scontro != null and tipo != "leggi" and str(r.get("testo", "")).length() <= 450
	libro.visible = not compatto
	dorso.visible = not compatto
	var tt := str(r.get("titolo", ""))
	var o: Array = r.get("opzioni", [])
	var con_carte: bool = r.get("mano", false)
	# sulla casella si tocca il tavolo: niente elenco di coordinate
	if tipo == "casella":
		o = o.filter(func(x): return not x.has("cella") and not x.has("solo_mappa"))
	var lat: VBoxContainer = null
	if compatto:
		lat = VBoxContainer.new()
		lat.custom_minimum_size = Vector2(400, 0)
		lat.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lat.add_theme_constant_override("separation", 6)
		var lt := _ombra(_etichetta(tt, 22, ORO_CHIARO, f_maiusc))
		lt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lt.custom_minimum_size = Vector2(400, 0)
		lat.add_child(lt)
		var tx := str(r.get("testo", ""))
		if tx != "":
			var lx := _etichetta(tx, 20, PERGAMENA)
			lx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lx.custom_minimum_size = Vector2(400, 0)
			lat.add_child(lx)
		for d in r.get("dadi", []):
			var dd := _dadi(d, int(r.get("diff", 7)))
			for cc in dd.get_children():
				if cc is Label:
					cc.add_theme_color_override("font_color", ORO)
			lat.add_child(dd)
		testo.visible = false
	else:
		var ha_cifre := false
		for ch in tt:
			if ch >= "0" and ch <= "9":
				ha_cifre = true
		titolo.add_theme_font_override("font", f_maiusc if ha_cifre else f_titoli)
		titolo.add_theme_font_size_override("font_size", 30 if ha_cifre else 32)
		titolo.text = tt.to_upper() if tt.length() < 34 else tt
		var pg: Array = r.get("pagina", [])
		pagina.text = "pagina %d di %d" % [pg[0], pg[1]] if pg.size() == 2 and pg[1] > 1 else ""
		testo.text = r.get("testo", "")
		testo.visible = testo.text != ""
		var narr: bool = tipo == "leggi"
		testo.add_theme_font_size_override("normal_font_size", 30 if narr else 27)
		for d in r.get("dadi", []):
			dadi_box.add_child(_dadi(d, int(r.get("diff", 7))))
	if con_carte:
		_mano(o, lat)
	var dim := (21 if compatto else 25) if o.size() <= 6 else 20
	var visibili := 0
	for x in o:
		if not (con_carte and x.has("carta")):
			visibili += 1
	var n_vis := 0
	# tante destinazioni sulla mappa: pulsanti corti su quattro colonne, così il pannello non esce dallo schermo
	var griglia_corta: GridContainer = null
	if visibili > 10 and not compatto and o.all(func(x): return x.has("corto")):
		griglia_corta = GridContainer.new()
		griglia_corta.columns = 4
		griglia_corta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		griglia_corta.add_theme_constant_override("h_separation", 8)
		griglia_corta.add_theme_constant_override("v_separation", 8)
		opzioni.add_child(griglia_corta)
	for i in o.size():
		if con_carte and o[i].has("carta"):
			continue
		n_vis += 1
		var et: String = o[i]["e"]
		if griglia_corta != null:
			et = o[i]["corto"]
		elif visibili > 1 and n_vis <= 9:
			et = "%d   %s" % [n_vis, et]
		var b := _bottone(et, dim, compatto)
		b.disabled = not o[i].get("attiva", true)
		var idx: int = r["opzioni"].find(o[i])
		if tipo == "leggi" and not compatto:
			b.pressed.connect(_avanti.bind(idx))
		else:
			b.pressed.connect(Motore.rispondi.bind(idx))
		_bottoni.append(b)
		if compatto:
			b.custom_minimum_size = Vector2(400, 46)
			lat.add_child(b)
		elif griglia_corta != null:
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.custom_minimum_size = Vector2(90, 44)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			griglia_corta.add_child(b)
		else:
			opzioni.add_child(b)
	if compatto:
		mano_sotto.visible = true
		mano_sotto_box.add_child(lat)
	_resto = []
	_n_parti = 1
	_parte = 1
	_pagina_base = pagina.text
	_stato()
	var fade: Control = mano_sotto if compatto else libro
	fade.modulate.a = 0.0
	create_tween().tween_property(fade, "modulate:a", 1.0, 0.2)
	if not compatto:
		_adatta.call_deferred()

## Altezza del testo a capo alla larghezza data (stima prudente, sincrona).
func _altezza(t: String, dim: int, largo: float) -> float:
	var s := f_testo.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, largo, dim)
	var righe := s.y / (dim * 1.25)
	return (s.y + righe * 4.0) * 1.04 + 6.0

## Il testo deve stare nella pagina senza scorrere: riduce il corpo fino a 22 e, se ancora non basta
## (soprattutto sui tablet), divide la pagina in più parti che si sfogliano con "Continua".
func _adatta() -> void:
	if not testo.visible:
		return
	var gen := _gen
	await get_tree().process_frame
	await get_tree().process_frame
	if gen != _gen:
		return
	# prima le opzioni: se sono troppo alte schiacciano il testo, quindi rimpiccioliscono quanto serve
	var bt: Array = opzioni.get_children().filter(func(x): return x is Button)
	var dim_o := 25
	if not bt.is_empty():
		dim_o = bt[0].get_theme_font_size("font_size")
	var voluto: float = _altezza(testo.text, 24, testo.size.x - 4.0) + 12.0 if testo.text != "" else 0.0
	var iter := 0
	while dim_o > 17 and iter < 10 and (testo.size.y < minf(voluto, 320.0) or libro.get_combined_minimum_size().y > size.y):
		dim_o -= 1
		iter += 1
		for b in bt:
			if is_instance_valid(b):
				b.add_theme_font_size_override("font_size", dim_o)
				b.custom_minimum_size.y = 0
		await get_tree().process_frame
		await get_tree().process_frame
		if gen != _gen:
			return
	var largo := testo.size.x - 4.0
	var alto := testo.size.y - 4.0
	var narr: bool = Motore.richiesta.get("tipo", "") == "leggi"
	var dim := 30 if narr else 27
	var tutto := testo.text
	while dim > 22 and _altezza(tutto, dim, largo) > alto:
		dim -= 1
	testo.add_theme_font_size_override("normal_font_size", dim)
	if _altezza(tutto, dim, largo) <= alto:
		return
	if not narr:
		while dim > 17 and _altezza(tutto, dim, largo) > alto:
			dim -= 1
		testo.add_theme_font_size_override("normal_font_size", dim)
		return
	# divisione in parti per frasi
	var pezzi: Array = []
	for par in tutto.split("\n\n"):
		var fr := par.split(". ")
		for k in fr.size():
			pezzi.append(fr[k] + (". " if k < fr.size() - 1 else "") + ("\n\n" if k == fr.size() - 1 else ""))
	var parti: Array = []
	var cur := ""
	for p in pezzi:
		if cur != "" and _altezza((cur + p).strip_edges(), dim, largo) > alto:
			parti.append(cur.strip_edges())
			cur = ""
		cur += p
	if cur.strip_edges() != "":
		parti.append(cur.strip_edges())
	if parti.size() <= 1:
		return
	_n_parti = parti.size()
	_parte = 1
	_resto = parti.slice(1)
	testo.text = parti[0]
	pagina.text = "%s  ·  parte 1 di %d" % [_pagina_base, _n_parti] if _pagina_base != "" else "parte 1 di %d" % _n_parti

func _avanti(idx: int) -> void:
	if _resto.is_empty():
		Motore.rispondi(idx)
		return
	_parte += 1
	testo.text = _resto.pop_front()
	pagina.text = "%s  ·  parte %d di %d" % [_pagina_base, _parte, _n_parti] if _pagina_base != "" else "parte %d di %d" % [_parte, _n_parti]

func _dadi(d: Dictionary, diff: int) -> Control:
	var v := VBoxContainer.new()
	v.add_child(_etichetta(str(d["nome"]).to_upper(), 18, INCH_ROSSO, f_maiusc))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	for x in d["valori"]:
		var p := PanelContainer.new()
		var ok: bool = x >= diff or x == 12
		var st := _piatto(d["colore"] if ok else Color("a99f8a"), ORO_CHIARO if x == 12 else (Color("7a1f14") if x == 1 else Color("3a2f20")), 10, 4, 4 if x == 12 or x == 1 else 2)
		if ok:
			st.shadow_color = Color(d["colore"].r, d["colore"].g, d["colore"].b, 0.5)
			st.shadow_size = 6
		p.add_theme_stylebox_override("panel", st)
		p.custom_minimum_size = Vector2(48, 48)
		var l := _ombra(_etichetta(str(x), 25, Color.WHITE if ok else Color("4a3f30"), f_maiusc), Color(0, 0, 0, 0.5), 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		p.add_child(l)
		h.add_child(p)
	return v

## Le carte Azione come scelta: si clicca la carta per usarla. Il testo resta solo per le azioni senza carta.
func _mano(o: Array, lat: VBoxContainer = null) -> void:
	var qty := 0
	for x in o:
		if x.has("carta"):
			qty += 1
	if qty == 0:
		if compatto:
			mano_sotto.visible = true
		return
	var griglia := GridContainer.new()
	griglia.columns = 2 if qty > 2 else qty
	griglia.add_theme_constant_override("h_separation", 12)
	griglia.add_theme_constant_override("v_separation", 10)
	griglia.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var ha: float
	if carte_sotto:
		griglia.columns = qty
		griglia.add_theme_constant_override("h_separation", 10)
		mano_sotto_box.add_child(griglia)
		mano_sotto.visible = true
		var largo_tot: float = (size.x if compatto else vista.size.x) - 40.0 - (420.0 if compatto else 0.0)
		var lc := (largo_tot - 10.0 * (qty - 1)) / qty
		ha = minf(lc / 1.52, 250.0 if compatto else 215.0)
	else:
		mano.alignment = BoxContainer.ALIGNMENT_CENTER
		mano.add_child(griglia)
		var righe := ceili(qty / float(griglia.columns))
		var larg_cella := (libro.size.x - 80.0 - 12.0 * (griglia.columns - 1)) / griglia.columns
		ha = minf(larg_cella / 1.52, maxf(70.0, (libro.size.y - 300.0 - 10.0 * righe) / righe))
	var ha_larga := ha * 1.52
	for i in o.size():
		if not o[i].has("carta"):
			continue
		var c: String = o[i]["carta"]
		var attiva: bool = o[i].get("attiva", true)
		var ric: bool = o[i].get("ricarica", false)
		var scura: bool = Motore.scontro != null and ric
		var percorso := "res://assets/img/%s%s.webp" % [c, "_r" if scura else ""]
		if not ResourceLoader.exists(percorso):
			percorso = "res://assets/img/%s.webp" % c
		var cas := PanelContainer.new()
		cas.custom_minimum_size = Vector2(ha_larga, ha)
		var bordo := _piatto(Color(0, 0, 0, 0), Color(0.3, 0.22, 0.1, 0.9), 8, 3, 2)
		cas.add_theme_stylebox_override("panel", bordo)
		var t := TextureRect.new()
		t.texture = load(percorso)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not attiva:
			t.modulate = Color(0.5, 0.5, 0.5, 0.85)
		elif ric:
			t.modulate = Color(0.85, 0.85, 0.95)
		cas.add_child(t)
		if ric:
			var et := _etichetta("Paga 1 Fato: ricarica", 20, ORO_CHIARO, f_maiusc)
			et.add_theme_stylebox_override("normal", _piatto(Color(0.05, 0.05, 0.09, 0.85), ORO_SCURO, 6, 3, 1))
			et.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			et.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			et.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cas.add_child(et)
		if attiva:
			cas.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var idx := i
			cas.mouse_entered.connect(func(): bordo.border_color = ORO_CHIARO; bordo.set_border_width_all(4))
			cas.mouse_exited.connect(func(): bordo.border_color = Color(0.3, 0.22, 0.1, 0.9); bordo.set_border_width_all(2))
			cas.gui_input.connect(func(ev):
				if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
					Motore.rispondi(idx))
		griglia.add_child(cas)

## ---------- stato: barra in alto, Gruppo, Nemici ----------

func _chip(t: String, colore := PERGAMENA) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _piatto(Color(0.05, 0.06, 0.1, 0.75), ORO_SCURO, 14, 3, 1))
	p.get_theme_stylebox("panel").content_margin_left = 12
	p.get_theme_stylebox("panel").content_margin_right = 12
	var l := _etichetta(t, 20, colore, f_maiusc)
	p.add_child(l)
	return p

func _stato() -> void:
	var s: Dictionary = Motore.s
	for n in gruppo.get_children() + nemici_box.get_children() + barra.get_children():
		n.queue_free()
	if s.is_empty():
		return
	var segni: Array = s["segni"]
	barra.add_child(_chip("Voce %d" % s["voce"] if int(s["voce"]) >= 0 else "Foglio %d" % (-int(s["voce"]) % 100), ORO_CHIARO))
	if int(s.get("scheda", 0)) == 5 or int(s.get("scheda", 0)) == 8:
		if int(s.get("ora", -1)) >= 0:
			barra.add_child(_chip("Ora: %s" % Dati.ORE[clampi(int(s["ora"]), 0, 6)]))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 101:
		barra.add_child(_chip("Esposizione al Sole: %d/4" % int(s.get("sole", 0)), Color("e8b060")))
	elif int(s.get("scheda", 0)) == 102:
		barra.add_child(_chip("Scavatori: traccia %d/4" % int(s.get("traccia", 1)), Color("e8b060")))
	elif int(s.get("scheda", 0)) == 104 or int(s.get("scheda", 0)) == 106:
		barra.add_child(_chip(("Sole: %d/7" if int(s.get("scheda", 0)) == 104 else "Notte: %d/7") % (int(s.get("sole104", 0)) + 1), Color("e8b060")))
		if int(s.get("giorni", -1)) >= 0:
			barra.add_child(_chip("Giorni: %d" % int(s["giorni"])))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 109:
		barra.add_child(_chip("Allerta: %d/9" % int(s.get("allerta", 0)), Color("c0604a")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 203:
		barra.add_child(_chip("Settimana: %d/4" % int(s.get("settimana", 1)), Color("e8b060")))
		barra.add_child(_chip("Riposo: %s" % ("usato" if s.get("riposo_sol", false) else "libero"), Color("6aa86a")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 211 and Motore.scontro != null:
		barra.add_child(_chip("Cripta: %d/8" % maxi(0, Motore.scontro.cripta), Color("6aa86a")))
		barra.add_child(_chip("Rinforzi nemici: %d" % Motore.scontro.rinforzi_n, Color("c0604a")))
		barra.add_child(_chip("Polarità: %s" % {"normale": "normale", "inversa": "invertita", "": "spenta"}[Motore.scontro.polarita], DIVINUM))
	elif int(s.get("scheda", 0)) == 214:
		barra.add_child(_chip("Allarme: %d/8" % int(s.get("allarme14", 0)), Color("c0604a")))
		barra.add_child(_chip("Allerte: %d" % Motore._allerte14(), Color("e8b060")))
		barra.add_child(_chip("Cultisti eliminati: %d/9" % int(s.get("uccisi14", 0)), Color("6aa86a")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) in [215, 217] and Motore.scontro != null:
		for ch in Motore.scontro.etichette7():
			barra.add_child(_chip(ch[0], Color(ch[1])))
	elif int(s.get("scheda", 0)) == 213:
		barra.add_child(_chip("Settimana: %d/4" % int(s.get("settimana", 1)), Color("e8b060")))
		barra.add_child(_chip("Riposo: %s" % ("usato" if s.get("riposo_sol", false) else "libero"), Color("6aa86a")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 210 and s.has("fiducia"):
		barra.add_child(_chip("Tensione: %d" % int(s["tensione"]), Color("c0604a")))
		if int(s.get("pronti", 0)) > 0:
			barra.add_child(_chip("Preparativi: %d" % int(s["pronti"]), Color("d8b45a")))
		barra.add_child(_chip("Fiducia: Mezzo %d, Confine %d, Scudi %d, Mente %d" % [int(s["fiducia"]["mezzo"]), int(s["fiducia"]["confine"]), int(s["fiducia"]["scudi"]), int(s["fiducia"]["mente"])], Color("6aa86a")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 208:
		barra.add_child(_chip("Settimana: %d/4" % int(s.get("settimana", 1)), Color("e8b060")))
		barra.add_child(_chip("Caccia all'Uomo: %d" % int(s.get("caccia", 0)), Color("c0604a")))
		barra.add_child(_chip("Pericolo Ignoto: %d" % int(s.get("ignoto", 0)), Color("8a4ab0")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 205:
		if int(s.get("candele_sol", 0)) > 0:
			barra.add_child(_chip("Candele: %d/3" % int(s["candele_sol"]), Color("e8b060")))
			barra.add_child(_chip("Mente che Cerca: %d" % int(s.get("mente_sol", 0)), Color("8a4ab0")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	elif int(s.get("scheda", 0)) == 206 and Motore.scontro != null:
		barra.add_child(_chip("Altari: %d/4" % Motore.scontro.altari_fatti.size(), Color("6aa86a")))
		barra.add_child(_chip("Statica Arcana: %d" % Motore.scontro.statica, Color("c0604a")))
	elif int(s.get("scheda", 0)) == 207 and Motore.scontro != null:
		barra.add_child(_chip("Sotto il vetro: %d Vestigiali%s" % [Motore.scontro._vestig(false).size(), " e il Demone" if Motore.scontro._demone_sotto() else ""], Color("8a4ab0")))
		if Motore.scontro.intuito > 0:
			barra.add_child(_chip("Intuizione: %d" % Motore.scontro.intuito, Color("6aa86a")))
		if Motore.scontro.schemi > 0:
			barra.add_child(_chip("Schemi: %d" % Motore.scontro.schemi, Color("6aa86a")))
	elif int(s.get("scheda", 0)) == 201:
		barra.add_child(_chip("Meteo: %s" % Motore.meteo_nome(), Color("7aa6d8") if Motore.meteo() == 0 else Color("c0604a")))
		barra.add_child(_chip("Tempo: %d/8" % int(s.get("tsol", 1)), Color("e8b060")))
		barra.add_child(_chip("Giorno: %d/5" % (min(int(s.get("gsol", 0)), 6) + 1), Color("8a4ab0")))
	elif int(s.get("scheda", 0)) == 111:
		barra.add_child(_chip("Pericolo: %s" % Motore.DNG_NOMI[clampi(int(s.get("dng", 0)), 0, 3)], Color("c0604a")))
		barra.add_child(_chip("Inseguimento: %d/3" % int(s.get("pers111", 0)), Color("8a4ab0")))
		barra.add_child(_chip("Cariche: %d" % int(s.get("cariche", 0)), DIVINUM))
	elif (int(s.get("scheda", 0)) == 105 or int(s.get("scheda", 0)) == 116) and Motore.scontro != null:
		barra.add_child(_chip("Integrità del Tunnel: %d" % Motore.scontro.integrita, Color("c0604a")))
		barra.add_child(_chip("Minatori in salvo: %d" % Motore.scontro.salvati, Color("6aa86a")))
	elif int(s.get("scheda", 0)) == 202 and Motore.scontro != null:
		barra.add_child(_chip("Meteo: %s" % Motore.meteo_nome(), Color("7aa6d8")))
		barra.add_child(_chip("Case esaminate: %d/3" % min(3, Motore.scontro.case_fatte.size()), Color("6aa86a")))
		if Motore.scontro.divorato != null:
			barra.add_child(_chip("Divorato! %s %d/5" % [Motore.scontro.divorato["pg"]["nome"], Motore.scontro.div_traccia], Color("c0604a")))
	elif int(s.get("scheda", 0)) == 113:
		var DNOM := ["S", "-", "-", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
		barra.add_child(_chip("Inseguimento: %s" % DNOM[clampi(int(s.get("danger", 0)), 0, 11)], Color("c0604a")))
		barra.add_child(_chip("Sguardo Maligno: %d/6" % int(s.get("evil", 0)), Color("8a4ab0")))
		barra.add_child(_chip("Trasporto: %d" % int(s.get("transp", 0))))
	elif int(s.get("scheda", 0)) == 3:
		barra.add_child(_chip("Tempo: Fine" if int(s.get("giorni", -1)) == 0 else ("Giorni: %d" % int(s["giorni"]) if int(s.get("giorni", -1)) > 0 else "Senza Tempo")))
		barra.add_child(_chip("Brill: %d" % Motore.brill_totali(), DIVINUM))
	barra.add_child(_chip("Segni: %s" % (", ".join(segni) if not segni.is_empty() else "nessuno")))
	barra.add_child(_chip(Motore.codice, Color("8f8672")))
	var attivo: String = str(Motore.richiesta.get("attivo", ""))
	for g in s["pg"]:
		gruppo.add_child(_scheda_pg(g, g["nome"] == attivo))
	if Motore.scontro != null:
		_nemici(Motore.scontro)

func _scheda_pg(g: Dictionary, attivo: bool) -> Control:
	var col: Color = Dati.COLORI[g["i"]]
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size = Vector2(190, 104)
	var st := _fetta("cornice_viva.png" if attivo else "cornice.png", 30, 12, 12)
	if attivo:
		st.modulate_color = Color(1, 1, 1)
	else:
		st.modulate_color = col.lerp(Color.WHITE, 0.55).darkened(0.25)
	p.add_theme_stylebox_override("panel", st)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	p.add_child(h)
	var rit := TextureRect.new()
	var at := AtlasTexture.new()
	at.atlas = load("res://assets/img/pg_%s.webp" % g["nome"])
	var sz: Vector2 = at.atlas.get_size()
	at.region = Rect2(0, 0, sz.x, sz.y * 0.62)
	rit.texture = at
	rit.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rit.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rit.custom_minimum_size = Vector2(54, 62)
	h.add_child(rit)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	var n := _etichetta(str(g["nome"]).to_upper(), 21, col.lightened(0.5), f_maiusc)
	n.clip_text = true
	n.custom_minimum_size = Vector2(120, 0)
	v.add_child(n)
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 10)
	v.add_child(r1)
	var pfc := Color("ff9a8a") if g["pf"] * 3 <= g["pfmax"] else PERGAMENA
	r1.add_child(_stat("pf", "%d/%d" % [g["pf"], g["pfmax"]], pfc, 20))
	r1.add_child(_stat("fato", str(g["fato"]), ORO_CHIARO, 20))
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 10)
	v.add_child(r2)
	r2.add_child(_stat("terrore", str(g["terrore"]), Color("c9c3dc"), 18))
	r2.add_child(_stat("favori", str(g["favori"]), DIVINUM, 18))
	if g["ferite"] + g["traumi"] > 0:
		r2.add_child(_stat("ferite", str(g["ferite"] + g["traumi"]), Color("ff9a8a"), 18))
	return p

func _nemici(sc) -> void:
	for e in sc.linea:
		var img: String = Dati.NEMICI[e]["carta"] if sc.generico else {"melmosi": "E02", "assassino": "E01", "raduno": "EC01"}[e]
		var b := VBoxContainer.new()
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_theme_constant_override("separation", 2)
		var cor := PanelContainer.new()
		cor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cor.add_theme_stylebox_override("panel", _piatto(Color(0.04, 0.04, 0.07), ORO, 6, 3, 2))
		var t := TextureRect.new()
		t.texture = load("res://assets/img/%s.webp" % img)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(112, 156)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if sc.nemici_attivi.has(e):
			t.modulate = Color(0.55, 0.55, 0.6)
		cor.add_child(t)
		b.add_child(cor)
		var d := ""
		if sc.generico:
			var vivi_e: Array = sc.unita.filter(func(u): return u["tipo"] == "nemico" and u["id"] == e)
			if sc.drago and sc.scritta7(e) != "":
				d = sc.scritta7(e)
			elif e == "barili":
				d = "barili usati: %d di 4" % sc.barili_bloccati
			elif e == "valerius2":
				d = "marcatori: %d" % sc.marcatori
			elif Dati.NEMICI[e].get("elite", false):
				d = "PF %d/%d" % [vivi_e[0]["pf"], vivi_e[0]["pfmax"]] if not vivi_e.is_empty() else "sconfitto"
				if e == "femmina" and not vivi_e.is_empty():
					d += " - Terrore %d" % sc.terrore_f
				if e == "lure" and not vivi_e.is_empty():
					d += " - Arm. %d" % max(0, sc.arm_lure - sc.tagli)
				if e == "forgia" and not vivi_e.is_empty():
					d += " - Arm. %d" % (sc.arm_forgia * sc.marc_forgia)
				if e.begins_with("demone") and not vivi_e.is_empty() and vivi_e[0].get("sotto", false):
					d += " - sotto il vetro"
			elif e == "statica":
				d = "segnalini: %d" % sc.statica
			elif e == "servo6" or e == "vestig" or e == "vestig2" or e == "blorc" or e == "fante":
				d = "in campo: %d" % vivi_e.filter(func(u): return not u.get("sotto", false)).size()
			elif e == "all_campione":
				d = "guida: %d" % sc.guida11
			elif e == "morsa":
				d = "carica" if sc.morsa_carica else ""
			elif e == "minatori":
				d = "da salvare: %d" % sc.unita.filter(func(u): return u["tipo"] == "minatore").size()
			elif e == "scagnozzo" or e == "divling" or e == "servitore" or e == "guardia":
				d = "in campo: %d" % vivi_e.size()
			elif e == "spinta":
				d = "marcatori: %d" % sc.spinte
			elif e == "piccoli" or e == "radici" or e == "servo5":
				d = "in campo: %d" % vivi_e.size()
			elif e == "altri":
				d = "spaventati: %d/%d" % [sc.scared, Motore.n_pg() + 3]
			if not Dati.NEMICI[e].get("ambiente", false) and vivi_e.is_empty():
				t.modulate = Color(0.35, 0.35, 0.38)
		elif e == "assassino":
			d = "PF %d di %d" % [max(0, sc.pf_assassino), sc.pf_assassino_max]
		elif e == "melmosi":
			d = "%d in campo" % sc.unita.filter(func(u): return u["tipo"] == "melmoso").size()
		if d != "":
			var cp := PanelContainer.new()
			cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cp.add_theme_stylebox_override("panel", _piatto(Color(0.04, 0.05, 0.09, 0.82), ORO_SCURO, 8, 2, 1))
			var l := _etichetta(d, 18, PERGAMENA, f_maiusc)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.custom_minimum_size = Vector2(108, 0)
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cp.add_child(l)
			b.add_child(cp)
		nemici_box.add_child(b)

## ---------- diario ----------

func _diario() -> void:
	diario_pannello.visible = not diario_pannello.visible
	diario_pagina = 0
	_diario_riempi()

func _diario_riempi() -> void:
	var per := 15
	var tot: int = Motore.diario.size()
	var fine: int = max(0, tot - diario_pagina * per)
	var inizio: int = max(0, fine - per)
	diario_testo.text = "\n".join(Motore.diario.slice(inizio, fine)) if tot > 0 else "Ancora nessun evento."

func _diario_tasto(nome: String) -> void:
	if nome == "Chiudi":
		diario_pannello.visible = false
	elif nome == "Precedenti" and (diario_pagina + 1) * 15 < Motore.diario.size():
		diario_pagina += 1
	elif nome == "Successive" and diario_pagina > 0:
		diario_pagina -= 1
	_diario_riempi()

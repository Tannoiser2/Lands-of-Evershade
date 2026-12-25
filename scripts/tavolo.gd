## Tavolo 3D: la Scheda in gioco stesa sul tavolo, sagome in piedi, segnalini, caselle da toccare.
## Le pedine non seguono la camera: restano ferme sul tavolo con il loro orientamento.
extends Node3D

signal cella_scelta(i: int)

const LARGO := 10.0
func larg() -> float:
	return LARGO * (1.8 if scheda_vista == 13 else (1.7 if scheda_vista in [211, 215, 217] else (1.45 if scheda_vista == 205 else 1.0)))
var cam: Camera3D
var bersaglio := Vector3(0, 0, 0.4)
var imbardata := 0.0
var inclinazione := 0.98
var inclina_prima := -1.0   # inclinazione da ripristinare dopo la mappa di Evershade
var distanza := 12.5
var scheda_mesh: MeshInstance3D
var scheda_vista := -1
var rapporto := 1.0
var pedine := {}        # chiave -> Node3D
var evidenze: Array = []
var celle_attive: Array = []   # [{cella, i}]
var tex := {}
var font_titoli: Font
var ultimo_colpo := 0
# gesti
var tocchi := {}
var dita := ToccoMappa.new()   # gesti con le dita
var trascinato := 0.0
var d_prec := 0.0
var a_prec := 0.0
var mouse_giu := -1

func _ready() -> void:
	font_titoli = load("res://assets/font/Cinzel.ttf")
	var amb := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.045, 0.05, 0.075)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.72, 0.8)
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	amb.environment = e
	add_child(amb)
	var sole := DirectionalLight3D.new()
	sole.rotation = Vector3(-1.0, 0.5, 0)
	sole.light_energy = 0.55
	sole.light_color = Color(1.0, 0.94, 0.85)
	sole.shadow_enabled = true
	add_child(sole)
	cam = Camera3D.new()
	cam.fov = 42
	add_child(cam)
	var tavolo := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	tavolo.mesh = pm
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.085, 0.075, 0.08)
	mt.roughness = 0.9
	tavolo.material_override = mt
	tavolo.position.y = -0.03
	add_child(tavolo)
	scheda_mesh = MeshInstance3D.new()
	add_child(scheda_mesh)
	Motore.aggiornato.connect(aggiorna)
	Motore.richiesta_cambiata.connect(_richiesta)
	_camera()
	aggiorna()

func _tex(nome: String) -> Texture2D:
	if not tex.has(nome):
		tex[nome] = load("res://assets/img/%s.webp" % nome)
	return tex[nome]

func _camera() -> void:
	inclinazione = clamp(inclinazione, 0.35, 1.5)
	distanza = clamp(distanza, 4.0, 30.0 if scheda_vista in [211, 215, 217] else 22.0)
	bersaglio.x = clamp(bersaglio.x, -6.0, 6.0)
	bersaglio.z = clamp(bersaglio.z, -6.0, 6.0)
	var dir := Vector3(sin(imbardata) * cos(inclinazione), sin(inclinazione), cos(imbardata) * cos(inclinazione))
	cam.position = bersaglio + dir * distanza
	cam.look_at(bersaglio, Vector3.UP)

func _mondo(f: Vector2) -> Vector3:
	return Vector3((f.x - 0.5) * larg(), 0, (f.y - 0.5) * larg() * rapporto)

func _mondo_cella(c: Vector2i) -> Vector3:
	if c.x >= 100:   # Zona del Dracolich: caselle fuori dalla griglia
		return _mondo((Dati.FOGLIO217 if scheda_vista == 217 else Dati.FOGLIO215)["zona"][c.x - 100])
	var g: Dictionary = Dati.griglia(scheda_vista)
	return _mondo(Vector2(g["x0"] + (c.x + 0.5) * (g["x1"] - g["x0"]) / g["nx"], g["y0"] + (c.y + 0.5) * (g["y1"] - g["y0"]) / g["ny"]))

func lato_cella() -> float:
	var g: Dictionary = Dati.griglia(scheda_vista)
	return larg() * (g["x1"] - g["x0"]) / g["nx"]

func _metti_scheda(n: int) -> void:
	if n == scheda_vista:
		return
	scheda_vista = n
	var t := _tex("scheda%d" % n if n >= 2 else "scheda1")
	rapporto = float(t.get_height()) / t.get_width()
	var pm := PlaneMesh.new()
	pm.size = Vector2(larg(), larg() * rapporto)
	scheda_mesh.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED   # la Scheda non si brucia sotto la luce
	m.albedo_color = Color(0.92, 0.92, 0.92) if n > 0 else Color(0.45, 0.45, 0.5)
	scheda_mesh.material_override = m
	for k in pedine:
		pedine[k].queue_free()
	pedine.clear()
	var scontro: bool = n == 2 or n == 4 or n == 6 or n == 7 or n == 10 or n == 13 or n == 15 or n == 103 or n == 107 or n == 108 or n == 105 or n == 116 or n == 202 or n == 206 or n == 207 or n == 209 or n == 211 or n == 215 or n == 217
	bersaglio = Vector3(0, 0, 0.3) if scontro else Vector3(0, 0, -0.6 if n <= 1 else 0.9)
	distanza = (19.0 if n == 13 else 20.5 if n == 211 else 14.5 if n == 116 else (14.0 if n == 4 or n == 6 or n == 10 or n == 103 or n == 107 or n == 108 or n == 105 or n == 116 or n == 202 or n == 206 or n == 207 or n == 209 else (13.0 if n == 7 else 11.5))) if scontro else (12.5 if n <= 1 else 16.5)
	if n in [211, 215, 217]:   # mappa larga: si allontana quanto serve per farla stare tutta nella vista
		var v := get_viewport().get_visible_rect().size
		distanza = clampf(24.6 / maxf(0.5, v.x / maxf(1.0, v.y)), 16.0, 30.0)
	if n in [298, 299]:   # la mappa di Evershade si legge dall'alto, grande quanto la vista
		var v2 := get_viewport().get_visible_rect().size
		bersaglio = Vector3.ZERO
		distanza = clampf(13.4 / maxf(0.5, v2.x / maxf(1.0, v2.y)), 11.2, 22.0)
		if inclina_prima < 0.0:
			inclina_prima = inclinazione
		inclinazione = 1.4
	elif inclina_prima >= 0.0:
		inclinazione = inclina_prima
		inclina_prima = -1.0
	imbardata = 0.0
	_camera()

## Sagoma in piedi con immagine, su una basetta.
func _sagoma(immagine: String, alta: float, colore: Color) -> Node3D:
	var n := Node3D.new()
	var t := _tex(immagine)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(alta * t.get_width() / t.get_height(), alta)
	q.mesh = qm
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.metallic_specular = 0.0
	q.material_override = m
	q.position.y = alta / 2 + 0.05
	q.rotation.x = -0.12
	n.add_child(q)
	n.add_child(_basetta(alta * 0.3, colore))
	return n

func _basetta(r: float, colore: Color) -> MeshInstance3D:
	var b := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r * 1.08
	c.height = 0.07
	b.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.7
	b.material_override = m
	b.position.y = 0.035
	return b

## Miniatura 3D del modulo (Gruppo, Pericolo), in tinta unita come le originali.
func _miniatura(nome: String, alta: float, colore: Color) -> Node3D:
	var n := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://assets/modelli/%s.obj" % nome)
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.8
	m.metallic_specular = 0.15
	mi.material_override = m
	mi.scale = Vector3(alta, alta, alta)
	n.add_child(mi)
	return n

## Pedina di un Personaggio: sagoma colorata con il nome (non ci sono illustrazioni dei pregenerati nel modulo).
func _pedina(nome: String, colore: Color, alta: float) -> Node3D:
	var n := Node3D.new()
	var corpo := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = alta * 0.2
	cm.height = alta * 0.8
	corpo.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = colore.darkened(0.15)
	m.roughness = 0.6
	corpo.material_override = m
	corpo.position.y = alta * 0.4 + 0.07
	corpo.scale.z = 0.55
	n.add_child(corpo)
	var testa := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = alta * 0.15
	sm.height = alta * 0.3
	testa.mesh = sm
	testa.material_override = m
	testa.position.y = alta * 0.92
	n.add_child(testa)
	n.add_child(_basetta(alta * 0.3, colore))
	var l := Label3D.new()
	l.text = nome
	l.font = font_titoli
	l.font_size = 64
	l.pixel_size = 0.0034
	l.outline_size = 14
	l.modulate = Color(1, 0.96, 0.85)
	l.outline_modulate = Color(0.05, 0.04, 0.03)
	l.position = Vector3(0, alta * 1.22, 0)
	l.rotation.x = -0.5
	n.add_child(l)
	return n

## Segnalino tondo con un colore (Missione, Effetto Nemico).
func _gettone(colore: Color, raggio: float) -> Node3D:
	var n := Node3D.new()
	var b := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = raggio
	c.bottom_radius = raggio
	c.height = 0.1
	b.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = colore
	m.roughness = 0.6
	b.material_override = m
	b.position.y = 0.05
	n.add_child(b)
	return n

## Radice dei Lurelight: tre viticci che escono dal terreno.
func _radice(lato: float) -> Node3D:
	var n := Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.32, 0.42, 0.72)
	m.roughness = 0.85
	for k in 3:
		var b := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.01
		c.bottom_radius = lato * 0.06
		c.height = lato * (0.55 - 0.1 * k)
		b.mesh = c
		b.material_override = m
		var ang := TAU * k / 3.0
		b.position = Vector3(cos(ang) * lato * 0.14, c.height * 0.42, sin(ang) * lato * 0.14)
		b.rotation = Vector3(sin(ang) * 0.5, 0, -cos(ang) * 0.5)
		n.add_child(b)
	return n

func _segnalino() -> Node3D:
	var n := Node3D.new()
	var b := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.2
	c.bottom_radius = 0.2
	c.height = 0.08
	b.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.55, 0.15)
	b.material_override = m
	b.position.y = 0.04
	n.add_child(b)
	return n

func aggiorna() -> void:
	var s: Dictionary = Motore.s
	if s.is_empty():
		_metti_scheda(0)
		return
	var n: int = int(s.get("scheda", 0))
	_metti_scheda(n)
	var voluti := {}   # chiave -> {pos, crea: Callable, giu: bool}
	if (n == 2 or n == 4 or n == 6 or n == 7 or n == 10 or n == 13 or n == 15 or n == 103 or n == 107 or n == 108 or n == 105 or n == 116 or n == 202 or n == 206 or n == 207 or n == 209 or n == 211 or n == 215 or n == 217) and Motore.scontro != null:
		var sc = Motore.scontro
		var alta: float = lato_cella() * 1.05
		for u in sc.unita:
			if u.get("fuori", false) and not u.get("dorso", false):
				continue
			var p := _mondo_cella(u["cella"])
			if u["tipo"] == "pg" and u.get("dorso", false):
				p += Vector3(0, 0.55, 0)
			if u["tipo"] == "pg":
				var g: Dictionary = u["pg"]
				voluti["pg:" + g["nome"]] = {"pos": p, "giu": u.get("ko", false), "crea": _sagoma.bind("pg_" + g["nome"], alta * 1.05, Dati.COLORI[g["i"]])}
			elif u["tipo"] == "nemico":
				if u["id"] == "rogue":
					voluti["nemico:rogue"] = {"pos": p, "crea": _sagoma.bind("rogue", alta * 1.9, Color(0.5, 0.45, 0.4))}
				elif u["id"] == "servitore" or u["id"] == "guardia":
					voluti["fuga:" + u["id"] + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("servo" if u["id"] == "servitore" else "guardia", alta * 0.9, Color(0.5, 0.35, 0.15) if u["id"] == "servitore" else Color(0.3, 0.3, 0.4))}
				elif u["id"] == "piccoli":
					voluti["piccolo:" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("piccolo_" + u["lettera"], alta * 0.75, Color(0.45, 0.35, 0.15))}
				elif u["id"] == "radici":
					voluti["radice:" + u["lettera"]] = {"pos": p, "crea": _radice.bind(lato_cella())}
				elif u["id"] in ["servo6", "vestig", "vestig2"]:
					voluti[u["id"] + ":" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind(("servo6_" if u["id"] == "servo6" else "vestig_") + u["lettera"], alta, Color(0.35, 0.35, 0.45))}
				elif u["id"] == "fante":
					voluti["fante:" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("fante11", alta * 0.95, Color(0.45, 0.35, 0.2))}
				elif u["id"] in ["campione", "gigante", "arcimago", "tiratore"]:
					voluti["nemico:" + u["id"]] = {"pos": p, "crea": _sagoma.bind({"campione": "scudo11", "gigante": "gigante11", "arcimago": "arcimago11", "tiratore": "tiratore11"}[u["id"]], alta * 1.25, Color(0.6, 0.12, 0.1))}
				elif u["id"] == "cultista" or u["id"] == "scudo7":
					voluti[u["id"] + ":" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("cultista7" if u["id"] == "cultista" else "lunare7", alta * 0.95, Color(0.55, 0.12, 0.1) if u["id"] == "cultista" else Color(0.45, 0.5, 0.65))}
				elif u["id"] == "dracolich":
					voluti["nemico:dracolich"] = {"pos": p, "crea": _sagoma.bind("dracolich7", alta * 2.6, Color(0.3, 0.2, 0.06))}
				elif u["id"].begins_with("eroe_") or u["id"] in ["guardiano", "sacerdotessa"]:
					voluti["nemico:" + u["id"]] = {"pos": p, "crea": _sagoma.bind({"guardiano": "guardiano7", "sacerdotessa": "sacerdotessa7"}.get(u["id"], u["id"]), alta * 1.2, Color(0.6, 0.12, 0.1))}
				elif u["id"] == "blorc":
					voluti["blorc:" + u["lettera"]] = {"pos": p, "giu": u.get("rovescio", false), "crea": _sagoma.bind("blorc", alta * 0.85, Color(0.45, 0.4, 0.25))}
				elif u["id"] in ["capoblorc", "forgia", "seme", "demone", "demone2"]:
					voluti["nemico:" + u["id"]] = {"pos": p, "crea": _sagoma.bind("demone" if u["id"] == "demone2" else u["id"], alta * 1.2, Color(0.5, 0.3, 0.1))}
				elif u["id"] == "servo5":
					voluti["servo5:" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("servo", alta * 0.9, Color(0.45, 0.4, 0.3))}
				elif u["id"] == "sgherri" or u["id"] == "infetti":
					voluti[u["id"] + ":" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("sgherro" if u["id"] == "sgherri" else "infetto", alta * 0.95, Color(0.4, 0.3, 0.2) if u["id"] == "sgherri" else Color(0.2, 0.4, 0.3))}
				elif u.has("lettera"):
					voluti["scagnozzo:" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind(("divling_" if u["id"] == "divling" else "scagnozzo_") + u["lettera"], alta, Color(0.4, 0.3, 0.2))}
				else:
					voluti["nemico:" + u["id"]] = {"pos": p, "crea": _sagoma.bind("valerius" if u["id"] == "valerius2" else u["id"], alta * 1.1, Color(0.5, 0.1, 0.1))}
			elif u["tipo"] == "minatore" and u.get("alleato", "") == "dracolich":
				voluti["alleato"] = {"pos": p, "crea": _sagoma.bind("dracolich7", alta * 2.6, Color(0.2, 0.55, 0.3))}
			elif u["tipo"] == "minatore" and u.has("alleato"):
				voluti["alleato"] = {"pos": p, "crea": _sagoma.bind({"all_campione": "scudo11", "all_gigante": "gigante11", "all_arcimago": "arcimago11", "all_tiratore": "tiratore11"}[u["alleato"]], alta * 1.2, Color(0.2, 0.55, 0.3))}
			elif u["tipo"] == "minatore":
				voluti["minatore:" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("sgherro", alta * 0.85, Color(0.3, 0.5, 0.3))}
			elif u["tipo"] == "assassino":
				voluti["assassino"] = {"pos": p, "crea": _sagoma.bind("assassino", alta * 1.15, Color(0.5, 0.1, 0.1))}
			else:
				voluti["melmoso:" + u["lettera"]] = {"pos": p, "crea": _sagoma.bind("melmoso_" + u["lettera"], alta, Color(0.35, 0.4, 0.2))}
		for fk in sc.funghi:
			voluti["fungo:%d,%d" % [fk.x, fk.y]] = {"pos": _mondo_cella(fk), "crea": _gettone.bind(Color(0.3, 0.65, 0.45), 0.3)}
		if sc.agguato:
			for k in sc.danger:
				if not Dati.FOGLIO202["rosse"].has(k):
					voluti["pozzo:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.3, 0.04, 0.06), 0.3)}
			for k in sc.case_fatte:
				voluti["casa:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k) + Vector3(-0.3, 0, 0.3), "crea": _gettone.bind(Color(0.4, 0.3, 0.55), 0.18)}
		if sc.blorc:
			for k in sc.chiuse:
				if not Dati.FOGLIO209["rocce"].has(k):
					voluti["masso:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.4, 0.38, 0.36), 0.42)}
		if sc.drago:
			for a in ([] if sc.difesa else sc.altari7):
				var pa := _mondo_cella(a["cella"])
				voluti["altare7:%d,%d" % [a["cella"].x, a["cella"].y]] = {"pos": pa + Vector3(0, 0, -0.1), "crea": _gettone.bind(Color(0.36, 0.25, 0.08), 0.36)}
				for k in int(a["segn"]):
					voluti["altare7:%d,%d:%d" % [a["cella"].x, a["cella"].y, k]] = {"pos": pa + Vector3(-0.22 + 0.22 * k, 0.1, 0.1), "crea": _gettone.bind(Color(0.7, 0.1, 0.1) if not a["rotto"] else Color(0.45, 0.25, 0.4), 0.1)}
			for k in sc.adepti:
				voluti["adepto:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k) + Vector3(0.18, 0, 0.12), "crea": _sagoma.bind("cultista7", alta * 0.75, Color(0.2, 0.55, 0.3))}
			if sc.infermeria:
				voluti["infermeria"] = {"pos": _mondo_cella(Dati.FOGLIO217["infermeria"]), "crea": _miniatura.bind("pericolo", 0.9, Color(0.46, 0.13, 0.12))}
		if sc.assedio:
			for k in sc.trappole11:
				voluti["trappola:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.32, 0.07, 0.14), 0.24)}
			for k in Dati.FOGLIO211["triangoli"]:
				if sc.chiuse.has(k):
					voluti["barricata:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.4, 0.28, 0.16), 0.42)}
			for k in sc.colpite11:
				voluti["colpita:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k) + Vector3(0.3, 0, -0.3), "crea": _gettone.bind(Color(0.5, 0.48, 0.45), 0.2)}
			for k in sc.sgombre11:
				voluti["sgombra:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.5, 0.48, 0.45), 0.36)}
		if sc.officina:
			for t in sc.anello:
				voluti["sfera:%d" % sc.anello.find(t)] = {"pos": _mondo_cella(Dati.FOGLIO206["anello"][t[0]]), "crea": _gettone.bind(Color(0.25, 0.35, 0.95) if t[1] else Color(0.75, 0.75, 0.75), 0.32 if t[1] else 0.2)}
			for k in sc.altari_fatti:
				voluti["altare:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.4, 0.3, 0.55), 0.28)}
			for k in sc.crollati:
				voluti["crollato:%d,%d" % [k.x, k.y]] = {"pos": _mondo_cella(k), "crea": _gettone.bind(Color(0.55, 0.12, 0.1), 0.34)}
		if sc.gettone != null:
			voluti["effetto"] = {"pos": _mondo_cella(sc.gettone), "crea": _gettone.bind(Color(0.75, 0.15, 0.1), 0.3)}
		if sc.ultimo.has("t") and sc.ultimo["t"] != ultimo_colpo:
			ultimo_colpo = sc.ultimo["t"]
			_colpo(_mondo_cella(sc.ultimo["da"]), _mondo_cella(sc.ultimo["a"]), sc.ultimo.get("divinum", false))
	elif n <= 1 or n == 3 or n == 5 or n == 8 or n == 11 or n == 12 or n == 14 or n == 101 or n == 102 or n == 103 or n == 104 or n == 106 or n == 109 or n == 111 or n == 113 or n == 201 or n == 203 or n == 205 or n == 208 or n == 210 or n == 213 or n == 214:
		var L: Dictionary = Dati.luoghi(n)
		if L.has(s.get("gruppo", "")):
			var p := _mondo(L[s["gruppo"]]["p"]) + Vector3(-0.3, 0, 0.42)
			voluti["gruppo"] = {"pos": p, "crea": _miniatura.bind("gruppo", 1.0, Color(0.56, 0.46, 0.27))}
		if L.has(s.get("pericolo", "")):
			var p2 := _mondo(L[s["pericolo"]]["p"]) + Vector3(0.32, 0, 0.42)
			voluti["pericolo"] = {"pos": p2, "crea": _miniatura.bind("pericolo", 0.9, Color(0.46, 0.13, 0.12))}
		for pi in s.get("pericoli", []).size():
			var lp: String = s["pericoli"][pi]
			if L.has(lp):
				voluti["pericolo%d" % pi] = {"pos": _mondo(L[lp]["p"]) + Vector3(0.32 + 0.3 * pi, 0, 0.42), "crea": _miniatura.bind("pericolo", 0.9, Color(0.46, 0.13, 0.12))}
		if n == 213 or n == 214:
			for l in s.get("effetti10", []):
				voluti["brill13:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(0.3, 0, -0.3), "crea": _gettone.bind(Color(0.9, 0.8, 0.35), 0.2)}
			for l in s.get("terrori10", []):
				voluti["terrore13:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(0.35, 0, 0.1), "crea": _gettone.bind(Color(0.6, 0.08, 0.2), 0.2)}
		if n == 210 and s.has("fiducia"):
			for l in s.get("effetti10", []):
				voluti["effetto10:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(0.75, 0, -0.35), "crea": _gettone.bind(Color(0.55, 0.3, 0.75), 0.24)}
			for l in s.get("terrori10", []):
				voluti["terrore10:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(0.45, 0, 0.2), "crea": _gettone.bind(Color(0.6, 0.08, 0.2), 0.24)}
			var riga := 0
			for fz in ["mezzo", "confine", "scudi", "mente"]:
				voluti["fiducia:%s" % fz] = {"pos": _mondo(Vector2(([928, 1042, 1156, 1268, 1382][int(s["fiducia"][fz])]) / 1932.0, (1538 + 85 * riga) / 1932.0)), "crea": _segnalino}
				riga += 1
		if n == 205:
			for v in s.get("varchi", []):
				voluti["varco:%s-%s" % v] = {"pos": (_mondo(L[v[0]]["p"]) + _mondo(L[v[1]]["p"])) * 0.5, "crea": _gettone.bind(Color(0.35, 0.8, 0.95), 0.2)}
		var contati := {}
		for l in s.get("segnalini", []):
			if not L.has(l):
				continue
			var k: int = contati.get(l, 0)
			contati[l] = k + 1
			if n == 214:   # i cultisti possono essere tanti: file da cinque
				if k < 15:
					voluti["segn:%s:%d" % [l, k]] = {"pos": _mondo(L[l]["p"]) + Vector3(-0.9 + 0.3 * (k % 5), 0, -0.75 + 0.3 * int(k / 5)), "crea": _gettone.bind(Color(0.62, 0.14, 0.1), 0.12)}
				continue
			voluti["segn:%s:%d" % [l, k]] = {"pos": _mondo(L[l]["p"]) + Vector3(0.42 * k - 0.1, 0, 0.75 if n <= 1 else -0.25), "crea": _segnalino}
		for l in s.get("crolli", []):
			if L.has(l):
				voluti["crollo:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(0.0, 0, 0.0), "crea": _gettone.bind(Color(0.75, 0.1, 0.08), 0.5)}
		for l in s.get("vuoti", []):
			if L.has(l):
				voluti["vuoto:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(0.0, 0, -0.55), "crea": _gettone.bind(Color(0.35, 0.35, 0.4), 0.3)}
		for bd in s.get("bordi", []):
			for b2 in Dati.BORDI14:
				if int(b2[2]) == int(bd) and L.has(b2[0]) and L.has(b2[1]):
					voluti["bordo:%d" % int(bd)] = {"pos": (_mondo(L[b2[0]]["p"]) + _mondo(L[b2[1]]["p"])) * 0.5, "crea": _gettone.bind(Color(0.35, 0.35, 0.4), 0.3)}
		for l in s.get("missioni", []):
			if L.has(l):
				voluti["miss:" + l] = {"pos": _mondo(L[l]["p"]) + Vector3(-0.2 if n == 213 else -0.55, 0, -0.25), "crea": _gettone.bind(Color(0.25, 0.5, 0.8), 0.24)}
	for k in pedine.keys():
		if not voluti.has(k):
			pedine[k].queue_free()
			pedine.erase(k)
	for k in voluti:
		var v: Dictionary = voluti[k]
		if not pedine.has(k):
			var nodo: Node3D = v["crea"].call()
			nodo.position = v["pos"]
			add_child(nodo)
			pedine[k] = nodo
		else:
			var nodo: Node3D = pedine[k]
			if nodo.position.distance_to(v["pos"]) > 0.01:
				var tw := create_tween()
				tw.tween_property(nodo, "position", v["pos"], 0.45).set_trans(Tween.TRANS_SINE)
		pedine[k].rotation.z = 1.45 if v.get("giu", false) else 0.0

## Effetto di un colpo: un fascio che corre dall'attaccante al bersaglio e un lampo.
func _colpo(da: Vector3, a: Vector3, divinum: bool) -> void:
	var col := Color(0.45, 0.75, 1.0) if divinum else Color(1.0, 0.8, 0.4)
	var s := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.14
	sm.height = 0.28
	s.mesh = sm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.material_override = m
	s.position = da + Vector3(0, 0.6, 0)
	add_child(s)
	var tw := create_tween()
	tw.tween_property(s, "position", a + Vector3(0, 0.5, 0), 0.28)
	tw.tween_property(s, "scale", Vector3(3.2, 3.2, 3.2), 0.22)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, 0.22)
	tw.tween_callback(s.queue_free)

## Caselle da toccare quando il motore chiede una casella.
func _richiesta() -> void:
	for e in evidenze:
		e.queue_free()
	evidenze.clear()
	celle_attive.clear()
	var r: Dictionary = Motore.richiesta
	if r.get("tipo", "") != "casella":
		return
	var lato := lato_cella()
	var o: Array = r["opzioni"]
	for i in o.size():
		if o[i].has("luogo"):
			var d := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.38 if scheda_vista in [203, 208] else 0.62
			cm.bottom_radius = cm.top_radius
			cm.height = 0.02
			d.mesh = cm
			var dm := StandardMaterial3D.new()
			dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			dm.albedo_color = Color(0.4, 0.95, 0.55, 0.3)
			d.material_override = dm
			d.position = _mondo(Dati.luoghi(scheda_vista)[o[i]["luogo"]]["p"]) + Vector3(0, 0.015, 0.0 if scheda_vista in [203, 208] else 0.25)
			add_child(d)
			evidenze.append(d)
			celle_attive.append({"punto": d.position, "i": i})
			continue
		if not o[i].has("cella"):
			continue
		var q := MeshInstance3D.new()
		var pm := PlaneMesh.new()
		pm.size = Vector2(lato * 0.9, lato * 0.9)
		q.mesh = pm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(0.4, 0.95, 0.55, 0.38)
		q.material_override = m
		q.position = _mondo_cella(o[i]["cella"]) + Vector3(0, 0.012, 0)
		add_child(q)
		evidenze.append(q)
		celle_attive.append({"cella": o[i]["cella"], "i": i})

func _tocco(pos: Vector2) -> void:
	if celle_attive.is_empty():
		return
	var da := cam.project_ray_origin(pos)
	var dir := cam.project_ray_normal(pos)
	if abs(dir.y) < 0.001:
		return
	var p := da + dir * (-da.y / dir.y)
	var lato := lato_cella()
	# fra i luoghi vicini vince quello più vicino al dito, non il primo dell'elenco
	var scelto := -1
	var dm := 0.75
	for c in celle_attive:
		if c.has("punto"):
			var dp := Vector2(p.x - c["punto"].x, p.z - c["punto"].z).length()
			if dp <= dm:
				dm = dp
				scelto = c["i"]
	if scelto >= 0:
		cella_scelta.emit(scelto)
		return
	for c in celle_attive:
		if c.has("punto"):
			continue
		var w := _mondo_cella(c["cella"])
		if abs(p.x - w.x) <= lato / 2 and abs(p.z - w.z) <= lato / 2:
			cella_scelta.emit(c["i"])
			return

## Gesti: mouse (trascina = sposta, tasto destro = ruota, rotella = zoom) e tocco
## (un dito = sposta, due dita = pizzica per lo zoom, ruota come le dita e, salendo o scendendo insieme,
## inclina la vista; dopo un gesto a due dita il dito rimasto non sposta finché non si alzano tutte).
func gesto(ev: InputEvent, scala: float) -> void:
	var g := dita.evento(ev)
	if not g.is_empty():
		if g["clic"]:
			_tocco(g["centro"] * scala)
		if g["dita"] >= 2 or g["sposta"] != Vector2.ZERO:
			distanza /= g["zoom"]
			imbardata += g["ruota"]                   # la mappa gira come le dita
			inclinazione += g["inclina"] * 0.004      # due dita che salgono: vista più radente
			_sposta(g["sposta"])
		return
	if ev is InputEventMouse and ev.device == InputEvent.DEVICE_ID_EMULATION:
		return
	elif ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			distanza *= 0.92
			_camera()
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distanza *= 1.08
			_camera()
		elif ev.pressed:
			mouse_giu = ev.button_index
			trascinato = 0.0
		else:
			if ev.button_index == MOUSE_BUTTON_LEFT and trascinato < 6.0:
				_tocco(ev.position * scala)
			mouse_giu = -1
	elif ev is InputEventMouseMotion and mouse_giu >= 0:
		trascinato += ev.relative.length()
		if mouse_giu == MOUSE_BUTTON_LEFT:
			_sposta(ev.relative)
		else:
			imbardata -= ev.relative.x * 0.006
			inclinazione += ev.relative.y * 0.005
			_camera()
	elif ev is InputEventMagnifyGesture:
		distanza /= ev.factor
		_camera()
	elif ev is InputEventPanGesture:
		_sposta(-ev.delta * 8.0)

func _sposta(rel: Vector2) -> void:
	var k := distanza * 0.0011
	var destra := Vector3(cos(imbardata), 0, -sin(imbardata))
	var avanti := Vector3(sin(imbardata), 0, cos(imbardata))
	bersaglio -= destra * rel.x * k + avanti * rel.y * k
	_camera()

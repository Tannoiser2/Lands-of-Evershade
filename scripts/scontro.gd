## Combattimento. Foglio 2 (Atto 1, Assassino e Melmosi) e Fogli guidati dai dati (Dati.NEMICI, Dati.ATTIVAZIONI): sacchetto dell'Iniziativa, attivazioni, carte Azione, Nemici automatici.
extends RefCounted

var m                      # il motore
var cfg: Dictionary
var unita: Array = []      # {tipo: pg|melmoso|assassino, cella, pf, pg?, lettera?, ko?}
var attivati: Array = []   # Personaggi già attivati nel Round
var nemici_attivi: Array = []   # carte Nemico già attivate nel Round
var linea: Array = []      # carte Nemico da sinistra: melmosi, assassino, [raduno]
var usate := {}            # nome -> carte sul lato scuro
var carta_assassino := 0   # 0 = A02, 1 = A03
var pf_assassino := 0
var pf_assassino_max := 0
var round_n := 0
var registro: Array = []   # per il replay: [{da, a, chi}] movimenti e colpi
var ultimo := {}           # ultimo colpo, per gli effetti sul tavolo
# Fogli guidati dai dati
var generico := false
var nx := 6
var ny := 6
var chiuse: Array = Dati.CHIUSE
var celle_gruppo: Array = Dati.CELLE_GRUPPO
var mazzi := {}            # id del Nemico -> carte di Attivazione ancora da pescare
var ultima_carta := {}     # id del Nemico -> ultima carta di Attivazione rivelata
var vuoti: Array = []
var pericolose: Array = []
var tagliate := 0
var elite_ids: Array = ["canaglia", "capo"]
var barili_bloccati := 0
var casse_usate: Array = []
var gettone = null         # casella del segnalino Effetto Nemico (Salva di Frecce)
var trono := false         # Foglio 15, Sala del Trono
var fase2 := false         # Valerius sconfitto: bisogna resistere finché si calma
var marcatori := 0         # marcatori sulla carta Valerius Sconfitto
var spinte := 0            # marcatori sulla carta Spinta di Forza
var celle_minion: Array = []
var celle_cerchi: Array = []
var danno_pericolo := 5
var fuga := false          # Fogli 13 e 16, Fuga dal Palazzo
var vasi: Array = []       # Vasi non ancora rovesciati
var uscite: Array = []
var ign_arm := false      # l'attacco ignora l'Armatura del bersaglio
var da_porta = null        # un Personaggio è entrato in una casella di uscita
var prossima_etichetta := 1
var mazzo_servitori: Array = []
var nido := false            # AoH Foglio 7, «Nido dei Faderay»
var bordi: Array = []
var cantina := false         # AoH Foglio 8, «Nascondiglio»
var funghi: Array = []       # segnalini lasciati dagli Infetti sconfitti
var burrowers := false      # AoH Foglio 3, «Scontro nella Caverna»
var terrore_f := 0          # segnalini Terrore sulla Femmina di Scavatore (ne indeboliscono Armatura e Difficoltà, al massimo 4)
var scared := 0             # segnalini nello spazio «Scavatori Spaventati»
var rumore := false         # la carta Fare Rumore (R01) è in gioco
var sorgenti: Array = []    # fonti di rumore non ancora usate
var danger := {}            # casella -> danni all'ingresso
var senza_bersaglio := false
var miniera := false         # AoH Foglio 5 (Pozzo Minerario) e Foglio 16 (Camera Dissigillata)
var fase5 := 1
var pendii: Array = []
var ignora_bordi := false
var integrita := 0
var salvati := 0
var dive_n := 0
var roccia = null
var cerchi5: Array = []
var morti_servi := 0
var da_ritiro := false
var agguato := false         # SoL Foglio 2 (Agguato dei Lurelight)
var arm_lure := 5           # Armatura stampata; 2 nella versione adattata
var danni_lure := 0         # sconto ai danni nella versione adattata
var tagli := 0              # segnalini sulla carta Lurelight: ognuno toglie 1 Armatura
var case_fatte: Array = []  # case già esaminate (segnalino Terrore)
var nucleo := false         # la carta Estrarre il Nucleo (R05) è in gioco
var morsa_carica := false   # segnalino sulla carta Morsa della Natura
var divorato = null         # Personaggio nello spazio Divorato!
var div_traccia := 0
var officina := false        # SoL Foglio 6 (Sala di Manutenzione)
var corrotto := false        # SoL Foglio 7 (Dio Corrotto)
var blorc := false           # SoL Foglio 9 (Blorc delle Cascate Ardenti Gemelle)
var assedio := false         # SoL Fogli 11 e 12 (Veilkeep sotto assedio)
var cripta := 8              # Resistenza della Cripta
var rinforzi_n := 0          # ondate ancora da respingere
var polarita := ""           # "normale", "inversa" o "" (scudo spento)
var scorciatoia := false
var trappole11: Array = []
var colpite11: Array = []    # cerchi già colpiti dalla Catapulta
var sgombre11: Array = []    # macerie tolte prima della battaglia
var alleato11 := ""
var guida11 := 0             # dadi offerti dal Campione alleato
var drago := false           # SoL Fogli 15-18, il rituale di Makrash
var difesa := false          # Fogli 17 e 18: si combatte per il culto
var altari7: Array = []      # {cella, segn, rotto}
var rito := 1
var rinascita := 3
var esilio := 1
var gett_drago := 0
var pf_drago := 30
var drago_tri := true        # il prossimo colpo del drago cade sui triangoli (o sui quadrati)
var drago_uno := true        # ... sugli spazi I (o II)
var adepti: Array = []       # caselle con un Adepto (Fogli 17 e 18)
var pf_squadra := 0
var pf_squadra_max := 0
var feriti7: Array = []
var infermeria := false
var squadra_giu := false
var inf_segno := false
var inf_gett := 0
var usati7: Array = []
var pend7: Array = []        # chi deve ottenere Terrore per lo spazio in cui è entrato
var voci9: Array = []        # caselle con una voce già risolta
var adatta := true           # versione adattata al Gruppo (altrimenti «come stampato»)
var scala_danni := 0.4       # nella versione adattata i colpi fanno questa parte dei danni stampati
var marc_forgia := 0         # segnalini sulla carta del Macchinatore: ognuno vale Armatura
var arm_forgia := 5
var statica := 0             # segnalini sulla carta Statica Arcana
var anello: Array = []       # segnalini che girano: [indice nell'anello, pericoloso]
var altari_fatti: Array = [] # altari con un segnalino Terrore
var crollati: Array = []     # pilastri abbattuti
var resti_presi := false
var spegni := false          # la carta Spegnetelo! (R06) è in gioco
var intuito := 0             # segni di Intuizione sul Foglio 7
var macchine_viste: Array = []
var schemi := 0              # segnalini su Riconoscere gli Schemi (R07)
var su_trappola: Array = []  # chi è appena entrato in una casella con il fulmine (voce 319)
var demone_mosso := false    # il Demone ha subito danni e deve cambiare posto
var seme_perde: Array = []   # dadi che tolgono PF al Seme (4 = Vestigiale sconfitto, 20 = Demone Risorto sconfitto)
var fase_seme := false
var nuovo_round := false
var esito := ""             # voce da leggere al posto di vittoria/sconfitta ("87" Scavatori spaventati, "84" tane crollate)
var da_fase2 = null        # Valerius è a 0 PF: la fase 2 comincia al prossimo punto sicuro

func _init(motore, c: Dictionary) -> void:
	m = motore
	cfg = c

func pgs() -> Array:
	return unita.filter(func(u): return u["tipo"] == "pg")

func in_piedi() -> Array:
	return unita.filter(func(u): return u["tipo"] == "pg" and not u.get("ko", false))

func nemici() -> Array:
	return unita.filter(func(u): return u["tipo"] != "pg" and u["tipo"] != "minatore" and u.get("id", "") != "valerius2" and u.get("id", "") != "piccoli" and not u.get("sotto", false))

static func cheb(a: Vector2i, b: Vector2i) -> int:
	if a.x >= 100 or b.x >= 100:
		return _dist7(a, b)
	return max(abs(a.x - b.x), abs(a.y - b.y))

func _femmina() -> Array:
	return unita.filter(func(u): return u.get("id", "") == "femmina")

func _piccoli() -> Array:
	return unita.filter(func(u): return u.get("id", "") == "piccoli")

func a_cella(c: Vector2i):
	for u in unita:
		if u["cella"] == c and not u.get("ko", false) and not u.get("fuori", false) and u.get("id", "") != "radici":
			return u
	return null

func dentro(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < nx and c.y < ny and not chiuse.has(c) and not vuoti.has(c)

## Bordo speciale Entresol (Foglio 8): invalicabile fra le colonne 4 e 5, righe 1-5.
func _bordo(a: Vector2i, b: Vector2i) -> bool:
	if miniera and ignora_bordi:   # i Servitori ignorano i bordi
		return false
	if miniera or nido or agguato or officina or corrotto or blorc or assedio or drago:
		for e in bordi:
			if (e[0] == a and e[1] == b) or (e[0] == b and e[1] == a):
				return true
		return false
	if not cantina:
		return false
	return a.y == b.y and a.y >= 1 and a.y <= 5 and min(a.x, b.x) == 4 and max(a.x, b.x) == 5

static func dist(a: Vector2i, b: Vector2i) -> int:
	if a.x >= 100 or b.x >= 100:
		return _dist7(a, b)
	return abs(a.x - b.x) + abs(a.y - b.y)

const DIR := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## Caselle raggiungibili entro `passi`: i bloccanti fermano, gli amici si attraversano ma non ci si ferma sopra.
func raggiungibili(da: Vector2i, passi: int, blocca: Callable) -> Dictionary:
	var d := {da: 0}
	var coda := [da]
	while not coda.is_empty():
		var c: Vector2i = coda.pop_front()
		if d[c] >= passi:
			continue
		for v in DIR:
			var x: Vector2i = c + v
			if dentro(x) and not d.has(x) and not _bordo(c, x):
				var u = a_cella(x)
				if u != null and blocca.call(u):
					continue
				d[x] = d[c] + 1
				coda.append(x)
	var out := {}
	for c in d:
		if c != da and a_cella(c) == null:
			out[c] = d[c]
	return out

## Distanza di cammino da una casella a tutte le altre (ignora le pedine).
func cammino(da: Vector2i) -> Dictionary:
	var d := {da: 0}
	var coda := [da]
	while not coda.is_empty():
		var c: Vector2i = coda.pop_front()
		for v in DIR:
			var x: Vector2i = c + v
			if dentro(x) and not d.has(x) and not _bordo(c, x):
				d[x] = d[c] + 1
				coda.append(x)
	return d

## Copertura: il bersaglio è accanto a una casella chiusa e l'attaccante sta dall'altra parte.
func coperto(bersaglio: Vector2i, attaccante: Vector2i) -> bool:
	for v in DIR:
		if chiuse.has(bersaglio + v) or ((assedio or drago) and _bordo(bersaglio, bersaglio + v)):
			var rel: Vector2i = attaccante - bersaglio
			if rel.x * v.x + rel.y * v.y >= 1:
				return true
	return false

## ---------- preparazione ----------

func esegui() -> bool:
	var c: int = m.n_pg()
	if cfg.has("foglio"):
		await _prepara_generico()
		while true:
			round_n += 1
			var esito_g = await _round()
			if esito_g != null:
				return esito_g
			if difesa:
				_fine_round7()
				var fine7 = _finito()
				if fine7 != null:
					return fine7
			if trono and fase2:
				marcatori -= 1
				m.nota("Fine del Round: Valerius si calma un poco (marcatori %d)." % marcatori)
				if marcatori <= 0:
					return true
	pf_assassino_max = 6 * c
	pf_assassino = max(1, pf_assassino_max - int(cfg.get("riduci", 0)))
	unita.append({"tipo": "assassino", "cella": Dati.CELLA_ASSASSINO, "pf": pf_assassino})
	var lettere := "ABCDEF"
	for k in min(6, c + int(cfg.get("melmosi_piu", 0))):
		unita.append({"tipo": "melmoso", "cella": Dati.CELLE_MELMOSI[k], "pf": 1, "lettera": lettere[k]})
	linea = ["melmosi", "assassino"]
	if c >= 4:
		linea.append("raduno")
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella con il triangolo." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()
	m.nota("Inizia il Combattimento: Assassino Misterioso (%d PF) e %d Melmosi." % [pf_assassino, nemici().size() - 1])
	while true:
		round_n += 1
		var esito = await _round()
		if esito != null:
			return esito
	return false

func _finito():
	if generico and agguato:
		if in_piedi().is_empty():
			return false
		if unita.filter(func(u): return u.get("id", "") == "lure").is_empty():
			return true
		return null
	if generico and officina:
		if in_piedi().is_empty():
			return false
		return true if _di("forgia").is_empty() else null
	if generico and blorc:
		if in_piedi().is_empty():
			return false
		return true if _di("capoblorc").is_empty() else null
	if generico and assedio:
		if in_piedi().is_empty() or _cripta_violata():
			return false
		return true if rinforzi_n <= 0 and nemici().is_empty() else null
	if generico and drago:
		_fuori_zona7()
		if in_piedi().is_empty():
			return false
		if difesa:
			return false if esilio >= rinascita else (true if rinascita >= 10 else null)
		if _di("dracolich").is_empty():
			return true
		return false if rito >= 18 else null
	if generico and corrotto:
		if in_piedi().is_empty():
			return false
		return true if fase_seme and _di("seme").is_empty() else null
	if generico and miniera:
		if in_piedi().is_empty():
			return false
		if esito == "" and integrita <= 0:
			esito = "363" if fase5 == 1 else "346"
		if esito != "":
			_salva_stato_miniera()
			return true
		if fase5 == 2 and unita.filter(func(u): return u.get("id", "") == "tskm").is_empty():
			return true
		return null
	if generico and burrowers:
		if in_piedi().is_empty():
			return false
		if esito == "84":
			return true
		if scared >= m.n_pg() + 3:
			esito = "87"
			return true
		if _femmina().is_empty():
			return true
		return null
	if generico:
		if fuga:
			if in_piedi().is_empty():
				return false
			if m.s["segni"].has("H") and in_piedi().all(func(u): return _vicino_uscita(u["cella"])):
				return true
			return null
		if trono:
			if fase2 and marcatori <= 0:
				return true
		elif int(cfg["foglio"]) in [6, 10, 108, 107]:
			if in_piedi().is_empty():
				return false
			if unita.filter(func(u): return u["tipo"] == "nemico" and elite_ids.has(u["id"])).is_empty():
				return true
		elif nemici().is_empty():
			return true
		if in_piedi().is_empty():
			return false
		return null
	if pf_assassino <= 0:
		return true
	if in_piedi().is_empty():
		return false
	return null

func _round():
	attivati = []
	nemici_attivi = []
	var sacca := []
	for k in m.n_pg():
		sacca.append("d")
	for k in int(cfg.get("bianchi", 2)):
		sacca.append("b")
	for k in int(cfg.get("neri", 2)):
		sacca.append("n")
	var bianchi := 0
	var neri := 0
	m.nota("Round %d." % round_n)
	while not sacca.is_empty():
		var t: String = sacca.pop_at(m.rng.randi() % sacca.size())
		if t == "d":
			t = "b" if neri > bianchi else "n"
		var da_attivare := in_piedi().filter(func(u): return not attivati.has(u))
		if t == "b":
			bianchi += 1
			if da_attivare.is_empty():
				break
			await _attiva_scelto(da_attivare)
		else:
			neri += 1
			if nemici_attivi.size() >= linea.size():
				break
			await _attiva_nemico(linea[nemici_attivi.size()])
		if da_fase2 != null:
			await _inizia_fase2(da_fase2)
		if da_ritiro:
			await _ritiro5()
		if corrotto:
			await _dopo_corrotto()
			if nuovo_round:
				nuovo_round = false
				return _finito()
		var f = _finito()
		if f != null:
			return f
	# chi non si è ancora attivato si attiva ora, da sinistra a destra
	while nemici_attivi.size() < linea.size():
		await _attiva_nemico(linea[nemici_attivi.size()])
		if da_fase2 != null:
			await _inizia_fase2(da_fase2)
		if da_ritiro:
			await _ritiro5()
		if corrotto:
			await _dopo_corrotto()
			if nuovo_round:
				nuovo_round = false
				return _finito()
		var f = _finito()
		if f != null:
			return f
	while true:
		var resto := in_piedi().filter(func(u): return not attivati.has(u))
		if resto.is_empty():
			break
		await _attiva_scelto(resto)
		if da_fase2 != null:
			await _inizia_fase2(da_fase2)
		if da_ritiro:
			await _ritiro5()
		if corrotto:
			await _dopo_corrotto()
			if nuovo_round:
				nuovo_round = false
				return _finito()
		var f = _finito()
		if f != null:
			return f
	return null

func _attiva_scelto(da_attivare: Array) -> void:
	var i := 0
	if da_attivare.size() > 1:
		i = await m.chiedi({"tipo": "scelta", "titolo": "Segnalino bianco", "testo": "Tocca al Gruppo. Chi si attiva?",
			"opzioni": da_attivare.map(func(u): return {"e": "%s (%d PF)" % [u["pg"]["nome"], u["pg"]["pf"]]})})
	await _attiva_pg(da_attivare[i])

## ---------- attivazione di un Personaggio ----------

func _attiva_pg(u: Dictionary) -> void:
	attivati.append(u)
	u["lure"] = 0
	u["rip7"] = false
	if assedio:
		_rinforzi11()
	var g: Dictionary = u["pg"]
	if u.get("divorato", false):
		await _attiva_divorato(u)
		return
	# le carte tornano sul lato chiaro; Comando solo pagando 1 Fato
	var scure: Array = usate[g["nome"]]
	for c in scure.duplicate():
		if Dati.CARTE[c]["tipo"] != "com":
			scure.erase(c)
	for c in scure.duplicate():
		if g["fato"] > 0:
			var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Attivazione di %s" % g["nome"], "testo": "%s è sul lato scuro: si ricarica solo pagando 1 Fato." % Dati.CARTE[c]["nome"],
				"opzioni": [{"e": "Paga 1 Fato e ricarica"}, {"e": "Lascia la carta scarica"}], "attivo": g["nome"]})
			if i == 0:
				g["fato"] -= 1
				scure.erase(c)
	if blorc and Dati.FOGLIO209["sole"].has(u["cella"]):
		await _scotta(u)
		if u.get("ko", false):
			return
	var azioni := 2
	var divinum_usato := false
	while azioni > 0 and not u.get("ko", false) and _finito() == null:
		if drago:
			await _dopo7()
			if u.get("ko", false) or _finito() != null:
				break
		if corrotto:
			await _dopo_corrotto()
			if nuovo_round or u.get("ko", false) or _finito() != null:
				break
		if da_fase2 != null:
			await _inizia_fase2(da_fase2)
		if da_ritiro:
			await _ritiro5()
		if da_porta != null:
			var finisce: bool = await _porta(da_porta)
			if finisce or _finito() != null:
				break
		var ops := []
		var cosa := []
		var mosse := raggiungibili(u["cella"], g["mob"], func(x): return x["tipo"] != "pg" and x["tipo"] != "minatore" and x.get("id", "") != "piccoli")
		ops.append({"e": "Muovi (fino a %d caselle)" % g["mob"], "attiva": not mosse.is_empty()})
		cosa.append("muovi")
		for c in g["carte"]:
			var k: Dictionary = Dati.CARTE[c]
			if k["tipo"] == "att" and k["arma"] == g["arma"]:
				var bers := _bersagli(u, c)
				ops.append({"e": "%s (%s contro la Difficoltà del Nemico)" % [k["nome"], k["att"]], "attiva": not bers.is_empty() and not scure.has(c), "carta": c})
				cosa.append(c)
			elif k["tipo"] == "com":
				var amici := _comandabili(u, k)
				ops.append({"e": "%s (CAR, difficoltà 8: fa attivare subito un compagno)" % k["nome"], "attiva": not amici.is_empty() and not scure.has(c), "carta": c})
				cosa.append(c)
		if nido:
			if u.get("dorso", false):
				ops = []
				cosa = []
				for c in g["carte"]:
					var k2: Dictionary = Dati.CARTE[c]
					if k2["tipo"] == "att" and k2["arma"] == g["arma"]:
						ops.append({"e": "%s (dal dorso: Armatura ignorata, +3 danni)" % k2["nome"], "attiva": not scure.has(c), "carta": c})
						cosa.append(c)
				ops.append({"e": "Usare il Fischietto (INT o CAR, difficoltà 10: sposta il Faderay)"})
				cosa.append("fischietto")
				ops.append({"e": "Saltare giù (su un rombo libero entro 2 caselle dal Faderay)"})
				cosa.append("giu")
			else:
				var fad_n: Array = unita.filter(func(k): return k.get("id", "") == "rogue")
				var su_rombo: bool = Dati.FOGLIO107["rombi"].has(u["cella"])
				var in_cerchio: bool = not fad_n.is_empty() and Dati.FOGLIO107["cerchi"].has(fad_n[0]["cella"])
				ops.append({"e": "Saltare sul dorso del Faderay (richiede un rombo per voi e il Faderay su un cerchio; FOR o AGI, difficoltà 8, servono 2 successi)", "attiva": su_rombo and in_cerchio and pgs().filter(func(k): return k.get("dorso", false)).size() < 5})
				cosa.append("sudorso")
				ops.append({"e": "Usare il Fischietto (INT o CAR, difficoltà 10: sposta il Faderay)", "attiva": not fad_n.is_empty()})
				cosa.append("fischietto")
				if m.s["segni"].has("O") and not fad_n.is_empty():
					ops.append({"e": "Attirarlo giù (INT o CAR, difficoltà 8, +1 dado con Addestrare Animali o Intrattenitore: ignorate Resistenza, e con 2 successi anche l'Armatura)"})
					cosa.append("lure")
				if u["cella"] == Dati.FOGLIO107["nota372"]:
					ops.append({"e": "Esaminare i resti del banchetto (voce 372)"})
					cosa.append("372")
		if generico and int(cfg["foglio"]) == 7:
			var vicini_n: Array = nemici().filter(func(n): return n["tipo"] == "nemico" and dist(n["cella"], u["cella"]) == 1)
			ops.append({"e": "Spingere giù dalla piattaforma (FOR, difficoltà 9: spinge di tanti passi quanti i successi un Nemico accanto)", "attiva": not vicini_n.is_empty()})
			cosa.append("spingi")
			ops.append({"e": "Tagliare la catena (solo a distanza; AGI, difficoltà 11, +2 dadi con Tiro: con 3 successi una piattaforma precipita, con 1 oscilla)", "attiva": g["arma"] == "distanza" and tagliate < 2})
			cosa.append("catena")
		if miniera:
			_azioni_miniera(u, ops, cosa)
		if officina:
			_azioni_officina(u, ops, cosa)
		if drago:
			_azioni_drago(u, ops, cosa)
		if assedio and Dati.FOGLIO211["cunicoli"].has(u["cella"]):
			ops.append({"e": "Il passaggio segreto: attraversarlo (AGI o INT, difficoltà 8)" if scorciatoia else "Il passaggio segreto: sgombrarlo (FOR, difficoltà 10, servono almeno 4 successi)"})
			cosa.append("cunicolo11")
		if blorc and Dati.FOGLIO209["voci"].has(u["cella"]):
			var v9: int = Dati.FOGLIO209["voci"][u["cella"]]
			ops.append({"e": {483: "Suonare il corno d'ottone (FOR o CAR, difficoltà 9, +1 dado con Intrattenitore o Atletica: con 2 successi crollano due massi)", 488: "Esaminare la pozza rossa fra le rocce", 493: "Frugare lo zaino strappato"}[v9], "attiva": not voci9.has(u["cella"])})
			cosa.append("voce9")
		if corrotto:
			var im: int = Dati.FOGLIO207["macchine"].find(u["cella"])
			if im >= 0:
				ops.append({"e": "Indagare la macchina (INT, difficoltà 10%s, +1 dado con Splendore, Divinum, Indagine o Sapere: servono 4 successi, con 2 costa 2 Terrore)" % (", +2 dadi per ciò che avete letto nella grotta" if m.s["segni"].has("8") else ""), "attiva": not macchine_viste.has(im)})
				cosa.append("macchina")
		if agguato:
			ops.append({"e": "Esaminare le liane (INT, difficoltà 10, +1 dado con Indagine, Sapere o Vigilanza: con 3 successi leggete la voce di una casa entro 2 caselle)", "attiva": not _case_libere(u["cella"], 2).is_empty()})
			cosa.append("liane")
			if nucleo:
				var lu: Array = _lurelight()
				ops.append({"e": "Estrarre il Nucleo (AGI, difficoltà 9, +1 dado con Addestrare Animali, Sapere o Piccolo: il Lurelight perde 15 PF)", "attiva": not lu.is_empty() and dist(lu[0]["cella"], u["cella"]) == 1})
				cosa.append("nucleo")
		if trono:
			var qui_trono: bool = u["cella"] == Dati.FOGLIO15["trono"]
			ops.append({"e": "Sedersi sul Trono (INT, difficoltà 10: il Trono scotta)", "attiva": qui_trono})
			cosa.append("trono")
			if fase2:
				var v2: Array = unita.filter(func(x): return x.get("id", "") == "valerius2" and dist(x["cella"], u["cella"]) <= 1)
				ops.append({"e": "Immobilizzare Valerius (FOR o AGI, difficoltà 8: con 2 successi togliete un marcatore)", "attiva": not v2.is_empty()})
				cosa.append("blocca")
		if fuga:
			var vasi_vicini: Array = vasi.filter(func(c): return dist(c, u["cella"]) <= 1)
			ops.append({"e": "Rovesciare il Vaso (FOR, difficoltà 8, +1 dado con Atletica o Grande: 3 successi sconfiggono tutti i Nemici accanto al vaso, 1 successo ne sconfigge uno)", "attiva": not vasi_vicini.is_empty()})
			cosa.append("vaso")
		if generico and int(cfg["foglio"]) == 6:
			var puo: bool = not Dati.FOGLIO6["casse"].filter(func(c): return not casse_usate.has(c) and dist(c, u["cella"]) <= 1 and not nemici().filter(func(n): return n["tipo"] == "nemico" and dist(n["cella"], c) <= 1).is_empty()).is_empty()
			ops.append({"e": "Rovesciare le Casse (FOR, difficoltà 10: danni pari ai successi più 3 a un Nemico accanto a una cassa vicina)", "attiva": puo})
			cosa.append("casse")
		if burrowers:
			var vicine: Array = sorgenti.filter(func(c): return cheb(c, u["cella"]) <= 1)
			ops.append({"e": "Fare rumore (FOR o CAR, difficoltà 9, +2 dadi con Intrattenitore: spaventa gli Scavatori vicino a una fonte di rumore, oppure Terrore sulla Femmina)", "attiva": rumore and not vicine.is_empty()})
			cosa.append("rumore")
			ops.append({"e": "Far crollare il terreno (richiede la polvere dwergen; AGI o INT, difficoltà 10, +1 dado con Ingegneria: toglie gli Scavatori intorno a te)", "attiva": m.s["segni"].has("H")})
			cosa.append("crollo")
		ops.append({"e": "Esplosione di Divinum (INT e dado Divinum, difficoltà 10; dà 1 Terrore)", "attiva": not divinum_usato and not _raggiunge(u).is_empty(), "carta": "DIV"})
		cosa.append("divinum")
		var caduti := pgs().filter(func(x): return x.get("ko", false) and dist(x["cella"], u["cella"]) <= 1)
		if not caduti.is_empty():
			ops.append({"e": "Primo Soccorso a %s (AGI o INT, difficoltà 6)" % caduti[0]["pg"]["nome"]})
			cosa.append("soccorso")
		ops.append({"e": "Termina l'attivazione"})
		cosa.append("fine")
		var i: int = await m.chiedi({"tipo": "scelta", "titolo": "%s: azione %d di 2" % [g["nome"], 3 - azioni], "testo": "", "opzioni": ops, "attivo": g["nome"], "mano": true})
		var a: String = cosa[i]
		if a == "fine":
			break
		elif a == "muovi":
			var celle: Array = mosse.keys()
			var j: int = await m.chiedi({"tipo": "casella", "titolo": "Movimento di %s" % g["nome"], "testo": "Toccate la casella di arrivo.",
				"opzioni": celle.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}) + [{"e": "Annulla"}], "attivo": g["nome"]})
			if j >= celle.size():
				continue
			_sposta(u, celle[j])
			if agguato and _radice_in(u["cella"]) != null:
				unita.erase(_radice_in(u["cella"]))
				m.nota("%s calpesta la Radice: viene scartata." % g["nome"])
		elif a.ends_with("7") and a in ["rip7", "disturba7", "ballista7", "passo7", "fonte7", "evoca7", "assalta7"]:
			if await _fa_drago(u, a):
				continue
		elif a == "cunicolo11":
			if await _cunicolo11(u):
				break
		elif a == "voce9":
			await _voce9(u)
		elif a == "macchina":
			await _indaga_macchina(u)
		elif a.begins_with("off:"):
			await _interagisci_officina(u, a)
		elif a == "liane":
			await _esamina_liane(u)
		elif a == "nucleo":
			await _estrai_nucleo(u, 0)
		elif a == "sudorso":
			await _salta_sul_dorso(u)
		elif a == "giu":
			await _salta_giu(u)
		elif a == "fischietto":
			await _fischietto(u)
		elif a == "372":
			await _interagisci_372(u)
		elif a == "lure":
			var rl: Dictionary = await _tira({"chi": g, "att": ["INT", "CAR"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Addestrare Animali", "Intrattenitore"]}], "soglia": 1,
				"titolo": "Attirarlo giù: INT o CAR, difficoltà 8.", "supporti": _supporti(u, false)})
			u["lure"] = 2 if int(rl["succ"]) >= 2 else (1 if int(rl["succ"]) >= 1 else 0)
			m.nota("%s attira il Faderay: %s." % [g["nome"], "ignora Armatura e Resistenza" if u["lure"] == 2 else ("ignora la Resistenza" if u["lure"] == 1 else "nessun effetto")])
		elif a == "spingi":
			await _spingi_nemico(u)
		elif a == "catena":
			await _taglia_catena(u)
		elif a == "guida":
			await _guida_minatori(u)
		elif a == "scala":
			await _getta_scala(u)
		elif a == "roccia":
			await _spingi_roccia(u)
		elif a == "tentacoli":
			await _strappa_tentacoli(u)
		elif a == "trono":
			await _siedi_trono(u)
		elif a == "blocca":
			await _blocca_valerius(u)
		elif a == "casse":
			await _rovescia_casse(u)
		elif a == "vaso":
			await _rovescia_vaso(u)
		elif a == "rumore":
			await _fare_rumore(u)
		elif a == "crollo":
			await _crollo_terreno(u)
		elif a == "divinum":
			divinum_usato = true
			await _divinum(u)
		elif a == "soccorso":
			var r: Dictionary = await _tira({"chi": g, "att": ["AGI", "INT"], "diff": 6, "bonus": [{"q": 1, "chiavi": ["Medicina", "Sopravvivenza"]}],
				"soglia": 1, "titolo": "Primo Soccorso: AGI o INT, difficoltà 6.", "supporti": _supporti(u, false)})
			if r["succ"] >= 1:
				_stabilizza(caduti[0])
		elif Dati.CARTE[a]["tipo"] == "att":
			await _attacco(u, a)
			scure.append(a)
		elif Dati.CARTE[a]["tipo"] == "com":
			scure.append(a)
			var r: Dictionary = await _tira({"chi": g, "att": ["CAR"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Comando"]}], "soglia": 2,
				"titolo": "Comando: CAR, difficoltà 8, servono 2 successi.", "supporti": _supporti(u, false)})
			if r["succ"] >= 2:
				var amici := _comandabili(u, Dati.CARTE[a])
				var j := 0
				if amici.size() > 1:
					j = await m.chiedi({"tipo": "scelta", "titolo": "Comando", "testo": "Chi si attiva subito?", "opzioni": amici.map(func(x): return {"e": x["pg"]["nome"]})})
				m.nota("%s comanda: %s si attiva subito." % [g["nome"], amici[j]["pg"]["nome"]])
				await _attiva_pg(amici[j])
				return
		azioni -= 1
		m.aggiornato.emit()
	if da_porta != null and not u.get("ko", false) and _finito() == null:
		await _porta(da_porta)
	if drago:
		await _dopo7()

func _comandabili(u: Dictionary, k: Dictionary) -> Array:
	return in_piedi().filter(func(x): return x != u and not attivati.has(x) and dist(x["cella"], u["cella"]) <= int(k["raggio"]))

func _bersagli(u: Dictionary, carta: String) -> Array:
	if u.get("dorso", false):
		return nemici().filter(func(x): return x.get("id", "") == "rogue")
	var mischia: bool = Dati.CARTE[carta]["arma"] == "mischia"
	return nemici().filter(func(x):
		var d := dist(x["cella"], u["cella"])
		return d == 1 if mischia else (d >= 2 and d < 99))

func _sposta(u: Dictionary, a: Vector2i) -> void:
	registro.append({"chi": _nome(u), "da": u["cella"], "a": a})
	var prima11: Vector2i = u["cella"]
	u["cella"] = a
	if assedio and u["tipo"] == "pg":
		if trappole11.has(a):
			trappole11.erase(a)
			m.nota("%s fa scattare una trappola." % u["pg"]["nome"])
			_perde(u, 3)
		if (polarita == "normale" and prima11.x > 7 and a.x <= 7) or (polarita == "inversa" and prima11.x < 7 and a.x >= 7):
			m.nota("%s attraversa lo scudo magico." % u["pg"]["nome"])
			_perde(u, _danno6(5))
	if drago and u["tipo"] == "pg":
		if _f7().get("terrore", []).has(a):
			pend7.append(u)
		for al in altari7:
			if al["rotto"] and al["segn"] > 0 and _vicino_altare(a, al, 1):
				al["segn"] = 0
				m.nota("%s spegne l'altare riacceso." % u["pg"]["nome"])
	if nido and u.get("id", "") == "rogue":
		for k in pgs():
			if k.get("dorso", false):
				k["cella"] = a
	if cantina and funghi.has(a):
		funghi.erase(a)
		var best: Variant = null
		var campo := cammino(a)
		for c in campo:
			if a_cella(c) == null and not funghi.has(c) and (best == null or campo[c] < campo[best]):
				best = c
		if best != null:
			funghi.append(best)
		m.nota("Il segnalino fungo si sposta nella casella vuota più vicina.")
	if fuga and u["tipo"] == "pg" and uscite.has(a) and not m.s["segni"].has("H"):
		da_porta = u
	if u["tipo"] == "minatore" and not assedio and a == Vector2i(0, 0):
		unita.erase(u)
		salvati += 1
		m.nota("Un Minatore è in salvo (%d segnalini sulla carta Minatori)." % salvati)
		_controlla_minatori()
	if corrotto and Dati.FOGLIO207["trappole"].has(a):
		su_trappola.append(u)
	if (burrowers or nido or miniera or agguato or officina or corrotto or blorc or assedio or drago) and u["tipo"] == "pg":
		if danger.has(a):
			var g3: Dictionary = u["pg"]
			g3["pf"] = max(0, g3["pf"] - int(danger[a]))
			m.nota("%s entra in uno spazio pericoloso e perde %d PF (%d PF)." % [g3["nome"], int(danger[a]), g3["pf"]])
			if g3["pf"] <= 0:
				u["ko"] = true
				g3["fato"] = min(10, g3["fato"] + 1)
				g3["ferite"] += 1
		if burrowers and a == Dati.FOGLIO103["rumore89"] and not rumore:
			_scopri_rumore(a)
	if u["tipo"] == "pg" and pericolose.has(a):
		var g: Dictionary = u["pg"]
		g["pf"] = max(0, g["pf"] - danno_pericolo)
		m.nota("%s entra in uno spazio pericoloso e perde %d PF (%d PF)." % [g["nome"], danno_pericolo, g["pf"]])
		if g["pf"] <= 0:
			u["ko"] = true
			g["fato"] = min(10, g["fato"] + 1)
			g["ferite"] += 1
	m.aggiornato.emit()

## Caduta nel vuoto (Foglio 7): chi attraversa un bordo rosso è eliminato dal Combattimento.
func _cade(u: Dictionary) -> void:
	m.nota("%s precipita nel vuoto ed è eliminato dal Combattimento." % _nome(u))
	if u["tipo"] == "pg":
		u["ko"] = true
		u["fuori"] = true
		u["cella"] = Vector2i(-9, -9)
		u["pg"]["fato"] = min(10, u["pg"]["fato"] + 1)
	else:
		unita.erase(u)
	m.aggiornato.emit()

## Spinge di `n` caselle nella direzione `v`; nel Foglio 7 vuoto e bordi rossi significano caduta.
func _spingi(u: Dictionary, v: Vector2i, n: int) -> void:
	var arrivo: Vector2i = u["cella"]
	for k in n:
		var next: Vector2i = arrivo + v
		if cantina and _bordo(arrivo, next):
			if v.x < 0 and dentro(next) and a_cella(next) == null and u["tipo"] == "pg":
				var gg: Dictionary = u["pg"]
				gg["pf"] = max(0, gg["pf"] - 6)
				m.nota("%s viene scagliato attraverso il bordo Entresol e perde 6 PF (%d PF)." % [gg["nome"], gg["pf"]])
				if gg["pf"] <= 0:
					u["ko"] = true
					gg["fato"] = min(10, gg["fato"] + 1)
					gg["ferite"] += 1
				arrivo = next
				continue
			break
		var fuori: bool = next.x < 0 or next.y < 0 or next.x >= nx or next.y >= ny or vuoti.has(next)
		if int(cfg.get("foglio", 0)) == 7 and fuori:
			_cade(u)
			return
		if dentro(next) and a_cella(next) == null:
			arrivo = next
		else:
			break
	if arrivo != u["cella"]:
		_sposta(u, arrivo)

func _nome(u: Dictionary) -> String:
	if u["tipo"] == "pg":
		return u["pg"]["nome"]
	if u.has("alleato"):
		return u["nome"]
	if u["tipo"] == "nemico":
		if u.get("ritornato", false):
			return "Figmento Ritornato"
		if u.get("id", "") == "radici":
			return "Radice"
		if u.get("id", "") == "cultista":
			return "Cultista %s" % u["lettera"]
		if u.get("id", "") == "scudo7":
			return "Scudo della Luna %s" % u["lettera"]
		if u.get("id", "") == "fante":
			return "Fante %s" % u["lettera"]
		if u.get("id", "") == "blorc":
			return "Blorc %s" % u["lettera"]
		if u.get("id", "") == "servo6":
			return "Servitore %s" % u["lettera"]
		if u.get("id", "") == "vestig" or u.get("id", "") == "vestig2":
			return "Vestigiale %s" % u["lettera"]
		if u.get("id", "") == "servo5":
			return "Servitore %s" % u["lettera"]
		if u.get("id", "") == "piccoli":
			return "Piccolo Scavatore %s" % u["lettera"]
		if u.get("id", "") == "servitore" or u.get("id", "") == "guardia":
			return ("Servitore %s" if u["id"] == "servitore" else "Guardia %s") % u["lettera"]
		return Dati.NEMICI[u["id"]]["nome"] if not u.has("lettera") else ("Divling %s" if u["id"] == "divling" else "Scagnozzo %s") % u["lettera"]
	if u["tipo"] == "ambiente":
		return u.get("nome", "Salva di Frecce")
	return "Assassino" if u["tipo"] == "assassino" else "Melmoso %s" % u["lettera"]

func _difficolta(n: Dictionary) -> int:
	if n["tipo"] == "nemico" and n["id"] == "femmina":
		return max(2, 11 - min(4, terrore_f))
	if assedio and n["tipo"] == "nemico" and n["id"] == "fante":
		return 8 + (2 if _campione_vicino(n["cella"]) else 0)
	if n["tipo"] == "nemico":
		return max(2, int(Dati.NEMICI[n["id"]]["diff"]) - 2 * intuito)
	return 9 if n["tipo"] == "assassino" else 6

func _supporti(u: Dictionary, reazione: bool) -> Array:
	var out := []
	if schemi > 0:
		out.append({"pg": u["pg"], "nome": "Riconoscere gli Schemi (segnalini: %d)" % schemi, "dadi": 2, "usa": func(): schemi -= 1})
	if guida11 > 0:
		out.append({"pg": u["pg"], "nome": "la Guida del Campione (dadi rimasti: %d)" % guida11, "dadi": 1, "usa": func(): guida11 -= 1})
	for x in in_piedi():
		if x == u:
			continue
		for c in x["pg"]["carte"]:
			var k: Dictionary = Dati.CARTE[c]
			if k["tipo"] == "sup" and not usate[x["pg"]["nome"]].has(c) and (reazione or not k.get("solo_reazioni", false)):
				var nome: String = x["pg"]["nome"]
				out.append({"pg": x["pg"], "nome": k["nome"], "dadi": k["dadi"], "usa": func(): usate[nome].append(c)})
	return out

func _scegli_nemico(u: Dictionary, lista: Array, titolo: String) -> Dictionary:
	if lista.size() == 1:
		return lista[0]
	var i: int = await m.chiedi({"tipo": "casella", "titolo": titolo, "testo": "Toccate il bersaglio.",
		"opzioni": lista.map(func(x): return {"e": _nome(x) + (" (in copertura)" if coperto(x["cella"], u["cella"]) else ""), "cella": x["cella"]}), "attivo": u["pg"]["nome"]})
	return lista[i]

func _attacco(u: Dictionary, carta: String) -> void:
	var g: Dictionary = u["pg"]
	var k: Dictionary = Dati.CARTE[carta]
	var n: Dictionary = await _scegli_nemico(u, _bersagli(u, carta), k["nome"])
	var atts := [k["att"]] + ([k["att2"]] if k.has("att2") else [])
	var piu: int = (1 if k["arma"] == "mischia" else 0) + int(k.get("piu", 0))
	var r: Dictionary = await _tira({"chi": g, "att": atts, "diff": _difficolta(n), "bonus": [], "soglia": 1,
		"titolo": "%s contro %s: %s, difficoltà %d. I danni sono pari ai successi%s%s." % [k["nome"], _nome(n), " o ".join(atts), _difficolta(n), " +%d" % piu if piu > 0 else "",
			", meno l'Armatura %d" % _armatura(n) if _armatura(n) > 0 and not k.get("ignora", false) else ""],
		"supporti": _supporti(u, false)})
	if r["succ"] >= 1:
		var danni: int = r["succ"] + piu
		_ferisci_nemico(u, n, danni, false, k.get("ignora", false), k["arma"] == "distanza")
	else:
		m.nota("%s manca %s." % [g["nome"], _nome(n)])

func _divinum(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var n: Dictionary = await _scegli_nemico(u, _raggiunge(u), "Esplosione di Divinum")
	var r: Dictionary = await _tira({"chi": g, "att": ["INT"], "diff": 10, "bonus": [], "soglia": 2, "div": true,
		"titolo": "Esplosione di Divinum contro %s: INT, difficoltà 10. Con 2 successi: dado Divinum +1 danni. Altrimenti: metà del dado." % _nome(n),
		"supporti": _supporti(u, false)})
	var danni: int = r["div"] + 1 if r["succ"] >= 2 else int(ceil(r["div"] / 2.0))
	_ferisci_nemico(u, n, danni, true)
	await _terrore(g)

## Tiro con le regole speciali del Foglio 15: vicino al Trono si può guadagnare Terrore per più dadi o per il Divinum D12.
func _tira(spec: Dictionary) -> Dictionary:
	if trono:
		var u: Variant = null
		for x in pgs():
			if x["pg"] == spec["chi"]:
				u = x
		if u != null and dist(u["cella"], Dati.FOGLIO15["trono"]) <= 1 and not u.get("ko", false):
			var opz := [{"e": "No"}, {"e": "Guadagna 1 Terrore: tira 2 dadi in più"}]
			if spec.get("div", false) and int(spec["chi"]["div"]) < 12:
				opz.append({"e": "Guadagna 3 Terrore: il dado Divinum vale D12"})
			var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Il Trono", "testo": "%s è accanto al Trono: può attingere al suo potere per questo tiro." % spec["chi"]["nome"], "opzioni": opz, "attivo": spec["chi"]["nome"]})
			if i == 1:
				await _terrore(spec["chi"])
				spec["extra"] = int(spec.get("extra", 0)) + 2
			elif i == 2:
				for k in 3:
					await _terrore(spec["chi"])
				spec["div_dado"] = 12
	return await m.tira(spec)

func _terrore(g: Dictionary) -> void:
	await m.terrore(g)
	for u in unita:
		if u.get("ritornato", false):
			await m.terrore(g)
			break

func _armatura(n: Dictionary) -> int:
	if n["tipo"] != "nemico":
		return 0
	if n.get("ritornato", false):
		return 2
	if n["id"] == "lure":
		return max(0, arm_lure - tagli)
	if n["id"] == "forgia":
		return arm_forgia * marc_forgia
	if assedio:
		match n["id"]:
			"fante": return 0 if adatta else _meta() + 5
			"campione": return (0 if adatta else m.n_pg()) + ((1 if adatta else 4) if _di("fante").any(func(k): return dist(k["cella"], n["cella"]) <= 2) else 0)
			"tiratore": return 0 if adatta else m.n_pg()
			"gigante": return 0 if adatta else 2
			"arcimago": return 0 if adatta else 1
	if drago:
		match n["id"]:
			"cultista": return 0 if adatta else _meta() + 1
			"scudo7": return 0 if adatta else _meta() + 2
			"guardiano": return 1 if adatta else 5
			"sacerdotessa": return 0 if adatta else 2
			"dracolich":
				var att7: int = altari7.filter(func(a): return a["segn"] > 0 and not a["rotto"]).size()
				return (att7 + 1) / 2 if adatta else m.n_pg() + att7
			"eroe_druido": return 1 if adatta else 4
			"eroe_barbaro": return 0 if adatta else 2
		return 0
	if n["id"] == "capoblorc":
		return 0 if adatta else _meta()
	if n["id"] == "servo6":
		return 1 if adatta else 5
	if n["id"] == "seme":
		return max(0, (0 if adatta else m.n_pg() + 5) - (5 if _demone_sotto() else 0))
	if n["id"] == "femmina":
		return max(0, int(ceil(m.n_pg() / 2.0)) + 2 - min(4, terrore_f))
	var a = Dati.NEMICI[n["id"]]["arm"]
	var base: int = int(ceil(m.n_pg() / 2.0)) if str(a) == "meta" else (int(ceil(m.n_pg() / 2.0)) + 3 if str(a) == "meta3" else int(a))
	if n["id"] == "pesante" and unita.filter(func(u): return u.get("id", "") == "plasmavita").is_empty():
		base = max(0, base - 2)
	return base

func _ferisci_nemico(u: Dictionary, n: Dictionary, danni: int, divinum := false, ignora := false, distanza := false) -> void:
	if n.get("id", "") == "femmina":
		if divinum:
			danni = max(0, danni - 3)
			m.nota("La Femmina resiste al Divinum: 3 danni in meno.")
		if distanza and not ignora:
			danni += 2
			m.nota("La Femmina è debole ai colpi a distanza: l'Armatura cala di 2.")
	if n.get("id", "") == "capoblorc":
		if divinum:
			danni += 2
			m.nota("Il Capo dei Blorc è debole agli Incantesimi: 2 danni in più.")
		elif not distanza and not adatta:
			danni = max(0, danni - 2)
			m.nota("Il Capo dei Blorc resiste alla Mischia: 2 danni in meno.")
	if drago:
		danni = _debolezze7(u, n, danni, divinum)
	if corrotto:
		danni = _debolezze_corrotto(u, n, danni, divinum, distanza)
	if divinum and n.get("id", "") == "valerius":
		danni = max(0, danni - 3)
		m.nota("Valerius resiste al Divinum: 3 danni in meno.")
	if n.get("id", "") == "valerius" and u["pg"]["chiavi"].has("Oscurità"):
		danni += 3
		m.nota("Valerius è debole all'Oscurità: 3 danni in più.")
	if n.get("id", "") == "rogue":
		var dorso: bool = u.get("dorso", false)
		if dorso:
			danni += 3
			ignora = true
			m.nota("Dal dorso: Armatura ignorata e 3 danni in più.")
		if u["pg"]["chiavi"].has("Ghiaccio"):
			danni += 3
			m.nota("Il Faderay è debole al Ghiaccio: 3 danni in più.")
		if int(u.get("lure", 0)) >= 2:
			ignora = true
		if not distanza and not dorso and int(u.get("lure", 0)) < 1:
			danni = max(0, danni - 3)
			m.nota("Il Faderay resiste alle armi da mischia: 3 danni in meno.")
	if n.get("id", "") == "tskm":
		if u["pg"]["chiavi"].has("Oscurità") or u["pg"]["chiavi"].has("Tuono"):
			danni += 3
			m.nota("Il Sovrintendente è debole a Oscurità e Tuono: 3 danni in più.")
		if divinum or u["pg"]["chiavi"].has("Luce"):
			danni = max(0, danni - 3)
			m.nota("Il Sovrintendente resiste a Divinum e Luce: 3 danni in meno.")
	if n.get("id", "") == "plasmavita":
		if u["pg"]["chiavi"].has("Fuoco") or u["pg"]["chiavi"].has("Tuono"):
			danni += 3
			m.nota("Il Plasmavita è debole a Fuoco e Tuono: 3 danni in più.")
		if u["pg"]["chiavi"].has("Oscurità"):
			danni = max(0, danni - 3)
			m.nota("Il Plasmavita resiste all'Oscurità: 3 danni in meno.")
	if coperto(n["cella"], u["cella"]):
		danni = max(0, danni - 2)
		m.nota("%s è in copertura: 2 danni in meno." % _nome(n))
	if not ignora and _armatura(n) > 0 and danni > 0:
		danni = max(0, danni - _armatura(n))
		m.nota("L'Armatura di %s assorbe %d danni." % [_nome(n), _armatura(n)])
	if danni > 0 and _zone_diverse(u["cella"], n["cella"]) and not (assedio and Dati.FOGLIO211["cerchi"].has(u["cella"])):
		danni = danni / 2
		m.nota("Il bersaglio è in un'altra Zona: danni dimezzati (%d)." % danni)
	ultimo = {"da": u["cella"], "a": n["cella"], "divinum": divinum, "t": Time.get_ticks_msec()}
	registro.append({"chi": _nome(u), "colpo": n["cella"], "da": u["cella"]})
	m.nota("%s infligge %d danni a %s." % [u["pg"]["nome"], danni, _nome(n)])
	if fuga and danni >= 1 and n["tipo"] == "nemico":
		_rinforzi()
	if n["tipo"] == "nemico":
		n["pf"] = int(n["pf"]) - danni
		if corrotto:
			_colpito_corrotto(n, danni)
		elif drago:
			_colpito7(n, danni)
		elif blorc and n["id"] == "blorc":
			_colpito_blorc(n)
		elif n["pf"] <= 0 and n["id"] == "valerius" and trono and not fase2:
			m.nota("Valerius è sconfitto... ma non è finita.")
			n["pf"] = 0
			da_fase2 = n
		elif n["pf"] <= 0 and n["id"] == "archivista" and not n.get("ritornato", false):
			n["ritornato"] = true
			n["pf"] = 8 * m.n_pg()
			n["pfmax"] = n["pf"]
			m.nota("Il corpo danneggiato dell'Archivista si deforma, poi si ricompone con un urlo di rabbia: è il Figmento Ritornato (PF %d, Armatura 2). Nuovo obiettivo: sconfiggete il Figmento per la seconda volta. Ogni volta che un membro del Gruppo guadagna Terrore ne guadagna 1 in più." % n["pf"])
		elif n["pf"] <= 0:
			unita.erase(n)
			if miniera and n["id"] == "servo5":
				morti_servi += 1
			if cantina and n["id"] == "infetti":
				funghi.append(n["cella"])
				m.nota("Un segnalino fungo resta nella sua casella.")
			m.nota("%s è sconfitto." % _nome(n))
	elif n["tipo"] == "assassino":
		pf_assassino -= danni
		n["pf"] = pf_assassino
	elif danni > 0:
		unita.erase(n)
		m.nota("%s è distrutto." % _nome(n))
	m.aggiornato.emit()

func _stabilizza(x: Dictionary) -> void:
	var g: Dictionary = x["pg"]
	g["pf"] = min(g["pfmax"], m.rng.randi_range(1, g["div"]))
	g["fato"] = min(10, g["fato"] + 1)
	x["ko"] = false
	usate[g["nome"]] = []
	if a_cella(x["cella"]) != x:
		var libere := cammino(x["cella"])
		var best := x["cella"] as Vector2i
		var bd := 99
		for c in libere:
			if a_cella(c) == null and libere[c] < bd:
				bd = libere[c]
				best = c
		x["cella"] = best
	m.nota("%s viene stabilizzato e torna in piedi con %d PF." % [g["nome"], g["pf"]])
	m.aggiornato.emit()

## ---------- Nemici ----------

func _attiva_nemico(carta: String) -> void:
	nemici_attivi.append(carta)
	if generico:
		await _attiva_generico(carta)
		return
	if carta == "assassino":
		var a: Array = unita.filter(func(x): return x["tipo"] == "assassino")
		if not a.is_empty():
			await _assassino(a[0])
	else:
		if carta == "raduno":
			m.nota("Raduno: i Melmosi si attivano di nuovo.")
		var ms: Array = unita.filter(func(x): return x["tipo"] == "melmoso")
		ms.sort_custom(func(a, b): return a["lettera"] < b["lettera"])
		for x in ms:
			if in_piedi().is_empty():
				return
			await _melmoso(x)

func _piu_vicino(da: Vector2i) -> Dictionary:
	var best: Dictionary = {}
	var bd := 99
	for x in in_piedi():
		var d := dist(x["cella"], da)
		if d < bd or (d == bd and x["pg"]["pf"] > best["pg"]["pf"]):
			bd = d
			best = x
	return best

func _melmoso(x: Dictionary) -> void:
	var b := _piu_vicino(x["cella"])
	if dist(b["cella"], x["cella"]) > 1:
		var verso := cammino(b["cella"])
		var mosse := raggiungibili(x["cella"], 2, func(k): return k["tipo"] == "pg")
		var best: Vector2i = x["cella"]
		var bd: int = verso.get(x["cella"], 99)
		for c in mosse:
			var d: int = verso.get(c, 99)
			if d < bd or (d == bd and c != x["cella"] and mosse[c] < mosse.get(best, 99)):
				bd = d
				best = c
		if best != x["cella"]:
			_sposta(x, best)
	var vicini := in_piedi().filter(func(k): return dist(k["cella"], x["cella"]) == 1)
	if vicini.is_empty():
		return
	var t: Dictionary = vicini[0]
	if vicini.size() > 1:
		var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Melmoso %s attacca" % x["lettera"], "testo": "Più Personaggi sono adiacenti: decidete voi chi viene colpito.",
			"opzioni": vicini.map(func(k): return {"e": "%s (%d PF)" % [k["pg"]["nome"], k["pg"]["pf"]]})})
		t = vicini[i]
	await _colpisci(x, t, 3, 6, "Colpo Goffo del Melmoso %s" % x["lettera"])

func _assassino(x: Dictionary) -> void:
	var seconda := carta_assassino == 1
	carta_assassino = 1 - carta_assassino
	var passi := 4 if seconda else 2
	var b := _piu_vicino(x["cella"])
	var boss: bool = x.get("id", "") == "valerius" or x.get("id", "") == "valerius2"
	var mosse := raggiungibili(x["cella"], passi, func(k): return k["tipo"] == "pg" and not boss)
	var best: Vector2i = x["cella"]
	var bd := dist(b["cella"], x["cella"])
	for c in mosse:
		var d := dist(b["cella"], c)
		if d > bd:
			bd = d
			best = c
	if best != x["cella"]:
		m.nota("L'Assassino arretra.")
		_sposta(x, best)
	b = _piu_vicino(x["cella"])
	var danni := int(ceil(m.n_pg() / 2.0)) + 2
	if b["pg"]["chiavi"].has("Grande"):
		danni += 2
	await _colpisci(x, b, danni, 9 if seconda else 7, "Dardo di Potere dell'Assassino")
	if in_piedi().is_empty():
		return
	# evocazione: un Melmoso sul triangolo libero più vicino all'Assassino
	var usate_l := unita.filter(func(k): return k["tipo"] == "melmoso").map(func(k): return k["lettera"])
	var lettera := ""
	for l in "ABCDEF":
		if not usate_l.has(l):
			lettera = l
			break
	if lettera == "":
		return
	var dove = null
	var dd := 99
	for c in Dati.CELLE_GRUPPO:
		if a_cella(c) == null and dist(c, x["cella"]) < dd:
			dd = dist(c, x["cella"])
			dove = c
	if dove == null:
		for c in cammino(x["cella"]):
			if a_cella(c) == null and dist(c, x["cella"]) < dd:
				dd = dist(c, x["cella"])
				dove = c
	if dove != null:
		unita.append({"tipo": "melmoso", "cella": dove, "pf": 1, "lettera": lettera})
		m.nota("L'Assassino evoca il Melmoso %s." % lettera)
		m.aggiornato.emit()

## Un Nemico colpisce un Personaggio: danni fissi, il Personaggio può usare una Reazione difensiva.
func _colpisci(n: Dictionary, t: Dictionary, danni: int, diff: int, nome: String) -> void:
	var g: Dictionary = t["pg"]
	if coperto(t["cella"], n["cella"]):
		danni = max(0, danni - 2)
	ultimo = {"da": n["cella"], "a": t["cella"], "divinum": n["tipo"] == "assassino", "t": Time.get_ticks_msec() + registro.size()}
	registro.append({"chi": _nome(n), "colpo": t["cella"], "da": n["cella"]})
	var scure: Array = usate[g["nome"]]
	while danni > 0:
		var ops := []
		var cosa := []
		for c in g["carte"]:
			var k: Dictionary = Dati.CARTE[c]
			if k["tipo"] != "dif":
				continue
			if scure.has(c):
				if g["fato"] > 0:
					ops.append({"e": "Paga 1 Fato per ricaricare %s" % k["nome"], "carta": c, "ricarica": true})
					cosa.append(["ricarica", c])
			else:
				var d := ""
				match k["modo"]:
					"successi":
						d = "FOR, difficoltà %d: previene tanti danni quanti i successi%s" % [diff, " +1" if k["piu"] > 0 else ""]
					"soglia":
						d = "AGI, difficoltà %d: con %d successi previene %d danni" % [diff, k["soglia"], k["previene"]]
					"fisso":
						d = "previene %d danno, senza tiro" % k["previene"]
				if k["modo"] == "soglia" and k["att"] == "FOR":
					d = "FOR, difficoltà %d: con %d successo previene %d danno" % [diff, k["soglia"], k["previene"]]
				ops.append({"e": "%s (%s)" % [k["nome"], d], "carta": c})
				cosa.append(["usa", c])
		ops.append({"e": "Nessuna reazione: subisce %d danni" % danni})
		cosa.append(["niente"])
		var i: int = await m.chiedi({"tipo": "scelta", "titolo": "%s: %d danni a %s" % [nome, danni, g["nome"]],
			"testo": "%s ha %d PF. Una sola Reazione difensiva per attacco%s." % [g["nome"], g["pf"], "; il bersaglio è in copertura (2 danni in meno)" if coperto(t["cella"], n["cella"]) else ""],
			"opzioni": ops, "attivo": g["nome"], "mano": true})
		var a: Array = cosa[i]
		if a[0] == "ricarica":
			g["fato"] -= 1
			scure.erase(a[1])
			m.aggiornato.emit()
			continue
		if a[0] == "usa":
			var k: Dictionary = Dati.CARTE[a[1]]
			scure.append(a[1])
			if k["modo"] == "fisso":
				danni -= int(k["previene"])
			else:
				var r: Dictionary = await _tira({"chi": g, "att": [k["att"]], "diff": diff, "bonus": [{"q": -1, "chiavi": ["Armatura"]}] if (k.get("armatura", false) and not ign_arm) else [],
					"soglia": int(k.get("soglia", 1)), "titolo": "%s di %s contro %s (difficoltà %d)." % [k["nome"], g["nome"], nome, diff], "supporti": _supporti(t, true)})
				if k["modo"] == "successi" and r["succ"] >= 1:
					danni -= r["succ"] + int(k["piu"])
				elif k["modo"] == "soglia" and r["succ"] >= int(k["soglia"]):
					danni -= int(k["previene"])
		break
	danni = max(0, danni)
	if danni > 0 and _zone_diverse(t["cella"], n["cella"]):
		danni = danni / 2
		m.nota("Il colpo arriva da un'altra Zona: danni dimezzati.")
	g["pf"] = max(0, g["pf"] - danni)
	m.nota("%s: %s subisce %d danni (%d PF)." % [nome, g["nome"], danni, g["pf"]])
	if g["pf"] <= 0:
		t["ko"] = true
		g["fato"] = min(10, g["fato"] + 1)
		g["ferite"] += 1
		m.nota("%s è a terra: ottiene 1 Fato e una Ferita." % g["nome"])
	m.aggiornato.emit()

## ---------- Fogli guidati dai dati ----------

func _prepara_generico() -> void:
	generico = true
	var c: int = m.n_pg()
	var gr: Dictionary = Dati.griglia(int(cfg["foglio"]))
	var magazzino: bool = int(cfg["foglio"]) == 6
	var discesa: bool = int(cfg["foglio"]) == 7
	var archivio: bool = int(cfg["foglio"]) == 10
	trono = int(cfg["foglio"]) == 15
	fuga = int(cfg["foglio"]) == 13
	if fuga:
		await _prepara_fuga()
		return
	if int(cfg["foglio"]) == 103:
		await _prepara_burrowers()
		return
	if int(cfg["foglio"]) == 105 or int(cfg["foglio"]) == 116:
		await _prepara_miniera()
		return
	if int(cfg["foglio"]) == 202:
		await _prepara_agguato()
		return
	if int(cfg["foglio"]) == 206:
		await _prepara_officina()
		return
	if int(cfg["foglio"]) == 209:
		await _prepara_blorc()
		return
	if int(cfg["foglio"]) == 211:
		await _prepara_assedio()
		return
	if int(cfg["foglio"]) in [215, 217]:
		await _prepara_drago()
		return
	if int(cfg["foglio"]) == 207:
		await _prepara_corrotto()
		return
	if int(cfg["foglio"]) == 108:
		await _prepara_cantina()
		return
	if int(cfg["foglio"]) == 107:
		await _prepara_nido()
		return
	var f: Dictionary = Dati.FOGLIO15 if trono else Dati.FOGLIO10 if archivio else (Dati.FOGLIO6 if magazzino else (Dati.FOGLIO7 if discesa else Dati.FOGLIO4))
	if discesa:
		vuoti = f["vuoti"].duplicate()
		pericolose = []
		if int(cfg.get("pericolo_alto", 0)) > 0:
			pericolose.append(f["assi"][0])
		if int(cfg.get("pericolo_basso", 0)) > 0:
			pericolose.append(f["assi"][2])
	nx = gr["nx"]
	ny = gr["ny"]
	chiuse = f["chiuse"]
	celle_gruppo = f["gruppo"]
	var tri: Array = f["triangoli"]
	var capi: Array = f["rombi"] if cfg.get("capi", "rombi") == "rombi" else [tri[tri.size() - 1], tri[tri.size() - 2]]
	var ids := ["canaglia", "mago"] if (magazzino or discesa) else ["canaglia", "capo"]
	if archivio:
		ids = ["archivista"]
	if trono:
		ids = ["valerius"]
		danno_pericolo = 8
		pericolose = f["pericolose"].duplicate()
		celle_minion = f["triangoli"].duplicate()
		celle_cerchi = f["gruppo"].duplicate()
	elite_ids = ids
	for k in ids.size():
		var d: Dictionary = Dati.NEMICI[ids[k]]
		var extra: int = 5 if discesa else 0
		var pf: int = max(1, int(d["pf_c"]) * c - int(cfg.get("riduci", 0)) + extra)
		if OS.get_environment("LOE_DEBOLE") != "" and ids[k] == "valerius":
			pf = 3
		unita.append({"tipo": "nemico", "id": ids[k], "cella": capi[k], "pf": pf, "pfmax": int(d["pf_c"]) * c + extra})
		mazzi[ids[k]] = []
	var lettere := "ABCDEF"
	var n_scag: int = max(0, min(6, c + int(cfg.get("goons", 2))) - int(cfg.get("goons_meno", 0)))
	if discesa:
		n_scag = min(6, _meta() + 3)
	if archivio:
		n_scag = min(6, c + 2)
	if trono:
		n_scag = min(6, c + 1)
	var minion := "divling" if trono else "scagnozzo"
	for k in n_scag:
		unita.append({"tipo": "nemico", "id": minion, "cella": tri[k], "pf": 1, "pfmax": 1, "lettera": lettere[k]})
	linea = ids.duplicate()
	if magazzino:
		barili_bloccati = int(cfg.get("barili_bloccati", 0))
		casse_usate = []
		gettone = null
	elif not archivio and not trono and cfg.get("salva", true):
		linea.append("salva")
		gettone = f["effetto"]
	if trono:
		linea = ["divling", "valerius", "spinta"]
		if c >= 4:
			linea.append("frenesia")
	else:
		linea.append("scagnozzo")
	if magazzino:
		linea.append("barili")
	if c >= 4 and not trono:
		linea.append("sprone")
	cfg["bianchi"] = int(cfg.get("bianchi", 1)) + int(cfg.get("bianchi_piu", 0))
	cfg["neri"] = int(cfg.get("neri", 2)) + int(cfg.get("neri_piu", 0))
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella con il cerchio." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()
	if trono:
		m.nota("Inizia il Combattimento: Valerius Oldenbah e %d Divling Sovraccarichi." % n_scag)
	elif archivio:
		m.nota("Inizia il Combattimento: %s e %d Piccoli Vestigiali." % [Dati.NEMICI[ids[0]]["nome"], n_scag])
	else:
		m.nota("Inizia il Combattimento: %s, %s e %d Scagnozzi." % [Dati.NEMICI[ids[0]]["nome"], Dati.NEMICI[ids[1]]["nome"], n_scag])

func _meta() -> int:
	return int(ceil(m.n_pg() / 2.0))

## Icone di bersaglio che un Personaggio mostra sulle carte della Barra (lato chiaro o scuro).
func icone(u: Dictionary, tipo: String) -> int:
	var n := 0
	var g: Dictionary = u["pg"]
	for c in g["carte"]:
		var k: Dictionary = Dati.CARTE.get(c, {})
		if k.has(tipo):
			n += int(k[tipo][1 if usate[g["nome"]].has(c) else 0])
	return n

## Personaggi ordinati per il criterio di bersaglio: più icone, poi più vicino, poi più PF.
func _ordina(da: Vector2i, criterio: String, lista: Array) -> Array:
	var l := lista.duplicate()
	l.sort_custom(func(a, b):
		if criterio != "vicino":
			var ia := icone(a, criterio)
			var ib := icone(b, criterio)
			if ia != ib:
				return ia > ib
		var da_a := dist(a["cella"], da)
		var da_b := dist(b["cella"], da)
		if da_a != da_b:
			return da_a < da_b
		return a["pg"]["pf"] > b["pg"]["pf"])
	return l

func visibili() -> Array:
	return in_piedi().filter(func(u): return not u.get("dorso", false))

func _attiva_generico(carta: String) -> void:
	if in_piedi().is_empty():
		return
	if fuga and carta in ["servitore", "guardia", "cattura", "raduno13"]:
		await _attiva_fuga(carta)
		return
	if miniera:
		await _attiva_miniera(carta)
		return
	if agguato:
		await _attiva_agguato(carta)
		return
	if officina:
		await _attiva_officina(carta)
		return
	if blorc:
		await _attiva_blorc(carta)
		return
	if assedio:
		await _attiva_assedio(carta)
		return
	if drago:
		await _attiva_drago(carta)
		return
	if corrotto:
		await _attiva_corrotto(carta)
		return
	if carta == "dorso":
		await _rodeo()
		return
	if carta == "sprone":
		m.nota("Sprone: i Nemici Élite si attivano di nuovo.")
		for id in elite_ids:
			await _attiva_elite(id)
		return
	if carta == "salva":
		await _salva_di_frecce()
		return
	if carta == "barili":
		await _barili()
		return
	if carta == "femmina":
		await _attiva_elite("femmina")
		return
	if carta == "altri":
		_altri_scavatori()
		return
	if carta == "infetti":
		var inf: Array = unita.filter(func(x): return x["tipo"] == "nemico" and x["id"] == "infetti")
		if inf.is_empty():
			return
		inf.sort_custom(func(a, b): return a["lettera"] < b["lettera"])
		var mz: Array = Dati.NEMICI["infetti"]["mazzo"]
		var cs: String = mz[m.rng.randi() % mz.size()]
		m.nota("Gli Infetti rivelano la carta di Attivazione %s." % cs)
		for x in inf:
			if in_piedi().is_empty() or not unita.has(x):
				return
			await _esegui_carta(x, cs)
		return
	if carta == "scagnozzo" or carta == "divling" or carta == "piccoli" or carta == "sgherri":
		var ms: Array = unita.filter(func(x): return x["tipo"] == "nemico" and x["id"] == carta)
		ms.sort_custom(func(a, b): return a["lettera"] < b["lettera"])
		for x in ms:
			if in_piedi().is_empty():
				return
			await _esegui_carta(x, Dati.NEMICI[carta]["mazzo"][0])
		return
	if carta == "spinta":
		spinte += 1
		m.nota("Spinta di Forza: %d marcatori sulla carta, tutti i Personaggi vengono spinti a sud di %d." % [spinte, spinte])
		await _spingi_tutti("S", spinte)
		return
	if carta == "frenesia":
		m.nota("Frenesia: il Boss si attiva di nuovo.")
		await _attiva_elite("femmina" if burrowers else ("valerius2" if fase2 else "valerius"))
		return
	await _attiva_elite(carta)

func _attiva_elite(id: String) -> void:
	var a: Array = unita.filter(func(x): return x["tipo"] == "nemico" and x["id"] == id)
	if a.is_empty() or in_piedi().is_empty():
		return
	if mazzi[id].is_empty():
		mazzi[id] = Dati.NEMICI[id]["mazzo"].duplicate()
		if id == "valerius" and m._possiede("Draining Dagger"):
			mazzi[id].erase("A23")
	var c: String = mazzi[id].pop_at(m.rng.randi() % mazzi[id].size())
	ultima_carta[id] = c
	m.nota("%s rivela la carta di Attivazione %s." % [Dati.NEMICI[id]["nome"], c])
	m.aggiornato.emit()
	await _esegui_carta(a[0], c)

func _esegui_carta(x: Dictionary, carta: String) -> void:
	await _esegui_azioni(x, Dati.ATTIVAZIONI[carta])

func _esegui_azioni(x: Dictionary, azioni: Array) -> void:
	for az in azioni:
		if in_piedi().is_empty() or not unita.has(x):
			return
		if az.has("se_r2"):
			var vicino_pg: bool = not in_piedi().filter(func(k): return dist(k["cella"], x["cella"]) <= int(az["se_r2"])).is_empty()
			await _esegui_azioni(x, az["si"] if vicino_pg else az["no"])
		elif az.has("muovi"):
			var criterio: String = az.get("verso", az.get("via", "vicino"))
			if criterio == "uscita":
				_muovi_nemico_gen(x, _uscita_vicina(x["cella"]), int(az["muovi"]), false)
			else:
				var vis: Array = visibili()
				if vis.is_empty():
					continue
				var b: Dictionary = _ordina(x["cella"], criterio, vis)[0]
				_muovi_nemico_gen(x, b["cella"], int(az["muovi"]), az.has("via"))
		elif az.has("copertura"):
			var b: Dictionary = _ordina(x["cella"], "vicino", in_piedi())[0]
			var mosse := raggiungibili(x["cella"], 12, func(k): return k["tipo"] == "pg")
			var best = null
			var bd := 99
			if not coperto(x["cella"], b["cella"]):
				for c in mosse:
					if coperto(c, b["cella"]) and mosse[c] < bd:
						bd = mosse[c]
						best = c
			if best != null:
				m.nota("%s si mette al riparo." % _nome(x))
				_sposta(x, best)
		elif az.has("tutti"):
			m.nota("%s: ogni Personaggio perde %d PF e ottiene %d Terrore." % [az["nome"], int(az["tutti"]), int(az.get("terrore", 0))])
			for t in in_piedi():
				var g2: Dictionary = t["pg"]
				g2["pf"] = max(0, g2["pf"] - int(az["tutti"]))
				if g2["pf"] <= 0:
					t["ko"] = true
					g2["fato"] = min(10, g2["fato"] + 1)
					g2["ferite"] += 1
					m.nota("%s è a terra." % g2["nome"])
				else:
					for k in int(az.get("terrore", 0)):
						await _terrore(g2)
			m.aggiornato.emit()
		elif az.has("spingi"):
			m.nota("%s: ogni Personaggio viene spinto di %d verso %s." % [az["nome"], int(az["spingi"][1]), az["spingi"][0]])
			await _spingi_tutti(az["spingi"][0], int(az["spingi"][1]))
		elif az.has("evoca"):
			_evoca(x, m.n_pg() + int(az["evoca"][0]), az["evoca"][1])
		elif az.has("att"):
			await _attacco_nemico(x, az["att"])
		elif az.has("se_senza_bersaglio"):
			if senza_bersaglio:
				await _esegui_azioni(x, az["se_senza_bersaglio"])
		elif az.has("cura_nemico"):
			var cura: int = int(az["cura_nemico"]) * m.n_pg()
			x["pf"] = min(int(x["pfmax"]), int(x["pf"]) + cura)
			m.nota("%s si cura di %d PF (%d/%d)." % [_nome(x), cura, x["pf"], x["pfmax"]])
		elif az.has("zuffa"):
			for t in in_piedi():
				if dist(t["cella"], x["cella"]) <= 1:
					m.nota("%s spinge %s." % [_nome(x), t["pg"]["nome"]])
					_spingi(t, _via_da(x["cella"], t["cella"]), int(az["zuffa"]))
		elif az.has("rinforza"):
			_rinforza_sgherri(m.n_pg())
		elif az.has("strillo"):
			for t in in_piedi():
				if dist(t["cella"], x["cella"]) <= int(az["strillo"]):
					var r: Dictionary = await _tira({"chi": t["pg"], "att": ["FOR", "AGI"], "diff": int(Dati.NEMICI[x["id"]]["diff"]), "bonus": [{"q": 1, "chiavi": ["Vigilanza", "Vigilance"]}], "soglia": 1,
						"titolo": "%s: FOR o AGI, difficoltà %d. Con un successo guadagnate 1 Terrore; senza, siete anche spinti di 1." % [az["nome"], int(Dati.NEMICI[x["id"]]["diff"])]})
					if int(r["succ"]) < 1:
						_spingi(t, _via_da(x["cella"], t["cella"]), 1)
					await m.terrore(t["pg"])
		elif az.has("fungo"):
			_fungo(x)
		elif az.has("diffusione"):
			if m.n_pg() >= 4:
				m.nota("Diffusione: l'azione si ripete.")
				_fungo(x)
		elif az.has("spinta_forza"):
			var cand: Array = in_piedi().filter(func(k): return dist(k["cella"], x["cella"]) <= int(az["spinta_forza"]))
			if not cand.is_empty():
				var t2: Dictionary = _ordina(x["cella"], "vicino", cand)[0]
				m.nota("%s scaglia via %s." % [_nome(x), t2["pg"]["nome"]])
				await m.terrore(t2["pg"])
				await m.terrore(t2["pg"])
				var passi := 3 + (2 if t2["pg"]["chiavi"].has("Piccolo") else 0)
				_spingi(t2, _via_da(x["cella"], t2["cella"]), passi)
		elif az.has("valuta"):
			if funghi.is_empty():
				m.nota("Nessun segnalino: si risolve la carta successiva.")
				await _attiva_elite(x["id"])
			else:
				var vicino_f: Vector2i = funghi[0]
				var bd := 999
				for fc in funghi:
					for t3 in in_piedi():
						if dist(fc, t3["cella"]) < bd:
							bd = dist(fc, t3["cella"])
							vicino_f = fc
				funghi.erase(vicino_f)
				m.nota("Esplosione di spore: ogni Personaggio entro 2 caselle dal segnalino perde 5 PF e ottiene 1 Terrore.")
				for t4 in in_piedi():
					if dist(t4["cella"], vicino_f) <= 2:
						var g4: Dictionary = t4["pg"]
						g4["pf"] = max(0, g4["pf"] - 5)
						if g4["pf"] <= 0:
							t4["ko"] = true
							g4["fato"] = min(10, g4["fato"] + 1)
							g4["ferite"] += 1
							m.nota("%s è a terra." % g4["nome"])
						else:
							await m.terrore(g4)
				m.aggiornato.emit()
		elif az.has("altra_carta"):
			m.nota("Ferocia: si risolve la carta di Attivazione successiva.")
			await _attiva_elite(x["id"])

func _rodeo() -> void:
	var sul: Array = pgs().filter(func(k): return k.get("dorso", false) and not k.get("ko", false))
	if sul.is_empty():
		return
	var fad: Dictionary = unita.filter(func(k): return k.get("id", "") == "rogue")[0]
	m.nota("Rodeo del Faderay: chi è sul dorso deve tenersi forte.")
	for t in sul:
		var g: Dictionary = t["pg"]
		var extra := (2 if g["chiavi"].has("Intrattenitore") else 0) - (1 if g["chiavi"].has("Grande") else 0) - sul.size()
		var r: Dictionary = await _tira({"chi": g, "att": ["AGI"], "diff": 8, "bonus": [], "extra": extra, "soglia": 1,
			"titolo": "Rodeo: AGI, difficoltà 8 (−1 dado se Grande, −1 per ogni Personaggio sul dorso, +2 con Intrattenitore). Un successo: 1 Terrore; altrimenti 2 danni e cadete."})
		if int(r["succ"]) >= 1:
			await m.terrore(g)
		else:
			g["pf"] = max(0, g["pf"] - 2)
			m.nota("%s cade dal dorso e perde 2 PF (%d PF)." % [g["nome"], g["pf"]])
			t["dorso"] = false
			t["fuori"] = false
			t["cella"] = _cella_vuota_vicino(fad["cella"], 2, false)
			if g["pf"] <= 0:
				t["ko"] = true
				g["fato"] = min(10, g["fato"] + 1)
				g["ferite"] += 1
	if pgs().filter(func(k): return k.get("dorso", false)).is_empty():
		linea.erase("dorso")
	m.aggiornato.emit()

## Casella vuota a distanza R (Chebyshev) dal punto indicato; con `rombo` false evita i rombi.
func _cella_vuota_vicino(da: Vector2i, r: int, rombo: bool) -> Vector2i:
	var best: Variant = null
	var campo := cammino(da)
	for c in campo:
		if cheb(c, da) <= r and a_cella(c) == null and (rombo == Dati.FOGLIO107["rombi"].has(c)):
			if best == null or cheb(c, da) > cheb(best, da):
				best = c
	if best == null:
		for c in campo:
			if a_cella(c) == null:
				return c
		return da
	return best

func _salta_sul_dorso(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var fad: Dictionary = unita.filter(func(k): return k.get("id", "") == "rogue")[0]
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR", "AGI"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Addestrare Animali", "Tempra", "Furtività"]}], "soglia": 1,
		"titolo": "Saltare sul suo dorso: FOR o AGI, difficoltà 8. Servono 2 successi.", "supporti": _supporti(u, false)})
	if int(r["succ"]) >= 2:
		u["dorso"] = true
		u["fuori"] = true
		u["cella"] = fad["cella"]
		if not linea.has("dorso"):
			linea.append("dorso")
		m.nota("%s balza sul dorso del Faderay: da qui ignora l'Armatura e infligge 3 danni in più, ma non può che attaccarlo, usare il Fischietto o saltare giù." % g["nome"])
	else:
		g["pf"] = max(0, g["pf"] - 2)
		m.nota("%s sbaglia il salto, cade e perde 2 PF (%d PF)." % [g["nome"], g["pf"]])
		u["cella"] = _cella_vuota_vicino(fad["cella"], 1, false)
		if g["pf"] <= 0:
			u["ko"] = true
			g["fato"] = min(10, g["fato"] + 1)
			g["ferite"] += 1
	m.aggiornato.emit()

func _salta_giu(u: Dictionary) -> void:
	var fad: Dictionary = unita.filter(func(k): return k.get("id", "") == "rogue")[0]
	var libere: Array = Dati.FOGLIO107["rombi"].filter(func(c): return a_cella(c) == null and cheb(c, fad["cella"]) <= 2)
	if libere.is_empty():
		m.nota("Non c'è nessun rombo libero entro 2 caselle: non si può saltare giù.")
		return
	var j: int = await m.chiedi({"tipo": "casella", "titolo": "Saltare giù", "testo": "Toccate un rombo libero entro 2 caselle dal Faderay.",
		"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}) + [{"e": "Annulla"}], "attivo": u["pg"]["nome"]})
	if j >= libere.size():
		return
	u["dorso"] = false
	u["fuori"] = false
	u["cella"] = libere[j]
	if pgs().filter(func(k): return k.get("dorso", false)).is_empty():
		linea.erase("dorso")
	m.aggiornato.emit()

func _fischietto(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var fad: Dictionary = unita.filter(func(k): return k.get("id", "") == "rogue")[0]
	var r: Dictionary = await _tira({"chi": g, "att": ["INT", "CAR"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Addestrare Animali", "Arte", "Inganno", "Selvaggio"]}], "soglia": 1,
		"titolo": "Usare il Fischietto: INT o CAR, difficoltà 10. Con almeno C successi spostate il Faderay di tanti passi quanti i successi; con la metà, di 2.", "supporti": _supporti(u, false)})
	var passi := 0
	if int(r["succ"]) >= m.n_pg():
		passi = int(r["succ"])
	elif int(r["succ"]) >= _meta():
		passi = 2
	if passi <= 0:
		m.nota("Il Faderay ignora il fischio.")
		return
	var mosse := raggiungibili(fad["cella"], passi, func(k): return false)
	var celle: Array = mosse.keys()
	if celle.is_empty():
		return
	var j: int = await m.chiedi({"tipo": "casella", "titolo": "Il Faderay si sposta", "testo": "Spostate il Faderay di al massimo %d caselle." % passi,
		"opzioni": celle.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}) + [{"e": "Resta dov'è"}], "attivo": g["nome"]})
	if j < celle.size():
		_sposta(fad, celle[j])

func _interagisci_372(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	m.nota("In cima alla formazione rocciosa trovate i resti del banchetto di un Faderay. Tra ossa e stracci qualcosa luccica.")
	if not m._possiede("Scudo di Brillanza"):
		m.s["scudo_brillanza"] = true
		g["zaino"].append("Scudo di Brillanza")
		m.nota("%s prende lo Scudo di Brillanza." % g["nome"])
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Il sentiero ripido", "testo": "Vedete anche un sentiero ripido per scendere a terra.",
		"opzioni": [{"e": "Scendere per il sentiero (2 Terrore, 1 con Intrattenitore): vi mettete in un cerchio libero entro 2 caselle dal Faderay"}, {"e": "Restare"}], "attivo": g["nome"]})
	if i == 0:
		for k in (1 if g["chiavi"].has("Intrattenitore") else 2):
			await m.terrore(g)
		var fad: Dictionary = unita.filter(func(k): return k.get("id", "") == "rogue")[0]
		var cerchi: Array = Dati.FOGLIO107["cerchi"].filter(func(c): return a_cella(c) == null and cheb(c, fad["cella"]) <= 2)
		if cerchi.is_empty():
			cerchi = Dati.FOGLIO107["cerchi"].filter(func(c): return a_cella(c) == null)
		if not cerchi.is_empty():
			_sposta(u, cerchi[0])
	m.aggiornato.emit()

func _via_da(da: Vector2i, a: Vector2i) -> Vector2i:
	var d: Vector2i = a - da
	if abs(d.x) >= abs(d.y):
		return Vector2i(1 if d.x >= 0 else -1, 0)
	return Vector2i(0, 1 if d.y >= 0 else -1)

func _lettera_libera(id: String) -> String:
	for L in "ABCDEFGHIJKL":
		if unita.filter(func(u): return u.get("id", "") == id and u.get("lettera", "") == L).is_empty():
			return L
	return ""

func _rinforza_sgherri(quanti: int) -> void:
	var fatti := 0
	for c in celle_cerchi:
		if fatti >= quanti:
			break
		if a_cella(c) != null:
			continue
		var L := _lettera_libera("sgherri")
		if L == "":
			break
		unita.append({"tipo": "nemico", "id": "sgherri", "cella": c, "pf": 1, "pfmax": 1, "lettera": L})
		fatti += 1
	m.nota("%d Sgherri Armati arrivano di rinforzo." % fatti)
	m.aggiornato.emit()

## Scarta il segnalino più vicino a chi lo gioca e al suo posto compare un Infetto.
func _fungo(x: Dictionary) -> void:
	if funghi.is_empty():
		return
	var best: Vector2i = funghi[0]
	for fc in funghi:
		if dist(fc, x["cella"]) < dist(best, x["cella"]):
			best = fc
	funghi.erase(best)
	var L := _lettera_libera("infetti")
	if L == "" or a_cella(best) != null:
		return
	unita.append({"tipo": "nemico", "id": "infetti", "cella": best, "pf": 1, "pfmax": 1, "lettera": L})
	m.nota("Un nuovo Infetto emerge dal fungo.")
	m.aggiornato.emit()

func _muovi_nemico_gen(x: Dictionary, verso: Vector2i, passi: int, via: bool) -> void:
	if not via and dist(x["cella"], verso) <= 1:
		return
	var campo := cammino(verso)
	var attraversa: bool = x.get("id", "") == "capoblorc" or x.get("id", "") == "valerius" or x.get("id", "") == "valerius2" or x.get("id", "") == "rogue"
	var mosse := raggiungibili(x["cella"], passi, func(k): return k["tipo"] == "pg" and not attraversa)
	if x.get("id", "") == "femmina":
		for c0 in Dati.FOGLIO103["fonti"]:
			mosse.erase(c0)
	var best: Vector2i = x["cella"]
	var bd: int = campo.get(x["cella"], 99)
	var bp := 0
	for c in mosse:
		var d: int = campo.get(c, 99)
		var meglio: bool = d > bd if via else (d < bd or (d == bd and mosse[c] < bp))
		if meglio:
			bd = d
			bp = mosse[c]
			best = c
	if best != x["cella"]:
		_sposta(x, best)

func _danni(a: Dictionary) -> int:
	if a.get("fisso", false):
		return int(a["danni"])
	if a.get("perC", false):
		return int(a["danni"]) + m.n_pg()
	return int(a["danni"]) + _meta()

func _attacco_nemico(x: Dictionary, a: Dictionary) -> void:
	var cand: Array = visibili() if nido else in_piedi()
	if a.has("raggio"):
		cand = cand.filter(func(k): return cheb(k["cella"], x["cella"]) <= int(a["raggio"]))
	elif a.get("mischia", false):
		cand = cand.filter(func(k): return dist(k["cella"], x["cella"]) == 1)
	senza_bersaglio = cand.is_empty()
	if cand.is_empty():
		return
	var ordinati := _ordina(x["cella"], a["bers"], cand)
	var quanti: int = _meta() if str(a.get("quanti", "1")) == "meta" else (m.n_pg() if str(a.get("quanti", "1")) == "C" else 1)
	if a.get("tutti", false):
		quanti = 99
	var diff: int = int(Dati.NEMICI[x["id"]]["diff"]) + int(a.get("diff_piu", 0))
	ign_arm = a.get("ignora", 0) > 0
	for t in ordinati.slice(0, quanti):
		if not unita.has(x):
			return
		var danni := _danni(a)
		if x["id"] == "pesante" and a.get("mischia", false) and unita.filter(func(u): return u.get("id", "") == "plasmavita").is_empty():
			danni += 2
		if a.has("contro") and t["pg"]["chiavi"].has(a["contro"][0]):
			danni = max(0, danni + int(a["contro"][1]))
		if a.has("grande") and t["pg"]["chiavi"].has("Grande"):
			danni += int(a["grande"])
		if a.has("piccolo") and t["pg"]["chiavi"].has("Piccolo"):
			danni += int(a["piccolo"])
		var dov: Vector2i = t["cella"]
		await _colpisci(x, t, danni, diff, "%s di %s" % [a["nome"], _nome(x)])
		if a.has("terrore") and not t.get("ko", false):
			await m.terrore(t["pg"])
		var area := []
		if a.has("croce"):
			for v in DIR:
				area.append(dov + v)
		if a.has("fronte"):
			# le caselle ai lati del bersaglio e le tre dietro di lui, viste dall'attaccante
			var avanti: Vector2i = dov - x["cella"]
			var lato := Vector2i(avanti.y, avanti.x)
			area = [dov + lato, dov - lato, dov + avanti, dov + avanti + lato, dov + avanti - lato]
		for c in area:
			var altro: Variant = a_cella(c)
			if altro is Dictionary and altro.get("tipo", "") == "pg" and altro != t:
				await _colpisci(x, altro, int(a.get("croce", a.get("fronte", 2))), diff, "%s di %s" % [a["nome"], _nome(x)])
				if a.has("terrore") and not altro.get("ko", false):
					await m.terrore(altro["pg"])
		if a.has("spinta") and not t.get("ko", false):
			m.nota("%s viene spinto indietro." % t["pg"]["nome"])
			_spingi(t, dov - x["cella"], int(a["spinta"]))

## ---------- Sala del Trono (Foglio 15) ----------

func _spingi_tutti(dir: String, n: int) -> void:
	await _spingi_tutti_a(dir, n)

## Reazione di Supporto «Tenere la Posizione» (Foglio 15): FOR o AGI D8, +1 dado con Tempra; ogni successo riduce la spinta.
func _tieni_posizione(t: Dictionary, n: int) -> int:
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": "%s viene spinto" % t["pg"]["nome"], "testo": "Spinta di %d caselle. Reazione di Supporto: Tenere la Posizione." % n,
		"opzioni": [{"e": "Tenere la Posizione (FOR o AGI, difficoltà 8, +1 dado con Tempra)"}, {"e": "Nessuna reazione"}], "attivo": t["pg"]["nome"]})
	if i == 1:
		return n
	var r: Dictionary = await _tira({"chi": t["pg"], "att": ["FOR", "AGI"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Tempra"]}], "soglia": 1,
		"titolo": "Tenere la Posizione: FOR o AGI, difficoltà 8. Ogni successo riduce la spinta di 1.", "supporti": _supporti(t, true)})
	return max(0, n - int(r["succ"]))

func _spingi_tutti_a(dir: String, n: int) -> void:
	var v := {"N": Vector2i(0, -1), "S": Vector2i(0, 1), "E": Vector2i(1, 0), "O": Vector2i(-1, 0)}[dir] as Vector2i
	var lista: Array = in_piedi()
	# chi sta più avanti nella direzione della spinta si muove per primo
	lista.sort_custom(func(a, b): return (a["cella"].x * v.x + a["cella"].y * v.y) > (b["cella"].x * v.x + b["cella"].y * v.y))
	for t in lista:
		var passi: int = await _tieni_posizione(t, n) if trono else n
		_spingi(t, v, passi)

func _libera_lettera() -> String:
	for L in "ABCDEF":
		if unita.filter(func(u): return u.get("id", "") == "divling" and u.get("lettera", "") == L).is_empty():
			return L
	return ""

func _evoca(x: Dictionary, quanti: int, dove: String) -> void:
	var cand: Array = (celle_minion if dove == "triangoli" else celle_cerchi).filter(func(c): return a_cella(c) == null)
	if dove == "triangoli":
		cand.sort_custom(func(a, b): return dist(a, x["cella"]) < dist(b, x["cella"]))
	var fatti := 0
	for c in cand:
		if fatti >= quanti:
			break
		var L := _libera_lettera()
		if L == "":
			break
		unita.append({"tipo": "nemico", "id": "divling", "cella": c, "pf": 1, "pfmax": 1, "lettera": L})
		fatti += 1
	m.nota("%d Divling Sovraccarichi compaiono sul Foglio." % fatti)
	m.aggiornato.emit()

func _inizia_fase2(v: Dictionary) -> void:
	da_fase2 = null
	fase2 = true
	var cella: Vector2i = v["cella"]
	unita.erase(v)
	unita.append({"tipo": "nemico", "id": "valerius2", "cella": cella, "pf": 99, "pfmax": 99})
	mazzi["valerius2"] = []
	linea = linea.map(func(e): return "valerius2" if e == "valerius" else e)
	elite_ids = ["valerius2"]
	marcatori = m.n_pg()
	for t in cfg.get("testo2", []):
		await m.chiedi({"tipo": "leggi", "titolo": "Valerius è a terra", "testo": t, "opzioni": [{"e": "Continua"}]})
	_evoca(unita[-1], m.n_pg() + 1, "cerchi")
	m.nota("Nuovo obiettivo: resistere finché i poteri di Valerius si calmano (%d marcatori)." % marcatori)
	m.aggiornato.emit()

## Immobilizzare Valerius Sconfitto (azione R02).
func _blocca_valerius(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var n_div: int = unita.filter(func(x): return x.get("id", "") == "divling").size()
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR", "AGI"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Atletica", "Divinum"]}], "extra": -n_div, "soglia": 2,
		"titolo": "Immobilizzare Valerius: FOR o AGI, difficoltà 8, +1 dado con Atletica o Divinum, -1 dado per ogni Divling sul Foglio. Con 2 successi togliete 1 marcatore; altrimenti 1 Terrore.",
		"supporti": _supporti(u, false)})
	if r["succ"] >= 2:
		marcatori = max(0, marcatori - 1)
		m.nota("Valerius è bloccato: marcatori rimasti %d." % marcatori)
	elif r["succ"] == 0:
		await _terrore(g)

## Sedersi sul Trono (voce 965).
func _siedi_trono(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	await m.chiedi({"tipo": "leggi", "titolo": "Il Trono", "testo": cfg.get("testo965", "Vi sedete sul Trono."), "opzioni": [{"e": "Continua"}]})
	var r: Dictionary = await _tira({"chi": g, "att": ["INT"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Splendore", "Forestiero", "Tempra"]}], "soglia": 2,
		"titolo": "Il Trono: INT, difficoltà 10, +1 dado con Splendore, Forestiero o Tempra. Con 2 successi vi spostate di 1 casella; altrimenti l'energia vi incenerisce."})
	if r["succ"] >= 2:
		var celle := raggiungibili(u["cella"], 1, func(x): return true).keys()
		if not celle.is_empty():
			var j: int = await m.chiedi({"tipo": "casella", "titolo": "Spostatevi di 1", "testo": "Toccate la casella di arrivo.",
				"opzioni": celle.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}), "attivo": g["nome"]})
			_sposta(u, celle[j])
	else:
		g["pf"] = 0
		u["ko"] = true
		g["fato"] = min(10, g["fato"] + 1)
		g["ferite"] += 1
		m.nota("L'energia del Trono incenerisce %s: perde tutti i PF." % g["nome"])
	m.aggiornato.emit()

## Salva di Frecce: colpisce chi è entro 2 caselle dal segnalino Effetto, che poi va accanto a chi mostra più lune.
func _salva_di_frecce() -> void:
	if gettone != null:
		var da: Vector2i = gettone
		var colpiti := in_piedi().filter(func(k): return dist(k["cella"], da) <= 2)
		m.nota("Salva di Frecce sul segnalino Effetto: %d Personaggi a tiro." % colpiti.size())
		for t in colpiti:
			await _colpisci({"tipo": "ambiente", "cella": da}, t, _meta() + 3, 8, "Salva di Frecce")
		gettone = null
	if in_piedi().is_empty():
		return
	var b: Dictionary = _ordina(Vector2i(nx / 2, ny / 2), "luna", in_piedi())[0]
	var campo := cammino(b["cella"])
	var bd := 99
	for c in campo:
		if c != b["cella"] and a_cella(c) == null and campo[c] < bd:
			bd = campo[c]
			gettone = c
	m.nota("Il segnalino Effetto Nemico va accanto a %s: lì cadrà la prossima salva." % b["pg"]["nome"])
	m.aggiornato.emit()


## Barili: il Barile con il numero più basso senza segnalino esplode su chi è entro 4 caselle; finiti i Barili la carta non si attiva più.
func _barili() -> void:
	var tutti: Array = Dati.FOGLIO6["barili"]
	if barili_bloccati >= tutti.size():
		return
	var da: Vector2i = tutti[barili_bloccati]
	barili_bloccati += 1
	m.nota("Barile %d: esplode!" % barili_bloccati)
	m.aggiornato.emit()
	for t in in_piedi().filter(func(k): return dist(k["cella"], da) <= 4):
		await _colpisci({"tipo": "ambiente", "cella": da}, t, _meta() + 3, 8, "Barile %d" % barili_bloccati)

## Azione ambientale del Foglio 6: rovesciare una cassa su un Nemico a 1 casella da essa.
func _rovescia_casse(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var libere: Array = Dati.FOGLIO6["casse"].filter(func(c): return not casse_usate.has(c) and dist(c, u["cella"]) <= 1)
	var cand: Array = []
	for c in libere:
		for n in nemici():
			if n["tipo"] == "nemico" and dist(n["cella"], c) <= 1:
				cand.append([c, n])
	if cand.is_empty():
		return
	var i := 0
	if cand.size() > 1:
		i = await m.chiedi({"tipo": "scelta", "titolo": "Rovesciare le Casse", "testo": "Su chi cade la cassa?",
			"opzioni": cand.map(func(x): return {"e": "%s (cassa in colonna %d, riga %d)" % [_nome(x[1]), x[0].x + 1, x[0].y + 1]})})
	var cassa: Vector2i = cand[i][0]
	var n: Dictionary = cand[i][1]
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Atletica", "Grande"]}], "soglia": 1,
		"titolo": "Rovesciare le Casse: FOR, difficoltà 10. Danni pari ai successi più 3.", "supporti": _supporti(u, false)})
	if r["succ"] >= 1:
		casse_usate.append(cassa)
		_ferisci_nemico(u, n, r["succ"] + 3, false, true)


## Foglio 7, azione «Spingere giù dalla piattaforma».
func _spingi_nemico(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var vic: Array = nemici().filter(func(n): return n["tipo"] == "nemico" and dist(n["cella"], u["cella"]) == 1)
	if vic.is_empty():
		return
	var n: Dictionary = await _scegli_nemico(u, vic, "Spingere giù")
	var elite: bool = Dati.NEMICI[n["id"]].get("elite", false)
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Atletica", "Grande"]}], "extra": -2 if elite else 0, "soglia": 1,
		"titolo": "Spingere giù: FOR, difficoltà 9.%s Spinge di tanti passi quanti i successi; senza successi ottenete 1 Terrore." % (" Contro un Nemico Élite si tirano 2 dadi in meno." if elite else ""), "supporti": _supporti(u, false)})
	if r["succ"] >= 1:
		_spingi(n, n["cella"] - u["cella"], int(r["succ"]))
	elif r["succ"] == 0:
		await _terrore(g)

## Foglio 7, azione di Supporto «Tagliare la catena».
func _taglia_catena(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var r: Dictionary = await _tira({"chi": g, "att": ["AGI"], "diff": 11, "bonus": [{"q": 2, "chiavi": ["Tiro"]}], "soglia": 1,
		"titolo": "Tagliare la catena: AGI, difficoltà 11, +2 dadi con Tiro. 3 successi: la piattaforma precipita; 1: oscilla.", "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		m.nota("%s manca la catena." % g["nome"])
		return
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Quale piattaforma?", "testo": "Scegliete la piattaforma da colpire (le assi di mezzo sono sempre coinvolte).",
		"opzioni": [{"e": "La piattaforma di sinistra (colonne 1-3)"}, {"e": "La piattaforma di destra (colonne 5-7)"}], "attivo": g["nome"]})
	var cols: Array = [0, 1, 2] if i == 0 else [4, 5, 6]
	var assi: Array = Dati.FOGLIO7["assi"]
	var coinvolti: Array = unita.filter(func(x): return x["cella"].x in cols or assi.has(x["cella"]))
	if r["succ"] >= 3:
		m.nota("La catena si spezza: la piattaforma precipita nell'abisso con tutto quello che porta.")
		for x in coinvolti:
			_cade(x)
		for y in 5:
			for c in cols:
				var cc := Vector2i(c, y)
				if not vuoti.has(cc):
					vuoti.append(cc)
		for a in assi:
			if not vuoti.has(a):
				vuoti.append(a)
		tagliate = 2
	else:
		m.nota("La catena si danneggia e la piattaforma sbanda: chi è sull'asse o su di essa viene spinto di 2 caselle a nord.")
		coinvolti.sort_custom(func(a, b): return a["cella"].y < b["cella"].y)
		for x in coinvolti:
			if unita.has(x):
				_spingi(x, Vector2i(0, -1), 2)
		tagliate += 1
	m.aggiornato.emit()


## ---------- Fuga dal Palazzo (Fogli 13 e 16) ----------

func _vicino_uscita(c: Vector2i) -> bool:
	for e in uscite:
		if dist(c, e) <= 1:
			return true
	return false

func _uscita_vicina(da: Vector2i) -> Vector2i:
	var best: Vector2i = uscite[0]
	for e in uscite:
		if dist(da, e) < dist(da, best):
			best = e
	return best

func _etichetta_nuova() -> String:
	var e := "%d" % prossima_etichetta
	prossima_etichetta += 1
	return e

func _prepara_fuga() -> void:
	var f: Dictionary = Dati.FOGLIO13
	var c: int = m.n_pg()
	var gr: Dictionary = Dati.griglia(13)
	nx = gr["nx"]
	ny = gr["ny"]
	chiuse = f["chiuse"].duplicate()
	celle_gruppo = f["gruppo"]
	vasi = f["vasi"].duplicate()
	uscite = f["uscite"].duplicate()
	elite_ids = []
	var tri: Array = f["triangoli"]
	var n_guardie: int = min(tri.size(), 2 * c + 1)
	for k in n_guardie:
		unita.append({"tipo": "nemico", "id": "guardia", "cella": tri[tri.size() - 1 - k], "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
	var rombi: Array = f["rombi"]
	for k in min(rombi.size(), c + 1):
		unita.append({"tipo": "nemico", "id": "servitore", "cella": rombi[k], "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
	linea = ["servitore", "guardia", "cattura"]
	if c >= 4:
		linea.append("raduno13")
	cfg["bianchi"] = int(cfg.get("bianchi", 1))
	cfg["neri"] = int(cfg.get("neri", 4))
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella di partenza, sul lato sinistro." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i] if OS.get_environment("LOE_DEBOLE") == "" else Vector2i(14, 3 + unita.filter(func(q): return q["tipo"] == "pg").size() % 3)})
		m.aggiornato.emit()
	m.nota("Inizia la fuga dal Palazzo dell'Accordo: %d Guardie e %d Servitori. Obiettivo: tutti i Personaggi accanto alle porte d'uscita, con le porte sbloccate." % [n_guardie, min(rombi.size(), c + 1)])

func _attiva_fuga(carta: String) -> void:
	if carta == "raduno13":
		m.nota("Raduno: i Servitori e le Guardie si attivano di nuovo, nell'ordine della linea.")
		await _attiva_fuga("servitore")
		await _attiva_fuga("guardia")
		return
	if carta == "cattura":
		await _cattura()
		return
	var gruppo: Array = unita.filter(func(x): return x["tipo"] == "nemico" and x["id"] == carta)
	gruppo.sort_custom(func(a, b): return int(a["lettera"]) < int(b["lettera"]))
	if gruppo.is_empty():
		return
	var cd: String
	if carta == "servitore":
		if mazzo_servitori.is_empty():
			mazzo_servitori = Dati.NEMICI["servitore"]["mazzo"].duplicate()
		cd = mazzo_servitori.pop_at(m.rng.randi() % mazzo_servitori.size())
		m.nota("I Servitori rivelano la carta di Attivazione %s." % cd)
	else:
		cd = Dati.NEMICI[carta]["mazzo"][0]
	for x in gruppo:
		if in_piedi().is_empty():
			return
		if unita.has(x):
			await _esegui_carta(x, cd)

## Tentativi di Cattura: chi ha Nemici accanto tira o viene eliminato; poi compare un Servitore.
func _cattura() -> void:
	m.nota("Tentativi di Cattura!")
	for t in in_piedi():
		var accanto: int = unita.filter(func(x): return x["tipo"] == "nemico" and dist(x["cella"], t["cella"]) <= 1).size()
		if accanto < 1:
			continue
		var r: Dictionary = await _tira({"chi": t["pg"], "att": ["FOR", "AGI"], "diff": 9, "bonus": [], "extra": -accanto, "soglia": 1,
			"titolo": "Tentativo di Cattura su %s: FOR o AGI, difficoltà 9, -1 dado per ogni Nemico accanto (%d). Senza successi siete eliminati." % [t["pg"]["nome"], accanto], "supporti": _supporti(t, true)})
		if r["succ"] < 1:
			m.nota("%s è stato catturato: eliminato dalla fuga." % t["pg"]["nome"])
			t["ko"] = true
			t["fuori"] = true
			t["cella"] = Vector2i(-9, -9)
			t["pg"]["fato"] = min(10, t["pg"]["fato"] + 1)
			m.aggiornato.emit()
		if in_piedi().is_empty():
			return
	var rombi: Array = Dati.FOGLIO13["rombi"].duplicate()
	rombi.reverse()
	for c in rombi:
		if a_cella(c) == null:
			unita.append({"tipo": "nemico", "id": "servitore", "cella": c, "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
			m.nota("Un nuovo Servitore accorre in colonna %d, riga %d." % [c.x + 1, c.y + 1])
			break
	m.aggiornato.emit()

## Approccio violento (963): quando si ferisce un Nemico arrivano rinforzi.
func _rinforzi() -> void:
	var c: int = m.n_pg()
	var guardie: int = unita.filter(func(x): return x.get("id", "") == "guardia").size()
	var tetto: int = 2 * c + 3
	var quante: int = 1 if c <= 2 else 2
	var cand: Array = Dati.FOGLIO13["triangoli"].filter(func(x): return a_cella(x) == null)
	cand.sort_custom(func(a, b): return dist(a, _uscita_vicina(a)) < dist(b, _uscita_vicina(b)))
	var fatte := 0
	for cc in cand:
		if fatte >= quante or guardie + fatte >= tetto:
			break
		unita.append({"tipo": "nemico", "id": "guardia", "cella": cc, "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
		fatte += 1
	if fatte > 0:
		m.nota("Un Servitore ferito scappa urlando: arrivano %d Guardie di rinforzo." % fatte)
		m.aggiornato.emit()

## Porta sigillata (958): sabotare il blocco o i glifi.
func _porta(u: Dictionary) -> bool:
	da_porta = null
	if m.s["segni"].has("H"):
		m.nota("Le porte non sono più sorvegliate.")
		return false
	var g: Dictionary = u["pg"]
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Il portone è sigillato", "testo": "Raggiungete l'ingresso principale, ma i battenti sono chiusi e sbarrati.",
		"opzioni": [{"e": "Sabotare la serratura (AGI, difficoltà 11, +1 dado con Arcana, Ingegneria o Furtività di mano)"}, {"e": "Sabotare i glifi di protezione (INT, difficoltà 8, +1 dado con Arcana o Magia di Supporto)"}], "attivo": g["nome"]})
	var r: Dictionary
	if i == 0:
		r = await _tira({"chi": g, "att": ["AGI"], "diff": 11, "bonus": [{"q": 1, "chiavi": ["Arcano", "Ingegneria", "Destrezza di Mano"]}], "soglia": 2,
			"titolo": "Sabotare la serratura: AGI, difficoltà 11. Servono 2 successi.", "supporti": _supporti(u, false)})
	else:
		r = await _tira({"chi": g, "att": ["INT"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Arcano", "Magia di Supporto"]}], "soglia": 2,
			"titolo": "Sabotare i glifi: INT, difficoltà 8. Servono 2 successi.", "supporti": _supporti(u, false)})
	m.s["segni"].append("H")
	m.nota("Segnate H nel Tracciato della Storia.")
	if r["succ"] >= 2:
		m.nota("Il portone cede: la via è libera.")
		m.aggiornato.emit()
		return false
	m.nota("I glifi di guardia esplodono! Tutti i Personaggi entro 2 caselle vengono spinti di 4 caselle verso ovest e l'attivazione termina.")
	var colpiti: Array = in_piedi().filter(func(k): return dist(k["cella"], u["cella"]) <= 2)
	colpiti.sort_custom(func(a, b): return a["cella"].x < b["cella"].x)
	for k in colpiti:
		_spingi(k, Vector2i(-1, 0), 4)
	m.aggiornato.emit()
	return true

## Azione ambientale: rovesciare un Vaso accanto al Personaggio.
func _rovescia_vaso(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var vicini: Array = vasi.filter(func(c): return dist(c, u["cella"]) <= 1)
	if vicini.is_empty():
		return
	var vaso: Vector2i = vicini[0]
	if vicini.size() > 1:
		var j: int = await m.chiedi({"tipo": "casella", "titolo": "Rovesciare il Vaso", "testo": "Quale vaso?",
			"opzioni": vicini.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}), "attivo": g["nome"]})
		vaso = vicini[j]
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Atletica", "Grande"]}], "soglia": 1,
		"titolo": "Rovesciare il Vaso: FOR, difficoltà 8. 3 successi sconfiggono tutti i Nemici accanto al vaso, 1 successo ne sconfigge uno.", "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		m.nota("%s non riesce a smuovere il vaso." % g["nome"])
		return
	var vittime: Array = unita.filter(func(x): return x["tipo"] == "nemico" and dist(x["cella"], vaso) <= 1)
	if r["succ"] < 3 and vittime.size() > 1:
		var v: Dictionary = await _scegli_nemico(u, vittime, "Chi viene travolto?")
		vittime = [v]
	for x in vittime:
		unita.erase(x)
	m.nota("Il vaso rovina a terra: %d Nemici sconfitti, la casella è bloccata." % vittime.size())
	vasi.erase(vaso)
	chiuse.append(vaso)
	m.aggiornato.emit()


## ---------- AoH Foglio 3: Scontro nella Caverna ----------

func _prepara_nido() -> void:
	generico = true
	nido = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO107
	nx = 7
	ny = 7
	bordi = f["bordi"].duplicate()
	danger = f["pericoli"]
	celle_gruppo = f["triangoli"].duplicate()
	elite_ids = ["rogue"]
	var d: Dictionary = Dati.NEMICI["rogue"]
	var pf: int = int(d["pf_c"]) * c + int(d["pf_extra"])
	if OS.get_environment("LOE_DEBOLE") != "":
		pf = 2
	unita.append({"tipo": "nemico", "id": "rogue", "cella": f["casa"], "pf": pf, "pfmax": pf})
	mazzi["rogue"] = []
	linea = ["rogue"]
	if c >= 4:
		linea.append("sprone")
	cfg["bianchi"] = 2
	cfg["neri"] = 2
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella con il triangolo." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()
	m.nota("Inizia il Combattimento nel nido: il Faderay Ribelle (%d PF). Obiettivo: sconfiggerlo." % pf)

func _prepara_cantina() -> void:
	generico = true
	cantina = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO108
	nx = 7
	ny = 7
	chiuse = f["chiuse"].duplicate()
	pericolose = f["pericoli"].duplicate()
	danno_pericolo = 2
	celle_gruppo = f["triangoli"].duplicate()
	celle_cerchi = f["cerchi"].duplicate()
	elite_ids = ["pesante", "plasmavita"]
	for k in 2:
		var id: String = elite_ids[k]
		var d: Dictionary = Dati.NEMICI[id]
		var pf: int = int(d["pf_c"]) * c + int(d["pf_extra"])
		if OS.get_environment("LOE_DEBOLE") != "":
			pf = 2
		unita.append({"tipo": "nemico", "id": id, "cella": f["rombi"][k], "pf": pf, "pfmax": pf})
		mazzi[id] = []
	var n_sg: int = min(6, _meta() + 2)
	for k in n_sg:
		unita.append({"tipo": "nemico", "id": "sgherri", "cella": f["cerchi"][5 - k], "pf": 1, "pfmax": 1, "lettera": "ABCDEFGHIJ"[k]})
	var n_inf: int = min(5, _meta() + 2)
	for k in n_inf:
		unita.append({"tipo": "nemico", "id": "infetti", "cella": f["pentagoni"][k], "pf": 1, "pfmax": 1, "lettera": "ABCDEFGHIJ"[k]})
	linea = ["sgherri", "pesante", "infetti", "plasmavita"]
	if c >= 4:
		linea.append("sprone")
	cfg["bianchi"] = 1
	cfg["neri"] = 3
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella con il triangolo." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()
	m.nota("Inizia il Combattimento nella cantina: Combattente Pesante, Plasmavita, %d Sgherri e %d Infetti. Obiettivo: sconfiggere entrambe le Élite." % [n_sg, n_inf])

func _prepara_burrowers() -> void:
	generico = true
	burrowers = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO103
	nx = 8
	ny = 8
	chiuse = f["chiuse"]
	danger = f["pericoli"]
	sorgenti = f["fonti"].duplicate()
	rumore = bool(cfg.get("rumore", false)) or m.s["segni"].has("O")
	var part: Vector2i = f["partenza"]
	celle_gruppo = []
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var cc := part + Vector2i(dx, dy)
			if dentro(cc):
				celle_gruppo.append(cc)
	var pf: int = 13 * c
	if OS.get_environment("LOE_DEBOLE") != "":
		pf = 2
		terrore_f = 4
	unita.append({"tipo": "nemico", "id": "femmina", "cella": f["rombi"][m.rng.randi() % 2], "pf": pf, "pfmax": pf})
	mazzi["femmina"] = []
	elite_ids = ["femmina"]
	for k in 6:
		unita.append({"tipo": "nemico", "id": "piccoli", "cella": f["triangoli"][k], "pf": 1, "pfmax": 1, "lettera": str(k + 1)})
	linea = ["femmina", "piccoli", "altri"]
	if c >= 4:
		linea.append("frenesia")
	cfg["bianchi"] = 1
	cfg["neri"] = 3
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella accanto al cerchio 1." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()
	m.nota("Inizia il Combattimento: la Femmina di Scavatore (%d PF) e i Piccoli Scavatori. Obiettivo: sconfiggere la Femmina, oppure spaventare gli Scavatori (%d segnalini)." % [pf, c + 3])

func _altri_scavatori() -> void:
	if _piccoli().size() > 7:
		m.nota("Altri Scavatori: ci sono già troppi Piccoli Scavatori.")
		return
	var quanti: int = _meta() + 1
	var nuovi := 0
	for k in 6:
		if nuovi >= quanti:
			break
		var cc: Vector2i = Dati.FOGLIO103["triangoli"][k]
		if a_cella(cc) == null:
			unita.append({"tipo": "nemico", "id": "piccoli", "cella": cc, "pf": 1, "pfmax": 1, "lettera": str(k + 1)})
			nuovi += 1
	m.nota("Altri Scavatori: %d nuovi Piccoli Scavatori escono dalle tane." % nuovi)
	m.aggiornato.emit()

## Toglie i Piccoli Scavatori entro `raggio` (distanza a quadrato) dalla casella; restituisce quanti.
func _togli_piccoli(centro: Vector2i, raggio: int) -> int:
	var tolti := 0
	for x in _piccoli():
		if cheb(x["cella"], centro) <= raggio:
			unita.erase(x)
			tolti += 1
	m.aggiornato.emit()
	return tolti

func _scopri_rumore(cella: Vector2i) -> void:
	rumore = true
	if not m.s["segni"].has("O"):
		m.s["segni"].append("O")
	var n: int = _togli_piccoli(cella, 1)
	scared += n
	terrore_f += 1
	m.nota("Inciampate in un pezzo di metallo arrugginito: il fragore spaventa gli Scavatori (%d fuggono, segnalini %d/%d) e la Femmina riceve 1 Terrore. Ora potete fare rumore." % [n, scared, m.n_pg() + 3])

func _fare_rumore(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR", "CAR"], "diff": 9, "bonus": [{"q": 2, "chiavi": ["Intrattenitore"]}], "soglia": 1,
		"titolo": "Fare rumore: FOR o CAR, difficoltà 9, +2 dadi con Intrattenitore.", "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		m.nota("Il rumore non basta.")
		return
	var vicine: Array = sorgenti.filter(func(c): return cheb(c, u["cella"]) <= 1)
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Fare rumore", "testo": "Che effetto cercate?", "attivo": g["nome"],
		"opzioni": [{"e": "Un segnalino Terrore sulla Femmina"}, {"e": "Svuotare una fonte di rumore e spaventare gli Scavatori vicini (%d successi)" % r["succ"], "attiva": not vicine.is_empty()}]})
	if i == 0:
		terrore_f += 1
		m.nota("La Femmina ottiene 1 Terrore (%d): Armatura e Difficoltà calano." % terrore_f)
		return
	var c: Vector2i = vicine[0]
	if vicine.size() > 1:
		var j: int = await m.chiedi({"tipo": "casella", "titolo": "Fonte di rumore", "testo": "Toccate la fonte.", "attivo": g["nome"],
			"opzioni": vicine.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		c = vicine[j]
	sorgenti.erase(c)
	var n: int = _togli_piccoli(c, 2 if r["succ"] >= 3 else 1)
	scared += n
	m.nota("%d Scavatori fuggono: segnalini %d/%d." % [n, scared, m.n_pg() + 3])

func _crollo_terreno(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var r: Dictionary = await _tira({"chi": g, "att": ["AGI", "INT"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Ingegneria"]}], "soglia": 1,
		"titolo": "Far crollare il terreno: AGI o INT, difficoltà 10, +1 dado con Ingegneria.", "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		g["pf"] = max(0, g["pf"] - 4)
		m.nota("%s è travolto dal crollo e perde 4 PF (%d PF)." % [g["nome"], g["pf"]])
		if g["pf"] <= 0:
			u["ko"] = true
			g["fato"] = min(10, g["fato"] + 1)
			g["ferite"] += 1
		m.aggiornato.emit()
		return
	var raggio: int = 2 if r["succ"] >= 3 else 1
	var n: int = _togli_piccoli(u["cella"], raggio)
	m.nota("Il terreno crolla: %d Scavatori sepolti." % n)
	for k in [3, 4, 5]:
		if cheb(Dati.FOGLIO103["triangoli"][k], u["cella"]) <= raggio:
			esito = "84"
			m.nota("Una tana crolla: gli Scavatori fuggono nel caos.")


## ---------- AoH Foglio 5 «Pozzo Minerario» e Foglio 16 «Camera Dissigillata» ----------

func _prepara_miniera() -> void:
	generico = true
	miniera = true
	var c: int = m.n_pg()
	var st: Dictionary = m.s.get("miniera", {})
	fase5 = 2 if int(cfg["foglio"]) == 116 else 1
	nx = 16 if int(cfg["foglio"]) == 116 else 9
	ny = 7
	integrita = 2 * c + 8
	cfg["bianchi"] = 1
	cfg["neri"] = 3
	var f: Dictionary = Dati.FOGLIO116 if fase5 == 2 else Dati.FOGLIO105
	pendii = f["pendii"].duplicate()
	chiuse = pendii.duplicate()
	danger = f["pericoli"]
	bordi = f.get("bordi", [])
	cerchi5 = f.get("cerchi", [])
	salvati = int(st.get("salvati", 0))
	if fase5 == 1:
		elite_ids = []
		for cc in f["lettere"]["A"] + f["lettere"]["C"]:
			unita.append({"tipo": "nemico", "id": "servo5", "cella": cc, "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
		var L := "ABCDEF"
		for k in f["minatori"].size():
			unita.append({"tipo": "minatore", "cella": f["minatori"][k], "pf": 1, "pfmax": 1, "lettera": L[k]})
		linea = ["tremblor", "servo5", "minatori", "dive"]
		if c >= 4:
			linea.append("raduno5")
		var ancore: Array = f["case"] if m.s["segni"].has("D") else f["minatori"]
		celle_gruppo = []
		for ancora in ancore:
			for v in [Vector2i(0, 0)] + DIR:
				var cc2: Vector2i = ancora + v
				if dentro(cc2) and a_cella(cc2) == null and not danger.has(cc2) and not celle_gruppo.has(cc2):
					celle_gruppo.append(cc2)
		if celle_gruppo.size() < c:
			celle_gruppo = []
			for x in nx:
				for y in ny:
					var c3 := Vector2i(x, y)
					if dentro(c3) and a_cella(c3) == null and dist(c3, ancore[0]) <= 3:
						celle_gruppo.append(c3)
		m.s["fase5"] = 1
		m.nota("Inizia il Combattimento nel Pozzo Minerario: Servitori e Minatori. Integrità del Tunnel %d. Obiettivo: sconfiggete quanti Nemici potete e salvate i Minatori." % integrita)
	else:
		elite_ids = ["tskm"]
		m.s["fase5"] = 2
		var d: Dictionary = Dati.NEMICI["tskm"]
		var pf: int = int(d["pf_c"]) * c + int(d["pf_extra"]) - 2 * int(st.get("morti_servi", 0))
		pf = max(5, pf)
		if OS.get_environment("LOE_DEBOLE") != "":
			pf = 2
		unita.append({"tipo": "nemico", "id": "tskm", "cella": f["capo"], "pf": pf, "pfmax": pf})
		mazzi["tskm"] = []
		var L2 := "ABCDEF"
		var mi: Array = st.get("minatori", [])
		for k in mi.size():
			unita.append({"tipo": "minatore", "cella": mi[k], "pf": 1, "pfmax": 1, "lettera": L2[k]})
		roccia = f["roccia"]
		var n_serv: int = min(cerchi5.size(), _meta() + 2)
		for k in n_serv:
			if a_cella(cerchi5[k]) == null:
				unita.append({"tipo": "nemico", "id": "servo5", "cella": cerchi5[k], "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
		linea = ["servo5", "minatori", "tskm", "tendrils"]
		for pgc in st.get("pg", {}):
			pass
		m.nota("Inizia la battaglia nella camera dissigillata: il Sovrintendente (%d PF) e i Servitori. Integrità del Tunnel %d. Obiettivo: sconfiggete il Sovrintendente." % [pf, integrita])
	for g in m.vivi():
		usate[g["nome"]] = []
		var cella_prec = st.get("pg", {}).get(g["nome"], null)
		if cella_prec != null and fase5 == 2 and a_cella(cella_prec) == null:
			unita.append({"tipo": "pg", "pg": g, "cella": cella_prec})
			m.aggiornato.emit()
			continue
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		if fase5 == 2 or libere.is_empty():
			libere = []
			for x in nx:
				for y in ny:
					var c4 := Vector2i(x, y)
					if dentro(c4) and a_cella(c4) == null:
						libere.append(c4)
			libere.sort_custom(func(a, b): return dist(a, Vector2i(2, 4)) < dist(b, Vector2i(2, 4)))
			libere = libere.slice(0, 6)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s?" % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()

func _salva_stato_miniera() -> void:
	var pgc := {}
	for u in pgs():
		pgc[u["pg"]["nome"]] = u["cella"]
	m.s["miniera"] = {"salvati": salvati, "morti_servi": int(m.s.get("miniera", {}).get("morti_servi", 0)) + morti_servi, "minatori": unita.filter(func(u): return u["tipo"] == "minatore").map(func(u): return u["cella"]), "pg": pgc}

func _controlla_minatori() -> void:
	if not unita.filter(func(u): return u["tipo"] == "minatore").is_empty() or esito != "":
		return
	if fase5 == 1:
		if salvati >= m.n_pg() and not m.s["segni"].has("F"):
			m.s["segni"].append("F")
			for g in m.vivi():
				g["esp"] += 1
			m.nota("Segnate F nel Tracciato della Storia; ogni Personaggio ottiene 1 Esperienza.")
		var bonus: int = morti_servi / 2
		if bonus > 0:
			var primo: Dictionary = m.vivi()[0]
			primo["brill"] += bonus
			m.nota("Ricavate %d brill dai resti dei Servitori." % bonus)
		esito = "375"
		return
	da_ritiro = true

func _ritiro5() -> void:
	da_ritiro = false
	m.nota("Tutti i Minatori hanno lasciato il Pozzo.")
	if salvati >= m.n_pg() and not m.s["segni"].has("F"):
		m.s["segni"].append("F")
		for g in m.vivi():
			g["esp"] += 1
		m.nota("Segnate F nel Tracciato della Storia; ogni Personaggio ottiene 1 Esperienza.")
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": "I Minatori sono andati", "testo": "Sconfiggere il Sovrintendente non era il vostro compito: potete lasciarlo alla gilda. Ma la sua camera è rimasta chiusa dalla caduta del Regno Superiore: potreste essere i primi a esplorarla.",
		"opzioni": [{"e": "Restate a combattere"}, {"e": "Ritiratevi"}]})
	if i == 1:
		esito = "57"

func _attiva_miniera(carta: String) -> void:
	if carta == "tremblor":
		m.nota("Tremblor: la volta trema.")
		integrita = max(0, integrita - 2)
		m.nota("Integrità del Tunnel: %d." % integrita)
	elif carta == "dive":
		_tuffo()
	elif carta == "servo5" or carta == "raduno5":
		if carta == "raduno5":
			m.nota("Raduno: i Servitori si attivano di nuovo.")
		await _servitori5()
	elif carta == "minatori":
		await _minatori5()
	elif carta == "tskm":
		await _caposquadra()
	elif carta == "tendrils":
		await _tentacoli()
	m.aggiornato.emit()

func _tuffo() -> void:
	dive_n += 1
	for x in unita.filter(func(u): return u.get("id", "") == "servo5"):
		unita.erase(x)
	var lett := {1: ["B", "A"], 2: ["B", "C"], 3: ["A", "C"]}
	m.nota("Tuffo Rapido (segnalino %d): i Servitori si tuffano e ne arrivano di nuovi." % dive_n)
	for L in lett[dive_n]:
		for c in Dati.FOGLIO105["lettere"][L]:
			if a_cella(c) == null:
				unita.append({"tipo": "nemico", "id": "servo5", "cella": c, "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
	if dive_n >= 3:
		dive_n = 0

func _bersagli_servo(x: Dictionary) -> Array:
	return unita.filter(func(u): return (u["tipo"] == "pg" and not u.get("ko", false)) or u["tipo"] == "minatore")

func _colpo_servo(x: Dictionary, danni: int) -> void:
	var vic: Array = _bersagli_servo(x).filter(func(u): return dist(u["cella"], x["cella"]) == 1)
	if vic.is_empty():
		return
	var pgv: Array = vic.filter(func(u): return u["tipo"] == "pg")
	if not pgv.is_empty():
		var t: Dictionary = _ordina(x["cella"], "sole", pgv)[0]
		var dd: int = danni + (2 if t["pg"]["chiavi"].has("Grande") else 0)
		await _colpisci(x, t, dd, 8, "Pungiglione Meccanico di %s" % _nome(x))
	else:
		var mn: Dictionary = vic[0]
		unita.erase(mn)
		m.nota("Un Servitore uccide un Minatore.")
		_controlla_minatori()

func _servitori5() -> void:
	var ss: Array = unita.filter(func(u): return u.get("id", "") == "servo5")
	ss.sort_custom(func(a, b): return a["lettera"] < b["lettera"])
	for x in ss:
		if in_piedi().is_empty() or not unita.has(x):
			return
		if fase5 == 1:
			var bers: Array = _bersagli_servo(x).filter(func(u): return u["cella"].y == x["cella"].y and u["cella"].x < x["cella"].x)
			if bers.is_empty():
				integrita = max(0, integrita - _meta())
				m.nota("Salto: nessun bersaglio, l'Integrità del Tunnel cala di %d (%d)." % [_meta(), integrita])
			else:
				bers.sort_custom(func(a, b): return a["cella"].x > b["cella"].x)
				var t: Dictionary = bers[0]
				var da: Vector2i = x["cella"]
				var arrivo: Vector2i = da
				for k in 7:
					var nx2: Vector2i = arrivo + Vector2i(-1, 0)
					if nx2 == t["cella"] or a_cella(nx2) != null or not dentro(nx2):
						break
					arrivo = nx2
				if arrivo != da:
					_sposta(x, arrivo)
			await _colpo_servo(x, 6)
		else:
			await _colpo_servo(x, 6)
			var vis: Array = in_piedi()
			if not vis.is_empty():
				var b: Dictionary = _ordina(x["cella"], "vicino", vis)[0]
				ignora_bordi = true
				var campo := cammino(b["cella"])
				var mosse := raggiungibili(x["cella"], 3, func(k): return k["tipo"] == "pg")
				ignora_bordi = false
				var best: Vector2i = x["cella"]
				var bd: int = campo.get(best, 0)
				for c in mosse:
					if campo.get(c, 0) > bd:
						bd = campo[c]
						best = c
				if best != x["cella"]:
					_sposta(x, best)
				var luna: Array = _ordina(x["cella"], "luna", in_piedi())
				if not luna.is_empty():
					ign_arm = true
					await _colpisci(x, luna[0], 2, 8, "Pungiglione a Distanza di %s" % _nome(x))
					ign_arm = false

func _minatori5() -> void:
	var ms: Array = unita.filter(func(u): return u["tipo"] == "minatore")
	ms.sort_custom(func(a, b): return a["lettera"] < b["lettera"])
	for x in ms:
		if not unita.has(x):
			continue
		var d6: int = m.rng.randi_range(1, 6)
		var volte: int = 0 if d6 <= 2 else (1 if d6 <= 5 else 2)
		for k in volte:
			var o: Vector2i = x["cella"] + Vector2i(-1, 0)
			if a_cella(o) == null and dentro(o):
				_sposta(x, o)
				if not unita.has(x):
					break

func _caposquadra() -> void:
	var t: Array = unita.filter(func(u): return u.get("id", "") == "tskm")
	if t.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = t[0]
	var c: int = m.n_pg()
	mazzi["tskm"] = mazzi.get("tskm", [])
	if mazzi["tskm"].is_empty():
		mazzi["tskm"] = ["A05", "A06"]
	var carta: String = mazzi["tskm"].pop_at(m.rng.randi() % mazzi["tskm"].size())
	m.nota("Il Sovrintendente rivela la carta di Attivazione %s." % carta)
	if carta == "A05":
		var serv: int = unita.filter(func(u): return u.get("id", "") == "servo5").size()
		var cura: int = max(0, 6 * c - c * serv)
		x["pf"] = min(int(x["pfmax"]), int(x["pf"]) + cura)
		m.nota("Rattoppo: il Sovrintendente recupera %d PF (%d/%d)." % [cura, x["pf"], x["pfmax"]])
		var nuovi: int = c + 1
		var fatti := 0
		for cc in cerchi5:
			if fatti >= nuovi:
				break
			if a_cella(cc) == null:
				unita.append({"tipo": "nemico", "id": "servo5", "cella": cc, "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
				fatti += 1
		m.nota("Evocazione: compaiono %d Servitori." % fatti)
	else:
		var luna: Array = _ordina(x["cella"], "luna", in_piedi())
		for t2 in luna.slice(0, c):
			var dd: int = c + 4 + (2 if t2["pg"]["chiavi"].has("Divinum") else 0)
			await _colpisci(x, t2, dd, 10, "Tuono del Sovrintendente")
		integrita = max(0, integrita - c)
		m.nota("Onda di Tuono: l'Integrità del Tunnel cala di %d (%d)." % [c, integrita])

func _tentacoli() -> void:
	var t: Array = unita.filter(func(u): return u.get("id", "") == "tskm")
	if t.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = t[0]
	var c: int = m.n_pg()
	var a10: bool = m.rng.randi() % 2 == 0
	m.nota("Tentacoli del Sovrintendente: %s." % ("Colpo Poderoso" if a10 else "Colpo Violento"))
	var colpiti: Array = in_piedi().filter(func(u):
		var dx: int = abs(u["cella"].x - x["cella"].x)
		var dy: int = abs(u["cella"].y - x["cella"].y)
		if a10:
			return (dx == 0 and dy >= 1 and dy <= 2) or (dy == 0 and dx >= 1 and dx <= 2)
		return dx >= 1 and dx <= 2 and dy >= 1 and dy <= 2)
	for t2 in colpiti:
		await _colpisci(x, t2, c + 4, 10, "Tentacoli del Sovrintendente")
	if colpiti.is_empty():
		integrita = max(0, integrita - (c + 1))
		m.nota("Contraccolpo: l'Integrità del Tunnel cala di %d (%d)." % [c + 1, integrita])

## Azioni del Foglio (Guidare i Minatori, Gettare la Scala, Spingere la Roccia, Strappare i Tentacoli).
func _azioni_miniera(u: Dictionary, ops: Array, cosa: Array) -> void:
	var minatori_r1: int = unita.filter(func(k): return k["tipo"] == "minatore" and cheb(k["cella"], u["cella"]) <= 1).size()
	ops.append({"e": "Guidare i Minatori (CAR, difficoltà 10, +2 dadi con P, +1 con Comando, +1 per Minatore vicino: ogni successo sposta un Minatore diverso di %d caselle verso l'uscita)" % max(1, 5 - _meta()), "attiva": minatori_r1 > 0 or not unita.filter(func(k): return k["tipo"] == "minatore").is_empty()})
	cosa.append("guida")
	var pend_vic: Array = pendii.filter(func(c): return cheb(c, u["cella"]) <= 1)
	ops.append({"e": "Gettare la Scala (FOR o AGI, difficoltà 8, +1 dado con Grande: un Pendio vicino diventa percorribile)", "attiva": not pend_vic.is_empty()})
	cosa.append("scala")
	if fase5 == 2:
		var r_vic: bool = roccia != null and cheb(roccia, u["cella"]) <= 1
		ops.append({"e": "Spingere la Roccia (FOR, difficoltà 12, +1 dado con Atletica o Grande: con 2 successi il Sovrintendente subisce 5 danni per Personaggio)", "attiva": r_vic})
		cosa.append("roccia")
		var tk: Array = unita.filter(func(k): return k.get("id", "") == "tskm" and cheb(k["cella"], u["cella"]) <= 1)
		ops.append({"e": "Strappare i Tentacoli (FOR, difficoltà 11, un dado in meno per ogni Personaggio vicino: con 2 successi 4 danni, più 4 per ogni Personaggio vicino)", "attiva": not tk.is_empty()})
		cosa.append("tentacoli")

func _guida_minatori(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var vic: int = unita.filter(func(k): return k["tipo"] == "minatore" and cheb(k["cella"], u["cella"]) <= 1).size()
	var extra: int = vic + (2 if m.s["segni"].has("P") else 0)
	var r: Dictionary = await _tira({"chi": g, "att": ["CAR"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Comando"]}], "extra": extra, "soglia": 1,
		"titolo": "Guidare i Minatori: CAR, difficoltà 10.", "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		return
	var passi: int = max(1, 5 - _meta())
	var ms: Array = unita.filter(func(k): return k["tipo"] == "minatore")
	ms.sort_custom(func(a, b): return dist(a["cella"], Vector2i(0, 0)) < dist(b["cella"], Vector2i(0, 0)))
	var fatti := 0
	for mn in ms:
		if fatti >= int(r["succ"]):
			break
		var campo := cammino(Vector2i(0, 0))
		for k in passi:
			if not unita.has(mn):
				break
			var best: Vector2i = mn["cella"]
			for v in DIR:
				var c: Vector2i = mn["cella"] + v
				if dentro(c) and (a_cella(c) == null or c == Vector2i(0, 0)) and campo.get(c, 99) < campo.get(best, 99):
					best = c
			if best != mn["cella"]:
				_sposta(mn, best)
		fatti += 1
	m.nota("%d Minatori si muovono verso l'uscita." % fatti)

func _getta_scala(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var pv: Array = pendii.filter(func(c): return cheb(c, u["cella"]) <= 1)
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR", "AGI"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Grande"]}], "soglia": 1,
		"titolo": "Gettare la Scala: FOR o AGI, difficoltà 8.", "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		return
	var c: Vector2i = pv[0]
	if pv.size() > 1:
		var j: int = await m.chiedi({"tipo": "casella", "titolo": "Gettare la Scala", "testo": "Quale Pendio?", "attivo": g["nome"],
			"opzioni": pv.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		c = pv[j]
	pendii.erase(c)
	chiuse.erase(c)
	m.nota("La scala rende percorribile il Pendio in colonna %d, riga %d." % [c.x + 1, c.y + 1])

func _spingi_roccia(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 12, "bonus": [{"q": 1, "chiavi": ["Atletica", "Grande"]}], "soglia": 1,
		"titolo": "Spingere la Roccia: FOR, difficoltà 12. Con 2 successi il Sovrintendente subisce 5 danni per Personaggio.", "supporti": _supporti(u, false)})
	if r["succ"] < 2:
		m.nota("La roccia non si muove.")
		return
	var tk: Array = unita.filter(func(k): return k.get("id", "") == "tskm")
	roccia = null
	if not tk.is_empty():
		_ferisci_nemico(u, tk[0], 5 * m.n_pg(), false, true)

func _strappa_tentacoli(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var tk: Array = unita.filter(func(k): return k.get("id", "") == "tskm")
	var vic: int = in_piedi().filter(func(k): return cheb(k["cella"], tk[0]["cella"]) <= 1).size()
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 11, "bonus": [], "extra": -(vic - 1), "soglia": 2,
		"titolo": "Strappare i Tentacoli: FOR, difficoltà 11, un dado in meno per ogni Personaggio vicino al Sovrintendente.", "supporti": _supporti(u, false)})
	if r["succ"] >= 2:
		_ferisci_nemico(u, tk[0], 4 + 4 * vic, false, true)

## ---------- Song of Luada, Foglio 2: «Agguato dei Lurelight» ----------
## Le Radici sono segnalini: non bloccano il movimento e non hanno lettere, quindi la loro carta si risolve una volta sola per tutte.

func _lurelight() -> Array:
	return unita.filter(func(u): return u.get("id", "") == "lure")

func _radici() -> Array:
	return unita.filter(func(u): return u.get("id", "") == "radici")

func _radice_in(c: Vector2i):
	for u in _radici():
		if u["cella"] == c:
			return u
	return null

## Personaggi in piedi sul Foglio (non quello divorato).
func _sul_foglio() -> Array:
	return in_piedi().filter(func(u): return not u.get("divorato", false))

func _case_libere(da: Vector2i, raggio: int) -> Array:
	return Dati.FOGLIO202["case"].filter(func(c): return not case_fatte.has(c) and dist(c, da) <= raggio)

func _pianta_radice(c: Vector2i) -> bool:
	if not dentro(c) or danger.has(c) or a_cella(c) != null or _radice_in(c) != null:
		return false
	unita.append({"tipo": "nemico", "id": "radici", "cella": c, "pf": 1, "pfmax": 1, "lettera": _etichetta_nuova()})
	return true

## Una Radice entro 1 casella da ognuno dei centri: la più vicina al Gruppo fra quelle libere.
func _spunta_radici(centri: Array) -> void:
	var fatte := 0
	for c in centri:
		var celle := DIR.map(func(v): return c + v)
		celle.sort_custom(func(a, b): return _dist_gruppo(a) < _dist_gruppo(b))
		for k in celle:
			if _pianta_radice(k):
				fatte += 1
				break
	m.nota("Spuntano %d Radici (ora %d in campo)." % [fatte, _radici().size()])
	m.aggiornato.emit()

func _dist_gruppo(c: Vector2i) -> int:
	var d := 99
	for u in _sul_foglio():
		d = min(d, dist(u["cella"], c))
	return d

func _prepara_agguato() -> void:
	agguato = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO202
	nx = 7
	ny = 7
	chiuse = []
	vuoti = f["vuoti"] + f["case"]
	bordi = f["bordi"]
	celle_gruppo = f["triangoli"]
	danger = {}
	for x in f["rosse"]:
		danger[x] = 2
	for k in c:
		danger[f["cerchi"][k]] = 2
	cfg["bianchi"] = 3 if m.meteo() == 0 else 1
	cfg["neri"] = 3
	elite_ids = ["lure"]
	var d: Dictionary = Dati.NEMICI["lure"]
	var pf: int = int(d["pf_c"]) * c + int(d["pf_extra"])
	var adatta: int = await m.chiedi({"tipo": "scelta", "titolo": "Agguato dei Lurelight", "testo": "È uno scontro pensato per Personaggi con 7 Avanzamenti, Oggetti e Compagni, che nel gioco non hanno ancora tutti i loro effetti. Come lo affrontate? Anche perdendo la storia continua.",
		"opzioni": [{"e": "Adattato al vostro Gruppo: Lurelight con meno PF, meno Armatura e colpi più deboli"}, {"e": "Come stampato: %d PF e Armatura 5 (durissimo)" % pf}]})
	if adatta == 0:
		pf = int(OS.get_environment("LOE_PF")) * c if OS.get_environment("LOE_PF") != "" else 4 * c + 2
		arm_lure = 2
		danni_lure = 3
	unita.append({"tipo": "nemico", "id": "lure", "cella": f["case"][m.rng.randi() % 4], "pf": pf, "pfmax": pf})
	mazzi["lure"] = []
	linea = ["radici", "lure"]
	if c >= 4:
		linea.append("morsa")
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? Scegliete una casella con il triangolo." % g["nome"],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()
	for centro in f["case"] + f["cerchi"].slice(0, c):
		for v in DIR:
			_pianta_radice(centro + v)
	m.nota("Inizia il Combattimento: il Lurelight (%d PF, Armatura %d) e %d Radici. Obiettivo: sconfiggete il Lurelight." % [pf, arm_lure, _radici().size()])
	if not m.s["segni"].has("F"):
		var lento: Dictionary = _sul_foglio()[0]
		for u in _sul_foglio():
			if int(u["pg"]["att"]["AGI"]) < int(lento["pg"]["att"]["AGI"]):
				lento = u
		await m._leggi(["Prima che riusciate a reagire, le fauci di un Lurelight gigantesco sono già sopra di voi, pronte a divorarvi!"])
		if c <= 2:
			_perde(lento, 4)
		else:
			await _divora(lento)

## Perdita di PF senza reazioni, con le conseguenze di chi arriva a 0.
func _perde(u: Dictionary, q: int) -> void:
	var g: Dictionary = u["pg"]
	g["pf"] = max(0, g["pf"] - q)
	m.nota("%s perde %d PF (%d PF)." % [g["nome"], q, g["pf"]])
	if g["pf"] <= 0:
		if u.get("divorato", false):
			_eliminato(u)
		else:
			u["ko"] = true
			g["fato"] = min(10, g["fato"] + 1)
			g["ferite"] += 1
			m.nota("%s è a terra: ottiene 1 Fato e una Ferita." % g["nome"])
	m.aggiornato.emit()

func _eliminato(u: Dictionary) -> void:
	u["ko"] = true
	u["fuori"] = true
	u["divorato"] = false
	u["pg"]["fato"] = min(10, u["pg"]["fato"] + 1)
	divorato = null
	div_traccia = 0
	m.nota("%s è eliminato dal Combattimento." % u["pg"]["nome"])
	m.aggiornato.emit()

func _divora(u: Dictionary) -> void:
	divorato = u
	div_traccia = 1
	u["divorato"] = true
	u["fuori"] = true
	u["cella"] = Vector2i(-9, -9)
	m.nota("%s è Divorato! È dentro il Lurelight: ha poco tempo per liberarsi." % u["pg"]["nome"])
	m.aggiornato.emit()
	await _terrore(u["pg"])

func _avanza_traccia() -> bool:
	div_traccia += 1
	m.nota("La traccia Divorato! avanza a %s." % ("%d di 5" % div_traccia if div_traccia <= 5 else "fine corsa"))
	if div_traccia > 5 and divorato != null:
		_eliminato(divorato)
		return true
	m.aggiornato.emit()
	return false

func _attiva_divorato(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	if _avanza_traccia():
		return
	await _terrore(g)
	_perde(u, 1)
	var azioni := 2
	while azioni > 0 and u.get("divorato", false) and _finito() == null:
		var lu: Dictionary = _lurelight()[0]
		var vicini: int = _sul_foglio().filter(func(x): return dist(x["cella"], lu["cella"]) <= 2).size()
		var ops := [{"e": "Liberarsi (FOR o AGI, difficoltà 9, %+d dadi per i compagni vicini e le case esaminate: servono 4 successi; se fallite del tutto la traccia avanza)" % (vicini + case_fatte.size())},
			{"e": "Indagare più a fondo (AGI o INT, difficoltà 9, +1 dado con Tempra, Piccolo o Sopravvivenza: con 3 successi leggete la voce di una casa)", "attiva": not _case_libere(Vector2i(3, 3), 99).is_empty()}]
		var cod := ["libera", "indaga"]
		if nucleo:
			ops.append({"e": "Scavare più a fondo (Estrarre il Nucleo con 2 dadi in più)"})
			cod.append("nucleo")
		var i: int = await m.chiedi({"tipo": "scelta", "titolo": "%s, Divorato! Azione %d di 2" % [g["nome"], 3 - azioni], "testo": "%d PF. Traccia Divorato! %d di 5: dopo il 5 siete eliminati dal Combattimento." % [g["pf"], div_traccia], "opzioni": ops, "attivo": g["nome"], "mano": true})
		azioni -= 1
		if cod[i] == "libera":
			var r: Dictionary = await _tira({"chi": g, "att": ["FOR", "AGI"], "diff": 9, "bonus": [], "extra": vicini + case_fatte.size(), "soglia": 4, "titolo": "Liberarsi: FOR o AGI, difficoltà 9, servono 4 successi.", "supporti": _supporti(u, false)})
			if r["succ"] >= 4:
				var libere: Array = []
				for raggio in range(1, 13):
					for x in nx:
						for y in ny:
							var c := Vector2i(x, y)
							if dist(c, lu["cella"]) == raggio and dentro(c) and a_cella(c) == null:
								libere.append(c)
					if not libere.is_empty():
						break
				u["divorato"] = false
				u["fuori"] = false
				u["cella"] = libere[0]
				divorato = null
				div_traccia = 0
				m.nota("%s si libera!" % g["nome"])
				m.aggiornato.emit()
				return
			if r["succ"] < 1 and _avanza_traccia():
				return
		elif cod[i] == "indaga":
			var r2: Dictionary = await _tira({"chi": g, "att": ["AGI", "INT"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Tempra", "Piccolo", "Sopravvivenza"]}], "soglia": 3, "titolo": "Indagare più a fondo: AGI o INT, difficoltà 9, servono 3 successi.", "supporti": _supporti(u, false)})
			if r2["succ"] >= 3:
				await _leggi_casa(u, _case_libere(Vector2i(3, 3), 99))
		else:
			await _estrai_nucleo(u, 2)

func _esamina_liane(u: Dictionary) -> void:
	var r: Dictionary = await _tira({"chi": u["pg"], "att": ["INT"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Indagine", "Sapere", "Vigilanza"]}], "soglia": 3, "titolo": "Esaminare le liane: INT, difficoltà 10, servono 3 successi.", "supporti": _supporti(u, false)})
	if r["succ"] >= 3:
		await _leggi_casa(u, _case_libere(u["cella"], 2))

func _leggi_casa(u: Dictionary, libere: Array) -> void:
	var i := 0
	if libere.size() > 1:
		i = await m.chiedi({"tipo": "casella", "titolo": "Quale casa?", "testo": "Toccate la casa da esaminare.", "opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}), "attivo": u["pg"]["nome"]})
	var c: Vector2i = libere[i]
	case_fatte.append(c)
	var v: int = Dati.FOGLIO202["voci"][Dati.FOGLIO202["case"].find(c)]
	m.nota("Voce %d" % v)
	match v:
		107:
			await m._leggi(["Al centro della radura paludosa scorgete una fossa da cui sale un fetore acre e marcio. Intorno non cresce nulla: né piante né funghi.", "Quando notate una piccola radice che si contorce fuori dalla fossa, agite senza esitare e la recidete. Il Lurelight lancia un gemito stridulo e per un attimo si contorce dal dolore, dandovi giusto il tempo di agire."])
			u["pg"]["fato"] = min(10, u["pg"]["fato"] + 2)
			m.nota("%s ottiene 2 Fato." % u["pg"]["nome"])
			tagli += 1
		112:
			await m._leggi(["Fra la massa intricata di radici e micelio scorgete una mano umana che spunta dal fango. Lì vicino giace il teschio di un dwerg sconosciuto, ripulito molto tempo fa dalle creature della foresta.", "Il posto che state frugando è chiaramente una discarica: la fossa dei rifiuti per ciò che le piante non sono riuscite a digerire. Sparsi fra i resti ci sono piccoli ninnoli, anche d’oro!"])
			await m._passi([{"brill": 2}])
			tagli += 1
		113:
			await m._leggi(["Recidete le radici del Lurelight che si contorcono e scorgete un corpo che sporge dal fango. È recente.", "A giudicare dall’equipaggiamento era un soldato. Il resto del corpo è intatto e, viste le circostanze, la sua attrezzatura non gli servirà più."])
			await m._passi([{"oggetto_da": ["U", "Testa"]}])
			tagli += 1
		114:
			await m._leggi(["Riuscite a trovare un groviglio di radici pulsanti che attingono acqua dal ruscello sottostante. Sono esposte, senza terra né micelio a proteggerle, e vi è facile reciderle. Il Lurelight si contorce per la furia."])
			tagli += 2
	m.nota("L'Armatura del Lurelight scende a %d." % max(0, arm_lure - tagli))
	if case_fatte.size() == 3:
		nucleo = true
		m.nota("Voce 104")
		await m._leggi(["Le vostre azioni hanno indebolito gravemente il Lurelight e potete avvicinarvi al suo bulbo vulnerabile. Affondate la mano nelle sue viscere carnose e, con vostra sorpresa, si chiude intorno a un oggetto duro e sferico incastrato nelle fauci. La massa verde si aggrappa subito al globo, come per proteggerlo.", "A giudicare dalla reazione della bestia, strapparlo via la indebolirebbe molto. Ora potete Estrarre il Nucleo."])
	m.aggiornato.emit()

func _estrai_nucleo(u: Dictionary, extra: int) -> void:
	var r: Dictionary = await _tira({"chi": u["pg"], "att": ["AGI"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Addestrare Animali", "Sapere", "Piccolo"]}], "extra": extra, "soglia": 2, "titolo": "Estrarre il Nucleo: AGI, difficoltà 9. Con 4 successi riesce, con 2 riesce ma costa 3 Terrore, altrimenti 2 Terrore.", "supporti": _supporti(u, false)})
	if r["succ"] < 2:
		for k in 2:
			await _terrore(u["pg"])
		return
	if r["succ"] < 4:
		for k in 3:
			await _terrore(u["pg"])
	nucleo = false
	u["pg"]["zaino"].append("Nucleo di Lurelight")
	m.nota("%s strappa il Nucleo di Lurelight: la bestia perde 15 PF." % u["pg"]["nome"])
	for x in _lurelight():
		x["pf"] = int(x["pf"]) - 15
		if x["pf"] <= 0:
			unita.erase(x)
			m.nota("Il Lurelight è sconfitto.")
	m.aggiornato.emit()

## Tira `u` di n caselle verso `meta`, una alla volta: ogni spazio pericoloso attraversato fa danni.
func _tira_verso(u: Dictionary, meta: Vector2i, n: int) -> void:
	for k in n:
		if u.get("ko", false) or u["cella"] == meta:
			return
		var best: Vector2i = u["cella"]
		for v in DIR:
			var x: Vector2i = u["cella"] + v
			if dentro(x) and a_cella(x) == null and not _bordo(u["cella"], x) and dist(x, meta) < dist(best, meta):
				best = x
		if best == u["cella"]:
			return
		_sposta(u, best)

func _attiva_agguato(carta: String) -> void:
	if carta == "radici":
		await _carta_radici()
	elif carta == "lure":
		await _carta_lurelight()
	elif carta == "morsa":
		if morsa_carica:
			morsa_carica = false
			var d: int = m.rng.randi_range(1, 8) + (-2 if m.meteo() == 0 else 2)
			m.nota("Morsa della Natura: il D8 dà %d." % d)
			if d <= 5:
				await _carta_radici()
			else:
				await _carta_lurelight()
		else:
			morsa_carica = true
			m.nota("Morsa della Natura: un segnalino sulla carta.")
			_spunta_radici(Dati.FOGLIO202["case"])
	m.aggiornato.emit()

func _carta_radici() -> void:
	if _radici().is_empty():
		return
	m.nota("Le Radici trascinano nel bosco.")
	for u in _ordina(Vector2i(3, 3), "luna", _sul_foglio()):
		var n: int = 2 * _radici().filter(func(x): return dist(x["cella"], u["cella"]) <= 1).size()
		if n == 0:
			continue
		var pozzi: Array = danger.keys().filter(func(c): return a_cella(c) == null)
		pozzi.sort_custom(func(a, b): return dist(a, u["cella"]) < dist(b, u["cella"]))
		if not pozzi.is_empty():
			_tira_verso(u, pozzi[0], n)
	for u in _sul_foglio():
		var vicine: Array = _radici().filter(func(x): return dist(x["cella"], u["cella"]) <= 1)
		if not vicine.is_empty():
			await _colpisci(vicine[0], u, _meta(), 7, "Puntura di Spine")

func _carta_lurelight() -> void:
	var lu: Array = _lurelight()
	if lu.is_empty():
		return
	var x: Dictionary = lu[0]
	if mazzi["lure"].is_empty():
		mazzi["lure"] = ["A12", "A13"]
	var carta: String = mazzi["lure"].pop_at(m.rng.randi() % mazzi["lure"].size())
	m.nota("Il Lurelight rivela la carta di Attivazione %s." % carta)
	var c: int = m.n_pg()
	if carta == "A12":
		x["cella"] = Dati.FOGLIO202["case"][m.rng.randi() % 4]
		m.nota("Cambia disegno: il Lurelight spunta in colonna %d, riga %d." % [x["cella"].x + 1, x["cella"].y + 1])
		m.aggiornato.emit()
		var lontani: Array = _ordina(x["cella"], "luna", _sul_foglio().filter(func(u): return dist(u["cella"], x["cella"]) <= 5))
		if not lontani.is_empty():
			await _colpisci(x, lontani[0], max(1, c + 3 - danni_lure), 10, "Sputo di Spine")
			if not lontani[0].get("ko", false):
				await _terrore(lontani[0]["pg"])
		var vicini: Array = _ordina(x["cella"], "sole", _sul_foglio().filter(func(u): return dist(u["cella"], x["cella"]) <= 3))
		if not vicini.is_empty():
			await _colpisci(x, vicini[0], max(1, c + 5 - danni_lure), 10, "Frustata di Spine")
		return
	_spunta_radici(danger.keys())
	for u in _sul_foglio():
		if u.get("ko", false):
			continue
		var r: Dictionary = await _tira({"chi": u["pg"], "att": ["AGI"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Grande", "Rurale"]}], "soglia": 1, "titolo": "Vuole mangiarci! %s tira AGI, difficoltà 10: viene trascinato di 5 caselle meno i successi verso il Lurelight; senza successi ottiene anche 1 Terrore." % u["pg"]["nome"]})
		if r["succ"] < 1:
			await _terrore(u["pg"])
		_tira_verso(u, x["cella"], max(0, 5 - int(r["succ"])))
	# voce 101
	if divorato != null:
		var dv: Dictionary = divorato
		if not _avanza_traccia():
			_perde(dv, max(0, 7 - int(dv["pg"]["att"]["FOR"])))
		return
	var preda: Array = _sul_foglio().filter(func(u): return dist(u["cella"], x["cella"]) <= 3)
	if preda.is_empty():
		return
	preda.sort_custom(func(a, b): return a["pg"]["pf"] < b["pg"]["pf"])
	var t: Dictionary = preda[0]
	var rt: Dictionary = await _tira({"chi": t["pg"], "att": ["FOR"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Grande"]}], "soglia": 4, "titolo": "Il Lurelight afferra %s! FOR, difficoltà 9: con 4 successi si libera, altrimenti è Divorato." % t["pg"]["nome"], "supporti": _supporti(t, true)})
	if rt["succ"] >= 4:
		m.nota("%s si divincola." % t["pg"]["nome"])
	else:
		await _divora(t)


## ---------- Song of Luada, Foglio 6 «Sala di Manutenzione» ----------

func _di(id: String) -> Array:
	return unita.filter(func(u): return u.get("id", "") == id)

func _danno6(q: int) -> int:
	return max(1, int(ceil(q * scala_danni))) if adatta else q

func _chiedi_versione(titolo: String, stampata: String) -> void:
	var i: int = await m.chiedi({"tipo": "scelta", "titolo": titolo, "testo": "È uno scontro pensato per Personaggi con molti Avanzamenti, Oggetti e Compagni, che nel gioco non hanno ancora tutti i loro effetti. Come lo affrontate? Anche perdendo la storia continua.",
		"opzioni": [{"e": "Adattato al vostro Gruppo: Nemici con meno PF, meno Armatura e colpi più deboli"}, {"e": "Come stampato: %s (durissimo)" % stampata}]})
	adatta = i == 0

func _schiera(testo: String) -> void:
	for g in m.vivi():
		usate[g["nome"]] = []
		var libere: Array = celle_gruppo.filter(func(x): return a_cella(x) == null)
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Schieramento", "testo": "Dove parte %s? %s" % [g["nome"], testo],
			"opzioni": libere.map(func(x): return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x})})
		unita.append({"tipo": "pg", "pg": g, "cella": libere[i]})
		m.aggiornato.emit()

func _prepara_officina() -> void:
	officina = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO206
	nx = 7
	ny = 7
	vuoti = []
	bordi = []
	chiuse = f["altari"].keys() + f["pilastri"]
	await _chiedi_versione("Sala di Manutenzione", "Macchinatore con %d PF e Armatura %d" % [14 * c, 5 * (c + 2)])
	var pf: int = 14 * c
	marc_forgia = c + 2
	if adatta:
		pf = 3 * c + 2
		marc_forgia = 1 + _meta()
		arm_forgia = 1
	# rombo 1 = casella sicura, gli altri tre rombi = segnalini pericolosi
	anello = [[0, false], [2, true], [4, true], [6, true]]
	_pericoli6()
	unita.append({"tipo": "nemico", "id": "forgia", "cella": f["centro"], "pf": pf, "pfmax": pf})
	mazzi["forgia"] = []
	elite_ids = ["forgia"]
	_servitori6(false)
	linea = ["servo6", "forgia", "statica"]
	if c >= 4 and not adatta:
		linea.append("sprone")
	celle_gruppo = []
	for x in nx:
		for y in ny:
			var k := Vector2i(x, y)
			if dentro(k) and dist(k, f["partenza"]) <= 2 and not danger.has(k):
				celle_gruppo.append(k)
	await _schiera("Scegliete una casella entro 2 dal lato sud.")
	m.nota("Inizia il Combattimento: Macchinatore della Forgia (%d PF, Armatura %d) e 4 Servitori. Obiettivo: sconfiggete il Macchinatore. Altari e pilastri ne riducono l'Armatura." % [pf, arm_forgia * marc_forgia])

func _pericoli6() -> void:
	danger = {}
	for k in Dati.FOGLIO206["grate"]:
		danger[k] = 3
	for k in crollati:
		danger[k] = 2
	for t in anello:
		if t[1]:
			danger[Dati.FOGLIO206["anello"][t[0]]] = 5

func _gira_anello() -> void:
	for t in anello:
		t[0] = (t[0] + 1) % 8
	_pericoli6()
	m.nota("Le sfere di fulmini girano di una casella in senso orario.")
	m.aggiornato.emit()

func _servitori6(alti: bool) -> void:
	for x in _di("servo6"):
		unita.erase(x)
	var celle: Array = Dati.FOGLIO206["triangoli"].duplicate()
	if alti:
		celle.reverse()
	var fatti := 0
	for k in celle:
		if fatti < 4 and a_cella(k) == null:
			unita.append({"tipo": "nemico", "id": "servo6", "cella": k, "pf": 1, "pfmax": 1, "lettera": "ABCD"[fatti]})
			fatti += 1
	m.aggiornato.emit()

## Reazione di Supporto stampata sul Foglio 6: FOR o AGI, difficoltà 11, per ignorare una Spinta o un Traino.
func _resiste6(t: Dictionary, cosa: String) -> bool:
	if await m.chiedi({"tipo": "scelta", "titolo": "%s viene %s" % [t["pg"]["nome"], cosa], "testo": "Reazione: Resistere allo Spostamento.",
		"opzioni": [{"e": "Resistere (FOR o AGI, difficoltà 11, +1 dado con Atletica o Tempra: basta 1 successo)"}, {"e": "Nessuna reazione"}], "attivo": t["pg"]["nome"]}) == 1:
		return false
	var r: Dictionary = await _tira({"chi": t["pg"], "att": ["FOR", "AGI"], "diff": 11, "bonus": [{"q": 1, "chiavi": ["Atletica", "Tempra"]}], "soglia": 1,
		"titolo": "Resistere allo Spostamento: FOR o AGI, difficoltà 11.", "supporti": _supporti(t, true)})
	return r["succ"] >= 1

func _attiva_officina(carta: String) -> void:
	if carta == "servo6":
		# compaiono di nuovo dal lato opposto a dove sono
		var bassi: Array = Dati.FOGLIO206["triangoli"].slice(0, 4)
		_servitori6(_di("servo6").any(func(x): return bassi.has(x["cella"])))
		m.nota("I Servitori spariscono nei cunicoli e ricompaiono altrove. Spazzata!")
		for x in _di("servo6"):
			for t in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 1):
				if not t.get("ko", false) and not await _resiste6(t, "spinto"):
					_spingi(t, _via_da(x["cella"], t["cella"]), 1)
		if statica % 2 == 0:
			_gira_anello()
	elif carta == "forgia":
		await _carta_forgia()
	elif carta == "sprone":
		m.nota("Sprone: il Macchinatore si attiva di nuovo.")
		await _carta_forgia()
	elif carta == "statica":
		_gira_anello()
		statica += 1
		m.s["statica_sol"] = statica
		var q: int = int(ceil(statica / 3.0)) if adatta else statica
		m.nota("Statica Arcana: %d segnalini sulla carta, %d danni a tutto il Gruppo." % [statica, q])
		for t in in_piedi():
			await _colpisci({"tipo": "ambiente", "nome": "Statica Arcana", "cella": Dati.FOGLIO206["centro"]}, t, q, 8, "Statica Arcana")
	m.aggiornato.emit()

func _combustione(x: Dictionary) -> void:
	for t in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 2):
		await _colpisci(x, t, _danno6(m.n_pg() + 7), 10, "Combustione del Nucleo")
		if not t.get("ko", false):
			for k in (1 if adatta else 2):
				await _terrore(t["pg"])

func _carta_forgia() -> void:
	var a := _di("forgia")
	if a.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = a[0]
	if mazzi["forgia"].is_empty():
		mazzi["forgia"] = ["A23", "A24", "A25"]
	var carta: String = mazzi["forgia"].pop_at(m.rng.randi() % mazzi["forgia"].size())
	m.nota("Il Macchinatore rivela la carta di Attivazione %s." % carta)
	var gr: Array = Dati.FOGLIO206["grate"]
	if carta == "A25":
		var fonti: Array = gr + [Dati.FOGLIO206["centro"], Dati.FOGLIO206["partenza"]]
		for t in in_piedi().filter(func(u): return fonti.any(func(c): return dist(c, u["cella"]) <= 1)):
			await _colpisci(x, t, _danno6(_meta() + 5), 10, "Regolare la Temperatura")
		var ordine := _ordina(x["cella"], "sole", in_piedi())
		ordine.reverse()
		for t in ordine:
			if dist(t["cella"], x["cella"]) > 1 and not t.get("ko", false) and not await _resiste6(t, "trainato"):
				_tira_verso(t, x["cella"], 4)
		await _combustione(x)
		return
	await _combustione(x)
	var due: Array = [gr[0], gr[3]] if carta == "A23" else [gr[1], gr[2]]
	for t in in_piedi().filter(func(u): return due.any(func(c): return dist(c, u["cella"]) <= 1)):
		await _colpisci(x, t, _danno6(_meta() + 6), 10, "Esplosione Spontanea")

const ALTARI6 := {
	355: {"n": 0, "nome": "Sistemare la sfera di cristallo", "att": ["AGI", "INT"], "chiavi": ["Destrezza di Mano"], "pf": 2, "ter": 0,
		"t": "In un angolo, fra i rottami, c’è una struttura simile a un altare, collegata al Macchinatore e agli altri angoli. Sulla superficie sono incastonate quattro sfere di cristallo. Quella in alto è un po’ spostata e lampeggia: forse si accenderebbe, se la rimetteste a posto."},
	361: {"n": 1, "nome": "Provare a calibrare", "att": ["INT", "CAR"], "chiavi": ["Arcano"], "pf": 0, "ter": 2,
		"t": "Un altro altare. Al posto delle sfere ha una serie di manopole e due aste rigide che spuntano dalla cima: sembra servire a qualche calibrazione."},
	357: {"n": 2, "nome": "Tirare la leva", "att": ["FOR", "AGI"], "chiavi": ["Tempra"], "pf": 1, "ter": 0,
		"t": "Una leva pesante spunta da un mucchio di rottami. Fra i pezzi di metallo trovate una pergamena accartocciata: «Azionare solo se il nastro è calibrato e acceso»."},
	352: {"n": 3, "nome": "Premere il pulsante", "att": ["AGI", "CAR"], "chiavi": ["Sapere"], "pf": 0, "ter": 2,
		"t": "Un nastro rialzato esce da un foro nella parete e arriva a un banco simile a un altare, forse per montare o smontare i servitori. E soprattutto, sul banco c’è un grosso pulsante rosso."},
}

func _azioni_officina(u: Dictionary, ops: Array, cosa: Array) -> void:
	var f: Dictionary = Dati.FOGLIO206
	for c in f["altari"]:
		if dist(c, u["cella"]) <= 1 and not altari_fatti.has(c):
			var v: int = f["altari"][c]
			var al: Dictionary = ALTARI6[v]
			var giusto: bool = altari_fatti.size() == int(al["n"])
			ops.append({"e": "%s (%s, difficoltà 9, +1 dado con %s: serve 1 successo, con 3 non costa nulla)%s" % [al["nome"], " o ".join(al["att"]), al["chiavi"][0], "" if giusto else "  (richiede esattamente %d altari già attivati)" % int(al["n"])], "attiva": giusto})
			cosa.append("off:%d" % v)
	for c in f["pilastri"]:
		if dist(c, u["cella"]) <= 1 and not crollati.has(c):
			ops.append({"e": "Abbattere il pilastro (FOR, difficoltà 9, +1 dado con Grande o Comando: servono 4 successi, con 2 perdete 1 PF)"})
			cosa.append("off:p%d,%d" % [c.x, c.y])
	if dist(f["resti"], u["cella"]) <= 1:
		ops.append({"e": "Frugare lo zaino incastrato fra gli ingranaggi", "attiva": not resti_presi})
		cosa.append("off:resti")
	if spegni:
		var fo := _di("forgia")
		ops.append({"e": "Spegnetelo! (AGI o INT, difficoltà 11, +1 dado con Arcano o Ingegneria: 15 danni al Macchinatore con 1 successo; con meno di 3 perdete 1 PF)", "attiva": not fo.is_empty() and dist(fo[0]["cella"], u["cella"]) <= 1})
		cosa.append("off:spegni")

func _perde6(u: Dictionary, q: int) -> void:
	if q > 0:
		_perde(u, q)

func _danno_forgia(q: int) -> void:
	for x in _di("forgia"):
		x["pf"] = int(x["pf"]) - max(0, q - _armatura(x))
		m.nota("Il Macchinatore subisce %d danni." % max(0, q - _armatura(x)))
		if x["pf"] <= 0:
			unita.erase(x)
			m.nota("Il Macchinatore della Forgia è sconfitto.")

func _togli_marcatore() -> void:
	if marc_forgia > 0:
		marc_forgia -= 1
		m.nota("Un segnalino in meno sul Macchinatore: la sua Armatura scende a %d." % (arm_forgia * marc_forgia))
	else:
		_danno_forgia(10)

func _interagisci_officina(u: Dictionary, a: String) -> void:
	var g: Dictionary = u["pg"]
	var k := a.substr(4)
	if k == "resti":
		m.nota("Voce 358")
		await m._leggi(["Tutt’intorno macchine misteriose si agitano e migliaia di ruote dentate girano senza sosta. Tranne una, grande quanto voi, bloccata da un corpo maciullato: il meccanismo si sforza di completare il giro, avanzando a scatti. Per fortuna lo zaino di quel poveretto non è finito fra gli ingranaggi."])
		resti_presi = true
		await m._passi([{"oggetto_casuale": 1}])
		return
	if k == "spegni":
		var rs: Dictionary = await _tira({"chi": g, "att": ["AGI", "INT"], "diff": 11, "bonus": [{"q": 1, "chiavi": ["Arcano", "Ingegneria"]}], "soglia": 1, "titolo": "Spegnetelo! AGI o INT, difficoltà 11.", "supporti": _supporti(u, false)})
		if rs["succ"] < 3:
			_perde6(u, 1)
		if rs["succ"] >= 1:
			_danno_forgia(15)
		return
	if k.begins_with("p"):
		var xy := k.substr(1).split(",")
		var c := Vector2i(int(xy[0]), int(xy[1]))
		if crollati.is_empty() and not m.s.get("letto356", false):
			m.s["letto356"] = true
			m.nota("Voce 356")
			await m._leggi(["I pilastri intorno al Macchinatore hanno crepe così profonde da indebolirli. Potreste provare a farne cadere uno sull’automa vorticante.", "Un altro dettaglio attira la vostra attenzione: sul pilastro è graffiato uno schema con quattro strutture simili ad altari, ognuna con un simbolo enigmatico. Forse indicano una sequenza."])
		var rp: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Grande", "Comando"]}], "soglia": 2, "titolo": "Abbattere il pilastro: FOR, difficoltà 9. Servono 4 successi, con 2 riesce ma perdete 1 PF.", "supporti": _supporti(u, false)})
		if rp["succ"] < 2:
			m.nota("Il pilastro regge.")
			return
		if rp["succ"] < 4:
			_perde6(u, 1)
		crollati.append(c)
		chiuse.erase(c)
		_pericoli6()
		m.nota("Il pilastro crolla sul Macchinatore: la sua casella diventa pericolosa (2 PF).")
		_togli_marcatore()
		return
	var v := int(k)
	var al: Dictionary = ALTARI6[v]
	m.nota("Voce %d" % v)
	await m._leggi([al["t"]])
	var r: Dictionary = await _tira({"chi": g, "att": al["att"], "diff": 9, "bonus": [{"q": 1, "chiavi": al["chiavi"]}], "soglia": 1, "titolo": "%s: %s, difficoltà 9. Serve 1 successo; con meno di 3 %s." % [al["nome"], " o ".join(al["att"]), "perdete %d PF" % int(al["pf"]) if int(al["pf"]) > 0 else "ottenete %d Terrore" % int(al["ter"])], "supporti": _supporti(u, false)})
	if r["succ"] < 1:
		return
	if r["succ"] < 3:
		_perde6(u, int(al["pf"]))
		for q in int(al["ter"]):
			await _terrore(g)
	altari_fatti.append(Dati.FOGLIO206["altari"].find_key(v))
	g["fato"] = min(10, g["fato"] + 1)
	m.nota("L'altare si attiva (%d di 4). %s ottiene 1 Fato." % [altari_fatti.size(), g["nome"]])
	_togli_marcatore()
	if v == 352:
		spegni = true
		m.nota("Ora potete usare l'azione Spegnetelo!")

## ---------- Song of Luada, Foglio 7 «Dio Corrotto» ----------

func _demone() -> Array:
	return unita.filter(func(u): return u.get("id", "") == "demone" or u.get("id", "") == "demone2")

func _demone_sotto() -> bool:
	return _demone().any(func(x): return x.get("sotto", false))

func _vestig(in_campo: bool) -> Array:
	return unita.filter(func(u): return (u.get("id", "") == "vestig" or u.get("id", "") == "vestig2") and u.get("sotto", false) != in_campo)

func _metti_sotto(x: Dictionary) -> void:
	x["sotto"] = true
	x["fuori"] = true
	x["cella"] = Vector2i(-9, -9)

func _metti_in(x: Dictionary, c: Vector2i) -> void:
	x["sotto"] = false
	x["fuori"] = false
	x["cella"] = c

func _prepara_corrotto() -> void:
	corrotto = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO207
	nx = 7
	ny = 7
	vuoti = []
	bordi = []
	chiuse = [f["seme"]]
	celle_gruppo = f["triangoli"]
	danger = {}
	for k in f["rosse"]:
		danger[k] = 2
	m.s["fase_seme"] = false
	if m._varco("290", "306"):
		cfg["bianchi"] = int(cfg["bianchi"]) + 2
		m.nota("Siete arrivati dai cunicoli segreti: due segnalini bianchi in più nella sacca.")
	await _chiedi_versione("Il Dio Corrotto", "Demone con %d PF, poi il Seme con 99 PF e Armatura %d" % [15 * c, c + 5])
	var pf: int = 15 * c
	if adatta:
		pf = 2 * c + 2
		scala_danni = 0.34 if c > 1 else 0.24
	await m._leggi(["Difendete la Cripta: respingete tutte le ondate e sconfiggete ogni Nemico. Un Nemico che arriva su una casella con il rombo apre una breccia: perde 2 PF e la Cripta perde 1 di Resistenza. A 0, con un Nemico lì accanto, Veilkeep cade.",
		"Zone: le mura separano il campo di battaglia dalla Cripta, e i danni da una Zona all'altra si dimezzano. Fanno eccezione gli attacchi a distanza e gli Incantesimi del Gruppo dalle caselle numerate sulle mura. La Catapulta però mira proprio a quelle.",
		"Polarità: la linea azzurra che attraversa la porta è lo scudo magico. Finché è normale danneggia chi va verso ovest; se è invertita ferma la Fanteria che arriva da ovest e danneggia i condottieri. Le caselle rosse tolgono 3 PF, e la Fanteria non vi entra."])
	unita.append({"tipo": "nemico", "id": "demone", "cella": Vector2i(-9, -9), "pf": pf, "pfmax": pf, "sotto": true, "fuori": true})
	mazzi["demone"] = []
	var quanti: int = _meta() + (1 if adatta else 2)
	for k in quanti:
		unita.append({"tipo": "nemico", "id": "vestig", "cella": f["cerchi"][k], "pf": 1, "pfmax": 1, "lettera": "ABCDEF"[k]})
	elite_ids = ["demone"]
	linea = ["vestig", "demone"]
	if c >= 4 and not adatta:
		linea.append("frenesia")
	await _schiera("Scegliete una casella con il triangolo.")
	m.nota("Inizia il Combattimento: %d Vestigiali Terrificanti. Il Demone del Divinum (%d PF) è sotto il vetro e sale quando non restano Vestigiali. Obiettivo: sconfiggete il Boss." % [quanti, pf])

func _debolezze_corrotto(u: Dictionary, n: Dictionary, danni: int, divinum: bool, distanza: bool) -> int:
	var ch: Array = u["pg"]["chiavi"]
	match n["id"]:
		"vestig", "vestig2":
			if (distanza or divinum) and not adatta:
				m.nota("I Vestigiali resistono a Distanza e Incantesimo: 3 danni in meno.")
				return max(0, danni - 3)
		"demone", "demone2":
			if ch.has("Fuoco") or ch.has("Tuono"):
				danni += 3
				m.nota("Il Demone è debole a Fuoco e Tuono: 3 danni in più.")
			if divinum:
				danni = max(0, danni - 3)
				m.nota("Il Demone resiste al Divinum: 3 danni in meno.")
		"seme":
			if ch.has("Oscurità"):
				danni += 4
				m.nota("Il Seme è debole all'Oscurità: 4 danni in più.")
			if divinum:
				danni = max(0, danni - 4)
				m.nota("Il Seme resiste al Divinum: 4 danni in meno.")
	return danni

## Conseguenze immediate dei danni; il resto si risolve al prossimo punto sicuro (_dopo_corrotto).
func _colpito_corrotto(n: Dictionary, danni: int) -> void:
	if danni > 0 and str(n["id"]).begins_with("demone"):
		demone_mosso = true
	if int(n["pf"]) > 0:
		return
	m.nota("%s è sconfitto." % _nome(n))
	match n["id"]:
		"vestig":
			_metti_sotto(n)
		"vestig2":
			_metti_sotto(n)
			seme_perde.append(4)
		"demone":
			da_fase2 = null
			n["pf"] = 0
		"demone2":
			unita.erase(n)
			linea.erase("demone2")
			nemici_attivi.erase("demone2")
			seme_perde.append(20)
		"seme":
			unita.erase(n)

## Il Seme perde PF: lo si risolve prima di tutto il resto.
func _seme_perde(q: int, perche: String) -> void:
	for x in _di("seme"):
		x["pf"] = int(x["pf"]) - q
		m.nota("Il Seme del Vuoto perde %d PF (%s)." % [q, perche])
		if x["pf"] <= 0:
			unita.erase(x)
			m.nota("Il Seme del Vuoto è sconfitto.")
	m.aggiornato.emit()

func _dopo_corrotto() -> void:
	for giro in 8:
		if _finito() != null:
			return
		if not seme_perde.is_empty():
			var d: int = seme_perde.pop_front()
			_seme_perde(m.rng.randi_range(1, d), "D%d" % d)
			if d == 20 and not _di("seme").is_empty():
				m.nota("Voce 307")
				_spunta_vestigiali()
			continue
		if not su_trappola.is_empty():
			await _voce319(su_trappola.pop_front())
			continue
		if not fase_seme and _demone()[0]["pf"] <= 0:
			await _fase_seme()
			return
		var de := _demone()
		if not de.is_empty() and ((demone_mosso and not de[0].get("sotto", false)) or (de[0].get("sotto", false) and _vestig(true).is_empty())):
			demone_mosso = false
			await _mossa_demone(de[0])
			continue
		demone_mosso = false
		return

func _vuota_vicina(da: Vector2i) -> Vector2i:
	var best := da
	var bd := 99
	for x in nx:
		for y in ny:
			var c := Vector2i(x, y)
			if c != da and dentro(c) and a_cella(c) == null and not danger.has(c) and not Dati.FOGLIO207["trappole"].has(c) and dist(c, da) < bd:
				bd = dist(c, da)
				best = c
	return best

func _mossa_demone(x: Dictionary) -> void:
	var d6: int = m.rng.randi_range(1, 6)
	var c: Vector2i = Dati.FOGLIO207["macchine"][(d6 - 1) / 2]
	for u in unita.filter(func(k): return k != x and k["cella"] == c and not k.get("ko", false) and not k.get("fuori", false)):
		u["cella"] = _vuota_vicina(c)
		m.nota("%s viene spinto via." % _nome(u))
		if u["tipo"] == "pg":
			for k in 2:
				await _terrore(u["pg"])
	_metti_in(x, c)
	m.nota("Il Demone si sposta (D6: %d): colonna %d, riga %d." % [d6, c.x + 1, c.y + 1])
	m.aggiornato.emit()

func _spunta_vestigiali() -> void:
	var celle: Array = Dati.FOGLIO207["cerchi"].duplicate()
	celle.reverse()
	for x in _vestig(false):
		for c in celle:
			if a_cella(c) == null:
				x["pf"] = 1
				_metti_in(x, c)
				break
	m.nota("I Vestigiali risalgono dal vetro: %d in campo." % _vestig(true).size())
	m.aggiornato.emit()

func _voce319(u: Dictionary) -> void:
	if u.get("ko", false) or u.get("fuori", false) or not Dati.FOGLIO207["trappole"].has(u["cella"]):
		return
	m.nota("Voce 319")
	if m.s["segni"].has("Leva 5"):
		m.s["segni"].erase("Leva 5")
		m.nota("La trappola scatta ed esplode!")
		for x in unita.duplicate():
			if x.get("ko", false) or not Dati.FOGLIO207["trappole"].has(x["cella"]):
				continue
			if x["tipo"] == "pg":
				await _colpisci({"tipo": "ambiente", "nome": "Trappola", "cella": x["cella"]}, x, _danno6(8), 10, "Trappola")
			else:
				x["pf"] = int(x["pf"]) - 8
				m.nota("%s subisce 8 danni." % _nome(x))
				_colpito_corrotto(x, 8)
		return
	if u["tipo"] != "pg":
		return
	if await m.chiedi({"tipo": "scelta", "titolo": "Una piastra a pressione", "testo": "Sentite lo scatto inconfondibile di una piastra a pressione. La trappola non è attiva: %s può armarla, così esploderà sul prossimo che ci passa." % u["pg"]["nome"],
		"opzioni": [{"e": "Armare la trappola (AGI o INT, difficoltà 10, +2 dadi con Ingegneria, +1 con Vigilanza o Sopravvivenza: servono 2 successi, con meno di 4 subite 4 danni)"}, {"e": "Lasciarla stare"}], "attivo": u["pg"]["nome"]}) == 1:
		return
	var r: Dictionary = await _tira({"chi": u["pg"], "att": ["AGI", "INT"], "diff": 10, "bonus": [{"q": 2, "chiavi": ["Ingegneria"]}, {"q": 1, "chiavi": ["Vigilanza", "Sopravvivenza"]}], "soglia": 2, "titolo": "Armare la trappola: AGI o INT, difficoltà 10. Con 4 successi riesce senza danni, con 2 riesce ma subite 4 danni, altrimenti solo i danni.", "supporti": _supporti(u, false)})
	if r["succ"] >= 2:
		m.s["segni"].append("Leva 5")
		m.nota("La trappola è armata.")
	u["cella"] = _vuota_vicina(u["cella"])
	if r["succ"] < 4:
		_perde(u, _danno6(4))
	m.aggiornato.emit()

func _indaga_macchina(u: Dictionary) -> void:
	var i: int = Dati.FOGLIO207["macchine"].find(u["cella"])
	var r: Dictionary = await _tira({"chi": u["pg"], "att": ["INT"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Splendore", "Divinum", "Indagine", "Sapere"]}], "extra": 2 if m.s["segni"].has("8") else 0, "soglia": 2,
		"titolo": "Indagare la macchina: INT, difficoltà 10. Servono 4 successi; con 2 riesce ma costa 2 Terrore.", "supporti": _supporti(u, false)})
	if r["succ"] < 2:
		return
	if r["succ"] < 4:
		for k in 2:
			await _terrore(u["pg"])
	macchine_viste.append(i)
	m.nota("Voce %d" % [313, 318, 329][i])
	var t0 := "Vi avvicinate a una delle macchine che ronzano nell’angolo e capite che è il meccanismo di una botola, un varco che porta sotto il pavimento di vetro."
	if i == 1:
		schemi = 7 if m.s["segni"].has("9") else 4
		await m._leggi([t0, "È robustissimo, costruito per resistere a continui attacchi magici, soprattutto dal basso. Ora capite meglio i vostri nemici.", "Avete %d segnalini Riconoscere gli Schemi: durante un tiro potete spenderne uno per 2 dadi in più." % schemi])
		return
	intuito += 1
	await m._leggi([t0, ("Probabilmente è da qui che sono arrivati i Vestigiali corrotti, ed è un luogo dove non vorrebbero tornare." if i == 0 else "È fatto di brillanza e trattiene la corruzione della Scheggia, impedendole di salire. Ma i vostri nemici ne hanno già subito l’influsso.") + " Ora li capite meglio.", "La Difficoltà di tutti i Nemici di questo Combattimento cala di 2."])

func _attiva_corrotto(carta: String) -> void:
	if carta == "vestig" or carta == "vestig2":
		if _vestig(true).is_empty():
			await _carta_demone()
		else:
			await _carta_vestigiali()
	elif carta == "demone" or carta == "demone2":
		if _demone_sotto():
			await _carta_vestigiali()
		else:
			await _carta_demone()
	elif carta == "seme":
		await _carta_seme()
	elif carta == "frenesia":
		m.nota("Frenesia: il Boss si attiva di nuovo.")
		await _attiva_corrotto("seme" if fase_seme else "demone")
	m.aggiornato.emit()

func _carta_vestigiali() -> void:
	for x in _vestig(true):
		if in_piedi().is_empty() or _finito() != null:
			return
		if x.get("sotto", false):
			continue
		var t: Dictionary = _ordina(x["cella"], "vicino", in_piedi())[0]
		_muovi_nemico_gen(x, t["cella"], 4, false)
		await _dopo_corrotto()
		if nuovo_round or x.get("sotto", false) or in_piedi().is_empty() or _finito() != null:
			return
		t = _ordina(x["cella"], "vicino", in_piedi())[0]
		if dist(t["cella"], x["cella"]) <= 1:
			var prima: int = t["pg"]["pf"]
			await _colpisci(x, t, _danno6(2 + _meta()), _difficolta(x), "Scarica d'Energia")
			if not t.get("ko", false) and (not adatta or t["pg"]["pf"] < prima):
				await _terrore(t["pg"])

func _scatta_chiodi(x: Dictionary) -> void:
	for t in in_piedi().filter(func(u): return Dati.FOGLIO207["chiodi"].has(u["cella"])):
		await _colpisci({"tipo": "ambiente", "nome": "Trappole", "cella": t["cella"]}, t, _danno6(4), _difficolta(x), "Trappole")
		if not t.get("ko", false):
			await _terrore(t["pg"])

func _carta_demone() -> void:
	var a := _demone()
	if a.is_empty() or a[0].get("sotto", false) or in_piedi().is_empty() or int(a[0]["pf"]) <= 0:
		return
	var x: Dictionary = a[0]
	var id: String = x["id"]
	if mazzi[id].is_empty():
		mazzi[id] = ["A27", "A28"]
	var carta: String = mazzi[id].pop_at(m.rng.randi() % mazzi[id].size())
	m.nota("Il Demone rivela la carta di Attivazione %s." % carta)
	if carta == "A27":
		await _scatta_chiodi(x)
		_spunta_vestigiali()
		_metti_sotto(x)
		m.nota("Il Demone sparisce sotto il vetro.")
		return
	for t in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 1):
		await _colpisci(x, t, _danno6(4 + _meta()), _difficolta(x), "Fendente")
		if not t.get("ko", false):
			await _terrore(t["pg"])
			_spingi(t, _via_da(x["cella"], t["cella"]), 1)
	await _scatta_chiodi(x)

func _carta_seme() -> void:
	var a := _di("seme")
	if a.is_empty():
		return
	var d: int = m.rng.randi_range(1, 6 if adatta else 12)
	m.nota("Ondata di Divinum: il D%d dà %d, danni a tutto il Gruppo." % [6 if adatta else 12, d])
	for t in in_piedi():
		await _colpisci(a[0], t, d, _difficolta(a[0]), "Ondata di Divinum")
	_seme_perde(m.rng.randi_range(1, 20), "Luce Prosciugante")

func _fase_seme() -> void:
	fase_seme = true
	m.s["fase_seme"] = true
	m.nota("Voce 316")
	await m._leggi(["Il Demone cade morto, con un sangue nero come la pece che gli cola dalle ferite. Poco dopo un’altra essenza vitale comincia ad abbandonarne il corpo: il Divinum. Ma i nastri dorati di puro potere non scorrono verso di voi. Attraversano il vetro e cadono sul Seme del Vuoto, avvolgendolo come una rete delicata e tremolante…",
		"Mentre assorbe il Divinum, la Scheggia comincia a pulsare. All’improvviso schizza verso l’alto, manda in frantumi il vetro come una lastra di ghiaccio e resta sospesa al centro della sala. Fili di puro Vuoto raggiungono il corpo del Demone. Con orrore lo vedete sussultare come una marionetta: il Seme lo trascina di nuovo in vita, e altri Vestigiali irrompono da sotto il pavimento.",
		"Dovete affrontare ancora una volta i vostri nemici, e il Vuoto stesso. Nuovo obiettivo: sconfiggete il Boss, che ora è il Seme del Vuoto."])
	var c: int = m.n_pg()
	var d: Dictionary = _demone()[0]
	d["id"] = "demone2"
	d["pf"] = c + 3 if adatta else 5 * c + 10
	d["pfmax"] = d["pf"]
	mazzi["demone2"] = []
	for x in unita:
		if x.get("id", "") == "vestig":
			x["id"] = "vestig2"
			_metti_sotto(x)
	var pf: int = 20 + 2 * c if adatta else 99
	unita.append({"tipo": "nemico", "id": "seme", "cella": Dati.FOGLIO207["seme"], "pf": pf, "pfmax": pf})
	elite_ids = ["demone2", "seme"]
	linea = ["vestig2", "demone2", "seme"]
	if c >= 4 and not adatta:
		linea.append("frenesia")
	demone_mosso = false
	su_trappola = []
	seme_perde = []
	await _mossa_demone(d)
	nuovo_round = true
	m.nota("Comincia un nuovo Round.")


## ---------- Song of Luada, Foglio 9 «Blorc delle Cascate Ardenti Gemelle» ----------

func _prepara_blorc() -> void:
	blorc = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO209
	nx = 8
	ny = 7
	vuoti = []
	bordi = []
	chiuse = f["rocce"].duplicate()
	danger = {}
	for k in f["rosse"]:
		danger[k] = 2
	await _chiedi_versione("I Blorc delle Cascate Ardenti", "Capo dei Blorc con %d PF e Armatura %d" % [16 * c, _meta()])
	var pf: int = 16 * c
	if adatta:
		pf = 5 * c + 2 + 4 * maxi(0, c - 3)
		scala_danni = 0.4
	unita.append({"tipo": "nemico", "id": "capoblorc", "cella": f["cerchi"][5], "pf": pf, "pfmax": pf})
	mazzi["capoblorc"] = []
	for k in c:
		_nasce_blorc(f["cerchi"][k])
	elite_ids = ["capoblorc"]
	linea = ["blorc", "capoblorc", "influsso"]
	if c >= 4 and not adatta:
		linea.append("sprone")
	var centro: Vector2i = f["triangoli"][1 if m.s["segni"].has("J") else 0]
	celle_gruppo = []
	for x in nx:
		for y in ny:
			var k := Vector2i(x, y)
			if dentro(k) and dist(k, centro) <= 2 and a_cella(k) == null and not danger.has(k):
				celle_gruppo.append(k)
	await _schiera("Scegliete una casella entro 2 dal triangolo.")
	m.nota("Inizia il Combattimento: Capo dei Blorc (%d PF) e %d Blorc. Obiettivo: sconfiggete il Capo. Un Blorc colpito va a terra, e solo al secondo colpo è sconfitto." % [pf, c])

func _nasce_blorc(c: Vector2i) -> void:
	unita.append({"tipo": "nemico", "id": "blorc", "cella": c, "pf": 1, "pfmax": 1, "lettera": _lettera_libera("blorc")})

func _colpito_blorc(n: Dictionary) -> void:
	if int(n["pf"]) > 0:
		return
	if n.get("rovescio", false):
		unita.erase(n)
		m.nota("%s è sconfitto." % _nome(n))
	else:
		n["rovescio"] = true
		n["pf"] = 1
		m.nota("%s vacilla: il prossimo colpo lo sconfigge." % _nome(n))

## Luce del Sole: chi comincia l'Attivazione in un angolo illuminato.
func _scotta(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	m.nota("%s è nella Luce del Sole." % g["nome"])
	if g["pf"] * 2 <= g["pfmax"]:
		await m.effetto(g, "sunbleached", 1)
	else:
		_perde(u, 4)

func _attiva_blorc(carta: String) -> void:
	match carta:
		"blorc":
			await _carta_blorc()
		"capoblorc":
			await _carta_capo()
		"sprone":
			m.nota("Sprone: il Capo dei Blorc si attiva di nuovo.")
			await _carta_capo()
		"influsso":
			if not _di("blorc").is_empty():
				m.nota("Influsso del Seme del Vuoto: i Blorc si attivano di nuovo.")
				await _carta_blorc()
			else:
				var d: int = m.rng.randi_range(0, 5)
				for k in 6:
					var c: Vector2i = Dati.FOGLIO209["cerchi"][(d + k) % 6]
					if a_cella(c) == null and dentro(c):
						_nasce_blorc(c)
						m.nota("Influsso del Seme del Vuoto: spunta un nuovo Blorc.")
						break
	m.aggiornato.emit()

func _carta_blorc() -> void:
	for x in _di("blorc"):
		if in_piedi().is_empty():
			return
		var t: Dictionary = _ordina(x["cella"], "vicino", in_piedi())[0]
		_muovi_nemico_gen(x, t["cella"], 4, false)
		for v in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 1):
			await _colpisci(x, v, _danno6(2 + _meta()), 9, "Artigli Induriti")
		var vicini: Array = _ordina(x["cella"], "luna", in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 1))
		if not vicini.is_empty():
			var u: Dictionary = vicini[0]
			var qui: Vector2i = x["cella"]
			var la: Vector2i = u["cella"]
			var via := _via_da(la, qui)
			x["cella"] = la
			u["cella"] = qui
			m.nota("%s scavalca %s e lo scaraventa via." % [_nome(x), u["pg"]["nome"]])
			_spingi(u, via, 3)

func _carta_capo() -> void:
	var a := _di("capoblorc")
	if a.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = a[0]
	if mazzi["capoblorc"].is_empty():
		mazzi["capoblorc"] = ["A31", "A32", "A33"]
	var carta: String = mazzi["capoblorc"].pop_at(m.rng.randi() % mazzi["capoblorc"].size())
	m.nota("Il Capo dei Blorc rivela la carta di Attivazione %s." % carta)
	_spingi_intorno(x, 1)
	if carta == "A32":
		# la casella con più Personaggi accanto
		var meta: Vector2i = x["cella"]
		var quanti := -1
		for cx in nx:
			for cy in ny:
				var k := Vector2i(cx, cy)
				if dentro(k) and (a_cella(k) == null or k == x["cella"]):
					var n: int = in_piedi().filter(func(u): return dist(u["cella"], k) <= 1).size()
					if n > quanti or (n == quanti and dist(k, x["cella"]) < dist(meta, x["cella"])):
						quanti = n
						meta = k
		_vai_capo(x, meta, 9)
		for t in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 2):
			await _colpisci(x, t, _danno6(5 + _meta()), 9, "Schianto")
			if not t.get("ko", false):
				await _terrore(t["pg"])
		_spingi_intorno(x, 2)
		return
	var es: Array = Dati.FOGLIO209["esagoni"].duplicate()
	es.sort_custom(func(p, q): return dist(p, x["cella"]) < dist(q, x["cella"]))
	_vai_capo(x, es[0], 9)
	if Dati.FOGLIO209["sole"].has(x["cella"]):
		var cura: int = m.n_pg() * (1 if adatta else 2)
		x["pf"] = min(int(x["pfmax"]), int(x["pf"]) + cura)
		m.nota("Alla luce del sole la pelle del Capo si rimargina: recupera %d PF (%d)." % [cura, x["pf"]])
	if carta == "A31":
		for t in _ordina(x["cella"], "vicino", in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 4)):
			if dist(t["cella"], x["cella"]) > 1:
				_tira_verso(t, x["cella"], 2)
		for t in _ordina(x["cella"], "sole", in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 4)).slice(0, 2):
			await _colpisci(x, t, _danno6(3 + _meta()), 9, "Lancio Svogliato")
			if not t.get("ko", false):
				_spingi(t, _via_da(x["cella"], t["cella"]), 1)
	else:
		_muovi_nemico_gen(x, _ordina(x["cella"], "vicino", in_piedi())[0]["cella"], 7, false)
		for t in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 3):
			await _colpisci(x, t, _danno6(3 + _meta()), 9, "Ruggito")

func _spingi_intorno(x: Dictionary, n: int) -> void:
	for t in in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= 1):
		_spingi(t, _via_da(x["cella"], t["cella"]), n)

## Il Capo passa anche attraverso le caselle occupate e si ferma sulla casella libera più vicina alla meta.
func _vai_capo(x: Dictionary, meta: Vector2i, passi: int) -> void:
	var mosse := raggiungibili(x["cella"], passi, func(_k): return false)
	var campo := cammino(meta)
	var best: Vector2i = x["cella"]
	for c in mosse:
		if int(campo.get(c, 99)) < int(campo.get(best, 99)):
			best = c
	if best != x["cella"]:
		_sposta(x, best)

func _spezza_foglio(c: Vector2i) -> bool:
	var libere := 0
	var da := Vector2i.ZERO
	chiuse.append(c)
	for x in nx:
		for y in ny:
			if dentro(Vector2i(x, y)):
				libere += 1
				da = Vector2i(x, y)
	var rotto: bool = cammino(da).size() < libere
	chiuse.erase(c)
	return rotto

func _voce9(u: Dictionary) -> void:
	var g: Dictionary = u["pg"]
	var v: int = Dati.FOGLIO209["voci"][u["cella"]]
	m.nota("Voce %d" % v)
	if v == 488:
		voci9.append(u["cella"])
		await m._leggi(["Quando inciampate in una pozza rossa fra le rocce, all’inizio non capite che cosa sia. Poi notate la suola di uno stivale strappato, frammenti di maglia che luccicano nel cremisi e un simbolo piegato degli Scudi della Luna. Qualunque cosa abbia segnato il destino di quel poveretto ha risparmiato la sua arma, ancora intatta fra le pietre."])
		await _terrore(g)
		await _terrore(g)
		await m._passi([{"oggetto_unico": "Antica Ascia Lunga"}])
		return
	if v == 493:
		voci9.append(u["cella"])
		await m._leggi(["Trovate uno zaino strappato, con il contenuto sparso tutt’intorno. Sorridete riconoscendo il luccichio familiare dei brill."])
		await m._passi([{"brill": 3}])
		return
	await m._leggi(["Un corno d’ottone intatto riposa fra le rovine di un’antica torre di guardia. Quando ci soffiate dentro ruggisce come un tuono, e l’eco corre fra le rocce. Alcune cominciano a sgretolarsi e a cadere!"])
	var r: Dictionary = await _tira({"chi": g, "att": ["FOR", "CAR"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Intrattenitore", "Atletica"]}], "soglia": 2, "titolo": "Suonare il corno: FOR o CAR, difficoltà 9, servono 2 successi.", "supporti": _supporti(u, false)})
	if r["succ"] < 2:
		voci9.append(u["cella"])
		m.nota("Il corno si incrina: non suonerà più.")
		return
	var q: int = 4 if adatta else 8
	var usate9 := []
	for k in 2:
		var celle := []
		for x in nx:
			for y in ny:
				var c := Vector2i(x, y)
				if usate9.has(c) or not dentro(c) or not DIR.any(func(d): return chiuse.has(c + d)):
					continue
				if a_cella(c) != null or not _spezza_foglio(c):
					celle.append(c)
		if celle.is_empty() or _finito() != null:
			return
		var i: int = await m.chiedi({"tipo": "casella", "titolo": "Masso %d di 2" % (k + 1), "testo": "Toccate una casella accanto a una roccia. Se è vuota il masso la blocca; se c'è qualcuno, perde %d PF." % q,
			"opzioni": celle.map(func(c): return {"e": "Colonna %d, riga %d" % [c.x + 1, c.y + 1], "cella": c}), "attivo": g["nome"]})
		var c2: Vector2i = celle[i]
		usate9.append(c2)
		var trovati: Array = unita.filter(func(k): return k["cella"] == c2 and not k.get("ko", false) and not k.get("fuori", false))
		var chi: Dictionary = trovati[0] if not trovati.is_empty() else {}
		if chi.is_empty():
			chiuse.append(c2)
			danger.erase(c2)
			m.nota("Un masso blocca la colonna %d, riga %d." % [c2.x + 1, c2.y + 1])
		elif chi["tipo"] == "pg":
			_perde(chi, q)
		else:
			chi["pf"] = int(chi["pf"]) - q
			m.nota("Un masso colpisce %s: %d PF in meno." % [_nome(chi), q])
			if chi["id"] == "blorc":
				_colpito_blorc(chi)
			elif chi["pf"] <= 0:
				unita.erase(chi)
				m.nota("%s è sconfitto." % _nome(chi))
		m.aggiornato.emit()

## ---------- SoL Fogli 11 e 12, «Veilkeep sotto assedio» ----------

const ELITE11 := {"A": "campione", "B": "gigante", "C": "arcimago", "D": "tiratore"}

func _prepara_assedio() -> void:
	assedio = true
	var c: int = m.n_pg()
	var f: Dictionary = Dati.FOGLIO211
	nx = 17
	ny = 8
	vuoti = []
	bordi = f["bordi"].duplicate()
	chiuse = f["chiuse"].duplicate()
	danger = {}
	for k in f["rosse"]:
		danger[k] = 3
	await _chiedi_versione("Veilkeep sotto assedio", "tre condottieri da %d a %d PF e %d ondate di %d Fanti con Armatura %d" % [5 * c + 30 if 5 * c + 30 < 16 * c else 16 * c, 25 * c, _meta() + 2, c + 1, _meta() + 5])
	scala_danni = 0.34 if c > 1 else 0.24
	cripta = 8
	rinforzi_n = _meta() + (1 if adatta else 2)
	polarita = "normale"
	var sacca: Array = m.s.get("sacca6", [])
	if sacca.has("barricate"):
		chiuse.append_array(f["triangoli"])
		m.nota("Le barricate bloccano tre spazi del campo di battaglia.")
	if sacca.has("scale"):
		var mura: Array = [Vector2i(6, 0), Vector2i(6, 1), Vector2i(15, 0), Vector2i(16, 2)]
		var tutte: bool = await m.chiedi({"tipo": "scelta", "titolo": "Le macerie", "testo": "Quali spazi pericolosi avete sgombrato? La Fanteria non attraversa le macerie: finché restano, la strada più breve verso la Cripta, a sud, le è chiusa.",
			"opzioni": [{"e": "Solo le scale delle mura e i passaggi interni: la strada a sud resta ingombra"}, {"e": "Tutte le macerie, anche quelle in mezzo al cortile"}]}) == 1
		sgombre11 = f["rosse"].duplicate() if tutte else mura
		for k in sgombre11:
			danger.erase(k)
		m.nota("Macerie sgombrate: %d spazi non sono più pericolosi." % sgombre11.size())
	if sacca.has("imboscate"):
		trappole11.append_array(f["imboscate"])
		m.nota("Trappole davanti alla porta: chi vi entra perde 3 PF.")
	if sacca.has("scudo"):
		polarita = "inversa"
		m.nota("La polarità dello scudo è invertita: ora ostacola chi arriva da ovest.")
	if sacca.has("passaggio"):
		scorciatoia = true
		m.nota("Il passaggio segreto fra la corte e l'esterno è libero.")
	elite_ids = []
	var posto := {"campione": 1, "gigante": 0, "arcimago": 2, "tiratore": 3}
	var pf_st := {"campione": 16 * c, "gigante": 25 * c, "arcimago": 5 * c + 30, "tiratore": 16 * c}
	for x in ["A", "B", "C", "D"]:
		var id: String = ELITE11[x]
		if m.s["segni"].has(x):
			alleato11 = "all_" + id
		else:
			var pf: int = pf_st[id]
			if adatta:
				pf = 2 * c + (3 if id == "gigante" else 1)
			unita.append({"tipo": "nemico", "id": id, "cella": f["pentagoni"][posto[id]], "pf": pf, "pfmax": pf})
			mazzi[id] = []
			elite_ids.append(id)

	for k in c + (0 if adatta else 1):
		_nasce_fante(f["pentagoni"][1 if k < 2 else (3 if k < 4 else [1, 3][k % 2])])
	linea = ([alleato11] if alleato11 != "" else []) + ["catapulta", "fante"] + elite_ids
	if c >= 4 and not adatta:
		linea.append("raduno11")
	if sacca.has("difensori"):
		linea.append("salva11")
	celle_gruppo = _attorno_cripta()
	await _schiera("Scegliete una casella accanto alla Cripta.")
	if alleato11 != "":
		var lib: Array = _attorno_cripta().filter(func(k): return a_cella(k) == null)
		unita.append({"tipo": "minatore", "alleato": alleato11, "nome": Dati.NEMICI[alleato11]["nome"], "lettera": "A", "cella": lib[0], "pf": 1, "pfmax": 1})
		m.nota("%s combatte al vostro fianco." % Dati.NEMICI[alleato11]["nome"])
	if sacca.has("trappole"):
		for k in 3:
			var celle: Array = _celle(func(x): return a_cella(x) == null and not trappole11.has(x) and f["rombi"].any(func(r): return dist(r, x) <= 1))
			var i: int = await m.chiedi({"tipo": "casella", "titolo": "Trappola %d di 3" % (k + 1), "testo": "Avete preparato trappole vicino alla Cripta. Scegliete una casella: chi vi entra perde 3 PF e la trappola scatta.", "opzioni": celle.map(_op_cella)})
			trappole11.append(celle[i])
			m.aggiornato.emit()
	if sacca.has("difensori"):
		var sin: Array = _celle(func(x): return x.x <= 8)
		var j: int = await m.chiedi({"tipo": "casella", "titolo": "I difensori sulle mura", "testo": "Dove mireranno gli arcieri? La Salva Alleata colpisce la casella e quelle accanto, alleati compresi. Dopo ogni salva potrete spostare il bersaglio.", "opzioni": sin.map(_op_cella)})
		gettone = sin[j]
	m.nota("Comincia l'assedio. Difendete la Cripta (Resistenza %d): respingete tutte le ondate (rinforzi: %d) e sconfiggete tutti i Nemici. Se la Resistenza arriva a 0 con un Nemico alla Cripta, Veilkeep cade." % [cripta, rinforzi_n])
	m.aggiornato.emit()

func _op_cella(x: Vector2i) -> Dictionary:
	return {"e": "Colonna %d, riga %d" % [x.x + 1, x.y + 1], "cella": x}

func _celle(filtro: Callable) -> Array:
	var out := []
	for x in nx:
		for y in ny:
			var k := Vector2i(x, y)
			if dentro(k) and filtro.call(k):
				out.append(k)
	return out

func _attorno_cripta() -> Array:
	return _celle(func(k): return not danger.has(k) and Dati.FOGLIO211["cripta"].any(func(v): return dist(v, k) == 1))

func _nasce_fante(centro: Vector2i) -> void:
	var campo := cammino(centro)
	var best: Variant = null
	for k in campo:
		if a_cella(k) == null and not danger.has(k) and k.x <= 5 and (best == null or campo[k] < campo[best]):
			best = k
	var let := _lettera_libera("fante")
	if best != null and let != "":
		unita.append({"tipo": "nemico", "id": "fante", "cella": best, "pf": 1, "pfmax": 1, "lettera": let})

## Zone: «Campo di battaglia» fuori dalle mura e «Cripta» dentro. Da una all'altra i danni si dimezzano.
func _zona11(c: Vector2i) -> int:
	return 0 if c.x <= 4 or (c.x == 5 and c.y >= 2 and c.y <= 5) else 1

func _campione_vicino(c: Vector2i) -> bool:
	return _di("campione").any(func(u): return dist(u["cella"], c) <= 2)

## Resistenza a zero e almeno un Nemico entro 1 casella da un rombo: la Cripta è violata.
func _cripta_violata() -> bool:
	return cripta <= 0 and nemici().any(func(n): return Dati.FOGLIO211["rombi"].any(func(r): return dist(r, n["cella"]) <= 1))

func _danno_cripta(q: int, perche: String) -> void:
	cripta = maxi(0, cripta - q)
	m.nota("%s: la Cripta scende a %d di Resistenza." % [perche, cripta])
	m.aggiornato.emit()

func _rinforzi11() -> void:
	if rinforzi_n <= 0 or _di("fante").size() > _meta():
		return
	rinforzi_n -= 1
	m.nota("Arriva una nuova ondata di Fanteria! Rinforzi rimasti: %d." % rinforzi_n)
	for k in m.n_pg() + (0 if adatta else 1):
		_nasce_fante(Dati.FOGLIO211["pentagoni"][3 if k % 2 == 0 else 1])
	m.aggiornato.emit()
	if rinforzi_n <= _meta() and not adatta:
		for x in _di("fante"):
			_verso_rombo(x, 4, 8)

## Muove un Nemico verso la casella libera più vicina fra le mete. Non attraversa il Gruppo né i Nemici sulla Linea della Polarità.
func _marcia(x: Dictionary, mete: Array, passi: int) -> void:
	if mete.is_empty() or mete.has(x["cella"]):
		return
	var fante: bool = x["id"] == "fante" or drago
	var vieta := func(k: Vector2i) -> bool: return not dentro(k) or (fante and danger.has(k))
	var campo := {}
	var coda := []
	for t in mete:
		campo[t] = 0
		coda.append(t)
	while not coda.is_empty():
		var q: Vector2i = coda.pop_front()
		for v in DIR:
			var z: Vector2i = q + v
			if not vieta.call(z) and not campo.has(z) and not _bordo(q, z):
				campo[z] = campo[q] + 1
				coda.append(z)
	var da := {x["cella"]: 0}
	var prima := {}
	coda = [x["cella"]]
	while not coda.is_empty():
		var q2: Vector2i = coda.pop_front()
		if da[q2] >= passi:
			continue
		if fante and q2 != x["cella"] and q2.x == 7 and prima[q2].x == (6 if polarita == "inversa" else 8) and polarita != "":
			continue   # lo scudo ferma i Gregari
		for v in DIR:
			var z2: Vector2i = q2 + v
			if vieta.call(z2) or da.has(z2) or _bordo(q2, z2):
				continue
			var chi: Variant = a_cella(z2)
			if chi is Dictionary and (chi["tipo"] == "pg" or chi["tipo"] == "minatore" or (assedio and z2.x == 7)):
				continue
			da[z2] = da[q2] + 1
			prima[z2] = q2
			coda.append(z2)
	var best: Vector2i = x["cella"]
	for k in da:
		if a_cella(k) != null or not campo.has(k):
			continue
		if int(campo[k]) < int(campo.get(best, 999)) or (int(campo[k]) == int(campo.get(best, 999)) and best != x["cella"] and da[k] < da[best]):
			best = k
	if best == x["cella"]:
		return
	var via := [best]
	while prima.has(via[0]) and prima[via[0]] != x["cella"]:
		via.push_front(prima[via[0]])
	var prec: Vector2i = x["cella"]
	for k in via:
		if trappole11.has(k):
			trappole11.erase(k)
			_nemico_perde(x, 3, "fa scattare una trappola")
		if danger.has(k) and unita.has(x):
			_nemico_perde(x, int(danger[k]), "attraversa le macerie")
		if not fante and unita.has(x) and k.x == 7 and polarita != "" and prec.x == (6 if polarita == "inversa" else 8):
			_nemico_perde(x, _danno6(5), "attraversa lo scudo magico")
		if not unita.has(x):
			return
		prec = k
	_sposta(x, best)

func _nemico_perde(x: Dictionary, q: int, perche: String) -> void:
	x["pf"] = int(x["pf"]) - q
	m.nota("%s %s e perde %d PF." % [_nome(x), perche, q])
	if int(x["pf"]) <= 0:
		unita.erase(x)
		m.nota("%s è sconfitto." % _nome(x))
	m.aggiornato.emit()

## Verso il rombo libero più vicino; se sono tutti occupati, verso il membro del Gruppo più vicino.
func _verso_rombo(x: Dictionary, passi: int, passi_pg: int) -> void:
	if Dati.FOGLIO211["rombi"].has(x["cella"]):
		return
	var liberi: Array = Dati.FOGLIO211["rombi"].filter(func(r): return a_cella(r) == null)
	if not liberi.is_empty():
		_marcia(x, liberi, passi)
	elif not in_piedi().is_empty():
		_verso_pg(x, _ordina(x["cella"], "vicino", in_piedi())[0], passi_pg)

func _verso_pg(x: Dictionary, t: Dictionary, passi: int) -> void:
	if dist(x["cella"], t["cella"]) > 1:
		_marcia(x, DIR.map(func(v): return t["cella"] + v).filter(func(k): return dentro(k) and not _bordo(k, t["cella"]) and (a_cella(k) == null or a_cella(k) == x)), passi)

## Breccia: un Nemico su un rombo perde 2 PF e la Cripta perde 1 di Resistenza.
func _breccia(x: Dictionary) -> void:
	if unita.has(x) and Dati.FOGLIO211["rombi"].has(x["cella"]):
		_danno_cripta(1, "%s apre una breccia" % _nome(x))
		_nemico_perde(x, 2, "si logora nell'assalto")

func _copertura11(x: Dictionary, t: Dictionary, passi: int) -> void:
	_marcia(x, _celle(func(k): return (a_cella(k) == null or k == x["cella"]) and coperto(k, t["cella"])), passi)

func _attiva_assedio(carta: String) -> void:
	if carta == "catapulta":
		await _catapulta()
	elif carta == "fante" or carta == "raduno11":
		if carta == "raduno11":
			m.nota("Raduno: la Fanteria Pesante si attiva di nuovo.")
		for x in _di("fante"):
			if in_piedi().is_empty() or _cripta_violata():
				return
			if unita.has(x):
				await _carta_fante(x)
	elif carta == "salva11":
		await _salva_alleata()
	elif carta.begins_with("all_"):
		await _turno_alleato()
	else:
		await _carta_elite11(carta)
	m.aggiornato.emit()

func _catapulta() -> void:
	var cerchi: Array = Dati.FOGLIO211["cerchi"]
	var d := 0
	while true:
		d = m.rng.randi_range(1, 6)
		if d == 6 or not colpite11.has(cerchi[d - 1]):
			break
	m.nota("La Catapulta lancia: D6 %d." % d)
	if d == 6:
		m.nota("Voce 736")
		if polarita == "inversa":
			await m._leggi(["Un proiettile della catapulta vola sopra le mura, dritto verso la Cripta. Lo scudo assorbe l’impatto, poi si dissolve."])
			polarita = ""
		elif polarita == "normale":
			await m._leggi(["Un proiettile della catapulta vola sopra le mura, dritto verso la Cripta. Lo scudo lo lascia passare: colpisce il bersaglio e distrugge le rune che lo generano."])
			polarita = ""
			_danno_cripta(1, "Il proiettile colpisce")
		else:
			await m._leggi(["Un proiettile della catapulta vola sopra le mura e colpisce la Cripta in pieno."])
			_danno_cripta(1, "Il proiettile colpisce")
		return
	var c: Vector2i = cerchi[d - 1]
	colpite11.append(c)
	ultimo = {"da": Vector2i(0, 3), "a": c, "divinum": false, "t": Time.get_ticks_msec()}
	if chiuse.has(c):
		chiuse.erase(c)
		m.nota("Il masso sbriciola le rocce accanto alla porta: si apre un nuovo passaggio.")
	else:
		m.nota("Il masso si schianta sulle mura (numero %d)." % d)
	var chi: Variant = a_cella(c)
	if chi is Dictionary:
		if chi["tipo"] == "pg":
			await _colpisci({"tipo": "ambiente", "nome": "Catapulta", "cella": c}, chi, _danno6(5), 12, "Catapulta")
		elif chi["tipo"] == "nemico":
			_nemico_perde(chi, 5, "è travolto dal masso")

func _carta_fante(x: Dictionary) -> void:
	_verso_rombo(x, 8, 8)
	_breccia(x)
	if not unita.has(x) or in_piedi().is_empty():
		return
	var t: Dictionary = _ordina(x["cella"], "vicino", in_piedi())[0]
	if dist(t["cella"], x["cella"]) > 2:
		return
	var diff: int = 8 + (2 if _campione_vicino(x["cella"]) else 0)
	if adatta:
		await _colpisci(x, t, _danno6(5 + _meta()), diff, "Colpo di Picca di %s" % _nome(x))
		return
	await _colpisci(x, t, 5 + _meta(), diff, "Colpo di Picca di %s" % _nome(x))
	if not t.get("ko", false):
		await _colpisci(x, t, 2 + _meta(), diff, "Secondo colpo di %s" % _nome(x))

func _carta_elite11(id: String, seconda := false) -> void:
	var a := _di(id)
	if a.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = a[0]
	if mazzi[id].is_empty():
		mazzi[id] = {"campione": ["A35", "A36"], "gigante": ["A37", "A38"], "arcimago": ["A39", "A40"], "tiratore": ["A41", "A42"]}[id].duplicate()
	var carta: String = mazzi[id].pop_at(m.rng.randi() % mazzi[id].size())
	ultima_carta[id] = carta
	m.nota("%s rivela la carta di Attivazione %s." % [_nome(x), carta])
	var qui := func() -> Vector2i: return x["cella"]
	var entro := func(r: int) -> Array: return in_piedi().filter(func(u): return dist(u["cella"], x["cella"]) <= r)
	match carta:
		"A35":
			_verso_pg(x, _ordina(qui.call(), "luna", in_piedi())[0], 8)
			if unita.has(x) and not entro.call(1).is_empty():
				var t: Dictionary = _ordina(qui.call(), "sole", entro.call(1))[0]
				await _colpisci(x, t, _danno6(6 + (2 if t["pg"]["chiavi"].has("Demoniaco") else 0)), 10, "Fendente del Veterano")
			var fanti: Array = _di("fante").filter(func(u): return dist(u["cella"], x["cella"]) <= 4)
			if unita.has(x) and not fanti.is_empty():
				fanti.sort_custom(func(p, q): return dist(p["cella"], x["cella"]) < dist(q["cella"], x["cella"]))
				if dist(fanti[0]["cella"], x["cella"]) > 1:
					_marcia(x, DIR.map(func(v): return fanti[0]["cella"] + v).filter(func(k): return dentro(k) and a_cella(k) == null), 3)
		"A36":
			for t in entro.call(1):
				await _colpisci(x, t, _danno6(5), 10, "Posizione Offensiva")
				if not t.get("ko", false):
					_spingi(t, _via_da(x["cella"], t["cella"]), 1)
			_verso_rombo(x, 8, 0)
			_breccia(x)
			if unita.has(x):
				for u in _di("fante"):
					if dist(u["cella"], x["cella"]) > 4:
						_marcia(u, _celle(func(k): return dist(k, x["cella"]) <= 2 and a_cella(k) == null and not danger.has(k)), 4)
		"A37", "A38":
			_verso_pg(x, _ordina(qui.call(), "vicino", in_piedi())[0], 6)
			if unita.has(x):
				if carta == "A37":
					if entro.call(1).is_empty():
						if not seconda:
							m.nota("Furia: il Gigante Marcio non ha bersagli e rivela un'altra carta.")
							await _carta_elite11(id, true)
							return
					for t in entro.call(1):
						await _colpisci(x, t, _danno6(8), 10, "Fendente Brutale")
				else:
					for t in entro.call(3):
						if not t["pg"].get("marciume", false):
							await _colpisci(x, t, _danno6(7), 10, "Spore Velenose")
							for k in (1 if adatta else 2):
								if not t.get("ko", false):
									await _terrore(t["pg"])
			if unita.has(x) and in_piedi().any(func(u): return u["pg"].get("marciume", false) and dist(u["cella"], x["cella"]) <= 2):
				x["pf"] = mini(int(x["pfmax"]), int(x["pf"]) + (2 if adatta else 5))
				m.nota("Il Gigante Marcio assorbe il Marciume Fioco e recupera PF (%d)." % x["pf"])
		"A39":
			for t in _ordina(qui.call(), "luna", in_piedi()).slice(0, 2):
				await _colpisci(x, t, _danno6(8 + _meta()), 10, "Dardi di Ghiaccio")
			if in_piedi().any(func(u): return _zona11(u["cella"]) == _zona11(x["cella"])):
				_copertura11(x, _ordina(qui.call(), "vicino", in_piedi())[0], 8)
		"A40":
			if polarita == "":
				_danno_cripta(1, "Il Dardo Perforamura colpisce")
			else:
				polarita = ""
				m.nota("L'Arcimago disintegra lo scudo magico: la Polarità è spenta.")
		"A41":
			var lont: Array = in_piedi()
			lont.sort_custom(func(p, q): return dist(p["cella"], x["cella"]) > dist(q["cella"], x["cella"]))
			await _colpisci(x, lont[0], _danno6(12), 10, "Tiro Incredibile")
			_verso_rombo(x, 10, 0)
			_breccia(x)
			if unita.has(x) and not in_piedi().is_empty():
				_copertura11(x, _ordina(qui.call(), "vicino", in_piedi())[0], 12)
		"A42":
			var b: Dictionary = _ordina(qui.call(), "luna", in_piedi())[0]
			var centro: Vector2i = b["cella"]
			for t in in_piedi().filter(func(u): return cheb(u["cella"], centro) <= 1):
				await _colpisci(x, t, _danno6((6 if t == b else 3) + _meta()), 10, "Pioggia di Frecce")
			if not in_piedi().is_empty():
				_copertura11(x, _ordina(qui.call(), "vicino", in_piedi())[0], 10)

func _salva_alleata() -> void:
	var c: Vector2i = gettone
	m.nota("Salva Alleata: gli arcieri colpiscono la casella segnata e quelle accanto.")
	ultimo = {"da": Vector2i(8, 1), "a": c, "divinum": false, "t": Time.get_ticks_msec()}
	for n in nemici().filter(func(u): return dist(u["cella"], c) <= 1):
		_nemico_perde(n, maxi(1, 5 - maxi(0, _armatura(n) - 5)), "è trafitto dalle frecce")
	for t in in_piedi().filter(func(u): return dist(u["cella"], c) <= 1):
		await _colpisci({"tipo": "ambiente", "nome": "Salva Alleata", "cella": c}, t, _danno6(5), 10, "Salva Alleata")
	if in_piedi().is_empty() or _finito() != null:
		return
	var capo: Dictionary = in_piedi()[0]
	for u in in_piedi():
		if int(u["pg"]["att"]["CAR"]) > int(capo["pg"]["att"]["CAR"]):
			capo = u
	var celle: Array = _celle(func(k): return dist(k, c) <= 6)
	var i: int = await m.chiedi({"tipo": "casella", "titolo": "Salva Alleata", "testo": "%s guida gli arcieri: dove mireranno al prossimo Round? Fino a 6 caselle di distanza." % capo["pg"]["nome"], "opzioni": celle.map(_op_cella), "attivo": capo["pg"]["nome"]})
	gettone = celle[i]

func _dadi11(n: int, diff: int) -> int:
	var succ := 0
	for k in n:
		var v: int = m.rng.randi_range(1, 12)
		if v >= diff:
			succ += 2 if v == 12 else 1
	return succ

## L'alleato si attiva una volta per Round con l'Azione della sua carta Compagno. I Nemici non lo prendono di mira.
func _turno_alleato() -> void:
	var al: Array = unita.filter(func(u): return u.has("alleato"))
	if al.is_empty():
		return
	var x: Dictionary = al[0]
	if alleato11 == "all_campione":
		guida11 = _dadi11(5, 10)
		m.nota("Guida Illuminata: il Campione alleato offre %d dadi al Gruppo." % guida11)
		return
	var bers: Array = nemici()
	if alleato11 == "all_gigante":
		if bers.is_empty():
			return
		bers.sort_custom(func(p, q): return dist(p["cella"], x["cella"]) < dist(q["cella"], x["cella"]))
		var campo := cammino(bers[0]["cella"])
		var mosse := raggiungibili(x["cella"], 6, func(k): return k["tipo"] == "nemico")
		var best: Vector2i = x["cella"]
		for k in mosse:
			if int(campo.get(k, 99)) < int(campo.get(best, 99)):
				best = k
		if best != x["cella"]:
			_sposta(x, best)
		bers = nemici().filter(func(n): return dist(n["cella"], x["cella"]) == 1)
	else:
		bers = bers.filter(func(n): return dist(n["cella"], x["cella"]) >= 2)
	if bers.is_empty():
		m.nota("%s non ha bersagli a portata." % x["nome"])
		return
	for giro in (2 if alleato11 == "all_arcimago" else 1):
		bers = bers.filter(func(n): return unita.has(n))
		if bers.is_empty():
			return
		var i := 0
		if bers.size() > 1:
			i = await m.chiedi({"tipo": "casella", "titolo": x["nome"], "testo": "Quale Nemico colpisce il vostro alleato?", "opzioni": bers.map(func(n): return {"e": _nome(n), "cella": n["cella"]})})
		var n: Dictionary = bers[i]
		bers.remove_at(i)
		var succ := _dadi11(6 if alleato11 == "all_gigante" else 5, _difficolta(n) if alleato11 == "all_gigante" else 10)
		if succ < 1:
			m.nota("%s manca %s." % [x["nome"], _nome(n)])
			continue
		if alleato11 == "all_arcimago":
			_alleato_colpisce(x, n, int(ceil(m.rng.randi_range(1, 20) / 2.0)), 3)
		elif alleato11 == "all_gigante":
			_alleato_colpisce(x, n, succ + 3, 0)
			for k in nemici().filter(func(u): return u != n and dist(u["cella"], x["cella"]) <= 1):
				_alleato_colpisce(x, k, succ, 0)
		else:
			var centro: Vector2i = n["cella"]
			_alleato_colpisce(x, n, succ, 0)
			for k in nemici().filter(func(u): return u != n and dist(u["cella"], centro) <= 2).slice(0, int(ceil(m.rng.randi_range(1, 6) / 2.0))):
				_alleato_colpisce(x, k, 2, 0)

func _alleato_colpisce(x: Dictionary, n: Dictionary, q: int, ignora: int) -> void:
	q = maxi(0, q - maxi(0, _armatura(n) - ignora))
	if _zona11(x["cella"]) != _zona11(n["cella"]):
		q = q / 2
	ultimo = {"da": x["cella"], "a": n["cella"], "divinum": alleato11 == "all_arcimago", "t": Time.get_ticks_msec() + registro.size()}
	registro.append({"chi": x["nome"], "colpo": n["cella"], "da": x["cella"]})
	if q <= 0:
		m.nota("%s colpisce %s, ma non lo ferisce." % [x["nome"], _nome(n)])
	else:
		_nemico_perde(n, q, "è colpito da: %s," % x["nome"])

## Voci 726, 727 e 729: il passaggio segreto. Restituisce true se l'Attivazione finisce.
func _cunicolo11(u: Dictionary) -> bool:
	var g: Dictionary = u["pg"]
	var qui: Vector2i = u["cella"]
	var altra: Vector2i = Dati.FOGLIO211["cunicoli"][1 if qui == Dati.FOGLIO211["cunicoli"][0] else 0]
	if not scorciatoia:
		await m._leggi(["Nella corte c’è l’ingresso ben nascosto di una galleria segreta, che un tempo portava oltre le mura." if qui.x > 8 else "Ben nascosta fra le rocce e la vegetazione c’è l’uscita di una galleria segreta. Deve portare da qualche parte dentro le mura della fortezza."])
		var r: Dictionary = await _tira({"chi": g, "att": ["FOR"], "diff": 10, "bonus": [{"q": 2, "chiavi": ["Luce"]}, {"q": 2, "chiavi": ["Orientamento"]}, {"q": 1, "chiavi": ["Atletica", "Tempra"]}], "soglia": 4,
			"titolo": "Sgombrare la galleria: FOR, difficoltà 10. Con 6 successi il passaggio è aperto, con 4 costa 2 Terrore; altrimenti 2 Terrore e basta.", "supporti": _supporti(u, false)})
		if r["succ"] < 6:
			await _terrore(g)
			await _terrore(g)
		if r["succ"] < 4:
			return false
		scorciatoia = true
		m.nota("Il passaggio segreto è aperto.")
	await m._leggi(["Attraverso questa lunga galleria buia si passa da una parte all’altra delle mura senza essere visti, e si può colpire chiunque di sorpresa. Ma attraversarla non sarà facile."])
	if await m.chiedi({"tipo": "scelta", "titolo": "Il passaggio segreto", "testo": "Attraversarlo costa 2 Terrore.", "opzioni": [{"e": "Entrate nel passaggio (AGI o INT, difficoltà 8)"}, {"e": "Restate qui"}], "attivo": g["nome"]}) == 1:
		return false
	var r2: Dictionary = await _tira({"chi": g, "att": ["AGI", "INT"], "diff": 8, "bonus": [{"q": 3, "chiavi": ["Luce"]}, {"q": 1, "chiavi": ["Tempra", "Vigilanza"]}, {"q": -1, "chiavi": ["Oscurità"]}], "soglia": 1,
		"titolo": "Il passaggio segreto: AGI o INT, difficoltà 8. Con 3 successi passate, con 1 passate ma l'Attivazione finisce.", "supporti": _supporti(u, false)})
	await _terrore(g)
	await _terrore(g)
	if r2["succ"] < 1:
		return false
	var chi: Variant = a_cella(altra)
	if chi is Dictionary:
		var campo := cammino(altra)
		var best: Variant = null
		for k in campo:
			if a_cella(k) == null and (best == null or campo[k] < campo[best]):
				best = k
		chi["cella"] = best
	registro.append({"chi": _nome(u), "da": qui, "a": altra})
	u["cella"] = altra
	m.nota("%s sbuca dall'altra parte delle mura." % g["nome"])
	m.aggiornato.emit()
	return int(r2["succ"]) < 3

## ---------- SoL Fogli 15-18, il rituale di Makrash (Atto 7) ----------
## Fogli 15 e 16 (scheda 215): fermare il rituale. Fogli 17 e 18 (scheda 217, `difesa`): portarlo a termine.

## Le due distanze della Zona del Dracolich: dentro si è tutti vicini, da fuori non si colpisce.
static func _dist7(a: Vector2i, b: Vector2i) -> int:
	if a == b:
		return 0
	if a.x < 100 or b.x < 100:
		return 99
	if a.x == 105 or b.x == 105:
		return 1 if mini(a.x, b.x) >= 103 else 2
	return 1

func _f7() -> Dictionary:
	return Dati.FOGLIO217 if difesa else Dati.FOGLIO215

## Nella versione adattata PF e danni del Dracolich sono in proporzione.
func _pro7(q: int) -> int:
	return maxi(1, int(ceil(q * 0.2))) if adatta else q

func etichette7() -> Array:
	if unita.is_empty():
		return []
	if difesa:
		var out := [["Rinascita: %d/10" % rinascita, "e0b040"], ["Esilio: %d" % esilio, "c0604a"], ["Drago: %d PF" % pf_drago, "8fb0d8"], ["Adepti: %d" % adepti.size(), "6aa86a"]]
		out.append(["Eroi: %d PF, feriti %d" % [maxi(0, pf_squadra), feriti7.size()] if not infermeria else "Eroi in infermeria", "c08a60"])
		return out
	var d: Array = _di("dracolich")
	return [["Rituale: %d/18" % mini(18, rito), "c0604a"], ["Drago: %d PF" % (0 if d.is_empty() else int(d[0]["pf"])), "e0b040"], ["Altari attivi: %d" % altari7.filter(func(a): return a["segn"] > 0).size(), "a070c0"]]

func scritta7(e: String) -> String:
	match e:
		"rito": return "rituale %d di 18" % mini(18, rito)
		"dracolich": return "%s, %s" % ["triangolo" if drago_tri else "quadrato", "I" if drago_uno else "II"]
		"drago_b": return "alleato, %d PF" % pf_drago
		"squadra": return "%d PF, feriti %d su 3" % [maxi(0, pf_squadra), mini(3, feriti7.size())]
		"infermeria": return "gettoni %d di 4" % inf_gett
		"cultista", "scudo7": return "in campo: %d" % _di(e).size()
		"abbraccio": return "un'attivazione in più"
		"infusione": return "rialza chi è a terra"
	return ""

func _zona7(c: Vector2i) -> int:
	return 2 if c.x >= 100 else (0 if c.x <= 7 else 1)

func _zone_diverse(a: Vector2i, b: Vector2i) -> bool:
	return (assedio and _zona11(a) != _zona11(b)) or (difesa and _zona7(a) != _zona7(b))

func _raggiunge(u: Dictionary) -> Array:
	return nemici().filter(func(n): return dist(n["cella"], u["cella"]) < 99) if drago else nemici()

func _prepara_drago() -> void:
	drago = true
	difesa = int(cfg["foglio"]) == 217
	var c: int = m.n_pg()
	var f: Dictionary = _f7()
	nx = 14 if difesa else 13
	ny = 6
	vuoti = []
	bordi = f["bordi"].duplicate()
	chiuse = f["chiuse"].duplicate()
	danger = f["rosse"].duplicate()
	altari7 = f["altari"].map(func(k): return {"cella": k, "segn": 0, "rotto": false})
	elite_ids = [] if difesa else ["guardiano", "sacerdotessa"]
	if difesa:
		await m._leggi(["Come si vince. Il rituale deve arrivare a 10 sul tracciato della Rinascita, che parte da 3. Alla fine di ogni Round sale di 1, più 1 ogni due Adepti vicino agli altari: proteggeteli ed evocatene altri.",
			"Come si perde. Il Dracolich è vostro alleato, ma i Nemici lo colpiscono. Ogni volta che i suoi PF arrivano a 0 li recupera tutti, e l’Esilio sale, ogni volta di più. Se l’Esilio raggiunge la Rinascita, il drago è bandito.",
			"La Squadra di Eroi ha PF in comune: per sconfiggerla dovete azzerarli e aver ferito almeno tre dei quattro eroi. Si ritira in infermeria e più tardi ritorna.",
			"La Zona del Dracolich ha cinque cerchi. Ci si entra e ci si esce solo con Riposizionarsi, da una casella accanto alla zona. Fra zone diverse i danni si dimezzano. Attenti: il drago colpisce i cerchi senza distinguere amici e nemici."])
		await _chiedi_versione("Il rituale di Makrash", "una Squadra di Eroi da %d PF con Armatura fino a 4 e Scudi della Luna con Armatura %d" % [20 * c, _meta() + 2])
	else:
		await m._leggi(["Come si vince. Dovete sconfiggere il Dracolich. Ogni altare ancora attivo gli dà Armatura: con l’azione Disturbare il Rituale togliete i segnalini dagli altari, e quando un altare si spezza anche il drago perde PF.",
			"Come si perde. Il tracciato del Rituale avanza a ogni Round, e più in fretta se ci sono Cultisti accanto agli altari attivi. A 18 il drago si alza in volo e avete perso.",
			"La Zona del Dracolich ha cinque cerchi. Ci si entra e ci si esce solo con Riposizionarsi, da una casella accanto alla zona. Dai due cerchi più vicini si colpisce il drago in Mischia, dagli altri tre a distanza. Il drago prende di mira certi cerchi, a turno: sotto la sua carta leggete i prossimi, triangolo o quadrato e spazi I o II."])
		await _chiedi_versione("Il rituale di Makrash", "un Dracolich da %d PF con Armatura fino a %d, un Guardiano da %d PF e una Sacerdotessa da %d PF" % [30 * c, c + 3, 25 * c, 16 * c])
	scala_danni = 0.5 if difesa else (0.2 if c <= 3 else 0.16)
	if difesa:
		pf_squadra_max = (6 * c + 2) if adatta else 20 * c
		pf_squadra = pf_squadra_max
		pf_drago = 30
		_entrano_eroi()
		unita.append({"tipo": "minatore", "alleato": "dracolich", "nome": "Dracolich", "lettera": "A", "cella": Vector2i(105, 0), "pf": 30, "pfmax": 30})
		drago_tri = false
		drago_uno = false
		mazzi = {"scudo7": [], "squadra": [], "drago_b": []}
		for k in (mini(5, c + 1) if adatta else _meta() + 2):
			_nasce7("scudo7", f["rombi"], false)
		for k in [0, 1, 1, 2]:
			_adepto(k)
		if m.s["segni"].has("S"):
			adepti.shuffle()
			adepti = adepti.slice(0, maxi(1, adepti.size() - 2))
			m.nota("Avete eliminato molti cultisti nel campo: ora mancano due Adepti.")
		linea = ["scudo7", "squadra"] + (["abbraccio"] if c <= 4 else []) + ["drago_b", "infusione"] + (["sprone"] if c >= 4 and not adatta else [])
		celle_gruppo = _celle(func(k): return dist(k, f["gruppo"]) <= 2 and not danger.has(k))
		await _schiera("Scegliete una casella nell'angolo a sud-ovest, vicino agli altari.")
	else:
		for a in altari7:
			a["segn"] = 2 if adatta else 3
		for x in [["guardiano", 25, 4, f["rombi"][0]], ["sacerdotessa", 16, 3, f["rombi"][1]], ["dracolich", 30, 2, Vector2i(105, 0)]]:
			var pf: int = x[2] * c + (2 if x[0] != "dracolich" else 3) if adatta else x[1] * c
			unita.append({"tipo": "nemico", "id": x[0], "cella": x[3], "pf": pf, "pfmax": pf})
			mazzi[x[0]] = []
		mazzi["cultista"] = []
		var quanti: int = _meta() + 1 if adatta else c + 2
		if m.s["segni"].has("S"):
			quanti = maxi(1, quanti - _meta() - 1)
			m.nota("Avete eliminato molti cultisti nel campo: il rituale ha meno difensori.")
		for k in mini(6, quanti):
			_nasce7("cultista", f["cerchi"], false)
		linea = ["guardiano", "cultista", "sacerdotessa"] + (["abbraccio"] if c <= 2 else []) + ["dracolich", "rito"] + (["sprone"] if c >= 4 and not adatta else [])
		if m.s["carte_campo"].has("SoL C01"):
			m.nota("Voce 861")
			await m._leggi(["Mentre correte verso il luogo del rito lasciate indietro Skeev e le chiedete di restare nascosta. Ma la piccola custode non sopporta di lasciarvi affrontare da soli tutto lo scontro. Mentre tutti guardano voi, sgattaiola verso una delle balliste al margine del campo, la punta contro il Dracolich e scaglia un potente dardo d’assedio, che lo colpisce in pieno.",
				"Poi sparisce nell’oscurità, lasciando la bestia ferita e i difensori confusi."])
			usati7.append("ballista")
			_drago_perde(5 * c, "è colpito dal dardo di Skeev")
		celle_gruppo = f["triangoli"].duplicate()
		await _schiera("Scegliete una casella con il triangolo.")
	m.nota("Comincia l'ultima battaglia.")
	m.aggiornato.emit()

func _entrano_eroi() -> void:
	var f: Dictionary = Dati.FOGLIO217
	for x in [["eroe_mago", f["mago"]], ["eroe_druido", f["druido"]], ["eroe_cacciatore", Vector2i(100, 0)], ["eroe_barbaro", Vector2i(104, 0)]]:
		var chi: Variant = a_cella(x[1])
		if chi is Dictionary:
			chi["cella"] = _libera7(x[1])
		unita.append({"tipo": "nemico", "id": x[0], "cella": x[1], "pf": pf_squadra, "pfmax": pf_squadra_max})

func _libera7(da: Vector2i) -> Vector2i:
	if da.x >= 100:
		for k in 5:
			if a_cella(Vector2i(100 + k, 0)) == null:
				return Vector2i(100 + k, 0)
		da = _f7()["accanto"][1]
	var campo := cammino(da)
	var best: Variant = null
	for k in campo:
		if a_cella(k) == null and not danger.has(k) and (best == null or campo[k] < campo[best]):
			best = k
	return best if best != null else da

## Un Gregario entra nella prima casella numerata libera (o nell'ultima, se `alta`).
func _nasce7(id: String, posti: Array, alta: bool) -> void:
	var let := _lettera_libera(id)
	if let == "":
		return
	var l := posti.duplicate()
	if alta:
		l.reverse()
	for k in l:
		if a_cella(k) == null:
			unita.append({"tipo": "nemico", "id": id, "cella": k, "pf": 1, "pfmax": 1, "lettera": let})
			return

func _vicino_altare(k: Vector2i, a: Dictionary, r: int) -> bool:
	return dist(k, a["cella"]) <= r

func _adepto(i: int) -> void:
	for r in [1, 2]:
		var l: Array = _celle(func(k): return _vicino_altare(k, altari7[i], r) and not adepti.has(k) and not danger.has(k) and not nemici().any(func(n): return n["cella"] == k))
		if not l.is_empty():
			adepti.append(l[0])
			return

func _togli_adepto(k: Vector2i) -> void:
	if adepti.has(k):
		adepti.erase(k)
		m.nota("Un Adepto cade.")
		m.aggiornato.emit()

## Chi va a terra nella Zona del Dracolich viene portato nella casella libera più vicina, fuori.
func _fuori_zona7() -> void:
	for u in pgs():
		if u.get("ko", false) and u["cella"].x >= 100 and not u.get("fuori", false):
			u["cella"] = _libera7(_f7()["accanto"][2])

func _drago_perde(q: int, perche: String) -> void:
	var d: Array = _di("dracolich")
	if not d.is_empty():
		_nemico_perde(d[0], _pro7(q), perche)

func _drago_colpito(q: int, chi: String) -> void:
	pf_drago -= q
	m.nota("%s ferisce il Dracolich: %d PF in meno." % [chi, q])
	while pf_drago <= 0:
		esilio += 1 + gett_drago
		gett_drago += 1
		pf_drago += 30
		m.nota("Il Dracolich vacilla, poi recupera i PF: l'Esilio sale a %d." % esilio)
	var a: Array = unita.filter(func(u): return u.get("alleato", "") == "dracolich")
	if not a.is_empty():
		a[0]["pf"] = pf_drago
	m.aggiornato.emit()

func _debolezze7(u: Dictionary, n: Dictionary, danni: int, divinum: bool) -> int:
	var deb: String = {"guardiano": "Luce", "sacerdotessa": "Oscurità"}.get(n["id"], "")
	var res: String = {"guardiano": "Oscurità", "sacerdotessa": "Luce"}.get(n["id"], "")
	if deb == "":
		return danni
	if u["pg"]["chiavi"].has(deb):
		danni += 3
		m.nota("%s è debole: %s, 3 danni in più." % [_nome(n), deb])
	if divinum or u["pg"]["chiavi"].has(res):
		danni = maxi(0, danni - (1 if adatta else 3))
		m.nota("%s resiste: Divinum e %s fanno meno danni." % [_nome(n), res])
	return danni

func _colpito7(n: Dictionary, danni: int) -> void:
	if n["id"].begins_with("eroe_"):
		if danni > 0:
			pf_squadra = maxi(0, pf_squadra - danni)
			if not feriti7.has(n["id"]):
				feriti7.append(n["id"])
			for x in unita:
				if x.get("id", "").begins_with("eroe_"):
					x["pf"] = pf_squadra
			m.nota("La Squadra di Eroi scende a %d PF (eroi feriti: %d)." % [pf_squadra, feriti7.size()])
		if pf_squadra <= 0 and feriti7.size() >= 3 and not infermeria:
			infermeria = true
			squadra_giu = true
			inf_segno = false
			inf_gett = 0
			unita = unita.filter(func(x): return not x.get("id", "").begins_with("eroe_"))
			linea[linea.find("squadra")] = "infermeria"
			_adepto(m.rng.randi() % 3)
			_adepto(m.rng.randi() % 3)
	elif int(n["pf"]) <= 0:
		unita.erase(n)
		m.nota("%s è sconfitto." % _nome(n))

## Effetti rimandati, che hanno bisogno di letture o scelte.
func _dopo7() -> void:
	while not pend7.is_empty():
		var u: Dictionary = pend7.pop_front()
		if not u.get("ko", false):
			await _terrore(u["pg"])
	if squadra_giu:
		squadra_giu = false
		m.nota("Voce 872")
		await m._leggi(["Il gruppo di eroi veterani, convinto di potervi fermare e di salvare Luada, si ritira malconcio. Ma non si arrende ancora. In un angolo del cimitero prepara un punto di cura di fortuna, e la maga lo circonda con una barriera protettiva.", "Imbaldanziti da questa vittoria, due nuovi Adepti si uniscono al rituale. Se raggiungete l’infermeria, a nord-est, potete assaltarla: gli eroi torneranno più deboli."])
	_fuori_zona7()

func _rito7(n: int) -> void:
	for k in n:
		if rito >= 18 or in_piedi().is_empty() or _di("dracolich").is_empty():
			return
		rito += 1
		m.nota("Il Rituale avanza: %d su 18." % rito)
		m.aggiornato.emit()
		if rito in [5, 9, 13, 17]:
			m.nota("Voce %d" % {5: 865, 9: 876, 13: 887, 17: 868}[rito])
			await m._leggi([{5: "I poteri scatenati dal rituale diventano insopportabili. Capite di non avere molto tempo.",
				9: "Un sapore metallico riempie l’aria. È difficile resistere alla forza grezza raccolta qui. All’improvviso gli altari cominciano a sprizzare scintille di Divinum puro e caotico.\nIl tempo sta per finire.",
				13: "I cultisti intorno al cimitero cominciano a indietreggiare, in soggezione davanti ai poteri scatenati. Solo i più forti possono camminare fra tanto Divinum e restare illesi. Il Dracolich apre le ali e prova a spiccare il volo. Avete pochissimo tempo!",
				17: "Sentite avvicinarsi gli ultimi momenti del rituale. Adesso o mai più!"}[rito]])
			var dadi := {}
			for u in in_piedi():
				dadi[u["pg"]["nome"]] = m.rng.randi_range(1, int(u["pg"]["div"]))
				if rito != 9:
					m.nota("%s tira il dado Divinum: %d." % [u["pg"]["nome"], dadi[u["pg"]["nome"]]])
			var alto: int = dadi.values().max()
			var primo := true
			for u in in_piedi():
				var g: Dictionary = u["pg"]
				var d: int = dadi[g["nome"]]
				var vicino: int = altari7.map(func(a): return dist(u["cella"], a["cella"])).min()
				match rito:
					5, 17:
						if d <= (7 if rito == 5 else 9):
							await _terrore(g)
							await _terrore(g)
						if rito == 5 and vicino <= 2:
							await _terrore(g)
						g["fato"] = mini(10, int(g["fato"]) + 1)
					9:
						if vicino <= 3:
							var q: int = maxi(0, 12 - d)
							m.nota("Il Divinum degli altari investe %s: dado Divinum %d, danni %d." % [g["nome"], d, _danno6(q) if q > 0 else 0])
							if q > 0:
								await _colpisci({"tipo": "ambiente", "nome": "Divinum caotico", "cella": u["cella"]}, u, _danno6(q), 9, "Divinum caotico")
					13:
						if d == alto and primo:
							primo = false
							g["fato"] = mini(10, int(g["fato"]) + 1)
						else:
							await _terrore(g)
							await _terrore(g)

## ---------- azioni dei Personaggi ----------

func _azioni_drago(u: Dictionary, ops: Array, cosa: Array) -> void:
	var qui: Vector2i = u["cella"]
	var puo: bool = (qui.x >= 100 or _f7()["accanto"].has(qui)) and not u.get("rip7", false)
	ops.insert(0, {"e": "Riposizionarsi, gratis una volta per Attivazione (AGI, difficoltà 10%s; con meno di 2 successi perde 2 PF ma si sposta lo stesso): un cerchio del Dracolich o una casella accanto alla zona" % (", +2 dadi" if qui.x >= 100 else ""), "attiva": puo})
	cosa.insert(0, "rip7")
	if difesa:
		var vic: Array = altari7.filter(func(a): return _vicino_altare(qui, a, 1))
		ops.append({"e": "Evocare Adepti (CAR, difficoltà 10, +1 dado con Arcano o Comando, 1 dado in meno per Adepto entro 2: %s)" % ("servono %d successi, un Adepto ogni 2" % (2 if adatta else _meta() + 1)), "attiva": not vic.is_empty() and qui.x < 100})
		cosa.append("evoca7")
		if infermeria:
			ops.append({"e": "Assaltare l'Infermeria (FOR o CAR, difficoltà 10, +2 dadi con Intimidazione: con 2 successi un gettone, con 4 due)", "attiva": dist(qui, Dati.FOGLIO217["infermeria"]) == 1 and inf_gett < 4})
			cosa.append("assalta7")
		return
	var alt: Array = altari7.filter(func(a): return a["segn"] > 0 and dist(qui, a["cella"]) <= 2)
	ops.append({"e": "Disturbare il Rituale, a 2 caselle da un altare attivo (INT o CAR, difficoltà 9, +1 dado con Arcano, Splendore o Sapere: %s successi tolgono 1, 2 o 3 segnalini)" % ("1, 3 o 5" if adatta else "3, 5 o 7"), "attiva": not alt.is_empty()})
	cosa.append("disturba7")
	if qui == Vector2i(6, 0):
		ops.append({"e": "La ballista: tirare al Dracolich (il vostro Attributo migliore, difficoltà 10, +1 dado con Ingegneria: con 4 successi perde %d PF, con 2 ne perde %d, altrimenti %d)" % [_pro7(14), _pro7(7), _pro7(3)], "attiva": not usati7.has("ballista")})
		cosa.append("ballista7")
	if qui == Vector2i(6, 4):
		ops.append({"e": "Infilarsi nel passaggio fra le rocce (AGI, difficoltà 9, +1 dado con Piccolo: con 3 successi sbucate a est, con 2 anche ma perdete 2 PF)"})
		cosa.append("passo7")
	if qui == Vector2i(12, 0):
		ops.append({"e": "Assorbire la pozza di Divinum", "attiva": not usati7.has("fonte")})
		cosa.append("fonte7")

## Restituisce true se l'azione è gratuita.
func _fa_drago(u: Dictionary, a: String) -> bool:
	var g: Dictionary = u["pg"]
	var qui: Vector2i = u["cella"]
	match a:
		"rip7":
			var mete := []
			for k in 5:
				mete.append(Vector2i(100 + k, 0))
			mete.append_array(_f7()["accanto"])
			mete = mete.filter(func(k): return a_cella(k) == null)
			var nomi := ["Cerchio in alto (II, due triangoli)", "Cerchio al centro (II, triangolo e quadrato)", "Cerchio in basso (II, due quadrati)", "Cerchio vicino al drago (I, triangolo)", "Cerchio vicino al drago (I, quadrato)"]
			var i: int = await m.chiedi({"tipo": "casella", "titolo": "Riposizionarsi", "testo": "Dove va %s?" % g["nome"], "opzioni": mete.map(func(k): return {"e": nomi[k.x - 100], "cella": k} if k.x >= 100 else _op_cella(k)) + [{"e": "Annulla"}], "attivo": g["nome"]})
			if i >= mete.size():
				return true
			u["rip7"] = true
			var r: Dictionary = await _tira({"chi": g, "att": ["AGI"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Intrattenitore"]}], "extra": 2 if qui.x >= 100 else 0, "soglia": 2,
				"titolo": "Riposizionarsi: AGI, difficoltà 10. Con meno di 2 successi perde 2 PF.", "supporti": _supporti(u, false)})
			if int(r["succ"]) < 2:
				_perde(u, 2 if not adatta else 1)
			if not u.get("ko", false):
				_sposta(u, mete[i])
			return true
		"disturba7":
			var alt: Array = altari7.filter(func(k): return k["segn"] > 0 and dist(qui, k["cella"]) <= 2)
			var j := 0
			if alt.size() > 1:
				j = await m.chiedi({"tipo": "casella", "titolo": "Disturbare il Rituale", "testo": "Quale altare?", "opzioni": alt.map(func(k): return _op_cella(k["cella"]))})
			var s: Array = [1, 3, 5] if adatta else [3, 5, 7]
			var r2: Dictionary = await _tira({"chi": g, "att": ["INT", "CAR"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Arcano"]}, {"q": 1, "chiavi": ["Splendore"]}, {"q": 1, "chiavi": ["Sapere"]}], "soglia": s[0],
				"titolo": "Disturbare il Rituale: INT o CAR, difficoltà 9. Con %d, %d o %d successi togliete 1, 2 o 3 segnalini." % s, "supporti": _supporti(u, false)})
			var n: int = s.filter(func(x): return int(r2["succ"]) >= x).size()
			if n > 0:
				_togli_altare(alt[j], n)
		"ballista7":
			usati7.append("ballista")
			m.nota("Voce 883")
			await m._leggi(["Al margine del cimitero c’è una ballista già carica. L’hanno trascinata qui i cultisti, nel caso qualcuno provasse a disturbare il rito dall’alto."])
			var att: String = m._att_max(g)
			var r3: Dictionary = await _tira({"chi": g, "att": [att], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Ingegneria"]}], "soglia": 2, "titolo": "La ballista: %s, difficoltà 10. Con 4 successi il drago perde %d PF, con 2 %d, altrimenti %d." % [att, _pro7(14), _pro7(7), _pro7(3)], "supporti": _supporti(u, false)})
			ultimo = {"da": qui, "a": Vector2i(105, 0), "divinum": false, "t": Time.get_ticks_msec()}
			_drago_perde(14 if int(r3["succ"]) >= 4 else (7 if int(r3["succ"]) >= 2 else 3), "è colpito dal dardo della ballista")
		"passo7":
			m.nota("Voce 864")
			await m._leggi(["Trovate un passaggio fra le rocce: stringendovi potreste sbucare dall’altra parte dell’arena."])
			var r4: Dictionary = await _tira({"chi": g, "att": ["AGI"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Piccolo"]}], "soglia": 2, "titolo": "Il passaggio fra le rocce: AGI, difficoltà 9. Con 3 successi passate, con 2 passate e perdete 2 PF, con 1 perdete solo 2 PF.", "supporti": _supporti(u, false)})
			if int(r4["succ"]) in [1, 2]:
				_perde(u, 2)
			if int(r4["succ"]) >= 2 and not u.get("ko", false):
				var usc: Array = _f7()["passaggio"].filter(func(k): return a_cella(k) == null)
				if not usc.is_empty():
					var i4: int = await m.chiedi({"tipo": "casella", "titolo": "Dove sbucate?", "testo": "Scegliete la casella.", "opzioni": usc.map(_op_cella), "attivo": g["nome"]})
					_sposta(u, usc[i4])
		"fonte7":
			usati7.append("fonte")
			m.nota("Voce 867")
			await m._leggi(["Non tutto il Divinum convogliato qui dai cultisti si è fuso con le ossa del drago. Molto si è raccolto sotto di esse, e ora fluttua verso di voi. Presto ne sentite l’abbraccio caldo sulla pelle."])
			m._migliora_divinum(g)
			for h in m.vivi():
				m._migliora_divinum(h)
		"evoca7":
			var vic: Array = altari7.filter(func(k): return _vicino_altare(qui, k, 1))
			var ia: int = altari7.find(vic[0])
			var meno: int = adepti.filter(func(k): return dist(k, qui) <= 2).size()
			var serve: int = 2 if adatta else _meta() + 1
			var r5: Dictionary = await _tira({"chi": g, "att": ["CAR"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Arcano"]}, {"q": 1, "chiavi": ["Comando"]}], "extra": -meno, "soglia": serve,
				"titolo": "Evocare Adepti: CAR, difficoltà 10 (%d dadi in meno per gli Adepti vicini)." % meno, "supporti": _supporti(u, false)})
			if int(r5["succ"]) >= serve:
				for k in int(r5["succ"]) / 2:
					_adepto(ia)
				m.nota("Nuovi Adepti si uniscono al rituale: ora sono %d." % adepti.size())
		"assalta7":
			var r6: Dictionary = await _tira({"chi": g, "att": ["FOR", "CAR"], "diff": 10, "bonus": [{"q": 2, "chiavi": ["Intimidazione"]}], "soglia": 2, "titolo": "Assaltare l'Infermeria: FOR o CAR, difficoltà 10. Con 2 successi un gettone, con 4 due.", "supporti": _supporti(u, false)})
			inf_gett = mini(4, inf_gett + (2 if int(r6["succ"]) >= 4 else (1 if int(r6["succ"]) >= 2 else 0)))
			m.nota("Gettoni sull'infermeria: %d. Ognuno toglie PF agli eroi che tornano." % inf_gett)
	m.aggiornato.emit()
	return false

func _togli_altare(a: Dictionary, n: int) -> void:
	a["segn"] = maxi(0, int(a["segn"]) - n)
	m.nota("Segnalini rimasti sull'altare: %d." % a["segn"])
	if a["segn"] == 0 and not a["rotto"]:
		a["rotto"] = true
		m.nota("L'altare si spezza!")
		_drago_perde(2 * m.n_pg(), "risente dell'altare spezzato")
	m.aggiornato.emit()

## ---------- carte dei Nemici ----------

func _pesca7(id: String, mazzo: Array) -> String:
	if mazzi[id].is_empty():
		mazzi[id] = mazzo.duplicate()
	var c: String = mazzi[id].pop_at(m.rng.randi() % mazzi[id].size())
	ultima_carta[id] = c
	m.nota("%s: carta di Attivazione %s." % [Dati.NEMICI[id]["nome"], c])
	m.aggiornato.emit()
	return c

func _accanto7(c: Vector2i, x: Dictionary) -> Array:
	return _celle(func(k): return dist(k, c) == 1 and not _bordo(k, c) and (a_cella(k) == null or a_cella(k) == x))

func _entro7(c: Vector2i, r: int) -> Array:
	return in_piedi().filter(func(u): return dist(u["cella"], c) <= r)

func _nella_zona() -> Array:
	return in_piedi().filter(func(u): return u["cella"].x >= 100)

func _attiva_drago(carta: String) -> void:
	match carta:
		"sprone":
			m.nota("Sprone: %s." % ("la Squadra di Eroi si attiva di nuovo" if difesa else "i Nemici Élite si attivano di nuovo"))
			if difesa:
				if not infermeria:
					await _carta_squadra()
			else:
				await _carta_guardiano()
				await _carta_sacerdotessa()
		"abbraccio":
			var l: Array = in_piedi()
			var i: int = await m.chiedi({"tipo": "scelta", "titolo": "Abbraccio del Divinum", "testo": "Un Personaggio ottiene 1 Terrore e si attiva subito una volta in più.", "opzioni": l.map(func(u): return {"e": "%s (%d PF, Terrore %d)" % [u["pg"]["nome"], u["pg"]["pf"], u["pg"]["terrore"]]}) + [{"e": "Nessuno"}]})
			if i < l.size():
				await _terrore(l[i]["pg"])
				var prima: Array = attivati.duplicate()
				if int(l[i]["pg"]["pf"]) > 0:
					await _attiva_pg(l[i])
				attivati = prima
		"cultista": await _carta_cultisti()
		"guardiano": await _carta_guardiano()
		"sacerdotessa": await _carta_sacerdotessa()
		"dracolich": await _carta_dracolich()
		"rito":
			var att: Array = altari7.filter(func(a): return a["segn"] > 0)
			var vicini := 0
			var riparato := false
			for x in _di("cultista"):
				if att.any(func(a): return _vicino_altare(x["cella"], a, 1)):
					vicini += 1
				for a in altari7:
					if a["segn"] == 0 and _vicino_altare(x["cella"], a, 1) and (not adatta or not riparato):
						a["segn"] = 1
						riparato = true
						m.nota("Un Cultista riaccende un altare spezzato.")
			var n_c: int = _di("cultista").size()
			if n_c <= (_meta() if adatta else m.n_pg()):
				for k in (1 if adatta else m.n_pg() + 1 - n_c):
					_nasce7("cultista", _f7()["cerchi"], false)
			await _rito7(1 + (1 if vicini > 0 else 0))
		"scudo7": await _carta_scudi()
		"squadra": await _carta_squadra()
		"infermeria":
			if not inf_segno:
				inf_segno = true
				m.nota("Gli eroi si curano. Alla prossima attivazione torneranno a combattere.")
			else:
				var pieno: int = 10 * m.n_pg() + 30 - 10 * inf_gett
				if adatta:
					pieno = int(round(pf_squadra_max * (1.0 - 0.2 * inf_gett)))
				pf_squadra = clampi(pieno, 1, pf_squadra_max)
				infermeria = false
				feriti7 = []
				linea[linea.find("infermeria")] = "squadra"
				m.nota("Voce 882")
				await m._leggi(["Gli eroi si sono ripresi e tornano a combattere, decisi a fermare il rituale o a morire nel tentativo."])
				_entrano_eroi()
				m.nota("La Squadra di Eroi torna con %d PF." % pf_squadra)
		"drago_b":
			if _pesca7("drago_b", ["A20", "A21"]) == "A20":
				await _soffio_b(range(3, 5) if drago_uno else range(0, 3), _meta() + (6 if drago_uno else 3), "spazi I" if drago_uno else "spazi II")
				drago_uno = not drago_uno
			else:
				await _soffio_b([0, 1, 3] if drago_tri else [1, 2, 4], _meta() + 5, "triangoli" if drago_tri else "quadrati")
				drago_tri = not drago_tri
		"infusione":
			var giu: Array = pgs().filter(func(u): return u.get("ko", false) and not u.get("fuori", false))
			if giu.is_empty():
				m.nota("Infusione di Divinum: nessuno è a terra.")
			else:
				_drago_colpito(m.n_pg() * giu.size(), "L'Infusione di Divinum")
				for u in giu:
					_stabilizza(u)
	await _dopo7()
	m.aggiornato.emit()

func _carta_cultisti() -> void:
	if _di("cultista").is_empty():
		return
	var carta := _pesca7("cultista", ["A01", "A02"])
	for x in _di("cultista"):
		if in_piedi().is_empty() or not unita.has(x):
			return
		var mete := []
		for a in altari7:
			mete.append_array(_accanto7(a["cella"], x))
			if a_cella(a["cella"]) == null or a_cella(a["cella"]) == x:
				mete.append(a["cella"])
		_marcia(x, mete, 3)
		var l: Array = _entro7(x["cella"], 3)
		if not l.is_empty():
			var t: Dictionary = _ordina(x["cella"], "sole" if carta == "A01" else "luna", l)[0]
			await _colpisci(x, t, _danno6(_meta() + 2 + (2 if t["pg"]["chiavi"].has("Luce") else 0)), 8, "Scintilla di %s" % _nome(x))
	if carta == "A01":
		var n: int = _di("cultista").filter(func(x): return altari7.any(func(a): return a["segn"] > 0 and _vicino_altare(x["cella"], a, 1))).size()
		await _rito7(mini(n, 1) if adatta else n)

func _carta_guardiano() -> void:
	var l: Array = _di("guardiano")
	if l.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = l[0]
	if _pesca7("guardiano", ["A03", "A04"]) == "A03":
		_marcia(x, [_f7()["rombi"][0]], 4)
		for t in _ordina(x["cella"], "sole", in_piedi()).slice(0, _meta() + (0 if adatta else 1)):
			await _colpisci(x, t, _danno6(m.n_pg() + 2), 10, "Dardo del Guardiano")
		_nasce7("cultista", _f7()["cerchi"], true)
	else:
		for t in _entro7(x["cella"], 1):
			await _colpisci(x, t, _danno6(m.n_pg() + 4), 10, "Mazza del Guardiano")
			if not t.get("ko", false):
				await _terrore(t["pg"])
		for t in _ordina(x["cella"], "luna", in_piedi()).slice(0, _meta() + (0 if adatta else 1)):
			await _colpisci(x, t, _danno6(m.n_pg() + 2), 10, "Dardo del Guardiano")
		for t in _nella_zona():
			if not t.get("ko", false):
				await _colpisci(x, t, _danno6(m.n_pg() + (2 if adatta else 5)), 10, "Onda del Guardiano")
				if not t.get("ko", false):
					await _terrore(t["pg"])

func _carta_sacerdotessa() -> void:
	var l: Array = _di("sacerdotessa")
	if l.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = l[0]
	if _pesca7("sacerdotessa", ["A05", "A06"]) == "A05":
		var meno: Dictionary = altari7[0]
		for a in altari7:
			if int(a["segn"]) < int(meno["segn"]):
				meno = a
		var posti: Array = _accanto7(meno["cella"], x).filter(func(k): return not danger.has(k))
		if not posti.is_empty() and not posti.has(x["cella"]):
			m.nota("La Sacerdotessa svanisce e riappare accanto a un altare.")
			_sposta(x, posti[0])
		for t in _ordina(x["cella"], "vicino", _entro7(x["cella"], 4)).slice(0, _meta()):
			await _terrore(t["pg"])
			await _terrore(t["pg"])
		for t in in_piedi().filter(func(u): return altari7.any(func(a): return dist(u["cella"], a["cella"]) <= 2)):
			await _colpisci(x, t, _danno6(m.n_pg() + 2), 10, "Eco degli altari")
	else:
		for a in altari7:
			if int(a["segn"]) <= (1 if adatta else 2) and _vicino_altare(x["cella"], a, 1):
				a["segn"] += 1
				m.nota("La Sacerdotessa rafforza un altare (segnalini: %d)." % a["segn"])
		var t0: Dictionary = _ordina(x["cella"], "luna", in_piedi())[0]
		var r: Array = _f7()["rombi"].filter(func(k): return a_cella(k) == null or a_cella(k) == x)
		r.sort_custom(func(p, q): return dist(p, t0["cella"]) < dist(q, t0["cella"]))
		if not r.is_empty():
			_marcia(x, [r[0]], 12)
		for t in _ordina(x["cella"], "luna", in_piedi()).slice(0, 2):
			await _colpisci(x, t, _danno6(m.n_pg() + 2), 10, "Lamento della Sacerdotessa")
			for k in (1 if adatta else 2):
				if not t.get("ko", false):
					await _terrore(t["pg"])

func _carta_dracolich(giri := 0) -> void:
	var l: Array = _di("dracolich")
	if l.is_empty() or in_piedi().is_empty():
		return
	var x: Dictionary = l[0]
	var c: int = m.n_pg()
	match _pesca7("dracolich", ["A07", "A08", "A09", "A10"]):
		"A07":
			var d: int = m.rng.randi_range(1, 6)
			m.nota("Il Dracolich ruggisce: D6 %d." % d)
			for t in (in_piedi() if d <= 3 else _nella_zona()):
				await _colpisci(x, t, _danno6(c + (2 if adatta and d <= 3 else 5)), 10, "Soffio del Dracolich")
		"A08":
			m.nota("Un colpo d'ali: tutti vengono respinti.")
			for u in _nella_zona():
				if u["cella"].x <= 102:
					_sposta(u, _libera7(_f7()["accanto"][[1, 2, 3][u["cella"].x - 100]]))
			for u in _nella_zona():
				for k in ([0, 1, 2] if u["cella"].x == 103 else [2, 1, 0]):
					if a_cella(Vector2i(100 + k, 0)) == null:
						_sposta(u, Vector2i(100 + k, 0))
						break
			var fuori: Array = in_piedi().filter(func(u): return u["cella"].x < 100)
			fuori.sort_custom(func(p, q): return p["cella"].x < q["cella"].x)
			for u in fuori:
				var k: Vector2i = u["cella"] + Vector2i(-1, 0)
				if dentro(k) and a_cella(k) == null and not _bordo(u["cella"], k):
					_sposta(u, k)
			for t in in_piedi().filter(func(u): return altari7.any(func(a): return a["segn"] > 0 and dist(u["cella"], a["cella"]) <= 3)):
				await _colpisci(x, t, _danno6(c + 3), 10, "Scarica degli altari")
			await _dopo7()
			if giri < 1:
				await _carta_dracolich(giri + 1)
		"A09":
			await _artigli(x, [0, 1, 3] if drago_tri else [1, 2, 4], c + 5)
			drago_tri = not drago_tri
		"A10":
			await _artigli(x, [3, 4] if drago_uno else [0, 1, 2], c + 3)
			drago_uno = not drago_uno

func _artigli(x: Dictionary, posti: Array, q: int) -> void:
	var l: Array = _nella_zona().filter(func(u): return posti.has(u["cella"].x - 100))
	if l.is_empty():
		m.nota("Gli artigli del Dracolich colpiscono cerchi vuoti.")
	for t in l:
		await _colpisci(x, t, _danno6(q), 10, "Artigli del Dracolich")

## Il drago alleato colpisce chiunque sia nei cerchi indicati.
func _soffio_b(posti: Array, q: int, dove: String) -> void:
	m.nota("Il Dracolich colpisce i cerchi: %s." % dove)
	for k in posti:
		var u: Variant = a_cella(Vector2i(100 + k, 0))
		if not (u is Dictionary):
			continue
		ultimo = {"da": Vector2i(105, 0), "a": u["cella"], "divinum": true, "t": Time.get_ticks_msec()}
		if u["tipo"] == "pg":
			await _colpisci({"tipo": "ambiente", "nome": "Dracolich", "cella": Vector2i(105, 0)}, u, _danno6(q), 10, "Soffio del Dracolich")
		elif not infermeria:
			_colpito7(u, maxi(0, _danno6(q) - _armatura(u)))

func _carta_scudi() -> void:
	var l: Array = _di("scudo7")
	var carta := _pesca7("scudo7", ["A14", "A15"])
	for x in l:
		if in_piedi().is_empty() or not unita.has(x):
			return
		if carta == "A14":
			var mete := []
			for u in in_piedi():
				mete.append_array(_accanto7(u["cella"], x))
			for k in adepti:
				mete.append_array(_accanto7(k, x))
				if a_cella(k) == null or a_cella(k) == x:
					mete.append(k)
			_marcia(x, mete, 4)
			var vic: Array = _entro7(x["cella"], 1)
			var ad: Array = adepti.filter(func(k): return dist(k, x["cella"]) <= 1)
			if not vic.is_empty():
				await _colpisci(x, _ordina(x["cella"], "vicino", vic)[0], _danno6(_meta() + 4), 10, "Colpo di Scudo di %s" % _nome(x))
			elif not ad.is_empty():
				_togli_adepto(ad[0])
		else:
			var mete2 := []
			for a in altari7:
				mete2.append_array(_accanto7(a["cella"], x))
			_marcia(x, mete2, 4)
			if altari7.any(func(a): return _vicino_altare(x["cella"], a, 1)):
				_drago_colpito(_meta() + 2, _nome(x))
	if carta == "A14":
		for k in (_meta() + 1 if adatta else m.n_pg()):
			_nasce7("scudo7", _f7()["rombi"], false)

func _carta_squadra() -> void:
	for giro in 2:
		if infermeria or in_piedi().is_empty() or esilio >= rinascita:
			return
		var c: int = m.n_pg()
		var carta := _pesca7("squadra", ["A16", "A17", "A18", "A19"])
		var id: String = {"A16": "eroe_cacciatore", "A17": "eroe_barbaro", "A18": "eroe_druido", "A19": "eroe_mago"}[carta]
		var x: Dictionary = _di(id)[0]
		var ferito: bool = feriti7.has(id)
		match carta:
			"A16":
				if _meta() + 5 - (5 if ferito else 0) > 0:
					_drago_colpito(_meta() + (0 if ferito else 5), "Il Cacciatore")
				ign_arm = true
				await _colpisci(x, _ordina(x["cella"], "sole", in_piedi())[0], _danno6(_meta() + 5), 10, "Freccia del Cacciatore")
				ign_arm = false
				if c >= 3 and not adepti.is_empty():
					_togli_adepto(adepti[-1])
			"A17":
				_drago_colpito(c + 10 + (5 if ferito else 0), "Il Barbaro")
				for t in _entro7(x["cella"], 1):
					await _colpisci(x, t, _danno6(c + 3), 10, "Furia del Barbaro")
				if ferito or not adatta:
					_drago_colpito(c + 3, "La furia del Barbaro")
			"A18":
				var l: Array = in_piedi().filter(func(u): return _zona7(u["cella"]) == 1)
				if not l.is_empty():
					var t: Dictionary = _ordina(x["cella"], "vicino", l)[0]
					_verso_pg(x, t, 6)
					if dist(t["cella"], x["cella"]) <= 1:
						await _colpisci(x, t, _danno6(3 if ferito else 6), 10, "Randello del Druido")
						if not t.get("ko", false):
							_spingi(t, _via_da(x["cella"], t["cella"]), 2)
			"A19":
				var cura: int = maxi(0, 2 * c - (4 if ferito else 0))
				if adatta:
					cura = 0 if ferito else _meta()
				if cura > 0:
					pf_squadra = mini(pf_squadra_max, pf_squadra + cura)
					for u in unita:
						if u.get("id", "").begins_with("eroe_"):
							u["pf"] = pf_squadra
					m.nota("La Maga cura gli eroi: %d PF." % pf_squadra)
				var t2: Dictionary = _ordina(x["cella"], "luna", in_piedi())[0]
				var centro: Vector2i = t2["cella"]
				for t in _entro7(centro, 3 if not adatta else 1):
					await _colpisci(x, t, _danno6(8), 10, "Palla di Fuoco della Maga")
				for k in adepti.filter(func(k): return dist(k, centro) <= (3 if not adatta else 1)):
					_togli_adepto(k)
		await _dopo7()

## Fine del Round nella difesa del rituale.
func _fine_round7() -> void:
	var n: int = 1 + adepti.size() / 2
	rinascita = mini(10, rinascita + n)
	m.nota("Fine del Round: la Rinascita sale di %d, a %d su 10. L'Esilio è a %d." % [n, rinascita, esilio])
	m.aggiornato.emit()

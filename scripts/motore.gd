## Motore del gioco: stato della campagna, interprete del copione, tiri, inseguimento.
## Parla con l'interfaccia solo attraverso le «richieste»: il motore chiede, chi gioca risponde.
extends Node

signal richiesta_cambiata
signal risposta(i: int)
signal aggiornato
signal diario_cambiato

const Scontro := preload("res://scripts/scontro.gd")
const PAGINA := 760  # caratteri di testo narrativo per pagina (niente barre di scorrimento)

var rng := RandomNumberGenerator.new()
var s := {}            # stato salvabile
var richiesta := {}
var diario: Array = []
var scontro = null     # combattimento in corso
var in_corso := false
var codice := ""
var prove := false     # nelle prove automatiche niente salvataggi

func nuova(indici: Array, seme := 0) -> void:
	if seme != 0:
		rng.seed = seme
	else:
		rng.randomize()
	var pg := []
	for i in indici:
		var b: Dictionary = Dati.PERSONAGGI[i].duplicate(true)
		b.merge({"i": i, "pfmax": b["pf"], "fato": 0, "terrore": 0, "favori": 0, "ferite": 0, "traumi": 0, "esp": 0,
			"arma": "mischia" if b["att"]["FOR"] >= b["att"]["AGI"] else "distanza", "morto": false, "zaino": []})
		pg.append(b)
	s = {"voce": 1, "segni": [], "pg": pg, "scheda": 0, "gruppo": "", "pericolo": "", "segnalini": [], "atto": 1, "finito": false,
		"nome": ", ".join(pg.map(func(p): return p["nome"])), "aggiornata": 0}
	diario = []
	scontro = null
	codice = ""
	for k in 6:
		codice += "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"[rng.randi() % 32]

func carica(dati: Dictionary, cod: String) -> void:
	s = dati
	s["voce"] = int(s["voce"])
	s["scheda"] = int(s.get("scheda", 0))
	for p in s["pg"]:
		for k in ["pf", "pfmax", "fato", "terrore", "favori", "ferite", "traumi", "esp", "mob", "div", "brill", "i"]:
			p[k] = int(p[k])
		for a in p["att"]:
			p["att"][a] = int(p["att"][a])
	codice = cod
	diario = []
	scontro = null
	rng.randomize()

func nota(t: String) -> void:
	diario.append(t)
	if diario.size() > 200:
		diario.pop_front()
	diario_cambiato.emit()

func vivi() -> Array:
	return s["pg"].filter(func(p): return not p["morto"])

func n_pg() -> int:
	return vivi().size()

## ---------- richieste ----------

func chiedi(r: Dictionary) -> int:
	richiesta = r
	richiesta_cambiata.emit()
	var i: int = await risposta
	richiesta = {}
	return i

func rispondi(i: int) -> void:
	if richiesta.is_empty():
		return
	var o: Array = richiesta.get("opzioni", [])
	if i < 0 or i >= o.size() or not o[i].get("attiva", true):
		return
	risposta.emit(i)

func _leggi(testi: Array) -> void:
	# impagina: più paragrafi per pagina finché ci stanno
	var pagine := []
	var cur := ""
	for t in testi:
		for pezzo in _spezza(str(t)):
			if cur != "" and cur.length() + pezzo.length() > PAGINA:
				pagine.append(cur)
				cur = ""
			cur += ("\n\n" if cur != "" else "") + pezzo
	if cur != "":
		pagine.append(cur)
	for k in pagine.size():
		await chiedi({"tipo": "leggi", "titolo": "Voce %d" % s["voce"], "testo": pagine[k], "pagina": [k + 1, pagine.size()],
			"opzioni": [{"e": "Continua"}]})

func _spezza(t: String) -> Array:
	if t.length() <= PAGINA:
		return [t]
	var out := []
	var cur := ""
	for frase in t.split(". "):
		if cur != "" and cur.length() + frase.length() > PAGINA:
			out.append(cur.strip_edges())
			cur = ""
		cur += frase + ". "
	if cur.strip_edges() != "":
		out.append(cur.strip_edges().trim_suffix(". .").trim_suffix(".."))
	return out

## ---------- partita ----------

func gioca() -> void:
	in_corso = true
	while not s["finito"]:
		var istantanea: Dictionary = s.duplicate(true)
		await _salva(istantanea)
		var prossima = await _voce(s["voce"])
		if prossima == null:
			s["finito"] = true
			break
		s["voce"] = int(prossima)
		aggiornato.emit()
	await _salva(s.duplicate(true))
	in_corso = false
	await chiedi({"tipo": "fine", "titolo": "Fine dell'Atto 1", "testo": "Avete completato l'Atto 1 del Capitolo I di Into the Whitewell.\n\nLa campagna è salvata con il codice %s: l'Atto 2 riprenderà da qui." % codice,
		"opzioni": [{"e": "Torna al menu"}]})

func _salva(dati: Dictionary) -> void:
	if prove:
		return
	dati["aggiornata"] = int(Time.get_unix_time_from_system())
	var f := FileAccess.open("user://campagna_%s.json" % codice, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(dati))
		f.close()
	var c := ConfigFile.new()
	c.load("user://campagne.cfg")
	c.set_value("c", codice, {"nome": dati["nome"], "voce": dati["voce"], "aggiornata": dati["aggiornata"]})
	c.save("user://campagne.cfg")
	Net.salva_campagna(codice, dati)  # senza attendere: la rete non ferma il gioco

func _voce(n: int):
	var passi = Dati.copione.get(str(n))
	if passi == null:
		nota("Voce %d non presente in questo Atto." % n)
		return null
	nota("Voce %d" % n)
	var r = await _passi(passi)
	if r is Dictionary and r.has("vai"):
		return r["vai"]
	return null

## Esegue una lista di passi. Restituisce null (prosegui), {"vai": n} oppure {"ancora": "scelta"|"tiro"}.
func _passi(passi: Array):
	for p in passi:
		var r = await _passo(p)
		if r != null:
			return r
	return null

func _passo(p: Dictionary):
	if p.has("t"):
		await _leggi(p["t"])
	elif p.has("vai") and p.size() == 1:
		return p
	elif p.has("ancora"):
		return p
	elif p.has("se_chiave"):
		if _gruppo_ha(p["se_chiave"]):
			return {"vai": p["vai"]}
	elif p.has("se_segno"):
		var ha := false
		for x in p["se_segno"]:
			if s["segni"].has(x):
				ha = true
		if ha != p.has("non"):
			return await _passi(p["passi"])
	elif p.has("segna"):
		if not s["segni"].has(p["segna"]):
			s["segni"].append(p["segna"])
			nota("Segnate %s nel Tracciato della Storia." % p["segna"])
			aggiornato.emit()
	elif p.has("se_segnalino"):
		var l: String = s["gruppo"] if p["se_segnalino"] == "qui" else p["se_segnalino"]
		if s["segnalini"].has(l):
			return {"vai": p["vai"]}
	elif p.has("se_soli"):
		if n_pg() == 1:
			return {"vai": p["vai"]}
	elif p.has("se_mob"):
		var m := 99
		for g in vivi():
			m = min(m, g["mob"])
		if m == int(p["se_mob"]):
			nota("Il più lento del Gruppo ha Mobilità %d." % m)
			return await _passi(p["passi"])
	elif p.has("scheda"):
		s["scheda"] = int(p["scheda"])
		aggiornato.emit()
	elif p.has("gruppo"):
		s["gruppo"] = p["gruppo"]
		if s["scheda"] == 0:
			s["scheda"] = 1
		nota("Il Gruppo è in: %s." % p["gruppo"])
		aggiornato.emit()
	elif p.has("pericolo"):
		s["pericolo"] = p["pericolo"]
		s["scheda"] = 1
		nota("L'assassino è in: %s." % p["pericolo"])
		aggiornato.emit()
	elif p.has("segnalino"):
		if not s["segnalini"].has(p["segnalino"]):
			s["segnalini"].append(p["segnalino"])
			nota("Segnalino in: %s." % p["segnalino"])
			aggiornato.emit()
	elif p.has("nemico"):
		for k in int(p["nemico"]):
			var r = await _muovi_nemico()
			if r != null:
				return r
	elif p.has("effetto"):
		for g in vivi():
			await effetto(g, p["effetto"], int(p.get("q", 1)))
		aggiornato.emit()
	elif p.has("scelta"):
		return await _scelta(p["scelta"])
	elif p.has("tiro"):
		return await _tiro_storia(p["tiro"])
	elif p.has("professione"):
		for g in vivi():
			for b in p["professione"]:
				if b["chiavi"].has(g["prof"]):
					await _leggi_titolo("%s, %s" % [g["nome"], g["prof"]], b["t"])
	elif p.has("arma"):
		for g in vivi():
			var i := await chiedi({"tipo": "scelta", "titolo": "L'arma di %s" % g["nome"], "testo": "Clava e Fionda sono i due lati della stessa arma. Quale lato usa %s?" % g["nome"],
				"opzioni": [{"e": "Clava: mischia, +1 danno (Colpo con FOR %d)" % g["att"]["FOR"]}, {"e": "Fionda: a distanza (Tiro con AGI %d)" % g["att"]["AGI"]}]})
			g["arma"] = "mischia" if i == 0 else "distanza"
		aggiornato.emit()
	elif p.has("oggetti"):
		var q := int(ceil(n_pg() / 2.0))
		var pesca: Array = Dati.OGGETTI_CASUALI.duplicate()
		for k in q:
			var o: String = pesca.pop_at(rng.randi() % pesca.size())
			var i := await chiedi({"tipo": "scelta", "titolo": "Oggetto trovato", "testo": "Fra le armi accanto all'ingresso trovate: %s. Chi lo prende?" % o,
				"opzioni": vivi().map(func(g): return {"e": g["nome"]})})
			vivi()[i]["zaino"].append(o)
			nota("%s prende: %s." % [vivi()[i]["nome"], o])
	elif p.has("oggetto"):
		vivi()[0]["zaino"].append(p["oggetto"])
		nota("Ottenete: %s." % p["oggetto"])
	elif p.has("decisione"):
		var g: Dictionary = vivi()[rng.randi() % n_pg()]
		nota("Il segnalino Decisione va a %s." % g["nome"])
	elif p.has("barra"):
		nota("Ogni Personaggio prepara la Barra delle Azioni con le sue carte di base.")
	elif p.has("combatti"):
		scontro = Scontro.new(self, p["combatti"])
		s["scheda"] = 2
		aggiornato.emit()
		var vinto: bool = await scontro.esegui()
		scontro = null
		aggiornato.emit()
		return {"vai": p["combatti"]["vittoria"] if vinto else p["combatti"]["sconfitta"]}
	elif p.has("fine_scontro"):
		s["scheda"] = 0
		for g in vivi():
			if g["pf"] <= 0:
				var d := rng.randi_range(1, g["div"])
				g["pf"] = min(g["pfmax"], d)
				nota("%s si riprende: tira il dado Divinum e torna a %d PF." % [g["nome"], g["pf"]])
		aggiornato.emit()
	elif p.has("fine_atto"):
		return null
	return null

func _leggi_titolo(titolo: String, t: String) -> void:
	var pezzi := _spezza(t)
	for k in pezzi.size():
		await chiedi({"tipo": "leggi", "titolo": titolo, "testo": pezzi[k], "pagina": [k + 1, pezzi.size()], "opzioni": [{"e": "Continua"}]})

func _gruppo_ha(chiavi: Array) -> bool:
	for g in vivi():
		for c in chiavi:
			if g["chiavi"].has(c):
				return true
	return false

func _scelta(opzioni: Array):
	while true:
		var ops := []
		for o in opzioni:
			var attiva := true
			var perche := ""
			var rq: Dictionary = o.get("rich", {})
			if rq.has("pericolo") and s["pericolo"] != s["gruppo"]:
				attiva = false
				perche = "l'assassino non è nel vostro spazio"
			if rq.has("senza_segnalino") and s["segnalini"].has(rq["senza_segnalino"]):
				attiva = false
				perche = "c'è già un segnalino in %s" % rq["senza_segnalino"]
			if rq.has("chiavi") and not _gruppo_ha(rq["chiavi"]):
				attiva = false
				perche = "richiede %s" % " o ".join(rq["chiavi"])
			var e: String = o["e"]
			for q in o["passi"]:
				if q.has("tiro"):
					e += "  (tiro su %s, difficoltà %d)" % [" o ".join(q["tiro"]["att"]), q["tiro"]["diff"]]
			if perche != "":
				e += "  (%s)" % perche
			ops.append({"e": e, "attiva": attiva})
		var i := await chiedi({"tipo": "scelta", "titolo": "Scegliete", "testo": "", "opzioni": ops})
		nota("Scelta: %s." % opzioni[i]["e"])
		var r = await _passi(opzioni[i]["passi"])
		if r is Dictionary and r.get("ancora", "") == "scelta":
			continue
		return r
	return null

func _tiro_storia(t: Dictionary):
	while true:
		# chi tira: il Gruppo sceglie
		var ops := []
		for g in vivi():
			ops.append({"e": "%s: %d dadi" % [g["nome"], _dadi_di(g, t)]})
		var soglie := []
		for e in t["esiti"]:
			if e.has("min"):
				soglie.append(_soglia(e["min"]))
		soglie.sort()
		var descr := "Tiro su %s, difficoltà %d. " % [" o ".join(t["att"]), t["diff"]]
		for b in t["bonus"]:
			descr += "%+d dado con %s. " % [b["q"], ", ".join(b["chiavi"])]
		descr += "Servono %s successi. Gli altri Personaggi con una delle parole chiave aiutano con i dadi del bonus." % " oppure ".join(soglie.map(func(x): return str(x)))
		var chi := 0
		if n_pg() > 1:
			chi = await chiedi({"tipo": "scelta", "titolo": "Chi tira?", "testo": descr, "opzioni": ops})
		var g: Dictionary = vivi()[chi]
		var res: Dictionary = await tira({"chi": g, "att": t["att"], "diff": t["diff"], "bonus": t["bonus"], "aiuti": true,
			"soglia": soglie[0] if not soglie.is_empty() else 1, "titolo": descr})
		var scelto = null
		var meglio := -1
		for e in t["esiti"]:
			if e.has("min") and res["succ"] >= _soglia(e["min"]) and _soglia(e["min"]) > meglio:
				meglio = _soglia(e["min"])
				scelto = e
		if scelto == null:
			for e in t["esiti"]:
				if e.has("ko"):
					scelto = e
		if scelto == null:
			return null
		var r = await _passi(scelto["passi"])
		if r is Dictionary and r.get("ancora", "") == "tiro":
			continue
		return r
	return null

func _soglia(m) -> int:
	return n_pg() if str(m) == "C" else int(m)

func _mod(g: Dictionary, bonus: Array) -> int:
	var n := 0
	for b in bonus:
		for c in b["chiavi"]:
			if g["chiavi"].has(c):
				n += int(b["q"])
				break
	return n

func _dadi_di(g: Dictionary, t: Dictionary) -> int:
	var a := 0
	for x in t["att"]:
		a = max(a, g["att"][x])
	return max(1, a + _mod(g, t["bonus"]))

## Tiro generico. spec: chi, att[], diff, bonus[], aiuti (aiuto in esplorazione), soglia (successi minimi per non fallire),
## titolo, extra (dadi in più), supporti (carte Intuito disponibili in combattimento), div (aggiunge il dado Divinum).
## Restituisce {"succ": n, "div": valore del dado Divinum}.
func tira(spec: Dictionary) -> Dictionary:
	var g: Dictionary = spec["chi"]
	var diff: int = max(2, int(spec["diff"]))
	var gruppi := []   # {pg, valori}
	var n: int = _dadi_di(g, spec) + int(spec.get("extra", 0))
	gruppi.append({"pg": g, "valori": _lancia(max(1, n))})
	if spec.get("aiuti", false):
		for h in vivi():
			if h != g:
				var k := 0
				for b in spec["bonus"]:
					if int(b["q"]) > 0:
						for c in b["chiavi"]:
							if h["chiavi"].has(c):
								k += 1
								break
				if k > 0:
					gruppi.append({"pg": h, "valori": _lancia(k)})
	var div := 0
	if spec.get("div", false):
		div = rng.randi_range(1, g["div"])
	var supporti: Array = spec.get("supporti", []).duplicate()
	while true:
		var succ := _successi(gruppi, diff)
		var ops := [{"e": "Accetta il risultato"}]
		var azioni := [["ok"]]
		for gr in gruppi:
			var h: Dictionary = gr["pg"]
			if h["fato"] > 0 and gr["valori"].any(func(v): return v < diff):
				ops.append({"e": "%s spende 1 Fato e ritira i dadi falliti" % h["nome"]})
				azioni.append(["fato", gr])
		if g["favori"] > 0:
			ops.append({"e": "%s usa un Favore: +1 dado" % g["nome"]})
			azioni.append(["favore"])
		for sp in supporti:
			ops.append({"e": "%s aiuta con %s: +%d dadi" % [sp["pg"]["nome"], sp["nome"], sp["dadi"]]})
			azioni.append(["supporto", sp])
		var dadi := gruppi.map(func(x): return {"nome": x["pg"]["nome"], "colore": Dati.COLORI[x["pg"]["i"]], "valori": x["valori"]})
		var testo: String = str(spec.get("titolo", "")) + "\n\nSuccessi: %d (servono %d). Un 12 vale due successi." % [succ, int(spec.get("soglia", 1))]
		if div > 0:
			testo += "  Dado Divinum: %d." % div
		var i := await chiedi({"tipo": "tiro", "titolo": "%s tira" % g["nome"], "testo": testo, "dadi": dadi, "diff": diff, "opzioni": ops,
			"successo": succ >= int(spec.get("soglia", 1))})
		var a: Array = azioni[i]
		if a[0] == "ok":
			break
		elif a[0] == "fato":
			a[1]["pg"]["fato"] -= 1
			for k in a[1]["valori"].size():
				if a[1]["valori"][k] < diff:
					a[1]["valori"][k] = rng.randi_range(1, 12)
			nota("%s spende 1 Fato e ritira." % a[1]["pg"]["nome"])
		elif a[0] == "favore":
			g["favori"] -= 1
			gruppi[0]["valori"].append(rng.randi_range(1, 12))
		elif a[0] == "supporto":
			supporti.erase(a[1])
			a[1]["usa"].call()
			gruppi.append({"pg": a[1]["pg"], "valori": _lancia(a[1]["dadi"])})
		aggiornato.emit()
	var succ := _successi(gruppi, diff)
	for gr in gruppi:
		for v in gr["valori"]:
			if v == 1:
				gr["pg"]["fato"] = min(10, gr["pg"]["fato"] + 1)
	if succ < int(spec.get("soglia", 1)):
		g["fato"] = min(10, g["fato"] + 1)
	nota("%s tira: %d successi (difficoltà %d)." % [g["nome"], succ, diff])
	aggiornato.emit()
	return {"succ": succ, "div": div}

func _lancia(n: int) -> Array:
	var v := []
	for k in n:
		v.append(rng.randi_range(1, 12))
	return v

func _successi(gruppi: Array, diff: int) -> int:
	var n := 0
	for gr in gruppi:
		for v in gr["valori"]:
			if v == 12:
				n += 2
			elif v >= diff:
				n += 1
	return n

## ---------- effetti sui Personaggi ----------

func effetto(g: Dictionary, tipo: String, q: int) -> void:
	match tipo:
		"ferita":
			g["ferite"] += q
			nota("%s ottiene una Condizione Ferita." % g["nome"])
		"fato":
			g["fato"] = min(10, g["fato"] + q)
		"esp":
			g["esp"] += q
			nota("%s ottiene %d Esperienza." % [g["nome"], q])
		"cura":
			g["pf"] = min(g["pfmax"], g["pf"] + q)
		"favori":
			for k in q:
				if g["terrore"] + g["favori"] >= 4:
					if g["terrore"] > 0:
						g["terrore"] -= 1
				else:
					g["favori"] += 1
			nota("%s ottiene %d Favori." % [g["nome"], q])
		"terrore":
			for k in q:
				await terrore(g)

func terrore(g: Dictionary) -> void:
	if g["terrore"] >= 4:
		return
	if g["terrore"] + g["favori"] >= 4:
		g["favori"] -= 1
	g["terrore"] += 1
	nota("%s ottiene 1 Terrore." % g["nome"])
	if g["terrore"] < 4:
		return
	var d := rng.randi_range(1, 12) + 4 * int(g["traumi"])
	for e in Dati.TERRORE:
		if d <= e["fino"]:
			g["terrore"] = max(0, g["terrore"] - int(e["cura"]))
			g["pf"] = max(1 if scontro == null else 0, g["pf"] + int(e.get("pf", 0)))
			g["brill"] = max(0, g["brill"] + int(e.get("brill", 0)))
			g["fato"] = max(0, g["fato"] + int(e.get("fato", 0)))
			g["traumi"] += int(e.get("trauma", 0))
			if e.has("morte"):
				g["morto"] = true
			nota("Il Terrore travolge %s (D12: %d): %s." % [g["nome"], d, e["t"]])
			await chiedi({"tipo": "leggi", "titolo": "Terrore", "testo": "%s ha quattro segnalini Terrore. Tiro sulla tabella del Terrore: %d.\n\n%s %s." % [g["nome"], d, g["nome"], e["t"]],
				"opzioni": [{"e": "Continua"}]})
			break
	aggiornato.emit()

## ---------- inseguimento (Scheda 1) ----------

func _muovi_nemico():
	var qui: String = s["pericolo"]
	if qui == "":
		return null
	if s["segnalini"].has(qui):
		s["segnalini"].erase(qui)
		nota("L'assassino è rallentato in %s: il segnalino viene scartato." % qui)
		aggiornato.emit()
		return null
	var d := rng.randi_range(1, 8)
	var simbolo := "t" if d <= 5 else "c"
	var meglio := ""
	var dm := 99
	for v in Dati.vicini(qui):
		if str(Dati.LUOGHI[v]["s"]).contains(simbolo):
			var dist: int = Dati.distanza_luoghi(v, Dati.PORTA)
			if dist < dm:
				dm = dist
				meglio = v
	if meglio == "":
		nota("L'assassino esita (D8: %d): nessuno spazio adatto accanto a %s." % [d, qui])
		return null
	s["pericolo"] = meglio
	nota("L'assassino fugge (D8: %d): da %s a %s." % [d, qui, meglio])
	aggiornato.emit()
	if meglio == Dati.PORTA:
		return {"vai": 65}
	return null

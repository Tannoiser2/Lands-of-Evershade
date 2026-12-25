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
var buchi: Array = []  # voci finite senza un seguito (per le prove)
var pausa := false     # il Gruppo si è fermato alla fine di un Atto

func nuova(indici: Array, seme := 0, avv := "itw") -> void:
	Dati.usa(avv)
	if seme != 0:
		rng.seed = seme
	else:
		rng.randomize()
	var pg := []
	for i in indici:
		var b: Dictionary = Dati.PERSONAGGI[i].duplicate(true)
		b.merge({"i": i, "pfmax": b["pf"], "fato": 0, "terrore": 0, "favori": 0, "ferite": 0, "traumi": 0, "esp": 0, "avanz": 0, "avanzamenti": [], "segreto": 0, "carte_extra": [],
			"arma": "mischia" if b["att"]["FOR"] >= b["att"]["AGI"] else "distanza", "morto": false, "zaino": []})
		pg.append(b)
	s = {"voce": 1, "segni": [], "pg": pg, "scheda": 0, "gruppo": "", "pericolo": "", "segnalini": [], "atto": 1, "ora": -1, "finito": false,
		"giorni": -1, "dng": -1, "cariche": 0, "missioni": [], "offerte": 0, "carte_campo": [], "succ": 0, "avv": avv, "sole": 0, "riposo": 0,
		"nome": ", ".join(pg.map(func(p): return p["nome"])), "aggiornata": 0}
	diario = []
	scontro = null
	codice = ""
	buchi = []
	pausa = false
	for k in 6:
		codice += "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"[rng.randi() % 32]

## Ultima voce di ogni Atto di Song of Luada e prima voce di quello dopo.
const DOPO_ATTO_SOL := {89: 115, 145: 201, 317: 400, 585: 590, 697: 730, 716: 775, 712: 775}
const ULTIMA_SOL := [945]

func carica(dati: Dictionary, cod: String) -> void:
	s = dati
	Dati.usa(str(s.get("avv", "itw")))
	s["voce"] = int(s["voce"])
	s["scheda"] = int(s.get("scheda", 0))
	for k in ["giorni", "offerte", "succ", "atto", "ora", "dng", "cariche"]:
		s[k] = int(s.get(k, {"giorni": -1, "atto": 1, "ora": -1, "dng": -1}.get(k, 0)))
	for k in ["missioni", "carte_campo"]:
		if not s.has(k):
			s[k] = []
	s["in_campo"] = false
	pausa = false
	buchi = []
	var avv: String = str(s.get("avv", "itw"))
	# Song of Luada: una campagna ferma alla fine di un Atto riprende da quello dopo, se c'è
	if avv == "sol" and s.get("finito", false) and not s.get("tutti_morti", false):
		var dopo: int = int(DOPO_ATTO_SOL.get(int(s["voce"]), s["voce"]))
		if Dati.copione.has(str(dopo)) and (dopo != int(s["voce"]) or not DOPO_ATTO_SOL.values().has(dopo)) and not ULTIMA_SOL.has(int(s["voce"])):
			s["finito"] = false
			s["voce"] = dopo
	# una campagna ferma alla fine dell'Atto 1 riparte dall'Atto 2
	if avv == "itw" and s.get("finito", false) and s["atto"] == 1 and Dati.copione.has("94"):
		s["finito"] = false
		s["atto"] = 2
		s["voce"] = 94
	elif avv == "itw" and s.get("finito", false) and s["atto"] == 3 and Dati.copione.has(str(s["voce"])):
		s["finito"] = false
		s["scheda"] = 0
		s["gruppo"] = ""
		s["pericolo"] = ""
		s["segnalini"] = []
	for p in s["pg"]:
		for k in ["avanz", "segreto"]:
			p[k] = int(p.get(k, 0))
		for k in ["avanzamenti", "carte_extra"]:
			if not p.has(k):
				p[k] = []
		for k in ["pf", "pfmax", "fato", "terrore", "favori", "ferite", "traumi", "esp", "mob", "div", "brill", "i"]:
			p[k] = int(p[k])
		for a in p["att"]:
			p["att"][a] = int(p["att"][a])
	codice = cod
	diario = []
	scontro = null
	rng.randomize()

func nota(t: String) -> void:
	if OS.get_environment("LOE_NOTE") != "":
		print("> ", t)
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
	pausa = false
	while not s["finito"] and not pausa:
		if vivi().is_empty():
			s["finito"] = true
			s["tutti_morti"] = true
			break
		var istantanea: Dictionary = s.duplicate(true)
		await _salva(istantanea)
		var prossima
		if int(s["voce"]) < 0:
			prossima = await _azione_foglio(-int(s["voce"]))
		else:
			prossima = await _voce(s["voce"])
		if pausa:
			break
		if prossima == null:
			s["finito"] = true
			break
		s["voce"] = int(prossima)
		aggiornato.emit()
	await _salva(s.duplicate(true))
	in_corso = false
	if s.get("tutti_morti", false):
		await chiedi({"tipo": "fine", "titolo": "La fine", "testo": "Tutti i Personaggi sono caduti. La vostra storia si conclude qui.\n\nPotete ricaricare un salvataggio precedente per riprovare.", "opzioni": [{"e": "Torna al menu"}]})
		return
	if s.get("fine_avventura", false):
		await chiedi({"tipo": "fine", "titolo": "Into the Whitewell: avventura completata", "testo": "COMPLIMENTI! Avete completato l'Avventura Into the Whitewell.\n\nOgni Personaggio ha ottenuto 2 Esperienza, ha scartato Terrore, Favori e Condizioni, ha recuperato tutti i PF e ha lasciato gli Oggetti di Whitewell. Chi ha un Avanzamento può applicarlo.%s Quando siete pronti, continuate con un'Avventura Avanzata.\n\nGrazie per aver giocato!" % ("\n\nImprese ottenute: " + ", ".join(s["imprese"]) + "." if not s.get("imprese", []).is_empty() else ""), "opzioni": [{"e": "Torna al menu"}]})
		return
	if str(s.get("avv", "itw")) == "sol" and int(s["voce"]) in ULTIMA_SOL:
		await chiedi({"tipo": "fine", "titolo": "Song of Luada: campagna completata", "testo": "Avete completato Song of Luada, l'Avventura finale della vostra campagna.\n\nImprese: %s.\n\nLa campagna resta salvata con il codice %s. Grazie per aver giocato!" % [", ".join(s.get("imprese", [])), codice], "opzioni": [{"e": "Torna al menu"}]})
		return
	if str(s.get("avv", "itw")) == "sol":
		await chiedi({"tipo": "fine", "titolo": "Song of Luada", "testo": "Siete arrivati alla fine della parte di Song of Luada oggi disponibile. La campagna è salvata con il codice %s e riprenderà da qui quando arriveranno le prossime voci." % codice, "opzioni": [{"e": "Torna al menu"}]})
		return
	if str(s.get("avv", "itw")) == "aoh":
		await chiedi({"tipo": "fine", "titolo": "Ashes of Heavens", "testo": "Siete arrivati alla fine della parte di Ashes of Heavens oggi disponibile. La campagna è salvata con il codice %s e riprenderà da qui quando arriveranno le prossime voci." % codice, "opzioni": [{"e": "Torna al menu"}]})
		return
	var fatto: int = int(s["atto"]) - 1
	if int(s["atto"]) == 3 and int(s["voce"]) != 90:
		await chiedi({"tipo": "fine", "titolo": "Atto 3 in corso", "testo": "Il resto dell'Atto 3 non è ancora disponibile. La campagna è salvata con il codice %s e riprenderà da qui." % codice, "opzioni": [{"e": "Torna al menu"}]})
		return
	var testo := "Avete completato l'Atto %d del Capitolo I di Into the Whitewell.\n\nLa campagna è salvata con il codice %s: " % [fatto, codice]
	testo += "potete riprenderla dal menu quando volete." if pausa else "l'Atto %d non è ancora disponibile e riprenderà da qui." % (fatto + 1)
	await chiedi({"tipo": "fine", "titolo": "Fine dell'Atto %d" % fatto, "testo": testo, "opzioni": [{"e": "Torna al menu"}]})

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
		if int(s.get("scheda", 0)) == 5 and int(s.get("ora", 0)) < 5:
			nota("Questa parte dell'Atto 3 non è ancora disponibile: si torna alle Azioni del Foglio 5.")
			return -5
		nota("Voce %d non presente in questo Atto." % n)
		if int(s.get("scheda", 0)) in [11, 12, 201, 203, 205, 208, 210, 213, 214, 101, 102, 104, 106, 109, 111, 113]:
			return -int(s["scheda"])
		return null
	nota("Voce %d" % n)
	var r = await _passi(passi)
	if r is Dictionary and r.has("vai"):
		return r["vai"]
	if r is Dictionary and r.has("foglio"):
		return -int(r["foglio"])
	if r is Dictionary and r.has("fine"):
		return null
	if int(s.get("scheda", 0)) in [3, 5, 11, 12, 14, 201, 203, 205, 208, 210, 213, 214, 101, 102, 104, 106, 109, 111, 113]:
		# una voce senza seguito sul Foglio 3: si torna alle Azioni del Foglio
		buchi.append(n)
		return -int(s["scheda"])
	return null

## Esegue una lista di passi. Restituisce null (prosegui), {"vai": n} oppure {"ancora": "scelta"|"tiro"}.
func _passi(passi: Array):
	for p in passi:
		var r = await _passo(p)
		if r != null:
			return r
	return null

func _passo(p: Dictionary):
	if vivi().is_empty():
		return {"vai": int(s["voce"])}   # tutti caduti: la partita finisce al giro successivo
	if p.has("t"):
		await _leggi(p["t"])
	elif p.has("vai") and p.size() == 1:
		return p
	elif p.has("foglio"):
		return p
	elif p.has("fine_atto"):
		return await _fine_atto(int(p["fine_atto"]), int(p.get("vai", 0)))
	elif p.has("fine") and p.size() == 1:
		return p
	elif p.has("se_traccia_min"):
		if int(s.get("traccia", 1)) >= int(p["se_traccia_min"][0]):
			return await _passi(p["se_traccia_min"][1])
	elif p.has("se_segni_min"):
		if s["segni"].size() >= int(p["se_segni_min"][0]):
			return await _passi(p["se_segni_min"][1])
	elif p.has("sole") or p.has("sole_zero") or p.has("ombre_riduci") or p.has("setup101") or p.has("setup102") or p.has("setup104") or p.has("sole104") or p.has("se_sole104") or p.has("sole104_ultimo") or p.has("giorno104") or p.has("vai_qui") or p.has("foglio_corrente") or p.has("scontro_astratto") or p.has("scavatori") or p.has("nome102") or p.has("memoria_tutti"):
		return await _passo_aoh(p)
	elif PASSI_SOL.any(func(k): return p.has(k)):
		return await _passo_sol(p)
	elif _passo2_conosce(p):
		return await _passo2(p)
	elif p.has("ancora"):
		return p
	elif p.has("se_chiave"):
		if _gruppo_ha(p["se_chiave"]) != p.has("non"):
			if p.has("passi"):
				return await _passi(p["passi"])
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
		if int(s["scheda"]) == 0:
			s["scheda"] = 1
		if p["pericolo"] == "":
			nota("Il modello Pericolo lascia il Foglio.")
		elif int(s["scheda"]) == 3:
			nota("I Fuorilegge di Bear Peak sono in: %s." % p["pericolo"])
		else:
			nota("L'assassino è in: %s." % p["pericolo"])
		aggiornato.emit()
	elif p.has("segnalino"):
		var dove: String = s["gruppo"] if p["segnalino"] == "qui" else p["segnalino"]
		# sul Foglio 3 uno spazio può avere più segnalini, se la voce non dice «se non ce n'è»
		if not s["segnalini"].has(dove) or ((int(s["scheda"]) == 3 or int(s["scheda"]) == 113) and not p.has("se_zero")) or p.has("forza"):
			s["segnalini"].append(dove)
			nota("Segnalino in: %s." % dove)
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
		var cfg_s: Dictionary = p["combatti"].duplicate()
		for k in s.get("tmp", {}):
			cfg_s[k] = s["tmp"][k]
		s["tmp"] = {}
		scontro = Scontro.new(self, cfg_s)
		s["scheda_prima"] = int(s["scheda"])
		s["scheda"] = int(p["combatti"].get("foglio", 2))
		aggiornato.emit()
		var vinto: bool = await scontro.esegui()
		var es: String = scontro.esito
		scontro = null
		aggiornato.emit()
		if vinto and es != "":
			return {"vai": int(es)}
		return {"vai": p["combatti"]["vittoria"] if vinto else p["combatti"]["sconfitta"]}
	elif p.has("fine_scontro"):
		s["scheda"] = 3 if int(s.get("scheda_prima", 0)) == 3 else 0
		for g in vivi():
			if g["pf"] <= 0:
				var d := rng.randi_range(1, g["div"])
				g["pf"] = min(g["pfmax"], d)
				nota("%s si riprende: tira il dado Divinum e torna a %d PF." % [g["nome"], g["pf"]])
		aggiornato.emit()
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
			if rq.has("senza_segnalino") and s["segnalini"].has(_qui(rq["senza_segnalino"])):
				attiva = false
				perche = "c'è già un segnalino in %s" % rq["senza_segnalino"]
			if rq.has("imprese_una"):
				var haimp := false
				for im in rq["imprese_una"]:
					if s.get("imprese", []).has(im):
						haimp = true
				if not haimp:
					attiva = false
					perche = "richiede l'Impresa %s" % " o ".join(rq["imprese_una"])
			if rq.has("terreno") and not Dati.terreni(str(s["gruppo"])).get(s["gruppo"], []).has(rq["terreno"]):
				attiva = false
				perche = "richiede %s" % Dati.NOMI_TERRENI[rq["terreno"]]
			if rq.has("spazio") and not rq["spazio"].any(func(x): return str(int(x)) == str(s["gruppo"])):
				attiva = false
				perche = "solo negli spazi %s" % ", ".join(rq["spazio"].map(func(x): return str(int(x))))
			if rq.has("senza_segnalini_in") and rq["senza_segnalini_in"].any(func(x): return s["segnalini"].has(str(int(x)))):
				attiva = false
				perche = "già fatto"
			if rq.has("c10") and not rq["c10"].all(_c10):
				attiva = false
				perche = str(rq.get("perche", "non ora"))
			if rq.has("senza_scavo") and s.get("scavato_sol", false):
				attiva = false
				perche = "già fatto"
			if rq.has("riposo") and not s.get("riposo_sol", false):
				attiva = false
				perche = "richiede un segnalino sul Riposo"
			if rq.has("marciume") and not vivi().any(func(x): return x.get("marciume", false)):
				attiva = false
				perche = "nessuno ha il Marciume Fioco"
			if rq.has("brill_min") and brill_totali() < int(rq["brill_min"]):
				attiva = false
				perche = "avete %d brill" % brill_totali()
			if rq.has("chiavi") and not _gruppo_ha(rq["chiavi"]):
				attiva = false
				perche = "richiede %s" % " o ".join(rq["chiavi"])
			if rq.has("senza_chiavi") and _gruppo_ha(rq["senza_chiavi"]):
				attiva = false
				perche = "non con %s" % " o ".join(rq["senza_chiavi"])
			if rq.has("brill_meno") and brill_totali() >= int(rq["brill_meno"]):
				attiva = false
				perche = "servono meno di %d brill in tutto il Gruppo" % int(rq["brill_meno"])
			if rq.has("cariche_paga") and int(s["cariche"]) < maxi(1, _costo_cariche(rq["cariche_paga"])):
				attiva = false
				perche = "serve almeno 1 carica della Corazza"
			if rq.has("cariche_min") and int(s["cariche"]) < int(rq["cariche_min"]):
				attiva = false
				perche = "serve almeno 1 carica della Corazza"
			if rq.has("cariche_max") and int(s["cariche"]) > int(rq["cariche_max"]):
				attiva = false
				perche = "servono %d cariche o meno" % int(rq["cariche_max"])
			if rq.has("cargo") and not s.get("cargo", []).has(rq["cargo"]):
				attiva = false
				perche = "richiede %s nel Carico" % rq["cargo"]
			if rq.has("gaze") and str(s.get("pericolo", "")) == "":
				attiva = false
				perche = "il Gazewraith non è in gioco"
			if rq.has("segno") and not s["segni"].has(rq["segno"]):
				attiva = false
				perche = "richiede %s nel Tracciato della Storia" % rq["segno"]
			if rq.has("oggetto") and not _possiede(rq["oggetto"]):
				attiva = false
				perche = "richiede %s" % rq["oggetto"]
			if rq.has("segno_o"):
				var qualcuno := false
				for sg in rq["segno_o"]:
					if s["segni"].has(sg):
						qualcuno = true
				if not qualcuno:
					attiva = false
					perche = "richiede una scoperta"
			if rq.has("senza_segno"):
				var elenco: Array = rq["senza_segno"] if rq["senza_segno"] is Array else [rq["senza_segno"]]
				for sg in elenco:
					if s["segni"].has(sg):
						attiva = false
						perche = "già fatto"
			if rq.has("missione") and not s["missioni"].has(_qui(rq["missione"])):
				attiva = false
				perche = "richiede una Missione in %s" % _qui(rq["missione"])
			if rq.has("segnalini_qui"):
				var quanti: int = s["segnalini"].count(s["gruppo"])
				if quanti < int(rq["segnalini_qui"][0]) or quanti > int(rq["segnalini_qui"][1]):
					attiva = false
					perche = "non con %d segnalini in questo spazio" % quanti
			if rq.has("senza_missione") and s["missioni"].has(_qui(rq["senza_missione"])):
				attiva = false
				perche = "c'è già una Missione qui"
			if rq.has("att_min"):
				var okm := false
				for g in vivi():
					if int(g["att"].get(rq["att_min"][0], 0)) >= int(rq["att_min"][1]):
						okm = true
				if not okm:
					attiva = false
					perche = "richiede %s %d o più" % [rq["att_min"][0], rq["att_min"][1]]
			if rq.has("segni_tra"):
				var cnt := 0
				for sg in rq["segni_tra"]["tra"]:
					if s["segni"].has(sg):
						cnt += 1
				if cnt < int(rq["segni_tra"]["min"]):
					attiva = false
					perche = "servono più sostenitori"
			if rq.has("segnalini_in_max") and s["segnalini"].count(rq["segnalini_in_max"][0]) > int(rq["segnalini_in_max"][1]):
				attiva = false
				perche = "troppi servitori in %s" % rq["segnalini_in_max"][0]
			if rq.has("segnalini_in") and s["segnalini"].count(rq["segnalini_in"][0]) < int(rq["segnalini_in"][1]):
				attiva = false
				perche = "servono più servitori in %s" % rq["segnalini_in"][0]
			if rq.has("alt"):
				var una := false
				for a in rq["alt"]:
					if a.has("chiavi") and _gruppo_ha(a["chiavi"]):
						una = true
					if a.has("oggetto") and _possiede(a["oggetto"]):
						una = true
					if a.has("segno") and s["segni"].has(a["segno"]):
						una = true
					if a.has("senza_segnalino") and not s["segnalini"].has(_qui(a["senza_segnalino"])):
						una = true
				if not una:
					attiva = false
					perche = "requisiti non soddisfatti"
			if rq.has("carta") and _carta_campo(rq["carta"]) == "":
				attiva = false
				perche = "richiede la carta %s" % rq["carta"]
			if rq.has("paga") and str(rq["paga"]) != "tutto":
				var costo: int = _costo(rq["paga"])
				if brill_totali() < costo:
					attiva = false
					perche = "costa %d brill, ne avete %d" % [costo, brill_totali()]
				else:
					perche = "costa %d brill" % costo
			var e: String = o["e"]
			for q in o["passi"]:
				if q.has("tiro"):
					e += "  (tiro su %s, difficoltà %d)" % [" o ".join(q["tiro"]["att"]), q["tiro"]["diff"]]
			if perche != "":
				e += "  (%s)" % perche
			ops.append({"e": e, "attiva": attiva})
		var i := await chiedi({"tipo": "scelta", "titolo": "Scegliete", "testo": "", "opzioni": ops})
		nota("Scelta: %s." % opzioni[i]["e"])
		var pagato: Dictionary = opzioni[i].get("rich", {})
		if pagato.has("cariche_paga"):
			var cp: int = _costo_cariche(pagato["cariche_paga"])
			s["cariche"] = maxi(0, int(s["cariche"]) - cp)
			nota("Pagate %d carica della Corazza (restano %d)." % [cp, int(s["cariche"])])
		if pagato.has("paga"):
			_paga(brill_totali() if str(pagato["paga"]) == "tutto" else _costo(pagato["paga"]))
		var r = await _passi(opzioni[i]["passi"])
		if r is Dictionary and r.get("ancora", "") == "scelta":
			continue
		return r
	return null

func _tiro_storia(t: Dictionary):
	while true:
		# chi tira: il Gruppo sceglie
		var ops := []
		var possono: Array = vivi()
		if t.has("solo"):
			possono = possono.filter(func(x): return t["solo"].any(func(c): return x["chiavi"].has(c)))
			if possono.is_empty():
				nota("Nessun Personaggio con %s: il tiro fallisce." % " o ".join(t["solo"]))
				s["succ"] = 0
				for e in t["esiti"]:
					if e.has("ko"):
						return await _passi(e["passi"])
				return null
		if t.has("solo_marciume"):
			possono = possono.filter(func(x): return x.get("marciume", false))
		if possono.is_empty():
			return {"vai": int(s["voce"])}
		for g in possono:
			ops.append({"e": "%s: %d dadi" % [g["nome"], _dadi_di(g, t)]})
		var soglie := []
		for e in t["esiti"]:
			if e.has("min"):
				soglie.append(_soglia(e["min"]))
		soglie.sort()
		var descr := "Tiro su %s, difficoltà %d. " % [" o ".join(t["att"]), t["diff"]]
		for b in t["bonus"]:
			if b.has("chiavi"):
				descr += "%+d dado con %s. " % [b["q"], ", ".join(b["chiavi"])]
			elif b.has("segno") and s["segni"].has(b["segno"]):
				descr += "%+d dadi grazie a %s nel Tracciato della Storia. " % [b["q"], b["segno"]]
			elif b.has("segnalino_qui") and s["segnalini"].has(s["gruppo"]):
				descr += "%+d dado per il segnalino in questo spazio. " % b["q"]
			elif b.has("per_segnalino") and s["segnalini"].has(s["gruppo"]):
				descr += "%+d dadi per i segnalini in questo spazio. " % (int(b["q"]) * int(s["segnalini"].count(s["gruppo"]) / int(b["per_segnalino"])))
			elif b.has("c10") and b["c10"].all(_c10):
				descr += "%+d dado: %s. " % [b["q"], b.get("nome", "")]
			elif b.has("meteo") and meteo() == int(b["meteo"]):
				descr += "%+d dadi: %s. " % [b["q"], meteo_nome()]
		descr += "Servono %s successi. Gli altri Personaggi con una delle parole chiave aiutano con i dadi del bonus." % " oppure ".join(soglie.map(func(x): return str(x)))
		if t.has("piu_offerte") and int(s["offerte"]) > 0:
			descr += " Le %d offerte lasciate qui valgono un successo ciascuna." % int(s["offerte"])
		var chi := 0
		if possono.size() > 1:
			chi = await chiedi({"tipo": "scelta", "titolo": "Chi tira?", "testo": descr, "opzioni": ops})
		var g: Dictionary = possono[chi]
		var extra_d := 0
		if t.has("extra_carica") and int(s["cariche"]) > 0:
			if await chiedi({"tipo": "scelta", "titolo": "Corazza Recuperata", "testo": "Pagate 1 carica per +%d dadi?" % int(t["extra_carica"]), "opzioni": [{"e": "Sì, pagate 1 carica"}, {"e": "No"}]}) == 0:
				s["cariche"] = int(s["cariche"]) - 1
				extra_d += int(t["extra_carica"])
		if t.has("extra_se_segno") and s["segni"].has(t["extra_se_segno"][0]):
			extra_d += int(t["extra_se_segno"][1])
		s["ultimo_tiratore"] = g["nome"]
		var diff_t: int = int(t["diff"])
		if t.has("diff_se_segno") and s["segni"].has(t["diff_se_segno"][0]):
			diff_t = int(t["diff_se_segno"][1])
		if t.has("diff_se_chiave") and g["chiavi"].has(t["diff_se_chiave"][0]):
			diff_t = int(t["diff_se_chiave"][1])
		var res: Dictionary = await tira({"chi": g, "att": t["att"], "diff": diff_t, "bonus": t["bonus"], "aiuti": true, "extra": extra_d,
			"soglia": soglie[0] if not soglie.is_empty() else 1, "titolo": descr})
		if t.has("piu_offerte"):
			res["succ"] += int(s["offerte"])
		s["succ"] = int(res["succ"])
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
	if str(m) == "M":
		return int(ceil(n_pg() / 2.0))
	if str(m).begins_with("C+"):
		return n_pg() + int(str(m).substr(2))
	if str(m).begins_with("C"):
		return n_pg() * (int(str(m).substr(1)) if str(m).length() > 1 else 1)
	return int(m)

func _mod(g: Dictionary, bonus: Array) -> int:
	var n := 0
	for b in bonus:
		if b.has("per_segnalino"):
			n += int(b["q"]) * int(s["segnalini"].count(s["gruppo"]) / int(b["per_segnalino"]))
			continue
		if b.has("c10"):
			if b["c10"].all(_c10):
				n += int(b["q"])
			continue
		if b.has("segno"):
			if s["segni"].has(b["segno"]):
				n += int(b["q"])
			continue
		if b.has("marciume"):
			if g.get("marciume", false):
				n += int(b["q"])
			continue
		if b.has("segnalino_qui"):
			if s["segnalini"].has(s["gruppo"]):
				n += int(b["q"])
			continue
		if b.has("meteo"):
			if meteo() == int(b["meteo"]):
				n += int(b["q"])
			continue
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
					if int(b["q"]) > 0 and b.has("chiavi"):
						for c in b["chiavi"]:
							if h["chiavi"].has(c):
								k += 1
								break
				if k > 0:
					gruppi.append({"pg": h, "valori": _lancia(k)})
	var div := 0
	if spec.get("div", false):
		div = rng.randi_range(1, int(spec.get("div_dado", g["div"])))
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
	s["usato_div"] = div > 0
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
		"brill":
			g["brill"] = max(0, g["brill"] + q)
			nota("%s guadagna %d brill." % [g["nome"], q])
		"fato":
			g["fato"] = min(10, g["fato"] + q)
		"sunbleached":
			if g.get("sunbleached", false):
				g["ferite"] += q
				nota("%s ottiene una Condizione Ferita." % g["nome"])
			else:
				g["sunbleached"] = true
				nota("%s diventa Sunbleached." % g["nome"])
		"esp":
			g["esp"] += q
			nota("%s ottiene %d Esperienza." % [g["nome"], q])
			# il segnalino raggiunge la tessera Avanzamento: la tessera va nella Sacca e si riparte da zero
			while g["esp"] >= _soglia_esp(g):
				g["esp"] -= _soglia_esp(g)
				g["avanz"] = int(g.get("avanz", 0)) + 1
				nota("%s ha un Avanzamento da assegnare al prossimo Accampamento." % g["nome"])
		"cura":
			g["pf"] = min(g["pfmax"], g["pf"] + q)
		"scarta_condizione":
			if g["ferite"] > 0:
				g["ferite"] -= 1
				nota("%s scarta una Condizione Ferita." % g["nome"])
			elif g["traumi"] > 0:
				g["traumi"] -= 1
				nota("%s scarta una Condizione Trauma." % g["nome"])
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
		"scarta_terrore":
			var tolti: int = min(q, int(g["terrore"]))
			g["terrore"] -= tolti
			nota("%s scarta %d Terrore." % [g["nome"], tolti])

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

## ---------- Atto 2: Foglio 3, Tempo, Missioni, Accampamento, Segreti ----------

const DNG_NOMI := ["Basso", "Moderato", "Alto", "Critico"]
const PASSI_SOL := ["imprese_sol", "perdi_pf_chiavi", "setup_sol1", "tempo_sol", "giorni_sol_avanza", "gruppo_in_sol", "se_meteo", "dado_tab", "nota",
	"preparazione_sol", "gruppo_scelta_sol", "aquilone_verso", "caduta_sol", "ponte_sol", "spore_sol", "cura_marciume", "scegli_operatore", "arco_elettrico", "tempo_tempesta", "giorni_via", "mercato_sol", "oggetto_da", "se_pg_min", "terrore_ultimo", "brill_perdi_pg", "scarta_ciascuno", "fine_foglio_sol",
	"settimane", "segnalini_tranne_uno", "giorno_enigma", "se_giorni_enigma_max", "setup_sol3", "terrore_con", "se_spazio", "adiacente_sol", "riposo_libero", "senza_chiavi_sol", "compra_sol", "tiro_ognuno", "tiro_somma", "perdi_impresa", "ferita_minore", "danni_scelto", "ferita_scelta", "trauma_tutti", "perdi_pf_mob", "fungo_sol", "nebbia_sol", "se_qui_min", "se_qui_max", "obelisco_sol", "bonus_terreno", "fiume_sol", "spazio_sol", "marciume_via",
	"setup_sol14", "allarme14", "guardie14", "pattuglia14", "nascondersi14", "fuga14", "passaggio14", "via_segn14", "gettoni14", "attraversa14", "uccidi14", "uccisi_s14", "assorbi14", "ruba14", "pesca_rari14", "vigilia14", "via_skeev14", "fine_campagna14",
	"setup_sol13", "svuota13", "oggetto13", "favori_uno13", "ferite13", "somma13", "ognuno13", "mare13", "perdi_dado13", "fato_oggetto13", "cura_meta13", "barca13", "terrore_uno13", "pf_marciume13", "terrore_marciume13", "aiuto13", "settimana_indietro13", "duello13", "neve13", "reliquia13", "effetto_ultimo13",
	"setup_sol10", "fiducia10", "fiducia_scelta10", "tensione10", "eventi10", "a_evento10", "evento690", "se_non_evento10", "se_fid_max10", "climax10", "metti10", "togli10", "se_c10", "primo10", "infetta10", "se_infetti10", "se_marciume10", "brill_meta10", "dono10", "cura_cond10", "prova_luce10", "ritmo10", "fid_terrori10", "perde_ninnolo10", "ritrova10", "preparativi10", "pronti10", "se_pronti_zero10", "sacca10", "equip10", "fine_prep10", "fato_zero2",
	"imprese_piu", "carta_campo_sol", "setup_sol8", "mese_caccia", "caccia_sol", "danni_c_sol", "gruppo_spazio8", "pf_pieni_sol", "scava_brill", "terrore_meno_sol", "cura_scelta_sol", "marciume_tiro", "pesca_compra", "tiro_maggioranza", "perdi_impresa_se", "pg_campo", "foglio_sol",
	"marca_sol", "smarca_sol", "varco_sol", "se_varco", "candele_avanza", "candele_metti", "tiro_pg", "tiro_minimo", "setup_sol4", "se_statue_bloccate", "tavola_dei", "oggetto_o", "gruppo_spazio", "pericolo_spazio", "se_senza_segnalino_qui", "se_U_senza_segnalino", "leve_sol", "se_pericolo_in_gioco", "pf_tiratore", "pace_sol", "se_statica_max", "se_statica_min", "se_seme", "via_da_sol4"]
const PASSI2 := ["imprese_sol", "perdi_pf_chiavi", "nota", "setup_sol1", "tempo_sol", "se_meteo", "dado_tab", "gruppo_in_sol", "giorni_sol_avanza", "fato_zero", "reliquia111", "splendore111", "strisciare111", "setup111", "pers111", "perdi_pf_ultimo", "gruppo_ombra113", "gruppo_non_ombra113", "se_tre_condizioni", "se_segnalini_n", "danger_prog", "setup113", "tempo_passa", "gaze_pone", "gaze_via", "evil_azzera", "trasporto", "cargo_pone", "cargo_togli", "se_cargo", "se_gaze", "gruppo_adiacente113", "se_gaze_lontano", "quest_pone", "enigma12", "cura_div", "se_fugace_max", "carica_o_dng", "dng_set", "dng_prog", "dng_riduci", "dng_stress", "cariche", "dng_via", "setup109", "allerta", "se_div_min", "se_dado_div", "terrore_se_zero", "terrore_per_oggetto", "limbo", "limbo_azzera", "sunbleached_via", "tempo_imposta", "tempo", "tempo_via", "se_giorni", "se_senza_tempo", "missione", "missione_via", "se_missione", "se_due",
	"segnalini_via", "brill", "oggetto_casuale", "perde", "ottieni_carta", "se_ha", "se_piu", "se_luogo", "divinum", "pericolo_dado", "se_pericolo",
	"campo", "campo_carte", "scontro_scavatori", "gruppo_ripristina", "se_senza_gruppo", "pericolo_zero", "segreto", "segreti", "se_offerte_meno", "offerta", "tiro_div", "tiro_ciascuno", "ferite_divise", "perdi_pf", "cura_ferita",
	"ora_imposta", "ora", "se_ora", "pista", "brill_succ", "negozio", "vendi", "paga", "dai_oggetto", "se_segnalini_meno", "effetto_senza", "p_se_ha", "perdi_pf_att", "togli_segno", "tmp", "tmp_succ", "perdi_oggetto", "oggetto_unico", "scarta_scelto", "rapido", "dado_mob", "ferita_tiratore", "cunicolo", "cunicolo_vai", "togli_segni", "terrore_senza", "foglio9", "se_oggetto", "se_senza_oggetto", "brill_perdi", "cunicolo_azzera", "manuale_p", "viaggio11", "se_uno", "vola11", "ter12", "servitori_via", "se_sostegno", "se_dado", "gruppo_adiacente", "servitori_raccogli", "se_servitori_qui", "se_servitori_tot", "candele", "servitori_verso", "servitori_muovi", "servitori_ridistribuisci", "servitori_pone", "servitori_in", "segnalini_via_qui", "segnalini_due_se_zero", "se_senza_pericolo", "se_brill_max", "pericoli_sposta", "pericoli", "pericolo_via_qui", "se_pericolo_foglio", "setup14", "sopr_pool", "sopr_pool_chiedi", "sopr_perdi", "vuoto_qui", "se_vuoto_qui", "bordo_apri", "gruppo_oltre", "collisione14", "crolla14", "se_sopr_tot", "div_piu", "fine_avventura", "impresa", "se_impresa"]

func _passo2_conosce(p: Dictionary) -> bool:
	for k in PASSI2:
		if p.has(k):
			return true
	return false

func _qui(l) -> String:
	return s["gruppo"] if str(l) == "qui" else str(l)

func _soglia_esp(g: Dictionary) -> int:
	return 2 if int(g.get("avanz", 0)) + g.get("avanzamenti", []).size() == 0 else 3

func brill_totali() -> int:
	var n := 0
	for g in vivi():
		n += int(g["brill"])
	return n

func _costo(c) -> int:
	return n_pg() if str(c) == "C" else int(c)

func _paga(q: int) -> void:
	var resto := q
	while resto > 0 and brill_totali() > 0:
		var ricco: Dictionary = vivi()[0]
		for g in vivi():
			if g["brill"] > ricco["brill"]:
				ricco = g
		ricco["brill"] -= 1
		resto -= 1
	if q > 0:
		nota("Pagate %d brill." % q)
	aggiornato.emit()

func _carta_campo(en: String) -> String:
	for c in s.get("carte_campo", []):
		if Dati.CAMPO.has(c) and (Dati.CAMPO[c].get("en", "") == en or c == en):
			return c
	return ""

func _possiede(nome: String) -> bool:
	for g in vivi():
		if g["zaino"].has(nome):
			return true
	return false

func _dai_oggetto(nome: String) -> void:
	var i := 0
	if n_pg() > 1:
		i = await chiedi({"tipo": "scelta", "titolo": "Oggetto ottenuto", "testo": "Ottenete: %s. Chi lo prende?" % nome, "opzioni": vivi().map(func(g): return {"e": g["nome"]})})
	vivi()[i]["zaino"].append(nome)
	nota("%s prende: %s." % [vivi()[i]["nome"], nome])
	aggiornato.emit()

## Negozio: si estrae un Oggetto a caso per ogni gruppo indicato [rarità, tipo]; si può comprare ognuno al prezzo dato.
func _negozio(spec: Dictionary) -> void:
	var merce := []
	if spec.has("tutti"):
		merce = Dati.pool(spec["tutti"][0], spec["tutti"][1]).filter(func(n): return not _possiede(n))
	for gr in spec.get("estrai", []):
		var cand: Array = Dati.pool(gr[0], gr[1]).filter(func(n): return not _possiede(n) and not merce.has(n))
		if not cand.is_empty():
			merce.append(cand[rng.randi() % cand.size()])
	var prezzo: int = int(spec.get("prezzo", 2))
	while not merce.is_empty():
		var ops := []
		for n in merce:
			ops.append({"e": "Comprate: %s (%d brill)" % [n, prezzo], "attiva": brill_totali() >= prezzo})
		ops.append({"e": "Non comprate altro"})
		var i := await chiedi({"tipo": "scelta", "titolo": "Negozio", "testo": "Avete %d brill. Il resto della merce tornerà nella scatola." % brill_totali(), "opzioni": ops})
		if i >= merce.size():
			break
		_paga(prezzo)
		await _dai_oggetto(merce[i])
		merce.remove_at(i)
		if spec.get("una_volta", false):
			break

## Vendita: ogni Oggetto non base viene ceduto per 1 brill.
func _vendi(valore: int) -> void:
	while true:
		var ops := []
		var chi := []
		for g in vivi():
			for n in g["zaino"]:
				if Dati.rarita(n) in ["C", "U", "R"]:
					ops.append({"e": "%s vende: %s (+%d brill)" % [g["nome"], n, valore]})
					chi.append([g, n])
		ops.append({"e": "Non vendete altro"})
		if chi.is_empty():
			nota("Non avete Oggetti da vendere.")
			return
		var i := await chiedi({"tipo": "scelta", "titolo": "Vendita", "testo": "Oggetti non base e non di Missione.", "opzioni": ops})
		if i >= chi.size():
			return
		chi[i][0]["zaino"].erase(chi[i][1])
		chi[i][0]["brill"] += valore
		nota("%s vende %s e guadagna %d brill." % [chi[i][0]["nome"], chi[i][1], valore])
		aggiornato.emit()

## Avanza il segnalino Ora del giorno. All'Alba il tempo è scaduto e si va alla voce 700.
func _ora(q: int) -> Variant:
	var prima := int(s.get("ora", -1))
	if prima < 0:
		return null
	var fine: int = 6 if int(s.get("scheda", 0)) == 8 else 5
	s["ora"] = clampi(prima + q, 0, fine)
	nota("L'Ora del giorno avanza: %s." % Dati.ORE[s["ora"]])
	aggiornato.emit()
	if s["ora"] >= fine and prima < fine:
		return {"vai": 701 if fine == 6 else 700}
	return null

func _tempo(q: int) -> void:
	if int(s.get("candele", -1)) >= 0:
		s["candele"] = clampi(int(s["candele"]) - q, 0, 9)
		nota("Il Gettone Tempo avanza: restano %d candele." % s["candele"])
		aggiornato.emit()
		return
	if int(s["giorni"]) < 0:
		return
	s["giorni"] = clampi(int(s["giorni"]) - q, 0, 12)
	if q > 0:
		nota("Il Tempo avanza: %s." % ("è alla Fine" if s["giorni"] == 0 else "restano %d giorni" % s["giorni"]))
	else:
		nota("Il Tempo arretra: restano %d giorni." % s["giorni"])
	aggiornato.emit()

func _fine_atto(n: int, poi: int):
	s["scheda"] = 0
	s["gruppo"] = ""
	s["pericolo"] = ""
	s["pericoli"] = []
	s["candele"] = -1
	s["crolli"] = []
	s["vuoti"] = []
	s["bordi"] = []
	s["pool"] = 0
	s["ter12"] = []
	s["riposi"] = 0
	s["segnalini"] = []
	s["missioni"] = []
	s["offerte"] = 0
	if n == 2:
		# restano nel Tracciato della Storia solo i segni da T a Z
		s["segni"] = s["segni"].filter(func(x): return str(x) >= "T")
	s["atto"] = n + 1
	aggiornato.emit()
	if not Dati.copione.has(str(poi)):
		s["voce"] = poi
		return {"fine": 1}
	s["voce"] = poi
	await _salva(s.duplicate(true))
	var i := await chiedi({"tipo": "scelta", "titolo": "Fine dell'Atto %d" % n,
		"testo": "Complimenti! Avete completato l'Atto %d del Capitolo I. L'Atto %d può durare da una a tre ore: prima di proseguire, assicuratevi di avere tempo e che nessuno sia stanco. La campagna è salvata con il codice %s." % [n, n + 1, codice],
		"opzioni": [{"e": "Continuate con l'Atto %d" % (n + 1)}, {"e": "Fermatevi e riprendete più tardi"}]})
	if i == 1:
		pausa = true
		return {"fine": 1}
	return {"vai": poi}

func _passo2(p: Dictionary):
	if p.has("ora_imposta"):
		s["ora"] = int(p["ora_imposta"])
		nota("Il segnalino Ora del giorno è su %s." % Dati.ORE[s["ora"]])
		aggiornato.emit()
	elif p.has("ora"):
		var q: int = int(p["ora"])
		if p.has("meno_succ"):
			q = max(0, q - int(s["succ"]))
		return _ora(q)
	elif p.has("se_ora"):
		var o := int(s.get("ora", -1))
		if o >= int(p["se_ora"]) and o <= int(p.get("fino", 99)):
			if p.has("passi"):
				return await _passi(p["passi"])
			return {"vai": p["vai"]}
	elif p.has("se_senza_pericolo"):
		if s.get("pericoli", []).is_empty():
			return {"vai": p["se_senza_pericolo"]}
	elif p.has("se_brill_max"):
		if brill_totali() - n_pg() <= int(p["se_brill_max"]):
			return {"vai": p["vai"]}
	elif p.has("pericoli_sposta"):
		var pr2: Array = s.get("pericoli", [])
		for k in pr2.size():
			if p["pericoli_sposta"].has(pr2[k]):
				var vic2: Array = Dati.vicini(pr2[k], 11)
				var ops2 := []
				for l in vic2:
					ops2.append({"e": l, "luogo": l})
				var j2 := await chiedi({"tipo": "casella", "titolo": "Spostate il Pericolo", "testo": "Il Pericolo in %s si sposta in uno spazio collegato." % pr2[k], "opzioni": ops2})
				nota("Il Pericolo va da %s a %s." % [pr2[k], vic2[j2]])
				pr2[k] = vic2[j2]
		s["pericoli"] = pr2
		aggiornato.emit()
	elif p.has("viaggio11"):
		s["viaggio11"] = true
	elif p.has("manuale_p"):
		await chiedi({"tipo": "leggi", "titolo": "Manuale del Giocatore, P%d" % int(p["manuale_p"]),
			"testo": "La storia prosegue al paragrafo P%d del Manuale del Giocatore. Quel capitolo non è ancora nel gioco: per ora leggetelo sul Manuale e poi continuate." % int(p["manuale_p"]),
			"opzioni": [{"e": "Continua"}]})
	elif p.has("p_se_ha"):
		if _possiede(p["p_se_ha"]):
			await chiedi({"tipo": "leggi", "titolo": "Manuale del Giocatore, P%d" % int(p["p"]),
				"testo": "Avete l'Oggetto %s: la storia prosegue al paragrafo P%d del Manuale del Giocatore. Quel capitolo non è ancora nel gioco: per ora leggetelo sul Manuale e poi continuate." % [p["p_se_ha"], int(p["p"])],
				"opzioni": [{"e": "Continua"}]})
	elif p.has("se_segnalini_n"):
		if s["segnalini"].count(s["gruppo"]) == int(p["se_segnalini_n"]):
			return await _passi(p["passi"])
	elif p.has("se_segnalini_meno"):
		if s["segnalini"].count(s["gruppo"]) < int(p["se_segnalini_meno"]):
			if p.has("passi"):
				return await _passi(p["passi"])
			return {"vai": p["vai"]}
	elif p.has("effetto_senza"):
		var spec: Dictionary = p["effetto_senza"]
		for g in vivi():
			var esente := false
			for c in spec["chiavi"]:
				if g["chiavi"].has(c):
					esente = true
			if not esente:
				var qq: int = int(spec["q"])
				if spec.has("grande") and g["chiavi"].has("Grande"):
					qq = int(spec["grande"])
				await effetto(g, spec["tipo"], qq)
	elif p.has("paga"):
		_paga(_costo(p["paga"]))
	elif p.has("dai_oggetto"):
		await _dai_oggetto(str(p["dai_oggetto"]))
	elif p.has("negozio"):
		await _negozio(p["negozio"])
	elif p.has("vendi"):
		await _vendi(int(p["vendi"]))
	elif p.has("pista"):
		if not s.has("piste"):
			s["piste"] = []
		if not s["piste"].has(p["pista"]):
			s["piste"].append(p["pista"])
			nota("Nuova pista: %s" % p["pista"])
			aggiornato.emit()
	elif p.has("brill_succ"):
		for k in int(s["succ"]) * int(p["brill_succ"]):
			var povero: Dictionary = vivi()[0]
			for g in vivi():
				if g["brill"] < povero["brill"]:
					povero = g
			povero["brill"] += 1
		nota("Guadagnate %d brill." % (int(s["succ"]) * int(p["brill_succ"])))
		aggiornato.emit()
	elif p.has("dng_set"):
		s["dng"] = int(p["dng_set"])
		nota("Segnalino Pericolo: %s." % DNG_NOMI[s["dng"]])
		aggiornato.emit()
	elif p.has("carica_o_dng"):
		if int(s["cariche"]) > 0 and await chiedi({"tipo": "scelta", "titolo": "Dovete pagare", "testo": "Pagate 1 carica della Corazza oppure fate avanzare il Pericolo di 1.", "opzioni": [{"e": "Pagate 1 carica"}, {"e": "Il Pericolo avanza di 1"}]}) == 0:
			s["cariche"] = int(s["cariche"]) - 1
			nota("Pagate 1 carica (restano %d)." % int(s["cariche"]))
		else:
			await _passi([{"dng_prog": 1}])
		aggiornato.emit()
	elif p.has("enigma12"):
		await _enigma12(p["enigma12"])
	elif p.has("cura_div"):
		for g in vivi():
			var rd := _tira_div(g)
			g["pf"] = min(g["pfmax"], g["pf"] + rd)
			nota("%s tira il Divinum (%d) e recupera %d PF." % [g["nome"], rd, rd])
		aggiornato.emit()
	elif p.has("se_fugace_max"):
		if int(s.get("fugace", 0)) <= int(p["se_fugace_max"]):
			return await _passi(p["passi"])
	elif p.has("dng_via"):
		s["dng"] = -1
		aggiornato.emit()
	elif p.has("dng_prog"):
		if int(s["dng"]) >= 0 and int(s["dng"]) < 3:
			s["dng"] = int(s["dng"]) + int(p["dng_prog"])
			nota("Il Pericolo avanza: %s." % DNG_NOMI[min(3, s["dng"])])
			s["dng"] = min(3, s["dng"])
		aggiornato.emit()
	elif p.has("dng_riduci"):
		s["dng"] = max(0, int(s["dng"]) - int(p["dng_riduci"]))
		nota("Il Pericolo arretra: %s." % DNG_NOMI[s["dng"]])
		aggiornato.emit()
	elif p.has("cariche"):
		var c: Dictionary = p["cariche"] if p["cariche"] is Dictionary else {"q": int(p["cariche"])}
		if c.has("imposta"):
			s["cariche"] = int(c["imposta"])
		else:
			s["cariche"] = max(0, int(s["cariche"]) + int(c.get("q", 0)))
		nota("Cariche della Corazza Recuperata: %d." % int(s["cariche"]))
		aggiornato.emit()
	elif p.has("dng_stress"):
		# inseguitori alle calcagna: a Critico si paga una carica per tornare a Basso (o, se indicato, si subisce il danno)
		var d: Dictionary = p["dng_stress"]
		var crit: bool = int(s["dng"]) >= 3
		var applica := false
		if crit:
			if int(s["cariche"]) > 0 and (not d.has("scelta") or await chiedi({"tipo": "scelta", "titolo": "Gli inseguitori sono addosso", "testo": "Pagate 1 carica per tornare a Basso, oppure subite le conseguenze e passate a Moderato?", "opzioni": [{"e": "Pagate 1 carica (Basso)"}, {"e": "Subite le conseguenze (Moderato)"}]}) == 0):
				s["cariche"] = int(s["cariche"]) - 1
				s["dng"] = 0
				nota("Pagate 1 carica: il Pericolo torna a Basso.")
			else:
				applica = true
		elif d.get("altrimenti", false):
			applica = true
		if applica:
			s["dng"] = 1
			for g in vivi():
				if d.has("hp"):
					g["pf"] = max(1, g["pf"] - int(d["hp"]))
					nota("%s perde %d PF." % [g["nome"], int(d["hp"])])
				if d.has("ter"):
					await effetto(g, "terrore", int(d["ter"]))
			nota("Il Pericolo passa a Moderato.")
		aggiornato.emit()
	elif p.has("tempo_imposta"):
		s["giorni"] = int(p["tempo_imposta"])
		nota("Segnalino Tempo: %d giorni per arrivare a Whitewell." % s["giorni"])
		aggiornato.emit()
	elif p.has("tempo_via"):
		s["giorni"] = -1
		nota("Il segnalino Tempo viene tolto.")
		aggiornato.emit()
	elif p.has("tempo"):
		_tempo(int(p["tempo"]))
	elif p.has("se_giorni"):
		if int(s["giorni"]) >= int(p["se_giorni"]):
			return {"vai": p["vai"]}
	elif p.has("se_senza_tempo"):
		if int(s["giorni"]) < 0:
			return {"vai": p["vai"]}
	elif p.has("missione"):
		var l := _qui(p["missione"])
		if not s["missioni"].has(l):
			s["missioni"].append(l)
			nota("Missione in: %s." % l)
			aggiornato.emit()
	elif p.has("missione_via"):
		s["missioni"].erase(_qui(p["missione_via"]))
		aggiornato.emit()
	elif p.has("se_missione"):
		if s["missioni"].has(_qui(p["se_missione"])) != p.has("non"):
			return {"vai": p["vai"]}
	elif p.has("segnalini_via_qui"):
		s["segnalini"].erase(s["gruppo"])
		aggiornato.emit()
	elif p.has("segnalini_due_se_zero"):
		if not s["segnalini"].has(s["gruppo"]):
			s["segnalini"].append(s["gruppo"])
			s["segnalini"].append(s["gruppo"])
			aggiornato.emit()
	elif p.has("impresa"):
		if not s.has("imprese"):
			s["imprese"] = []
		if not s["imprese"].has(p["impresa"]):
			s["imprese"].append(p["impresa"])
			nota("Ottenete l'Impresa: %s." % p["impresa"])
	elif p.has("se_impresa"):
		if s.get("imprese", []).has(p["se_impresa"]):
			return await _passi(p["passi"])
	elif p.has("div_piu"):
		for g in vivi():
			for k in int(p["div_piu"]):
				_migliora_divinum(g)
	elif p.has("fine_avventura"):
		for g in vivi():
			await effetto(g, "esp", 2)
			g["terrore"] = 0
			g["favori"] = 0
			g["ferite"] = 0
			g["traumi"] = 0
			g["pf"] = g["pfmax"]
			for o in ["Mappa Vestigiale", "Berretto di Pelliccia Cerimoniale", "Cerchietto alla Moda", "Veste Formale", "Scarpe Eleganti", "Insegne Preziose", "Talismano Salvavita", "Corazza Recuperata"]:
				g["zaino"].erase(o)
		s["segni"] = []
		s["fine_avventura"] = true
		s["finito"] = true
		aggiornato.emit()
		return {"fine": 1}
	elif p.has("setup14"):
		_setup14(int(p["setup14"]))
	elif p.has("sopr_pool"):
		s["pool"] = int(s.get("pool", 0)) + int(p["sopr_pool"])
		nota("Riserva dei Sopravvissuti: %d." % s["pool"])
		aggiornato.emit()
	elif p.has("sopr_pool_chiedi"):
		var ops14: Array = []
		for k in 6:
			ops14.append({"e": "%d" % k})
		var i14 := await chiedi({"tipo": "scelta", "titolo": "Carte Incantesimo", "testo": "Il Personaggio scelto capovolge le proprie carte Azione «Incantesimo»: quante sono?", "opzioni": ops14})
		s["pool"] = int(s.get("pool", 0)) + i14
		nota("Aggiungete %d Sopravvissuti alla riserva (ora %d)." % [i14, s["pool"]])
		aggiornato.emit()
	elif p.has("sopr_perdi"):
		s["pool"] = max(0, int(s.get("pool", 0)) - int(p["sopr_perdi"]))
		aggiornato.emit()
	elif p.has("vuoto_qui"):
		if not s["vuoti"].has(s["gruppo"]):
			s["vuoti"].append(s["gruppo"])
		nota("Segnalino Spazio Vuoto in: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("se_vuoto_qui"):
		if s["vuoti"].has(s["gruppo"]):
			return {"vai": p["se_vuoto_qui"]}
	elif p.has("bordo_apri"):
		if not s["bordi"].has(int(p["bordo_apri"])):
			s["bordi"].append(int(p["bordo_apri"]))
		nota("Segnalino Spazio Vuoto sulla linea tratteggiata: il passaggio è aperto.")
		aggiornato.emit()
	elif p.has("gruppo_oltre"):
		for b in Dati.BORDI14:
			if int(b[2]) == int(p["gruppo_oltre"]):
				s["gruppo"] = b[1] if s["gruppo"] == b[0] else b[0]
		nota("Il Gruppo passa dall'altra parte: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("collisione14"):
		await _collisione14(p["collisione14"] == "sempre")
	elif p.has("crolla14"):
		await _crolla14()
	elif p.has("se_sopr_tot"):
		var tot14: int = int(s.get("pool", 0))
		nota("Sopravvissuti salvati: %d." % tot14)
		for r14 in p["se_sopr_tot"]:
			if tot14 >= int(r14["da"]) and tot14 <= int(r14["a"]):
				return await _passi(r14["passi"])
	elif p.has("candele"):
		s["candele"] = int(p["candele"])
		nota("Gettone Tempo impostato a %d candele." % s["candele"])
		aggiornato.emit()
	elif p.has("servitori_verso"):
		_servitori_verso()
	elif p.has("servitori_muovi"):
		await _servitori_muovi(int(p["servitori_muovi"]["n"]), int(p["servitori_muovi"]["k"]))
	elif p.has("servitori_ridistribuisci"):
		_servitori_ridistribuisci(int(p["servitori_ridistribuisci"]))
	elif p.has("servitori_pone"):
		for l in p["servitori_pone"].keys():
			for k in int(p["servitori_pone"][l]):
				s["segnalini"].append(l)
		aggiornato.emit()
	elif p.has("servitori_in"):
		await _servitori_in(int(p["servitori_in"]["n"]), p["servitori_in"]["verso"])
	elif p.has("se_dado"):
		var dd := rng.randi_range(1, int(p["se_dado"]["facce"]))
		nota("Tiro di un D%d: %d." % [p["se_dado"]["facce"], dd])
		if dd >= int(p["se_dado"]["min"]):
			return {"vai": p["se_dado"]["vai"]}
	elif p.has("gruppo_adiacente"):
		var vic12: Array = Dati.vicini(s["gruppo"], 12)
		var ops12: Array = vic12.map(func(l): return {"e": l, "luogo": l})
		var j12 := await chiedi({"tipo": "casella", "titolo": "Spostatevi", "testo": "Toccate uno spazio adiacente.", "opzioni": ops12})
		s["gruppo"] = vic12[j12]
		aggiornato.emit()
	elif p.has("servitori_raccogli"):
		var qui12: String = s["gruppo"]
		var nuovi12 := []
		for l in s["segnalini"]:
			nuovi12.append(qui12 if Dati.vicini(qui12, 12).has(l) else l)
		s["segnalini"] = nuovi12
		aggiornato.emit()
	elif p.has("se_servitori_qui"):
		if s["segnalini"].count(s["gruppo"]) >= int(p["se_servitori_qui"]):
			return await _passi(p["passi"])
	elif p.has("se_servitori_tot"):
		var tot12: int = s["segnalini"].size()
		if p["se_servitori_tot"].has(str(tot12)):
			return {"vai": int(p["se_servitori_tot"][str(tot12)])}
		return {"vai": int(p["se_servitori_tot"]["altro"])}
	elif p.has("ter12"):
		s["ter12"] = p["ter12"].duplicate()
		nota("I sostegni %s non contano più." % ", ".join(p["ter12"]))
	elif p.has("servitori_via"):
		s["segnalini"] = []
		aggiornato.emit()
	elif p.has("se_sostegno"):
		var ter12: Array = s.get("ter12", [])
		var disp := 0
		var marcati := 0
		for sg in ["1", "2", "3", "4", "5", "6"]:
			if ter12.has(sg):
				continue
			disp += 1
			if s["segni"].has(sg):
				marcati += 1
		nota("Sostegno dei patrizi: %d su %d." % [marcati, disp])
		if marcati * 2 >= disp:
			if not s["segni"].has("K"):
				s["segni"].append("K")
			return {"vai": int(p["se_sostegno"]["ok"])}
		return {"vai": int(p["se_sostegno"]["no"])}
	elif p.has("se_uno"):
		if s["segnalini"].count(_qui(p["se_uno"])) == 1:
			return {"vai": p["vai"]}
	elif p.has("vola11"):
		var ops11 := []
		for l in Dati.LUOGHI11.keys():
			ops11.append({"e": l, "luogo": l})
		var j11 := await chiedi({"tipo": "casella", "titolo": "Macchina volante", "testo": "Toccate lo spazio di arrivo.", "opzioni": ops11})
		s["gruppo"] = ops11[j11]["e"]
		nota("Il Gruppo atterra in %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("se_due"):
		if s["segnalini"].count(_qui(p["se_due"])) >= 2:
			return await _passi(p["passi"])
	elif p.has("segnalini_via"):
		s["offerte"] = 0
		aggiornato.emit()
	elif p.has("brill"):
		if str(p["brill"]) == "via":
			for g in vivi():
				g["brill"] = 0
			nota("Tutti i Personaggi perdono i loro brill.")
		else:
			var povero: Dictionary = vivi()[0]
			for k in int(p["brill"]):
				for g in vivi():
					if g["brill"] < povero["brill"]:
						povero = g
				povero["brill"] += 1
			nota("Ottenete %d brill." % int(p["brill"]))
		aggiornato.emit()
	elif p.has("brill_perdi"):
		for k in int(p["brill_perdi"]):
			var ricco: Dictionary = vivi()[0]
			for g in vivi():
				if g["brill"] > ricco["brill"]:
					ricco = g
			if ricco["brill"] > 0:
				ricco["brill"] -= 1
		nota("Perdete %d brill." % int(p["brill_perdi"]))
		aggiornato.emit()
	elif p.has("oggetto_casuale"):
		var o: String = Dati.OGGETTI_COMUNI[rng.randi() % Dati.OGGETTI_COMUNI.size()]
		var i := 0
		if n_pg() > 1:
			i = await chiedi({"tipo": "scelta", "titolo": "Oggetto ottenuto", "testo": "Ottenete: %s. Chi lo prende?" % o, "opzioni": vivi().map(func(g): return {"e": g["nome"]})})
		vivi()[i]["zaino"].append(o)
		nota("%s prende: %s." % [vivi()[i]["nome"], o])
		aggiornato.emit()
	elif p.has("perde"):
		var c := _carta_campo(p["perde"])
		if c != "":
			s["carte_campo"].erase(c)
			nota("Scartate la carta %s." % Dati.CAMPO[c]["nome"])
	elif p.has("ottieni_carta"):
		for c in Dati.CAMPO:
			if Dati.CAMPO[c].get("en", "") == p["ottieni_carta"] and not s["carte_campo"].has(c):
				s["carte_campo"].append(c)
				nota("Ottenete la carta %s." % Dati.CAMPO[c]["nome"])
	elif p.has("se_ha"):
		var ha := _carta_campo(p["se_ha"]) != ""
		for g in vivi():
			if g["zaino"].has(p["se_ha"]) or g.get("origine", "") == p["se_ha"]:
				ha = true
		if ha:
			return {"vai": p["vai"]}
	elif p.has("se_piu"):
		if n_pg() > 1:
			return {"vai": p["vai"]}
	elif p.has("se_luogo"):
		if s["gruppo"] == p["se_luogo"] and p.has("passi"):
			return await _passi(p["passi"])
		if s["gruppo"] == p["se_luogo"]:
			return {"vai": p["vai"]}
	elif p.has("divinum") and str(p["divinum"]) == "tutti":
		for g2 in vivi():
			_migliora_divinum(g2)
	elif p.has("divinum") and str(p["divinum"]) == "basso":
		var minimo := 99
		for g3 in vivi():
			minimo = mini(minimo, int(g3["div"]))
		var bassi: Array = vivi().filter(func(x): return int(x["div"]) == minimo)
		var gb: Dictionary = bassi[0]
		if bassi.size() > 1:
			var ib := await chiedi({"tipo": "scelta", "titolo": "Il Divinum", "testo": "Chi ha il dado Divinum più basso e riceve il Divinum?",
				"opzioni": bassi.map(func(x): return {"e": "%s (dado Divinum: %s)" % [x["nome"], nome_divinum(x["div"])]})})
			gb = bassi[ib]
		_migliora_divinum(gb)
	elif p.has("divinum"):
		var g: Dictionary = vivi()[0]
		if str(p["divinum"]) == "scelto" and n_pg() > 1:
			var i := await chiedi({"tipo": "scelta", "titolo": "Il Divinum di Lioreth", "testo": "Chi riceve il Divinum? Migliora il suo dado Divinum.",
				"opzioni": vivi().map(func(x): return {"e": "%s (dado Divinum: %s)" % [x["nome"], nome_divinum(x["div"])]})})
			g = vivi()[i]
		elif str(p["divinum"]) == "caso":
			g = vivi()[rng.randi() % n_pg()]
		_migliora_divinum(g)
	elif p.has("pericolo_dado"):
		_pericolo_dado()
	elif p.has("se_pericolo"):
		if (s["pericolo"] != "" and s["pericolo"] == s["gruppo"]) or s.get("pericoli", []).has(s["gruppo"]):
			return {"vai": p["vai"]}
	elif p.has("pericoli"):
		s["pericoli"] = p["pericoli"].duplicate()
		nota("Modelli Pericolo in: %s." % ", ".join(s["pericoli"]) if not s["pericoli"].is_empty() else "I modelli Pericolo lasciano il Foglio.")
		aggiornato.emit()
	elif p.has("pericolo_via_qui"):
		var pr: Array = s.get("pericoli", [])
		if pr.has(s["gruppo"]):
			pr.erase(s["gruppo"])
			nota("Il modello Pericolo di questo spazio è rimosso.")
			aggiornato.emit()
	elif p.has("se_pericolo_foglio"):
		if not s.get("pericoli", []).is_empty():
			return {"vai": p["se_pericolo_foglio"]}
	elif p.has("campo_carte"):
		s["carte_campo"] = p["campo_carte"].duplicate()
	elif p.has("campo"):
		await _campo(p.get("tutorial", false))
	elif p.has("segreti"):
		await _segreti(int(p["segreti"]))
	elif p.has("segreto"):
		for g in vivi():
			var sg := _segreto_di(g)
			if not sg.is_empty() and (sg["en"] == p["segreto"] or sg["chiave"] == p["segreto"]):
				nota("Segreto Personale di %s (%s): paragrafo P%d del Manuale del Giocatore." % [g["nome"], sg["chiave"], int(p.get("p", sg["p"]))])
				await chiedi({"tipo": "leggi", "titolo": "Segreto Personale di %s" % g["nome"],
					"testo": "Qui il Segreto «%s» di %s prosegue al paragrafo P%d del Manuale del Giocatore. Quel capitolo non è ancora nel gioco: per ora leggetelo sul Manuale e poi continuate." % [sg["nome"], g["nome"], int(p.get("p", sg["p"]))],
					"opzioni": [{"e": "Continua"}]})
	elif p.has("se_offerte_meno"):
		if int(s["offerte"]) < _costo(p["se_offerte_meno"]):
			return {"vai": p["vai"]}
	elif p.has("offerta"):
		s["offerte"] = int(s["offerte"]) + 1
		nota("Lasciate un'offerta: ora sono %d." % s["offerte"])
		aggiornato.emit()
	elif p.has("tiro_div"):
		return await _tiro_div(p["tiro_div"])
	elif p.has("gruppo_ripristina"):
		for g in s["pg"]:
			if not g.get("morto", false):
				g["pf"] = max(1, g["pf"])
		aggiornato.emit()
	elif p.has("se_senza_gruppo"):
		if str(s["gruppo"]) == "":
			return {"vai": int(p["se_senza_gruppo"])}
	elif p.has("pericolo_zero"):
		s["pericolo"] = ""
		aggiornato.emit()
	elif p.has("scontro_scavatori"):
		return {"vai": await _scontro_scavatori(p.has("rumore") or s["segni"].has("O"))}
	elif p.has("tiro_ciascuno"):
		var rtc = await _tiro_ciascuno(p["tiro_ciascuno"])
		if rtc != null:
			return {"vai": rtc}
	elif p.has("ferite_divise"):
		var pf_: Variant = p["ferite_divise"]
		var tot: int = n_pg() * (int(pf_["molt"]) if pf_ is Dictionary else 1) + (int(pf_["piu"]) if pf_ is Dictionary else 0)
		var q: int = max(0, tot - int(s["succ"]))
		nota("Ferite da dividere fra i Personaggi: %d." % q)
		for k in q:
			var i := 0
			if n_pg() > 1:
				i = await chiedi({"tipo": "scelta", "titolo": "Ferite da dividere", "testo": "Ferita %d di %d: chi la prende?" % [k + 1, q],
					"opzioni": vivi().map(func(x): return {"e": "%s (%d Ferite)" % [x["nome"], x["ferite"]]})})
			await effetto(vivi()[i], "ferita", 1)
		aggiornato.emit()
	elif p.has("perdi_pf"):
		var q: int = max(0, int(p["perdi_pf"]) - (int(s["succ"]) if p.has("meno_succ") else 0))
		for g in vivi():
			g["pf"] = max(1, g["pf"] - q)
		nota("Ogni Personaggio perde %d PF." % q)
		aggiornato.emit()
	elif p.has("perdi_pf_att"):
		for g in vivi():
			if p.has("mob_max") and int(g["mob"]) > int(p["mob_max"]):
				continue
			var rid := 0
			for mk in (p["meno"] if p["meno"] is Array else [p["meno"]]):
				rid = max(rid, int(g["att"].get(mk, 0)))
			var q2: int = max(0, int(p["perdi_pf_att"]) + (n_pg() if p.has("piu_pg") else 0) + ((n_pg() + 1) / 2 if p.has("piu_meta") else 0) - rid)
			g["pf"] = max(1, g["pf"] - q2)
			nota("%s perde %d PF." % [g["nome"], q2])
		aggiornato.emit()
	elif p.has("tmp"):
		var t: Dictionary = s.get("tmp", {})
		for k in p["tmp"]:
			t[k] = int(t.get(k, 0)) + int(p["tmp"][k]) if str(k).ends_with("_piu") else int(p["tmp"][k])
		s["tmp"] = t
	elif p.has("tmp_succ"):
		var t2: Dictionary = s.get("tmp", {})
		t2[p["tmp_succ"]] = int(s["succ"])
		s["tmp"] = t2
	elif p.has("perdi_oggetto"):
		for g in vivi():
			if g["zaino"].has(p["perdi_oggetto"]):
				g["zaino"].erase(p["perdi_oggetto"])
				nota("%s scarta: %s." % [g["nome"], p["perdi_oggetto"]])
				break
		aggiornato.emit()
	elif p.has("oggetto_unico"):
		if not _possiede(p["oggetto_unico"]):
			await _dai_oggetto(p["oggetto_unico"])
	elif p.has("se_oggetto"):
		if _possiede(p["se_oggetto"]):
			return {"vai": p["vai"]}
	elif p.has("se_div_min"):
		if vivi().all(func(x): return int(x["div"]) >= int(p["se_div_min"])):
			return {"vai": p["vai"]}
	elif p.has("se_dado_div"):
		if bool(s.get("usato_div", false)):
			return {"vai": p["vai"]}
	elif p.has("terrore_se_zero"):
		for g in vivi():
			if int(g["terrore"]) == 0:
				await terrore(g)
	elif p.has("terrore_per_oggetto"):
		var spec_t: Dictionary = p["terrore_per_oggetto"]
		for g in vivi():
			if _possiede(spec_t["oggetto"]):
				break
			var ia := await chiedi({"tipo": "scelta", "titolo": spec_t["oggetto"], "testo": "%s può ottenere %d Terrore per avere: %s." % [g["nome"], int(spec_t["q"]), spec_t["oggetto"]],
				"opzioni": [{"e": "Ottenete %d Terrore e prendete l'Oggetto" % int(spec_t["q"])}, {"e": "Rinunciate"}], "attivo": g["nome"]})
			if ia == 0:
				for _k in int(spec_t["q"]):
					await terrore(g)
				g["zaino"].append(spec_t["oggetto"])
				nota("%s prende: %s." % [g["nome"], spec_t["oggetto"]])
				break
	elif p.has("setup113"):
		var c13: Dictionary = p["setup113"]
		s["scheda"] = 113
		s["gruppo"] = c13.get("gruppo", "C2")
		s["pericolo"] = c13.get("gaze", "")
		s["danger"] = int(c13.get("danger", -1))
		s["evil"] = 0
		s["transp"] = 0
		s["cargo"] = ["Corazza Recuperata"]
		s["segnalini"] = []
		s["lasciati"] = {}
		nota("Fogli 13 e 14: il viaggio verso Evershade. Il Gruppo è in: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("perdi_pf_ultimo"):
		for g in vivi():
			if g["nome"] == s.get("ultimo_tiratore", ""):
				g["pf"] = max(1, g["pf"] - int(p["perdi_pf_ultimo"]))
				nota("%s perde %d PF." % [g["nome"], int(p["perdi_pf_ultimo"])])
		aggiornato.emit()
	elif p.has("gruppo_ombra113") or p.has("gruppo_non_ombra113"):
		var vuole_ombra: bool = p.has("gruppo_ombra113")
		var cand3 := _vicini113(s["gruppo"]).filter(func(x): return (Dati.LUOGHI113[x]["tipo"] == "M") == vuole_ombra)
		if not cand3.is_empty():
			var ix := 0
			if cand3.size() > 1:
				ix = await chiedi({"tipo": "scelta", "titolo": "Dove vi spostate?", "testo": "Spazi adiacenti %s." % ("con la luna (ombra)" if vuole_ombra else "senza la luna"), "opzioni": cand3.map(func(x): return {"e": x})})
			s["gruppo"] = cand3[ix]
			nota("Il Gruppo si sposta in %s." % s["gruppo"])
			aggiornato.emit()
	elif p.has("se_tre_condizioni"):
		for g in vivi():
			if int(g["ferite"]) + int(g["traumi"]) >= 3:
				return {"vai": int(p["se_tre_condizioni"])}
	elif p.has("tempo_passa"):
		return await _tempo_passa()
	elif p.has("gaze_pone"):
		s["pericolo"] = _cella_gaze(p["gaze_pone"])
		nota("Il Gazewraith è in: %s." % s["pericolo"])
		aggiornato.emit()
	elif p.has("gaze_via"):
		s["pericolo"] = ""
		aggiornato.emit()
	elif p.has("danger_prog"):
		s["danger"] = clampi(int(s.get("danger", 0)) + int(p["danger_prog"]), 0, 11)
		aggiornato.emit()
	elif p.has("evil_azzera"):
		s["evil"] = 0
		aggiornato.emit()
	elif p.has("trasporto"):
		s["transp"] = mini(2, int(s.get("transp", 0)) + int(p["trasporto"]))
		nota("Trasporto: %d." % int(s["transp"]))
		aggiornato.emit()
	elif p.has("cargo_pone"):
		if not s.get("cargo", []).has(p["cargo_pone"]):
			s["cargo"].append(p["cargo_pone"])
		aggiornato.emit()
	elif p.has("cargo_togli"):
		s["cargo"].erase(p["cargo_togli"])
		aggiornato.emit()
	elif p.has("se_cargo"):
		if s.get("cargo", []).has(p["se_cargo"]):
			return await _passi(p["passi"])
	elif p.has("se_gaze"):
		if str(s.get("pericolo", "")) != "":
			return await _passi(p["passi"])
	elif p.has("setup111"):
		var c11: Dictionary = p["setup111"] if p["setup111"] is Dictionary else {}
		if c11.has("fine"):
			s["scheda"] = 0
			s["gruppo"] = ""
			s["segnalini"] = []
			aggiornato.emit()
			return null
		s["scheda"] = 111
		if c11.has("gruppo"):
			s["gruppo"] = c11["gruppo"]
		if int(s["dng"]) < 0:
			s["dng"] = 0
		s["pers111"] = int(s.get("pers111", 0))
		nota("Foglio 11: Fuga dal Filone. Il Gruppo è in: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("fato_zero"):
		for g in vivi():
			if int(g["fato"]) == 0:
				effetto(g, "fato", 1)
				nota("%s ottiene 1 Fato." % g["nome"])
		aggiornato.emit()
	elif p.has("reliquia111"):
		await _reliquia111(int(p["reliquia111"]))
	elif p.has("splendore111"):
		# la corazza appesantita dallo splendore: scarica 1 carica (se ce ne sono almeno 3) e terrorizza chi la porta
		if int(s["cariche"]) >= 3:
			s["cariche"] = int(s["cariche"]) - 1
			nota("La corazza si scarica: restano %d cariche." % int(s["cariche"]))
		var por: Dictionary = await _portatore()
		await effetto(por, "terrore", int(s["cariche"]))
		nota("%s ottiene %d Terrore." % [por["nome"], int(s["cariche"])])
		aggiornato.emit()
	elif p.has("strisciare111"):
		var por2: Dictionary = await _portatore()
		for g in vivi():
			var q: int = 1
			if g["chiavi"].has("Piccolo") or g["chiavi"].has("Sotterraneo"):
				q = 0
			if g["chiavi"].has("Grande") or g == por2:
				q = 2
			if q > 0:
				await effetto(g, "terrore", q)
				nota("%s ottiene %d Terrore." % [g["nome"], q])
		aggiornato.emit()
	elif p.has("pers111"):
		s["pers111"] = int(s.get("pers111", 0)) + 1
		nota("Inseguimento: %d segnalini su 3." % int(s["pers111"]))
		aggiornato.emit()
		if int(s["pers111"]) >= 3:
			return {"vai": 787}
	elif p.has("setup109"):
		var c9: Dictionary = p["setup109"] if p["setup109"] is Dictionary else {}
		s["scheda"] = 109
		s["gruppo"] = c9.get("gruppo", "Pozzo")
		s["allerta"] = int(c9.get("allerta", 0))
		s["segnalini"] = []
		nota("Foglio 9: il Filone. Il Gruppo è in: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("allerta"):
		var r9 = _allerta(int(p["allerta"]))
		if r9 != null:
			return {"vai": r9}
	elif p.has("limbo"):
		# Limbo doloroso (voce 526): un segnalino in più sul ritratto
		s["limbo"] = int(s.get("limbo", 0)) + 1
		var n_l: int = int(s["limbo"])
		nota("Segnalini sul ritratto: %d." % n_l)
		var chi: Dictionary = vivi()[0]
		if n_l == 2:
			await effetto(chi, "terrore", 2)
		elif n_l >= 3:
			await effetto(chi, "ferita", 1)
		if n_l >= 4:
			s["limbo"] = 0
			return {"vai": p["svegli"]}
		return {"vai": p["vai"]}
	elif p.has("sunbleached_via"):
		for g in vivi():
			g["sunbleached"] = false
		nota("Ogni Personaggio scarta la Condizione Sunbleached.")
	elif p.has("limbo_azzera"):
		s["limbo"] = 0
	elif p.has("se_senza_oggetto"):
		if not _possiede(p["se_senza_oggetto"]):
			return {"vai": p["vai"]}
	elif p.has("scarta_scelto"):
		var cand := []
		for g in vivi():
			for o in g["zaino"]:
				if Dati.rarita(o) != "B":
					cand.append([g, o])
		if cand.is_empty():
			nota("Non avete Oggetti da scartare.")
		else:
			var k := await chiedi({"tipo": "scelta", "titolo": "Scartate un Oggetto", "testo": "Incastrate l'arma nella placca: scartate un Oggetto non di base e non di Missione.",
				"opzioni": cand.map(func(x): return {"e": "%s (%s)" % [x[1], x[0]["nome"]]})})
			cand[k][0]["zaino"].erase(cand[k][1])
			nota("Scartato: %s." % cand[k][1])
			aggiornato.emit()
	elif p.has("rapido"):
		var marcati: Array = s["segnalini"].filter(func(l): return Dati.LUOGHI8.has(l))
		if marcati.is_empty():
			return {"foglio": 8}
		var ops8 := []
		for l in marcati:
			ops8.append({"e": "Spazio %s" % l, "luogo": l})
		var j8 := await chiedi({"tipo": "casella", "titolo": "Ripercorrete i vostri passi", "testo": "Toccate uno spazio con un segnalino.", "opzioni": ops8})
		s["gruppo"] = marcati[j8]
		aggiornato.emit()
		return {"vai": Dati.LUOGHI8[marcati[j8]]["v"]}
	elif p.has("dado_mob"):
		for g in vivi():
			var faccia: int = 12 if int(g["mob"]) <= 4 else 20
			var d8: int = rng.randi_range(1, faccia)
			if d8 <= 3 and int(g["fato"]) > 0:
				var rr := await chiedi({"tipo": "scelta", "titolo": "%s: D%d = %d" % [g["nome"], faccia, d8], "testo": "Con 3 o meno si ottiene un'altra Ferita. Spendete 1 Fato per ritirare?",
					"opzioni": [{"e": "Spendi 1 Fato e ritira"}, {"e": "Tieni il risultato"}]})
				if rr == 0:
					g["fato"] -= 1
					d8 = rng.randi_range(1, faccia)
			nota("%s tira D%d: %d." % [g["nome"], faccia, d8])
			if d8 <= 3:
				await effetto(g, "ferita", 1)
	elif p.has("ferita_tiratore"):
		var nome_t: String = str(s.get("ultimo_tiratore", ""))
		var gt: Dictionary = vivi()[0]
		for g in vivi():
			if g["nome"] == nome_t:
				gt = g
		await effetto(gt, "ferita", 1)
	elif p.has("cunicolo"):
		var piccoli: Array = vivi().filter(func(x): return x["chiavi"].has("Piccolo"))
		var dentro_l := []
		for g in piccoli:
			if piccoli.size() == 1:
				dentro_l.append(g["nome"])
			else:
				var sc := await chiedi({"tipo": "scelta", "titolo": "Il cunicolo", "testo": "%s striscia nel cunicolo?" % g["nome"], "opzioni": [{"e": "Sì"}, {"e": "No"}]})
				if sc == 0:
					dentro_l.append(g["nome"])
		if dentro_l.is_empty():
			dentro_l.append(piccoli[0]["nome"])
		s["cunicolo"] = dentro_l
		nota("Nel cunicolo: %s." % ", ".join(dentro_l))
	elif p.has("cunicolo_vai"):
		var nel: Array = s.get("cunicolo", [])
		var tutti: bool = (nel.is_empty() and s["gruppo"] == "L") or nel.size() == n_pg()
		if tutti:
			s["cunicolo"] = []
			s["gruppo"] = "L"
			return {"vai": int(p["dest"][0])}
		for g in vivi():
			if nel.has(g["nome"]):
				await terrore(g)
		return {"vai": int(p["dest"][1])}
	elif p.has("cunicolo_azzera"):
		s["cunicolo"] = []
	elif p.has("foglio9"):
		return await _foglio9()
	elif p.has("togli_segni"):
		for x in p["togli_segni"]:
			s["segni"].erase(x)
		aggiornato.emit()
	elif p.has("terrore_senza"):
		for g in vivi():
			if not p["terrore_senza"].any(func(c): return g["chiavi"].has(c)):
				await terrore(g)
	elif p.has("togli_segno"):
		s["segni"].erase(p["togli_segno"])
	elif p.has("cura_ferita"):
		var feriti := vivi().filter(func(x): return x["ferite"] > 0)
		if feriti.is_empty():
			nota("Nessun Personaggio ha Ferite da scartare.")
		else:
			var i := 0
			if feriti.size() > 1:
				i = await chiedi({"tipo": "scelta", "titolo": "Cura", "testo": "Chi scarta una Ferita?", "opzioni": feriti.map(func(x): return {"e": "%s (%d Ferite)" % [x["nome"], x["ferite"]]})})
			feriti[i]["ferite"] -= 1
			nota("%s scarta una Ferita." % feriti[i]["nome"])
			aggiornato.emit()
	return null

func nome_divinum(v: int) -> String:
	return {16: "D12+D4", 26: "D20+D6"}.get(v, "D%d" % v)

func _migliora_divinum(g: Dictionary) -> void:
	var i: int = Dati.SCALA_DIVINUM.find(int(g["div"]))
	if i >= 0 and i < Dati.SCALA_DIVINUM.size() - 1:
		g["div"] = Dati.SCALA_DIVINUM[i + 1]
	nota("%s migliora il dado Divinum: ora è %s." % [g["nome"], nome_divinum(g["div"])])
	aggiornato.emit()

## Il Pericolo sul Foglio 3: D8, 1-5 verso lo spazio col triangolo, 6-8 verso quello col cerchio.
func _pericolo_dado() -> void:
	var qui: String = s["pericolo"]
	if qui == "" or not Dati.LUOGHI3.has(qui):
		return
	var d := rng.randi_range(1, 8)
	var simbolo := "t" if d <= 5 else "c"
	for v in Dati.vicini(qui, 3):
		if Dati.LUOGHI3[v]["s"] == simbolo:
			s["pericolo"] = v
			nota("I Fuorilegge si spostano (D8: %d): da %s a %s." % [d, qui, v])
			aggiornato.emit()
			return
	nota("I Fuorilegge restano in %s (D8: %d)." % [qui, d])

## Azioni del Foglio 3: Esplora, Riposa, Viaggia. Restituisce la voce a cui andare.
func _azione_foglio(n: int):
	if n == 201:
		return await _azione_foglio201()
	if n == 203:
		return await _azione_foglio203()
	if n == 205:
		return await _azione_foglio205()
	if n == 208:
		return await _azione_foglio208()
	if n == 210:
		return await _azione_foglio210()
	if n == 213:
		return await _azione_foglio213()
	if n == 214:
		return await _azione_foglio214()
	if n == 101:
		return await _azione_foglio101()
	if n == 102:
		return await _azione_foglio102()
	if n == 104 or n == 106:
		return await _azione_foglio104(n)
	if n == 109:
		return await _azione_foglio109()
	if n == 111:
		return await _azione_foglio111()
	if n == 113:
		return await _azione_foglio113()
	if n == 113:
		return await _azione_foglio113()
	if n == 5:
		return await _azione_foglio5()
	if n == 8:
		return await _azione_foglio8()
	if n == 11:
		return await _azione_foglio11()
	if n == 12:
		return await _azione_foglio12()
	if n == 14:
		return await _azione_foglio14()
	while true:
		var qui: String = s["gruppo"]
		if not Dati.LUOGHI3.has(qui):
			return null
		var tempo := "Nessun segnalino Tempo." if int(s["giorni"]) < 0 else ("Il Tempo è alla Fine." if int(s["giorni"]) == 0 else "Giorni rimasti: %d." % int(s["giorni"]))
		var i := await chiedi({"tipo": "scelta", "titolo": "Viaggio verso Whitewell", "testo": "Siete in: %s. %s Obiettivo: arrivare a Whitewell, meglio se prima che il tempo finisca." % [qui, tempo],
			"opzioni": [{"e": "Esplora: leggete la voce di %s" % qui}, {"e": "Viaggia: spostate il Gruppo in uno spazio collegato"},
				{"e": "Riposa: il Tempo avanza di 1 e la giornata finisce"}]})
		if i == 0:
			nota("Azione: Esplora %s." % qui)
			return Dati.LUOGHI3[qui]["v"]
		if i == 2:
			nota("Azione: Riposa.")
			_tempo(1)
			return 128 if int(s["giorni"]) == 0 else 125
		var vic: Array = Dati.vicini(qui, 3)
		var ops := []
		for v in vic:
			var e: String = v
			if s["pericolo"] == v:
				e += " (ci sono i Fuorilegge)"
			elif s["segnalini"].has(v):
				e += " (segnalino: potete agire ancora)"
			else:
				e += " (la giornata finisce)"
			ops.append({"e": e, "luogo": v})
		ops.append({"e": "Annulla"})
		var j := await chiedi({"tipo": "casella", "titolo": "Viaggia", "testo": "Toccate lo spazio di arrivo, fra quelli collegati a %s." % qui, "opzioni": ops})
		if j >= vic.size():
			continue
		s["gruppo"] = vic[j]
		nota("Azione: Viaggia da %s a %s." % [qui, vic[j]])
		aggiornato.emit()
		if s["pericolo"] == s["gruppo"]:
			return 144
		if s["segnalini"].has(s["gruppo"]):
			continue
		_tempo(1)
		return 128 if int(s["giorni"]) == 0 else 125
	return null

## Foglio 5, «Città di Whitewell»: Esplora, Viaggia (2 spazi, 3 con Cittadino), Riposa.
func _azione_foglio5():
	while true:
		var qui: String = s["gruppo"]
		if not Dati.LUOGHI5.has(qui):
			return null
		var ora: String = Dati.ORE[clampi(int(s.get("ora", 0)), 0, 5)]
		var opz := [{"e": "Viaggia: il Tempo avanza di 1 e il Gruppo si sposta di 2 spazi (3 con Cittadino)"},
			{"e": "Riposa: fate un Accampamento, il Tempo avanza di 1"}]
		var v: int = Dati.LUOGHI5[qui]["v"]
		var esplora := v > 0
		if esplora:
			opz.push_front({"e": "Esplora: leggete la voce di %s" % qui})
		var i := await chiedi({"tipo": "scelta", "titolo": "Città di Whitewell", "testo": "Siete in: %s. Ora del giorno: %s. Obiettivo: prepararvi e scendere nel pozzo." % [qui, ora], "opzioni": opz})
		if esplora:
			i -= 1
		if i == -1:
			nota("Azione: Esplora %s." % qui)
			return v
		if i == 1:
			nota("Azione: Riposa.")
			await _campo()
			var r: Variant = _ora(1)
			if r != null:
				return r["vai"]
			continue
		var passi := 3 if _gruppo_ha(["Cittadino"]) else 2
		var dist := {qui: 0}
		var coda := [qui]
		while not coda.is_empty():
			var x: String = coda.pop_front()
			for w in Dati.vicini(x, 5):
				if not dist.has(w):
					dist[w] = dist[x] + 1
					coda.append(w)
		var vic := []
		for k in dist:
			if dist[k] > 0 and dist[k] <= passi:
				vic.append(k)
		var ops := []
		for l in vic:
			ops.append({"e": "%s (%d spazi)" % [l, dist[l]], "luogo": l})
		ops.append({"e": "Annulla"})
		var j := await chiedi({"tipo": "casella", "titolo": "Viaggia", "testo": "Toccate lo spazio di arrivo (fino a %d spazi da %s)." % [passi, qui], "opzioni": ops})
		if j >= vic.size():
			continue
		s["gruppo"] = vic[j]
		nota("Azione: Viaggia da %s a %s." % [qui, vic[j]])
		var r2: Variant = _ora(1)
		aggiornato.emit()
		if r2 != null:
			return r2["vai"]
	return null

## Foglio 11, la città in rivolta. Esplora (il Pericolo si muove sul d10), Viaggia (d10 degli incontri), Riposa (3 posti).
func _azione_foglio11():
	while true:
		var qui: String = s["gruppo"]
		if not Dati.LUOGHI11.has(qui):
			return null
		var pers: Array = s.get("pericoli", [])
		var usati := int(s.get("riposi", 0))
		var opz := [{"e": "Esplora: leggete la voce di %s" % qui},
			{"e": "Viaggia: spostate il Gruppo in uno spazio collegato"},
			{"e": "Riposa: fate un Accampamento (posti usati: %d su 3)" % usati, "attiva": usati < 3}]
		var testo := "Siete in: %s. %s" % [qui, "Modelli Pericolo in: %s." % ", ".join(pers) if not pers.is_empty() else "Nessun modello Pericolo sul Foglio."]
		var i := 1
		if s.get("viaggio11", false):
			s["viaggio11"] = false
		else:
			i = await chiedi({"tipo": "scelta", "titolo": "Città di Whitewell", "testo": testo + " Obiettivo: esplorate i luoghi segnati e trovate alleati contro Valerius.", "opzioni": opz})
		if i == 2:
			nota("Azione: Riposa.")
			s["riposi"] = usati + 1
			await _campo()
			continue
		if i == 0:
			nota("Azione: Esplora %s." % qui)
			if not pers.is_empty():
				for k in pers.size():
					var d := rng.randi_range(1, 10)
					var cand: Array = Dati.vicini(pers[k], 11).filter(func(l): return Dati.LUOGHI11[l].get("pericolo", false))
					cand.sort_custom(func(a, b): return int(Dati.LUOGHI11[a]["v"]) < int(Dati.LUOGHI11[b]["v"]))
					if cand.is_empty():
						continue
					var nuovo: String = cand[cand.size() - 1] if d <= 4 else cand[0]
					nota("Il Pericolo si sposta (D10: %d): da %s a %s." % [d, pers[k], nuovo])
					pers[k] = nuovo
				s["pericoli"] = pers
				aggiornato.emit()
				if pers.has(qui):
					return 432
			return Dati.LUOGHI11[qui]["v"]
		var vic: Array = Dati.vicini(qui, 11)
		var ops := []
		for l in vic:
			ops.append({"e": l, "luogo": l})
		ops.append({"e": "Annulla"})
		var j := await chiedi({"tipo": "casella", "titolo": "Viaggia", "testo": "Toccate lo spazio di arrivo.", "opzioni": ops})
		if j >= vic.size():
			continue
		s["gruppo"] = vic[j]
		nota("Azione: Viaggia verso %s." % vic[j])
		aggiornato.emit()
		if pers.has(vic[j]):
			return 432
		var d10 := rng.randi_range(1, 10)
		if d10 <= 2:
			nota("Una banda di sciacalli vi tende un agguato (D10: %d): ogni Personaggio subisce 4 danni meno la sua FOR o AGI." % d10)
			for g in vivi():
				var rid: int = max(int(g["att"].get("FOR", 0)), int(g["att"].get("AGI", 0)))
				var q: int = max(0, 4 - rid)
				g["pf"] = max(1, g["pf"] - q)
				nota("%s perde %d PF." % [g["nome"], q])
			aggiornato.emit()
		elif d10 <= 5:
			nota("Scene di strage e caos (D10: %d): ogni Personaggio riceve 1 Terrore." % d10)
			for g in vivi():
				await effetto(g, "terrore", 1)
			aggiornato.emit()
		else:
			nota("Le strade sono vuote e silenziose (D10: %d). Non succede nulla." % d10)

## ---------- Foglio 12, il Palazzo ----------

func _dist12(a: String, b: String) -> int:
	if a == b:
		return 0
	var vist := {a: 0}
	var coda := [a]
	while not coda.is_empty():
		var c: String = coda.pop_front()
		for v in Dati.vicini(c, 12):
			if not vist.has(v):
				vist[v] = vist[c] + 1
				if v == b:
					return vist[v]
				coda.append(v)
	return 99

## Ogni segnalino (servitore) si sposta di uno spazio verso il Gruppo.
func _servitori_verso() -> void:
	var qui: String = s["gruppo"]
	var nuovi := []
	for l in s["segnalini"]:
		if l == qui:
			nuovi.append(l)
			continue
		var best: String = l
		var bd := _dist12(l, qui)
		for v in Dati.vicini(l, 12):
			var d := _dist12(v, qui)
			if d < bd:
				bd = d
				best = v
		nuovi.append(best)
	s["segnalini"] = nuovi
	aggiornato.emit()

## Il giocatore sposta n servitori di k spazi (a scelta, scegliendo la destinazione).
func _servitori_muovi(n: int, k: int) -> void:
	for t in n:
		var cand: Array = []
		for l in s["segnalini"]:
			if not cand.has(l):
				cand.append(l)
		if cand.is_empty():
			return
		var ops: Array = cand.map(func(l): return {"e": "%s (%d)" % [l, s["segnalini"].count(l)]})
		var i := await chiedi({"tipo": "scelta", "titolo": "Servitori", "testo": "Quale segnalino spostate? (%d di %d, di %d spazi)" % [t + 1, n, k], "opzioni": ops})
		var da: String = cand[i]
		var dest: String = da
		for passo in k:
			var vic: Array = Dati.vicini(dest, 12)
			var ops2: Array = vic.map(func(l): return {"e": l, "luogo": l})
			var j := await chiedi({"tipo": "casella", "titolo": "Servitori", "testo": "Toccate lo spazio di arrivo.", "opzioni": ops2})
			dest = vic[j]
		s["segnalini"].erase(da)
		s["segnalini"].append(dest)
		nota("Un segnalino passa da %s a %s." % [da, dest])
		aggiornato.emit()

## Sposta n segnalini da qualunque spazio verso la Cucina o la Sala del Banchetto (a scelta).
func _servitori_in(n: int, verso: Array) -> void:
	for t in n:
		var cand: Array = []
		for l in s["segnalini"]:
			if not verso.has(l) and not cand.has(l):
				cand.append(l)
		if cand.is_empty():
			return
		var ops: Array = cand.map(func(l): return {"e": "Da %s" % l})
		var i := await chiedi({"tipo": "scelta", "titolo": "Servitori", "testo": "Quale segnalino spostate verso %s?" % " o ".join(verso), "opzioni": ops})
		var dest: String = verso[0]
		if verso.size() > 1:
			var k2 := await chiedi({"tipo": "scelta", "titolo": "Destinazione", "testo": "Dove lo mettete?", "opzioni": verso.map(func(l): return {"e": l})})
			dest = verso[k2]
		s["segnalini"].erase(cand[i])
		s["segnalini"].append(dest)
		aggiornato.emit()

## Raccoglie tutti i segnalini, ne aggiunge 'extra' e li rimette uno alla volta
## sugli spazi, a partire dal numero di voce più basso.
func _servitori_ridistribuisci(extra: int) -> void:
	var tot: int = s["segnalini"].size() + extra
	var ordine: Array = Dati.LUOGHI12.keys()
	ordine.sort_custom(func(a, b): return int(Dati.LUOGHI12[a]["v"]) < int(Dati.LUOGHI12[b]["v"]))
	s["segnalini"] = []
	for k in tot:
		s["segnalini"].append(ordine[k % ordine.size()])
	nota("I servitori si ridistribuiscono nel palazzo.")
	aggiornato.emit()

## ---------- Foglio 14, il Palazzo che Crolla ----------

func _setup14(attivo: int) -> void:
	if attivo == 0:
		s["candele"] = -1
		s["crolli"] = []
		s["vuoti"] = []
		s["bordi"] = []
		s["pool"] = 0
		s["segnalini"] = []
		s["gruppo"] = ""
		s["scheda"] = 0
		aggiornato.emit()
		return
	s["candele"] = 3
	s["pool"] = 1
	s["crolli"] = ["Balcone"]
	s["vuoti"] = []
	s["bordi"] = []
	s["segnalini"] = []
	for l in ["Cucina", "Corridoio", "Ufficio", "Studio est", "Salone SE", "Guardie est", "Sala da Ballo N", "Sala da Ballo S"]:
		s["segnalini"].append(l)
	s["segnalini"].append_array(["Dispensa", "Dispensa", "Giardino", "Giardino", "Giardino"])
	s["gruppo"] = "Sala da Ballo"
	nota("Sopravvissuti sul Foglio: %d, nella riserva: 1." % s["segnalini"].size())
	aggiornato.emit()

func _vicini14(l: String) -> Array:
	var out: Array = Dati.vicini(l, 14).duplicate()
	for b in Dati.BORDI14:
		if s["bordi"].has(int(b[2])):
			if b[0] == l:
				out.append(b[1])
			elif b[1] == l:
				out.append(b[0])
	return out

func _libero14(l: String) -> bool:
	return not s["crolli"].has(l)

## Lo spazio senza marcatore più vicino a 'da' (passando per qualsiasi bordo).
func _piu_vicino_libero14(da: String) -> String:
	var vist := {da: 0}
	var coda := [da]
	var tutti: Array = Dati.LUOGHI14.keys()
	var adj := {}
	for l in tutti:
		adj[l] = Dati.vicini(l, 14).duplicate()
	for b in Dati.BORDI14:
		adj[b[0]].append(b[1])
		adj[b[1]].append(b[0])
	while not coda.is_empty():
		var c: String = coda.pop_front()
		if _libero14(c):
			return c
		for v in adj[c]:
			if not vist.has(v):
				vist[v] = vist[c] + 1
				coda.append(v)
	return ""

func _collisione14(sempre: bool) -> void:
	if not sempre and not s["crolli"].has(s["gruppo"]):
		return
	nota("Il pavimento cede: ogni Personaggio deve schivare le macerie.")
	for g in vivi():
		var r: Dictionary = await tira({"chi": g, "att": ["AGI"], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Atletica", "Intrattenitore", "Sopravvivenza"]}], "soglia": 4, "titolo": "%s schiva le macerie (4 successi: niente; 2: 2 Terrore; meno: Ferita e 1 Terrore)." % g["nome"]})
		if r["succ"] >= 4:
			continue
		elif r["succ"] >= 2:
			await effetto(g, "terrore", 2)
		else:
			await effetto(g, "ferita", 1)
			await effetto(g, "terrore", 1)
	var dove := _piu_vicino_libero14(s["gruppo"])
	if dove == "":
		s["gruppo"] = ""
		return
	s["gruppo"] = dove
	nota("Il Gruppo si porta in: %s." % dove)
	aggiornato.emit()

func _crolla14() -> void:
	s["candele"] = 3
	var nuovi := []
	for b in s["crolli"]:
		nuovi.append(b)
	for l in Dati.LUOGHI14.keys():
		if s["crolli"].has(l):
			continue
		var vic: Array = Dati.vicini(l, 14).duplicate()
		for bd in Dati.BORDI14:
			if bd[0] == l:
				vic.append(bd[1])
			elif bd[1] == l:
				vic.append(bd[0])
		for v in vic:
			if s["crolli"].has(v):
				nuovi.append(l)
				break
	s["crolli"] = nuovi
	for l in nuovi:
		s["segnalini"] = s["segnalini"].filter(func(x): return x != l)
		s["vuoti"].erase(l)
	nota("Un'altra parte del palazzo scivola nel pozzo. Candele: 3.")
	aggiornato.emit()

func _voci14(qui: String) -> Array:
	var voci: Array = []
	var v0: int = int(Dati.LUOGHI14[qui]["v"])
	if v0 != 0:
		voci.append(v0)
	for b in Dati.BORDI14:
		if b[0] == qui or b[1] == qui:
			voci.append(int(b[2]))
	return voci

func _azione_foglio14():
	while true:
		if int(s.get("candele", -1)) == 0:
			return 265
		var qui: String = s["gruppo"]
		if qui == "":
			return 330
		var n_sopr: int = s["segnalini"].count(qui)
		var opz := [{"e": "Muovi: il Gruppo avanza di 2 spazi (il Tempo avanza di 1)"}, {"e": "Interagisci: una voce nel vostro spazio o su un bordo vicino", "attiva": _voci14(qui).size() > 0},
			{"e": "Aiuta i Sopravvissuti qui (%d)" % n_sopr, "attiva": n_sopr > 0}, {"e": "Uscite dal palazzo: andate al 330", "attiva": qui == "Cortile"}]
		var i := await chiedi({"tipo": "scelta", "titolo": "Il Palazzo che Crolla", "testo": "Siete in: %s. Candele: %d. Sopravvissuti salvati: %d. Portate in salvo più persone possibile prima che il palazzo crolli." % [qui, int(s["candele"]), int(s.get("pool", 0))], "opzioni": opz})
		if i == 3:
			return 330
		if i == 0:
			var corrente: String = qui
			var fermato := false
			for passo in 2:
				var vic: Array = _vicini14(corrente)
				var ops: Array = []
				for l in vic:
					ops.append({"e": l, "luogo": l})
				if ops.is_empty():
					break
				var j := await chiedi({"tipo": "casella", "titolo": "Muovi", "testo": "Spazio di arrivo (passo %d di 2)." % (passo + 1), "opzioni": ops})
				corrente = vic[j]
				s["gruppo"] = corrente
				aggiornato.emit()
				if s["crolli"].has(corrente):
					fermato = true
					break
			nota("Azione: Muovi verso %s." % s["gruppo"])
			_tempo(1)
			if fermato:
				return 260
			continue
		if i == 1:
			var voci: Array = _voci14(qui)
			var ops2: Array = voci.map(func(v): return {"e": "Voce %d" % v})
			ops2.append({"e": "Annulla"})
			var k := await chiedi({"tipo": "scelta", "titolo": "Interagisci", "testo": "Quale voce leggete?", "opzioni": ops2})
			if k < voci.size():
				return voci[k]
			continue
		var capo: Dictionary = vivi()[0]
		var r: Dictionary = await tira({"chi": capo, "att": ["FOR", "CAR"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Fascino", "Diplomazia", "Comando"]}], "soglia": 1, "aiuti": true, "titolo": "Aiutare i Sopravvissuti (FOR o CAR, difficoltà 8)."})
		if r["succ"] >= 1:
			s["pool"] = int(s.get("pool", 0)) + n_sopr
			s["segnalini"] = s["segnalini"].filter(func(x): return x != qui)
			nota("%d Sopravvissuti passano nella riserva." % n_sopr)
			if r["succ"] < 3:
				_tempo(1)
		else:
			_tempo(1)
		aggiornato.emit()

func _azione_foglio12():
	while true:
		var qui: String = s["gruppo"]
		if not Dati.LUOGHI12.has(qui):
			return null
		if int(s.get("candele", -1)) == 0:
			nota("L'ultima candela si spegne: succede qualcosa di inatteso alla festa.")
			s["candele"] = -1
			return 901
		var n_qui: int = s["segnalini"].count(qui)
		var soglia := 3
		for g in vivi():
			if not g["chiavi"].has("Noble"):
				soglia = 2
		if n_qui >= soglia:
			nota("Troppi servitori attorno a voi: vi hanno riconosciuti!")
			return 950
		var opz := [{"e": "Esplora: leggete la voce di %s" % qui}, {"e": "Muovi: spostate il Gruppo in un altro spazio"}]
		var i := await chiedi({"tipo": "scelta", "titolo": "Palazzo dell'Accordo", "testo": "Siete in: %s. Servitori qui: %d. Candele: %s. Obiettivo: convincete i patrizi ad appoggiare l'accusa contro Valerius." % [qui, n_qui, str(s.get("candele", -1)) if int(s.get("candele", -1)) >= 0 else "il Tempo non è ancora iniziato"], "opzioni": opz})
		if i == 0:
			nota("Azione: Esplora %s." % qui)
			return Dati.LUOGHI12[qui]["v"]
		var ops: Array = []
		for l in Dati.LUOGHI12.keys():
			ops.append({"e": l, "luogo": l})
		var j := await chiedi({"tipo": "casella", "titolo": "Muovi", "testo": "Toccate lo spazio di arrivo.", "opzioni": ops})
		s["gruppo"] = ops[j]["e"]
		nota("Azione: Muovi verso %s." % s["gruppo"])
		_servitori_verso()
		aggiornato.emit()

## Foglio 8: Viaggia (1 di Tempo senza Fuoco, Luce o Sotterraneo), Viaggio rapido verso uno spazio con segnalino, Riposa.
func _azione_foglio8():
	while true:
		var qui: String = s["gruppo"]
		if not Dati.LUOGHI8.has(qui):
			return null
		var ora: String = Dati.ORE[clampi(int(s.get("ora", 0)), 0, 6)]
		var buio: bool = not (_gruppo_ha(["Fuoco", "Luce", "Sotterraneo"]) or _possiede("Torcia"))
		var marcati: Array = s["segnalini"].filter(func(l): return Dati.LUOGHI8.has(l))
		var opz := [{"e": "Viaggia: spostate il Gruppo in uno spazio vicino%s" % (" (al buio il Tempo avanza di 1)" if buio else "")},
			{"e": "Viaggio rapido: andate in uno spazio con un segnalino", "attiva": not marcati.is_empty()},
			{"e": "Riposa: fate un Accampamento, il Tempo avanza di 1"}]
		var i := await chiedi({"tipo": "scelta", "titolo": "Sotterranei", "testo": "Siete nello spazio %s. Ora: %s. Obiettivo: esplorate i corridoi finché trovate una scoperta di valore." % [qui, ora], "opzioni": opz})
		if i == 2:
			nota("Azione: Riposa.")
			await _campo()
			var r: Variant = _ora(1)
			if r != null:
				return r["vai"]
			continue
		var vic: Array = Dati.vicini(qui, 8) if i == 0 else marcati.filter(func(l): return l != qui)
		if vic.is_empty():
			continue
		var ops := []
		for l in vic:
			ops.append({"e": "Spazio %s" % l, "luogo": l})
		ops.append({"e": "Annulla"})
		var j := await chiedi({"tipo": "casella", "titolo": "Viaggia" if i == 0 else "Viaggio rapido", "testo": "Toccate lo spazio di arrivo.", "opzioni": ops})
		if j >= vic.size():
			continue
		if i == 0 and buio:
			var r1: Variant = _ora(1)
			if r1 != null:
				s["gruppo"] = vic[j]
				return r1["vai"]
		s["gruppo"] = vic[j]
		nota("Azione: %s verso lo spazio %s." % ["Viaggia" if i == 0 else "Viaggio rapido", vic[j]])
		aggiornato.emit()
		if i == 0:
			return Dati.LUOGHI8[vic[j]]["v"]
		var k := await chiedi({"tipo": "scelta", "titolo": "Spazio %s" % vic[j], "testo": "Volete leggere la voce di questo spazio?", "opzioni": [{"e": "Sì, leggete la voce"}, {"e": "No, scegliete un'altra Azione"}]})
		if k == 0:
			return Dati.LUOGHI8[vic[j]]["v"]
	return null

## Foglio 9: il portone dell'archivio con otto rilievi; premendone quattro nell'ordine giusto si apre.
const RILIEVI := [["Offerta", 0], ["Meditazione", 1], ["Cura", 2], ["Canto", 3], ["Esercizio", 4], ["Abluzioni", 5], ["Studio", 6], ["Penitenza", 7]]
const CODICE_PORTONE := ["Offerta", "Penitenza", "Esercizio", "Cura"]

func _foglio9():
	var premuti: Array = []
	while true:
		var ops := []
		var nomi := []
		for r in RILIEVI:
			if premuti.has(r[0]):
				continue
			var coll: bool = s["segni"].has("I") and CODICE_PORTONE.has(r[0])
			ops.append({"e": "Premete «%s» (numero %d)%s" % [r[0], r[1], " - collegato all'albero centrale" if coll else ""]})
			nomi.append(r[0])
		ops.append({"e": "Andate via"})
		var testo := "Otto rilievi quadrati, ognuno con un numero. Premete «Offerta» e poi tre rilievi diversi: le tre cifre formano il numero di una voce; se la voce non comincia con «Giusto!», il Tempo avanza di 1 e si riprova. Premuti finora: %s." % (", ".join(premuti) if not premuti.is_empty() else "nessuno")
		var i := await chiedi({"tipo": "scelta", "titolo": "Il portone di ferro", "testo": testo, "opzioni": ops})
		if i >= nomi.size():
			return {"vai": 750}
		premuti.append(nomi[i])
		if premuti.size() == 4:
			if premuti == CODICE_PORTONE:
				return {"vai": 742}
			nota("La macchina si blocca e l'allarme suona a lungo: il Tempo avanza di 1.")
			premuti = []
			var r1: Variant = _ora(1)
			if r1 != null:
				return r1

## ---------- tiri particolari ----------

## Un Personaggio con una certa parola chiave tira anche il dado Divinum: successi più dado contro un totale.
func _tiro_div(t: Dictionary):
	var possono := vivi().filter(func(x): return t["solo"].is_empty() or t["solo"].any(func(c): return x["chiavi"].has(c)))
	if possono.is_empty():
		return {"vai": t["ko"]}
	var chi := 0
	var descr := "Tiro su %s e dado Divinum, difficoltà %d. Serve almeno 1 successo; poi successi più dado Divinum devono dare %d o più." % [" o ".join(t["att"]), t["diff"], t["totale"]]
	if possono.size() > 1:
		chi = await chiedi({"tipo": "scelta", "titolo": "Chi tira?", "testo": descr, "opzioni": possono.map(func(x): return {"e": "%s: %d dadi, Divinum %s" % [x["nome"], _dadi_di(x, t), nome_divinum(x["div"])]})})
	var r: Dictionary = await tira({"chi": possono[chi], "att": t["att"], "diff": t["diff"], "bonus": t["bonus"], "aiuti": true, "soglia": 1, "titolo": descr, "div": true})
	s["succ"] = int(r["succ"])
	if r["succ"] >= 1 and r["succ"] + r["div"] >= int(t["totale"]):
		return {"vai": t["ok"]}
	return {"vai": t["ko"]}

## Ogni Personaggio tira per conto suo: chi fallisce subisce danni ridotti da un suo Attributo.
func _tiro_ciascuno(t: Dictionary):
	var falliti := 0
	for g in vivi():
		var descr := "%s tira su %s, difficoltà %d: servono %d successi, altrimenti %s." % [g["nome"], " o ".join(t["att"]), t["diff"], t["soglia"],
			("il Pericolo avanza di 1" if t.has("dng") else ("diventa Sunbleached" if t.has("sunbleached") else ("subisce %d Ferita/e" % int(t["ferita"]) if t.has("ferita") else ("%d danni meno la sua %s" % [t["danni"], t["meno"]] if t.has("meno") else ("l'Allerta avanza di %d" % int(t["allerta"]) if t.has("allerta") else "perde %d PF" % int(t["danni"]))))))]
		var r: Dictionary = await tira({"chi": g, "att": t["att"], "diff": t["diff"], "bonus": t["bonus"], "soglia": int(t["soglia"]), "titolo": descr})
		if r["succ"] < int(t["soglia"]):
			falliti += 1
			if t.has("allerta"):
				continue
			if t.has("dng"):
				await _passi([{"dng_prog": 1}])
			elif t.has("sunbleached"):
				await effetto(g, "sunbleached", 1)
			elif t.has("ferita"):
				for _k in int(t["ferita"]):
					await effetto(g, "ferita", 1)
			else:
				var d: int = max(0, int(t["danni"]) - (int(g["att"][t["meno"]]) if t.has("meno") else 0))
				g["pf"] = max(1, g["pf"] - d)
				nota("%s subisce %d danni (%d PF)." % [g["nome"], d, g["pf"]])
	aggiornato.emit()
	if t.has("allerta") and falliti > 0:
		return _allerta(int(t["allerta"]) * falliti)
	return null

## ---------- Segreti Personali ----------

func _segreto_di(g: Dictionary) -> Dictionary:
	for x in Dati.SEGRETI:
		if int(x["n"]) == int(g.get("segreto", 0)):
			return x
	return {}

func _segreti(quanti: int) -> void:
	var liberi := []
	for x in Dati.SEGRETI:
		if not s["pg"].any(func(g): return int(g.get("segreto", 0)) == int(x["n"])):
			liberi.append(x)
	for g in vivi():
		if int(g.get("segreto", 0)) != 0 or liberi.is_empty():
			continue
		var scelto: Dictionary = liberi.pop_at(rng.randi() % liberi.size())
		if quanti >= 2 and not liberi.is_empty():
			var altro: Dictionary = liberi.pop_at(rng.randi() % liberi.size())
			var i := await chiedi({"tipo": "scelta", "titolo": "Segreto Personale di %s" % g["nome"], "testo": "Avete pescato due segnalini Segreto Personale: tenetene uno.",
				"opzioni": [{"e": "%s (parola chiave: %s)" % [scelto["nome"], scelto["chiave"]]}, {"e": "%s (parola chiave: %s)" % [altro["nome"], altro["chiave"]]}]})
			if i == 1:
				liberi.append(scelto)
				scelto = altro
			else:
				liberi.append(altro)
		g["segreto"] = int(scelto["n"])
		if not g["chiavi"].has(scelto["chiave"]):
			g["chiavi"].append(scelto["chiave"])
		nota("%s riceve il Segreto Personale: %s." % [g["nome"], scelto["nome"]])
		await _leggi_titolo("Segreto di %s: %s" % [g["nome"], scelto["nome"]], "Solo per chi gioca %s. Parola chiave: %s.\n\n%s" % [g["nome"], scelto["chiave"], scelto["t"]])
	aggiornato.emit()

## ---------- Fase di Accampamento ----------

func _campo(tutorial := false) -> void:
	if s.get("in_campo", false):
		return
	s["in_campo"] = true
	nota("Fase di Accampamento.")
	if tutorial:
		await chiedi({"tipo": "leggi", "titolo": "Fase di Accampamento", "testo": "È la vostra prima Fase di Accampamento. Chi ha una tessera Avanzamento nella Sacca fa avanzare il Personaggio; poi tutti ricaricano le carte Azione e recuperano i PF. Infine ogni Personaggio si mette su una carta Accampamento e ne risolve un'Azione.", "opzioni": [{"e": "Continua"}]})
	for g in vivi():
		if tutorial and int(g.get("avanz", 0)) == 0 and g["avanzamenti"].is_empty():
			g["avanz"] = 1
		while int(g.get("avanz", 0)) > 0:
			g["avanz"] -= 1
			await _avanza(g)
	for g in vivi():
		g["pf"] = g["pfmax"]
	nota("Tutti ricaricano le carte Azione e recuperano i PF.")
	aggiornato.emit()
	var posti := {}
	for g in vivi():
		var carte: Array = s.get("carte_campo", []).filter(func(c): return Dati.CAMPO.has(c) and not Dati.CAMPO[c]["azioni"].is_empty())
		if carte.is_empty():
			break
		var ops := []
		var cosa := []
		for c in carte:
			var k: Dictionary = Dati.CAMPO[c]
			var cap: int = n_pg() if str(k["posti"]) == "tutti" else (int(ceil(n_pg() / 2.0)) if str(k["posti"]) == "meta" else int(k["posti"]))
			for a in k["azioni"]:
				ops.append({"e": "%s, %s: %s" % [k["nome"], a["e"], a["d"]], "attiva": int(posti.get(c, 0)) < cap})
				cosa.append([c, a])
		ops.append({"e": "Nessuna carta: %s riposa e basta" % g["nome"]})
		var i := await chiedi({"tipo": "scelta", "titolo": "Accampamento: %s" % g["nome"], "testo": "Su quale carta Accampamento si mette %s? Ferite: %d, Terrore: %d." % [g["nome"], g["ferite"], g["terrore"]], "opzioni": ops, "carte_campo": carte})
		if i >= cosa.size():
			continue
		posti[cosa[i][0]] = int(posti.get(cosa[i][0], 0)) + 1
		nota("%s: %s, %s." % [g["nome"], Dati.CAMPO[cosa[i][0]]["nome"], cosa[i][1]["e"]])
		await _azione_campo(g, cosa[i][1])
	s["in_campo"] = false
	aggiornato.emit()

func _scegli_pg(titolo: String, testo: String, lista: Array) -> Dictionary:
	if lista.size() == 1:
		return lista[0]
	var i := await chiedi({"tipo": "scelta", "titolo": titolo, "testo": testo, "opzioni": lista.map(func(x): return {"e": "%s (Ferite %d, Terrore %d)" % [x["nome"], x["ferite"], x["terrore"]]})})
	return lista[i]

func _azione_campo(g: Dictionary, a: Dictionary) -> void:
	match a["tipo"]:
		"infermeria":
			var feriti := vivi().filter(func(x): return x["ferite"] > 0)
			if feriti.is_empty():
				nota("Nessuno ha Ferite da curare.")
				return
			var t: Dictionary = await _scegli_pg("Infermeria Improvvisata", "Chi viene curato?", feriti)
			var r: Dictionary = await tira({"chi": g, "att": ["INT"], "diff": 8, "bonus": [{"q": 1, "chiavi": ["Medicina", "Sopravvivenza"]}], "soglia": 1, "titolo": "Cura: INT, difficoltà 8."})
			t["ferite"] -= 1
			nota("%s scarta una Ferita." % t["nome"])
			if r["succ"] < 1:
				await terrore(t)
		"riparo":
			var d := rng.randi_range(1, 6)
			var tot: int = d + int(g["att"]["FOR"])
			if tot >= 6 and g["ferite"] > 0:
				g["ferite"] -= 1
				nota("Riparo Semplice: D6 %d più FOR %d. %s scarta una Ferita." % [d, g["att"]["FOR"], g["nome"]])
			else:
				nota("Riparo Semplice: D6 %d più FOR %d. Non succede nulla." % [d, g["att"]["FOR"]])
		"santuario":
			var r: Dictionary = await tira({"chi": g, "att": ["INT", "CAR"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Sapere"]}], "soglia": 1, "titolo": "Prega: INT o CAR, difficoltà 9."})
			g["terrore"] = max(0, g["terrore"] - 1)
			nota("%s guarisce 1 Terrore." % g["nome"])
			if r["succ"] >= 1:
				var altri := vivi().filter(func(x): return x != g and x["terrore"] > 0)
				if not altri.is_empty():
					var t: Dictionary = await _scegli_pg("Santuario Vuoto", "Chi altro guarisce 1 Terrore?", altri)
					t["terrore"] -= 1
					nota("%s guarisce 1 Terrore." % t["nome"])
		"favore":
			await effetto(g, "favori", 1)
		"tenda":
			var dt := rng.randi_range(1, 6)
			var alto_a: int = g["att"].values().max()
			if dt + alto_a >= 8:
				g["ferite"] = max(0, g["ferite"] - 1)
				g["traumi"] = max(0, g["traumi"] - 1)
				nota("Tenda Affidabile: D6 %d più %d. %s scarta 1 Ferita e 1 Trauma." % [dt, alto_a, g["nome"]])
			else:
				nota("Tenda Affidabile: D6 %d più %d. Non succede nulla." % [dt, alto_a])
		"mente":
			await effetto(g, "scarta_terrore", 2)
		"favori2":
			for k in (4 if g["favori"] == 0 else 2):
				await effetto(await _scegli_pg("Favore da assegnare", "Chi ottiene il Favore %d?" % (k + 1), vivi()), "favori", 1)
		"favore_coppia":
			await effetto(g, "favori", 1)
			var compagni := vivi().filter(func(x): return x != g)
			if not compagni.is_empty():
				await effetto(await _scegli_pg("Pira", "Chi altro ottiene 1 Favore?", compagni), "favori", 1)
		"fiamme_fato":
			await effetto(g, "fato", 1)
			await effetto(g, "scarta_terrore", 1)
		"fiamme":
			g["terrore"] = max(0, g["terrore"] - 1)
			nota("%s guarda nelle fiamme e guarisce 1 Terrore." % g["nome"])
		"voce":
			s["campo_pg"] = g["nome"]
			await _sotto_voce(int(a["voce"]))
	aggiornato.emit()

## Voci lette dentro la Fase di Accampamento: si leggono finché non dicono di continuare con l'Accampamento.
func _sotto_voce(n: int) -> void:
	var v = n
	var prima: int = int(s["voce"])
	for giro in 30:
		var passi = Dati.copione.get(str(int(v)))
		if passi == null:
			break
		nota("Voce %d" % int(v))
		s["voce"] = int(v)
		var r = await _passi(passi)
		if r is Dictionary and r.has("vai"):
			v = int(r["vai"])
		else:
			break
	s["voce"] = prima

## Avanzamento: la tessera va nel primo spazio libero dell'albero Primario della Professione.
func _avanza(g: Dictionary) -> void:
	var albero: Array = Dati.AVANZAMENTI.get(g["prof"], [])
	var k: int = g["avanzamenti"].size()
	if k >= albero.size():
		nota("%s tiene da parte la tessera Avanzamento: lo spazio successivo dell'albero non è ancora nel gioco." % g["nome"])
		g["avanz_in_attesa"] = int(g.get("avanz_in_attesa", 0)) + 1
		return
	var slot: Dictionary = albero[k]
	var guadagni := []
	if slot.has("att"):
		var a: String = slot["att"][0]
		if slot["att"].size() > 1:
			var i := await chiedi({"tipo": "scelta", "titolo": "Avanzamento di %s" % g["nome"], "testo": "Albero %s, spazio %d: quale Attributo aumenta di 1?" % [g["prof"], k + 1],
				"opzioni": slot["att"].map(func(x): return {"e": "%s (ora %d)" % [x, g["att"][x]]})})
			a = slot["att"][i]
		g["att"][a] = min(6, int(g["att"][a]) + 1)
		guadagni.append("%s +1" % a)
	if slot.has("pf"):
		g["pfmax"] += int(slot["pf"])
		g["pf"] += int(slot["pf"])
		guadagni.append("PF massimi +%d" % int(slot["pf"]))
	if slot.has("mob"):
		g["mob"] = min(10, int(g["mob"]) + int(slot["mob"]))
		guadagni.append("Mobilità +%d" % int(slot["mob"]))
	if slot.has("chiave"):
		if not g["chiavi"].has(slot["chiave"]):
			g["chiavi"].append(slot["chiave"])
		guadagni.append("parola chiave %s" % slot["chiave"])
	if slot.has("carte"):
		var c: String = slot["carte"][0]
		if slot["carte"].size() > 1:
			var i := await chiedi({"tipo": "scelta", "titolo": "Avanzamento di %s" % g["nome"], "testo": "Albero %s, spazio %d: quale carta ottiene?" % [g["prof"], k + 1],
				"opzioni": slot["carte"].map(func(x): return {"e": x})})
			c = slot["carte"][i]
		g["carte_extra"].append(c)
		guadagni.append("carta %s" % c)
	g["avanzamenti"].append(k + 1)
	nota("%s avanza (albero %s, spazio %d): %s." % [g["nome"], g["prof"], k + 1, ", ".join(guadagni)])
	await chiedi({"tipo": "leggi", "titolo": "Avanzamento di %s" % g["nome"], "testo": "%s mette la tessera Avanzamento nello spazio %d dell'albero %s e ottiene: %s." % [g["nome"], k + 1, g["prof"], ", ".join(guadagni)],
		"opzioni": [{"e": "Continua"}]})
	aggiornato.emit()


## ---------- Ashes of Heavens ----------

## Passi propri di AoH: traccia Esposizione al Sole (0-4), ombre che si accorciano, avvio del Foglio 1.
func _passo_aoh(p: Dictionary) -> Variant:
	if p.has("setup101"):
		s["scheda"] = 101
		if int(p["setup101"]) == 1:
			s["segnalini"] = []
			for k in Dati.LUOGHI101:
				if int(Dati.LUOGHI101[k]["ombra"]) > 0:
					s["segnalini"].append(k)
			s["sole"] = 0
			s["riposo"] = 0
			nota("Il Foglio 1 è sul tavolo: i segnalini d'ombra coprono le rocce.")
		else:
			s["gruppo"] = Dati.PARTENZA101
			s["missioni"] = [Dati.META101]
			nota("Il Gruppo è nel punto di partenza; il Faderay è la meta.")
		aggiornato.emit()
	elif p.has("sole_zero"):
		s["sole"] = 0
		nota("La traccia Esposizione al Sole si svuota.")
		aggiornato.emit()
	elif p.has("sole"):
		s["sole"] = int(s.get("sole", 0)) + int(p["sole"])
		nota("Esposizione al Sole: %d/4." % min(4, int(s["sole"])))
		aggiornato.emit()
		if int(s["sole"]) >= 4:
			s["sole"] = 4
			return {"vai": 10}
	elif p.has("ombre_riduci"):
		_ombre_riduci()
	elif p.has("setup102"):
		s["scheda"] = 102
		s["gruppo"] = Dati.NOMI102["220"]
		s["missioni"] = [Dati.NOMI102["130"], Dati.NOMI102["190"]]
		s["segnalini"] = []
		s["pericolo"] = Dati.NOMI102["80"]
		s["traccia"] = 1
		nota("Foglio 2: la caverna. Gli Scavatori sono sul Pendio Est.")
		aggiornato.emit()
	elif p.has("setup104"):
		var c: Dictionary = p["setup104"]
		s["scheda"] = int(c.get("scheda", 104))
		s["gruppo"] = c.get("gruppo", s.get("gruppo", "L’Accesso"))
		if not Dati.luoghi(int(s["scheda"])).has(s["gruppo"]):
			s["gruppo"] = "Il Posatoio"
		s["missioni"] = c.get("missioni", s.get("missioni", []))
		s["segnalini"] = []
		s["sole104"] = int(c.get("sole", 0))
		if c.has("giorni"):
			s["giorni"] = int(c["giorni"])
		nota("Foglio 4: la Distesa del Relitto Solare, di giorno.")
		aggiornato.emit()
	elif p.has("se_sole104"):
		if int(s.get("sole104", 0)) >= int(p["se_sole104"][0]):
			return await _passi(p["se_sole104"][1])
	elif p.has("sole104_ultimo"):
		s["sole104"] = 6
		nota("Il Sole è all'ultima casella della traccia.")
		aggiornato.emit()
	elif p.has("foglio_corrente"):
		return {"foglio": int(s.get("scheda", 104))}
	elif p.has("vai_qui"):
		var lq: Dictionary = Dati.luoghi(int(s.get("scheda", 104))).get(s["gruppo"], {})
		if int(lq.get("v", 0)) > 0:
			return {"vai": int(lq["v"])}
	elif p.has("scontro_astratto"):
		return {"vai": await _scontro_astratto(p["scontro_astratto"])}
	elif p.has("giorno104"):
		var gg: int = int(s.get("giorni", -1))
		if gg > 0:
			s["giorni"] = gg - 1
			nota("Il Tempo avanza: %s." % ("Fine" if int(s["giorni"]) == 0 else "%d giorni" % int(s["giorni"])))
		elif gg == 0:
			s.erase("giorni")
			nota("Il segnalino Tempo (Fine) viene tolto.")
		aggiornato.emit()
	elif p.has("sole104"):
		s["sole104"] = clampi(int(s.get("sole104", 0)) + int(p["sole104"]), 0, 6)
		nota("Traccia del Sole: casella %d di 7." % (int(s["sole104"]) + 1))
		aggiornato.emit()
	elif p.has("scavatori"):
		for k in int(p["scavatori"]):
			var r = _scavatori_muovi()
			if r != null:
				return {"vai": int(r)}
	elif p.has("memoria_tutti"):
		# tutti i ricordi A-F tornano segnati (voce 4-8: si ricominciano a smarrire)
		for x in ["A", "B", "C", "D", "E", "F"]:
			if not s["segni"].has(x):
				s["segni"].append(x)
		aggiornato.emit()
	return null

## «Le ombre si accorciano»: via i segnalini dagli spazi col numero più alto (mai quelli ∞).
func _ombre_riduci() -> void:
	var massimo := 0
	for k in s["segnalini"]:
		var o: int = int(Dati.LUOGHI101.get(k, {}).get("ombra", 0))
		if o < 9:
			massimo = max(massimo, o)
	if massimo == 0:
		return
	var resto := []
	for k in s["segnalini"]:
		if int(Dati.LUOGHI101.get(k, {}).get("ombra", 0)) != massimo:
			resto.append(k)
	s["segnalini"] = resto
	nota("Le ombre si accorciano: via i segnalini dagli spazi con il numero %d." % massimo)
	aggiornato.emit()

## Foglio 1 «Abbandonati nelle Fadelands»: Riposare all'ombra, Cercare, Strisciare oltre.
func _azione_foglio101():
	while true:
		var qui: String = s["gruppo"]
		var l: Dictionary = Dati.LUOGHI101.get(qui, {})
		var ombra_qui: bool = s["segnalini"].has(qui)
		var ops := []
		var cod := []
		if int(s.get("riposo", 0)) < 2:
			ops.append({"e": "Riposa all'ombra: %s" % ("c'è un segnalino qui: azzerate l'Esposizione" if ombra_qui else "qui non c'è ombra")})
			cod.append("riposa")
		if int(l.get("v", 0)) > 0:
			ops.append({"e": "Cerca: leggete la voce %d%s" % [int(l["v"]), "" if ombra_qui else " (+1 Esposizione al Sole)"]})
			cod.append("cerca")
		ops.append({"e": "Striscia oltre: ogni Personaggio tira, il Gruppo avanza di 1 o 2 spazi"})
		cod.append("striscia")
		var i := await chiedi({"tipo": "scelta", "titolo": "Fadelands", "testo": "Siete in: %s. Esposizione al Sole: %d/4. Caselle di Riposo usate: %d/2." % [qui, int(s["sole"]), int(s.get("riposo", 0))], "opzioni": ops})
		var a: String = cod[i]
		if a == "riposa":
			nota("Azione: Riposare all'ombra.")
			if ombra_qui:
				s["sole"] = 0
			s["riposo"] = int(s.get("riposo", 0)) + 1
			aggiornato.emit()
			return 11
		if a == "cerca":
			nota("Azione: Cercare in %s." % qui)
			if not ombra_qui:
				var r = await _passo_aoh({"sole": 1})
				if r != null:
					return r["vai"]
			return int(l["v"])
		# Strisciare oltre
		nota("Azione: Strisciare oltre.")
		var tot := 0
		var d: int = 7 if s["segni"].has("Z") else 10
		for g in vivi():
			var res: Dictionary = await tira({"chi": g, "att": ["FOR", "AGI"], "diff": d, "bonus": [], "soglia": 0, "titolo": "Strisciare oltre: ogni successo del Gruppo conta."})
			tot += int(res["succ"])
			if _gruppo_ha_chiavi_di(g):
				tot += 1
		nota("Successi del Gruppo: %d." % tot)
		var passi := 2 if tot >= 2 else (1 if tot == 1 else 0)
		if passi == 0:
			for g in vivi():
				effetto(g, "fato", 1)
			nota("Nessun successo: ogni Personaggio guadagna 1 Fato.")
		for k in passi:
			var vic: Array = Dati.vicini(s["gruppo"], 101)
			var ops2 := []
			for v in vic:
				ops2.append({"e": "%s%s" % [v, " (ombra)" if s["segnalini"].has(v) else ""], "luogo": v})
			var j := await chiedi({"tipo": "casella", "titolo": "Avanzate (%d di %d)" % [k + 1, passi], "testo": "Toccate lo spazio dove spostare il Gruppo.", "opzioni": ops2})
			s["gruppo"] = vic[j]
			nota("Il Gruppo avanza in %s." % vic[j])
			aggiornato.emit()
		if not s["segnalini"].has(s["gruppo"]):
			var r2 = await _passo_aoh({"sole": 2})
			if r2 != null:
				_ombre_riduci()
				return r2["vai"]
		_ombre_riduci()
		if int(s["sole"]) >= 4:
			s["sole"] = 4
			return 10
	return null

func _gruppo_ha_chiavi_di(g: Dictionary) -> bool:
	for c in ["Splendore", "Fadelands", "Orientamento", "Tempra", "Sopravvivenza"]:
		if g["chiavi"].has(c):
			return true
	return false


## Foglio 2 «Caverna»: gli Scavatori percorrono in senso orario l'anello dei triangoli 1-8.
## Restituisce null, 59 (incontro con il Gruppo) o 71 (traccia già all'ultima casella: sciame).
func _scavatori_muovi() -> Variant:
	if str(s.get("pericolo", "")) == "":
		return null
	var anello: Array = Dati.ANELLO102
	var tr: int = clampi(int(s.get("traccia", 1)), 1, 4)
	var passi := 1
	if tr == 2:
		passi = rng.randi_range(1, 2)
	elif tr == 3:
		passi = rng.randi_range(1, 3)
	elif tr == 4:
		passi = rng.randi_range(1, 4)
	for k in passi:
		var idx: int = anello.find(s["pericolo"])
		if idx < 0:
			return null
		var nuovo: int = (idx + 1) % anello.size()
		if nuovo == 0:
			if int(s.get("traccia", 1)) >= 4:
				s["gruppo"] = ""
				nota("Gli Scavatori completano il giro con la traccia all'ultima casella: uno sciame vi assale!")
				aggiornato.emit()
				return 71
			s["traccia"] = int(s.get("traccia", 1)) + 1
			nota("Gli Scavatori avanzano nella loro traccia: %d/4." % int(s["traccia"]))
		s["pericolo"] = anello[nuovo]
		nota("Gli Scavatori si muovono in: %s." % anello[nuovo])
		aggiornato.emit()
		if s["pericolo"] == s["gruppo"]:
			return 59
	return null

## Foglio 2: Muovi (1 spazio, 2 con Luce o Sotterraneo), Aspetta, Esplora.
## Scontro risolto in forma astratta (finché il tabellone tattico non c'è): tre round di tiri, ognuno col suo attacco migliore.
func _scontro_astratto(c: Dictionary) -> int:
	var tot := 0
	var diff: int = int(c.get("diff", 9))
	nota("Scontro in forma astratta (il tabellone tattico di questo scontro non è ancora disponibile).")
	for round_n in range(1, 4):
		var succ_round := 0
		for g in vivi():
			var att: String = "FOR" if int(g["att"].get("FOR", 0)) >= int(g["att"].get("AGI", 0)) else "AGI"
			var r: Dictionary = await tira({"chi": g, "att": [att], "diff": diff, "bonus": [], "soglia": 1, "titolo": "%s combatte (round %d di 3)." % [g["nome"], round_n]})
			succ_round += int(r["succ"])
		tot += succ_round
		if succ_round < n_pg():
			for g in vivi():
				var dn: int = max(0, int(c.get("danni", 4)) - int(g["att"].get("FOR", 0)))
				g["pf"] = max(1, g["pf"] - dn)
				nota("%s subisce %d danni (PF %d)." % [g["nome"], dn, g["pf"]])
		aggiornato.emit()
	return int(c["vittoria"]) if tot >= 2 * n_pg() else int(c["sconfitta"])

## Foglio 4, la Distesa del Relitto Solare: Viaggia, Esplora, Aspetta; la traccia del Sole ha 7 caselle.
## Foglio 9, Filone (miniera): si Esplora lo spazio in cui si trova il Gruppo oppure ci si Riposa (Campo + Allerta +2).
## Chi porta la Corazza Recuperata (si chiede una volta sola).
func _portatore() -> Dictionary:
	var v := vivi()
	if v.size() == 1:
		return v[0]
	for g in v:
		if g["i"] == s.get("portatore", -1):
			return g
	var i := await chiedi({"tipo": "scelta", "titolo": "La Corazza Recuperata", "testo": "Chi porta la Corazza Recuperata?", "opzioni": v.map(func(x): return {"e": x["nome"]})})
	s["portatore"] = v[i]["i"]
	return v[i]

## Il sarcofago: il Divinum scatenato investe un Personaggio scelto (Divinum, un Attributo o PF/MOB, Terrore).
func _reliquia111(ter: int) -> void:
	var v := vivi()
	var g: Dictionary = v[0]
	if v.size() > 1:
		var i := await chiedi({"tipo": "scelta", "titolo": "Il Divinum scatenato", "testo": "Chi tocca il sarcofago? Il Divinum investe quel Personaggio.", "opzioni": v.map(func(x): return {"e": x["nome"]})})
		g = v[i]
	if int(g["div"]) <= 8:
		_migliora_divinum(g)
	var ops := []
	var cod := []
	for k in g["att"]:
		if int(g["att"][k]) in [1, 2]:
			ops.append({"e": "Migliora %s di 1 (ora %d)" % [k, int(g["att"][k])]})
			cod.append(k)
	ops.append({"e": "PF massimi e MOB +2"})
	cod.append("pf")
	var j := await chiedi({"tipo": "scelta", "titolo": "Il Divinum di %s" % g["nome"], "testo": "Migliorate un Attributo di valore 1 o 2, oppure i PF massimi e la MOB di 2.", "opzioni": ops})
	if cod[j] == "pf":
		g["pfmax"] = int(g["pfmax"]) + 2
		g["pf"] = int(g["pf"]) + 2
		g["mob"] = int(g["mob"]) + 2
		nota("%s: PF massimi e MOB +2." % g["nome"])
	else:
		g["att"][cod[j]] = int(g["att"][cod[j]]) + 1
		nota("%s: %s sale a %d." % [g["nome"], cod[j], int(g["att"][cod[j]])])
	await effetto(g, "terrore", ter)
	nota("%s ottiene %d Terrore." % [g["nome"], ter])
	aggiornato.emit()

## Costo in cariche: un numero, oppure «C-1» (numero di Personaggi meno uno).
func _costo_cariche(v) -> int:
	if str(v) == "C-1":
		return maxi(0, n_pg() - 1)
	return int(v)

## Foglio 11, Fuga dal Filone: l'unica Azione è Esplorare lo spazio del Gruppo; a Pericolo Critico si va alla 799.
func _azione_foglio111():
	if int(s["dng"]) >= 3:
		nota("Il Pericolo è Critico: gli inseguitori vi raggiungono.")
		return 799
	var l: Dictionary = Dati.LUOGHI111.get(s["gruppo"], {})
	nota("Azione: Esplora %s." % s["gruppo"])
	return int(l.get("v", 740))

func _azione_foglio109():
	while true:
		var qui: String = s["gruppo"]
		var l: Dictionary = Dati.LUOGHI109.get(qui, {})
		var ops := [{"e": "Riposare: fate l'Accampamento e l'Allerta avanza di 2"}]
		var cod := ["riposa"]
		if int(l.get("v", 0)) > 0:
			ops.push_front({"e": "Esplora: leggete la voce %d" % int(l["v"])})
			cod.push_front("esplora")
		var i := await chiedi({"tipo": "scelta", "titolo": "Il Filone", "testo": "Siete in: %s. Allerta: %d di 9." % [qui, int(s.get("allerta", 0))], "opzioni": ops})
		if cod[i] == "esplora":
			nota("Azione: Esplora %s." % qui)
			return int(l["v"])
		nota("Azione: Riposare.")
		await _campo()
		var r = _allerta(2)
		if r != null:
			return r
	return null

## Fa avanzare la traccia Allerta; alla casella 9 si va alla voce 542.
func _allerta(q: int):
	s["allerta"] = mini(9, int(s.get("allerta", 0)) + q)
	nota("Allerta: casella %d di 9." % int(s["allerta"]))
	aggiornato.emit()
	if int(s["allerta"]) >= 9:
		s["allerta"] = 9
		return 542
	return null

func _azione_foglio104(sc := 104):
	while true:
		if int(s.get("sole104", 0)) >= 6:
			nota("La traccia è all'ultima casella: non si possono fare nuove Azioni.")
			return 275 if sc == 104 else 365
		var qui: String = s["gruppo"]
		var l: Dictionary = Dati.luoghi(sc).get(qui, {})
		var sole: int = int(s.get("sole104", 0))
		var cerchio: bool = bool(l.get("cerchio", false))
		var passi := 1
		if cerchio and _gruppo_ha(["Cittadino", "Terre di Mezzo"]):
			passi = 2
		elif not cerchio and _gruppo_ha(["Fadelands", "Orientamento"]):
			passi = 2
		var ops := [{"e": "Viaggia: la traccia del Sole avanza di 1 e il Gruppo si muove di %d spazio/i" % passi},
			{"e": "Aspetta: la traccia del Sole avanza del numero che scegliete"}]
		var cod := ["viaggia", "aspetta"]
		if sc == 106:
			ops.append({"e": "Accampatevi: fate l'Accampamento; la traccia arriva alla fine"})
			cod.append("campo")
		if int(l.get("v", 0)) > 0:
			ops.push_front({"e": "Esplora: leggete la voce %d" % int(l["v"])})
			cod.push_front("esplora")
		var i := await chiedi({"tipo": "scelta", "titolo": "Avamposto del Pellicano", "testo": "Siete in: %s. Traccia del Sole: casella %d di 7." % [qui, sole + 1], "opzioni": ops})
		var a: String = cod[i]
		if a == "esplora":
			nota("Azione: Esplora %s." % qui)
			return int(l["v"])
		if a == "campo":
			nota("Azione: Accampatevi.")
			await _campo()
			s["sole104"] = 6
			aggiornato.emit()
			return 365
		if a == "aspetta":
			var o2 := []
			for k in range(1, 7 - sole):
				o2.append({"e": "Avanza di %d" % k})
			o2.append({"e": "Annulla"})
			var j := await chiedi({"tipo": "scelta", "titolo": "Aspettare", "testo": "Di quante caselle avanza il Sole?", "opzioni": o2})
			if j >= o2.size() - 1:
				continue
			s["sole104"] = sole + j + 1
			nota("Azione: Aspetta (Sole: casella %d di 7)." % (int(s["sole104"]) + 1))
			aggiornato.emit()
			continue
		# viaggia
		var dist := {qui: 0}
		var coda := [qui]
		while not coda.is_empty():
			var x: String = coda.pop_front()
			for w in Dati.vicini(x, sc):
				if not dist.has(w):
					dist[w] = dist[x] + 1
					coda.append(w)
		var vic := []
		for k in dist:
			if dist[k] > 0 and dist[k] <= passi:
				vic.append(k)
		var ops2 := []
		for k in vic:
			ops2.append({"e": "%s (%d)" % [k, dist[k]], "luogo": k})
		ops2.append({"e": "Annulla"})
		var j2 := await chiedi({"tipo": "casella", "titolo": "Viaggia", "testo": "Toccate lo spazio di arrivo (fino a %d spazi)." % passi, "opzioni": ops2})
		if j2 >= vic.size():
			continue
		s["gruppo"] = vic[j2]
		s["sole104"] = sole + 1
		nota("Azione: Viaggia verso %s (Sole: casella %d di 7)." % [vic[j2], int(s["sole104"]) + 1])
		aggiornato.emit()
	return null

func _azione_foglio102():
	while true:
		var qui: String = s["gruppo"]
		var l: Dictionary = Dati.LUOGHI102.get(qui, {})
		var ops := []
		var cod := ["muovi", "aspetta"]
		var veloce := vivi().any(func(x): return x["chiavi"].has("Luce") or x["chiavi"].has("Sotterraneo"))
		ops.append({"e": "Muovi: il Gruppo avanza di %d spazio/i, poi si muovono gli Scavatori" % (2 if veloce else 1)})
		ops.append({"e": "Aspetta: si muovono gli Scavatori"})
		if int(l.get("v", 0)) > 0:
			ops.append({"e": "Esplora: leggete la voce %d" % int(l["v"])})
			cod.append("esplora")
		var i := await chiedi({"tipo": "scelta", "titolo": "Caverna", "testo": "Siete in: %s. Scavatori in: %s (traccia %d/4)." % [qui, s["pericolo"], int(s.get("traccia", 1))], "opzioni": ops})
		var a: String = cod[i]
		if a == "esplora":
			nota("Azione: Esplora %s." % qui)
			return int(l["v"])
		if a == "muovi":
			var n_passi: int = 2 if veloce else 1
			for k in n_passi:
				var vic: Array = Dati.vicini(s["gruppo"], 102)
				var ops2 := []
				for v in vic:
					ops2.append({"e": str(v) + (" (Scavatori)" if s["pericolo"] == v else ""), "luogo": v})
				if k > 0:
					ops2.append({"e": "Fermatevi qui"})
				var j := await chiedi({"tipo": "casella", "titolo": "Muovi", "testo": "Toccate lo spazio di arrivo.", "opzioni": ops2})
				if j >= vic.size():
					break
				s["gruppo"] = vic[j]
				nota("Il Gruppo si muove in %s." % vic[j])
				aggiornato.emit()
				if s["pericolo"] == s["gruppo"]:
					return 59
		else:
			nota("Azione: Aspetta.")
		var r = _scavatori_muovi()
		if r != null:
			return int(r)
	return null


## Scontro con la Femmina di Scavatore (Foglio 3), in forma astratta: niente griglia né carte attivazione.
## Esiti: 66 vittoria, 87 Scavatori spaventati, 84 tane crollate, 228 sconfitta.
func _scontro_scavatori(rumore: bool) -> int:
	var pf_f: int = 6 + 4 * n_pg()
	var spaventati := 0
	var crolli := 0
	var turno := 0
	nota("Scontro: la Femmina di Scavatore ha %d PF." % pf_f)
	while true:
		turno += 1
		for g in vivi():
			if g["pf"] <= 0:
				continue
			var ops := [{"e": "Attaccare la Femmina (Forza o Agilità, difficoltà 9)"}]
			var cod := ["att"]
			if rumore:
				ops.append({"e": "Fare rumore con gli attrezzi (spaventa gli Scavatori)"})
				cod.append("rum")
			if s["segni"].has("H"):
				ops.append({"e": "Usare la polvere dwergen per far crollare il terreno"})
				cod.append("crollo")
			var i: int = await chiedi({"tipo": "scelta", "titolo": "Scontro, round %d" % turno, "testo": "%s (PF %d). Femmina: %d PF. Scavatori spaventati: %d/%d." % [g["nome"], g["pf"], pf_f, spaventati, n_pg() + 3], "opzioni": ops})
			if cod[i] == "att":
				var r: Dictionary = await tira({"chi": g, "att": ["FOR", "AGI"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Grande", "Portata", "Tempra"]}], "soglia": 1, "titolo": "%s attacca la Femmina di Scavatore: ogni successo toglie 2 PF." % g["nome"]})
				pf_f -= 2 * int(r["succ"])
				nota("La Femmina perde %d PF (restano %d)." % [2 * int(r["succ"]), max(0, pf_f)])
			elif cod[i] == "rum":
				spaventati += 1
				nota("Gli Scavatori si spaventano: %d/%d." % [spaventati, n_pg() + 3])
			else:
				crolli += 1
				nota("Il terreno crolla sulle tane: %d/3." % crolli)
			if pf_f <= 0:
				return 66 if spaventati < n_pg() + 3 else 87
			if spaventati >= n_pg() + 3:
				return 87
			if crolli >= 3:
				return 84
		var bersagli := vivi().filter(func(x): return x["pf"] > 0)
		if bersagli.is_empty():
			return 228
		var b: Dictionary = bersagli[rng.randi() % bersagli.size()]
		var danno: int = max(1, 6 - int(b["att"].get("FOR", 0)))
		b["pf"] = max(0, b["pf"] - danno)
		nota("La Femmina colpisce %s: %d danni (PF %d)." % [b["nome"], danno, b["pf"]])
		await terrore(b)
		if vivi().all(func(x): return x["pf"] <= 0):
			return 228
		aggiornato.emit()
	return 228


func _tira_div(g: Dictionary, forza_d20: bool = false) -> int:
	var f: int = 20 if forza_d20 else int(g["div"])
	if f == 16:
		return rng.randi_range(1, 12) + rng.randi_range(1, 4)
	if f == 26:
		return rng.randi_range(1, 20) + rng.randi_range(1, 6)
	return rng.randi_range(1, max(2, f))

## Foglio 12: enigma dei servitori (versione semplificata). Quattro case da raggiungere con un segnalino,
## ciascuna con la sequenza spingi, spingi, stringi/tira (quest'ultimo richiede un tiro Divinum, 6+).
func _enigma12(spec: Dictionary) -> void:
	var casa := [0, 0, 0, 0]
	var fugace := 1 if spec.get("fugace_inizio", false) else 0
	var bianchi: int = int(spec.get("bianchi", 4))
	if spec.has("piu_se_chiavi") and _gruppo_ha(spec["piu_se_chiavi"]):
		bianchi += 1
	if int(s["dng"]) >= 3:
		fugace = 1
	var sacco: Array = []
	var turno_pg := 0
	var persone := vivi()
	if persone.is_empty():
		return
	var consegne := 0
	while consegne < 4:
		if sacco.is_empty():
			sacco = []
			for k in bianchi:
				sacco.append("b")
			sacco.append("n")
			sacco.shuffle()
		var tk: String = sacco.pop_back()
		if tk == "n":
			fugace += 1
			nota("Pesca il gettone nero: un segnalino in Tempo Fugace (%d)." % fugace)
			continue
		var g: Dictionary = persone[turno_pg % persone.size()]
		turno_pg += 1
		nota("Turno di %s: 2 Azioni." % g["nome"])
		for a in 2:
			if consegne >= 4:
				break
			var ops := []
			var idx := []
			for h in 4:
				if casa[h] < 3:
					idx.append(h)
					var prossimo := "Spingete il segnalino" if casa[h] < 2 else "Stringete o tirate (tiro Divinum, 6+)"
					ops.append({"e": "Servitore %d – %s (passo %d di 3)" % [h + 1, prossimo, casa[h] + 1]})
			ops.append({"e": "Cambiate Zona d'Influenza (la nuova Azione è gratis)"})
			var c := await chiedi({"tipo": "scelta", "titolo": "%s: Azione %d di 2" % [g["nome"], a + 1], "testo": "Servitori: ogni casa ha bisogno di tre passi. Nessuna comunicazione fra i giocatori finché l'Obiettivo non è raggiunto. Tempo Fugace: %d." % fugace, "opzioni": ops})
			if c >= idx.size():
				continue
			var h2: int = idx[c]
			if casa[h2] < 2:
				casa[h2] += 1
				nota("Il segnalino avanza verso la casa %d." % (h2 + 1))
			else:
				var coraz: bool = g["zaino"].has("Corazza Recuperata")
				var rd := _tira_div(g, coraz)
				nota("%s tira il Divinum%s: %d." % [g["nome"], " (D20 con la Corazza)" if coraz else "", rd])
				if coraz and rd <= 2 and int(s["cariche"]) > 0:
					s["cariche"] = int(s["cariche"]) - 1
					nota("La Corazza perde 1 carica.")
				if rd < 6:
					fugace += 1
					nota("Meno di 6: un segnalino in Tempo Fugace (%d), ma l'effetto riesce lo stesso." % fugace)
				casa[h2] = 3
				consegne += 1
				nota("Un segnalino raggiunge la sua casa (%d di 4)." % consegne)
	s["fugace"] = fugace
	nota("Enigma risolto con %d segnalini in Tempo Fugace." % fugace)
	aggiornato.emit()


## ---- Fogli 13 e 14: il viaggio nelle Fadelands ----
func _rc(n: String) -> Vector2i:
	return Vector2i(int(n.substr(1)), "ABCDE".find(n.substr(0, 1)))

func _nome_rc(c: int, r: int) -> String:
	return "%s%d" % ["ABCDE"[r], c]

func _vicini113(n: String) -> Array:
	var v: Vector2i = _rc(n)
	var out := []
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q: Vector2i = v + d
		if q.x < 1 or q.x > 9 or q.y < 0 or q.y > 4:
			continue
		var nm := _nome_rc(q.x, q.y)
		if Dati.LUOGHI113.has(nm) and Dati.LUOGHI113[nm]["tipo"] != "X":
			out.append(nm)
	return out

func _entro113(da: String, n: int) -> Array:
	var visti := {da: 0}
	var coda := [da]
	while not coda.is_empty():
		var c: String = coda.pop_front()
		if int(visti[c]) >= n:
			continue
		for v in _vicini113(c):
			if not visti.has(v):
				visti[v] = int(visti[c]) + 1
				coda.append(v)
	var out := []
	for k in visti:
		if k != da:
			out.append(k)
	return out

func _cella_gaze(spec) -> String:
	if spec is String and Dati.LUOGHI113.has(spec):
		return spec
	var qui: String = s["gruppo"]
	if spec is Dictionary and spec.has("raggio"):
		var cand := _entro113(qui, int(spec["raggio"]))
		if cand.is_empty():
			return qui
		return cand[rng.randi() % cand.size()]
	if spec is Dictionary and spec.has("sinistra_pericolo"):
		var dcol: int = maxi(0, int(s.get("danger", 0)) - 2)
		var cand2 := []
		for k in Dati.LUOGHI113:
			if Dati.LUOGHI113[k]["tipo"] != "X" and _rc(k).x < maxi(2, dcol):
				cand2.append(k)
		return cand2[rng.randi() % cand2.size()] if not cand2.is_empty() else "D1"
	return qui

## Regola speciale «Il tempo passa» del Foglio 14.
func _tempo_passa():
	if not s["segni"].has("B"):
		return {"vai": 889}
	var qui: String = s["gruppo"]
	var cella: Dictionary = Dati.LUOGHI113.get(qui, {})
	var tipo: String = cella.get("tipo", "M")
	for g in vivi():
		if tipo == "S" and not g["zaino"].has("Corazza Recuperata"):
			await effetto(g, "ferita", 1)
		elif tipo == "P":
			await effetto(g, "terrore", 1)
			g["pf"] = max(1, g["pf"] - 1)
	if tipo == "S":
		nota("Pieno sole: chi non ha la Corazza subisce una Ferita.")
	elif tipo == "P":
		nota("Mezz'ombra: 1 Terrore e 1 PF a testa.")
	var dslot: int = int(s.get("danger", -1))
	if dslot >= 0:
		var dcol: int = dslot - 2
		var pcol: int = _rc(qui).x
		if dcol >= 1 and pcol == dcol:
			for g in vivi():
				await effetto(g, "terrore", 2)
			nota("Gli inseguitori vi hanno raggiunto: 2 Terrore a testa.")
		elif dcol >= 1 and pcol == dcol - 1:
			for g in vivi():
				await effetto(g, "ferita", 1)
			nota("Gli inseguitori sono alle porte: una Ferita a testa.")
		s["danger"] = mini(11, dslot + 1)
	var gz: String = str(s.get("pericolo", ""))
	if gz != "":
		var volte := 2 if int(cella.get("dop", 0)) == 1 else 1
		for k in volte:
			var a: Vector2i = _rc(gz)
			var b: Vector2i = _rc(qui)
			if a == b:
				break
			var migliori := []
			var d0: int = abs(a.x - b.x) + abs(a.y - b.y)
			for dd in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = a + dd
				if q.x < 1 or q.x > 9 or q.y < 0 or q.y > 4:
					continue
				var nm := _nome_rc(q.x, q.y)
				if not Dati.LUOGHI113.has(nm) or abs(q.x - b.x) + abs(q.y - b.y) >= d0:
					continue
				migliori.append(nm)
			if migliori.is_empty():
				break
			var allineati := migliori.filter(func(x): return _rc(x).x == b.x or _rc(x).y == b.y)
			var pool: Array = allineati if not allineati.is_empty() else migliori
			gz = pool[rng.randi() % pool.size()]
		s["pericolo"] = gz
		nota("Il Gazewraith si avvicina: ora è in %s." % gz)
		var a2: Vector2i = _rc(gz)
		var b2: Vector2i = _rc(qui)
		if a2 == b2:
			s["evil"] = int(s.get("evil", 0)) + 2
		elif a2.x == b2.x or a2.y == b2.y:
			s["evil"] = int(s.get("evil", 0)) + 1
		if int(s["evil"]) >= 6:
			for g in vivi():
				await effetto(g, "ferita", 1)
			s["evil"] = 0
			nota("Lo Sguardo Maligno si completa: una Ferita a testa. La traccia si svuota.")
		else:
			nota("Sguardo Maligno: %d di 6." % int(s["evil"]))
	aggiornato.emit()
	return {"foglio": 113}

func _azione_foglio113():
	while true:
		var qui: String = s["gruppo"]
		var l: Dictionary = Dati.LUOGHI113.get(qui, {})
		var cargo: Array = s.get("cargo", [])
		var ops := [{"e": "Marcia: il Gruppo si muove fino a 2 spazi; poi il tempo passa"}]
		var cod := ["marcia"]
		if cargo.size() <= int(s.get("transp", 0)):
			ops.append({"e": "Marcia forzata: fino a 3 spazi, ogni Personaggio perde 1 PF; poi il tempo passa"})
			cod.append("forzata")
		if not cargo.is_empty():
			ops.append({"e": "Lasciate il carico qui (%s)" % ", ".join(cargo)})
			cod.append("lascia")
		if not s.get("lasciati", {}).get(qui, []).is_empty():
			ops.append({"e": "Raccogliete il carico: %s" % ", ".join(s["lasciati"][qui])})
			cod.append("raccogli")
		if int(l.get("v", 0)) > 0:
			ops.push_front({"e": "Esplora: leggete la voce %d" % int(l["v"])})
			cod.push_front("esplora")
		var i := await chiedi({"tipo": "scelta", "titolo": "Verso Evershade", "testo": "Siete in %s. Sguardo Maligno %d/6. Carico: %s. Trasporto: %d." % [qui, int(s.get("evil", 0)), ", ".join(cargo) if not cargo.is_empty() else "nulla", int(s.get("transp", 0))], "opzioni": ops})
		var a: String = cod[i]
		if a == "esplora":
			nota("Azione: Esplora %s." % qui)
			return int(l["v"])
		if a == "marcia" or a == "forzata":
			var n: int = 2 if a == "marcia" else 3
			var dest := _entro113(qui, n)
			var op2 := dest.map(func(x): return {"e": "%s%s" % [x, " (voce %d)" % int(Dati.LUOGHI113[x]["v"]) if int(Dati.LUOGHI113[x]["v"]) > 0 else ""]})
			op2.append({"e": "Restate dove siete"})
			var j := await chiedi({"tipo": "scelta", "titolo": "Dove andate?", "testo": "Spazi raggiungibili entro %d passi." % n, "opzioni": op2})
			if j < dest.size():
				s["gruppo"] = dest[j]
			if a == "forzata":
				for g in vivi():
					g["pf"] = max(1, g["pf"] - 1)
			aggiornato.emit()
			var rtp = await _tempo_passa()
			if rtp is Dictionary and rtp.has("vai"):
				return int(rtp["vai"])
			return -113
		if a == "lascia":
			var d: Dictionary = s.get("lasciati", {})
			d[qui] = cargo.duplicate()
			s["lasciati"] = d
			s["cargo"] = []
			nota("Lasciate il carico qui.")
		elif a == "raccogli":
			s["cargo"] = s["lasciati"][qui].duplicate()
			s["lasciati"].erase(qui)
			nota("Raccogliete il carico.")
		aggiornato.emit()
	return null


## ---------- Song of Luada ----------
## Segnalino Tempo del Meteo (8 caselle, come sul segnalino): 1 Sereno, 2 Tempesta, 3 Pioggia, 4 Pioggia, 5 Sereno, 6 Pioggia, 7 Tempesta, 8 Pioggia.
## meteo 0 = sereno, 1 = pioggia, 2 = tempesta.
const METEO_SLOT := [0, 2, 1, 1, 0, 1, 2, 1]
## Tracciato dei Giorni (Foglio 1): caselle 1-4, voce 11, casella 5, voce 99.
const GIORNI_SOL := [0, 0, 0, 0, 11, 0, 99]
const CHIAVI_TERRENO_SOL := {"piane": ["Addestrare Animali", "Comando", "Terre di Confine", "Rurale", "Vigilanza"], "acque": ["Arte", "Fascino", "Diplomazia", "Terre di Mezzo"], "boschi": ["Cuore", "Luce", "Orientamento", "Sopravvivenza", "Furtività", "Selvaggio"], "monti": ["Atletica", "Portata", "Tempra", "Sotterraneo", "Selvaggio"]}
const IMPRESE_SOL := ["Alleato degli Scudi della Luna", "Agente dei Livellatori", "Spia della Mente Sovrana", "Compagno di Kestrel", "Salvatore delle Terre di Mezzo", "Salvatore delle Terre di Confine", "Salvatore delle Fadelands", "Rovina delle Terre di Mezzo", "Terrore di Valerius"]

func meteo() -> int:
	return METEO_SLOT[clampi(int(s.get("tsol", 1)) - 1, 0, 7)]

func meteo_nome() -> String:
	return ["Sereno", "Pioggia", "Tempesta"][meteo()]

func _tempo_sol(n: int) -> void:
	for k in n:
		s["tsol"] = int(s.get("tsol", 1)) + 1
		if int(s["tsol"]) > 8:
			s["tsol"] = 1
		if int(s["tsol"]) == 8 and not s.get("giorni_via", false):
			s["gsol"] = int(s.get("gsol", 0)) + 1
			nota("Il segnalino Tempo raggiunge la casella 8: il segnalino dei Giorni avanza.")
	aggiornato.emit()

func _passo_sol(p: Dictionary) -> Variant:
	if p.has("imprese_sol"):
		var scelte: Array = s.get("imprese", [])
		while true:
			var ops := []
			for im in IMPRESE_SOL:
				ops.append({"e": "%s%s" % [im, " (sì)" if scelte.has(im) else ""]})
			ops.append({"e": "Fatto: queste sono tutte le Imprese che avete"})
			var i: int = await chiedi({"tipo": "scelta", "titolo": "Le vostre Imprese", "testo": "Song of Luada continua le vostre avventure precedenti. Toccate le Imprese che avete già ottenuto (toccatela di nuovo per toglierla), poi confermate.", "opzioni": ops})
			if i >= IMPRESE_SOL.size():
				break
			if scelte.has(IMPRESE_SOL[i]):
				scelte.erase(IMPRESE_SOL[i])
			else:
				scelte.append(IMPRESE_SOL[i])
		s["imprese"] = scelte
	elif p.has("setup_sol1"):
		s["scheda"] = 201
		s["tsol"] = 1
		s["gsol"] = 0
		s["gruppo"] = Dati.LUOGHI201.keys()[0] if p["setup_sol1"] == 0 else str(p["setup_sol1"])
		aggiornato.emit()
	elif p.has("tempo_sol"):
		_tempo_sol(int(p["tempo_sol"]))
	elif p.has("perdi_pf_chiavi"):
		var cfg: Dictionary = p["perdi_pf_chiavi"]
		for g in vivi():
			var ha := false
			for c in cfg["chiavi"]:
				if g["chiavi"].has(c):
					ha = true
			var q: int = int(cfg["con"]) if ha else int(cfg["senza"])
			g["pf"] = max(1, g["pf"] - q)
			nota("%s perde %d PF." % [g["nome"], q])
			if not ha and int(cfg.get("terrore_senza", 0)) > 0:
				await effetto(g, "terrore", int(cfg["terrore_senza"]))
		aggiornato.emit()
	elif p.has("nota"):
		nota(str(p["nota"]))
	elif p.has("giorni_sol_avanza"):
		s["gsol"] = int(s.get("gsol", 0)) + 1
		aggiornato.emit()
	elif p.has("gruppo_in_sol"):
		s["gruppo"] = str(p["gruppo_in_sol"])
		aggiornato.emit()
	elif p.has("se_meteo"):
		var chiave: String = ["sereno", "pioggia", "tempesta"][meteo()]
		if p["se_meteo"].has(chiave):
			return await _passi(p["se_meteo"][chiave])
	elif p.has("settimane"):
		_settimane(s["segnalini"].count(s["gruppo"]) if str(p["settimane"]) == "segnalini" else int(p["settimane"]))
	elif p.has("segnalini_tranne_uno"):
		while s["segnalini"].count(s["gruppo"]) > 1:
			s["segnalini"].erase(s["gruppo"])
		aggiornato.emit()
	elif p.has("giorno_enigma"):
		s["giorni_enigma"] = int(s.get("giorni_enigma", 1)) + 1 if int(p["giorno_enigma"]) > 0 else 1
		if int(p["giorno_enigma"]) > 0:
			nota("È passato un altro giorno: siete al giorno %d." % s["giorni_enigma"])
	elif p.has("se_giorni_enigma_max"):
		if int(s.get("giorni_enigma", 1)) <= int(p["se_giorni_enigma_max"]):
			return await _passi(p["passi"])
	elif p.has("setup_sol3"):
		s["scheda"] = 203
		s["gruppo"] = "121"
		s["segnalini"] = []
		s["settimana"] = 1
		s["riposo_sol"] = false
		s["canto_sol"] = false
		_terreni_bonus_sol(CHIAVI_TERRENO_SOL)
		aggiornato.emit()
	elif p.has("terrore_con"):
		for g in vivi():
			if p["terrore_con"].any(func(c): return g["chiavi"].has(c)):
				await effetto(g, "terrore", 1)
	elif p.has("se_spazio"):
		if p["se_spazio"].any(func(x): return str(int(x)) == str(s["gruppo"])):
			return await _passi(p["passi"])
	elif p.has("adiacente_sol"):
		var ad: Array = Dati.esagoni_vicini(s["gruppo"])
		if p["adiacente_sol"] is String:
			ad = ad.filter(func(x): return Dati.terreni(x)[x].has(p["adiacente_sol"]))
		if p.has("terra"):
			ad = ad.filter(func(x): return not Dati.terreni(x)[x].has("mare"))
		await _vai_spazio("Spostate il Gruppo", "Toccate sulla mappa lo spazio adiacente dove mettere il Gruppo.", ad)
	elif p.has("spazio_sol"):
		await _vai_spazio("Le gallerie degli shrewick", "Toccate lo spazio dove volete arrivare.", Dati.TERRENI203.keys().filter(func(x): return Dati.TERRENI203[x].has(p["spazio_sol"])))
	elif p.has("fiume_sol"):
		var raggio := _lungo_terreno("acque", int(p["fiume_sol"]))
		raggio.append(s["gruppo"])
		await _vai_spazio("Lungo le Vie d'Acqua", "Toccate lo spazio dove sbarcare, oppure quello in cui siete per restare.", raggio)
	elif p.has("obelisco_sol"):
		var og: Dictionary = await _scegli_pg("L'obelisco", "Chi tira il suo dado Divinum?", vivi())
		var od: int = rng.randi_range(1, max(4, int(og["div"])))
		var passi_o: int = 1 if od <= 4 else (2 if od <= 8 else 3)
		nota("%s tira il Divinum: %d." % [og["nome"], od])
		var mete_o := []
		for dir in 6:
			var x: String = s["gruppo"]
			for k in passi_o:
				if x != "":
					x = Dati.esagono(x, dir)
			if x != "":
				mete_o.append(x)
		await _vai_spazio("L'obelisco", "Il dado Divinum dà %d. Il Gruppo si muove in linea retta, distanza %d. Toccate la destinazione." % [od, passi_o], mete_o)
	elif p.has("bonus_terreno"):
		if not s["terreni_bonus"].has(p["bonus_terreno"]):
			s["terreni_bonus"].append(p["bonus_terreno"])
	elif p.has("riposo_libero"):
		s["riposo_sol"] = false
		nota("Potete Riposare di nuovo.")
		aggiornato.emit()
	elif p.has("senza_chiavi_sol"):
		if not _gruppo_ha(p["senza_chiavi_sol"]):
			return await _passi(p["passi"])
	elif p.has("compra_sol"):
		await _compra_sol(p["compra_sol"])
	elif p.has("tiro_ognuno"):
		await _tiro_ognuno(p["tiro_ognuno"])
	elif p.has("tiro_somma"):
		var ts: Dictionary = p["tiro_somma"]
		var somma := 0
		var servono: int = int(ts["per_pg"]) * n_pg()
		for g in vivi():
			var rt: Dictionary = await tira({"chi": g, "att": [_att_max(g)], "diff": ts["diff"], "bonus": ts["bonus"], "soglia": 1,
				"titolo": "%s tira %s, difficoltà %d. Successi del Gruppo finora: %d su %d." % [g["nome"], _att_max(g), ts["diff"], somma, servono]})
			somma += int(rt["succ"])
		nota("Successi del Gruppo: %d su %d." % [somma, servono])
		if somma < servono:
			return await _passi(ts["ko"])
	elif p.has("perdi_impresa"):
		s.get("imprese", []).erase(p["perdi_impresa"])
		nota("Impresa scartata: %s." % p["perdi_impresa"])
	elif p.has("ferita_minore"):
		var peggio: Dictionary = vivi()[0]
		for g in vivi():
			if int(g["att"][p["ferita_minore"]]) < int(peggio["att"][p["ferita_minore"]]):
				peggio = g
		await effetto(peggio, "ferita", 1)
	elif p.has("ferita_scelta"):
		await effetto(await _scegli_pg("Una Ferita", "Chi si provoca dolore per tornare in sé?", vivi()), "ferita", 1)
	elif p.has("danni_scelto"):
		var ds: Dictionary = p["danni_scelto"]
		var adatti: Array = vivi().filter(func(x): return ds["chiavi"].any(func(c): return x["chiavi"].has(c)))
		var dg: Dictionary = await _scegli_pg("La caccia", "Chi abbatte la bestia?", adatti if not adatti.is_empty() else vivi())
		var qd: int = max(0, int(ds["q"]) - int(ds["meno"].map(func(a): return int(dg["att"][a])).max()))
		dg["pf"] = max(1, dg["pf"] - qd)
		nota("%s subisce %d danni." % [dg["nome"], qd])
		aggiornato.emit()
	elif p.has("trauma_tutti"):
		for g in vivi():
			g["traumi"] += 1
			nota("%s ottiene una Condizione Trauma." % g["nome"])
		aggiornato.emit()
	elif p.has("perdi_pf_mob"):
		for g in vivi():
			var qm: int = max(0, int(p["perdi_pf_mob"]) - int(g["mob"]))
			g["pf"] = max(1, g["pf"] - qm)
			nota("%s perde %d PF." % [g["nome"], qm])
			if p.has("marciume_da") and qm >= int(p["marciume_da"]):
				if g.get("marciume", false):
					await effetto(g, "ferita", 1)
				else:
					g["marciume"] = true
					nota("%s ottiene la Condizione Marciume Fioco." % g["nome"])
		aggiornato.emit()
	elif p.has("marciume_via"):
		var tolti := 0
		while tolti < int(p["marciume_via"]):
			var malati: Array = vivi().filter(func(x): return x.get("marciume", false))
			if malati.is_empty():
				break
			var mg: Dictionary = await _scegli_pg("Marciume Fioco", "Chi scarta la Condizione?", malati)
			mg["marciume"] = false
			tolti += 1
			nota("%s scarta il Marciume Fioco." % mg["nome"])
		aggiornato.emit()
	elif p.has("fungo_sol"):
		var pf_f: int = 16 * n_pg()
		for g in vivi():
			for k in 2:
				var rf: Dictionary = await tira({"chi": g, "att": ["FOR", "AGI", "INT", "CAR"], "diff": 6, "bonus": [], "soglia": 1,
					"titolo": "%s attacca il Fungo Gigante (%d PF), attacco %d di 2: Attributo a scelta, difficoltà 6. Ogni successo infligge 2 danni." % [g["nome"], pf_f, k + 1]})
				pf_f = max(0, pf_f - 2 * int(rf["succ"]))
		nota("Al Fungo Gigante restano %d PF." % pf_f)
		return await _passi(p["fungo_sol"]["zero" if pf_f == 0 else ("poco" if pf_f <= 20 else "molto")])
	elif p.has("nebbia_sol"):
		return await _nebbia_sol()
	elif p.has("se_qui_min"):
		if s["segnalini"].count(s["gruppo"]) >= int(p["se_qui_min"]):
			return await _passi(p["passi"])
	elif p.has("se_qui_max"):
		if s["segnalini"].count(s["gruppo"]) <= int(p["se_qui_max"]):
			return await _passi(p["passi"])
	elif p.has("preparazione_sol"):
		await _preparazione_sol()
	elif p.has("setup_sol14"):
		s["scheda"] = 214
		s["gruppo"] = "Margine del Campo"
		s["pericolo"] = "Carri"
		s["segnalini"] = []
		for l in Dati.ROMBI214:
			for k in 3:
				s["segnalini"].append(l)
		s["missioni"] = ["Grande Tenda"]
		s["effetti10"] = []
		s["terrori10"] = []
		s["allarme14"] = 0
		s["passaggio14"] = false
		s["uccisi14"] = 0
		aggiornato.emit()
	elif p.has("allarme14"):
		return await _allarme14(int(p["allarme14"]))
	elif p.has("guardie14"):
		return await _guardie14()
	elif p.has("pattuglia14"):
		return await _muovi_guardie14(1, false)
	elif p.has("nascondersi14"):
		var n14: Dictionary = p["nascondersi14"]
		var piu14: int = 0
		for g in vivi():
			var dn: int = int(n14["diff"]) + _allerte14()
			var rn: Dictionary = await tira({"chi": g, "att": n14["att"], "diff": dn, "bonus": n14["bonus"], "soglia": 2, "titolo": "%s si nasconde: AGI o INT, difficoltà %d (%d Allerte). Con 2 successi non succede nulla, con 1 ottiene 2 Terrore, senza successi l'Allarme sale." % [g["nome"], dn, _allerte14()]})
			if int(rn["succ"]) == 1:
				await effetto(g, "terrore", 2)
			elif int(rn["succ"]) < 1:
				piu14 += 1
		return await _allarme14(piu14)
	elif p.has("fuga14"):
		var piu_f := 2
		for g in vivi():
			var af := _att_max(g)
			var rf14: Dictionary = await tira({"chi": g, "att": [af], "diff": 10, "bonus": [], "soglia": 5, "titolo": "%s si fa largo: %s, difficoltà 10. Con 5 successi non succede nulla, con 3 l'Allarme sale di 1, altrimenti sale e il Personaggio ottiene 1 Terrore." % [g["nome"], af]})
			if int(rf14["succ"]) < 5:
				piu_f += 1
			if int(rf14["succ"]) < 3:
				await effetto(g, "terrore", 1)
		return await _allarme14(piu_f)
	elif p.has("passaggio14"):
		s["passaggio14"] = true
		nota("Ora potete passare fra la Cucina da Campo e la Grande Tenda.")
		aggiornato.emit()
	elif p.has("via_segn14"):
		for l in p["via_segn14"][1]:
			for k in int(p["via_segn14"][0]):
				s["segnalini"].erase(_qui(l))
		nota("Alcuni cultisti si allontanano.")
		aggiornato.emit()
	elif p.has("gettoni14"):
		return await _gettoni14(p["gettoni14"])
	elif p.has("attraversa14"):
		s["gruppo"] = "Stalla" if s["gruppo"] == "Grande Tenda" else "Grande Tenda"
		nota("Il Gruppo va in: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("uccidi14"):
		if s["segnalini"].has(s["gruppo"]):
			s["segnalini"].erase(s["gruppo"])
			s["uccisi14"] = int(s["uccisi14"]) + 1
			nota("Cultisti eliminati: %d." % s["uccisi14"])
			aggiornato.emit()
	elif p.has("uccisi_s14"):
		if int(s.get("uccisi14", 0)) >= int(p["uccisi_s14"]):
			return await _passi([{"segna": "S"}])
	elif p.has("assorbi14"):
		var piu_a := 0
		for g in vivi():
			var aa := _att_max(g)
			var spa := {"chi": g, "att": [aa], "diff": 10, "bonus": [{"q": 1, "chiavi": ["Divinum"]}, {"q": -1, "per_segnalino": 1}], "extra": 2 if int(g["div"]) <= 8 else 0, "soglia": 3}
			if await chiedi({"tipo": "scelta", "titolo": g["nome"], "testo": "%s prova ad assorbire il Divinum? %s, difficoltà 10, %d dadi. Con 5 successi il dado Divinum migliora; con 3 migliora, ma ottiene un Trauma; altrimenti solo il Trauma, e l'Allarme sale." % [g["nome"], aa, maxi(1, _dadi_di(g, spa) + int(spa["extra"]))], "opzioni": [{"e": "Sì"}, {"e": "No"}]}) == 1:
				continue
			spa["titolo"] = "%s assorbe il Divinum: %s, difficoltà 10. Con 5 successi il dado migliora, con 3 migliora ma ottiene un Trauma." % [g["nome"], aa]
			var ra: Dictionary = await tira(spa)
			if int(ra["succ"]) >= 3:
				_migliora_divinum(g)
			if int(ra["succ"]) < 5:
				g["traumi"] += 1
				nota("%s ottiene una Condizione Trauma." % g["nome"])
			if int(ra["succ"]) < 3:
				piu_a += 1
		return await _allarme14(piu_a)
	elif p.has("ruba14"):
		var piu_r := 0
		for g in vivi():
			var spr := {"chi": g, "att": ["AGI"], "diff": 10, "bonus": [{"q": 2, "chiavi": ["Oscurità", "Intrattenitore", "Destrezza di Mano", "Furtività"]}, {"q": 1, "segno": "Q"}, {"q": -1, "per_segnalino": 1}], "soglia": 1}
			if await chiedi({"tipo": "scelta", "titolo": g["nome"], "testo": "%s prova a rubare dai bauli? AGI, difficoltà 10, %d dadi. Per ogni successo pesca un Oggetto Raro e ne tiene uno; con meno di 3 successi l'Allarme sale." % [g["nome"], _dadi_di(g, spr)], "opzioni": [{"e": "Sì"}, {"e": "No"}]}) == 1:
				continue
			spr["titolo"] = "%s fruga nei bauli: AGI, difficoltà 10. Pesca un Oggetto Raro per ogni successo e ne tiene uno; con meno di 3 successi l'Allarme sale." % g["nome"]
			var rr: Dictionary = await tira(spr)
			if int(rr["succ"]) < 3:
				piu_r += 1
			await _pesca_rari14(int(rr["succ"]), g)
		return await _allarme14(piu_r)
	elif p.has("pesca_rari14"):
		await _pesca_rari14(int(p["pesca_rari14"]), {})
	elif p.has("vigilia14"):
		var al14 := _allerte14()
		for g in vivi():
			var iv := await chiedi({"tipo": "scelta", "titolo": "La vigilia: %s" % g["nome"], "testo": "Che cosa fa %s prima del rituale? (Terrore %d, Fato %d)" % [g["nome"], int(g["terrore"]), int(g["fato"])], "opzioni": [
				{"e": "Parla con i sommi sacerdoti: scarta %d Terrore" % maxi(0, 4 - al14)}, {"e": "Riceve la benedizione di Makrash: %d Favori" % (1 if al14 >= 2 else 2)},
				{"e": "Visita l'armeria: pesca %d Oggetti Rari e ne tiene uno" % maxi(0, 4 - al14), "attiva": al14 < 4}, {"e": "Si allena: %d Fato" % maxi(0, 3 - al14)}]})
			match iv:
				0: await effetto(g, "scarta_terrore", maxi(0, 4 - al14))
				1: await effetto(g, "favori", 1 if al14 >= 2 else 2)
				2: await _pesca_rari14(maxi(0, 4 - al14), g)
				3: await effetto(g, "fato", maxi(0, 3 - al14))
		aggiornato.emit()
	elif p.has("via_skeev14"):
		s["carte_campo"].erase("SoL C01")
	elif p.has("fine_campagna14"):
		for g in vivi():
			await effetto(g, "esp", 4)
			for k in ["terrore", "favori", "ferite", "traumi"]:
				g[k] = 0
			g["marciume"] = false
			g["sunbleached"] = false
			g["pf"] = g["pfmax"]
			while int(g.get("avanz", 0)) > 0:
				g["avanz"] -= 1
				await _avanza(g)
			g["pf"] = g["pfmax"]
		s["segni"] = []
		aggiornato.emit()
	elif p.has("setup_sol13"):
		s["scheda"] = 213
		s["gruppo"] = "527"
		s["pericolo"] = ""
		s["segnalini"] = []
		s["missioni"] = ["563"]
		s["effetti10"] = []
		s["terrori10"] = []
		for k in range(1, 10):
			s["segni"].erase(str(k))
		s["settimana"] = int(p["setup_sol13"])
		s["canto_sol"] = false
		s["riposo_sol"] = false
		_terreni_bonus_sol({"piane": ["Addestrare Animali", "Comando", "Terre di Confine", "Rurale", "Vigilanza"], "acque": ["Arte", "Fascino", "Diplomazia", "Mercante", "Terre di Mezzo"], "boschi": ["Cuore", "Luce", "Orientamento", "Sopravvivenza", "Furtività", "Selvaggio"], "monti": ["Atletica", "Portata", "Tempra", "Sotterraneo", "Selvaggio"]})
		aggiornato.emit()
	elif p.has("svuota13"):
		while s["segnalini"].has(s["gruppo"]):
			s["segnalini"].erase(s["gruppo"])
		aggiornato.emit()
	elif p.has("oggetto13"):
		var sacco13 := []
		for tp13 in p["oggetto13"][1]:
			sacco13.append_array(Dati.pool(p["oggetto13"][0], tp13).filter(func(n): return not _possiede(n)))
		if sacco13.is_empty():
			nota("Non ci sono più Oggetti di quel tipo.")
		else:
			await _dai_oggetto(sacco13[rng.randi() % sacco13.size()])
	elif p.has("favori_uno13"):
		await effetto(await _scegli_pg("Un dono", "Chi ottiene %d %s?" % [int(p["favori_uno13"]), "Favore" if int(p["favori_uno13"]) == 1 else "Favori"], vivi()), "favori", int(p["favori_uno13"]))
	elif p.has("terrore_uno13"):
		await effetto(await _scegli_pg("Un brivido", "Chi ottiene 1 Terrore?", vivi()), "terrore", 1)
	elif p.has("ferite13"):
		var restano: Array = vivi()
		for k in (int(ceil(n_pg() / 2.0)) if p["ferite13"] == "meta" else 1):
			var fg13: Dictionary = await _scegli_pg("Una Ferita", "Chi ottiene una Condizione Ferita?", restano)
			await effetto(fg13, "ferita", 1)
			restano.erase(fg13)
		if p["ferite13"] == "uno_altri2":
			for g in restano:
				g["pf"] = max(1, g["pf"] - 2)
				nota("%s perde 2 PF." % g["nome"])
		aggiornato.emit()
	elif p.has("somma13"):
		return await _somma13(p["somma13"])
	elif p.has("ognuno13"):
		var o13: Dictionary = p["ognuno13"]
		var piu13: int = s["segnalini"].count(s["gruppo"]) if o13.has("piu_segnalini") else 0
		var nomi13 := {"ferita": "una Ferita", "terrore": "Terrore", "pf": "PF persi"}
		var des13: Array = o13["esiti"].map(func(e): return "%s: %s" % ["%d successi" % int(e[0]) if int(e[0]) > 1 else ("1 successo" if int(e[0]) == 1 else "nessuno"), ", ".join(e.slice(1).map(func(x): return nomi13[x[0]] if x[0] == "ferita" else "%d %s" % [int(x[1]), nomi13[x[0]]])) if e.size() > 1 else "nessun danno"])
		for g in vivi():
			var at13: Array = [_att_max(g)] if o13["att"] is String else o13["att"]
			var r13: Dictionary = await tira({"chi": g, "att": at13, "diff": o13["diff"], "bonus": o13["bonus"], "soglia": max(1, int(o13["esiti"][0][0]) - piu13),
				"titolo": "%s tira %s, difficoltà %d.%s %s." % [g["nome"], " o ".join(at13), int(o13["diff"]), " %d successi in più per i segnalini nello spazio." % piu13 if piu13 > 0 else "", "; ".join(des13)]})
			for e in o13["esiti"]:
				if int(r13["succ"]) + piu13 >= int(e[0]):
					for x in e.slice(1):
						if x[0] == "pf":
							g["pf"] = max(1, g["pf"] - int(x[1]))
							nota("%s perde %d PF." % [g["nome"], int(x[1])])
						else:
							await effetto(g, x[0], int(x[1]))
					break
		aggiornato.emit()
	elif p.has("mare13"):
		var dm13: int = rng.randi_range(1, 6)
		var tm13: int = dm13 + _segnalini_mare()
		nota("La Baia del Corno: D6 %d più %d segnalini = %d." % [dm13, tm13 - dm13, tm13])
		return await _passi(p["mare13"]["pirati" if tm13 <= 3 else ("calma" if tm13 <= 5 else ("bottino" if tm13 == 6 else "nebbia"))])
	elif p.has("perdi_dado13"):
		var q13: int = rng.randi_range(1, int(p["perdi_dado13"])) + 1
		return await _passi([{"perdi_pf": q13}])
	elif p.has("fato_oggetto13"):
		var con13: Array = vivi().filter(func(g): return int(g["fato"]) > 0)
		if not con13.is_empty():
			var op13: Array = con13.map(func(g): return {"e": "%s spende 1 Fato (ne ha %d)" % [g["nome"], int(g["fato"])]})
			op13.append({"e": "No, andate avanti"})
			var i13 := await chiedi({"tipo": "scelta", "titolo": "Fra le capanne", "testo": "Potete spendere 1 Fato per trovare un piccolo Oggetto Comune a caso.", "opzioni": op13})
			if i13 < con13.size():
				con13[i13]["fato"] -= 1
				return await _passi([{"oggetto13": [p["fato_oggetto13"][0], [p["fato_oggetto13"][1]]]}])
	elif p.has("cura_meta13"):
		return await _passi([{"effetto": "cura", "q": int(ceil(n_pg() / 2.0))}])
	elif p.has("barca13"):
		var costo13: int = maxi(0, int(p["barca13"]) - int(s["succ"]))
		if await chiedi({"tipo": "scelta", "titolo": "Il prezzo della barca", "testo": "Il mercante scende a %d brill. Ne avete %d." % [costo13, brill_totali()], "opzioni": [{"e": "Comprate la barca", "attiva": brill_totali() >= costo13}, {"e": "Rinunciate"}]}) == 0:
			_paga(costo13)
			return await _passi([{"marca_sol": "7"}])
	elif p.has("pf_marciume13"):
		for g in vivi():
			if g.get("marciume", false):
				g["pf"] = max(1, g["pf"] - int(p["pf_marciume13"]))
				nota("%s, con il Marciume Fioco, perde %d PF." % [g["nome"], int(p["pf_marciume13"])])
		aggiornato.emit()
	elif p.has("terrore_marciume13"):
		for g in vivi():
			if g.get("marciume", false):
				g["terrore"] = maxi(0, int(g["terrore"]) - 1)
		aggiornato.emit()
	elif p.has("aiuto13"):
		for g in vivi():
			if g["pf"] > 3 and await chiedi({"tipo": "scelta", "titolo": g["nome"], "testo": "%s ottiene 1 Favore. Oppure può perdere 3 PF (ne ha %d) e ottenerne 2." % [g["nome"], int(g["pf"])], "opzioni": [{"e": "1 Favore"}, {"e": "Perde 3 PF: 2 Favori"}]}) == 1:
				g["pf"] -= 3
				await effetto(g, "favori", 2)
			else:
				await effetto(g, "favori", 1)
		aggiornato.emit()
	elif p.has("settimana_indietro13"):
		s["settimana"] = maxi(1, int(s["settimana"]) - 1)
		nota("Il Tempo torna indietro: settimana %d." % s["settimana"])
		aggiornato.emit()
	elif p.has("duello13"):
		var dg13: Dictionary = await _scegli_pg("Il seguace di Makrash", "Chi lo affronta?", vivi())
		var dq13: int = maxi(0, int(ceil(n_pg() / 2.0)) + 5 - int(dg13["att"]["FOR"]))
		dg13["pf"] = maxi(1, int(dg13["pf"]) - dq13)
		nota("%s subisce %d danni (%d PF)." % [dg13["nome"], dq13, dg13["pf"]])
		aggiornato.emit()
		if int(dg13["pf"]) <= 1:
			await _leggi(["%s crolla, e il seguace di Makrash fugge nella notte." % dg13["nome"]])
			return await _passi(p["perso"])
	elif p.has("neve13"):
		for g in vivi():
			if int(g["pf"]) <= 6:
				await effetto(g, "ferita", 1)
			else:
				g["pf"] -= 2
				nota("%s perde 2 PF." % g["nome"])
		aggiornato.emit()
	elif p.has("reliquia13"):
		var rel13: Array = p["reliquia13"].filter(func(n): return not _possiede(n))
		if rel13.is_empty():
			return await _passi([{"oggetto13": ["R", ["Mano"]]}])
		var ir13 := 0
		if rel13.size() > 1:
			ir13 = await chiedi({"tipo": "scelta", "titolo": "Il dono del villaggio", "testo": "Quale Oggetto accettate?", "opzioni": rel13.map(func(n): return {"e": n})})
		await _dai_oggetto(rel13[ir13])
	elif p.has("effetto_ultimo13"):
		for g in vivi():
			if g["nome"] == str(s.get("ultimo_tiratore", "")):
				await effetto(g, p["effetto_ultimo13"], 1)
	elif p.has("setup_sol10"):
		s["scheda"] = 210
		s["gruppo"] = "Mastio"
		s["segnalini"] = []
		s["missioni"] = []
		s["effetti10"] = []
		s["terrori10"] = []
		s["fiducia"] = {"mezzo": 1, "confine": 1, "scudi": 1, "mente": 1}
		s["tensione"] = 0
		s["ev10"] = 0
		s["ev10_ora"] = false
		s["riposo_sol"] = false
		s["ninnolo10"] = ""
		s["carte_campo"].erase("SoL C01")
		aggiornato.emit()
	elif p.has("fiducia10"):
		_fiducia(p["fiducia10"], int(p["n"]))
	elif p.has("fiducia_scelta10"):
		var fz: Array = Dati.FAZIONI210.keys().filter(func(x): return not p["fiducia_scelta10"].has(x))
		var fi := await chiedi({"tipo": "scelta", "titolo": "Fiducia", "testo": "Di quale fazione guadagnate 1 Fiducia?", "opzioni": fz.map(func(x): return {"e": "%s (ora %d su 4)" % [Dati.FAZIONI210[x], int(s["fiducia"][x])]})})
		_fiducia(fz[fi], 1)
	elif p.has("tensione10"):
		s["tensione"] = int(s["tensione"]) + 1
		nota("La Tensione sale a %d." % s["tensione"])
		aggiornato.emit()
	elif p.has("eventi10"):
		s["ev10"] = (int(s["ev10"]) + 1) % EVENTI10.size()
		if EVENTI10[s["ev10"]]:
			s["ev10_ora"] = true
			nota("Il segnalino Tempo raggiunge un Evento.")
		aggiornato.emit()
	elif p.has("a_evento10"):
		s["ev10"] = (int(s["ev10"]) + 1) % EVENTI10.size()
		while not EVENTI10[s["ev10"]]:
			s["ev10"] = (int(s["ev10"]) + 1) % EVENTI10.size()
		s["ev10_ora"] = false
		nota("Il segnalino Tempo avanza fino all'Evento.")
		aggiornato.emit()
		return {"vai": 690}
	elif p.has("evento690"):
		return await _evento690()
	elif p.has("se_non_evento10"):
		if not EVENTI10[int(s["ev10"])]:
			return await _passi(p["passi"])
	elif p.has("se_fid_max10"):
		if s["fiducia"].values().any(func(v): return int(v) >= 4):
			return await _passi(p["passi"])
	elif p.has("climax10"):
		for giro in 2:
			var vals: Array = s["fiducia"].values().map(func(v): return int(v))
			var limite: int = vals.max() if giro == 0 else vals.min()
			var pari: Array = s["fiducia"].keys().filter(func(x): return int(s["fiducia"][x]) == limite)
			var cl := 0
			if pari.size() > 1:
				cl = await chiedi({"tipo": "scelta", "titolo": "Il culmine", "testo": "Più fazioni sono alla pari. Quale guadagna 2 Fiducia?" if giro == 0 else "Più fazioni sono alla pari. Quale perde 1 Fiducia?", "opzioni": pari.map(func(x): return {"e": Dati.FAZIONI210[x]})})
			_fiducia(pari[cl], 2 if giro == 0 else -1)
	elif p.has("metti10") or p.has("togli10"):
		var mt10: Array = p["metti10"] if p.has("metti10") else p["togli10"]
		var dove10: Array = _pila10(mt10[0])
		if p.has("togli10"):
			dove10.erase(_qui(mt10[1]))
		elif not dove10.has(_qui(mt10[1])):
			dove10.append(_qui(mt10[1]))
			nota("%s: %s." % [{"effetto": "Segnalino Effetto", "missione": "Modello Missione", "segnalino": "Segnalino", "terrore": "Segnalino Terrore"}[mt10[0]], _qui(mt10[1])])
		aggiornato.emit()
	elif p.has("se_c10"):
		if p["se_c10"].all(_c10):
			return await _passi(p["passi"])
	elif p.has("primo10"):
		if not s["segnalini"].has(s["gruppo"]):
			s["segnalini"].append(s["gruppo"])
			aggiornato.emit()
			return {"vai": p["primo10"]}
	elif p.has("infetta10"):
		for k in (1 if p.has("uno") else int(ceil(n_pg() / 2.0))):
			var sani: Array = vivi().filter(func(x): return not x.get("marciume", false))
			if sani.is_empty():
				break
			var ig: Dictionary = await _scegli_pg("Marciume Fioco", "Chi viene contagiato?", sani)
			ig["marciume"] = true
			nota("%s ottiene la Condizione Marciume Fioco." % ig["nome"])
		aggiornato.emit()
	elif p.has("se_infetti10"):
		if vivi().filter(func(x): return x.get("marciume", false)).size() * 2 >= n_pg():
			return await _passi(p["passi"])
	elif p.has("se_marciume10"):
		if vivi().any(func(x): return x.get("marciume", false)) != p.has("non"):
			return await _passi(p["passi"])
	elif p.has("brill_meta10"):
		return await _passi([{"brill": int(p["brill_meta10"]) + int(ceil(n_pg() / 2.0))}])
	elif p.has("dono10"):
		var doni := []
		for g in vivi():
			for o in g["zaino"]:
				doni.append([g, o])
		if not doni.is_empty():
			var di := await _scelta_pagine("Un dono per il generale", "Quale Oggetto regalate?", doni.map(func(x): return "%s (%s)" % [x[1], x[0]["nome"]]))
			doni[di][0]["zaino"].erase(doni[di][1])
			nota("Regalate: %s." % doni[di][1])
			aggiornato.emit()
	elif p.has("cura_cond10"):
		var mali := []
		for g in vivi():
			for k in [["ferite", "una Ferita"], ["traumi", "un Trauma"], ["marciume", "il Marciume Fioco"], ["sunbleached", "Sbiancato dal Sole"]]:
				if (g.get(k[0], false) if k[0] in ["marciume", "sunbleached"] else int(g[k[0]]) > 0):
					mali.append([g, k])
		if mali.is_empty():
			nota("Nessuno ha Condizioni da scartare.")
		else:
			var mi := await chiedi({"tipo": "scelta", "titolo": "Le cure dell'Ordine", "testo": "Quale Condizione viene scartata?", "opzioni": mali.map(func(x): return {"e": "%s: %s" % [x[0]["nome"], x[1][1]]})})
			var mk: String = mali[mi][1][0]
			if mk in ["marciume", "sunbleached"]:
				mali[mi][0][mk] = false
			else:
				mali[mi][0][mk] = int(mali[mi][0][mk]) - 1
			nota("%s guarisce." % mali[mi][0]["nome"])
			aggiornato.emit()
	elif p.has("prova_luce10"):
		var pl10: Dictionary = await _scegli_pg("La prova della luce", "Chi infila la mano nella Scatola di Luce?", vivi())
		pl10["pf"] = max(1, pl10["pf"] - 1)
		nota("%s perde 1 PF." % pl10["nome"])
		await effetto(pl10, "terrore", 1)
	elif p.has("ritmo10"):
		for g in vivi():
			if g.get("marciume", false):
				g["terrore"] = 0
				g["traumi"] = 0
			else:
				g["terrore"] = maxi(0, int(g["terrore"]) - 1)
		nota("Il ritmo della Mente Sovrana calma il Gruppo.")
		aggiornato.emit()
	elif p.has("fid_terrori10"):
		_fiducia("mente", s["terrori10"].size())
	elif p.has("perde_ninnolo10"):
		var chi_n: Array = vivi().filter(func(x): return x["nome"] == str(s.get("ultimo_tiratore", "")) if p["perde_ninnolo10"] == "tiratore" else x["chiavi"].has("Fayling"))
		for g in chi_n.slice(0, 1):
			var pic: Array = g["zaino"].filter(func(o): return Dati.OGGETTI.any(func(x): return x["nome"] == o and x["tipo"] == "Piccolo"))
			if not pic.is_empty():
				s["ninnolo10"] = pic[rng.randi() % pic.size()]
				g["zaino"].erase(s["ninnolo10"])
				nota("%s perde: %s. È caduto nella Cripta." % [g["nome"], s["ninnolo10"]])
		aggiornato.emit()
	elif p.has("ritrova10"):
		if str(s.get("ninnolo10", "")) != "":
			await _leggi(["Che fortuna! L’oggetto che avevate perso è qui."])
			var nin: String = s["ninnolo10"]
			s["ninnolo10"] = ""
			await _dai_oggetto(nin)
	elif p.has("preparativi10"):
		var te: int = int(s["tensione"])
		s["pronti"] = (3 if te <= 5 else (2 if te <= 7 else 1)) + (1 if s["terrori10"].has("Cripta") else 0)
		s["noto2"] = s["segni"].has("2")
		for k in range(1, 10):
			s["segni"].erase(str(k))
		s["sacca6"] = []
		nota("Tensione %d: avete %d segnalini Attivazione per i preparativi." % [te, s["pronti"]])
		aggiornato.emit()
	elif p.has("pronti10"):
		if int(p["pronti10"]) != 0:
			s["pronti"] = maxi(0, int(s["pronti"]) + int(p["pronti10"]))
		nota("Segnalini Attivazione rimasti: %d." % int(s["pronti"]))
		aggiornato.emit()
	elif p.has("se_pronti_zero10"):
		if int(s["pronti"]) <= 0:
			return await _passi(p["passi"])
	elif p.has("sacca10"):
		if not s["sacca6"].has(p["sacca10"]):
			s["sacca6"].append(p["sacca10"])
		nota("Preparativo riuscito: %s." % p["sacca10"])
	elif p.has("equip10"):
		var tipi := ["Mano", "Testa", "Piccolo"]
		var ti := await chiedi({"tipo": "scelta", "titolo": "La cripta", "testo": "Che cosa cercate?", "opzioni": [{"e": "Un Oggetto da mano"}, {"e": "Un Oggetto per la testa"}, {"e": "Un Oggetto piccolo"}]})
		return await _passi([{"oggetto_da": ["U", tipi[ti]]}])
	elif p.has("fine_prep10"):
		for g in vivi():
			for k in int(s["pronti"]):
				await effetto(g, "favori", 1)
		s["pronti"] = 0
	elif p.has("fato_zero2"):
		for g in vivi():
			if int(g["fato"]) == 0:
				await effetto(g, "fato", 2)
				nota("%s ottiene 2 Fato." % g["nome"])
		aggiornato.emit()
	elif p.has("foglio_sol"):
		return {"foglio": int(s["scheda"])}
	elif p.has("imprese_piu"):
		var nuove: Array = p["imprese_piu"]
		if not s.has("imprese"):
			s["imprese"] = []
		while true:
			var opi: Array = nuove.map(func(x): return {"e": "%s%s" % [x, " (sì)" if s["imprese"].has(x) else ""]})
			opi.append({"e": "Fatto: queste sono tutte quelle che avete"})
			var ii := await chiedi({"tipo": "scelta", "titolo": "Altre Imprese", "testo": "In questo Atto contano altre Imprese delle avventure precedenti. Toccate quelle che avete ottenuto (toccatele di nuovo per toglierle), poi confermate.", "opzioni": opi})
			if ii >= nuove.size():
				break
			if s["imprese"].has(nuove[ii]):
				s["imprese"].erase(nuove[ii])
			else:
				s["imprese"].append(nuove[ii])
	elif p.has("carta_campo_sol"):
		if not s["carte_campo"].has(p["carta_campo_sol"]):
			s["carte_campo"].append(p["carta_campo_sol"])
			nota("Ottenete la carta Accampamento: %s." % Dati.CAMPO[p["carta_campo_sol"]]["nome"])
	elif p.has("setup_sol8"):
		s["scheda"] = 208
		s["gruppo"] = "861"
		s["segnalini"] = []
		s["pericolo"] = ""
		s["settimana"] = 1
		s["canto_sol"] = false
		s["riposi_sol8"] = 0
		s["caccia"] = 2
		s["ignoto"] = 0
		s["scavato_sol"] = false
		_terreni_bonus_sol({"piane": ["Addestrare Animali", "Comando", "Terre di Confine", "Rurale", "Vigilanza"], "acque": ["Arte", "Fascino", "Diplomazia", "Mercante", "Terre di Mezzo"], "boschi": ["Luce", "Orientamento", "Sopravvivenza", "Furtività", "Selvaggio"], "monti": ["Atletica", "Portata", "Tempra", "Sotterraneo", "Selvaggio"]})
		aggiornato.emit()
	elif p.has("caccia_sol"):
		s["caccia"] = maxi(0, int(s.get("caccia", 0)) + int(p["caccia_sol"]))
		nota("Caccia all'Uomo: %d segnalini." % s["caccia"])
		aggiornato.emit()
	elif p.has("mese_caccia"):
		s["caccia"] = int(s.get("caccia", 0)) + 1
		var dm := rng.randi_range(1, 6)
		var tm8: int = dm + int(s["caccia"])
		nota("Caccia all'Uomo: D6 %d più %d segnalini = %d." % [dm, s["caccia"], tm8])
		aggiornato.emit()
		if tm8 <= 5:
			await _leggi(["Per ora nessuno vi ha trovati."])
		else:
			return await _passi(p["mese_caccia"]["uno" if tm8 <= 7 else ("due" if tm8 <= 9 else "tre")])
	elif p.has("danni_c_sol"):
		var qc: int = int(p["danni_c_sol"]) + (n_pg() if p["per"] == "C" else int(ceil(n_pg() / 2.0)))
		return await _passi([{"perdi_pf_att": qc, "meno": p["meno"]}])
	elif p.has("gruppo_spazio8"):
		s["gruppo"] = p["gruppo_spazio8"]
		aggiornato.emit()
	elif p.has("pf_pieni_sol"):
		for g in vivi():
			g["pf"] = g["pfmax"]
		nota("Ogni Personaggio recupera tutti i PF.")
		aggiornato.emit()
	elif p.has("terrore_meno_sol"):
		for g in vivi():
			g["terrore"] = maxi(0, int(g["terrore"]) - int(p["terrore_meno_sol"]))
		aggiornato.emit()
	elif p.has("scava_brill"):
		var tot := 0
		for g in vivi():
			var rb: Dictionary = await tira({"chi": g, "att": ["AGI", "INT"], "diff": 10, "bonus": [], "soglia": 1, "titolo": "%s fruga il sotterraneo: AGI o INT, difficoltà 10. Successi finora: %d; il Gruppo ottiene brill pari alla metà." % [g["nome"], tot]})
			tot += int(rb["succ"])
		s["scavato_sol"] = true
		nota("Successi: %d." % tot)
		if tot >= 2:
			return await _passi([{"brill": tot / 2}])
	elif p.has("cura_scelta_sol"):
		var mal: Array = vivi().filter(func(x): return x["ferite"] > 0 or x["traumi"] > 0)
		if mal.is_empty():
			nota("Nessuno ha Ferite o Traumi da curare.")
		else:
			var cg: Dictionary = await _scegli_pg("La guaritrice", "Chi viene curato?", mal)
			var che := 0 if cg["ferite"] > 0 else 1
			if cg["ferite"] > 0 and cg["traumi"] > 0:
				che = await chiedi({"tipo": "scelta", "titolo": "La guaritrice", "testo": "Che cosa cura a %s?" % cg["nome"], "opzioni": [{"e": "Una Ferita"}, {"e": "Un Trauma"}]})
			cg["ferite" if che == 0 else "traumi"] -= 1
			nota("%s scarta %s." % [cg["nome"], "una Ferita" if che == 0 else "un Trauma"])
			aggiornato.emit()
	elif p.has("marciume_tiro"):
		var mt: Dictionary = p["marciume_tiro"]
		var soglia_m: int = _soglia(mt["min"])
		for g in vivi():
			var rm8: Dictionary = await tira({"chi": g, "att": mt["att"], "diff": mt["diff"], "bonus": mt["bonus"], "soglia": soglia_m, "titolo": "%s evita il contagio: INT, difficoltà %d. Servono %d successi, altrimenti prende il Marciume Fioco (o una Ferita, se lo ha già)." % [g["nome"], int(mt["diff"]), soglia_m]})
			if int(rm8["succ"]) < soglia_m:
				if g.get("marciume", false):
					await effetto(g, "ferita", 1)
				else:
					g["marciume"] = true
					nota("%s ottiene la Condizione Marciume Fioco." % g["nome"])
		aggiornato.emit()
	elif p.has("pesca_compra"):
		var sacco8 := []
		for ra in ["C", "U", "R"]:
			sacco8.append_array(Dati.pool(ra, p["pesca_compra"]).filter(func(n): return not _possiede(n)))
		var pescati := []
		for k in 4:
			if not sacco8.is_empty():
				pescati.append(sacco8.pop_at(rng.randi() % sacco8.size()))
		var op8: Array = pescati.map(func(n): return {"e": "Comprate: %s (3 brill)" % n, "attiva": brill_totali() >= 3})
		op8.append({"e": "Non comprate nulla"})
		var i8 := await chiedi({"tipo": "scelta", "titolo": "Merce del villaggio", "testo": "Potete comprarne uno solo. Avete %d brill." % brill_totali(), "opzioni": op8})
		if i8 < pescati.size():
			_paga(3)
			await _dai_oggetto(pescati[i8])
	elif p.has("tiro_maggioranza"):
		var tg: Dictionary = p["tiro_maggioranza"]
		var soglia_g: int = _soglia(tg["min"])
		var si := 0
		for g in vivi():
			var rg: Dictionary = await tira({"chi": g, "att": tg["att"], "diff": tg["diff"], "bonus": tg["bonus"], "soglia": soglia_g, "titolo": "%s tira %s, difficoltà %d: servono %d successi. Deve riuscirci più di metà del Gruppo (finora %d su %d)." % [g["nome"], tg["att"][0], int(tg["diff"]), soglia_g, si, n_pg()]})
			if int(rg["succ"]) >= soglia_g:
				si += 1
			if si * 2 > n_pg():
				return {"vai": p["si"]}
		return {"vai": p["no"]}
	elif p.has("perdi_impresa_se"):
		if s.get("imprese", []).has(p["perdi_impresa_se"]):
			s["imprese"].erase(p["perdi_impresa_se"])
			nota("Impresa scartata: %s." % p["perdi_impresa_se"])
	elif p.has("pg_campo"):
		for g in vivi():
			if g["nome"] == str(s.get("campo_pg", "")):
				if p["pg_campo"] == "focaccina":
					g["terrore"] = maxi(0, int(g["terrore"]) - 1)
				elif not g["chiavi"].has("Shrewick") and not g["chiavi"].has("Forestiero"):
					await effetto(g, "terrore", 1)
				await effetto(g, "favori", 1)
		aggiornato.emit()
	elif p.has("setup_sol4"):
		s["scheda"] = 205
		s["gruppo"] = "200"
		s["segnalini"] = []
		s["pericolo"] = ""
		s["varchi"] = []
		s["candele_sol"] = 0
		s["mente_sol"] = 0
		s["fase_seme"] = false
		for k in ["Leva 2", "Leva 3", "Leva 4"]:
			if not s["segni"].has(k):
				s["segni"].append(k)
		aggiornato.emit()
	elif p.has("marca_sol"):
		if not s["segni"].has(p["marca_sol"]):
			s["segni"].append(p["marca_sol"])
			nota(("%s: segnata sul Foglio 4." if str(p["marca_sol"]).begins_with("Leva") else "Segnate %s sul Foglio 5.") % p["marca_sol"])
			aggiornato.emit()
	elif p.has("smarca_sol"):
		if s["segni"].has(p["smarca_sol"]):
			s["segni"].erase(p["smarca_sol"])
			nota("%s: il segno viene tolto." % p["smarca_sol"])
			aggiornato.emit()
	elif p.has("varco_sol"):
		if not _varco(p["varco_sol"][0], p["varco_sol"][1]):
			s["varchi"].append(p["varco_sol"])
			nota("Passaggio aperto fra %s e %s." % p["varco_sol"])
			aggiornato.emit()
	elif p.has("se_varco"):
		if _varco(p["se_varco"][0], p["se_varco"][1]) != p.has("non"):
			return await _passi(p["passi"])
	elif p.has("candele_metti"):
		s["candele_sol"] = int(p["candele_metti"])
		nota("Il segnalino Tempo mostra %d Candele." % s["candele_sol"])
		aggiornato.emit()
	elif p.has("candele_avanza"):
		await _candele_sol()
	elif p.has("tiro_pg"):
		var tp: Dictionary = p["tiro_pg"]
		for g in vivi():
			var parti := []
			for e in tp["esiti"]:
				parti.append("%s %s" % ["con %d successi" % int(e[0]) if int(e[0]) > 1 else ("con 1 successo" if int(e[0]) == 1 else "senza successi"), "nessun danno" if int(e[1]) == 0 else "perde %d PF e ottiene %d Terrore" % [int(e[1]), int(e[2])]])
			var rp: Dictionary = await tira({"chi": g, "att": tp["att"], "diff": tp["diff"], "bonus": tp["bonus"], "soglia": 1, "titolo": "%s tira %s, difficoltà %d: %s." % [g["nome"], " o ".join(tp["att"]), int(tp["diff"]), ", ".join(parti)]})
			for e in tp["esiti"]:
				if int(rp["succ"]) >= int(e[0]):
					if int(e[1]) > 0:
						g["pf"] = max(1, g["pf"] - int(e[1]))
						nota("%s perde %d PF." % [g["nome"], int(e[1])])
						await effetto(g, "terrore", int(e[2]))
					break
		aggiornato.emit()
	elif p.has("tiro_minimo"):
		var tm: Dictionary = p["tiro_minimo"]
		var gm: Dictionary = vivi()[0]
		for g in vivi():
			if int(g["att"][tm["att"][0]]) < int(gm["att"][tm["att"][0]]):
				gm = g
		var rm: Dictionary = await tira({"chi": gm, "att": tm["att"], "diff": tm["diff"], "bonus": tm["bonus"], "aiuti": true, "soglia": int(tm["min"]), "titolo": "Tira chi ha meno %s, cioè %s: difficoltà %d, servono %d successi." % [tm["att"][0], gm["nome"], int(tm["diff"]), int(tm["min"])]})
		if int(rm["succ"]) < int(tm["min"]):
			return {"vai": tm["ko"]}
	elif p.has("se_statue_bloccate"):
		if s["segni"].has("2") or not s["segni"].has("Leva 3"):
			return await _passi(p["passi"])
	elif p.has("tavola_dei"):
		return {"vai": p["giusto"] if await _tavola_dei() else p["sbagliato"]}
	elif p.has("oggetto_o"):
		var oo: Array = p["oggetto_o"]
		if not _possiede(oo[0]):
			await _dai_oggetto(oo[0])
		else:
			return await _passi([{"oggetto_da": [oo[1], oo[2]]}])
	elif p.has("gruppo_spazio"):
		s["gruppo"] = p["gruppo_spazio"]
		nota("Il Gruppo è nello spazio %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("pericolo_spazio"):
		var ps: String = p["pericolo_spazio"]
		if ps == "210_230":
			ps = "230" if s["gruppo"] == "210" else ("210" if s["gruppo"] == "230" else ["210", "230"][rng.randi() % 2])
		s["pericolo"] = ps
		nota("I servitori lasciano il Foglio." if ps == "" else "I servitori sono nello spazio %s." % ps)
		aggiornato.emit()
	elif p.has("se_pericolo_in_gioco"):
		if str(s["pericolo"]) != "":
			return await _passi(p["passi"])
	elif p.has("se_senza_segnalino_qui"):
		if not s["segnalini"].has(s["gruppo"]):
			return {"vai": p["vai"]}
	elif p.has("se_U_senza_segnalino"):
		if s["segni"].has("U") and not s["segnalini"].has(s["gruppo"]):
			return {"vai": p["vai"]}
	elif p.has("leve_sol"):
		var segnate: Array = range(1, 6).filter(func(k): return s["segni"].has("Leva %d" % k))
		nota("Leve segnate: %s." % (", ".join(segnate.map(func(k): return str(k))) if not segnate.is_empty() else "nessuna"))
	elif p.has("pf_tiratore"):
		for g in vivi():
			if g["nome"] == str(s.get("ultimo_tiratore", "")):
				g["pf"] = max(1, g["pf"] - int(p["pf_tiratore"]))
				nota("%s perde %d PF." % [g["nome"], int(p["pf_tiratore"])])
		aggiornato.emit()
	elif p.has("pace_sol"):
		for g in vivi():
			g["terrore"] = 0
			if g["traumi"] > 0:
				g["traumi"] -= 1
				nota("%s scarta una Condizione Trauma." % g["nome"])
		nota("Ogni Personaggio scarta tutto il Terrore.")
		aggiornato.emit()
	elif p.has("se_statica_max"):
		if int(s.get("statica_sol", 0)) <= int(p["se_statica_max"]):
			return await _passi(p["passi"])
	elif p.has("se_statica_min"):
		if int(s.get("statica_sol", 0)) >= int(p["se_statica_min"]):
			return await _passi(p["passi"])
	elif p.has("se_seme"):
		if bool(s.get("fase_seme", false)) != p.has("non"):
			return await _passi(p["passi"])
	elif p.has("via_da_sol4"):
		s["pericolo"] = ""
		s["candele_sol"] = 0
		aggiornato.emit()
	elif p.has("gruppo_scelta_sol"):
		var dove: Array = p["gruppo_scelta_sol"]
		var gi := await chiedi({"tipo": "casella", "titolo": "Dove arrivate?", "testo": "Toccate lo spazio dove mettere il Gruppo: %s o %s." % dove, "opzioni": dove.map(func(v): return {"e": v, "luogo": v})})
		s["gruppo"] = dove[gi]
		nota("Il Gruppo è in: %s." % dove[gi])
		aggiornato.emit()
	elif p.has("aquilone_verso"):
		s["segnalini"].erase(s["gruppo"])
		s["segnalini"].append(p["aquilone_verso"])
		s["gruppo"] = p["aquilone_verso"]
		nota("Planate con l'aquilone fino a: %s." % s["gruppo"])
		if meteo() != 0:
			for g in vivi():
				if ["Grande", "Cittadino", "Sotterraneo"].any(func(c): return g["chiavi"].has(c)):
					await effetto(g, "terrore", 1)
		aggiornato.emit()
	elif p.has("caduta_sol"):
		if s["gruppo"] == "Ossario sulla Scogliera":
			s["gruppo"] = "Bosco Umido"
		elif s["gruppo"] == "Acque Stagnanti di Moonveil":
			s["gruppo"] = "Campi a Terrazze"
		nota("Il Gruppo è in: %s." % s["gruppo"])
		aggiornato.emit()
	elif p.has("ponte_sol"):
		var t: Dictionary = p["ponte_sol"]
		var bianchi := 0
		var altri_p := 0
		var esiti := []
		for g in vivi():
			var rp: Dictionary = await tira({"chi": g, "att": t["att"], "diff": t["diff"], "bonus": t["bonus"], "soglia": 1,
				"titolo": "%s attraversa il ponte: %s, difficoltà %d. Con 3 successi passa senza danni, con 1 otterrà 1 Terrore, altrimenti una Ferita." % [g["nome"], t["att"][0], t["diff"]]})
			esiti.append(2 if rp["succ"] >= 3 else (1 if rp["succ"] >= 1 else 0))
		var chi: Array = vivi()
		for k in chi.size():
			if esiti[k] == 2:
				bianchi += 1
			else:
				altri_p += 1
				await effetto(chi[k], "terrore" if esiti[k] == 1 else "ferita", 1)
		return {"vai": 55 if bianchi >= altri_p else 51}
	elif p.has("spore_sol"):
		var t: Dictionary = p["spore_sol"]
		for g in vivi():
			var rs: Dictionary = await tira({"chi": g, "att": t["att"], "diff": t["diff"], "bonus": t["bonus"], "soglia": 1,
				"titolo": "%s resiste alle spore: FOR, difficoltà %d. Con 2 successi nessun effetto, con 1 perde 2 PF e ottiene 1 Terrore, altrimenti prende il Marciume Fioco." % [g["nome"], t["diff"]]})
			if rs["succ"] >= 2:
				nota("Le spore non fanno nulla a %s." % g["nome"])
			elif rs["succ"] == 1:
				g["pf"] = max(1, g["pf"] - 2)
				nota("%s tossisce a lungo e perde 2 PF." % g["nome"])
				await effetto(g, "terrore", 1)
			elif g.get("marciume", false):
				await effetto(g, "ferita", 1)
			else:
				g["marciume"] = true
				nota("%s ottiene la Condizione Marciume Fioco." % g["nome"])
		aggiornato.emit()
	elif p.has("cura_marciume"):
		var costo: int = int(p["cura_marciume"])
		for g in vivi():
			if g.get("marciume", false) and g["brill"] >= costo:
				if await chiedi({"tipo": "scelta", "titolo": "Scatola di Luce", "testo": "%s paga %d brill per scartare il Marciume Fioco? Ne ha %d." % [g["nome"], costo, g["brill"]], "opzioni": [{"e": "Paga %d brill" % costo}, {"e": "No"}]}) == 0:
					g["brill"] -= costo
					g["marciume"] = false
					nota("%s scarta il Marciume Fioco." % g["nome"])
		aggiornato.emit()
	elif p.has("scegli_operatore"):
		var op_g: Dictionary = await _scegli_pg("L'aquilone", "Chi manovra l'aquilone?", vivi())
		s["operatore"] = op_g["nome"]
	elif p.has("arco_elettrico"):
		for g in vivi():
			if g["nome"] == str(s.get("operatore", "")) and g["chiavi"].has("Armatura") and not g["chiavi"].has("Ingegneria"):
				var qa: int = max(0, 5 - int(g["att"]["FOR"]))
				await _leggi(["Non siete abbastanza prudenti! Un arco elettrico si forma fra il cavo e le parti metalliche dell’armatura!"])
				g["pf"] = max(1, g["pf"] - qa)
				nota("%s subisce %d danni da Tuono." % [g["nome"], qa])
		aggiornato.emit()
	elif p.has("tempo_tempesta"):
		_tempo_sol(1)
		while meteo() != 2:
			_tempo_sol(1)
	elif p.has("giorni_via"):
		s["giorni_via"] = true
	elif p.has("mercato_sol"):
		await _mercato_sol()
	elif p.has("oggetto_da"):
		var pl: Array = Dati.pool(p["oggetto_da"][0], p["oggetto_da"][1]).filter(func(n): return not _possiede(n))
		if pl.is_empty():
			nota("Non ci sono più Oggetti di quel tipo.")
		else:
			await _dai_oggetto(pl[rng.randi() % pl.size()])
	elif p.has("se_pg_min"):
		if n_pg() >= int(p["se_pg_min"]):
			return await _passi(p["passi"])
	elif p.has("terrore_ultimo"):
		for g in vivi():
			if g["nome"] == str(s.get("ultimo_tiratore", "")):
				await effetto(g, "terrore", int(p["terrore_ultimo"]) - (1 if g["chiavi"].has(p.get("meno_chiave", "-")) else 0))
	elif p.has("brill_perdi_pg"):
		return await _passi([{"brill_perdi": n_pg()}])
	elif p.has("scarta_ciascuno"):
		for g in vivi():
			if g["zaino"].is_empty():
				continue
			var ks := 0
			if g["zaino"].size() > 1:
				ks = await chiedi({"tipo": "scelta", "titolo": "%s scarta un Oggetto" % g["nome"], "testo": "", "opzioni": g["zaino"].map(func(o): return {"e": o})})
			nota("%s scarta: %s." % [g["nome"], g["zaino"][ks]])
			g["zaino"].remove_at(ks)
		aggiornato.emit()
	elif p.has("fine_foglio_sol"):
		s["scheda"] = 0
		s["gruppo"] = ""
		s["segnalini"] = []
		aggiornato.emit()
	elif p.has("dado_tab"):
		var d: int = rng.randi_range(1, int(p["dado_tab"]))
		nota("Tiro di un D%d: %d." % [int(p["dado_tab"]), d])
		for r in p["tab"]:
			if d >= int(r["da"]) and d <= int(r["a"]):
				return await _passi(r["passi"])
	return null

## Foglio 1 «Cuore Piangente»: Esplora, Riposa, Aspetta, Viaggia.
func _azione_foglio201():
	while true:
		if s.get("finito", false) or pausa:
			return null
		var g_i: int = int(s.get("gsol", 0))
		if g_i >= GIORNI_SOL.size():
			g_i = GIORNI_SOL.size() - 1
		if GIORNI_SOL[g_i] > 0:
			nota("Il segnalino dei Giorni è su una casella speciale: non potete fare Azioni.")
			return GIORNI_SOL[g_i]
		var qui: String = s["gruppo"]
		var l: Dictionary = Dati.LUOGHI201.get(qui, {})
		var ops := [{"e": "Esplora: leggete la voce %d" % int(l.get("v", 0)), "attiva": int(l.get("v", 0)) > 0},
			{"e": "Riposa: Accampamento, il Tempo avanza di 2"}, {"e": "Aspetta: il Tempo avanza di 1"}, {"e": "Viaggia verso uno spazio adiacente: il Tempo avanza di 1"}]
		var i := await chiedi({"tipo": "scelta", "titolo": "Cuore Piangente", "testo": "Siete in: %s (%s). Meteo: %s. Tempo %d/8, Giorno %d." % [qui, ["Terreno Basso", "Terreno Alto"][int(l.get("alto", 0))] if int(l.get("alto", 0)) >= 0 else "senza Terreno", meteo_nome(), int(s.get("tsol", 1)), g_i + 1], "opzioni": ops})
		if i == 0:
			return int(l["v"])
		elif i == 1:
			await _campo(false)
			_tempo_sol(2)
		elif i == 2:
			_tempo_sol(1)
		else:
			var vic: Array = Dati.vicini(qui, 201)
			var j := await chiedi({"tipo": "casella", "titolo": "Viaggia", "testo": "Toccate lo spazio dove spostare il Gruppo.", "opzioni": vic.map(func(v): return {"e": v, "luogo": v})})
			_tempo_sol(1)
			s["gruppo"] = vic[j]
			nota("Il Gruppo si sposta in: %s." % vic[j])
			var alto: int = int(Dati.LUOGHI201[vic[j]]["alto"])
			if meteo() == 1 and alto == 0:
				nota("Le piogge torrenziali allagano la zona: ogni Personaggio perde 1 PF.")
				for g in vivi():
					g["pf"] = max(1, g["pf"] - 1)
			elif meteo() == 2 and alto == 1:
				nota("Un fulmine colpisce le cime esposte: ogni Personaggio subisce 3 danni da Tuono e riceve 1 Terrore.")
				for g in vivi():
					g["pf"] = max(1, g["pf"] - 3)
					await effetto(g, "terrore", 1)
			aggiornato.emit()
			if Dati.LUOGHI201[vic[j]].get("fulmine", false):
				nota("Icona del fulmine: appena entrate si legge subito la voce %d." % int(Dati.LUOGHI201[vic[j]]["v"]))
				return int(Dati.LUOGHI201[vic[j]]["v"])
	return null

## Gruppo nuovo (pagina 5 dello Storybook): 7 Avanzamenti, 1 Fato, 2 brill, tre Oggetti a scelta, carte dell'Accampamento.
func _preparazione_sol() -> void:
	for g in vivi():
		g["avanz"] = 7
		g["fato"] = min(10, g["fato"] + 1)
		g["brill"] += 2
	var modo := await chiedi({"tipo": "scelta", "titolo": "Preparazione del Gruppo", "testo": "Song of Luada è un'Avventura per Esperti: ogni Personaggio parte con 7 Avanzamenti, 1 Fato in più, 2 brill e tre Oggetti (da mano, piccolo e armatura). Come volete procedere?",
		"opzioni": [{"e": "Rapida: Oggetti a caso"}, {"e": "Completa: scegliete ogni Oggetto"}]})
	for g in vivi():
		while int(g["avanz"]) > 0 and g["avanzamenti"].size() < Dati.AVANZAMENTI.get(g["prof"], []).size():
			g["avanz"] -= 1
			await _avanza(g)
		if int(g["avanz"]) > 0:
			g["avanz_in_attesa"] = int(g.get("avanz_in_attesa", 0)) + int(g["avanz"])
			g["avanz"] = 0
		for gr in [["da mano", [["C", "Mano"], ["U", "Mano"]]], ["piccolo", [["C", "Piccolo"], ["U", "Piccolo"]]], ["armatura", [["C", "Torso"], ["C", "Testa"], ["C", "Piedi"]]]]:
			var lista := []
			for t in gr[1]:
				lista.append_array(Dati.pool(t[0], t[1]).filter(func(n): return not _possiede(n)))
			if lista.is_empty():
				continue
			var preso: String = lista[rng.randi() % lista.size()]
			if modo == 1:
				var pag := 0
				while true:
					var fetta: Array = lista.slice(pag * 6, pag * 6 + 6)
					var ops: Array = fetta.map(func(n): return {"e": n})
					ops.append({"e": "Altri Oggetti (pagina %d di %d)" % [pag + 1, int(ceil(lista.size() / 6.0))]})
					var i := await chiedi({"tipo": "scelta", "titolo": "%s: Oggetto %s" % [g["nome"], gr[0]], "testo": "Scegliete un Oggetto di partenza.", "opzioni": ops})
					if i < fetta.size():
						preso = fetta[i]
						break
					pag = (pag + 1) % int(ceil(lista.size() / 6.0))
			g["zaino"].append(preso)
			nota("%s parte con: %s." % [g["nome"], preso])
		g["pf"] = g["pfmax"]
	var qd := await chiedi({"tipo": "scelta", "titolo": "Foglio dell'Accampamento", "testo": "Avete Infermeria Improvvisata, Tenda Affidabile, Santuario Vuoto e Pira. Quale altra carta aggiungete?",
		"opzioni": [{"e": "Postazione di Battaglia"}, {"e": "Laboratorio"}]})
	s["carte_campo"] = ["C01", "C09", "C10", "C20" if qd == 0 else "C21", "C26"]
	aggiornato.emit()

## Mercato del Borgo sulla Cima: 2 piccoli Oggetti a caso (3 con Rurale), 2/3/5 brill secondo la rarità.
func _mercato_sol() -> void:
	var sacco := []
	for ra in ["C", "U", "R"]:
		sacco.append_array(Dati.pool(ra, "Piccolo").filter(func(n): return not _possiede(n)))
	var merce := []
	for k in (3 if _gruppo_ha(["Rurale"]) else 2):
		if not sacco.is_empty():
			merce.append(sacco.pop_at(rng.randi() % sacco.size()))
	while not merce.is_empty():
		var ops := []
		var prezzi: Array = merce.map(func(n): return {"C": 2, "U": 3, "R": 5}[Dati.rarita(n)])
		for k in merce.size():
			ops.append({"e": "Comprate: %s (%d brill)" % [merce[k], prezzi[k]], "attiva": brill_totali() >= prezzi[k]})
		ops.append({"e": "Non comprate altro"})
		var i := await chiedi({"tipo": "scelta", "titolo": "Mercato del villaggio", "testo": "Avete %d brill in tutto." % brill_totali(), "opzioni": ops})
		if i >= merce.size():
			return
		_paga(prezzi[i])
		await _dai_oggetto(merce[i])
		merce.remove_at(i)

## ---------- Song of Luada, Foglio 3 «Seguendo il Canto» ----------

## Spazi la cui voce comincia con «Raggiungete»: tutti gli altri portano alla voce 120.
const ESPLORA_SOL3 := ["121", "123", "135", "142", "145", "151", "153", "164", "166", "172", "184"]

## Il segnalino delle Settimane ha 4 caselle e gira in tondo: ogni volta che supera la quarta, prima della prossima Azione si legge la voce 127.
func _settimane(n: int) -> void:
	for k in n:
		s["settimana"] = int(s.get("settimana", 1)) + 1
		if int(s["settimana"]) > 4:
			s["settimana"] = 1
			s["canto_sol"] = true
	if n > 0:
		nota("Il Tempo avanza di %d: settimana %d." % [n, s["settimana"]])
	aggiornato.emit()

func _nome_spazio(k: String) -> String:
	if int(k) >= 500 and int(k) < 800:
		var t13 := ", ".join(Dati.TERRENI213[k].map(func(t): return "Mare" if t == "mare" else ("Strade e Vie d'Acqua" if t == "acque" else Dati.NOMI_TERRENI[t])))
		return "%s%s: %s" % [k, " " + Dati.NOMI213[k] if Dati.NOMI213.has(k) else "", t13]
	if int(k) >= 800:
		var terr := ", ".join(Dati.TERRENI208[k].map(func(t): return "Strade e Vie d'Acqua" if t == "acque" else ("Colline e Fondale" if t == "monti" else Dati.NOMI_TERRENI[t])))
		return "%s: %s" % [Dati.NOMI208.get(k, "Spazio senza nome"), terr]
	return "%s: %s" % [k, ", ".join(Dati.TERRENI203[k].map(func(t): return Dati.NOMI_TERRENI[t]))]

func _vai_spazio(titolo: String, testo: String, mete: Array) -> void:
	if mete.is_empty():
		nota("Nessuno spazio raggiungibile: il Gruppo resta dov'è.")
		return
	mete.sort()
	var i := await chiedi({"tipo": "casella", "titolo": titolo, "testo": testo, "opzioni": mete.map(_opzione_spazio)})
	s["gruppo"] = mete[i]
	nota("Il Gruppo è qui: %s." % _nome_spazio(mete[i]))
	aggiornato.emit()

## Sul Foglio 8 gli spazi senza nome si scelgono solo toccando la mappa: non hanno numeri stampati.
func _opzione_spazio(v: String) -> Dictionary:
	if int(v) >= 800:
		var o := {"e": _nome_spazio(v), "luogo": v}
		if not Dati.NOMI208.has(v):
			o["solo_mappa"] = true
		return o
	return {"e": _nome_spazio(v), "luogo": v, "corto": v}

func _passi_terreno(t: String) -> int:
	var bonus: bool = s.get("terreni_bonus", []).has(t)
	if int(s["scheda"]) == 208:
		return {"piane": 2, "acque": 3, "boschi": 1, "monti": 1}[t] + ({"piane": 2, "acque": 3, "boschi": 2, "monti": 1}[t] if bonus else 0)
	if int(s["scheda"]) == 213:
		return 2 + ({"piane": 2, "acque": 2, "boschi": 1, "monti": 1}[t] if bonus else 0)
	return (2 if t in ["piane", "acque"] else 1) * (2 if bonus else 1)

## Spazi raggiungibili attraversando solo spazi con quel terreno, fino a n spazi.
func _lungo_terreno(t: String, n: int) -> Array:
	var d := {s["gruppo"]: 0}
	var coda: Array = [s["gruppo"]]
	while not coda.is_empty():
		var x: String = coda.pop_front()
		if d[x] >= n:
			continue
		for v in Dati.esagoni_vicini(x):
			if not d.has(v) and Dati.terreni(v)[v].has(t):
				d[v] = d[x] + 1
				coda.append(v)
	d.erase(s["gruppo"])
	return d.keys()

func _azione_foglio203():
	while true:
		if s.get("finito", false) or pausa:
			return null
		if s.get("canto_sol", false):
			s["canto_sol"] = false
			nota("Il segnalino Tempo ha superato la quarta settimana.")
			return 127
		var qui: String = s["gruppo"]
		var bonus: Array = s.get("terreni_bonus", [])
		var usato: bool = s.get("riposo_sol", false)
		var i := await chiedi({"tipo": "scelta", "titolo": "Seguendo il Canto", "testo": "Siete nello spazio %s. Settimana %d di 4.%s" % [_nome_spazio(qui), int(s["settimana"]), "" if bonus.is_empty() else " Il Gruppo va più lontano su: %s." % ", ".join(bonus.map(func(t): return Dati.NOMI_TERRENI[t]))],
			"opzioni": [{"e": "Esplora lo spazio %s" % qui}, {"e": "Riposa: Accampamento%s" % (" (già usato: andate a caccia o raccogliete erbe per liberarlo)" if usato else ""), "attiva": not usato}, {"e": "Viaggia: il Tempo avanza di 1"}]})
		if i == 0:
			return int(qui) if qui in ESPLORA_SOL3 else 120
		elif i == 1:
			s["riposo_sol"] = true
			await _campo(false)
		else:
			var mete := {}
			for t in Dati.NOMI_TERRENI:
				for x in _lungo_terreno(t, _passi_terreno(t)):
					mete[x] = true
			await _vai_spazio("Viaggia", "Toccate la destinazione. Si attraversa un solo tipo di terreno per volta: Pianure %d spazi, Vie d'Acqua %d, Boschi %d, Colline e Montagne %d." % [_passi_terreno("piane"), _passi_terreno("acque"), _passi_terreno("boschi"), _passi_terreno("monti")], mete.keys())
			_settimane(1)
	return null

func _terreni_bonus_sol(chiavi: Dictionary) -> void:
	s["terreni_bonus"] = []
	for t in chiavi:
		var quante := 0
		for g in vivi():
			for c in chiavi[t]:
				if g["chiavi"].has(c):
					quante += 1
		if quante >= int(ceil(n_pg() / 2.0)) + 1:
			s["terreni_bonus"].append(t)
			nota("Il Gruppo conosce bene questo terreno: %s." % Dati.NOMI_TERRENI[t])

## ---------- Song of Luada, Foglio 14 «Infiltrazione» ----------

## Tracciato dell'Allarme: 0 inizio, 1 Allerta, 2 +2 cultisti, 3 triangolo (cancello incustodito), 4 Allerta, 5 +4 cultisti, 6 Allerta, 7 triangolo, 8 = voce 779.
const ALLERTE14 := [1, 4, 6]

func _allerte14() -> int:
	return ALLERTE14.filter(func(k): return k <= int(s.get("allarme14", 0))).size()

func _allarme14(n: int):
	for k in n:
		if int(s["allarme14"]) >= 8:
			break
		s["allarme14"] = int(s["allarme14"]) + 1
		var a: int = s["allarme14"]
		nota("L'Allarme sale a %d su 8%s." % [a, ": Allerta" if ALLERTE14.has(a) else (": le guardie lasciano il cancello della tenda" if a in [3, 7] else "")])
		if a in [2, 5]:
			for l in Dati.ROMBI214:
				for j in (2 if a == 2 else 4):
					s["segnalini"].append(l)
			nota("Altri cultisti si aggirano per il campo.")
		aggiornato.emit()
	return {"vai": 779} if int(s["allarme14"]) >= 8 else null

## Le guardie seguono le frecce; se entrano nello spazio del Gruppo si fermano e si legge la 780.
func _muovi_guardie14(passi: int, incontro := true):
	for k in passi:
		s["pericolo"] = Dati.GIRO214[(Dati.GIRO214.find(s["pericolo"]) + 1) % Dati.GIRO214.size()]
		aggiornato.emit()
		if s["pericolo"] == "Carri":
			var a = await _allarme14(1)
			if a != null:
				return a
		if incontro and s["pericolo"] == s["gruppo"]:
			nota("Le guardie arrivano nel vostro spazio!")
			return {"vai": 780}
	nota("Le guardie sono in: %s." % s["pericolo"])
	return null

func _guardie14():
	var d := rng.randi_range(1, 8)
	nota("Le guardie si muovono: D8 %d." % d)
	if d >= 7 and Dati.vicini(s["pericolo"], 214).has(s["gruppo"]):
		return {"vai": 780}
	if d in [5, 6]:
		for l in Dati.vicini(s["pericolo"], 214):
			if Dati.ROMBI214.has(l):
				s["segnalini"].append(l)
				s["segnalini"].append(l)
	return await _muovi_guardie14(1 if d <= 2 else (2 if d <= 6 else 3))

func _gettoni14(t: Dictionary):
	var tot := 0
	var servono: Array = t["soglie"].map(func(x): return "%d successi = %d" % [int(x[0]), int(x[1])])
	for g in vivi():
		var att: Array = t["att"].duplicate()
		var diff: int = int(t["diff"])
		if t.has("veste") and g["zaino"].has("Veste dei Cultisti"):
			diff -= 2
			att.append("CAR")
		var r: Dictionary = await tira({"chi": g, "att": att, "diff": diff, "bonus": t["bonus"], "extra": int(t["scettro"]) if t.has("scettro") and g["zaino"].has("Scettro del Sole Infranto") else 0, "soglia": int(t["soglie"][-1][0]),
			"titolo": "%s tira %s, difficoltà %d. Gettoni: %s. Il Gruppo ne ha %d: con %d riesce del tutto, con %d riesce ma si fa notare." % [g["nome"], " o ".join(att), diff, ", ".join(servono), tot, n_pg(), int(ceil(n_pg() / 2.0))]})
		for x in t["soglie"]:
			if int(r["succ"]) >= int(x[0]):
				tot += int(x[1])
				break
	nota("Gettoni del Gruppo: %d." % tot)
	return await _passi(t["tutti" if tot >= n_pg() else ("meta" if tot >= int(ceil(n_pg() / 2.0)) else "poco")])

func _pesca_rari14(n: int, g: Dictionary) -> void:
	var sacco := []
	for t in ["Mano", "Testa", "Torso", "Piedi", "Piccolo"]:
		sacco.append_array(Dati.pool("R", t).filter(func(x): return not _possiede(x)))
	var pescati := []
	while pescati.size() < n and not sacco.is_empty():
		pescati.append(sacco.pop_at(rng.randi() % sacco.size()))
	if pescati.is_empty():
		return
	var ops: Array = pescati.map(func(x): return {"e": x})
	ops.append({"e": "Nessuno"})
	var i := await chiedi({"tipo": "scelta", "titolo": "Oggetti Rari", "testo": "Potete tenerne uno solo.", "opzioni": ops})
	if i >= pescati.size():
		return
	if g.is_empty():
		await _dai_oggetto(pescati[i])
	else:
		g["zaino"].append(pescati[i])
		nota("%s prende: %s." % [g["nome"], pescati[i]])
		aggiornato.emit()

func _vicini_f14(l: String) -> Array:
	var v: Array = Dati.vicini(l, 214)
	if s.get("passaggio14", false):
		if l == "Cucina da Campo":
			v.append("Grande Tenda")
		elif l == "Grande Tenda":
			v.append("Cucina da Campo")
	return v

func _azione_foglio214():
	while true:
		if s.get("finito", false) or pausa:
			return null
		var qui: String = s["gruppo"]
		var voce: int = int(Dati.LUOGHI214[qui]["v"])
		var occhi: int = s["segnalini"].count(qui)
		var mete := []
		for v in _vicini_f14(qui):
			for w in [v] + _vicini_f14(v):
				if w != qui and not mete.has(w):
					mete.append(w)
		var i := await chiedi({"tipo": "scelta", "titolo": "Infiltrazione", "testo": "Siete qui: %s, con %d cultisti intorno. Guardie: %s. Allarme %d su 8, Allerte %d. %s" % [qui, occhi, s["pericolo"], int(s["allarme14"]), _allerte14(), "Obiettivo: scoprire i piani del culto nella Grande Tenda." if s["missioni"].has("Grande Tenda") else "Il Sentiero porta al luogo del rito."],
			"opzioni": [{"e": "Esplorate%s" % (": leggete la voce %d" % voce if voce > 0 else "  (qui non c'è nulla)"), "attiva": voce > 0}, {"e": "Spostatevi fino a 2 spazi, poi si muovono le guardie", "attiva": not mete.is_empty()}, {"e": "Aspettate: si muovono le guardie"},
				{"e": "Liberatevi dei cultisti", "attiva": occhi > 0}]})
		if i == 0:
			return voce
		if i == 3:
			return 794
		if i == 1:
			var j := await chiedi({"tipo": "casella", "titolo": "Spostatevi", "testo": "Toccate lo spazio dove andare.", "opzioni": mete.map(func(v): return {"e": v, "luogo": v})})
			s["gruppo"] = mete[j]
			nota("Il Gruppo va in: %s." % mete[j])
			aggiornato.emit()
		var r: Variant = await _guardie14()
		if r is Dictionary:
			return int(r["vai"])
	return null

## ---------- Song of Luada, Foglio 13 «Sulle sue tracce» ----------

func _segnalini_mare() -> int:
	return s["segnalini"].filter(func(k): return Dati.TERRENI213.has(k) and Dati.TERRENI213[k].has("mare")).size()

## Ogni Personaggio tira e si sommano i successi; vale l'esito con la soglia più alta raggiunta.
func _somma13(t: Dictionary):
	var somma := 0
	var soglie: Array = t["esiti"].filter(func(e): return e.has("min")).map(func(e): return _soglia(e["min"]))
	for g in vivi():
		var r: Dictionary = await tira({"chi": g, "att": t["att"], "diff": t["diff"], "bonus": t["bonus"], "soglia": 1,
			"titolo": "%s tira %s, difficoltà %d. Successi del Gruppo finora: %d; ne servono %s." % [g["nome"], " o ".join(t["att"]), int(t["diff"]), somma, " oppure ".join(soglie.map(func(x): return str(x)))]})
		somma += int(r["succ"])
	nota("Successi del Gruppo: %d." % somma)
	var scelto: Dictionary = {}
	var meglio := -1
	for e in t["esiti"]:
		var m: int = _soglia(e["min"]) if e.has("min") else 0
		if somma >= m and m > meglio:
			meglio = m
			scelto = e
	return await _passi(scelto.get("passi", []))

func _azione_foglio213():
	while true:
		if s.get("finito", false) or pausa:
			return null
		if s.get("canto_sol", false):
			s["canto_sol"] = false
			nota("Il segnalino Tempo ha superato la quarta settimana.")
			return 550
		var qui: String = s["gruppo"]
		var usato: bool = s.get("riposo_sol", false)
		var bonus: Array = s.get("terreni_bonus", [])
		var in_mare: bool = Dati.TERRENI213[qui].has("mare")
		var barca: bool = s["segni"].has("7")
		var rotte := []
		if barca:
			var coda := [qui]
			while not coda.is_empty():
				var x: String = coda.pop_front()
				for v in Dati.esagoni_vicini(x):
					if Dati.TERRENI213[v].has("mare") and not rotte.has(v) and v != qui:
						rotte.append(v)
						coda.append(v)
		var indizi: int = ["3", "4", "5", "6"].filter(func(k): return s["segni"].has(k)).size()
		var i := await chiedi({"tipo": "scelta", "titolo": "Sulle sue tracce", "testo": "Siete nello spazio %s. Settimana %d di 4. Indizi sulla Madre Superiora: %d; con almeno 2 potete concludere la ricerca ai Campi del Dolore (512), con 3 o più sarà meglio.%s" % [_nome_spazio(qui), int(s["settimana"]), indizi, "" if bonus.is_empty() else " Il Gruppo va più lontano su: %s." % ", ".join(bonus.map(func(t): return Dati.NOMI_TERRENI[t]))],
			"opzioni": [{"e": "Esplorate lo spazio %s" % qui, "attiva": not in_mare or barca or qui == "521"}, {"e": "Viaggiate: il Tempo avanza di 1"}, {"e": "Navigate nella Baia del Corno%s" % ("" if barca else "  (serve una barca)"), "attiva": not rotte.is_empty()},
				{"e": "Riposate: Accampamento%s" % ("  (già usato)" if usato else ""), "attiva": not usato}]})
		if i == 0:
			if Dati.VOCI213.has(qui):
				return int(qui)
			var voci := {"piane": 508, "monti": 568, "boschi": 558, "mare": 532}
			var qui_t: Array = Dati.TERRENI213[qui].filter(func(t): return voci.has(t))
			var j := 0
			if qui_t.size() > 1:
				j = await chiedi({"tipo": "scelta", "titolo": "Esplorate", "testo": "Lo spazio %s ha più terreni. Quale esplorate?" % qui, "opzioni": qui_t.map(func(t): return {"e": Dati.NOMI_TERRENI[t]})})
			return voci[qui_t[j]]
		elif i == 1:
			var mete := {}
			for t in Dati.NOMI_TERRENI:
				for x in _lungo_terreno(t, _passi_terreno(t)):
					mete[x] = true
			await _vai_spazio("Viaggiate", "Toccate la destinazione. Si attraversa un solo tipo di terreno per volta: Pianure %d spazi, Strade e Vie d'Acqua %d, Boschi %d, Colline e Montagne %d." % [_passi_terreno("piane"), _passi_terreno("acque"), _passi_terreno("boschi"), _passi_terreno("monti")], mete.keys())
			_settimane(1)
			if s["gruppo"] in ["511", "522"]:
				return 703
		elif i == 2:
			await _vai_spazio("Navigate", "Toccate lo spazio di Mare dove andare: il Tempo non avanza.", rotte)
		else:
			s["riposo_sol"] = true
			await _campo(false)
	return null

## ---------- Song of Luada, Foglio 10 «Negoziati» ----------

## Il segnalino Eventi ha 8 caselle, lette dal segnalino nel verso degli altri: Inizio, -, Evento, -, -, Evento, -, Evento.
const EVENTI10 := [false, false, true, false, false, true, false, true]

func _pila10(tipo: String) -> Array:
	return s[{"effetto": "effetti10", "missione": "missioni", "segnalino": "segnalini", "terrore": "terrori10"}[tipo]]

## Condizioni del Foglio 10: ha/non (tipo, luogo), segno/nosegno, chiave, fid (fazione, minimo), fid0 (fazione a zero), tens_max, effetti_min, terrori_min, zaino, noto2, o (una qualsiasi).
func _c10(c: Array) -> bool:
	match c[0]:
		"ha": return _pila10(c[1]).has(_qui(c[2]))
		"non": return not _pila10(c[1]).has(_qui(c[2]))
		"spazio": return c[1].has(s["gruppo"])
		"riposo": return bool(s.get("riposo_sol", false))
		"segnalini_min": return s["segnalini"].count(_qui(c[1])) >= int(c[2])
		"segnalini_max": return s["segnalini"].count(_qui(c[1])) <= int(c[2])
		"mare_min": return _segnalini_mare() >= int(c[1])
		"indizi": return ["3", "4", "5", "6"].filter(func(k): return s["segni"].has(k)).size() >= int(c[1])
		"pf_meta": return vivi().any(func(g): return int(g["pf"]) * 2 < int(g["pfmax"]))
		"chiave_meta": return vivi().filter(func(g): return g["chiavi"].has(c[1])).size() * 2 >= n_pg()
		"skeev": return s["carte_campo"].has("SoL C01")
		"oggetto": return _possiede(c[1])
		"allarme_tri": return int(s.get("allarme14", 0)) in [3, 7]
		"senza_passaggio": return not s.get("passaggio14", false)
		"senza_skeev": return not s["carte_campo"].has("SoL C01")
		"segno": return s["segni"].has(c[1])
		"nosegno": return not s["segni"].has(c[1])
		"chiave": return _gruppo_ha([c[1]])
		"fid": return int(s["fiducia"][c[1]]) >= int(c[2])
		"fid0": return int(s["fiducia"][c[1]]) == 0
		"tens_max": return int(s["tensione"]) <= int(c[1])
		"effetti_min": return s["effetti10"].size() >= int(c[1])
		"terrori_min": return s["terrori10"].size() >= int(c[1])
		"zaino": return vivi().any(func(g): return not g["zaino"].is_empty())
		"noto2": return bool(s.get("noto2", false))
		"o": return c.slice(1).any(_c10)
	return false

func _fiducia(f: String, n: int) -> void:
	var prima: int = int(s["fiducia"][f])
	s["fiducia"][f] = clampi(prima + n, 0, 4)
	if s["fiducia"][f] != prima:
		nota("Fiducia, %s: da %d a %d su 4." % [Dati.FAZIONI210[f], prima, s["fiducia"][f]])
	aggiornato.emit()

## Scelta fra molte voci, otto per pagina. Restituisce l'indice nella lista.
func _scelta_pagine(titolo: String, testo: String, voci: Array) -> int:
	var pag := 0
	var pagine := int(ceil(voci.size() / 8.0))
	while true:
		var fetta: Array = voci.slice(pag * 8, pag * 8 + 8)
		var ops: Array = fetta.map(func(x): return {"e": x})
		if pagine > 1:
			ops.append({"e": "Altri (pagina %d di %d)" % [pag + 1, pagine]})
		var i := await chiedi({"tipo": "scelta", "titolo": titolo, "testo": testo, "opzioni": ops})
		if i < fetta.size():
			return pag * 8 + i
		pag = (pag + 1) % pagine
	return 0

func _evento690():
	if s["fiducia"].values().any(func(v): return int(v) >= 4):
		if await chiedi({"tipo": "scelta", "titolo": "Un accordo è possibile", "testo": "Almeno una fazione si fida del tutto di voi. Potete concludere i negoziati ora, oppure continuare a migliorare i rapporti (la Tensione aumenta).", "opzioni": [{"e": "Concludete i negoziati"}, {"e": "Continuate"}]}) == 0:
			return {"vai": 599}
	s["tensione"] = int(s["tensione"]) + 1
	var t: int = s["tensione"]
	nota("La Tensione sale a %d." % t)
	aggiornato.emit()
	match t:
		1: return {"vai": 732}
		2: return {"vai": 753}
		3: return {"vai": 734 if s["segni"].has("8") else 742}
		4: return {"vai": 745 if s["gruppo"] in ["Giardino", "Cripta", "Mastio"] else 830}
		5: return {"vai": 756}
		6: return {"vai": 737 if s["segnalini"].has("Mastio") and s["segnalini"].has("Corte") else 838}
		7: return {"vai": 835 if s["terrori10"].has("Campo di Mezzo") and s["segnalini"].has("Campo della Mente") else 748}
	return {"vai": 759}

func _azione_foglio210():
	while true:
		if s.get("finito", false) or pausa:
			return null
		if s.get("ev10_ora", false):
			s["ev10_ora"] = false
			return 690
		var qui: String = s["gruppo"]
		var usato: bool = s.get("riposo_sol", false)
		var manca := 1
		while not EVENTI10[(int(s["ev10"]) + manca) % EVENTI10.size()]:
			manca += 1
		var i := await chiedi({"tipo": "scelta", "titolo": "Negoziati", "testo": "Siete qui: %s. Tensione: %d. Prossimo Evento fra %d %s." % [qui, int(s["tensione"]), manca, "avanzamento" if manca == 1 else "avanzamenti"],
			"opzioni": [{"e": "Esplorate: leggete la voce %d" % int(Dati.LUOGHI210[qui]["v"])}, {"e": "Spostatevi in un altro spazio (non costa tempo)"}, {"e": "Riposate: Accampamento%s" % ("  (già usato)" if usato else ""), "attiva": not usato}]})
		if i == 0:
			return int(Dati.LUOGHI210[qui]["v"])
		elif i == 1:
			var mete: Array = Dati.SPAZI210.filter(func(x): return x != qui)
			var j := await chiedi({"tipo": "casella", "titolo": "Spostatevi", "testo": "Toccate lo spazio dove andare.", "opzioni": mete.map(func(v): return {"e": v, "luogo": v})})
			s["gruppo"] = mete[j]
			nota("Il Gruppo va in: %s." % mete[j])
			aggiornato.emit()
		else:
			s["riposo_sol"] = true
			await _campo(false)
	return null

## ---------- Song of Luada, Foglio 8 «Viaggio verso Veilkeep» ----------

func _azione_foglio208():
	while true:
		if s.get("finito", false) or pausa:
			return null
		if s.get("canto_sol", false):
			s["canto_sol"] = false
			nota("Il segnalino Tempo ha superato la quarta settimana.")
			return 470
		var qui: String = s["gruppo"]
		var voce: int = int(Dati.VOCI208.get(qui, 0))
		var sole: bool = Dati.accanto_al_sole(qui)
		var riposi: int = int(s.get("riposi_sol8", 0))
		var bonus: Array = s.get("terreni_bonus", [])
		var es := "Esplorate: leggete la voce %d" % voce if voce > 0 else "Esplorate"
		if sole:
			es += " (accanto alla Luce del Sole: rischio di un Pericolo Ignoto)"
		elif voce == 0:
			es += "  (qui non c'è nulla da esplorare)"
		var i := await chiedi({"tipo": "scelta", "titolo": "Viaggio verso Veilkeep", "testo": "Siete qui: %s. Settimana %d di 4.%s" % [_nome_spazio(qui), int(s["settimana"]), "" if bonus.is_empty() else " Il Gruppo va più lontano su: %s." % ", ".join(bonus.map(func(t): return Dati.NOMI_TERRENI[t]))],
			"opzioni": [{"e": es, "attiva": sole or voce > 0}, {"e": "Riposate: Accampamento (usato %d volte su 2)" % riposi, "attiva": riposi < 2}, {"e": "Viaggiate: il Tempo avanza di 1"}]})
		if i == 0:
			if sole:
				s["ignoto"] = int(s.get("ignoto", 0)) + 2
				var d8 := rng.randi_range(1, 8)
				nota("Pericolo Ignoto: D8 %d più %d segnalini = %d (con 9 o più accade qualcosa)." % [d8, s["ignoto"], d8 + int(s["ignoto"])])
				aggiornato.emit()
				if d8 + int(s["ignoto"]) >= 9:
					# Regola della casa: respinti i Blorc (segno I) i segnalini si azzerano. Alla lettera Shimmerpass
					# resterebbe irraggiungibile per sempre e, senza brill né Oggetti, l'Atto non si potrebbe finire.
					if s["segni"].has("I"):
						s["ignoto"] = 0
					return 449
			if voce > 0:
				return voce
			await _leggi(["Esplorate la zona, ma non trovate nulla di interessante."])
		elif i == 1:
			s["riposi_sol8"] = riposi + 1
			await _campo(false)
		else:
			var mete := {}
			for t in Dati.NOMI_TERRENI:
				for x in _lungo_terreno(t, _passi_terreno(t)):
					mete[x] = true
			await _vai_spazio("Viaggiate", "Toccate la destinazione sulla mappa; qui sotto trovate solo gli spazi con un nome. Si attraversa un solo tipo di terreno per volta: Pianure %d spazi, Strade e Vie d'Acqua %d, Boschi %d, Colline e Fondale Accidentato %d." % [_passi_terreno("piane"), _passi_terreno("acque"), _passi_terreno("boschi"), _passi_terreno("monti")], mete.keys())
			_settimane(1)
	return null

## ---------- Song of Luada, Fogli 5 e 4 «Antico Dungeon» ----------

func _varco(a: String, b: String) -> bool:
	return s.get("varchi", []).any(func(v): return (v[0] == a and v[1] == b) or (v[0] == b and v[1] == a))

## Le Candele calano di 1; quando si spengono la Mente che Cerca riceve un segnalino, poi si riparte da 3.
func _candele_sol() -> void:
	if int(s.get("candele_sol", 0)) <= 0:
		return
	s["candele_sol"] = int(s["candele_sol"]) - 1
	if int(s["candele_sol"]) == 0:
		s["mente_sol"] = int(s.get("mente_sol", 0)) + 1
		s["candele_sol"] = 3
		var q: int = int(s["mente_sol"]) / 3
		nota("Le Candele si spengono: una forza misteriosa cerca la vostra presenza (segnalini sulla Mente che Cerca: %d)." % s["mente_sol"])
		if q > 0:
			for g in vivi():
				await effetto(g, "terrore", q)
	else:
		nota("Candele: %d." % s["candele_sol"])
	aggiornato.emit()

func _tavola_dei() -> bool:
	var dei := ["Uomo barbuto", "Giovane dai capelli lunghi", "Luada", "Crefd"]
	var posti := ["Chi siede al centro, nel posto più degno?", "Quale divinità siede a destra?", "Chi merita il posto a sinistra?"]
	var messi := []
	for k in 3:
		var ops := []
		var chi := []
		for d in dei:
			if messi.has(d):
				continue
			var manca: bool = (d == dei[0] and not s["segni"].has("6")) or (d == dei[1] and not s["segni"].has("5"))
			ops.append({"e": d + ("  (non avete questo idolo)" if manca else ""), "attiva": not manca})
			chi.append(d)
		var i := await chiedi({"tipo": "scelta", "titolo": "La tavola degli dei", "testo": posti[k], "opzioni": ops})
		messi.append(chi[i])
	nota("Al centro %s, a destra %s, a sinistra %s." % messi)
	return messi == [dei[0], dei[2], dei[1]]

func _nome205(k: String) -> String:
	return "%s: %s" % [k, Dati.NOMI205[k]]

func _azione_foglio205():
	while true:
		if s.get("finito", false) or pausa:
			return null
		var qui: String = s["gruppo"]
		if str(s["pericolo"]) == qui:
			nota("I servitori sono nel vostro spazio.")
			return 322
		var candele := ""
		if int(s.get("candele_sol", 0)) > 0:
			candele = " Candele: %d." % int(s["candele_sol"])
		var i := await chiedi({"tipo": "scelta", "titolo": "Antico Dungeon", "testo": "Siete nello spazio %s.%s%s" % [_nome205(qui), candele, " I servitori sono nello spazio %s." % s["pericolo"] if str(s["pericolo"]) != "" else ""],
			"opzioni": [{"e": "Addentratevi in uno spazio vicino%s" % (": le Candele calano di 1" if candele != "" else "")}, {"e": "Esplorate: leggete la voce %s%s" % [qui, " (prima i servitori si spostano)" if str(s["pericolo"]) != "" else ""]},
				{"e": "Accampatevi (una sola volta)%s" % ("  (già fatto)" if s["segni"].has("3") else ""), "attiva": not s["segni"].has("3")}]})
		if i == 0:
			await _candele_sol()
			var mete: Array = Dati.vicini(qui, 205)
			for v in s.get("varchi", []):
				if v[0] == qui:
					mete.append(v[1])
				elif v[1] == qui:
					mete.append(v[0])
			mete.sort()
			var j := await chiedi({"tipo": "casella", "titolo": "Addentratevi", "testo": "Toccate lo spazio dove spostare il Gruppo. I muri dorati si attraversano solo dove avete aperto un passaggio.", "opzioni": mete.map(func(v): return {"e": _nome205(v), "luogo": v})})
			s["gruppo"] = mete[j]
			nota("Il Gruppo va nello spazio %s." % _nome205(mete[j]))
			aggiornato.emit()
			if str(s["pericolo"]) == mete[j]:
				nota("I servitori sono nel vostro spazio.")
				return 322
			if Dati.LUOGHI205[mete[j]]["fulmine"]:
				return int(mete[j])
		elif i == 1:
			if str(s["pericolo"]) != "":
				var d4 := rng.randi_range(1, 4)
				s["pericolo"] = "210" if d4 == 1 else ("330" if d4 == 2 else "230")
				nota("I servitori si spostano (D4: %d): spazio %s." % [d4, s["pericolo"]])
				aggiornato.emit()
				if s["pericolo"] == qui:
					return 322
			return int(qui)
		else:
			s["segni"].append("3")
			await _campo(false)
	return null

func _att_max(g: Dictionary) -> String:
	var best := "FOR"
	for a in ["FOR", "AGI", "INT", "CAR"]:
		if int(g["att"][a]) > int(g["att"][best]):
			best = a
	return best

## Ogni Personaggio tira per sé. Con «salva» successi un altro Personaggio ignora il suo fallimento.
func _tiro_ognuno(t: Dictionary) -> void:
	var falliti := []
	var salvi := 0
	for g in vivi():
		var att: Array = [_att_max(g)] if t["att"] is String else t["att"]
		var r: Dictionary = await tira({"chi": g, "att": att, "diff": t["diff"], "bonus": t["bonus"], "soglia": int(t["min"]),
			"titolo": "%s tira %s, difficoltà %d: servono %d successi.%s" % [g["nome"], " o ".join(att), t["diff"], t["min"], " Con %d salva anche un compagno." % int(t["salva"]) if t.has("salva") else ""]})
		if r["succ"] < int(t["min"]):
			falliti.append(g)
		elif t.has("salva") and r["succ"] >= int(t["salva"]):
			salvi += 1
	while salvi > 0 and not falliti.is_empty():
		var g: Dictionary = await _scegli_pg("Un compagno in salvo", "Chi ignora il proprio fallimento?", falliti)
		falliti.erase(g)
		salvi -= 1
	for g in falliti:
		for e in t["ko"]:
			await effetto(g, e[0], int(e[1]))
	aggiornato.emit()

## Compra Oggetti a scelta fra quelli disponibili delle categorie date, sei per pagina.
func _compra_sol(c: Dictionary) -> void:
	var pag := 0
	while brill_totali() >= int(c["costo"]):
		var lista := []
		for t in c["da"]:
			lista.append_array(Dati.pool(t[0], t[1]).filter(func(n): return not _possiede(n)))
		if lista.is_empty():
			return
		var pagine := int(ceil(lista.size() / 6.0))
		pag = pag % pagine
		var fetta: Array = lista.slice(pag * 6, pag * 6 + 6)
		var ops: Array = fetta.map(func(n): return {"e": n})
		if pagine > 1:
			ops.append({"e": "Altri Oggetti (pagina %d di %d)" % [pag + 1, pagine]})
		ops.append({"e": "Non comprate"})
		var i := await chiedi({"tipo": "scelta", "titolo": "Oggetti in vendita", "testo": "Ogni Oggetto costa %d brill. Ne avete %d." % [int(c["costo"]), brill_totali()], "opzioni": ops})
		if i == ops.size() - 1:
			return
		if i < fetta.size():
			_paga(int(c["costo"]))
			await _dai_oggetto(fetta[i])
			if c.has("una"):
				return
		else:
			pag += 1

func _nebbia_sol():
	while true:
		var d6 := rng.randi_range(1, 6)
		var d8 := rng.randi_range(1, 8)
		var g: Dictionary = await _scegli_pg("Nella nebbia", "D6: %d. D8: %d. Chi cerca le voci? AGI o INT, difficoltà 9, +1 dado con Indagine o Orientamento. Servono più successi di entrambi i dadi per trovare tutti e due i custodi." % [d6, d8], vivi())
		var r: Dictionary = await tira({"chi": g, "att": ["AGI", "INT"], "diff": 9, "bonus": [{"q": 1, "chiavi": ["Indagine", "Orientamento"]}], "aiuti": true, "soglia": max(d6, d8) + 1,
			"titolo": "Cercate nella nebbia: AGI o INT, difficoltà 9. Servono più di %d successi." % max(d6, d8)})
		if r["succ"] > d6 and r["succ"] > d8:
			await _leggi(["Riuscite a trovare due custodi di nome Blythe e Zaul e a farli ricongiungere."])
			return {"vai": 169}
		if r["succ"] >= d8:
			await _leggi(["Trovate un custode algrim dai capelli grigi di nome Blythe. Dice di aver perso nella nebbia il compagno Zaul e vi implora di cercarlo. Ma poco dopo aver ripreso la ricerca Blythe si separa da voi e sparisce di nuovo nella nebbia."])
		elif r["succ"] >= d6:
			await _leggi(["Trovate un corpulento custode dwergen di nome Zaul. Dice di aver perso nella nebbia il compagno Blythe e vi implora di cercarlo. Ma poco dopo aver ripreso la ricerca Zaul si separa da voi e sparisce di nuovo nella nebbia."])
		var n: int = s["segnalini"].count(s["gruppo"])
		if await chiedi({"tipo": "scelta", "titolo": "Continuate a cercare?", "testo": "Segnalini in questo spazio: %d. Quando ve ne andate il Tempo avanza di 1 per ognuno." % n,
			"opzioni": [{"e": "Continuate a cercare: mettete un segnalino in questo spazio", "attiva": n <= 2}, {"e": "Rinunciate e andate via"}]}) == 1:
			return null
		s["segnalini"].append(s["gruppo"])
		aggiornato.emit()
	return null

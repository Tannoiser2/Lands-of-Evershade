## Dati fissi dell'Atto 1: Personaggi pregenerati, carte di base, Schede, Nemici.
extends Node

var copione := {}
var copione_itw := {}
var copione_aoh := {}
## Ashes of Heavens, Foglio 1 (codice 101): spazi, ombre e collegamenti da data/aoh_foglio1.json.
var LUOGHI101 := {}
var ADIACENZE101 := []
var PARTENZA101 := ""
var META101 := ""
var LUOGHI102 := {}
var ADIACENZE102 := []
var ANELLO102 := []
var NOMI102 := {}
var LUOGHI104 := {}
var LUOGHI109 := {}
var LUOGHI113 := {}
var LUOGHI111 := {}
## SoL Foglio 3 «Seguendo il Canto»: spazi esagonali 121-185 (colonna + riga). Le colonne 130, 150 e 170 sono sfalsate di mezzo spazio in alto.
const TERRENI203 := {
	"121": ["boschi", "acque"], "122": ["boschi", "acque"], "123": ["monti", "acque"], "124": ["piane"], "125": ["piane"],
	"131": ["boschi", "acque"], "132": ["boschi"], "133": ["piane", "acque"], "134": ["piane"], "135": ["piane"], "136": ["monti"],
	"141": ["boschi", "acque"], "142": ["piane", "acque"], "143": ["boschi", "acque"], "144": ["boschi", "piane"], "145": ["monti"], "146": ["monti"],
	"151": ["boschi", "acque", "piane"], "152": ["monti"], "153": ["monti"], "154": ["piane", "boschi", "acque"], "155": ["piane"], "156": ["piane"],
	"161": ["piane", "boschi"], "162": ["boschi", "monti"], "163": ["boschi", "acque"], "164": ["monti", "boschi"], "165": ["piane", "acque"], "166": ["piane"],
	"171": ["boschi"], "172": ["piane"], "173": ["monti"], "174": ["boschi", "acque"], "175": ["monti"], "176": ["piane", "acque"],
	"181": ["piane"], "182": ["piane"], "183": ["piane"], "184": ["acque", "boschi"], "185": ["acque", "piane"],
}
## SoL Foglio 8 «Viaggio verso Veilkeep»: stessi esagoni del Foglio 3, chiave 800 + 10 x colonna + riga.
const TERRENI208 := {"801": ["monti"], "802": ["boschi", "acque"], "803": ["boschi", "piane"], "804": ["piane"], "805": ["monti"], "811": ["boschi", "acque"], "812": ["boschi", "acque"], "813": ["piane", "acque"], "814": ["boschi"], "815": ["boschi"], "816": ["monti"], "823": ["piane"], "826": ["monti"], "831": ["piane"], "833": ["boschi"], "834": ["piane", "acque"], "836": ["piane"], "841": ["piane", "acque"], "842": ["boschi"], "843": ["boschi", "acque", "piane"], "844": ["boschi"], "845": ["boschi"], "846": ["piane"], "851": ["piane", "acque"], "852": ["piane"], "853": ["boschi", "monti"], "854": ["piane", "acque"], "855": ["piane"], "856": ["monti"], "861": ["monti", "acque"], "862": ["monti", "acque"], "863": ["monti", "acque"], "864": ["monti"], "865": ["monti"]}
const SOLE208 := ["821", "822", "832", "824", "825", "835"]   # spazi Luce del Sole, invalicabili
const VOCI208 := {"801": 401, "811": 411, "831": 431, "861": 461, "842": 442, "823": 423, "804": 404, "854": 454, "865": 485, "826": 426, "846": 446}
const NOMI208 := {"801": "Altopiano Infranto", "811": "Albero Intatto", "831": "Insediamento Raso al Suolo", "861": "Sotterraneo", "842": "Accampamento Abbandonato", "823": "Città di Shimmerpass", "804": "Villaggio Infestato", "854": "Locanda della Via del Sale", "865": "Relitto", "826": "Villa Mezza Svanita", "846": "Rovine della Città Portuale"}
var LUOGHI208 := {}
const NOMI_TERRENI := {"piane": "Pianure", "acque": "Vie d'Acqua", "boschi": "Boschi", "monti": "Colline e Montagne"}
var LUOGHI203 := {}

## Spazio vicino in una delle sei direzioni (0 nord, 1 nord-est, 2 sud-est, 3 sud, 4 sud-ovest, 5 nord-ovest), "" se fuori dal Foglio.
func esagono(da: String, dir: int) -> String:
	var base := 800 if int(da) >= 800 else (500 if int(da) >= 500 else 120)
	var c := (int(da) - base) / 10
	var r := int(da) % 10
	var su := (c % 2 == 1) != (base == 500)
	match dir:
		0: r -= 1
		3: r += 1
		1, 5:
			c += 1 if dir == 1 else -1
			if su:
				r -= 1
		2, 4:
			c += 1 if dir == 2 else -1
			if not su:
				r += 1
	var k := str(base + 10 * c + r)
	return k if c >= 0 and r >= 1 and terreni(da).has(k) else ""

func terreni(spazio: String) -> Dictionary:
	return TERRENI208 if int(spazio) >= 800 else (TERRENI213 if int(spazio) >= 500 else TERRENI203)

## Il Foglio 8 ha due zone di Luce del Sole: gli spazi accanto espongono al Pericolo Ignoto.
func accanto_al_sole(da: String) -> bool:
	for d in 6:
		var c := (int(da) - 800) / 10
		var r := int(da) % 10
		var su := c % 2 == 1
		var v: Vector2i = [Vector2i(c, r - 1), Vector2i(c + 1, r - 1 if su else r), Vector2i(c + 1, r if su else r + 1), Vector2i(c, r + 1), Vector2i(c - 1, r if su else r + 1), Vector2i(c - 1, r - 1 if su else r)][d]
		if SOLE208.has(str(800 + 10 * v.x + v.y)):
			return true
	return false

func esagoni_vicini(da: String) -> Array:
	return range(6).map(func(d): return esagono(da, d)).filter(func(x): return x != "")

## SoL Fogli 5 e 4 affiancati, «Antico Dungeon» (scheda 205). Icona del fulmine = la voce si legge appena entrati.
## Le linee sottili sono confini normali, quelle dorate sono muri: si attraversano solo dove una voce apre un passaggio (s["varchi"]).
const LUOGHI205 := {
	"200": {"p": Vector2(0.9180, 0.2890), "v": 200, "fulmine": false, "s": ""},
	"205": {"p": Vector2(0.4138, 0.8984), "v": 205, "fulmine": true, "s": ""},
	"210": {"p": Vector2(0.4080, 0.5187), "v": 210, "fulmine": true, "s": ""},
	"220": {"p": Vector2(0.8320, 0.1856), "v": 220, "fulmine": true, "s": ""},
	"225": {"p": Vector2(0.2481, 0.8357), "v": 225, "fulmine": false, "s": ""},
	"230": {"p": Vector2(0.5933, 0.6579), "v": 230, "fulmine": true, "s": ""},
	"240": {"p": Vector2(0.8695, 0.4291), "v": 240, "fulmine": false, "s": ""},
	"245": {"p": Vector2(0.2818, 0.6847), "v": 245, "fulmine": true, "s": ""},
	"250": {"p": Vector2(0.3088, 0.1906), "v": 250, "fulmine": false, "s": ""},
	"255": {"p": Vector2(0.2887, 0.4670), "v": 255, "fulmine": false, "s": ""},
	"260": {"p": Vector2(0.7079, 0.1320), "v": 260, "fulmine": false, "s": ""},
	"265": {"p": Vector2(0.1931, 0.7115), "v": 265, "fulmine": false, "s": ""},
	"270": {"p": Vector2(0.1725, 0.1688), "v": 270, "fulmine": false, "s": ""},
	"280": {"p": Vector2(0.5685, 0.1637), "v": 280, "fulmine": false, "s": ""},
	"290": {"p": Vector2(0.0775, 0.3974), "v": 290, "fulmine": false, "s": ""},
	"300": {"p": Vector2(0.6466, 0.2671), "v": 300, "fulmine": false, "s": ""},
	"306": {"p": Vector2(0.0891, 0.6628), "v": 306, "fulmine": true, "s": ""},
	"310": {"p": Vector2(0.6508, 0.4182), "v": 310, "fulmine": false, "s": ""},
	"315": {"p": Vector2(0.7638, 0.6499), "v": 315, "fulmine": false, "s": ""},
	"320": {"p": Vector2(0.4144, 0.2642), "v": 320, "fulmine": false, "s": ""},
	"330": {"p": Vector2(0.6751, 0.8766), "v": 330, "fulmine": true, "s": ""},
	"340": {"p": Vector2(0.5458, 0.8685), "v": 340, "fulmine": false, "s": ""},
	"345": {"p": Vector2(0.8563, 0.5544), "v": 345, "fulmine": false, "s": ""},
}
const NOMI205 := {"200": "Ingresso", "205": "Grotta degli appunti", "210": "Scala, in alto", "220": "Passaggio delle trappole", "225": "Officina", "230": "Scala, al centro", "240": "Scala crollata", "245": "Campo di trappole", "250": "Salotto privato", "255": "Grotta nord", "260": "Vestibolo", "265": "Gabbie", "270": "Labirinto", "280": "Affreschi", "290": "Cunicoli", "300": "Cappella", "306": "Sala sigillata", "310": "Archivio", "315": "Laboratorio", "320": "Sala da pranzo", "330": "Fondo della scala", "340": "Biblioteca", "345": "Stanza delle leve"}
const ADIACENZE205 := [["200", "220"], ["200", "240"], ["220", "240"], ["220", "260"], ["220", "300"], ["260", "280"], ["260", "300"], ["280", "300"], ["280", "320"], ["300", "320"], ["320", "210"], ["210", "230"], ["230", "330"], ["340", "205"], ["205", "225"], ["205", "245"], ["245", "225"], ["245", "265"], ["265", "306"], ["250", "270"], ["270", "290"]]

## SoL Foglio 10, «Negoziati» (scheda 210). I Campi non sono spazi del Gruppo: servono solo per i segnalini.
const LUOGHI210 := {
	"Mastio": {"p": Vector2(0.584, 0.217), "v": 640, "s": ""}, "Corte": {"p": Vector2(0.734, 0.274), "v": 650, "s": ""}, "Cripta": {"p": Vector2(0.664, 0.362), "v": 660, "s": ""},
	"Giardino": {"p": Vector2(0.436, 0.422), "v": 670, "s": ""}, "Dintorni": {"p": Vector2(0.247, 0.443), "v": 680, "s": ""},
	"Campo di Confine": {"p": Vector2(0.877, 0.43), "v": 0, "s": ""}, "Campo di Mezzo": {"p": Vector2(0.549, 0.565), "v": 0, "s": ""},
	"Campo degli Scudi": {"p": Vector2(0.783, 0.565), "v": 0, "s": ""}, "Campo della Mente": {"p": Vector2(0.149, 0.68), "v": 0, "s": ""},
}
const SPAZI210 := ["Mastio", "Corte", "Cripta", "Giardino", "Dintorni"]
const FAZIONI210 := {"mezzo": "Terre di Mezzo", "confine": "Terre di Confine", "scudi": "Scudi della Luna", "mente": "Mente Sovrana"}

## SoL Foglio 13 «Sulle sue tracce»: esagoni 500 + 10 x colonna + riga; qui le colonne pari sono quelle spostate in alto.
const TERRENI213 := {
	"501": ["boschi", "acque"], "502": ["boschi", "acque"], "503": ["boschi", "piane"], "504": ["monti", "piane"], "505": ["piane"], "506": ["acque", "piane"],
	"511": ["piane"], "512": ["monti", "piane"], "513": ["monti"], "514": ["monti", "piane"], "515": ["piane"], "516": ["boschi", "acque"],
	"521": ["mare"], "522": ["piane"], "523": ["monti", "piane"], "524": ["boschi", "piane"], "525": ["piane"], "526": ["boschi", "piane"], "527": ["monti"],
	"531": ["mare"], "532": ["mare"], "533": ["mare"], "534": ["boschi"], "535": ["boschi", "acque"], "536": ["boschi", "acque"],
	"541": ["mare"], "542": ["mare"], "543": ["piane", "acque"], "544": ["boschi", "acque"], "545": ["boschi", "acque"], "546": ["piane"],
	"551": ["boschi", "piane"], "552": ["boschi"], "553": ["acque", "piane"], "554": ["monti", "boschi"], "555": ["piane", "acque"], "556": ["piane"],
	"561": ["boschi", "piane"], "562": ["boschi"], "563": ["boschi", "acque"], "564": ["monti"], "565": ["acque", "monti"], "566": ["piane"],
}
const NOMI213 := {"527": "Veilkeep", "543": "Nebuc", "563": "Monastero di Weeping Heart", "501": "Faywoods", "503": "Deadhills", "512": "Campi del Dolore", "513": "Fortezza dwergen", "523": "Borgo dei pescatori", "524": "Cittadella in rovina", "555": "Ponte in rovina"}
## Spazi con una voce propria che comincia con «Raggiungete»: negli altri vale il terreno.
const VOCI213 := ["501", "503", "506", "512", "513", "521", "523", "524", "527", "535", "543", "554", "555", "561", "563", "564"]
var LUOGHI213 := {}

## SoL Foglio 14 «Infiltrazione». Le guardie girano nell'ordine di GIRO214; quando passano dai Carri l'Allarme sale.
const LUOGHI214 := {
	"Scavi": {"p": Vector2(0.185, 0.20), "v": 796, "s": ""}, "Cucina da Campo": {"p": Vector2(0.49, 0.17), "v": 785, "s": ""}, "Sentiero": {"p": Vector2(0.868, 0.085), "v": 787, "s": ""},
	"Altare del Toro": {"p": Vector2(0.868, 0.38), "v": 790, "s": ""}, "Margine del Campo": {"p": Vector2(0.90, 0.83), "v": 0, "s": ""}, "Stalla": {"p": Vector2(0.505, 0.86), "v": 781, "s": ""},
	"Armeria": {"p": Vector2(0.15, 0.87), "v": 801, "s": ""}, "Carri": {"p": Vector2(0.135, 0.50), "v": 0, "s": ""}, "Grande Tenda": {"p": Vector2(0.517, 0.52), "v": 791, "s": ""},
}
const ADIACENZE214 := [["Scavi", "Cucina da Campo"], ["Cucina da Campo", "Sentiero"], ["Cucina da Campo", "Altare del Toro"], ["Altare del Toro", "Margine del Campo"], ["Margine del Campo", "Stalla"], ["Stalla", "Armeria"], ["Armeria", "Carri"], ["Carri", "Scavi"]]
const GIRO214 := ["Carri", "Scavi", "Cucina da Campo", "Altare del Toro", "Margine del Campo", "Stalla", "Armeria"]
const ROMBI214 := ["Scavi", "Cucina da Campo", "Altare del Toro", "Stalla", "Armeria"]

## SoL Fogli 15 e 16, il rituale visto da chi vuole fermarlo (colonna 0-12, riga 0-5). La Zona del Dracolich ha caselle fittizie:
## colonna 100-104 = i cinque cerchi (0 e 1 e 2 = spazi II, 3 e 4 = spazi I), colonna 105 = il Dracolich.
const FOGLIO215 := {
	"chiuse": [Vector2i(7, 0), Vector2i(5, 1), Vector2i(7, 3), Vector2i(7, 4), Vector2i(8, 4), Vector2i(6, 5), Vector2i(10, 1), Vector2i(11, 1), Vector2i(12, 1), Vector2i(10, 2), Vector2i(11, 2), Vector2i(12, 2), Vector2i(10, 3), Vector2i(11, 3), Vector2i(12, 3), Vector2i(10, 4), Vector2i(11, 4), Vector2i(12, 4), Vector2i(12, 5)],
	"bordi": [[Vector2i(1, 1), Vector2i(2, 1)], [Vector2i(1, 2), Vector2i(2, 2)], [Vector2i(1, 3), Vector2i(1, 4)], [Vector2i(3, 3), Vector2i(4, 3)], [Vector2i(2, 4), Vector2i(3, 4)], [Vector2i(6, 0), Vector2i(6, 1)]],
	"rosse": {Vector2i(2, 3): 2, Vector2i(6, 1): 4, Vector2i(8, 2): 2, Vector2i(8, 3): 2, Vector2i(10, 0): 6},
	"cerchi": [Vector2i(5, 5), Vector2i(1, 2), Vector2i(11, 5), Vector2i(2, 0), Vector2i(5, 0), Vector2i(9, 2)],
	"altari": [Vector2i(0, 0), Vector2i(4, 2), Vector2i(8, 5)],
	"passaggio": [Vector2i(9, 4), Vector2i(9, 3), Vector2i(9, 5)],
	"rombi": [Vector2i(7, 2), Vector2i(7, 5), Vector2i(4, 1), Vector2i(1, 0)],
	"triangoli": [Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4), Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)],
	"accanto": [Vector2i(9, 1), Vector2i(9, 2), Vector2i(9, 3), Vector2i(9, 4), Vector2i(10, 0), Vector2i(11, 0), Vector2i(12, 0), Vector2i(10, 5), Vector2i(11, 5)],
	"zona": [Vector2(0.7366, 0.3360), Vector2(0.7302, 0.5018), Vector2(0.7366, 0.6712), Vector2(0.7996, 0.4144), Vector2(0.7996, 0.5829), Vector2(0.9235, 0.5)],
}
## SoL Fogli 17 e 18, lo stesso rituale visto da chi lo difende (colonna 0-13, riga 0-5).
const FOGLIO217 := {
	"chiuse": [Vector2i(0, 0), Vector2i(4, 2), Vector2i(3, 4), Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 0), Vector2i(8, 2), Vector2i(8, 4), Vector2i(9, 4), Vector2i(8, 5), Vector2i(13, 0),
		Vector2i(11, 1), Vector2i(12, 1), Vector2i(13, 1), Vector2i(11, 2), Vector2i(12, 2), Vector2i(13, 2), Vector2i(11, 3), Vector2i(12, 3), Vector2i(13, 3), Vector2i(11, 4), Vector2i(12, 4), Vector2i(13, 4), Vector2i(13, 5)],
	"bordi": [[Vector2i(1, 1), Vector2i(2, 1)], [Vector2i(1, 2), Vector2i(2, 2)], [Vector2i(0, 3), Vector2i(0, 4)]],
	"rosse": {Vector2i(2, 1): 1, Vector2i(5, 1): 2, Vector2i(1, 3): 2, Vector2i(8, 3): 3, Vector2i(10, 4): 2},
	"terrore": [Vector2i(8, 3), Vector2i(10, 4)],
	"altari": [Vector2i(0, 0), Vector2i(4, 2), Vector2i(6, 5)],
	"rombi": [Vector2i(0, 2), Vector2i(4, 5), Vector2i(6, 0), Vector2i(3, 0), Vector2i(6, 3)],
	"mago": Vector2i(9, 5), "druido": Vector2i(9, 1), "infermeria": Vector2i(13, 0), "gruppo": Vector2i(1, 5),
	"accanto": [Vector2i(10, 1), Vector2i(10, 2), Vector2i(10, 3), Vector2i(10, 4), Vector2i(11, 0), Vector2i(12, 0), Vector2i(11, 5), Vector2i(12, 5)],
	"zona": [Vector2(0.7546, 0.4144), Vector2(0.7487, 0.5624), Vector2(0.7546, 0.7104), Vector2(0.8133, 0.4856), Vector2(0.8133, 0.6344), Vector2(0.9279, 0.5624)],
}

## SoL Fogli 11 e 12 affiancati, «Veilkeep sotto assedio» (colonna 0-16, riga 0-7). Cerchi 1-5 = mura (bersagli della Catapulta; il 3 è una roccia
## che la Catapulta può abbattere), pentagoni 1-4 = arrivo dei Nemici, rombi = attorno alla Cripta, triangoli = barricate, colonna 7 = Linea della Polarità.
const FOGLIO211 := {
	"chiuse": [Vector2i(0, 3), Vector2i(0, 4), Vector2i(1, 2), Vector2i(1, 3), Vector2i(1, 6), Vector2i(1, 7), Vector2i(6, 2), Vector2i(9, 0),
		Vector2i(12, 2), Vector2i(13, 2), Vector2i(11, 3), Vector2i(12, 3), Vector2i(13, 3), Vector2i(14, 3), Vector2i(11, 4), Vector2i(12, 4), Vector2i(13, 4), Vector2i(14, 4), Vector2i(12, 5), Vector2i(13, 5),
		Vector2i(15, 6), Vector2i(15, 7)],
	"cripta": [Vector2i(12, 2), Vector2i(13, 2), Vector2i(11, 3), Vector2i(14, 3), Vector2i(11, 4), Vector2i(14, 4), Vector2i(12, 5), Vector2i(13, 5)],
	"bordi": [[Vector2i(4, 0), Vector2i(5, 0)], [Vector2i(4, 1), Vector2i(5, 1)], [Vector2i(5, 1), Vector2i(5, 2)],
		[Vector2i(4, 6), Vector2i(5, 6)], [Vector2i(4, 7), Vector2i(5, 7)], [Vector2i(5, 5), Vector2i(5, 6)], [Vector2i(6, 5), Vector2i(6, 6)], [Vector2i(7, 5), Vector2i(7, 6)], [Vector2i(8, 5), Vector2i(8, 6)],
		[Vector2i(16, 0), Vector2i(16, 1)]],
	"rosse": [Vector2i(2, 3), Vector2i(6, 0), Vector2i(6, 1), Vector2i(9, 5), Vector2i(10, 5), Vector2i(15, 0), Vector2i(16, 2), Vector2i(16, 6)],
	"cerchi": [Vector2i(5, 0), Vector2i(5, 1), Vector2i(6, 2), Vector2i(5, 6), Vector2i(5, 7)],
	"pentagoni": [Vector2i(1, 1), Vector2i(3, 3), Vector2i(0, 6), Vector2i(3, 5)],
	"rombi": [Vector2i(15, 3), Vector2i(15, 4), Vector2i(15, 5), Vector2i(14, 5), Vector2i(12, 6), Vector2i(13, 6), Vector2i(14, 6)],
	"triangoli": [Vector2i(4, 5), Vector2i(8, 7), Vector2i(11, 1)],
	"imboscate": [Vector2i(6, 3), Vector2i(6, 4), Vector2i(6, 5)],
	"cunicoli": [Vector2i(0, 7), Vector2i(16, 0)],
}

var LUOGHI201 := {}
var ADIACENZE201 := []
var copione_sol := {}
var ADIACENZE104 := []
var LUOGHI106 := {}
var ADIACENZE106 := []

const COLORI := [Color("3f8fd6"), Color("c9503c"), Color("4fa862"), Color("c9a53c"), Color("9a62c9")]

## Personaggi pregenerati (Manuale, capitolo 8).
const PERSONAGGI := [
	{"nome": "Yerael", "stirpe": "Alf", "prof": "Scudo di Luna", "origine": "Accademia Arcana",
		"att": {"FOR": 1, "AGI": 2, "INT": 3, "CAR": 3}, "mob": 6, "div": 4, "pf": 6, "brill": 1,
		"chiavi": ["Alf", "Antico", "Sotterraneo", "Scudo di Luna", "Magia da Battaglia", "Comando", "Arte della Guerra", "Arcano", "Cittadino", "Indagine"],
		"carte": ["B00", "B03", "B04", "B08", "B10", "B15"], "oggetti": ["Libro degli Incantesimi", "Amuleto Benedetto"]},
	{"nome": "Borvik", "stirpe": "Dwerg", "prof": "Barbaro", "origine": "Cittadino delle Terre di Mezzo",
		"att": {"FOR": 4, "AGI": 2, "INT": 2, "CAR": 1}, "mob": 4, "div": 4, "pf": 8, "brill": 3,
		"chiavi": ["Dwerg", "Piccolo", "Sotterraneo", "Barbaro", "Atletica", "Mischia", "Distanza", "Arte", "Cittadino", "Terre di Mezzo"],
		"carte": ["B00", "B02", "B04", "B07", "B12", "B15"], "oggetti": ["Fischietto della Morte", "Poulaine Eleganti"]},
	{"nome": "Kaida", "stirpe": "Umano", "prof": "Cacciatore", "origine": "Vagabonda",
		"att": {"FOR": 2, "AGI": 3, "INT": 2, "CAR": 2}, "mob": 6, "div": 4, "pf": 6, "brill": 1,
		"chiavi": ["Umano", "Cacciatore", "Distanza", "Natura", "Vigilanza", "Rurale", "Furtività", "Selvaggio", "Orientamento"],
		"carte": ["B00", "B01", "B04", "B07", "B10", "B15"], "oggetti": ["Stivali Affidabili", "Campanella di Preghiera"]},
	{"nome": "Oruhn", "stirpe": "Bolgrim", "prof": "Druido", "origine": "Orfanotrofio",
		"att": {"FOR": 3, "AGI": 1, "INT": 2, "CAR": 2}, "mob": 6, "div": 6, "pf": 8, "brill": 1,
		"chiavi": ["Bolgrim", "Grande", "Selvaggio", "Druido", "Magia da Battaglia", "Natura", "Sopravvivenza", "Clero", "Sapere", "Rurale"],
		"carte": ["B00", "B02", "B06", "B07", "B10", "B15"], "oggetti": ["Pietra di Nivar", "Pendente della Luna"]},
	{"nome": "Malah", "stirpe": "Blank", "prof": "Mago", "origine": "Aristocratica delle Terre di Mezzo",
		"att": {"FOR": 2, "AGI": 2, "INT": 3, "CAR": 2}, "mob": 6, "div": 6, "pf": 6, "brill": 2,
		"chiavi": ["Blank", "Grande", "Mago", "Arcano", "Magia da Battaglia", "Magia di Supporto", "Diplomazia", "Terre di Mezzo", "Nobile"],
		"carte": ["B00", "B01", "B06", "B07", "B10", "B15"], "oggetti": ["Cimelio di Famiglia", "Globo"]},
]

## Carte Azione di base. tipo: att = attacco, dif = reazione difensiva, sup = reazione di supporto, com = Comando.
const CARTE := {
	## sole e luna: icone di bersaglio sul lato chiaro e sul lato scuro (i Nemici scelgono chi ne mostra di più).
	"B00": {"nome": "Colpo", "tipo": "att", "att": "FOR", "arma": "mischia", "sole": [1, 2]},
	"B14": {"nome": "Colpo Possente", "tipo": "att", "att": "FOR", "arma": "mischia", "piu": 1, "ignora": true, "sole": [1, 2]},
	"B15": {"nome": "Tiro", "tipo": "att", "att": "AGI", "arma": "distanza", "luna": [1, 2]},
	"B16": {"nome": "Tiro Possente", "tipo": "att", "att": "AGI", "att2": "FOR", "arma": "distanza", "piu": 2, "luna": [1, 2]},
	"B01": {"nome": "Resistenza", "tipo": "dif", "att": "FOR", "modo": "successi", "piu": 0, "sole": [2, 0]},
	"B02": {"nome": "Resistenza Eccezionale", "tipo": "dif", "att": "FOR", "modo": "successi", "piu": 1, "sole": [2, 0]},
	"B03": {"nome": "Resistenza Limitata", "tipo": "dif", "att": "FOR", "modo": "soglia", "soglia": 1, "previene": 1, "sole": [2, 0]},
	"B04": {"nome": "Schivata", "tipo": "dif", "att": "AGI", "modo": "soglia", "soglia": 1, "previene": 3, "armatura": true, "luna": [2, 0]},
	"B05": {"nome": "Schivata Agile", "tipo": "dif", "att": "AGI", "modo": "soglia", "soglia": 1, "previene": 5, "armatura": true, "luna": [2, 0]},
	"B06": {"nome": "Schivata Goffa", "tipo": "dif", "att": "AGI", "modo": "soglia", "soglia": 2, "previene": 3, "armatura": true, "luna": [2, 0]},
	"B07": {"nome": "Intuito in Combattimento", "tipo": "sup", "dadi": 1},
	"B08": {"nome": "Intuito Cruciale", "tipo": "sup", "dadi": 2},
	"B09": {"nome": "Intuito Minore", "tipo": "sup", "dadi": 1, "solo_reazioni": true},
	"B10": {"sole": [0, 1], "luna": [0, 1], "nome": "Comando", "tipo": "com", "raggio": 4},
	"B11": {"sole": [0, 1], "luna": [0, 1], "nome": "Comando Ispiratore", "tipo": "com", "raggio": 99},
	"B12": {"sole": [0, 1], "luna": [0, 1], "nome": "Comando Pietoso", "tipo": "com", "raggio": 1},
}

## Scheda 1, l'inseguimento: posizione di ogni spazio sull'immagine (frazioni di larghezza e altezza), simbolo e spazi adiacenti.
const LUOGHI := {
	"Casa della Guarigione": {"p": Vector2(0.13, 0.27), "s": ""},
	"Torre Campanaria": {"p": Vector2(0.35, 0.25), "s": ""},
	"Recinti del Bestiame": {"p": Vector2(0.455, 0.27), "s": ""},
	"Tetti": {"p": Vector2(0.605, 0.275), "s": "t"},
	"Mura": {"p": Vector2(0.91, 0.33), "s": "t"},
	"Vicoli Bui": {"p": Vector2(0.20, 0.47), "s": ""},
	"Via Maestra": {"p": Vector2(0.395, 0.41), "s": "c"},
	"Banchi del Mercato": {"p": Vector2(0.54, 0.41), "s": "t"},
	"Piazza": {"p": Vector2(0.635, 0.455), "s": "c"},
	"Stalle": {"p": Vector2(0.815, 0.41), "s": "c"},
	"Crocevia": {"p": Vector2(0.53, 0.545), "s": "c"},
	"Fiume": {"p": Vector2(0.26, 0.61), "s": "t"},
	"Ponte": {"p": Vector2(0.345, 0.665), "s": "t"},
	"Casa del Dazio": {"p": Vector2(0.54, 0.64), "s": "t"},
	"Porta della Città": {"p": Vector2(0.885, 0.575), "s": "tc"},
}
const ADIACENZE := [
	["Casa della Guarigione", "Recinti del Bestiame"], ["Casa della Guarigione", "Vicoli Bui"], ["Casa della Guarigione", "Torre Campanaria"],
	["Torre Campanaria", "Recinti del Bestiame"],
	["Recinti del Bestiame", "Tetti"], ["Recinti del Bestiame", "Banchi del Mercato"], ["Recinti del Bestiame", "Via Maestra"],
	["Vicoli Bui", "Via Maestra"], ["Vicoli Bui", "Fiume"], ["Via Maestra", "Banchi del Mercato"], ["Via Maestra", "Crocevia"],
	["Banchi del Mercato", "Tetti"], ["Banchi del Mercato", "Piazza"], ["Tetti", "Mura"], ["Tetti", "Stalle"],
	["Piazza", "Crocevia"], ["Piazza", "Stalle"], ["Piazza", "Casa del Dazio"], ["Crocevia", "Fiume"], ["Crocevia", "Ponte"],
	["Crocevia", "Casa del Dazio"], ["Fiume", "Ponte"], ["Ponte", "Casa del Dazio"], ["Casa del Dazio", "Porta della Città"],
	["Stalle", "Porta della Città"], ["Stalle", "Mura"], ["Mura", "Porta della Città"],
]
const PORTA := "Porta della Città"

## Scheda 2, il combattimento: griglia 6x6 (colonna, riga) con origine in alto a sinistra.
const GRIGLIA := {"x0": 0.264, "x1": 0.822, "y0": 0.212, "y1": 0.767, "n": 6}
const CHIUSE := [Vector2i(1, 3), Vector2i(1, 4), Vector2i(4, 3)]
const CELLA_ASSASSINO := Vector2i(2, 0)
const CELLE_MELMOSI := [Vector2i(2, 1), Vector2i(5, 3), Vector2i(3, 1), Vector2i(1, 2), Vector2i(5, 2), Vector2i(5, 1)]
const CELLE_GRUPPO := [Vector2i(2, 3), Vector2i(3, 3), Vector2i(3, 4), Vector2i(4, 4), Vector2i(1, 5), Vector2i(2, 5)]

## Effetti del Terrore: al quarto segnalino, D12 (+4 per ogni Trauma).
const TERRORE := [
	{"fino": 2, "cura": 2, "pf": -3, "t": "perde 3 PF"},
	{"fino": 4, "cura": 2, "brill": -2, "t": "perde 2 brill"},
	{"fino": 6, "cura": 3, "t": "una carta Azione finisce nella Sacca", "carta": 1},
	{"fino": 8, "cura": 3, "fato": -2, "t": "perde 2 Fato"},
	{"fino": 12, "cura": 4, "trauma": 1, "t": "subisce un Trauma"},
	{"fino": 14, "cura": 3, "pf": -6, "t": "perde 6 PF"},
	{"fino": 16, "cura": 4, "t": "un Oggetto finisce nella Sacca"},
	{"fino": 18, "cura": 4, "t": "due carte Azione finiscono nella Sacca", "carta": 2},
	{"fino": 20, "cura": 4, "trauma": 1, "fato": -99, "t": "subisce un Trauma e perde tutto il Fato"},
	{"fino": 999, "cura": 0, "morte": 1, "t": "muore"},
]
const OGGETTI_CASUALI := ["Catena con Ancora", "Incensiere", "Garrota", "Scudo Imperiale", "Incenso", "Lanterna", "Pomo Portafortuna", "Liuto", "Guanti da Ladro", "Pugnale da Lancio", "Rete Piombata"]

## Foglio 3, «Viaggio verso Whitewell»: posizione, voce da leggere con Esplora, simbolo (t triangolo, c cerchio).
const LUOGHI3 := {
	"Nightbloom Crossing": {"p": Vector2(0.097, 0.70), "v": 160, "s": ""},
	"Borgo Abbandonato": {"p": Vector2(0.087, 0.42), "v": 175, "s": ""},
	"Villa in Rovina": {"p": Vector2(0.164, 0.31), "v": 185, "s": ""},
	"Villaggio sul Lago": {"p": Vector2(0.384, 0.325), "v": 220, "s": ""},
	"Campo ai Piedi dei Monti": {"p": Vector2(0.384, 0.635), "v": 165, "s": ""},
	"Passo della Montagna": {"p": Vector2(0.364, 0.86), "v": 170, "s": ""},
	"Terre dei Bolgrim": {"p": Vector2(0.533, 0.705), "v": 190, "s": ""},
	"Bear Peak": {"p": Vector2(0.63, 0.585), "v": 180, "s": "c"},
	"Crocevia": {"p": Vector2(0.591, 0.415), "v": 225, "s": "t"},
	"Alto Fiume": {"p": Vector2(0.579, 0.262), "v": 240, "s": ""},
	"Basso Fiume": {"p": Vector2(0.676, 0.14), "v": 245, "s": ""},
	"Whitewell": {"p": Vector2(0.824, 0.14), "v": 130, "s": ""},
	"Locanda Nuova": {"p": Vector2(0.791, 0.33), "v": 230, "s": "t"},
	"Locanda Decadente": {"p": Vector2(0.868, 0.505), "v": 215, "s": "c"},
	"Vecchia Strada": {"p": Vector2(0.763, 0.71), "v": 195, "s": ""},
}
## Collegamenti letti dall'immagine del Foglio: i confini sottili collegano, le linee dorate spesse no.
const ADIACENZE3 := [
	["Nightbloom Crossing", "Borgo Abbandonato"], ["Nightbloom Crossing", "Campo ai Piedi dei Monti"], ["Nightbloom Crossing", "Passo della Montagna"],
	["Borgo Abbandonato", "Villa in Rovina"], ["Borgo Abbandonato", "Campo ai Piedi dei Monti"], ["Villa in Rovina", "Villaggio sul Lago"],
	["Villaggio sul Lago", "Alto Fiume"], ["Villaggio sul Lago", "Crocevia"], ["Campo ai Piedi dei Monti", "Passo della Montagna"],
	["Campo ai Piedi dei Monti", "Bear Peak"], ["Passo della Montagna", "Terre dei Bolgrim"], ["Terre dei Bolgrim", "Bear Peak"],
	["Terre dei Bolgrim", "Vecchia Strada"], ["Bear Peak", "Crocevia"], ["Bear Peak", "Locanda Decadente"], ["Crocevia", "Alto Fiume"],
	["Crocevia", "Locanda Nuova"], ["Alto Fiume", "Basso Fiume"], ["Alto Fiume", "Locanda Nuova"], ["Basso Fiume", "Whitewell"],
	["Locanda Nuova", "Whitewell"], ["Locanda Nuova", "Locanda Decadente"], ["Locanda Decadente", "Vecchia Strada"],
]

## Foglio 5, «Città di Whitewell»: gli spazi formano un anello; «v» è la voce che si legge con Esplora (0: nessuna).
const LUOGHI5 := {
	"Villa di Cazad": {"p": Vector2(0.593, 0.24), "v": 0, "s": ""},
	"Area di Raduno": {"p": Vector2(0.69, 0.32), "v": 350, "s": ""},
	"Piazza": {"p": Vector2(0.78, 0.53), "v": 450, "s": ""},
	"Manicomio di Dimrot": {"p": Vector2(0.525, 0.69), "v": 500, "s": ""},
	"Distretto Squallido": {"p": Vector2(0.267, 0.66), "v": 600, "s": ""},
	"Magazzini": {"p": Vector2(0.125, 0.52), "v": 550, "s": ""},
	"Distretto degli Artigiani": {"p": Vector2(0.19, 0.32), "v": 400, "s": ""},
	"Mercato": {"p": Vector2(0.38, 0.256), "v": 300, "s": ""},
}
const ADIACENZE5 := [
	["Villa di Cazad", "Area di Raduno"], ["Area di Raduno", "Piazza"], ["Piazza", "Manicomio di Dimrot"], ["Manicomio di Dimrot", "Distretto Squallido"],
	["Distretto Squallido", "Magazzini"], ["Magazzini", "Distretto degli Artigiani"], ["Distretto degli Artigiani", "Mercato"], ["Mercato", "Villa di Cazad"],
]
const ORE := ["Mattina", "Mezzogiorno", "Pomeriggio", "Sera", "Notte", "Alba", "Mattina (il giorno dopo)"]
## Foglio 8, «Sotterranei»: dodici spazi, ognuno con la voce da leggere quando ci si entra.
const LUOGHI8 := {
	"A": {"p": Vector2(0.70, 0.17), "v": 650, "s": ""}, "B": {"p": Vector2(0.53, 0.17), "v": 655, "s": ""},
	"C": {"p": Vector2(0.36, 0.17), "v": 655, "s": ""}, "D": {"p": Vector2(0.19, 0.17), "v": 655, "s": ""},
	"E": {"p": Vector2(0.70, 0.35), "v": 670, "s": ""}, "F": {"p": Vector2(0.53, 0.35), "v": 652, "s": ""},
	"G": {"p": Vector2(0.36, 0.35), "v": 675, "s": ""}, "H": {"p": Vector2(0.19, 0.35), "v": 685, "s": ""},
	"I": {"p": Vector2(0.55, 0.55), "v": 696, "s": ""}, "J": {"p": Vector2(0.36, 0.55), "v": 692, "s": ""},
	"K": {"p": Vector2(0.65, 0.76), "v": 725, "s": ""}, "L": {"p": Vector2(0.30, 0.76), "v": 720, "s": ""},
}
const ADIACENZE8 := [
	["A", "B"], ["B", "C"], ["C", "D"], ["D", "H"], ["C", "G"], ["B", "F"], ["A", "E"], ["H", "G"], ["G", "F"], ["F", "E"],
	["G", "J"], ["F", "I"], ["J", "I"], ["J", "L"], ["I", "K"], ["L", "K"],
]

## Foglio 11, «Città di Whitewell» (in rivolta). "v" = voce; "pericolo" = spazio con il cerchio (può ospitare il modello Pericolo); adiacenze dedotte dalla mappa.
const LUOGHI11 := {
	"Distretto dei Templi": {"p": Vector2(0.274, 0.199), "v": 490, "s": "Nivar, Benedetto"},
	"Mercato": {"p": Vector2(0.409, 0.238), "v": 510, "s": ""},
	"Grande Biblioteca": {"p": Vector2(0.616, 0.178), "v": 545, "s": "Sapienza"},
	"Villa di Cazad": {"p": Vector2(0.543, 0.267), "v": 530, "s": ""},
	"Area di Raduno": {"p": Vector2(0.644, 0.308), "v": 340, "s": ""},
	"Quartiere Centrale": {"p": Vector2(0.862, 0.413), "v": 370, "s": "Fuoco", "pericolo": true},
	"Piazza": {"p": Vector2(0.688, 0.439), "v": 390, "s": "", "pericolo": true},
	"Distretto degli Artigiani": {"p": Vector2(0.295, 0.308), "v": 480, "s": ""},
	"Magazzini": {"p": Vector2(0.256, 0.439), "v": 460, "s": "", "pericolo": true},
	"Zona Industriale": {"p": Vector2(0.106, 0.468), "v": 470, "s": "", "pericolo": true},
	"Distretto Squallido": {"p": Vector2(0.347, 0.533), "v": 430, "s": "Oscurita", "pericolo": true},
	"Manicomio di Dimrot": {"p": Vector2(0.512, 0.575), "v": 420, "s": "", "pericolo": true},
	"Terrazze di Fango": {"p": Vector2(0.406, 0.661), "v": 410, "s": "", "pericolo": true},
}
const ADIACENZE11 := [
	["Distretto dei Templi", "Mercato"], ["Distretto dei Templi", "Distretto degli Artigiani"], ["Mercato", "Villa di Cazad"], ["Mercato", "Distretto degli Artigiani"],
	["Villa di Cazad", "Grande Biblioteca"], ["Villa di Cazad", "Area di Raduno"], ["Grande Biblioteca", "Area di Raduno"], ["Area di Raduno", "Quartiere Centrale"],
	["Area di Raduno", "Piazza"], ["Piazza", "Quartiere Centrale"], ["Piazza", "Manicomio di Dimrot"], ["Manicomio di Dimrot", "Terrazze di Fango"],
	["Manicomio di Dimrot", "Distretto Squallido"], ["Distretto Squallido", "Terrazze di Fango"], ["Distretto Squallido", "Magazzini"], ["Distretto Squallido", "Zona Industriale"],
	["Magazzini", "Zona Industriale"], ["Magazzini", "Distretto degli Artigiani"], ["Quartiere Centrale", "Terrazze di Fango"],
]

## Griglie dei Fogli di combattimento.
const LUOGHI12 := {
	"Atrio": {"p": Vector2(0.41, 0.67), "v": 877, "s": ""},
	"Cucina": {"p": Vector2(0.20, 0.67), "v": 897, "s": ""},
	"Sala del Banchetto": {"p": Vector2(0.18, 0.42), "v": 902, "s": ""},
	"Sala da Ballo": {"p": Vector2(0.41, 0.42), "v": 912, "s": ""},
	"Salotto": {"p": Vector2(0.635, 0.42), "v": 922, "s": ""},
	"Biblioteca": {"p": Vector2(0.62, 0.67), "v": 937, "s": ""},
	"Terrazza": {"p": Vector2(0.41, 0.16), "v": 947, "s": ""},
}
const ADIACENZE12 := [
	["Atrio", "Cucina"], ["Atrio", "Biblioteca"], ["Atrio", "Sala da Ballo"],
	["Cucina", "Sala del Banchetto"], ["Biblioteca", "Salotto"],
	["Sala del Banchetto", "Sala da Ballo"], ["Sala da Ballo", "Salotto"], ["Sala da Ballo", "Terrazza"],
]

## Foglio 14, «Il Palazzo che Crolla». Posizioni come frazione dell'immagine (1600 x 1585).
const LUOGHI14 := {
	"Dispensa": {"p": Vector2(0.10, 0.107), "v": 0, "s": ""},
	"Cortile": {"p": Vector2(0.094, 0.284), "v": 0, "s": ""},
	"Cucina": {"p": Vector2(0.30, 0.183), "v": 0, "s": ""},
	"Giardino anteriore": {"p": Vector2(0.094, 0.46), "v": 0, "s": ""},
	"Corridoio": {"p": Vector2(0.31, 0.353), "v": 0, "s": ""},
	"Infermeria": {"p": Vector2(0.31, 0.46), "v": 331, "s": ""},
	"Ufficio": {"p": Vector2(0.30, 0.612), "v": 0, "s": ""},
	"Giardino": {"p": Vector2(0.094, 0.63), "v": 0, "s": ""},
	"Studio dell'Arcimago": {"p": Vector2(0.48, 0.164), "v": 320, "s": ""},
	"Studio est": {"p": Vector2(0.60, 0.164), "v": 0, "s": ""},
	"Salone NO": {"p": Vector2(0.48, 0.341), "v": 0, "s": ""},
	"Salone NE": {"p": Vector2(0.60, 0.341), "v": 0, "s": ""},
	"Salone SO": {"p": Vector2(0.48, 0.46), "v": 0, "s": ""},
	"Salone SE": {"p": Vector2(0.60, 0.46), "v": 0, "s": ""},
	"Sala delle Guardie": {"p": Vector2(0.50, 0.606), "v": 325, "s": ""},
	"Guardie est": {"p": Vector2(0.612, 0.63), "v": 0, "s": ""},
	"Sala da Ballo N": {"p": Vector2(0.83, 0.246), "v": 0, "s": ""},
	"Sala da Ballo": {"p": Vector2(0.78, 0.404), "v": 0, "s": ""},
	"Sala da Ballo S": {"p": Vector2(0.83, 0.543), "v": 0, "s": ""},
	"Balcone": {"p": Vector2(0.925, 0.404), "v": 0, "s": ""},
}
## Bordi aperti (senza linea tratteggiata).
const ADIACENZE14 := [
	["Dispensa", "Cucina"], ["Cucina", "Corridoio"], ["Cucina", "Studio dell'Arcimago"], ["Giardino anteriore", "Infermeria"], ["Giardino anteriore", "Ufficio"],
	["Corridoio", "Salone NO"], ["Infermeria", "Salone SO"], ["Studio dell'Arcimago", "Studio est"],
	["Salone NO", "Salone NE"], ["Salone NO", "Salone SO"], ["Salone NE", "Salone SE"], ["Salone SO", "Salone SE"],
	["Salone SO", "Sala delle Guardie"], ["Salone SE", "Sala delle Guardie"], ["Salone SE", "Guardie est"], ["Sala delle Guardie", "Guardie est"],
	["Sala da Ballo N", "Sala da Ballo"], ["Sala da Ballo", "Sala da Ballo S"], ["Sala da Ballo N", "Balcone"], ["Sala da Ballo", "Balcone"], ["Sala da Ballo S", "Balcone"],
]
## Bordi tratteggiati: [spazio, spazio, voce]. Si attraversano solo con un segnalino Spazio Vuoto sulla linea.
const BORDI14 := [
	["Dispensa", "Cortile", 266], ["Cortile", "Giardino anteriore", 268], ["Corridoio", "Infermeria", 273], ["Giardino", "Ufficio", 264],
	["Ufficio", "Sala delle Guardie", 275], ["Studio est", "Sala da Ballo N", 257], ["Salone SE", "Sala da Ballo", 259], ["Guardie est", "Sala da Ballo S", 262],
]

const GRIGLIE := {
	2: {"x0": 0.264, "x1": 0.822, "y0": 0.212, "y1": 0.767, "nx": 6, "ny": 6},
	4: {"x0": 0.2109, "x1": 0.962, "y0": 0.168, "y1": 0.822, "nx": 8, "ny": 7},
	7: {"x0": 0.1916, "x1": 0.8441, "y0": 0.2381, "y1": 0.7039, "nx": 7, "ny": 5},
	10: {"x0": 0.048, "x1": 0.948, "y0": 0.1283, "y1": 0.928, "nx": 9, "ny": 8},
	13: {"x0": 0.0699, "x1": 0.8463, "y0": 0.0619, "y1": 0.9327, "nx": 16, "ny": 9},
	15: {"x0": 0.23, "x1": 0.87, "y0": 0.165, "y1": 0.7205, "nx": 7, "ny": 6},
	6: {"x0": 0.1838, "x1": 0.9296, "y0": 0.1190, "y1": 0.7712, "nx": 8, "ny": 7},
	107: {"x0": 0.0155, "x1": 0.6651, "y0": 0.0889, "y1": 0.7292, "nx": 7, "ny": 7},
	108: {"x0": 0.165, "x1": 0.807, "y0": 0.0828, "y1": 0.731, "nx": 7, "ny": 7},
	105: {"x0": 0.1501, "x1": 0.9746, "y0": 0.1281, "y1": 0.7736, "nx": 9, "ny": 7},
	116: {"x0": 0.08353, "x1": 0.89927, "y0": 0.1281, "y1": 0.7736, "nx": 16, "ny": 7},
	202: {"x0": 0.152, "x1": 0.797, "y0": 0.0573, "y1": 0.695, "nx": 7, "ny": 7},
	215: {"x0": 0.0131, "x1": 0.8336, "y0": 0.0243, "y1": 0.9775, "nx": 13, "ny": 6},
	217: {"x0": 0.0252, "x1": 0.8434, "y0": 0.1304, "y1": 0.9736, "nx": 14, "ny": 6},
	211: {"x0": 0.06976, "x1": 0.97156, "y0": 0.04516, "y1": 0.95484, "nx": 17, "ny": 8},
	209: {"x0": 0.1511, "x1": 0.8882, "y0": 0.0709, "y1": 0.7086, "nx": 8, "ny": 7},
	206: {"x0": 0.2029, "x1": 0.852, "y0": 0.073, "y1": 0.7112, "nx": 7, "ny": 7},
	207: {"x0": 0.146, "x1": 0.7914, "y0": 0.0756, "y1": 0.7138, "nx": 7, "ny": 7},
	103: {"x0": 0.1527, "x1": 0.8877, "y0": 0.0915, "y1": 0.8258, "nx": 8, "ny": 8},
}
## AoH Foglio 3, «Scontro nella Caverna» (colonna, riga). Triangoli 1-6 = tane dei Piccoli Scavatori; cerchi puntati = fonti di rumore
## (la Femmina non vi entra); rombi = partenza della Femmina; cerchio 1 = partenza del Gruppo (entro 1 casella); caselle rosse = danni.
## AoH Foglio 8, «Nascondiglio» (colonna, riga). Cerchi 1-6 = rinforzi degli Sgherri, pentagoni 1-5 = Infetti, rombi 1-2 = Élite,
## triangoli = partenza del Gruppo. Bordo Entresol fra le colonne 4 e 5 (righe 1-5). Casella rossa = 2 danni.
const FOGLIO108 := {
	"chiuse": [Vector2i(3, 3), Vector2i(0, 4)],
	"cerchi": [Vector2i(3, 1), Vector2i(2, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 3), Vector2i(1, 4)],
	"pentagoni": [Vector2i(6, 5), Vector2i(5, 4), Vector2i(6, 4), Vector2i(5, 5), Vector2i(5, 3)],
	"rombi": [Vector2i(0, 3), Vector2i(5, 1)],
	"triangoli": [Vector2i(4, 3), Vector2i(2, 4), Vector2i(3, 4), Vector2i(4, 4), Vector2i(3, 5), Vector2i(4, 5)],
	"pericoli": [Vector2i(2, 5)],
}

## AoH Foglio 7, «Nido dei Faderay» (colonna, riga). Rombi = piattaforme (si salta sul dorso da lì), cerchi = dove atterra il Faderay,
## casa = partenza del Faderay, triangoli = partenza del Gruppo. I bordi sono invalicabili a piedi.
const FOGLIO107 := {
	"pericoli": {Vector2i(3, 0): 1, Vector2i(5, 1): 3, Vector2i(0, 2): 3, Vector2i(2, 3): 2, Vector2i(3, 3): 2, Vector2i(5, 3): 1, Vector2i(6, 4): 1, Vector2i(0, 5): 2, Vector2i(3, 6): 2, Vector2i(4, 6): 3},
	"rombi": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(6, 5), Vector2i(5, 6), Vector2i(6, 6)],
	"cerchi": [Vector2i(2, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(5, 5)],
	"casa": Vector2i(6, 0),
	"triangoli": [Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5), Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6)],
	"bordi": [[Vector2i(1, 0), Vector2i(2, 0)], [Vector2i(1, 0), Vector2i(1, 1)], [Vector2i(0, 1), Vector2i(1, 1)], [Vector2i(0, 1), Vector2i(0, 2)], [Vector2i(5, 5), Vector2i(6, 5)], [Vector2i(5, 5), Vector2i(5, 6)]],
	"nota372": Vector2i(0, 0),
}

## AoH Foglio 5, «Pozzo Minerario» (colonna, riga; uscita dei Minatori in 0,0), letto dalla griglia della Scheda.
const FOGLIO105 := {
	"pendii": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2)],
	"pericoli": {Vector2i(2, 3): 2, Vector2i(1, 4): 2, Vector2i(4, 4): 2, Vector2i(1, 5): 2, Vector2i(6, 5): 2, Vector2i(3, 6): 2},
	"minatori": [Vector2i(6, 4), Vector2i(3, 5), Vector2i(5, 5), Vector2i(7, 5), Vector2i(5, 6), Vector2i(7, 6)],
	"lettere": {"A": [Vector2i(8, 2), Vector2i(8, 6)], "B": [Vector2i(8, 1), Vector2i(8, 5)], "C": [Vector2i(8, 0), Vector2i(8, 4)]},
	"case": [Vector2i(5, 0), Vector2i(6, 0)],
}
## Foglio 16, «Camera Dissigillata»: prolunga il Foglio 5 verso est (la sua colonna 0 è la colonna 7 del Foglio 5), quindi la griglia è 16x7.
const FOGLIO116 := {
	"pendii": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2), Vector2i(8, 2), Vector2i(9, 2), Vector2i(10, 2), Vector2i(11, 2), Vector2i(14, 4), Vector2i(15, 4)],
	"pericoli": {Vector2i(2, 3): 2, Vector2i(1, 4): 2, Vector2i(4, 4): 2, Vector2i(1, 5): 2, Vector2i(6, 5): 2, Vector2i(3, 6): 2, Vector2i(8, 0): 2, Vector2i(11, 0): 1, Vector2i(13, 0): 2, Vector2i(8, 1): 1, Vector2i(9, 1): 1, Vector2i(12, 2): 1, Vector2i(7, 3): 1, Vector2i(8, 3): 1, Vector2i(10, 4): 1, Vector2i(8, 5): 2, Vector2i(10, 6): 1},
	"cerchi": [Vector2i(11, 6), Vector2i(10, 0), Vector2i(10, 3), Vector2i(8, 6), Vector2i(12, 1)],
	"capo": Vector2i(13, 3),   # esagono 1
	"bordi": [[Vector2i(12, 2), Vector2i(12, 3)], [Vector2i(13, 2), Vector2i(13, 3)], [Vector2i(13, 3), Vector2i(14, 3)]],
	"roccia": Vector2i(14, 1),
}
## SoL Foglio 2, «Agguato dei Lurelight» (colonna, riga). Case 1-4 = dove spunta il Lurelight (chiuse da bordi invalicabili, con la voce da
## leggere); cerchi 1-6 = segnalini Spazio pericoloso; triangoli = partenza del Gruppo; caselle rosse = 2 danni.
const FOGLIO202 := {
	"vuoti": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 2), Vector2i(4, 3), Vector2i(6, 5), Vector2i(6, 6)],
	"case": [Vector2i(5, 6), Vector2i(6, 0), Vector2i(0, 1), Vector2i(3, 3)],
	"voci": [113, 114, 107, 112],
	"cerchi": [Vector2i(2, 3), Vector2i(5, 2), Vector2i(4, 4), Vector2i(3, 1), Vector2i(3, 6), Vector2i(0, 4)],
	"triangoli": [Vector2i(0, 5), Vector2i(1, 5), Vector2i(0, 6), Vector2i(1, 6), Vector2i(2, 6)],
	"rosse": [Vector2i(5, 0), Vector2i(0, 2), Vector2i(5, 5)],
	"bordi": [[Vector2i(0, 4), Vector2i(0, 5)], [Vector2i(2, 6), Vector2i(3, 6)]],
}
## SoL Foglio 6, «Sala di Manutenzione» (colonna, riga). Altari negli angoli e quattro pilastri sono chiusi; l'anello intorno al centro
## (cerchi e rombi, in senso orario) porta i segnalini della Statica Arcana; esagoni 1-4 = grate roventi (3 danni), 5 = Macchinatore, 6 = partenza.
const FOGLIO206 := {
	"altari": {Vector2i(0, 0): 355, Vector2i(6, 6): 361, Vector2i(6, 0): 357, Vector2i(0, 6): 352},
	"pilastri": [Vector2i(3, 1), Vector2i(1, 3), Vector2i(5, 3), Vector2i(3, 5)],
	"grate": [Vector2i(1, 1), Vector2i(5, 1), Vector2i(1, 5), Vector2i(5, 5)],
	"anello": [Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 3), Vector2i(4, 4), Vector2i(3, 4), Vector2i(2, 4), Vector2i(2, 3), Vector2i(2, 2)],
	"triangoli": [Vector2i(2, 0), Vector2i(4, 6), Vector2i(6, 2), Vector2i(0, 4), Vector2i(2, 6), Vector2i(4, 0), Vector2i(6, 4), Vector2i(0, 2)],
	"centro": Vector2i(3, 3),
	"partenza": Vector2i(3, 6),
	"resti": Vector2i(4, 3),
}
## SoL Foglio 9, «Blorc delle Cascate Ardenti Gemelle» (colonna, riga): rocce chiuse, cerchi 1-6 = Blorc, esagoni = dove il Capo si rigenera,
## caselle rosse = 2 danni, angoli tratteggiati = Luce del Sole.
const FOGLIO209 := {
	"rocce": [Vector2i(2, 1), Vector2i(5, 1), Vector2i(4, 2), Vector2i(1, 4), Vector2i(2, 5), Vector2i(7, 6)],
	"cerchi": [Vector2i(3, 4), Vector2i(6, 2), Vector2i(7, 2), Vector2i(3, 6), Vector2i(3, 0), Vector2i(2, 4)],
	"esagoni": [Vector2i(7, 0), Vector2i(0, 6)],
	"triangoli": [Vector2i(6, 6), Vector2i(0, 1)],
	"rosse": [Vector2i(1, 2), Vector2i(4, 3), Vector2i(3, 5)],
	"sole": [Vector2i(6, 0), Vector2i(7, 0), Vector2i(6, 1), Vector2i(7, 1), Vector2i(0, 5), Vector2i(1, 5), Vector2i(0, 6), Vector2i(1, 6)],
	"voci": {Vector2i(0, 0): 483, Vector2i(6, 3): 488, Vector2i(2, 6): 493},
}
## SoL Foglio 7, «Dio Corrotto». Esagoni 1-3 = macchine (dove riappare il Demone), cerchi 1-6 = Vestigiali, triangoli = Gruppo,
## chiodi = trappole, V = fulmine con la voce 319, caselle rosse = 2 danni, rombo al centro = Seme del Vuoto.
const FOGLIO207 := {
	"macchine": [Vector2i(0, 0), Vector2i(0, 6), Vector2i(6, 6)],
	"cerchi": [Vector2i(2, 0), Vector2i(4, 3), Vector2i(3, 6), Vector2i(0, 2), Vector2i(6, 4), Vector2i(1, 4)],
	"triangoli": [Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(5, 1), Vector2i(6, 1), Vector2i(6, 2)],
	"chiodi": [Vector2i(1, 0), Vector2i(3, 0), Vector2i(3, 1), Vector2i(0, 3), Vector2i(1, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(3, 5), Vector2i(3, 6), Vector2i(6, 5)],
	"trappole": [Vector2i(1, 0), Vector2i(6, 5)],
	"rosse": [Vector2i(2, 1), Vector2i(5, 4)],
	"seme": Vector2i(3, 3),
}
const FOGLIO103 := {
	"chiuse": [Vector2i(7, 5), Vector2i(0, 7), Vector2i(1, 7), Vector2i(3, 7), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7)],
	"triangoli": [Vector2i(3, 0), Vector2i(6, 0), Vector2i(0, 2), Vector2i(7, 6), Vector2i(4, 7), Vector2i(2, 7)],
	"fonti": [Vector2i(1, 2), Vector2i(5, 2), Vector2i(5, 3), Vector2i(2, 4)],
	"rombi": [Vector2i(4, 3), Vector2i(4, 4)],
	"partenza": Vector2i(7, 4),
	"pericoli": {Vector2i(2, 2): 3, Vector2i(2, 3): 3, Vector2i(2, 5): 3, Vector2i(3, 6): 1, Vector2i(4, 6): 2, Vector2i(6, 6): 2},
	"rumore89": Vector2i(7, 4),
}
## Foglio 6, «Magazzino». Botti numerate 1-4, casse; rombi = Canaglia e Mago, triangoli = Scagnozzi, cerchi 1-6 = Gruppo.
const FOGLIO6 := {
	"barili": [Vector2i(6, 0), Vector2i(4, 6), Vector2i(0, 5), Vector2i(0, 0)],
	"casse": [Vector2i(4, 1), Vector2i(4, 3), Vector2i(4, 4), Vector2i(2, 5), Vector2i(0, 6), Vector2i(6, 6)],
	"chiuse": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(6, 0), Vector2i(4, 1), Vector2i(4, 3), Vector2i(4, 4), Vector2i(0, 5),
		Vector2i(2, 5), Vector2i(0, 6), Vector2i(4, 6), Vector2i(6, 6)],
	"rombi": [Vector2i(1, 4), Vector2i(1, 2)],
	"triangoli": [Vector2i(7, 1), Vector2i(6, 2), Vector2i(7, 2), Vector2i(6, 3), Vector2i(7, 3), Vector2i(7, 4)],
	"gruppo": [Vector2i(3, 2), Vector2i(2, 3), Vector2i(4, 0), Vector2i(2, 1), Vector2i(3, 4), Vector2i(2, 6)],
	"effetto": Vector2i(-1, -1),
}
## Foglio 4, «I Fuorilegge di Bear Peak».
const FOGLIO4 := {
	"chiuse": [Vector2i(2, 0), Vector2i(7, 1), Vector2i(0, 3), Vector2i(1, 5)],
	"rombi": [Vector2i(0, 0), Vector2i(3, 0)],
	"triangoli": [Vector2i(3, 3), Vector2i(5, 3), Vector2i(1, 4), Vector2i(4, 2), Vector2i(7, 2), Vector2i(1, 2), Vector2i(7, 4), Vector2i(0, 5)],
	"gruppo": [Vector2i(3, 5), Vector2i(5, 5), Vector2i(2, 6), Vector2i(4, 6), Vector2i(5, 6), Vector2i(6, 6)],
	"effetto": Vector2i(4, 5),
}
## Foglio 7, «Discesa»: due piattaforme (colonne 0-2 e 4-6) unite da tre assi sulla colonna 3; il resto è il vuoto.
const FOGLIO7 := {
	"chiuse": [Vector2i(0, 1), Vector2i(5, 2), Vector2i(1, 4)],
	"vuoti": [Vector2i(3, 1), Vector2i(3, 3)],
	"assi": [Vector2i(3, 0), Vector2i(3, 2), Vector2i(3, 4)],
	"rombi": [Vector2i(1, 1), Vector2i(1, 3)],
	"triangoli": [Vector2i(5, 0), Vector2i(5, 1), Vector2i(6, 1), Vector2i(5, 3), Vector2i(6, 3), Vector2i(6, 4)],
	"gruppo": [Vector2i(4, 1), Vector2i(4, 3), Vector2i(1, 2), Vector2i(0, 0), Vector2i(4, 0), Vector2i(2, 4)],
	"effetto": Vector2i(-1, -1),
}
## Foglio 10, «Archivio» (arena astratta: scaffali = caselle chiuse, la Figura è a est, i Piccoli Vestigiali la circondano).
const FOGLIO10 := {
	"chiuse": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(6, 0), Vector2i(7, 0), Vector2i(8, 0), Vector2i(0, 1), Vector2i(8, 1), Vector2i(0, 2), Vector2i(8, 2), Vector2i(0, 5), Vector2i(8, 5), Vector2i(0, 6), Vector2i(8, 6), Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(8, 7), Vector2i(5, 2), Vector2i(7, 2), Vector2i(2, 3), Vector2i(4, 3), Vector2i(4, 4), Vector2i(3, 6)],
	"rombi": [Vector2i(4, 0), Vector2i(4, 7)],
	"triangoli": [Vector2i(0, 3), Vector2i(3, 0), Vector2i(8, 4), Vector2i(3, 7), Vector2i(5, 0), Vector2i(5, 7)],
	"gruppo": [Vector2i(5, 4), Vector2i(3, 3), Vector2i(5, 3), Vector2i(3, 4), Vector2i(4, 5), Vector2i(4, 2)],
	"mosaico": {"A": [Vector2i(2, 1), Vector2i(2, 2)], "B": [Vector2i(6, 4), Vector2i(6, 5)], "C": [Vector2i(6, 1), Vector2i(6, 2)], "D": [Vector2i(2, 4), Vector2i(2, 5)]},
	"effetto": Vector2i(-1, -1),
}
## Foglio 15, «Sala del Trono». Il Trono è anche la partenza di Valerius; i cerchi numerati 1-6 sono la partenza del Gruppo e dei Divlings in fase 2.
const FOGLIO15 := {
	"chiuse": [],
	"rombi": [Vector2i(3, 0)],
	"triangoli": [Vector2i(1, 4), Vector2i(2, 4), Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5), Vector2i(3, 5)],
	"gruppo": [Vector2i(4, 4), Vector2i(3, 3), Vector2i(2, 1), Vector2i(5, 1), Vector2i(1, 3), Vector2i(0, 2)],
	"pericolose": [Vector2i(1, 0), Vector2i(2, 2), Vector2i(4, 3), Vector2i(0, 3), Vector2i(6, 1), Vector2i(6, 4), Vector2i(6, 5)],
	"trono": Vector2i(3, 0),
	"effetto": Vector2i(-1, -1),
}
## Fogli 13 e 16 uniti: «Fuga dal Palazzo». 16 colonne x 9 righe; colonne 0-8 = Foglio 16, colonne 9-15 = Foglio 13.
const FOGLIO13 := {
	"chiuse": [Vector2i(0, 0), Vector2i(0, 8), Vector2i(15, 0), Vector2i(15, 8),
		Vector2i(3, 0), Vector2i(6, 0), Vector2i(3, 8), Vector2i(6, 8), Vector2i(9, 0), Vector2i(12, 0), Vector2i(9, 8), Vector2i(12, 8),
		Vector2i(1, 2), Vector2i(1, 6), Vector2i(14, 2), Vector2i(14, 6)],
	"vasi": [Vector2i(3, 2), Vector2i(6, 2), Vector2i(3, 6), Vector2i(6, 6), Vector2i(9, 2), Vector2i(12, 2), Vector2i(9, 6), Vector2i(12, 6)],
	"triangoli": [Vector2i(13, 2), Vector2i(13, 6), Vector2i(10, 8), Vector2i(0, 5), Vector2i(5, 0), Vector2i(5, 8), Vector2i(2, 6), Vector2i(2, 2), Vector2i(0, 3)],
	"rombi": [Vector2i(5, 5), Vector2i(6, 1), Vector2i(10, 4), Vector2i(13, 7), Vector2i(12, 3), Vector2i(14, 4)],
	"uscite": [Vector2i(15, 3), Vector2i(15, 4), Vector2i(15, 5)],
	"gruppo": [Vector2i(0, 2), Vector2i(1, 3), Vector2i(0, 4), Vector2i(1, 4), Vector2i(1, 5), Vector2i(0, 6)],
}
## Nemici del Foglio 4. pf_c: PF per ogni Personaggio; arm: Armatura ("meta" = metà dei Personaggi, per eccesso).
const NEMICI := {
	"canaglia": {"nome": "Canaglia", "carta": "ItW_E03", "pf_c": 5, "arm": "meta", "diff": 8, "elite": true, "mazzo": ["A06", "A07", "A08"]},
	"capo": {"nome": "Capo dei Fuorilegge", "carta": "ItW_E10", "pf_c": 6, "arm": 2, "diff": 8, "elite": true, "mazzo": ["A04", "A05", "A06"]},
	"salva": {"nome": "Salva di Frecce", "carta": "ItW_E11", "ambiente": true},
	"radici": {"nome": "Radici", "carta": "SoL_E01", "pf_c": 0, "arm": 0, "diff": 7},
	"lure": {"nome": "Lurelight", "carta": "SoL_E02", "pf_c": 5, "pf_extra": 50, "arm": 5, "diff": 10, "elite": true},
	"morsa": {"nome": "Morsa della Natura", "carta": "SoL_E03", "ambiente": true},
	"servo6": {"nome": "Servitori", "carta": "SoL_E04", "pf_c": 0, "arm": 5, "diff": 9},
	"forgia": {"nome": "Macchinatore della Forgia", "carta": "SoL_E05", "pf_c": 14, "arm": 0, "diff": 10, "elite": true},
	"statica": {"nome": "Statica Arcana", "carta": "SoL_E06", "ambiente": true},
	"vestig": {"nome": "Vestigiali Terrificanti", "carta": "SoL_E07", "pf_c": 0, "arm": 0, "diff": 8},
	"vestig2": {"nome": "Vestigiali Carichi", "carta": "SoL_E08", "pf_c": 0, "arm": 0, "diff": 8},
	"demone": {"nome": "Demone del Divinum", "carta": "SoL_E09", "pf_c": 15, "arm": 0, "diff": 12, "elite": true},
	"demone2": {"nome": "Demone Risorto", "carta": "SoL_E10", "pf_c": 5, "pf_extra": 10, "arm": 0, "diff": 10, "elite": true},
	"seme": {"nome": "Seme del Vuoto", "carta": "SoL_E11", "pf_c": 0, "pf_extra": 99, "arm": 0, "diff": 12, "elite": true},
	"blorc": {"nome": "Blorc", "carta": "SoL_E12", "pf_c": 0, "arm": 0, "diff": 9},
	"capoblorc": {"nome": "Capo dei Blorc", "carta": "SoL_E13", "pf_c": 16, "arm": 0, "diff": 9, "elite": true},
	"influsso": {"nome": "Influsso del Seme del Vuoto", "carta": "SoL_E14", "ambiente": true},
	"fante": {"nome": "Fanteria Pesante", "carta": "SoL_E25", "pf_c": 0, "arm": 0, "diff": 8},
	"catapulta": {"nome": "Catapulta", "carta": "SoL_E26", "ambiente": true},
	"campione": {"nome": "Campione degli Scudi della Luna", "carta": "SoL_E27", "pf_c": 16, "arm": 0, "diff": 10, "elite": true},
	"gigante": {"nome": "Gigante Marcio", "carta": "SoL_E28", "pf_c": 25, "arm": 2, "diff": 10, "elite": true},
	"arcimago": {"nome": "Arcimago di Whitewell", "carta": "SoL_E29", "pf_c": 5, "pf_extra": 30, "arm": 1, "diff": 10, "elite": true},
	"tiratore": {"nome": "Tiratore delle Terre di Confine", "carta": "SoL_E30", "pf_c": 16, "arm": 0, "diff": 10, "elite": true},
	"salva11": {"nome": "Salva Alleata", "carta": "SoL_E31", "ambiente": true},
	"raduno11": {"nome": "Raduno", "carta": "EC01", "ambiente": true},
	"all_campione": {"nome": "Campione alleato", "carta": "SoL_O05", "ambiente": true},
	"all_gigante": {"nome": "Gigante Marcio alleato", "carta": "SoL_O03", "ambiente": true},
	"all_arcimago": {"nome": "Arcimago alleato", "carta": "SoL_O02", "ambiente": true},
	"all_tiratore": {"nome": "Tiratore alleato", "carta": "SoL_O04", "ambiente": true},
	"cultista": {"nome": "Cultisti", "carta": "SoL_E20", "pf_c": 0, "arm": 0, "diff": 8},
	"guardiano": {"nome": "Guardiano del Rituale", "carta": "SoL_E21", "pf_c": 25, "arm": 5, "diff": 10, "elite": true},
	"sacerdotessa": {"nome": "Sacerdotessa degli Scudi della Luna", "carta": "SoL_E22", "pf_c": 16, "arm": 2, "diff": 10, "elite": true},
	"dracolich": {"nome": "Dracolich", "carta": "SoL_E23", "pf_c": 30, "arm": 0, "diff": 10, "elite": true},
	"rito": {"nome": "Avanzamento del Rituale", "carta": "SoL_E24", "ambiente": true},
	"abbraccio": {"nome": "Abbraccio del Divinum", "carta": "SoL_E18", "ambiente": true},
	"scudo7": {"nome": "Scudi della Luna", "carta": "SoL_E15", "pf_c": 0, "arm": 0, "diff": 10},
	"squadra": {"nome": "Squadra di Eroi", "carta": "SoL_E16", "ambiente": true},
	"infermeria": {"nome": "Infermeria Improvvisata", "carta": "SoL_E16_r", "ambiente": true},
	"drago_b": {"nome": "Dracolich", "carta": "SoL_E17", "ambiente": true},
	"infusione": {"nome": "Infusione di Divinum", "carta": "SoL_E19", "ambiente": true},
	"eroe_mago": {"nome": "Maga degli Eroi", "carta": "SoL_E16", "pf_c": 20, "arm": 0, "diff": 10},
	"eroe_druido": {"nome": "Druido degli Eroi", "carta": "SoL_E16", "pf_c": 20, "arm": 4, "diff": 10},
	"eroe_cacciatore": {"nome": "Cacciatore degli Eroi", "carta": "SoL_E16", "pf_c": 20, "arm": 0, "diff": 10},
	"eroe_barbaro": {"nome": "Barbaro degli Eroi", "carta": "SoL_E16", "pf_c": 20, "arm": 2, "diff": 10},
	"tremblor": {"nome": "Scossa", "carta": "AoH_E09", "ambiente": true},
	"minatori": {"nome": "Minatori", "carta": "AoH_E05", "ambiente": true},
	"dive": {"nome": "Tuffo Rapido", "carta": "AoH_E04", "ambiente": true},
	"tendrils": {"nome": "Tentacoli del Sovrintendente", "carta": "AoH_E07", "ambiente": true},
	"raduno5": {"nome": "Raduno", "carta": "EC01", "ambiente": true},
	"servo5": {"nome": "Servitore", "carta": "AoH_E08", "pf_c": 0, "arm": "meta3", "diff": 8},
	"tskm": {"nome": "Sovrintendente", "carta": "AoH_E06", "pf_c": 15, "pf_extra": 9, "arm": "meta", "diff": 10, "elite": true},
	"mago": {"nome": "Mago", "carta": "ItW_E04", "pf_c": 5, "arm": 0, "diff": 8, "elite": true, "mazzo": ["A09", "A10", "A11"]},
	"barili": {"nome": "Barili", "carta": "ItW_E06", "ambiente": true},
	"scagnozzo": {"nome": "Scagnozzi", "carta": "ItW_E05", "pf": 1, "arm": 1, "diff": 6, "mazzo": ["A12"]},
	"archivista": {"nome": "Figmento dell'Archivista", "carta": "ItW_E08", "pf_c": 7, "arm": 1, "diff": 10, "elite": true, "mazzo": ["A13", "A14", "A15"]},
	"sprone": {"nome": "Sprone", "carta": "EC02", "ambiente": true},
	"valerius": {"nome": "Valerius Oldenbah", "carta": "ItW_E15", "pf_c": 9, "arm": "meta", "diff": 10, "elite": true, "mazzo": ["A20", "A21", "A22", "A23"]},
	"valerius2": {"nome": "Valerius Sconfitto", "carta": "ItW_E18", "pf_c": 0, "arm": 0, "diff": 10, "elite": true, "mazzo": ["A24", "A25"]},
	"divling": {"nome": "Divling Sovraccarichi", "carta": "ItW_E19", "pf": 1, "arm": 2, "diff": 6, "mazzo": ["A26"]},
	"spinta": {"nome": "Spinta di Forza", "carta": "ItW_E16", "ambiente": true},
	"servitore": {"nome": "Servitori", "carta": "ItW_E13", "pf": 1, "arm": 1, "diff": 6, "mazzo": ["A17", "A18"]},
	"guardia": {"nome": "Guardie", "carta": "ItW_E12", "pf": 1, "arm": 3, "diff": 9, "mazzo": ["A19"]},
	"cattura": {"nome": "Tentativi di Cattura", "carta": "ItW_E14", "ambiente": true},
	"raduno13": {"nome": "Raduno", "carta": "EC01", "ambiente": true},
	"frenesia": {"nome": "Frenesia", "carta": "EC03", "ambiente": true},
	"femmina": {"nome": "Femmina di Scavatore", "carta": "AoH_E01", "pf_c": 13, "arm": "meta", "diff": 11, "elite": true, "mazzo": ["H01", "H02", "H03"]},
	"piccoli": {"nome": "Piccoli Scavatori", "carta": "AoH_E02", "pf": 1, "arm": 0, "diff": 8, "ambiente": true, "mazzo": ["H04"]},
	"sgherri": {"nome": "Sgherri Armati", "carta": "AoH_E12", "pf": 1, "arm": "meta", "diff": 7, "mazzo": ["A27"]},
	"pesante": {"nome": "Combattente Pesante", "carta": "AoH_E13", "pf_c": 6, "pf_extra": 5, "arm": "meta", "diff": 8, "elite": true, "mazzo": ["A28", "A29"]},
	"infetti": {"nome": "Infetti", "carta": "AoH_E14", "pf": 1, "arm": "meta", "diff": 8, "mazzo": ["A30", "A31"]},
	"plasmavita": {"nome": "Plasmavita", "carta": "AoH_E15", "pf_c": 4, "pf_extra": 6, "arm": "meta", "diff": 9, "elite": true, "mazzo": ["A32", "A33", "A34"]},
	"rogue": {"nome": "Faderay Ribelle", "carta": "AoH_E10", "pf_c": 10, "pf_extra": 15, "arm": "meta", "diff": 10, "elite": true, "mazzo": ["AoH_A12", "AoH_A13"]},
	"dorso": {"nome": "Dorso del Faderay", "carta": "AoH_E11", "ambiente": true},
	"altri": {"nome": "Altri Scavatori", "carta": "AoH_E03", "ambiente": true},
}
## Carte di Attivazione dei Nemici: azioni in ordine. danni: fissi, più metà dei Personaggi se "meta".
## bers: "sole"/"luna" = chi mostra più icone di quel tipo, "vicino" = il più vicino.
const ATTIVAZIONI := {
	"A04": [{"att": {"nome": "Colpi Travolgenti", "mischia": true, "bers": "sole", "danni": 1, "spinta": 2}},
		{"att": {"nome": "Tiro", "bers": "luna", "quanti": "meta", "danni": 2}}],
	"A05": [{"muovi": 4, "via": "luna", "nome": "Ripiega"}, {"att": {"nome": "Pioggia di Frecce", "bers": "luna", "danni": 2, "croce": 2}}],
	"A06": [{"copertura": 1, "nome": "Al Riparo"}, {"att": {"nome": "Tiro", "bers": "luna", "quanti": "meta", "danni": 2, "grande": 2}}],
	"A07": [{"muovi": 6, "verso": "sole", "nome": "Scatto"}, {"att": {"nome": "Taglio Preciso", "mischia": true, "bers": "sole", "danni": 2}}, {"copertura": 1, "nome": "Al Riparo"}],
	"A08": [{"muovi": 6, "verso": "sole", "nome": "Scatto"}, {"att": {"nome": "Turbine di Lame", "mischia": true, "bers": "sole", "danni": 2, "fronte": 2}}],
	"A09": [{"copertura": 1, "nome": "Nascondersi"}, {"att": {"nome": "Dardo Magico", "bers": "sole", "danni": 3}}],
	"A10": [{"copertura": 1, "nome": "Nascondersi"}, {"att": {"nome": "Palla di Fuoco", "bers": "sole", "danni": 2, "croce": 2, "terrore": 1}}],
	"A11": [{"copertura": 1, "nome": "Passo d'Ombra"}, {"tutti": 2, "terrore": 1, "nome": "Presenza Terrificante"}],
	"A13": [{"muovi": 6, "via": "sole", "nome": "Mantiene la Distanza"}, {"tutti": 1, "terrore": 2, "nome": "Urlo"}],
	"A14": [{"muovi": 6, "via": "sole", "nome": "Mantiene la Distanza"}, {"att": {"nome": "Sguardo Terrificante", "bers": "luna", "danni": 2, "terrore": 1}}],
	"A15": [{"muovi": 6, "via": "sole", "nome": "Mantiene la Distanza"}, {"att": {"nome": "Esplosione", "bers": "sole", "danni": 3, "croce": 2, "terrore": 1}}],
	"A20": [{"muovi": 2, "via": "vicino", "nome": "Ripiega"}, {"spingi": ["O", 2], "nome": "Spinta di Forza"}, {"evoca": [1, "triangoli"], "nome": "Evocazione"}],
	"A21": [{"muovi": 2, "via": "vicino", "nome": "Ripiega"}, {"spingi": ["E", 2], "nome": "Spinta di Forza"}, {"evoca": [1, "triangoli"], "nome": "Evocazione"}],
	"A22": [{"spingi": ["N", 2], "nome": "Spinta di Forza"}, {"muovi": 6, "verso": "sole", "nome": "Avanzata"},
		{"att": {"nome": "Colpo Potente", "mischia": true, "bers": "sole", "danni": 4, "piccolo": 2, "perC": true}}],
	"A23": [{"muovi": 8, "verso": "sole", "nome": "Avanzata Improvvisa"}, {"att": {"nome": "Pugnalata Potente", "mischia": true, "bers": "sole", "danni": 4, "perC": true, "ignora": 3}}],
	"A24": [{"spingi": ["O", 3], "nome": "Spinta di Forza"}, {"evoca": [2, "cerchi"], "nome": "Evocazione"}],
	"A25": [{"spingi": ["E", 3], "nome": "Spinta di Forza"}, {"evoca": [2, "cerchi"], "nome": "Evocazione"}],
	"A17": [{"se_r2": 2, "si": [{"muovi": 4, "verso": "luna"}], "no": [{"muovi": 2, "verso": "uscita"}]}],
	"A18": [{"se_r2": 2, "si": [{"muovi": 4, "verso": "uscita"}], "no": [{"muovi": 2, "verso": "luna"}]}],
	"A19": [{"att": {"nome": "Colpo", "bers": "sole", "mischia": true, "danni": 2, "perC": true}}, {"muovi": 3, "verso": "sole"}, {"att": {"nome": "Colpo", "bers": "sole", "mischia": true, "danni": 2, "perC": true}}],
	"A26": [{"muovi": 3, "verso": "vicino", "nome": "Avanzata"}, {"att": {"nome": "Colpo Maldestro", "mischia": true, "bers": "vicino", "danni": 3, "perC": true, "diff_piu": 2}}],
	"A12": [{"muovi": 3, "verso": "sole", "nome": "Avanzata"}, {"att": {"nome": "Fendente Goffo", "mischia": true, "bers": "sole", "danni": 1}}],
	"AoH_A12": [{"muovi": 8, "verso": "vicino", "nome": "Volo"}, {"att": {"nome": "Colpo di Coda", "mischia": true, "bers": "vicino", "danni": 4, "fisso": true, "tutti": true, "raggio": 1, "spinta": 1}}],
	"AoH_A13": [{"muovi": 4, "verso": "vicino", "nome": "Volo"}, {"att": {"nome": "Pungiglione Perforante", "bers": "sole", "danni": 5, "fisso": true, "quanti": "C", "raggio": 2, "grande": 2, "ignora": 5}}],
	"AoH_A14": [{"rodeo": 1, "nome": "Rodeo del Faderay"}],
	"A27": [{"muovi": 3, "verso": "vicino", "nome": "Avanzata"}, {"att": {"nome": "Randellata", "mischia": true, "bers": "vicino", "danni": 2, "perC": true}}],
	"A28": [{"att": {"nome": "Lancio", "bers": "luna", "danni": 2, "perC": true, "grande": 2}}, {"zuffa": 1, "nome": "Zuffa"}],
	"A29": [{"muovi": 3, "verso": "sole", "nome": "Avanzata"}, {"zuffa": 1, "nome": "Zuffa"}, {"rinforza": "sgherri", "nome": "Rinforzi"}],
	"A30": [{"muovi": 1, "verso": "vicino", "nome": "Avanzata"}, {"strillo": 2, "nome": "Strillo"}],
	"A31": [{"muovi": 2, "verso": "vicino", "nome": "Avanzata"}, {"att": {"nome": "Colpo", "mischia": true, "bers": "vicino", "danni": 1, "perC": true, "terrore": 1}}],
	"A32": [{"att": {"nome": "Crescita Tumorale", "bers": "luna", "danni": 3, "perC": true, "terrore": 1}}, {"fungo": 1, "nome": "Niente Riposo per i Funghi"}],
	"A33": [{"spinta_forza": 3, "nome": "Spinta di Forza"}, {"fungo": 1, "nome": "Niente Riposo per i Funghi"}, {"diffusione": 1, "nome": "Diffusione"}],
	"A34": [{"valuta": 1, "nome": "Valuta la Situazione"}],
	"H01": [{"att": {"nome": "Sputo Acido", "bers": "sole", "danni": 3, "contro": ["Fuoco", 2]}},
		{"att": {"nome": "Sputo Acido", "bers": "luna", "danni": 3, "contro": ["Fuoco", 2]}}],
	"H02": [{"muovi": 6, "verso": "luna", "nome": "Avanzata Improvvisa"},
		{"att": {"nome": "Fendente Lacerante", "mischia": true, "bers": "luna", "danni": 2, "piccolo": 2}},
		{"se_senza_bersaglio": [{"muovi": 7, "via": "vicino", "nome": "Tenacia"}, {"cura_nemico": 2}]}],
	"H03": [{"muovi": 2, "verso": "vicino", "nome": "Avanzata"},
		{"att": {"nome": "Colpo Poderoso", "mischia": true, "bers": "sole", "danni": 5, "piccolo": 2, "ignora": 5, "quanti": "C"}},
		{"se_senza_bersaglio": [{"altra_carta": 1}]}],
	"H04": [{"muovi": 2, "verso": "vicino", "nome": "Avanzata"},
		{"att": {"nome": "Taglio Sotterraneo", "mischia": true, "bers": "vicino", "danni": 1, "contro": ["Sotterraneo", -1]}}],
}

## Carte Accampamento. posti: "meta" = fino a metà dei Personaggi (per eccesso).
const CAMPO := {
	"SoL C01": {"nome": "Skeev, la Custode Curiosa", "img": "SoL_C01", "posti": 1, "en": "Skeev, The Inquisitive Custodian", "azioni": [{"e": "Parla", "tipo": "voce", "voce": 840, "d": "Leggi la voce 840."}]},
	"C01": {"nome": "Infermeria Improvvisata", "posti": "meta", "azioni": [{"e": "Cura", "tipo": "infermeria",
		"d": "INT, difficoltà 8, +1 dado con Medicina o Sopravvivenza. Con 1 successo un Personaggio a scelta scarta una Ferita; altrimenti la scarta ma ottiene 1 Terrore."}]},
	"C07": {"nome": "Riparo Semplice", "posti": "meta", "azioni": [{"e": "Cura", "tipo": "riparo", "d": "Tira un D6 e aggiungi la tua FOR: con 6 o più scarti una Ferita."}]},
	"C10": {"nome": "Santuario Vuoto", "posti": "meta", "azioni": [{"e": "Prega", "tipo": "santuario",
		"d": "INT o CAR, difficoltà 9, +1 dado con Sapere. Con 1 successo tu e un altro Personaggio guarite 1 Terrore; altrimenti solo tu."}]},
	"C24": {"nome": "Falò", "posti": "meta", "azioni": [{"e": "Preparati", "tipo": "favore", "d": "Ottieni 1 Favore."},
		{"e": "Guarda nelle fiamme", "tipo": "fiamme", "d": "Guarisci 1 Terrore."}]},
	"C09": {"nome": "Tenda Affidabile", "posti": "tutti", "azioni": [{"e": "Cura", "tipo": "tenda", "d": "Tira un D6 e aggiungi il tuo Attributo più alto: con 8 o più scarti 1 Ferita e 1 Trauma."},
		{"e": "Riposa la mente", "tipo": "mente", "d": "Guarisci 2 Terrore."}]},
	"C20": {"nome": "Postazione di Battaglia", "posti": 1, "azioni": [{"e": "Preparati", "tipo": "favori2", "d": "Ottieni 2 Favori (4 se non ne hai) e dividili fra te e gli altri Personaggi."}]},
	"C21": {"nome": "Laboratorio", "posti": 1, "azioni": [{"e": "Preparati", "tipo": "favori2", "d": "Ottieni 2 Favori (4 se non ne hai) e dividili fra te e gli altri Personaggi."}]},
	"C26": {"nome": "Pira", "posti": "tutti", "azioni": [{"e": "Preparati", "tipo": "favore_coppia", "d": "Tu e un altro Personaggio ottenete 1 Favore."},
		{"e": "Guarda nelle fiamme", "tipo": "fiamme_fato", "d": "Ottieni 1 Fato e guarisci 1 Terrore."}]},
	"ItW C01": {"nome": "Lioreth, l'Apprendista Ferita", "img": "ItW_C01", "posti": 1, "en": "Lioreth, the Wounded Apprentice", "azioni": [{"e": "Parla", "tipo": "voce", "voce": 250, "d": "Vai alla voce 250."}]},
	"ItW C02": {"nome": "Ilsi, la Piccola Mendicante", "posti": 1, "en": "Ilsi, Child Beggar", "azioni": []},
}

## Avanzamenti: il primo spazio dell'albero Primario di ogni Professione dei pregenerati (Manuale del Giocatore, capitolo 9).
const AVANZAMENTI := {
	"Barbaro": [{"carte": ["Attacchi Furiosi (P19)", "Insulto (P20)"]}, {"att": ["AGI"], "pf": 2}, {"chiave": "Atletica", "carte": ["Due Armi (P21)"]}, {"att": ["INT"], "chiave": "Comando"}],
	"Scudo di Luna": [{"carte": ["Contrattacco (P04)", "Preghiera di Battaglia (P05)"]}, {"att": ["FOR"], "chiave": "Vigilanza"}, {"pf": 2, "carte": ["Colpo Guidato (P06)"]}, {"att": ["INT", "CAR"], "chiave": "Diplomazia"}],
	"Cacciatore": [{"carte": ["Nascondersi (P31)", "Concentrazione (P32)"]}, {"att": ["FOR"], "pf": 2}, {"chiave": "Sopravvivenza", "carte": ["Mimetizzarsi (P33)"]}, {"att": ["CAR"], "chiave": "Orientamento"}],
	"Druido": [{"carte": ["Spine (P25)", "Pelle di Terra (P26)"]}, {"att": ["CAR"], "pf": 2}, {"chiave": "Alchimia", "carte": ["Calderone delle Meraviglie (P27)"]}, {"att": ["FOR"], "chiave": "Resilienza"}],
	"Mago": [{"carte": ["Evoca Divling (P10)", "Dardi di Ghiaccio (P12)"]}, {"att": ["AGI"], "mob": 2}, {"att": ["INT"], "carte": ["Cerchio Magico (P11)"]}, {"att": ["FOR", "CAR"], "pf": 2, "chiave": "Sapere"}],
}
const SCALA_DIVINUM := [4, 6, 8, 10, 12, 16, 20, 26]   # D12+D4 e D20+D6 valgono come un dado da 16 e da 26
const OGGETTI_COMUNI := ["Corda Robusta", "Otre", "Acciarino", "Coperta di Lana", "Bende Pulite", "Lanterna Cieca", "Razioni Secche", "Mantellina Cerata", "Coltello da Campo", "Borraccia di Liquore"]

## Segreti Personali (Manuale del Giocatore, capitolo 10): parola chiave e introduzione.
var SEGRETI := []

## Catalogo degli Oggetti: id inglese, nome italiano, rarità (B, C, U, R) e tipo (Torso, Piedi, Mano, Testa, Piccolo).
var OGGETTI := []

func pool(rar: String, tipo: String) -> Array:
	var r := []
	for o in OGGETTI:
		if o["rar"] == rar and o["tipo"] == tipo:
			r.append(o["nome"])
	return r

func rarita(nome: String) -> String:
	for o in OGGETTI:
		if o["nome"] == nome:
			return o["rar"]
	return "?"

func _ready() -> void:
	var fo := FileAccess.open("res://data/oggetti.json", FileAccess.READ)
	if fo:
		var jo = JSON.parse_string(fo.get_as_text())
		if jo is Array:
			OGGETTI = jo
	for nome in ["atto1", "atto2", "atto3", "atto4", "atto5"]:
		var f := FileAccess.open("res://data/%s.json" % nome, FileAccess.READ)
		if f:
			var j = JSON.parse_string(f.get_as_text())
			if j is Dictionary:
				copione.merge(j)
	copione_itw = copione.duplicate()
	var fa := FileAccess.open("res://data/aoh1.json", FileAccess.READ)
	if fa:
		var ja = JSON.parse_string(fa.get_as_text())
		if ja is Dictionary:
			copione_aoh = ja
	for nome_a in ["aoh2", "aoh3"]:
		var fx := FileAccess.open("res://data/%s.json" % nome_a, FileAccess.READ)
		if fx:
			var jx = JSON.parse_string(fx.get_as_text())
			if jx is Dictionary:
				copione_aoh.merge(jx)
	var ff := FileAccess.open("res://data/aoh_foglio1.json", FileAccess.READ)
	if ff:
		var jf = JSON.parse_string(ff.get_as_text())
		if jf is Dictionary:
			for k in jf["luoghi"]:
				var l: Dictionary = jf["luoghi"][k]
				LUOGHI101[k] = {"p": Vector2(float(l["x"]), float(l["y"])), "v": int(l["voce"]), "ombra": int(l["ombra"]), "s": ""}
			ADIACENZE101 = jf["adiacenze"]
			PARTENZA101 = jf["partenza"]
			META101 = jf["meta"]
	var f2 := FileAccess.open("res://data/aoh_foglio2.json", FileAccess.READ)
	if f2:
		var j2 = JSON.parse_string(f2.get_as_text())
		if j2 is Dictionary:
			for k in j2["luoghi"]:
				var l2: Dictionary = j2["luoghi"][k]
				LUOGHI102[k] = {"p": Vector2(float(l2["x"]), float(l2["y"])), "v": int(l2["voce"]), "anello": int(l2["anello"]), "s": ""}
			ADIACENZE102 = j2["adiacenze"]
			ANELLO102 = j2["anello"]
			NOMI102 = j2["nomi"]
	for par in [[104, "aoh_foglio4"], [106, "aoh_foglio6"], [109, "aoh_foglio9"], [113, "aoh_foglio13"], [111, "aoh_foglio11"]]:
		var f4 := FileAccess.open("res://data/%s.json" % par[1], FileAccess.READ)
		if f4:
			var j4 = JSON.parse_string(f4.get_as_text())
			if j4 is Dictionary:
				var dst: Dictionary = LUOGHI104 if par[0] == 104 else (LUOGHI109 if par[0] == 109 else (LUOGHI113 if par[0] == 113 else (LUOGHI111 if par[0] == 111 else LUOGHI106)))
				for k in j4["luoghi"]:
					var l4: Dictionary = j4["luoghi"][k]
					dst[k] = {"p": Vector2(float(l4["x"]), float(l4["y"])), "v": int(l4["voce"]), "cerchio": int(l4["cerchio"]) == 1, "s": "", "tipo": str(l4.get("tipo", "")), "dop": int(l4.get("dop", 0))}
				if par[0] == 104:
					ADIACENZE104 = j4["adiacenze"]
				elif par[0] == 106:
					ADIACENZE106 = j4["adiacenze"]
	var fso := FileAccess.open("res://data/sol1.json", FileAccess.READ)
	if fso:
		var jso = JSON.parse_string(fso.get_as_text())
		if jso is Dictionary:
			copione_sol = jso
	for k in TERRENI213:
		var c13 := (int(k) - 500) / 10
		LUOGHI213[k] = {"p": Vector2([283.0, 440.0, 593.0, 748.0, 903.0, 1060.0, 1217.0][c13] / 1932.0, ((219.0 if c13 % 2 == 0 else 308.0) + 178.5 * (int(k) % 10 - 1)) / 1932.0), "v": 0, "s": ""}
	for k in TERRENI208:
		var c8 := (int(k) - 800) / 10
		LUOGHI208[k] = {"p": Vector2([268.0, 425.0, 582.0, 742.0, 900.0, 1056.0, 1212.0][c8] / 1932.0, ((300.0 if c8 % 2 == 1 else 390.0) + 178.3 * (int(k) % 10 - 1)) / 1932.0), "v": int(VOCI208.get(k, 0)), "s": ""}
	for k in TERRENI203:
		var c3 := (int(k) - 120) / 10
		var y3 := (270.0 if c3 % 2 == 1 else 349.0) + 157.0 * (int(k) % 10 - 1)
		LUOGHI203[k] = {"p": Vector2([256.0, 397.0, 533.0, 671.0, 808.0, 946.0, 1082.0][c3] / 1700.0, y3 / 1700.0), "v": 0, "s": ""}
	var fs1 := FileAccess.open("res://data/sol_foglio1.json", FileAccess.READ)
	if fs1:
		var js1 = JSON.parse_string(fs1.get_as_text())
		if js1 is Dictionary:
			for k in js1["luoghi"]:
				var l1: Dictionary = js1["luoghi"][k]
				LUOGHI201[k] = {"p": Vector2(float(l1["x"]), float(l1["y"])), "v": int(l1["voce"]), "alto": int(l1["alto"]), "fulmine": int(l1.get("fulmine", 0)) == 1, "s": ""}
			ADIACENZE201 = js1["adiacenze"]
	var fs := FileAccess.open("res://data/segreti.json", FileAccess.READ)
	if fs:
		var js = JSON.parse_string(fs.get_as_text())
		if js is Array:
			SEGRETI = js

## Sceglie il copione dell'avventura in corso: «itw» (Into the Whitewell) o «aoh» (Ashes of Heavens).
func usa(avv: String) -> void:
	copione = copione_aoh if avv == "aoh" else (copione_sol if avv == "sol" else copione_itw)

func luoghi(scheda: int) -> Dictionary:
	if scheda == 201:
		return LUOGHI201
	if scheda == 203:
		return LUOGHI203
	if scheda == 210:
		return LUOGHI210
	if scheda == 213:
		return LUOGHI213
	if scheda == 214:
		return LUOGHI214
	if scheda in [298, 299]:   # la mappa di Evershade: nessun segnalino
		return {}
	if scheda == 208:
		return LUOGHI208
	if scheda == 205:
		return LUOGHI205
	if scheda == 101:
		return LUOGHI101
	if scheda == 102:
		return LUOGHI102
	if scheda == 104:
		return LUOGHI104
	if scheda == 106:
		return LUOGHI106
	if scheda == 109:
		return LUOGHI109
	if scheda == 113:
		return LUOGHI113
	if scheda == 111:
		return LUOGHI111
	if scheda == 14:
		return LUOGHI14
	if scheda == 12:
		return LUOGHI12
	if scheda == 11:
		return LUOGHI11
	if scheda == 8:
		return LUOGHI8
	if scheda == 5:
		return LUOGHI5
	return LUOGHI3 if scheda == 3 else LUOGHI

func griglia(scheda: int) -> Dictionary:
	return GRIGLIE.get(scheda, GRIGLIE[2])

func vicini(luogo: String, scheda := 1) -> Array:
	if scheda == 203 or scheda == 208 or scheda == 213:
		return esagoni_vicini(luogo)
	var out := []
	for a in (ADIACENZE214 if scheda == 214 else ADIACENZE205 if scheda == 205 else ADIACENZE201 if scheda == 201 else ADIACENZE106 if scheda == 106 else ADIACENZE104 if scheda == 104 else ADIACENZE102 if scheda == 102 else ADIACENZE101 if scheda == 101 else ADIACENZE14 if scheda == 14 else ADIACENZE12 if scheda == 12 else ADIACENZE11 if scheda == 11 else ADIACENZE8 if scheda == 8 else (ADIACENZE5 if scheda == 5 else (ADIACENZE3 if scheda == 3 else ADIACENZE))):
		if a[0] == luogo:
			out.append(a[1])
		elif a[1] == luogo:
			out.append(a[0])
	return out

## Distanza in spazi fra due luoghi della Scheda 1.
func distanza_luoghi(da: String, a: String) -> int:
	var d := {da: 0}
	var coda := [da]
	while not coda.is_empty():
		var x: String = coda.pop_front()
		if x == a:
			return d[x]
		for v in vicini(x):
			if not d.has(v):
				d[v] = d[x] + 1
				coda.append(v)
	return 99

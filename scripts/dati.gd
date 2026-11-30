## Dati fissi dell'Atto 1: Personaggi pregenerati, carte di base, Schede, Nemici.
extends Node

var copione := {}

const COLORI := [Color("3f8fd6"), Color("c9503c"), Color("4fa862"), Color("c9a53c"), Color("9a62c9")]

## Personaggi pregenerati (Manuale, capitolo 8).
const PERSONAGGI := [
	{"nome": "Yerael", "stirpe": "Alf", "prof": "Scudo di Luna", "origine": "Accademia Arcana",
		"att": {"FOR": 1, "AGI": 2, "INT": 3, "CAR": 3}, "mob": 6, "div": 4, "pf": 6, "brill": 1,
		"chiavi": ["Alf", "Antico", "Sotterraneo", "Scudo di Luna", "Magia da Battaglia", "Comando", "Arte della Guerra", "Arcano", "Cittadino", "Indagine"],
		"carte": ["B00", "B03", "B04", "B08", "B10", "B15"], "oggetti": ["Libro degli Incantesimi", "Amuleto Benedetto"]},
	{"nome": "Borvik", "stirpe": "Dwerg", "prof": "Barbaro", "origine": "Cittadino delle Terre di Mezzo",
		"att": {"FOR": 4, "AGI": 2, "INT": 2, "CAR": 1}, "mob": 4, "div": 4, "pf": 8, "brill": 3,
		"chiavi": ["Dwerg", "Piccolo", "Sotterraneo", "Barbaro", "Atletica", "Corpo a Corpo", "Tiro", "Arte", "Cittadino", "Terre di Mezzo"],
		"carte": ["B00", "B02", "B04", "B07", "B12", "B15"], "oggetti": ["Fischietto della Morte", "Poulaine Eleganti"]},
	{"nome": "Kaida", "stirpe": "Umano", "prof": "Cacciatore", "origine": "Vagabonda",
		"att": {"FOR": 2, "AGI": 3, "INT": 2, "CAR": 2}, "mob": 6, "div": 4, "pf": 6, "brill": 1,
		"chiavi": ["Umano", "Cacciatore", "Tiro", "Natura", "Vigilanza", "Rurale", "Furtività", "Selvaggio", "Orientamento"],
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
	"B00": {"nome": "Colpo", "tipo": "att", "att": "FOR", "arma": "mischia"},
	"B15": {"nome": "Tiro", "tipo": "att", "att": "AGI", "arma": "distanza"},
	"B01": {"nome": "Resistenza", "tipo": "dif", "att": "FOR", "modo": "successi", "piu": 0},
	"B02": {"nome": "Resistenza Eccezionale", "tipo": "dif", "att": "FOR", "modo": "successi", "piu": 1},
	"B03": {"nome": "Resistenza Limitata", "tipo": "dif", "modo": "fisso", "previene": 1},
	"B04": {"nome": "Schivata", "tipo": "dif", "att": "AGI", "modo": "soglia", "soglia": 1, "previene": 3},
	"B05": {"nome": "Schivata Agile", "tipo": "dif", "att": "AGI", "modo": "soglia", "soglia": 1, "previene": 5},
	"B06": {"nome": "Schivata Goffa", "tipo": "dif", "att": "AGI", "modo": "soglia", "soglia": 2, "previene": 3},
	"B07": {"nome": "Intuito in Combattimento", "tipo": "sup", "dadi": 1},
	"B08": {"nome": "Intuito Cruciale", "tipo": "sup", "dadi": 2},
	"B09": {"nome": "Intuito Minore", "tipo": "sup", "dadi": 1, "solo_reazioni": true},
	"B10": {"nome": "Comando", "tipo": "com", "raggio": 4},
	"B11": {"nome": "Comando Ispiratore", "tipo": "com", "raggio": 99},
	"B12": {"nome": "Comando Pietoso", "tipo": "com", "raggio": 1},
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

func _ready() -> void:
	var f := FileAccess.open("res://data/atto1.json", FileAccess.READ)
	if f:
		var j = JSON.parse_string(f.get_as_text())
		if j is Dictionary:
			copione = j

func vicini(luogo: String) -> Array:
	var out := []
	for a in ADIACENZE:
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

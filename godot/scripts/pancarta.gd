extends "res://scripts/obra.gd"
## The town's fair banners. ONE text and ONE look for them all (the user, 2 Dec 2026, over the banner hung across the
## Calle del Salvador at the mouth of the Calle de Cervantes: «Yo pondría el de jornadas del azafrán que ya tenemos y
## lo dejamos como editable. Y así cuando hagamos eventos modificamos todos los carteles a la vez con solo un cambio»).
##
## What they say, their letters' colours and their cloth: godot/data/pancarta.json (one edit changes them all, the bus
## station's included: estacion.gd reads its words and its cloth from here). Where the free-hanging ones hang: its
## "sitios" (this script hangs them, on ropes from wall to wall, or from an iron pole on the pavement where a site says
## "postes"). For an event at run time, Pancarta.cambiar([...])
## rewrites every banner's lines at once.

const DATA := "res://data/pancarta.json"
static var _datos: Dictionary = {}
static var _tela: StandardMaterial3D = null
static var letreros: Array = []           # every banner line in the game: [Label3D, which line]

var colgadas := 0                         # how many banners this hung (the self-test)
var postes_puestos := 0                   # the iron poles some of them hang from (the self-test)
var _letras: Array = []

## what the banners say and how they look (read once)
static func datos() -> Dictionary:
	if _datos.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATA))
		_datos = d if d is Dictionary else {"lineas": [], "tela": [0.93, 0.56, 0.16], "sitios": []}
	return _datos

static func linea(i: int) -> String:
	var ls: Array = datos().get("lineas", [])
	return String(ls[i]["texto"]) if i < ls.size() else ""

static func color(i: int) -> int:
	var ls: Array = datos().get("lineas", [])
	return String(ls[i]["color"]).hex_to_int() if i < ls.size() else 0x222222

## the cloth, the same material for every banner
static func tela() -> StandardMaterial3D:
	if _tela == null:
		var c: Array = datos().get("tela", [0.93, 0.56, 0.16])
		_tela = StandardMaterial3D.new()
		_tela.albedo_color = Color(float(c[0]), float(c[1]), float(c[2]))
		_tela.roughness = 0.9
	return _tela

## a banner's line, kept so cambiar() can reach it
static func apunta(l: Label3D, i: int) -> void:
	letreros.append([l, i])

## for an event: every banner in the game says these lines from now on
static func cambiar(lineas: Array) -> void:
	for e in letreros:
		var l = e[0]
		var i: int = e[1]
		if is_instance_valid(l) and i < lineas.size():
			(l as Label3D).text = String(lineas[i])

func _material(key) -> Material:
	if key is String and String(key) == "pancarta":
		return tela()
	return super(key)

func build(world) -> void:
	W = world
	level = 0.0
	W.add_child(self)
	letreros = letreros.filter(func(e): return is_instance_valid(e[0]))
	for s in datos().get("sitios", []):
		_colgar(s)
	_commit()

## one banner between two walls: the cloth in the middle of the span, two ropes to each wall, its words on both faces
func _colgar(s: Dictionary) -> void:
	var a := Vector2(float(s["a"][0]), float(s["a"][1]))
	var b := Vector2(float(s["b"][0]), float(s["b"][1]))
	var w: float = float(s.get("ancho", 5.0))
	var hb: float = float(s.get("alto", 4.3))
	var an: Array = s.get("anclas", [5.5, 5.5])
	var postes: Array = s.get("postes", [false, false])    # an end tied to an iron pole on the pavement, not to a wall
	var span := face(a, b, 0.0)
	var g := MapData.height((a + b) / 2.0)
	var ya := MapData.height(a) + float(an[0])
	var yb := MapData.height(b) + float(an[1])
	var x0 := (span - w) / 2.0
	var x1 := x0 + w
	var y0 := g + hb
	var y1 := y0 + 1.25
	pieces += 1
	box(x0, y0, -0.01, w, 1.25, 0.02, "pancarta")
	box(x0 - 0.004, y1 - 0.04, -0.016, w + 0.008, 0.044, 0.032, 0xe8e2d0)    # its hems, top and foot (a hair past the cloth)
	box(x0 - 0.004, y0 - 0.004, -0.016, w + 0.008, 0.044, 0.032, 0xe8e2d0)
	for e in [[0.0, ya, x0], [span, yb, x1]]:
		var ex: float = e[0]
		var ey: float = e[1]
		var cx: float = e[2]
		bar(Vector3(ex, ey, 0.0), Vector3(cx, y1 - 0.02, 0.0), 0.012, 0.012, 0x2a2a2a)
		bar(Vector3(ex, ey - 0.7, 0.0), Vector3(cx, y0 + 0.02, 0.0), 0.012, 0.012, 0x2a2a2a)
		if not (cx == x0 and bool(postes[0])) and not (cx == x1 and bool(postes[1])):
			box(ex - 0.03, ey - 0.75, -0.03, 0.06, 0.8, 0.06, 0x5a5a5a)    # the eye in the wall
	var mid := (x0 + x1) / 2.0
	for side in [1.0, -1.0]:
		for i in range(2):
			var at := Vector3(mid, y0 + (0.74 if i == 0 else 0.3), 0.028 * side)
			var l := _text(linea(i), at, 96 if i == 0 else 48, color(i), 0.0042)
			l.double_sided = false
			if side < 0.0:
				l.transform = _xf * Transform3D(Basis(Vector3.UP, PI), at)
			apunta(l, i)
			_letras.append(l)
	colgadas += 1
	home()
	for i in range(2):
		if bool(postes[i]):
			_poste(a if i == 0 else b, float(an[i]))

## an iron pole on the pavement for a banner's end: its foot on the ground, its top a little over the ropes
func _poste(p: Vector2, alto: float) -> void:
	var g := MapData.height(p)
	var h := alto + 0.45
	drum(Vector3(p.x, g - 0.2, p.y), 0.065, 0.045, h + 0.2, 0x5f6466, 10)
	drum(Vector3(p.x, g + h, p.y), 0.05, 0.0, 0.08, 0x5f6466, 10)
	box(p.x - 0.1, g - 0.02, p.y - 0.1, 0.2, 0.05, 0.2, 0x6b6f70)
	solid(Vector3(p.x, g + h / 2.0, p.y), Vector3(0.14, h, 0.14))
	postes_puestos += 1

## the words this script hung (the self-test)
func letras() -> Array:
	return _letras

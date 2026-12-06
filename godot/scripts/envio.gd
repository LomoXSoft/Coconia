extends RefCounted
## Caches that come inside the package (the user, 5 Dec 2026: "la instalación tanto en PC como en android es rapidísima
## pero la carga muy lenta. No se podrían "instalar" más cosas y quitarlas de la carga?"). The ground cut to the relief
## (world.gd), the dry plants (matojos.gd) and, on Android, the houses' meshes (lotes.gd) are made by the package makers
## (tools/caches_envio.py) and travel in res://envio/. A game whose own cache in user:// is missing or does not fit
## copies the shipped one there ONCE (a phone's first start built all three, a good part of its minutes), and reads it
## as ever: nothing changes in how they are read, nor in what is drawn.
##
## - the shipped ground and plants carry the same fingerprint as the game's own (the map's, their version): they fit or not;
## - the houses' carry ship_key() (lotes.gd), made of res://envio/sello.txt, written by the same run of the tool that
##   made them from the same scripts, plus the renderer, packed or not, the engine and the game's version;
## - each shipped file is copied once per sello (user://envio.txt): a copy that did not fit is not copied again;
## - never in the editor (its res://envio/ may be old), nor in the self-test, unless `--envio-prueba`, which uses its own
##   names in user:// ("envio_prueba_*"), so the real caches are not touched, and acts as a first start of a package.

const DIR := "res://envio/"
const DONE := "user://envio.txt"
const CHUNK := 4 * 1048576

static var trying: bool = OS.get_cmdline_user_args().has("--envio-prueba")
static var _sello := "?"

## where the game keeps its own copy of a cache (`name` as "ground.cache")
static func user_path(name: String) -> String:
	return "user://" + ("envio_prueba_" if trying else "") + name

## the package's mark ("" if there is none: then nothing shipped is used)
static func sello() -> String:
	if _sello == "?":
		_sello = ""
		if (not OS.has_feature("editor") or trying or OS.get_cmdline_user_args().has("--cache-envio")) and FileAccess.file_exists(DIR + "sello.txt"):
			var f := FileAccess.open(DIR + "sello.txt", FileAccess.READ)
			if f != null:
				_sello = f.get_as_text().strip_edges()
	return _sello

## the shipped `name` copied to user_path(name), if there is one and it was not copied before for this package: true
## if it was (then read it again)
static func fetch(name: String) -> bool:
	if sello() == "" or OS.get_cmdline_user_args().has("--sin-envio"):
		return false
	var src := DIR + name
	if not FileAccess.file_exists(src):
		return false
	var mark := name + " " + sello()
	var done := ""
	if FileAccess.file_exists(_done_path()):
		done = FileAccess.get_file_as_string(_done_path())
	if mark in done.split("\n"):
		return false
	var t0 := Time.get_ticks_msec()
	var dst := user_path(name)
	var ok := _copy(src, dst + ".tmp")
	var d := DirAccess.open("user://")
	if ok and d != null:
		if d.file_exists(dst.get_file()):
			d.remove(dst.get_file())
		ok = d.rename(dst.get_file() + ".tmp", dst.get_file()) == OK
	elif d != null:
		d.remove(dst.get_file() + ".tmp")
	var f := FileAccess.open(_done_path(), FileAccess.WRITE)
	if f != null:
		f.store_string(done.strip_edges() + ("\n" if done.strip_edges() != "" else "") + mark + "\n")
	if OS.get_cmdline_user_args().has("--timing"):
		print("envio: %s copied from the package in %d ms (%s)" % [name, Time.get_ticks_msec() - t0, "ok" if ok else "FAILED"])
	return ok

static func _done_path() -> String:
	return "user://envio_prueba.txt" if trying else DONE

static func _copy(src: String, dst: String) -> bool:
	var a := FileAccess.open(src, FileAccess.READ)
	var b := FileAccess.open(dst, FileAccess.WRITE)
	if a == null or b == null:
		return false
	var left := a.get_length()
	while left > 0:
		var n := mini(CHUNK, left)
		b.store_buffer(a.get_buffer(n))
		left -= n
	var whole := a.get_error() == OK or a.get_error() == ERR_FILE_EOF
	whole = whole and b.get_error() == OK
	b.close()
	return whole

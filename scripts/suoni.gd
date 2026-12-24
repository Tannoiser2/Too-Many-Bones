class_name Suoni
extends Node
## Suoni brevi (dadi, colpi, passi). Si spengono dalle Opzioni.

static var io: Suoni = null
static var acceso := true
var lettori: Array = []
var k := 0

func _ready() -> void:
	io = self
	for q in 6:
		var a := AudioStreamPlayer.new()
		a.volume_db = -9
		add_child(a)
		lettori.append(a)

static func fai(n: String, tono := 1.0) -> void:
	if not acceso or io == null or not io.is_inside_tree(): return
	var p := "res://assets/suoni/%s.wav" % n
	if not ResourceLoader.exists(p): return
	var a: AudioStreamPlayer = io.lettori[io.k]
	io.k = (io.k + 1) % io.lettori.size()
	a.stream = load(p)
	a.pitch_scale = tono * randf_range(0.94, 1.06)
	a.play()

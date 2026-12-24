class_name Dadi2D
extends Control
## Tiro di dadi fuori dal tappeto (addestramento, scassi, freccette): i dadi girano e si fermano.

var titolo := ""
var dadi: Array = []      # [[facce, indice], ...]
var t := 0.0
var dur := 0.7
var note := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func tira(tit: String, d: Array, durata := 0.7, n := "") -> void:
	titolo = tit
	dadi = d
	dur = maxf(0.05, durata)
	note = n
	t = 0.0
	visible = true
	Suoni.fai("dadi")
	queue_redraw()

func _process(d: float) -> void:
	if visible and t < dur + 0.1:
		t += d
		queue_redraw()

func _draw() -> void:
	if dadi.is_empty(): return
	var n := dadi.size()
	var l := clampf((size.x - 60) / n - 14, 34, 110)
	var w := maxf(n * (l + 14) + 50, 380)
	var r := Rect2((size.x - w) / 2, size.y / 2 - l / 2 - 62, w, l + 112 + (34 if note != "" else 0))
	Stile.foglio(self, r.grow(12))
	Stile.scrivi(self, Rect2(r.position + Vector2(20, 12), Vector2(w - 40, 40)), titolo, 28, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
	var x := r.position.x + (w - n * (l + 14) + 14) / 2
	for k in n:
		var q := clampf(t / (dur * (0.65 + 0.35 * (k + 1) / n)), 0, 1)
		var i: int = dadi[k][1] if q >= 1 else int(t * 17 + k * 2) % 6
		var c := Vector2(x + l / 2, r.position.y + 62 + l / 2 - absf(sin(q * PI * 2.0)) * 26 * (1 - q))
		draw_set_transform(c, (1 - q) * 5.0 * (1 if k % 2 == 0 else -1))
		Stile.faccia_in(self, dadi[k][0][i], Rect2(-l / 2, -l / 2, l, l))
		x += l + 14
	draw_set_transform(Vector2.ZERO)
	if note != "" and t > dur: Stile.scrivi(self, Rect2(r.position.x + 20, r.end.y - 50, w - 40, 42), note, 20, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)

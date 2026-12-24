class_name Stanza
extends RefCounted
## Il cartello con i codici QR: uno per i telefoni, uno per chi gioca da casa.

static func disegna(par: Control, rete: Rete, g = null, alto := 60.0) -> void:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	par.add_child(c)
	var W: float = par.size.x if par.size.x > 0 else g.size.x
	var H: float = par.size.y if par.size.y > 0 else g.size.y
	var l := minf(330, H - alto - 330)
	var x := W / 2 - l - 60
	c.draw.connect(func():
		Stile.foglio(c, Rect2(W / 2 - l - 130, alto - 34, l * 2 + 260, l + 236))
		Stile.targa(c, Rect2(W / 2 - 270, alto - 22, 540, 86), "Stanza  %s" % rete.codice, 38)
		Stile.scrivi(c, Rect2(x, alto + 72 + l, l, 32), "Telefono", 26, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		Stile.scrivi(c, Rect2(x - 20, alto + 104 + l, l + 40, 60), "Il tavolo resta qui: dal telefono voti, scegli carte, dadi e mosse.", 18, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_CENTER)
		Stile.scrivi(c, Rect2(W / 2 + 60, alto + 72 + l, l, 32), "Da casa", 26, Stile.INCHIOSTRO, "titolo", HORIZONTAL_ALIGNMENT_CENTER, 0.5)
		Stile.scrivi(c, Rect2(W / 2 + 40, alto + 104 + l, l + 40, 60), "Il gioco completo su un altro computer o iPad, anche lontano.", 18, Stile.INCHIOSTRO, "testo", HORIZONTAL_ALIGNMENT_CENTER))
	for k in 2:
		var q := Qr.new()
		q.position = Vector2(x + k * (l + 120), alto + 66)
		q.size = Vector2(l, l)
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		q.bit = rete.qr(rete.url_tel if k == 0 else rete.url_casa)
		c.add_child(q)
		var t := Tessera.new("legno", "Copia il link")
		t.dim = 17
		t.position = Vector2(x + k * (l + 120) + l / 2 - 90, alto + 160 + l)
		t.size = Vector2(180, 36)
		t.premuta.connect(func(_t): rete.copia(rete.url_tel if k == 0 else rete.url_casa))
		par.add_child(t)

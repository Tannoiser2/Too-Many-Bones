class_name Archivio
extends RefCounted
## Salvataggi sul dispositivo: memoria del browser nella versione web, cartella dell'utente altrove.

static func scrivi(k: String, t: String, rete: Rete = null) -> void:
	if rete and rete.web:
		rete.salva("tmb_" + k, t)
		return
	var f := "user://%s.json" % k
	if t == "":
		if FileAccess.file_exists(f): DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
		return
	var x := FileAccess.open(f, FileAccess.WRITE)
	if x: x.store_string(t)

static func leggi(k: String, rete: Rete = null) -> Dictionary:
	var t := ""
	if rete and rete.web: t = rete.carica("tmb_" + k)
	else:
		var f := "user://%s.json" % k
		if FileAccess.file_exists(f): t = FileAccess.get_file_as_string(f)
	return decodifica(t)

static func decodifica(t: String) -> Dictionary:
	if t == "": return {}
	var d = JSON.parse_string(t)
	if not d is Dictionary or not d.has("cfg") or not d.has("reg"): return {}
	return {"cfg": cfg(d.cfg), "reg": registro(d.reg), "giorno": int(d.get("giorno", 1)), "prog": int(d.get("prog", 0)), "codice": str(d.get("codice", ""))}

static func cfg(c: Dictionary) -> Dictionary:
	var r := c.duplicate(true)
	r["seme"] = int(c.seme)
	r["livello"] = int(c.get("livello", 0))
	return r
static func registro(l: Array) -> Array:
	var r := []
	for x in l: r.append((x as Array).map(func(z): return int(z)))
	return r

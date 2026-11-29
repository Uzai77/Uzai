extends RefCounted
## Bilibili-Suche für den Bereich Videos (Punkt 8/54, Quelle „Bilibili“).
##
## Gefragt wird die Such-Schnittstelle von Bilibili (Web-API, ohne Anmeldung). Sie liefert
## Kennung (BV…), Titel, Cover, UP und Länge; abgespielt wird danach über yt-dlp und mpv, so
## wie YouTube-Videos auch. Ohne Ergebnis oder ohne Netz bleibt die Liste leer und Uzai zeigt
## seinen Hinweis – nichts wird geraten.

const SUCHE := "https://api.bilibili.com/x/web-interface/wbi/search/type"
static var KOPF := PackedStringArray([
	"User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
	"Referer: https://www.bilibili.com/", "Accept: application/json"])
const MAX := 20

static var _tag := RegEx.create_from_string("<[^>]+>")


## Suche nach q; Ergebnis wie bei den YouTube-Einträgen, nur mit eigener Adresse.
static func suche(q: String, anzahl := MAX) -> Array:
	var wort := q.strip_edges()
	if wort == "":
		return []
	var url := "%s?search_type=video&keyword=%s&page=1&page_size=%d" % [SUCHE, wort.uri_encode(), anzahl]
	var r: Dictionary = await Net.get_json(url, KOPF)
	if not bool(r.get("ok", false)):
		return []
	var ganz: Variant = r.get("data")
	if not (ganz is Dictionary):
		return []
	var daten: Dictionary = ganz
	var innen: Variant = daten.get("data")
	var liste: Variant = (innen as Dictionary).get("result") if innen is Dictionary else null
	if not (liste is Array):
		return []
	var out: Array = []
	for e in liste:
		if not (e is Dictionary):
			continue
		var bvid := str((e as Dictionary).get("bvid", ""))
		if bvid == "":
			continue
		out.append({
			"id": bvid,
			"title": _text(str((e as Dictionary).get("title", ""))),
			"channel": _text(str((e as Dictionary).get("author", ""))),
			"channel_id": "",
			"duration": _dauer(str((e as Dictionary).get("duration", ""))),
			"views": int((e as Dictionary).get("play", 0)) if str((e as Dictionary).get("play", "")).is_valid_int() else 0,
			"thumb": _bild(str((e as Dictionary).get("pic", ""))),
			"url": "https://www.bilibili.com/video/" + bvid,
			"short": false,
			"live": false,
			"source": "bilibili",
		})
	return out.slice(0, anzahl)


## Titel und Namen kommen mit <em>-Markierungen und HTML-Entitäten.
static func _text(s: String) -> String:
	var t := _tag.sub(s, "", true)
	return t.replace("&amp;", "&").replace("&lt;", "<").replace("&gt;", ">").replace("&quot;", "\"").replace("&#39;", "'").strip_edges()


## Cover: Bilibili liefert „//i0.hdslb.com/…“ oder http://; Uzai lädt nur https.
static func _bild(s: String) -> String:
	var u := s.strip_edges()
	if u.begins_with("//"):
		return "https:" + u
	if u.begins_with("http://"):
		return "https://" + u.substr(7)
	return u


## „12:34“ oder „1:02:03“ in Sekunden; kaputt: 0.
static func _dauer(s: String) -> int:
	var teile := s.strip_edges().split(":")
	var sek := 0
	for t in teile:
		if not t.is_valid_int():
			return 0
		sek = sek * 60 + int(t)
	return sek

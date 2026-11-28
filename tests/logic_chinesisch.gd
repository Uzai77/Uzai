extends Node
## 简体中文 (Punkte 8, 54): der Katalog ist vollständig, die Platzhalter stimmen, und Datum,
## Betrag, Tausendertrennung, Mehrzahl, Land und die Kennungen für fremde Dienste sind chinesisch.
## Reine Logik ohne Oberfläche – läuft überall, wo die anderen Logik-Proben laufen.
## Aufruf: godot --headless --path . res://tests/logic_chinesisch.tscn

const Lang := preload("res://src/core/lang.gd")

var fails := 0


func check(cond: bool, what: String) -> void:
	if cond:
		print("  ok   ", what)
	else:
		fails += 1
		print("  FAIL ", what)


func _ready() -> void:
	print("Katalog")
	var de: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/en.json"))
	var zh: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://i18n/zh.json"))
	check(de is Dictionary and zh is Dictionary, "beide Kataloge lesbar")
	if de is Dictionary and zh is Dictionary:
		var quelle: Dictionary = de
		var ziel: Dictionary = zh
		var fehlt: Array = []
		for k in quelle:
			if not ziel.has(k):
				fehlt.append(k)
		check(fehlt.is_empty(), "jeder deutsche Eintrag übersetzt (%d fehlen: %s)" % [fehlt.size(), str(fehlt.slice(0, 5))])
		check(ziel.size() >= quelle.size(), "kein Eintrag verloren (%d)" % ziel.size())
		var leer: Array = []
		var slots: Array = []
		var umlaut: Array = []
		for k in ziel:
			var src := str(k)
			var dst := str(ziel[k])
			if dst.strip_edges() == "":
				leer.append(src)
			if _slots(src) != _slots(dst) and not dst.contains("{0}") and not dst.contains("{1}") and not dst.contains("{2}"):
				slots.append(src)
			if _umlaut(dst):
				umlaut.append(src)
		check(leer.is_empty(), "keine leeren Texte (%d)" % leer.size())
		check(slots.is_empty(), "gleiche Platzhalter (%d abweichend: %s)" % [slots.size(), str(slots.slice(0, 4))])
		check(umlaut.is_empty(), "keine deutschen Umlaute in den Texten (%d: %s)" % [umlaut.size(), str(umlaut.slice(0, 4))])

	print("Formate (简体中文)")
	Lang.apply("zh")
	check(Lang.own_name() == "简体中文", "eigener Name: %s" % Lang.own_name())
	check(Lang.date_text(22, 10) == "10月22日", "Tag und Monat: %s" % Lang.date_text(22, 10))
	check(Lang.date_text(2, 10, 2026) == "2026年10月2日", "Datum mit Jahr: %s" % Lang.date_text(2, 10, 2026))
	check(Lang.date_text(2, 10, 2026, false, true) == "2026-10-02", "Datum eindeutig: %s" % Lang.date_text(2, 10, 2026, false, true))
	check(Lang.month_year(3, 2019) == "2019年3月", "Monat und Jahr: %s" % Lang.month_year(3, 2019))
	check(Lang.dec("3.5 GB") == "3.5 GB", "Kommazahl: %s" % Lang.dec("3.5 GB"))
	check(Lang.tausender(41237) == "41,237", "Tausendertrennung: %s" % Lang.tausender(41237))
	check(Lang.betrag(1249, "CNY") == "¥12.49", "Betrag: %s" % Lang.betrag(1249, "CNY"))
	check(Lang.betrag(1249, "EUR") == "€12.49", "Euro: %s" % Lang.betrag(1249, "EUR"))
	check(Lang.land_fuer("auto", "zh", "zh_CN") == "CN" and Lang.land_fuer("auto", "zh", "") == "CN"
			and Lang.land_fuer("auto", "zh", "zh_TW") == "TW" and Lang.land_fuer("US", "zh", "zh_CN") == "US",
			"Land: China, eigene Wahl geht vor (%s)" % Lang.land_fuer("auto", "zh", "zh_CN"))
	check(Lang.api("steam") == "schinese" and Lang.api("tmdb") == "zh-CN" and str(Lang.api("accept")).begins_with("zh-CN"),
			"Kennungen für Steam, TMDB, Accept-Language")
	check(str(TranslationServer.translate("Einstellungen")) == "设置", "„Einstellungen“ → %s" % TranslationServer.translate("Einstellungen"))
	check(str(TranslationServer.translate("Läuft: Bohemian Rhapsody")) == "正在玩：Bohemian Rhapsody",
			"Muster mit Namen: %s" % TranslationServer.translate("Läuft: Bohemian Rhapsody"))
	check(str(TranslationServer.translate("Weiterschauen  ·  noch 18 Min.")) == "继续观看  ·  还剩 18 分钟",
			"Zeile mit ·: %s" % TranslationServer.translate("Weiterschauen  ·  noch 18 Min."))
	var zahl := Lang.count(3, "Spiel", "Spiele")
	check(zahl.begins_with("3 ") and not zahl.contains("Spiele"), "Mehrzahl: %s" % zahl)
	Lang.release()
	TranslationServer.set_locale("de")
	check(Lang.own_name() == "Deutsch", "zurück auf Deutsch")

	print("")
	print("Ergebnis: %s" % ("alles ok" if fails == 0 else "%d Fehler" % fails))
	get_tree().quit(1 if fails > 0 else 0)


## Platzhalter der Reihe nach (%s, %d, %.1f …), ohne %%.
static func _slots(s: String) -> Array:
	var out: Array = []
	var i := 0
	while i < s.length():
		if s[i] == "%":
			var j := Lang._slot_end(s, i)
			if j > i:
				out.append(s.substr(i, j - i))
				i = j
				continue
		i += 1
	return out


static func _umlaut(s: String) -> bool:
	for ch in ["ä", "ö", "ü", "Ä", "Ö", "Ü", "ß"]:
		if s.contains(ch):
			return true
	return false

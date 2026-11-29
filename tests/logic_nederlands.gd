extends Node
## Nederlandse catalogus, opmaak en taalkeuzes testen.
## Uitvoering: godot --headless --path . res://tests/logic_nederlands.tscn

const Lang := preload("res://src/core/lang.gd")

var fails := 0


func check(cond: bool, what: String) -> void:
	if cond:
		print("  ok   ", what)
	else:
		fails += 1
		print("  FAIL ", what)


func _ready() -> void:
	print("Catalogus")

	var en: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://i18n/en.json")
	)
	var nl: Variant = JSON.parse_string(
		FileAccess.get_file_as_string("res://i18n/nl.json")
	)

	check(en is Dictionary and nl is Dictionary, "beide catalogi leesbaar")

	if en is Dictionary and nl is Dictionary:
		var source: Dictionary = en
		var target: Dictionary = nl
		var missing: Array = []

		for key in source:
			if not target.has(key):
				missing.append(key)

		check(
			missing.is_empty(),
			"elke Duitse/Engelse invoer vertaald (%d ontbreekt)" % missing.size()
		)

		check(target.size() >= source.size(), "geen invoer verloren")

		var empty: Array = []

		for key in target:
			if str(target[key]).strip_edges() == "":
				empty.append(key)

		check(empty.is_empty(), "geen lege teksten")

	print("")
	print("Nederlandse opmaak")

	Lang.apply("nl")

	check(Lang.own_name() == "Nederlands",
		"naam: %s" % Lang.own_name())

	check(Lang.land_fuer("auto", "nl", "nl_NL") == "NL",
		"land: Nederland")

	check(Lang.api("steam") == "dutch",
		"Steam-landinstelling: dutch")

	check(Lang.api("tmdb") == "nl-NL",
		"TMDB-landinstelling: nl-NL")

	check(Lang.api("spotify") == "nl_NL",
		"Spotify-landinstelling: nl_NL")

	check(str(Lang.api("accept")).begins_with("nl"),
		"Accept-Language begint met nl")

	check(Lang.waehrung_fuer("NL") == "EUR",
		"munt: EUR")

	check(Lang.waehrung_zeichen("EUR") == "€",
		"muntteken: €")

	check(Lang.betrag(1249, "EUR") == "€12,49",
		"bedrag: %s" % Lang.betrag(1249, "EUR"))

	check(Lang.tausender(41237) == "41.237",
		"duizendtalscheiding: %s" % Lang.tausender(41237))

	Lang.release()
	TranslationServer.set_locale("de")

	check(Lang.own_name() == "Deutsch",
		"terug naar Duits")

	print("")
	print("Resultaat: %s" % (
		"alles ok" if fails == 0 else "%d fouten" % fails
	))

	get_tree().quit(1 if fails > 0 else 0)

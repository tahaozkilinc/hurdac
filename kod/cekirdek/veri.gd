class_name Veri
extends RefCounted
## Fiyat, denge ve arac tanimlari. Hepsi res://veri altindaki JSON dosyalarindan okunur,
## boylece dengeyi degistirmek icin koda dokunmak gerekmez.

static var _onbellek: Dictionary = {}


static func ekonomi() -> Dictionary:
	return _oku("ekonomi")


static func parcalar() -> Dictionary:
	return _oku("parcalar")


static func araclar() -> Dictionary:
	return _oku("araclar")


static func sivilar() -> Dictionary:
	return _oku("sivilar")


static func yukseltmeler() -> Dictionary:
	return _oku("yukseltmeler")


static func ilanlar() -> Dictionary:
	return _oku("ilanlar")


static func gorevler() -> Dictionary:
	return _oku("gorevler")


static func _oku(ad: String) -> Dictionary:
	if _onbellek.has(ad):
		return _onbellek[ad]
	var yol := "res://veri/%s.json" % ad
	var sonuc: Variant = JSON.parse_string(FileAccess.get_file_as_string(yol))
	if not sonuc is Dictionary:
		push_error("Veri dosyasi okunamadi: " + yol)
		sonuc = {}
	_onbellek[ad] = sonuc
	return sonuc

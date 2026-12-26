class_name Kayit
extends RefCounted
## Otomatik ve yedekli kayit. Dosya: baslik satiri, ozet (sha256), JSON.
## Yazarken once gecici dosyaya yazilir ve geri okunup dogrulanir, sonra eski kayit yedege cekilir.
## Okurken bozuk dosya atlanir: ana kayit, yarim kalmis yazma, onceki kayit, oturum basi yedegi.

const BASLIK := "HURDA1"

enum Kaynak { YOK, ANA, YEDEK, BOZUK }

var kaynak := Kaynak.YOK
var _yol: String
## Ana dosyanin saglam oldugu bu oturumda goruldu; her kayitta yeniden okunmaz.
var _ana_saglam := false


## ad bossa kayit kapalidir (test ve vitrin icin).
func _init(ad: String = "kayit") -> void:
	_yol = "" if ad == "" else "user://%s.json" % ad


func acik() -> bool:
	return _yol != ""


func _yollar() -> Array[String]:
	return [_yol, _yol + ".yeni", _yol + ".yedek1", _yol + ".yedek2"]


func yaz(veri: Dictionary) -> bool:
	if not acik():
		return false
	var metin := JSON.stringify(veri, "", true, true)
	var gecici := _yol + ".yeni"
	var d := FileAccess.open(gecici, FileAccess.WRITE)
	if d == null:
		return false
	var tam := "%s\n%s\n%s" % [BASLIK, metin.sha256_text(), metin]
	d.store_string(tam)
	d.close()
	if FileAccess.get_file_as_string(gecici) != tam:
		return false
	# Yalnizca saglam bir kayit yedegin yerine gecebilir
	if _ana_saglam or not _dosya_oku(_yol).is_empty():
		DirAccess.rename_absolute(_yol, _yol + ".yedek1")
	_ana_saglam = DirAccess.rename_absolute(gecici, _yol) == OK
	return _ana_saglam


## Bulunan en yeni saglam kaydi verir; hic yoksa bos sozluk. "kaynak" nereden okundugunu soyler.
func oku() -> Dictionary:
	kaynak = Kaynak.YOK
	_ana_saglam = false
	if not acik():
		return {}
	var bozuk_var := false
	for y in _yollar():
		if not FileAccess.file_exists(y):
			continue
		var veri := _dosya_oku(y)
		if veri.is_empty():
			bozuk_var = true
			continue
		_ana_saglam = y == _yol
		kaynak = Kaynak.YEDEK if bozuk_var or y.contains(".yedek") else Kaynak.ANA
		return veri
	if bozuk_var:
		kaynak = Kaynak.BOZUK
	return {}


## Oturum basinda bir kez: son saglam kaydin ayri bir kopyasini tutar.
func oturum_yedegi() -> void:
	if acik() and not _dosya_oku(_yol).is_empty():
		DirAccess.copy_absolute(_yol, _yol + ".yedek2")


func sil() -> void:
	_ana_saglam = false
	for y in _yollar():
		if FileAccess.file_exists(y):
			DirAccess.remove_absolute(y)


static func _dosya_oku(yol: String) -> Dictionary:
	if not FileAccess.file_exists(yol):
		return {}
	var ham := FileAccess.get_file_as_bytes(yol).get_string_from_utf8()
	var p := ham.split("\n", true, 2)
	if p.size() != 3 or p[0] != BASLIK or p[1] != p[2].sha256_text():
		return {}
	var sonuc: Variant = JSON.parse_string(p[2])
	return sonuc if sonuc is Dictionary else {}

class_name Isletme
extends RefCounted
## Oyunun kurallari: para, raf, balyalar, sivi stogu. 3B sahne yalnizca bu sinifa haber verir.
## Sahneden bagimsiz oldugu icin denge benzetimi (5. asama) ayni kodu kullanabilir.

signal para_degisti(yeni: int, fark: int)
signal stok_degisti

var zar := RandomNumberGenerator.new()
var para: int
## Raftaki parcalar: {kimlik, tur, durum, deger}
var raf: Array[Dictionary] = []
## Balyalar: {kg, deger}
var balyalar: Array[Dictionary] = []
## ad -> litre
var sivi_stogu: Dictionary = {}
var arac: AracKaydi


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum
	else:
		zar.randomize()
	para = int(Veri.ekonomi()["baslangic_parasi"])


func raf_kapasitesi() -> int:
	return int(Veri.ekonomi()["alan"]["raf_kapasitesi"])


func balya_kapasitesi() -> int:
	return int(Veri.ekonomi()["alan"]["balya_kapasitesi"])


func rafta_yer_var() -> bool:
	return raf.size() < raf_kapasitesi()


func balyaya_yer_var() -> bool:
	return balyalar.size() < balya_kapasitesi()


## Yeni araci uretir. Oyuncu parasiz ve stoksuz kaldiysa alabilecegi fiyata arac gelir,
## boylece oyun kilitlenmez.
func yeni_arac(tur: String = "binek") -> AracKaydi:
	var ust_sinir := -1
	if stok_degeri() == 0:
		ust_sinir = para
	return AracKaydi.uret(tur, zar, ust_sinir)


func satin_al(kayit: AracKaydi, fiyat: int) -> bool:
	if fiyat > para or arac != null:
		return false
	arac = kayit
	_para_ekle(-fiyat)
	return true


## Sivi bosaltmayi ilerletir. Bittiyse true doner.
func sivi_bosalt(ad: String, sure: float) -> bool:
	var s: Dictionary = arac.sivilar[ad]
	if s["bosaldi"]:
		return false
	s["ilerleme"] = minf(1.0, s["ilerleme"] + sure / float(Veri.sivilar()[ad]["sure_sn"]))
	if s["ilerleme"] < 1.0:
		return false
	s["bosaldi"] = true
	sivi_stogu[ad] = sivi_stogu.get(ad, 0.0) + s["litre"]
	stok_degisti.emit()
	return true


## Parca sokumunu ilerletir. Bittiyse parca rafa girer ve true doner.
func parca_sok(kimlik: String, sure: float) -> bool:
	if not arac.sokulebilir_mi(kimlik) or not rafta_yer_var():
		return false
	var p: Dictionary = arac.parcalar[kimlik]
	p["ilerleme"] = minf(1.0, p["ilerleme"] + sure / float(Veri.parcalar()[p["tur"]]["sure_sn"]))
	if p["ilerleme"] < 1.0:
		return false
	p["sokuldu"] = true
	raf.append({"kimlik": kimlik, "tur": p["tur"], "durum": p["durum"], "deger": arac.parca_degeri(kimlik)})
	stok_degisti.emit()
	return true


func beklenen_ceza() -> int:
	return 0 if arac == null else arac.dolu_sivilar().size() * int(Veri.ekonomi()["cevre_cezasi_sivi_basina"])


## Pres isini bitirir: balya uretir, sivi kaldiysa cezayi keser. Sonuc: {kg, deger, ceza}
func presle() -> Dictionary:
	var kg := arac.kalan_kg()
	var deger := int(snappedf(kg * float(Veri.ekonomi()["metal_fiyatlari_tl_kg"]["demir"]), 10))
	var ceza := mini(beklenen_ceza(), para)
	balyalar.append({"kg": kg, "deger": deger, "renk": arac.renk})
	arac = null
	if ceza > 0:
		_para_ekle(-ceza)
	stok_degisti.emit()
	return {"kg": kg, "deger": deger, "ceza": ceza}


func raf_degeri() -> int:
	return raf.reduce(func(t: int, p: Dictionary) -> int: return t + p["deger"], 0)


func balya_degeri() -> int:
	return balyalar.reduce(func(t: int, b: Dictionary) -> int: return t + b["deger"], 0)


func sivi_degeri() -> int:
	var toplam := 0.0
	for ad: String in sivi_stogu:
		toplam += float(sivi_stogu[ad]) * float(Veri.sivilar()[ad]["tl_litre"])
	return int(snappedf(toplam, 10))


func sivi_litresi() -> float:
	var toplam := 0.0
	for ad: String in sivi_stogu:
		toplam += sivi_stogu[ad]
	return toplam


func stok_degeri() -> int:
	return raf_degeri() + balya_degeri() + sivi_degeri()


func parcalari_sat() -> int:
	var tutar := raf_degeri()
	raf.clear()
	_satisi_bitir(tutar)
	return tutar


func balyalari_sat() -> int:
	var tutar := balya_degeri()
	balyalar.clear()
	_satisi_bitir(tutar)
	return tutar


func sivilari_sat() -> int:
	var tutar := sivi_degeri()
	sivi_stogu.clear()
	_satisi_bitir(tutar)
	return tutar


func _satisi_bitir(tutar: int) -> void:
	stok_degisti.emit()
	if tutar > 0:
		_para_ekle(tutar)


func _para_ekle(tutar: int) -> void:
	para += tutar
	para_degisti.emit(para, tutar)

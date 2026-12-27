class_name Ihale
extends RefCounted
## Toplu arac ihalesi. Belirli araliklarla acilir; oyuncu girince rakiplerle canli yarisir.
## Son teklifi veren, sayac bitince kazanir. Para yalniz kazaninca odenir.

signal degisti
signal acildi
signal bitti(kazandi: bool, fiyat: int)

enum Asama { YOK, ACIK, CANLI }

var zar := RandomNumberGenerator.new()
var asama := Asama.YOK
## Sonraki ihaleye kadar gecen sure
var sayac := 0.0
var kalan := 0.0
var araclar: Array[AracKaydi] = []
var deger := 0
var fiyat := 0
## -1 kimse, 0 oyuncu, 1.. rakip
var lider := -1
var geri_sayim := 0.0
var _sinirlar: Array[int] = []
var _rakip_sayaci := 0.0


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum + 32452843
	else:
		zar.randomize()


static func ayar() -> Dictionary:
	return Veri.gorevler()["ihale"]


func ac() -> void:
	var a := ayar()
	araclar.clear()
	var turler: Dictionary = a["turler"]
	var toplam: float = turler.values().reduce(func(t: float, b: float) -> float: return t + b, 0.0)
	for n in zar.randi_range(int(a["arac_adedi"][0]), int(a["arac_adedi"][1])):
		var x := zar.randf() * toplam
		for tur: String in turler:
			x -= float(turler[tur])
			if x < 0.0:
				araclar.append(AracKaydi.uret(tur, zar))
				break
	var d := 0.0
	for k in araclar:
		d += k.kalan_parca_degeri() + float(k.tanim()["govde_kg"]) * float(Piyasa.metaller()["demir"]["tl_kg"])
	deger = int(snappedf(d, 500))
	fiyat = int(snappedf(d * float(a["acilis_orani"]), 500))
	lider = -1
	_sinirlar.clear()
	for r in a["rakipler"].size():
		_sinirlar.append(int(d * zar.randf_range(a["rakip_siniri"][0], a["rakip_siniri"][1])))
	asama = Asama.ACIK
	kalan = float(a["acik_sn"])
	acildi.emit()
	degisti.emit()


func artis() -> int:
	return maxi(500, int(snappedf(deger * float(ayar()["artis_orani"]), 500)))


func sonraki_teklif() -> int:
	return fiyat if lider < 0 else fiyat + artis()


func gir() -> void:
	if asama != Asama.ACIK:
		return
	asama = Asama.CANLI
	geri_sayim = float(ayar()["sayac_sn"]) * 1.5
	_rakip_bekle()
	degisti.emit()


func teklif_ver(i: Isletme) -> bool:
	if asama != Asama.CANLI or lider == 0 or i.para < sonraki_teklif():
		return false
	fiyat = sonraki_teklif()
	lider = 0
	geri_sayim = float(ayar()["sayac_sn"])
	_rakip_bekle()
	degisti.emit()
	return true


func kapat() -> void:
	asama = Asama.YOK
	sayac = 0.0
	araclar = []
	degisti.emit()


func _rakip_bekle() -> void:
	_rakip_sayaci = zar.randf_range(ayar()["rakip_bekleme_sn"][0], ayar()["rakip_bekleme_sn"][1])


func ilerlet(sn: float, i: Isletme) -> void:
	match asama:
		Asama.YOK:
			if i.seviyeler[ayar()["gerek"]] == 0 or not i.bekleyen.is_empty():
				return
			sayac += sn
			if sayac >= float(ayar()["ara_sn"]):
				ac()
		Asama.ACIK:
			kalan -= sn
			if kalan <= 0.0:
				kapat()
		Asama.CANLI:
			geri_sayim -= sn
			_rakip_sayaci -= sn
			if _rakip_sayaci <= 0.0:
				_rakip_bekle()
				_rakip_teklifi()
			if geri_sayim <= 0.0:
				_bitir(i)


func _rakip_teklifi() -> void:
	var istekli: Array[int] = []
	for r in _sinirlar.size():
		if lider != r + 1 and _sinirlar[r] >= sonraki_teklif():
			istekli.append(r + 1)
	if istekli.is_empty() or lider > 0 and zar.randf() < 0.5:
		return
	fiyat = sonraki_teklif()
	lider = istekli[zar.randi() % istekli.size()]
	geri_sayim = float(ayar()["sayac_sn"])
	degisti.emit()


func _bitir(i: Isletme) -> void:
	# Teklif ile bitis arasinda para baska yere harcanmis olabilir
	var kazandi := lider == 0 and i.para >= fiyat
	var tutar := fiyat
	if kazandi:
		i.istatistik["ihale"] += 1
		i.bekleyen.append_array(araclar)
		i._para_ekle(-tutar)
	kapat()
	bitti.emit(kazandi, tutar)

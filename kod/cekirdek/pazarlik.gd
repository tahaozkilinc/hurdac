class_name Pazarlik
extends RefCounted
## Satici ile pazarlik. Saticinin gizli bir taban fiyati vardir; cok dusuk teklif onu kizdirir.

enum Sonuc { KABUL, KARSI_TEKLIF, VAZGECTI }

var arac: AracKaydi
var guncel_fiyat: int
var tur_sayisi: int = 0
var bitti: bool = false


func _init(kayit: AracKaydi) -> void:
	arac = kayit
	guncel_fiyat = kayit.istenen


## Oyuncunun secebilecegi teklifler (guncel fiyata gore).
func teklifler() -> Array[int]:
	var liste: Array[int] = []
	for oran: float in Veri.ekonomi()["pazarlik"]["teklif_oranlari"]:
		liste.append(int(snappedf(guncel_fiyat * oran, 50)))
	return liste


func teklif_et(tutar: int) -> Sonuc:
	var ayar: Dictionary = Veri.ekonomi()["pazarlik"]
	tur_sayisi += 1
	if tutar >= arac.taban:
		guncel_fiyat = tutar
		bitti = true
		return Sonuc.KABUL
	var fark := float(arac.taban - tutar) / maxf(1.0, arac.istenen)
	if fark > float(ayar["kizma_farki"]) or tur_sayisi >= int(ayar["en_fazla_tur"]):
		bitti = true
		return Sonuc.VAZGECTI
	# Satici ortada bulusmaya calisir ama tabanin altina inmez.
	guncel_fiyat = maxi(arac.taban, int(snappedf((guncel_fiyat + tutar) / 2.0, 50)))
	return Sonuc.KARSI_TEKLIF

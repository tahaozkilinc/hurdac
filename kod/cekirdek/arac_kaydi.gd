class_name AracKaydi
extends RefCounted
## Tek bir hurda aracin durumu: hangi parcalar uzerinde, ne kadar saglam, sivisi bosaldi mi.
## 3B gorunumden habersizdir.

var tur: String
var renk: Color
var istenen: int
var taban: int
## kimlik -> {tur, durum, eksik, sokuldu, ilerleme}
var parcalar: Dictionary = {}
## ad -> {litre, bosaldi, ilerleme}
var sivilar: Dictionary = {}
## Lift gibi ekipman parcanin hasarsiz cikmasini saglar, degeri artirir.
var deger_carpani := 1.0
## Cok curumus govde daha az cekilir.
var govde_carpani := 1.0
## Klasik arac restorasyonu: -1 baslamadi, 0..1 ilerleme.
var restore := -1.0


## sonuc: gormeden alinan aracin cikabilecegi hal, veri/ilanlar.json daki {genel, eksik, govde}.
static func uret(arac_turu: String, zar: RandomNumberGenerator, en_fazla_fiyat: int = -1, sonuc: Dictionary = {}) -> AracKaydi:
	var tanim: Dictionary = Veri.araclar()[arac_turu]
	var durum_ayari: Dictionary = Veri.ekonomi()["parca_durumu"]
	var pazarlik: Dictionary = Veri.ekonomi()["pazarlik"]
	var k := AracKaydi.new()
	k.tur = arac_turu
	k.renk = Color.html(tanim["renkler"][zar.randi() % tanim["renkler"].size()])
	# Aracin genel hali parcalara da yansir: iyi aracta parcalar da genelde iyidir.
	var genel := zar.randf()
	var eksik_ihtimali := float(sonuc.get("eksik", durum_ayari["eksik_olma_ihtimali"]))
	if sonuc.has("genel"):
		genel = lerpf(sonuc["genel"][0], sonuc["genel"][1], genel)
		k.govde_carpani = float(sonuc["govde"])
	for kimlik: String in tanim["parcalar"]:
		var oran := clampf(lerpf(zar.randf(), genel, 0.5 if sonuc.is_empty() else 0.8), 0.0, 1.0)
		k.parcalar[kimlik] = {
			"tur": tanim["parcalar"][kimlik]["tur"],
			"durum": lerpf(durum_ayari["en_dusuk"], durum_ayari["en_yuksek"], oran),
			"eksik": zar.randf() < eksik_ihtimali,
			"sokuldu": false,
			"ilerleme": 0.0,
		}
	for ad: String in tanim["sivilar"]:
		var aralik: Array = tanim["sivilar"][ad]
		k.sivilar[ad] = {
			"litre": snappedf(zar.randf_range(aralik[0], aralik[1]), 0.5),
			"bosaldi": false,
			"ilerleme": 0.0,
		}
	var fiyat := tanim["istenen_fiyat"] as Array
	var carpan := clampf(lerpf(zar.randf(), genel, 0.6), 0.0, 1.0)
	k.istenen = int(snappedf(lerpf(fiyat[0], fiyat[1], carpan), 50))
	if en_fazla_fiyat >= 0:
		k.istenen = mini(k.istenen, int(floorf(en_fazla_fiyat / 50.0) * 50))
	k.taban = int(snappedf(k.istenen * zar.randf_range(pazarlik["saticinin_tabani_en_az"], pazarlik["saticinin_tabani_en_cok"]), 10))
	return k


func tanim() -> Dictionary:
	return Veri.araclar()[tur]


func uzerinde_mi(kimlik: String) -> bool:
	var p: Dictionary = parcalar[kimlik]
	return not p["eksik"] and not p["sokuldu"]


## Parca su an sokulebilir mi: uzerinde olmali ve onundeki parcalar cikmis olmali.
func sokulebilir_mi(kimlik: String) -> bool:
	if not uzerinde_mi(kimlik):
		return false
	for onceki: String in tanim()["parcalar"][kimlik]["once"]:
		if uzerinde_mi(onceki):
			return false
	return true


func sokulebilirler() -> Array[String]:
	var liste: Array[String] = []
	for kimlik: String in parcalar:
		if sokulebilir_mi(kimlik):
			liste.append(kimlik)
	return liste


func parca_degeri(kimlik: String) -> int:
	var p: Dictionary = parcalar[kimlik]
	return int(snappedf(float(Veri.parcalar()[p["tur"]]["deger"]) * float(p["durum"]) * deger_carpani, 10))


func kalan_parca_degeri() -> int:
	var toplam := 0
	for kimlik: String in parcalar:
		if uzerinde_mi(kimlik):
			toplam += parca_degeri(kimlik)
	return toplam


func kalan_parca_sayisi() -> int:
	var n := 0
	for kimlik: String in parcalar:
		if uzerinde_mi(kimlik):
			n += 1
	return n


## Preslenince cikacak agirlik: govde + uzerinde kalan parcalar.
func kalan_kg() -> float:
	var kg := float(tanim()["govde_kg"]) * govde_carpani
	for kimlik: String in parcalar:
		if uzerinde_mi(kimlik):
			kg += float(Veri.parcalar()[parcalar[kimlik]["tur"]]["kg"])
	return kg


func eksik_sayisi() -> int:
	var n := 0
	for kimlik: String in parcalar:
		n += int(parcalar[kimlik]["eksik"])
	return n


## Hicbir parcasi eksik degilken agirligi; cekicinin tasima siniri buna bakar.
static func tur_agirligi(arac_turu: String) -> float:
	var t: Dictionary = Veri.araclar()[arac_turu]
	var kg := float(t["govde_kg"])
	for kimlik: String in t["parcalar"]:
		kg += float(Veri.parcalar()[t["parcalar"][kimlik]["tur"]]["kg"])
	return kg


# --- Klasik restorasyonu -------------------------------------------------------------

## Yalnizca klasikler, o da hic parcasi sokulmemisse restore edilir.
func restore_edilebilir_mi() -> bool:
	if not tanim().has("restore") or restore >= 0.0:
		return false
	for kimlik: String in parcalar:
		if parcalar[kimlik]["sokuldu"]:
			return false
	return true


func restore_bedeli() -> int:
	var a: Dictionary = tanim()["restore"]
	var t := float(a["taban_bedel"])
	for kimlik: String in parcalar:
		var yeni := float(Veri.parcalar()[parcalar[kimlik]["tur"]]["deger"])
		if parcalar[kimlik]["eksik"]:
			t += yeni * float(a["eksik_carpani"])
		else:
			t += yeni * (1.0 - float(parcalar[kimlik]["durum"])) * float(a["onarim_carpani"])
	return int(snappedf(t, 100))


## Koleksiyoncunun odeyecegi; saglam baslayan arac daha ozgun sayilir.
func restore_satisi() -> int:
	var s: Array = tanim()["restore"]["satis"]
	return int(snappedf(lerpf(s[0], s[1], clampf((genel_durum() - 0.35) / 0.65, 0.0, 1.0)), 500))


func dolu_sivilar() -> Array[String]:
	var liste: Array[String] = []
	for ad: String in sivilar:
		if not sivilar[ad]["bosaldi"]:
			liste.append(ad)
	return liste


## Aracin genel hali: parcalarin ortalama durumu.
func genel_durum() -> float:
	var ort := 0.0
	for kimlik: String in parcalar:
		ort += parcalar[kimlik]["durum"]
	return ort / parcalar.size()


## Yipranmis arac daha pasli gorunur.
func pas() -> float:
	return clampf(1.05 - genel_durum(), 0.1, 0.8)


func sozluge() -> Dictionary:
	return {"tur": tur, "renk": renk.to_html(false), "istenen": istenen, "taban": taban, "parcalar": parcalar.duplicate(true), "sivilar": sivilar.duplicate(true),
		"govde": govde_carpani, "restore": restore}


## Kayittan kurar. Oyunun sonraki surumunde eklenen parca eski kayitta yoksa eksik sayilir.
static func yukle(d: Dictionary) -> AracKaydi:
	if not Veri.araclar().has(d.get("tur", "")):
		return null
	var k := AracKaydi.new()
	k.tur = d["tur"]
	k.renk = Color.html(d.get("renk", "808080"))
	k.istenen = int(d.get("istenen", 0))
	k.taban = int(d.get("taban", 0))
	k.govde_carpani = clampf(float(d.get("govde", 1.0)), 0.1, 1.0)
	k.restore = clampf(float(d.get("restore", -1.0)), -1.0, 1.0) if k.tanim().has("restore") else -1.0
	for kimlik: String in k.tanim()["parcalar"]:
		var e: Dictionary = d.get("parcalar", {}).get(kimlik, {})
		k.parcalar[kimlik] = {
			"tur": k.tanim()["parcalar"][kimlik]["tur"],
			"durum": float(e.get("durum", 0.5)),
			"eksik": bool(e.get("eksik", true)),
			"sokuldu": bool(e.get("sokuldu", false)),
			"ilerleme": float(e.get("ilerleme", 0.0)),
		}
	for ad: String in k.tanim()["sivilar"]:
		var e: Dictionary = d.get("sivilar", {}).get(ad, {})
		k.sivilar[ad] = {
			"litre": float(e.get("litre", 0.0)),
			"bosaldi": bool(e.get("bosaldi", true)),
			"ilerleme": float(e.get("ilerleme", 0.0)),
		}
	return k

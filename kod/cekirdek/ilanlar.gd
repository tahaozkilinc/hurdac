class_name Ilanlar
extends RefCounted
## Cekiciyle gidilip alinacak araclarin ilan listesi ve suren sefer. Zar oyunun geri kalanindan
## ayridir: ilanlarin yenilenmesi kapiya gelen araclari degistirmez.

signal degisti
signal nadir_ilan
signal sefer_dondu

## Her ilan: {no, km, vinc, kg, fiyat, omur, sinif, sonuc, arac}. sinif bos degilse arac gorulmeden alinir.
var liste: Array[Dictionary] = []
## Yoldaki veya yukuyle bekleyen cekici: {arac, sinif, sonuc, kalan, toplam}. Bos ise cekici bostadir.
var sefer: Dictionary = {}
var zar := RandomNumberGenerator.new()
var _sira := 0
var _sayac := 0.0
## Albumde eksik olan klasik renkleri; yeni klasik ilani cogunlukla bunlardan cikar.
var aranan: Array[String] = []


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum + 7919
	else:
		zar.randomize()


static func ayar() -> Dictionary:
	return Veri.ilanlar()


## Agirlikli secim: {anahtar: agirlik}
func _sec(agirliklar: Dictionary) -> String:
	var toplam := 0.0
	for a: String in agirliklar:
		toplam += float(agirliklar[a])
	var x := zar.randf() * toplam
	for a: String in agirliklar:
		x -= float(agirliklar[a])
		if x < 0.0:
			return a
	return agirliklar.keys()[-1]


static func alinabilir_mi(ilan: Dictionary, kapasite: float, vinc: int) -> bool:
	return ilan["kg"] <= kapasite and ilan["vinc"] <= vinc


## Liste her zaman dolu, en az iki ilan eldeki cekiciyle alinabilir olsun.
func doldur(kapasite: float, vinc: int) -> void:
	var eklendi := false
	while liste.size() < int(ayar()["adet"]):
		var uygun := 0
		for i in liste:
			uygun += int(alinabilir_mi(i, kapasite, vinc))
		var bos := int(ayar()["adet"]) - liste.size()
		_ekle(kapasite, vinc, uygun + bos <= int(ayar()["alinabilir_en_az"]))
		eklendi = true
	if eklendi:
		degisti.emit()


func _ekle(kapasite: float, vinc: int, uygun_olsun: bool) -> void:
	var g: Dictionary = ayar()["gormeden"]
	if zar.randf() < float(g["ihtimal"]):
		var siniflar: Array = g["siniflar"]
		# Cekicinin gucune gore en buyuk iki sinif, arada bir ust sinif
		var en := 0
		for i in siniflar.size():
			var s := _sinif_siniri(siniflar[i])
			if s["kg"] <= kapasite and s["vinc"] <= vinc:
				en = i
		var i := clampi(en - zar.randi() % 2 + (0 if uygun_olsun or zar.randf() < 0.7 else 2), 0, siniflar.size() - 1)
		_gormeden_ekle(siniflar[i])
		return
	var agirliklar := {}
	for tur: String in Veri.araclar():
		var kg := AracKaydi.tur_agirligi(tur)
		var v := int(Veri.araclar()[tur]["ilan"]["vinc"])
		var a := float(Veri.araclar()[tur]["ilan"]["agirlik"])
		if kg > kapasite or v > vinc:
			if uygun_olsun:
				continue
			a *= 0.5
		elif not Veri.araclar()[tur].has("restore"):
			# Buyuk cekiciye kucuk is daha az gelir
			a *= pow(float(ayar()["dusuk_arac_carpani"]), maxf(0.0, log(kapasite / kg) / log(2.0)))
		agirliklar[tur] = a
	var tur := _sec(agirliklar)
	var k := AracKaydi.uret(tur, zar)
	var klasik: bool = k.tanim().has("restore")
	if klasik and not aranan.is_empty() and zar.randf() < float(Veri.gorevler()["album"]["aranan_ihtimali"]):
		k.renk = Color.html(aranan[zar.randi() % aranan.size()])
	_kaydet(k, k.istenen, AracKaydi.tur_agirligi(tur), int(k.tanim()["ilan"]["vinc"]), k.tanim()["ilan"]["km"], "", "", klasik)
	if klasik:
		nadir_ilan.emit()


## Cekici guclendi: en eski ilan cekilip yerine yeni sinirin yakininda bir is gelir.
func guclendi(kapasite: float, vinc: int) -> void:
	if not liste.is_empty():
		liste.pop_front()
	var en := ""
	for tur: String in Veri.araclar():
		var kg := AracKaydi.tur_agirligi(tur)
		if kg <= kapasite and int(Veri.araclar()[tur]["ilan"]["vinc"]) <= vinc and (en == "" or kg > AracKaydi.tur_agirligi(en)):
			en = tur
	var k := AracKaydi.uret(en, zar)
	_kaydet(k, k.istenen, AracKaydi.tur_agirligi(en), int(k.tanim()["ilan"]["vinc"]), k.tanim()["ilan"]["km"], "", "", false)
	degisti.emit()


static func _sinif_siniri(sinif: Dictionary) -> Dictionary:
	var kg := 0.0
	var vinc := 0
	for tur: String in sinif["turler"]:
		kg = maxf(kg, AracKaydi.tur_agirligi(tur))
		vinc = maxi(vinc, int(Veri.araclar()[tur]["ilan"]["vinc"]))
	return {"kg": kg, "vinc": vinc}


## Fiyat aracin degil sinifin ortalamasina gore belirlenir ki icinden ne cikacagi belli olmasin.
func _gormeden_ekle(sinif: Dictionary) -> void:
	var g: Dictionary = ayar()["gormeden"]
	var tur := _sec(sinif["turler"])
	var agirliklar := {}
	for s: Dictionary in g["sonuclar"]:
		agirliklar[s["ad"]] = s["agirlik"]
	var sonuc := _sec(agirliklar)
	var ayrinti: Dictionary = {}
	for s: Dictionary in g["sonuclar"]:
		if s["ad"] == sonuc:
			ayrinti = s
	var k := AracKaydi.uret(tur, zar, -1, ayrinti)
	var ort := 0.0
	var pay := 0.0
	for t: String in sinif["turler"]:
		if Veri.araclar()[t].has("restore"):
			continue
		var f: Array = Veri.araclar()[t]["istenen_fiyat"]
		ort += (float(f[0]) + float(f[1])) * 0.5 * float(sinif["turler"][t])
		pay += float(sinif["turler"][t])
	var oran: Array = g["fiyat_orani"]
	var sinir := _sinif_siniri(sinif)
	_kaydet(k, int(snappedf(ort / pay * zar.randf_range(oran[0], oran[1]), 50)), sinir["kg"], sinir["vinc"], Veri.araclar()[sinif["turler"].keys()[0]]["ilan"]["km"], sinif["ad"], sonuc, false)


func _kaydet(k: AracKaydi, fiyat: int, kg: float, vinc: int, km: Array, sinif: String, sonuc: String, nadir: bool) -> void:
	_sira += 1
	var omur: Array = ayar()["omur_sn"]
	liste.append({"no": _sira, "km": zar.randi_range(int(km[0]), int(km[1])), "vinc": vinc, "kg": kg, "fiyat": fiyat,
		"omur": float(ayar()["nadir_omur_sn"]) if nadir else zar.randf_range(omur[0], omur[1]), "sinif": sinif, "sonuc": sonuc, "arac": k})


func bul(no: int) -> Dictionary:
	for i in liste:
		if i["no"] == no:
			return i
	return {}


func yolda_mi() -> bool:
	return not sefer.is_empty() and sefer["kalan"] > 0.0


func yuk_hazir_mi() -> bool:
	return not sefer.is_empty() and sefer["kalan"] <= 0.0


func baslat(no: int, sure: float) -> void:
	var i := bul(no)
	liste.erase(i)
	sefer = {"arac": i["arac"], "sinif": i["sinif"], "sonuc": i["sonuc"], "kalan": sure, "toplam": sure}
	degisti.emit()


## Zaman gecer: suresi dolan ilan kalkar, yerine yenisi gelir, cekici yaklasir.
func ilerlet(sn: float, kapasite: float, vinc: int) -> void:
	if yolda_mi():
		sefer["kalan"] = maxf(0.0, sefer["kalan"] - sn)
		if sefer["kalan"] <= 0.0:
			sefer_dondu.emit()
	var once := liste.size()
	for i in liste.duplicate():
		i["omur"] -= sn
		if i["omur"] <= 0.0:
			liste.erase(i)
	_sayac += sn
	if liste.size() < once:
		degisti.emit()
	# Alinan ilanin yeri biraz bos kalir; ama elde gidilecek is hep bulunsun
	if _sayac >= float(ayar()["yenileme_sn"]) or liste.size() < 2 or not liste.any(alinabilir_mi.bind(kapasite, vinc)):
		_sayac = 0.0
		doldur(kapasite, vinc)


func sozluge() -> Dictionary:
	var l: Array = []
	for i in liste:
		var d := i.duplicate()
		d["arac"] = i["arac"].sozluge()
		l.append(d)
	var s := sefer.duplicate()
	if not s.is_empty():
		s["arac"] = sefer["arac"].sozluge()
	return {"liste": l, "sefer": s, "zar": str(zar.state), "sira": _sira, "sayac": _sayac}


func yukle(d: Dictionary) -> void:
	zar.state = str(d.get("zar", zar.state)).to_int()
	_sira = int(d.get("sira", 0))
	_sayac = float(d.get("sayac", 0.0))
	liste.clear()
	for i: Dictionary in d.get("liste", []):
		var k := AracKaydi.yukle(i.get("arac", {}))
		if k != null:
			liste.append({"no": int(i["no"]), "km": int(i["km"]), "vinc": int(i["vinc"]), "kg": float(i["kg"]), "fiyat": int(i["fiyat"]),
				"omur": float(i["omur"]), "sinif": i["sinif"], "sonuc": i["sonuc"], "arac": k})
	sefer = {}
	var s: Dictionary = d.get("sefer", {})
	if not s.is_empty():
		var k := AracKaydi.yukle(s.get("arac", {}))
		if k != null:
			sefer = {"arac": k, "sinif": s["sinif"], "sonuc": s["sonuc"], "kalan": float(s["kalan"]), "toplam": float(s["toplam"])}

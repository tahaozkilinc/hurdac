class_name Siparisler
extends RefCounted
## Sureli ozel siparisler: alici belli parca ya da metal ister, piyasanin ustunde oder.
## Parca parca teslim edilebilir; tamamlaninca ayrica prim verir. Kacirmanin cezasi yoktur.

signal degisti
signal geldi(s: Dictionary)
signal kacti(s: Dictionary)

## {no, tip, tur, adet, verilen, kalan, toplam, carpan, birim, prim}
var liste: Array[Dictionary] = []
var zar := RandomNumberGenerator.new()
var _sira := 0
var _sayac := 0.0


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum + 15485863
	else:
		zar.randomize()


static func ayar() -> Dictionary:
	return Veri.gorevler()["siparis"]


func bul(no: int) -> Dictionary:
	for s in liste:
		if s["no"] == no:
			return s
	return {}


func kaldir(no: int) -> void:
	liste.erase(bul(no))
	degisti.emit()


func ilerlet(sn: float, i: Isletme) -> void:
	for s in liste.duplicate():
		s["kalan"] -= sn
		if s["kalan"] <= 0.0:
			liste.erase(s)
			kacti.emit(s)
			degisti.emit()
	# Oyuncu once iki arac islesin, sonra siparis gelsin
	if i.istatistik["arac"] < 2 or liste.size() >= int(ayar()["adet"]):
		return
	_sayac += sn
	if _sayac >= float(ayar()["ara_sn"]):
		_sayac = 0.0
		ekle(i)


## Uzun aradan donen oyuncuyu taze siparisler bekler.
func ara_verildi(sn: float, i: Isletme) -> void:
	if sn < 600.0 or i.istatistik["arac"] < 2:
		return
	for n in 6:
		if liste.size() < int(ayar()["adet"]):
			ekle(i)


## Yalniz oyuncunun ulasabildigi araclardan cikan parcalar istenir.
func _parca_turleri(i: Isletme) -> Array[String]:
	var l: Array[String] = []
	for tur: String in Veri.araclar():
		if Veri.araclar()[tur].has("restore") or AracKaydi.tur_agirligi(tur) > i.cekici_kapasitesi() or int(Veri.araclar()[tur]["ilan"]["vinc"]) > i.cekici_vinci():
			continue
		for kimlik: String in Veri.araclar()[tur]["parcalar"]:
			var p: String = Veri.araclar()[tur]["parcalar"][kimlik]["tur"]
			if not l.has(p):
				l.append(p)
	return l


func ekle(i: Isletme) -> void:
	var a := ayar()
	var s := {"verilen": 0.0, "toplam": zar.randf_range(a["sure_sn"][0], a["sure_sn"][1])}
	var istenen := liste.map(func(x: Dictionary) -> String: return x["tur"])
	if i.seviyeler["kasa"] > 0 and zar.randf() < float(a["metal_ihtimali"]):
		var m: String = i.metaller.keys()[zar.randi() % i.metaller.size()]
		if istenen.has(m):
			return
		s.merge({"tip": "metal", "tur": m, "birim": i.piyasa.fiyat(m), "carpan": zar.randf_range(a["metal_carpani"][0], a["metal_carpani"][1]),
			"adet": maxf(5.0, snappedf(i.kasa_kapasitesi(m) * zar.randf_range(a["metal_orani"][0], a["metal_orani"][1]), 5.0))})
	else:
		var turler := _parca_turleri(i).filter(func(t: String) -> bool: return not istenen.has(t))
		var t: String = turler[zar.randi() % turler.size()]
		s.merge({"tip": "parca", "tur": t, "birim": float(Veri.parcalar()[t]["deger"]) * 0.7, "carpan": zar.randf_range(a["parca_carpani"][0], a["parca_carpani"][1]),
			"adet": float(zar.randi_range(int(a["parca_adedi"][0]), int(a["parca_adedi"][1])))})
		# Pahali ve seyrek parcadan az istenir
		if s["birim"] > 1500.0:
			s["adet"] = minf(s["adet"], 2.0)
	_sira += 1
	s["no"] = _sira
	s["kalan"] = s["toplam"]
	s["prim"] = int(snappedf(s["birim"] * s["adet"] * float(a["bitirme_primi"]), 50))
	liste.append(s)
	geldi.emit(s)
	degisti.emit()


func sozluge() -> Dictionary:
	return {"liste": liste.duplicate(true), "sira": _sira, "sayac": _sayac, "zar": str(zar.state)}


func yukle(d: Dictionary) -> void:
	zar.state = str(d.get("zar", zar.state)).to_int()
	_sira = int(d.get("sira", 0))
	_sayac = float(d.get("sayac", 0.0))
	liste.clear()
	for s: Dictionary in d.get("liste", []):
		if not (Veri.parcalar() if s.get("tip", "") == "parca" else Piyasa.metaller()).has(s.get("tur", "")):
			continue
		liste.append({"no": int(s["no"]), "tip": s["tip"], "tur": s["tur"], "adet": float(s["adet"]), "verilen": float(s["verilen"]), "kalan": float(s["kalan"]),
			"toplam": float(s["toplam"]), "carpan": float(s["carpan"]), "birim": float(s["birim"]), "prim": int(s["prim"])})

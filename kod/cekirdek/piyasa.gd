class_name Piyasa
extends RefCounted
## Metal fiyatlari: her adimda kucuk oynamalar, ortalamaya yavas donus, ara sira haber dalgasi.
## Fiyat = taban x oran. Oran sinirlari ve oynaklik veri/ekonomi.json icindedir.

signal degisti
signal haber(metal: String, yukari: bool)

var zar := RandomNumberGenerator.new()
## metal -> {oran, itki, itki_adimi, gecmis: Array}
var durum: Dictionary = {}
var _sayac := 0.0


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum
	else:
		zar.randomize()
	for m: String in metaller():
		durum[m] = {"oran": 1.0, "itki": 0.0, "itki_adimi": 0, "gecmis": []}
	# Grafik bos baslamasin
	for i in int(ayar()["gecmis"]):
		_adim(false)


static func metaller() -> Dictionary:
	return Veri.ekonomi()["metaller"]


static func ayar() -> Dictionary:
	return Veri.ekonomi()["piyasa"]


func oran(metal: String) -> float:
	return durum[metal]["oran"]


func fiyat(metal: String) -> float:
	return float(metaller()[metal]["tl_kg"]) * oran(metal)


func fiyatlar() -> Dictionary:
	var f := {}
	for m: String in durum:
		f[m] = fiyat(m)
	return f


## Son adimdaki yon: 1 yukseldi, -1 dustu, 0 ayni.
func yon(metal: String) -> int:
	var g: Array = durum[metal]["gecmis"]
	if g.size() < 2:
		return 0
	var fark: float = g[-1] - g[-2]
	return 0 if absf(fark) < 0.004 else int(signf(fark))


func ilerlet(sure: float) -> void:
	_sayac += sure
	var adim := float(ayar()["adim_sn"])
	if _sayac < adim:
		return
	while _sayac >= adim:
		_sayac -= adim
		_adim(true)
	degisti.emit()


## Oyun kapaliyken gecen sure: haber bildirimi vermeden fiyatlari yurutur.
func uzun_ara(sure: float) -> void:
	var n := mini(int(sure / float(ayar()["adim_sn"])), int(ayar()["kapaliyken_en_fazla_adim"]))
	for i in n:
		_adim(false)
	if n > 0:
		degisti.emit()


func _adim(haber_ver: bool) -> void:
	var a := ayar()
	if zar.randf() < float(a["haber_ihtimali"]):
		var m: String = durum.keys()[zar.randi() % durum.size()]
		# Pahaliyken dusus, ucuzken yukselis haberi daha olasi
		var yukari := zar.randf() < clampf(0.5 - (oran(m) - 1.0) * 1.2, 0.1, 0.9)
		durum[m]["itki"] = zar.randf_range(a["haber_etkisi"][0], a["haber_etkisi"][1]) / float(a["haber_adimi"]) * (1.0 if yukari else -1.0)
		durum[m]["itki_adimi"] = int(a["haber_adimi"])
		if haber_ver:
			haber.emit(m, yukari)
	for m: String in durum:
		var d: Dictionary = durum[m]
		var o: float = d["oran"]
		o += (1.0 - o) * float(a["ortalamaya_donus"]) + zar.randfn(0.0, float(metaller()[m]["oynaklik"]))
		if d["itki_adimi"] > 0:
			o += d["itki"]
			d["itki_adimi"] -= 1
		d["oran"] = clampf(o, float(a["en_dusuk_oran"]), float(a["en_yuksek_oran"]))
		d["gecmis"].append(d["oran"])
		if d["gecmis"].size() > int(a["gecmis"]):
			d["gecmis"].pop_front()


func sozluge() -> Dictionary:
	return {"zar": str(zar.state), "sayac": _sayac, "durum": durum.duplicate(true)}


func yukle(d: Dictionary) -> void:
	zar.state = str(d.get("zar", "0")).to_int()
	_sayac = float(d.get("sayac", 0.0))
	var eski: Dictionary = d.get("durum", {})
	for m: String in durum:
		if not eski.has(m):
			continue
		var gecmis: Array = []
		for x: float in eski[m].get("gecmis", []):
			gecmis.append(float(x))
		durum[m] = {
			"oran": clampf(float(eski[m].get("oran", 1.0)), float(ayar()["en_dusuk_oran"]), float(ayar()["en_yuksek_oran"])),
			"itki": float(eski[m].get("itki", 0.0)),
			"itki_adimi": int(eski[m].get("itki_adimi", 0)),
			"gecmis": gecmis,
		}

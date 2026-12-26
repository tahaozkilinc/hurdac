class_name AracTurleri
extends RefCounted
## Arac turu -> model sinifi. Her model ayni arayuzu verir: YERLESIM, SIVI_YERI, SIVI_ISARET, YUKSEKLIK,
## govde_kur(), parca_kur(kimlik), sekil(kose). Hepsi pres kutusuna sigar: yari en 0,95, yari boy 2,25, boy 2,05.

static var _govdeler: Dictionary = {}
static var _parcalar: Dictionary = {}


static func model(tur: String) -> GDScript:
	match tur:
		"taksi":
			return TaksiModeli
		"minibus":
			return MinibusModeli
		"kamyon":
			return HurdaKamyonModeli
		"ismakinesi":
			return IsMakinesiModeli
		"vagon":
			return VagonModeli
		"gemi":
			return GemiModeli
		"klasik":
			return KlasikModeli
	return AracModeli


static func yerlesim(tur: String, kimlik: String) -> Dictionary:
	return model(tur).YERLESIM[kimlik]


static func yukseklik(tur: String) -> float:
	return model(tur).YUKSEKLIK


static func govde(tur: String) -> ArrayMesh:
	if not _govdeler.has(tur):
		_govdeler[tur] = _bitir(model(tur), model(tur).govde_kur())
	return _govdeler[tur]


static func hazir_mi(tur: String, kimlik: String) -> bool:
	return _parcalar.has(tur + "/" + kimlik)


static func parca(tur: String, kimlik: String) -> ArrayMesh:
	var anahtar := tur + "/" + kimlik
	if not _parcalar.has(anahtar):
		_parcalar[anahtar] = _bitir(model(tur), model(tur).parca_kur(kimlik))
	return _parcalar[anahtar]


static func _bitir(m: GDScript, k: Kalip) -> ArrayMesh:
	k.bol(0.36)
	k.donustur(m.sekil)
	return k.mesh()


# --- Modellerin ortak parcalari -----------------------------------------------------

static func yer(pivot: Vector3, disari: Vector3, isaret: Vector3, mentese: Vector3 = Vector3.ZERO, aci: float = 0.0) -> Dictionary:
	return {"pivot": pivot, "disari": disari, "mentese": mentese, "aci": aci, "isaret": isaret}


## Binek aractaki hazir bir parcayi (motor, aku, koltuk...) baska yere, baska boyda koyar.
static func hazir(k: Kalip, kimlik: String, merkez: Vector3, yeni: Vector3, olcek: Vector3 = Vector3.ONE, donus: float = 0.0) -> void:
	var b := Basis(Vector3.UP, donus) * Basis.from_scale(olcek)
	k.ekle(AracModeli.parca_kur(kimlik), Transform3D(b, yeni - b * merkez))


static func teker(k: Kalip, s: float, x: float, z: float, r: float, en: float, jant: Color, yanak: Color = Color(0.22, 0.22, 0.23)) -> void:
	var m := Vector3(s * x, r, z)
	var e := Vector3(s, 0, 0)
	k.silindir(m - e * en * 0.5, m + e * en * 0.38, r, r, 16, AracModeli.LASTIK)
	k.silindir(m + e * en * 0.38, m + e * en * 0.5, r, r * 0.86, 16, yanak, yanak)
	k.silindir(m + e * en * 0.46, m + e * (en * 0.5 + 0.015), r * 0.62, r * 0.55, 12, jant, Kalip.acik(jant, -0.25))
	k.silindir(m + e * en * 0.5, m + e * (en * 0.5 + 0.05), r * 0.22, r * 0.16, 8, AracModeli.CELIK)
	for i in 6:
		var a := TAU * i / 6.0
		k.kutu(m + e * (en * 0.5 + 0.02) + Vector3(0, sin(a), cos(a)) * r * 0.40, Vector3(0.03, 0.045, 0.045), AracModeli.CELIK)


## Cam ve cercevesi, x sabit duzlemde. p: (z, y) dort kose
static func yan_cam(k: Kalip, x: float, p: Array[Vector2], cerceve: Color = AracModeli.SIYAH) -> void:
	k.cift_dortgen(Vector3(x, p[0].y, p[0].x), Vector3(x, p[1].y, p[1].x), Vector3(x, p[2].y, p[2].x), Vector3(x, p[3].y, p[3].x), AracModeli.CAM)
	for i in 4:
		var a := p[i]
		var b := p[(i + 1) % 4]
		k.cubuk(Vector3(x, a.y, a.x), Vector3(x, b.y, b.x), 0.045, cerceve)


## Kablo demeti: bas-son arasinda bes renkli tel.
static func kablo(k: Kalip, bas: Vector3, son: Vector3) -> void:
	var renkler: Array[Color] = [Color(0.86, 0.20, 0.15), Color(0.95, 0.72, 0.15), Color(0.20, 0.45, 0.80), Color(0.25, 0.62, 0.32), Color(0.85, 0.47, 0.20)]
	for i in 5:
		var once := bas + Vector3(0, i * 0.035, 0)
		for j in 6:
			var x := (j + 1) / 6.0
			var p := bas.lerp(son, x) + Vector3(sin(x * 9.0 + i) * 0.03, i * 0.035 + sin(x * 7.0 + i * 1.9) * 0.05, cos(x * 8.0 + i) * 0.03)
			k.cubuk(once, p, 0.032, renkler[i])
			once = p
	for x: float in [0.0, 0.5, 1.0]:
		k.kutu(bas.lerp(son, x) + Vector3(0, 0.07, 0), Vector3(0.10, 0.17, 0.10), Color(0.90, 0.88, 0.80), 0.01)

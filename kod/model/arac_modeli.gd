class_name AracModeli
extends RefCounted
## Hurda binek aracin modeli. Burun +Z, ust +Y, aracin solu +X.
## Butun parcalar arac uzayinda cizilir; sokulen parca kendi mengenesi (pivot) etrafinda hareket eder.
## Marka veya gercek bir model taklit edilmez.

const BOYA := Color(1, 1, 1, 0)
const BOYA_KOYU := Color(0.80, 0.80, 0.82, 0)
const CAM := Color(0.42, 0.60, 0.68, 0.5)
const SIYAH := Color(0.13, 0.13, 0.14)
const PLASTIK := Color(0.20, 0.20, 0.22)
const DOSEME := Color(0.46, 0.38, 0.31)
const CELIK := Color(0.62, 0.64, 0.66)
const KOYU_CELIK := Color(0.33, 0.34, 0.36)
const LASTIK := Color(0.15, 0.15, 0.16)
const JANT := Color(0.74, 0.75, 0.76)

const EN := 0.86
const TEKER_ON := 1.28
const TEKER_ARKA := -1.30
const TEKER_YARICAP := 0.34
const KEMER := 0.43

## Sokulurken hareketin nasil olacagi. pivot: donme/tutma noktasi, disari: cikis yonu,
## mentese: donme ekseni (sifirsa donmez), aci: derece, isaret: ekrandaki dugmenin yeri.
const YERLESIM := {
	"kaput": {"pivot": Vector3(0, 0.93, 0.92), "disari": Vector3(0, 1, 0.1), "mentese": Vector3(1, 0, 0), "aci": -55.0, "isaret": Vector3(0, 0.9, 1.45)},
	"bagaj": {"pivot": Vector3(0, 0.94, -1.46), "disari": Vector3(0, 1, -0.2), "mentese": Vector3(1, 0, 0), "aci": 60.0, "isaret": Vector3(0, 0.95, -1.78)},
	"kapi_on_sol": {"pivot": Vector3(0.84, 0.7, 0.78), "disari": Vector3(1, 0, 0), "mentese": Vector3(0, 1, 0), "aci": -58.0, "isaret": Vector3(0.9, 0.68, 0.28)},
	"kapi_on_sag": {"pivot": Vector3(-0.84, 0.7, 0.78), "disari": Vector3(-1, 0, 0), "mentese": Vector3(0, 1, 0), "aci": 58.0, "isaret": Vector3(-0.9, 0.68, 0.28)},
	"kapi_arka_sol": {"pivot": Vector3(0.84, 0.7, -0.25), "disari": Vector3(1, 0, 0), "mentese": Vector3(0, 1, 0), "aci": -58.0, "isaret": Vector3(0.9, 0.68, -0.58)},
	"kapi_arka_sag": {"pivot": Vector3(-0.84, 0.7, -0.25), "disari": Vector3(-1, 0, 0), "mentese": Vector3(0, 1, 0), "aci": 58.0, "isaret": Vector3(-0.9, 0.68, -0.58)},
	"teker_on_sol": {"pivot": Vector3(0.76, 0.34, 1.28), "disari": Vector3(1, 0, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.88, 0.34, 1.28)},
	"teker_on_sag": {"pivot": Vector3(-0.76, 0.34, 1.28), "disari": Vector3(-1, 0, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(-0.88, 0.34, 1.28)},
	"teker_arka_sol": {"pivot": Vector3(0.76, 0.34, -1.30), "disari": Vector3(1, 0, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.88, 0.34, -1.30)},
	"teker_arka_sag": {"pivot": Vector3(-0.76, 0.34, -1.30), "disari": Vector3(-1, 0, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(-0.88, 0.34, -1.30)},
	"on_tampon": {"pivot": Vector3(0, 0.44, 2.05), "disari": Vector3(0, 0, 1), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0, 0.42, 2.16)},
	"arka_tampon": {"pivot": Vector3(0, 0.46, -2.08), "disari": Vector3(0, 0, -1), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0, 0.46, -2.18)},
	"farlar": {"pivot": Vector3(0, 0.67, 1.98), "disari": Vector3(0, 0, 1), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.52, 0.67, 2.06)},
	"aku": {"pivot": Vector3(0.46, 0.70, 1.12), "disari": Vector3(0, 1, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.46, 0.84, 1.12)},
	"radyator": {"pivot": Vector3(0, 0.58, 1.84), "disari": Vector3(0, 1, 0.15), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(-0.3, 0.80, 1.84)},
	"motor": {"pivot": Vector3(0, 0.58, 1.30), "disari": Vector3(0, 1, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0, 0.90, 1.30)},
	"koltuklar": {"pivot": Vector3(0, 0.6, -0.1), "disari": Vector3(1, 0.15, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.45, 0.80, 0.02)},
	"tesisat": {"pivot": Vector3(0.05, 0.62, 0.50), "disari": Vector3(1, 0.25, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.62, 0.66, 0.46)},
	"katalizor": {"pivot": Vector3(0.36, 0.22, 0.45), "disari": Vector3(1, -0.1, 0), "mentese": Vector3.ZERO, "aci": 0.0, "isaret": Vector3(0.88, 0.24, 0.62)},
}

## Sivilarin aktigi yerler (arac uzayi).
const SIVI_YERI := {
	"yakit": Vector3(0.74, 0.30, -1.0),
	"yag": Vector3(0.30, 0.32, 1.25),
	"antifriz": Vector3(-0.25, 0.32, 1.85),
}
const SIVI_ISARET := {
	"yakit": Vector3(0.90, 0.62, -1.42),
	"yag": Vector3(0.62, 0.20, 1.72),
	"antifriz": Vector3(-0.30, 0.20, 2.10),
}

static var _govde: ArrayMesh
static var _parca_mesh: Dictionary = {}
static var _kaput_alti: ArrayMesh
static var _golgelendirici: Shader
static var _leke: Texture2D


## Arac basina bir malzeme: boya rengi ve ezilme ayari butun parcalarda ortaktir.
static func arac_malzemesi(boya: Color, pas: float) -> ShaderMaterial:
	if _golgelendirici == null:
		_golgelendirici = load("res://golgelendirici/arac.gdshader")
		_leke = _leke_dokusu()
	var m := ShaderMaterial.new()
	m.shader = _golgelendirici
	m.set_shader_parameter("boya", boya)
	m.set_shader_parameter("pas", pas)
	m.set_shader_parameter("leke", _leke)
	return m


static func govde() -> ArrayMesh:
	if _govde == null:
		_govde = _bitir(_govde_kur())
	return _govde


## Bir parcanin mesh'i; pivot noktasina gore kaydirilmamis, arac uzayindadir.
static func parca(kimlik: String) -> ArrayMesh:
	if not _parca_mesh.has(kimlik):
		_parca_mesh[kimlik] = _bitir(_parca_kur(kimlik))
	return _parca_mesh[kimlik]


static func _bitir(k: Kalip) -> ArrayMesh:
	k.bol(0.34)
	k.donustur(_sekil)
	return k.mesh()


## Kutu gibi duran govdeye otomobil hatlari verir: tavana dogru daralma, burun ve kuyrukta incelme.
static func _sekil(v: Vector3) -> Vector3:
	var x := v.x
	var ust := clampf((v.y - 0.90) / 0.52, 0.0, 1.0)
	x *= lerpf(1.0, 0.77, ust)
	var alt := clampf((0.60 - v.y) / 0.32, 0.0, 1.0)
	x *= lerpf(1.0, 0.955, alt * alt)
	var uc := clampf((absf(v.z) - 1.45) / 0.70, 0.0, 1.0)
	x *= lerpf(1.0, 0.90, uc * uc)
	var y := v.y
	# Tavana hafif kavis
	if v.y > 1.3:
		y += 0.035 * (1.0 - pow(clampf(absf(v.x) / 0.86, 0.0, 1.0), 2.0))
	return Vector3(x, y, v.z)


static func _kemer(merkez_z: float, bas: float, son: float, adim: int) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in adim + 1:
		var a := deg_to_rad(lerpf(bas, son, float(i) / adim))
		p.append(Vector2(merkez_z + cos(a) * KEMER, 0.34 + sin(a) * KEMER))
	return p


static func _govde_kur() -> Kalip:
	var k := Kalip.new()
	var ic := Color(0.24, 0.24, 0.26)
	# Taban, marspiyel, bolmeler
	k.kutu(Vector3(0, 0.30, -0.10), Vector3(1.50, 0.05, 1.90), ic)
	k.kutu(Vector3(0, 0.40, -1.56), Vector3(1.10, 0.05, 1.0), ic)
	k.kutu(Vector3(0, 0.60, 0.80), Vector3(1.44, 0.62, 0.05), BOYA_KOYU)
	k.kutu(Vector3(0, 0.62, -1.08), Vector3(1.44, 0.58, 0.05), ic)
	k.kutu(Vector3(0, 0.90, -1.24), Vector3(1.48, 0.04, 0.36), ic)
	k.kutu(Vector3(0, 0.37, 1.93), Vector3(1.50, 0.12, 0.07), KOYU_CELIK)
	k.kutu(Vector3(0, 0.775, 1.93), Vector3(1.48, 0.05, 0.08), BOYA_KOYU)
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.79, 0.33, -0.02), Vector3(0.15, 0.10, 1.72), BOYA_KOYU, 0.02)
		# On camurluk
		var on := PackedVector2Array([Vector2(0.81, 0.36)])
		on.append_array(_kemer(TEKER_ON, 176.0, 4.0, 8))
		on.append_array([Vector2(1.99, 0.40), Vector2(1.99, 0.77), Vector2(1.5, 0.86), Vector2(0.81, 0.93)])
		k.levha(on, 0, s * 0.69, s * EN, BOYA, 0.035, BOYA_KOYU)
		k.kutu(Vector3(s * 0.585, 0.56, 1.38), Vector3(0.03, 0.44, 1.12), ic)
		# Arka camurluk
		var arka := PackedVector2Array([Vector2(-1.06, 0.93), Vector2(-1.06, 0.80), Vector2(-0.92, 0.56)])
		arka.append_array(_kemer(TEKER_ARKA, 12.0, 176.0, 8))
		arka.append_array([Vector2(-2.04, 0.42), Vector2(-2.06, 0.70), Vector2(-2.03, 0.93)])
		k.levha(arka, 0, s * 0.69, s * EN, BOYA, 0.035, BOYA_KOYU)
		k.kutu(Vector3(s * 0.60, 0.64, -1.55), Vector3(0.05, 0.50, 0.92), ic)
		# Direkler ve tavan kirisi
		k.levha(PackedVector2Array([Vector2(-1.06, 0.92), Vector2(-1.50, 0.92), Vector2(-1.04, 1.41), Vector2(-0.90, 1.41)]), 0, s * 0.79, s * EN, BOYA, 0.02, BOYA_KOYU)
		k.levha(PackedVector2Array([Vector2(0.80, 0.92), Vector2(0.92, 0.92), Vector2(0.20, 1.41), Vector2(0.10, 1.41)]), 0, s * 0.79, s * EN, BOYA, 0.02, BOYA_KOYU)
		k.kutu(Vector3(s * 0.82, 0.88, -0.225), Vector3(0.07, 1.04, 0.05), SIYAH)
		# Stop lambalari
		k.kutu(Vector3(s * 0.70, 0.80, -2.05), Vector3(0.24, 0.16, 0.05), Color(0.72, 0.12, 0.10), 0.015)
		k.kutu(Vector3(s * 0.70, 0.86, -2.062), Vector3(0.20, 0.04, 0.05), Color(0.95, 0.60, 0.20))
	# On kaput alti kenari, tavan
	k.kutu(Vector3(0, 0.915, 0.87), Vector3(1.60, 0.04, 0.12), SIYAH)
	k.kutu(Vector3(0, 1.415, -0.42), Vector3(1.70, 0.055, 1.24), BOYA, 0.025)
	# On ve arka cam
	k.cift_dortgen(Vector3(-0.78, 0.94, 0.88), Vector3(0.78, 0.94, 0.88), Vector3(0.78, 1.40, 0.18), Vector3(-0.78, 1.40, 0.18), CAM)
	k.cift_dortgen(Vector3(-0.78, 0.93, -1.46), Vector3(0.78, 0.93, -1.46), Vector3(0.78, 1.40, -1.02), Vector3(-0.78, 1.40, -1.02), CAM)
	k.cubuk(Vector3(-0.5, 0.945, 0.90), Vector3(-0.05, 1.10, 0.66), 0.02, SIYAH)
	k.cubuk(Vector3(0.1, 0.945, 0.90), Vector3(0.52, 1.10, 0.66), 0.02, SIYAH)
	# Izgara ve kuyruk paneli
	k.kutu(Vector3(0, 0.67, 1.955), Vector3(0.72, 0.15, 0.05), SIYAH, 0.01)
	for i in 4:
		k.kutu(Vector3(0, 0.615 + i * 0.036, 1.985), Vector3(0.66, 0.010, 0.02), CELIK)
	k.kutu(Vector3(0, 0.56, -2.03), Vector3(1.44, 0.30, 0.05), BOYA_KOYU)
	# Gosterge paneli, direksiyon, egzoz
	k.kutu(Vector3(0, 0.80, 0.66), Vector3(1.46, 0.20, 0.24), PLASTIK, 0.04)
	k.kutu(Vector3(0.38, 0.92, 0.62), Vector3(0.36, 0.07, 0.16), PLASTIK, 0.02)
	k.cubuk(Vector3(0.38, 0.84, 0.60), Vector3(0.38, 0.90, 0.42), 0.05, SIYAH)
	for i in 10:
		var a0 := TAU * i / 10.0
		var a1 := TAU * (i + 1) / 10.0
		var m := Vector3(0.38, 0.90, 0.42)
		var u := Vector3(0.17, 0, 0)
		var w := Vector3(0, 0.155, 0.06)
		k.cubuk(m + u * cos(a0) + w * sin(a0), m + u * cos(a1) + w * sin(a1), 0.03, SIYAH)
	k.cubuk(Vector3(-0.30, 0.24, -0.4), Vector3(-0.30, 0.26, -1.3), 0.06, KOYU_CELIK)
	k.kutu(Vector3(-0.32, 0.29, -1.62), Vector3(0.26, 0.14, 0.50), KOYU_CELIK, 0.04)
	k.silindir(Vector3(-0.42, 0.27, -1.85), Vector3(-0.42, 0.27, -2.16), 0.035, 0.035, 8, CELIK, SIYAH)
	# Yakit deposu
	k.kutu(Vector3(0.15, 0.30, -1.25), Vector3(0.80, 0.16, 0.42), Color(0.28, 0.27, 0.27), 0.04)
	return k


static func _parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	match kimlik:
		"kaput":
			k.levha(PackedVector2Array([Vector2(0.93, 0.925), Vector2(1.5, 0.855), Vector2(1.98, 0.785), Vector2(1.985, 0.81), Vector2(1.5, 0.89), Vector2(0.93, 0.955)]), 0, -0.68, 0.68, BOYA)
			k.levha(PackedVector2Array([Vector2(1.0, 0.95), Vector2(1.5, 0.887), Vector2(1.90, 0.822), Vector2(1.5, 0.910), Vector2(1.05, 0.965)]), 0, -0.36, 0.36, BOYA)
		"bagaj":
			k.kutu(Vector3(0, 0.945, -1.76), Vector3(1.38, 0.035, 0.58), BOYA, 0.012)
			k.kutu(Vector3(0, 0.83, -2.045), Vector3(1.10, 0.21, 0.04), BOYA, 0.012)
			k.kutu(Vector3(0, 0.79, -2.072), Vector3(0.46, 0.11, 0.02), Color(0.88, 0.88, 0.86))
			k.kutu(Vector3(0.20, 0.79, -2.075), Vector3(0.05, 0.11, 0.02), Color(0.20, 0.34, 0.66))
			k.kutu(Vector3(0, 0.90, -2.07), Vector3(0.30, 0.025, 0.03), CELIK)
		"kapi_on_sol":
			_kapi(k, 1.0, true)
		"kapi_on_sag":
			_kapi(k, -1.0, true)
		"kapi_arka_sol":
			_kapi(k, 1.0, false)
		"kapi_arka_sag":
			_kapi(k, -1.0, false)
		"teker_on_sol":
			_teker(k, 1.0, TEKER_ON)
		"teker_on_sag":
			_teker(k, -1.0, TEKER_ON)
		"teker_arka_sol":
			_teker(k, 1.0, TEKER_ARKA)
		"teker_arka_sag":
			_teker(k, -1.0, TEKER_ARKA)
		"on_tampon":
			_tampon(k, 1.0)
		"arka_tampon":
			_tampon(k, -1.0)
		"farlar":
			for s: float in [-1.0, 1.0]:
				k.kutu(Vector3(s * 0.56, 0.67, 1.975), Vector3(0.34, 0.17, 0.06), Color(0.93, 0.92, 0.80), 0.02)
				k.silindir(Vector3(s * 0.50, 0.67, 2.0), Vector3(s * 0.50, 0.67, 2.02), 0.065, 0.05, 10, Color(1.0, 0.98, 0.88))
				k.kutu(Vector3(s * 0.77, 0.67, 1.965), Vector3(0.09, 0.15, 0.06), Color(0.93, 0.55, 0.18), 0.015)
		"aku":
			k.kutu(Vector3(0.46, 0.63, 1.12), Vector3(0.20, 0.18, 0.30), Color(0.12, 0.13, 0.16), 0.015)
			k.kutu(Vector3(0.46, 0.725, 1.12), Vector3(0.20, 0.03, 0.30), Color(0.90, 0.72, 0.16), 0.01)
			k.silindir(Vector3(0.46, 0.73, 1.03), Vector3(0.46, 0.78, 1.03), 0.028, 0.024, 8, Color(0.80, 0.18, 0.14))
			k.silindir(Vector3(0.46, 0.73, 1.21), Vector3(0.46, 0.78, 1.21), 0.028, 0.024, 8, KOYU_CELIK)
		"radyator":
			k.kutu(Vector3(0, 0.57, 1.84), Vector3(0.98, 0.34, 0.05), Color(0.52, 0.54, 0.56))
			for i in 9:
				k.kutu(Vector3(-0.40 + i * 0.10, 0.57, 1.87), Vector3(0.035, 0.30, 0.015), Color(0.36, 0.38, 0.40))
			for s: float in [-1.0, 1.0]:
				k.kutu(Vector3(s * 0.50, 0.57, 1.84), Vector3(0.07, 0.38, 0.08), SIYAH, 0.015)
			k.silindir(Vector3(0.16, 0.57, 1.80), Vector3(0.16, 0.57, 1.76), 0.16, 0.16, 10, SIYAH)
			k.silindir(Vector3(-0.30, 0.76, 1.84), Vector3(-0.30, 0.80, 1.84), 0.04, 0.04, 8, Color(0.85, 0.70, 0.18))
		"motor":
			_motor(k)
		"koltuklar":
			for s: float in [-1.0, 1.0]:
				k.kutu(Vector3(s * 0.38, 0.50, 0.12), Vector3(0.46, 0.16, 0.48), DOSEME, 0.04)
				k.kutu(Vector3(s * 0.38, 0.80, -0.14), Vector3(0.44, 0.56, 0.13), DOSEME, 0.04, Basis(Vector3.RIGHT, -0.22))
				k.kutu(Vector3(s * 0.38, 1.13, -0.22), Vector3(0.24, 0.13, 0.09), Kalip.acik(DOSEME, -0.15), 0.03, Basis(Vector3.RIGHT, -0.22))
			k.kutu(Vector3(0, 0.50, -0.68), Vector3(1.26, 0.18, 0.44), DOSEME, 0.04)
			k.kutu(Vector3(0, 0.78, -0.94), Vector3(1.26, 0.48, 0.12), DOSEME, 0.04, Basis(Vector3.RIGHT, -0.18))
		"tesisat":
			# Gosterge altindaki renkli kablo demeti
			var kablo: Array[Color] = [Color(0.86, 0.20, 0.15), Color(0.95, 0.72, 0.15), Color(0.20, 0.45, 0.80), Color(0.25, 0.62, 0.32), Color(0.85, 0.47, 0.20)]
			for i in 5:
				var y := 0.60 + i * 0.032
				var z := 0.52 - (i % 2) * 0.05
				var once := Vector3(-0.60, y, z)
				for j in 6:
					var x := -0.60 + (j + 1) * 0.21
					var son := Vector3(x, y + sin(x * 7.0 + i * 1.9) * 0.045 - 0.03, z + cos(x * 6.0 + i) * 0.03)
					k.cubuk(once, son, 0.030, kablo[i])
					once = son
			for x: float in [-0.60, -0.10, 0.36, 0.66]:
				k.kutu(Vector3(x, 0.63, 0.49), Vector3(0.09, 0.15, 0.10), Color(0.90, 0.88, 0.80), 0.01)
			for x: float in [-0.35, 0.14]:
				k.cubuk(Vector3(x, 0.60, 0.50), Vector3(x + 0.05, 0.40, 0.46), 0.03, kablo[4])
				k.kutu(Vector3(x + 0.05, 0.38, 0.46), Vector3(0.07, 0.07, 0.07), SIYAH)
		"katalizor":
			k.silindir(Vector3(0.36, 0.22, 0.22), Vector3(0.36, 0.22, 0.68), 0.095, 0.095, 10, Color(0.66, 0.60, 0.50), CELIK)
			k.silindir(Vector3(0.36, 0.22, 0.68), Vector3(0.36, 0.22, 0.80), 0.095, 0.04, 10, CELIK)
			k.silindir(Vector3(0.36, 0.22, 0.22), Vector3(0.36, 0.22, 0.10), 0.095, 0.04, 10, CELIK)
			k.silindir(Vector3(0.36, 0.22, 0.80), Vector3(0.36, 0.24, 1.0), 0.035, 0.035, 8, KOYU_CELIK)
			k.silindir(Vector3(0.36, 0.22, 0.10), Vector3(0.36, 0.24, -0.15), 0.035, 0.035, 8, KOYU_CELIK)
	return k


static func _kapi(k: Kalip, s: float, on: bool) -> void:
	var alt: PackedVector2Array
	var cam: PackedVector2Array
	var kol_z: float
	if on:
		alt = PackedVector2Array([Vector2(-0.195, 0.385), Vector2(0.785, 0.385), Vector2(0.795, 0.93), Vector2(-0.195, 0.93)])
		cam = PackedVector2Array([Vector2(-0.195, 0.92), Vector2(0.76, 0.92), Vector2(0.13, 1.375), Vector2(-0.195, 1.375)])
		kol_z = -0.07
	else:
		alt = PackedVector2Array([Vector2(-0.255, 0.385), Vector2(-0.255, 0.93), Vector2(-1.045, 0.93), Vector2(-1.045, 0.80), Vector2(-0.905, 0.56), Vector2(-0.83, 0.385)])
		cam = PackedVector2Array([Vector2(-0.255, 0.92), Vector2(-1.02, 0.92), Vector2(-0.90, 1.375), Vector2(-0.255, 1.375)])
		kol_z = -0.90
	k.levha(alt, 0, s * 0.78, s * (EN + 0.012), BOYA, 0.03, Color(0.30, 0.29, 0.29))
	# Cam ve cercevesi
	var ic := PackedVector3Array()
	for p in cam:
		ic.append(Vector3(s * 0.835, p.y, p.x))
	k.cift_dortgen(ic[0], ic[1], ic[2], ic[3], CAM)
	for i in 4:
		k.cubuk(ic[i], ic[(i + 1) % 4], 0.045, SIYAH if i == 0 else BOYA_KOYU)
	# Kol, bant, ayna
	k.kutu(Vector3(s * (EN + 0.025), 0.82, kol_z), Vector3(0.03, 0.035, 0.15), CELIK, 0.008)
	k.kutu(Vector3(s * (EN + 0.015), 0.56, 0.30 if on else -0.58), Vector3(0.02, 0.045, 0.94 if on else 0.60), SIYAH)
	k.kutu(Vector3(s * 0.77, 0.66, 0.30 if on else -0.56), Vector3(0.05, 0.20, 0.60 if on else 0.40), PLASTIK, 0.02)
	if on:
		k.kutu(Vector3(s * (EN + 0.09), 0.98, 0.62), Vector3(0.15, 0.11, 0.08), BOYA, 0.02)
		k.kutu(Vector3(s * (EN + 0.09), 0.98, 0.577), Vector3(0.12, 0.08, 0.01), CAM)


static func _teker(k: Kalip, s: float, z: float) -> void:
	var m := Vector3(s * 0.74, TEKER_YARICAP, z)
	var e := Vector3(s, 0, 0)
	var dilim := 16
	k.silindir(m - e * 0.10, m + e * 0.07, TEKER_YARICAP, TEKER_YARICAP, dilim, LASTIK)
	k.silindir(m + e * 0.07, m + e * 0.10, TEKER_YARICAP, TEKER_YARICAP - 0.05, dilim, Kalip.acik(LASTIK, 0.08), LASTIK)
	k.silindir(m + e * 0.09, m + e * 0.105, 0.235, 0.225, dilim, JANT, KOYU_CELIK)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		var d := Vector3(0, sin(a), cos(a))
		k.cubuk(m + e * 0.112 + d * 0.03, m + e * 0.108 + d * 0.215, 0.065, JANT, 0.03)
	k.silindir(m + e * 0.10, m + e * 0.135, 0.065, 0.05, 10, CELIK)


static func _tampon(k: Kalip, s: float) -> void:
	var z := 2.06 if s > 0.0 else -2.09
	k.kutu(Vector3(0, 0.45, z), Vector3(1.70, 0.21, 0.13), BOYA, 0.04)
	k.kutu(Vector3(0, 0.45, z + s * 0.066), Vector3(1.50, 0.05, 0.03), SIYAH)
	k.kutu(Vector3(0, 0.335, z - s * 0.02), Vector3(1.56, 0.06, 0.12), PLASTIK, 0.015)
	for y: float in [-1.0, 1.0]:
		k.kutu(Vector3(y * 0.865, 0.45, z - s * 0.20), Vector3(0.05, 0.19, 0.34), BOYA, 0.015)
	if s > 0.0:
		k.kutu(Vector3(0, 0.40, z + 0.075), Vector3(0.46, 0.10, 0.02), Color(0.88, 0.88, 0.86))
		k.kutu(Vector3(0.20, 0.40, z + 0.078), Vector3(0.05, 0.10, 0.02), Color(0.20, 0.34, 0.66))


static func _motor(k: Kalip) -> void:
	var blok := Color(0.50, 0.51, 0.53)
	k.kutu(Vector3(0, 0.47, 1.30), Vector3(0.42, 0.24, 0.52), blok, 0.03)
	k.kutu(Vector3(0, 0.34, 1.30), Vector3(0.30, 0.08, 0.44), KOYU_CELIK, 0.02)
	k.kutu(Vector3(0, 0.64, 1.30), Vector3(0.30, 0.12, 0.50), Color(0.58, 0.59, 0.60), 0.02)
	k.kutu(Vector3(0, 0.735, 1.30), Vector3(0.22, 0.08, 0.46), Color(0.76, 0.24, 0.16), 0.025)
	k.silindir(Vector3(0, 0.77, 1.42), Vector3(0, 0.80, 1.42), 0.035, 0.035, 8, SIYAH)
	for i in 4:
		k.cubuk(Vector3(0.14, 0.62, 1.12 + i * 0.12), Vector3(0.28, 0.52, 1.14 + i * 0.11), 0.05, Color(0.55, 0.42, 0.33))
		k.kutu(Vector3(0, 0.78, 1.12 + i * 0.085), Vector3(0.045, 0.03, 0.045), SIYAH)
	k.cubuk(Vector3(0.30, 0.50, 1.08), Vector3(0.30, 0.50, 1.52), 0.07, Color(0.50, 0.38, 0.30))
	k.silindir(Vector3(-0.32, 0.60, 1.20), Vector3(-0.32, 0.72, 1.20), 0.12, 0.12, 12, PLASTIK, KOYU_CELIK)
	k.cubuk(Vector3(-0.24, 0.66, 1.26), Vector3(-0.12, 0.66, 1.40), 0.06, SIYAH)
	# Kasnaklar ve kayis
	k.silindir(Vector3(0, 0.44, 1.56), Vector3(0, 0.44, 1.61), 0.09, 0.09, 12, KOYU_CELIK, CELIK)
	k.silindir(Vector3(0.15, 0.62, 1.56), Vector3(0.15, 0.62, 1.61), 0.055, 0.055, 10, KOYU_CELIK, CELIK)
	k.silindir(Vector3(-0.13, 0.62, 1.56), Vector3(-0.13, 0.62, 1.61), 0.055, 0.055, 10, KOYU_CELIK, CELIK)
	k.cubuk(Vector3(0.085, 0.43, 1.585), Vector3(0.20, 0.62, 1.585), 0.02, SIYAH)
	k.cubuk(Vector3(-0.085, 0.43, 1.585), Vector3(-0.18, 0.62, 1.585), 0.02, SIYAH)
	k.cubuk(Vector3(-0.13, 0.675, 1.585), Vector3(0.15, 0.675, 1.585), 0.02, SIYAH)
	# Sanziman
	k.silindir(Vector3(0, 0.46, 1.04), Vector3(0, 0.44, 0.88), 0.17, 0.10, 10, KOYU_CELIK, blok)


static func _leke_dokusu() -> Texture2D:
	var g := FastNoiseLite.new()
	g.seed = 7
	g.frequency = 0.022
	g.fractal_octaves = 3
	var resim := g.get_seamless_image(128, 128)
	resim.convert(Image.FORMAT_L8)
	resim.generate_mipmaps()
	return ImageTexture.create_from_image(resim)

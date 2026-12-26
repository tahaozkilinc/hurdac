class_name VagonModeli
extends RefCounted
## Eski yuk vagonu (kisaltilmis): ahsap cakma yanlar, surgulu kapilar, teker takimlari, tamponlar.

const YUKSEKLIK := 2.10
const AKS := 1.25
const R := 0.36
const SIVI_YERI := {"yag": Vector3(0.62, 0.36, AKS)}
const SIVI_ISARET := {"yag": Vector3(0.94, 0.72, 1.72)}
static var YERLESIM := {
	"vagon_kapi_sol": AracTurleri.yer(Vector3(0.90, 1.32, 0), Vector3(1, 0, 0), Vector3(0.97, 1.30, 0)),
	"vagon_kapi_sag": AracTurleri.yer(Vector3(-0.90, 1.32, 0), Vector3(-1, 0, 0), Vector3(-0.97, 1.30, 0)),
	"teker_takimi_on": AracTurleri.yer(Vector3(0, R, AKS), Vector3(1, 0, 0), Vector3(0.74, 0.34, AKS)),
	"teker_takimi_arka": AracTurleri.yer(Vector3(0, R, -AKS), Vector3(1, 0, 0), Vector3(0.74, 0.34, -AKS)),
	"makas_sol": AracTurleri.yer(Vector3(0.82, 0.58, 0), Vector3(1, 0, 0), Vector3(0.94, 0.60, 0.86)),
	"makas_sag": AracTurleri.yer(Vector3(-0.82, 0.58, 0), Vector3(-1, 0, 0), Vector3(-0.94, 0.60, 0.86)),
	"tampon_on": AracTurleri.yer(Vector3(0, 0.72, 2.10), Vector3(0, 0, 1), Vector3(0.56, 0.74, 2.26)),
	"tampon_arka": AracTurleri.yer(Vector3(0, 0.72, -2.10), Vector3(0, 0, -1), Vector3(0.56, 0.74, -2.26)),
	"kanca_on": AracTurleri.yer(Vector3(0, 0.70, 2.12), Vector3(0, 0, 1), Vector3(-0.05, 0.62, 2.28)),
	"kanca_arka": AracTurleri.yer(Vector3(0, 0.70, -2.12), Vector3(0, 0, -1), Vector3(-0.05, 0.62, -2.28)),
	"fren": AracTurleri.yer(Vector3(0, 0.45, -0.25), Vector3(-1, 0, 0), Vector3(-0.70, 0.32, -0.30)),
	"jenerator": AracTurleri.yer(Vector3(0, 0.45, 0.40), Vector3(1, 0, 0), Vector3(0.70, 0.32, 0.36)),
	"cati_kapagi": AracTurleri.yer(Vector3(0, 2.05, 0), Vector3(0, 1, 0), Vector3(0, 2.14, 0)),
}


## Tavan kavisi
static func sekil(v: Vector3) -> Vector3:
	if v.y > 1.92:
		return Vector3(v.x, v.y - 0.16 * pow(absf(v.x) / 0.92, 2.0), v.z)
	return v


static func govde_kur() -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var bk := AracModeli.BOYA_KOYU
	var koyu := AracModeli.KOYU_CELIK
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.70, 0.74, 0), Vector3(0.12, 0.18, 4.10), koyu)
		# Yan tahtalar: kapinin iki yani
		for z: float in [-1.0, 1.0]:
			for i in 5:
				k.kutu(Vector3(s * 0.86, 0.96 + i * 0.205, z * 1.30), Vector3(0.05, 0.19, 1.44), b if i % 2 == 0 else bk, 0.008)
			for q: float in [0.62, 1.30, 1.98]:
				k.kutu(Vector3(s * 0.90, 1.36, z * q), Vector3(0.05, 1.12, 0.09), koyu)
			k.cubuk(Vector3(s * 0.90, 0.88, z * 0.66), Vector3(s * 0.90, 1.84, z * 1.28), 0.05, koyu)
		k.kutu(Vector3(s * 0.90, 1.90, 0), Vector3(0.06, 0.07, 4.05), koyu)
		k.kutu(Vector3(s * 0.94, 0.86, 0), Vector3(0.04, 0.05, 2.60), AracModeli.CELIK)
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(0, 0.74, s * 2.03), Vector3(1.60, 0.24, 0.10), koyu)
		for i in 5:
			k.kutu(Vector3(0, 0.96 + i * 0.205, s * 2.0), Vector3(1.70, 0.19, 0.05), bk if i % 2 == 0 else b, 0.008)
		for x: float in [-0.45, 0.45]:
			k.kutu(Vector3(x, 1.36, s * 2.04), Vector3(0.09, 1.12, 0.05), koyu)
	k.kutu(Vector3(0, 0.84, 0), Vector3(1.66, 0.06, 4.0), Color(0.45, 0.34, 0.24))
	k.kutu(Vector3(0, 2.02, 0), Vector3(1.90, 0.06, 4.16), Color(0.42, 0.44, 0.46), 0.01)
	for z: float in [-1.6, -0.9, 0.9, 1.6]:
		k.kutu(Vector3(0, 2.06, z), Vector3(1.88, 0.03, 0.06), koyu)
	# Yan levha numarasi
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.925, 1.10, 1.30), Vector3(0.01, 0.20, 0.46), Color(0.90, 0.88, 0.80))
		for i in 4:
			k.kutu(Vector3(s * 0.932, 1.10, 1.14 + i * 0.105), Vector3(0.006, 0.11, 0.06), AracModeli.SIYAH)
	# Merdiven
	for i in 5:
		k.kutu(Vector3(0.62, 0.95 + i * 0.21, 2.10), Vector3(0.30, 0.03, 0.04), AracModeli.CELIK)
	return k


static func parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	var koyu := AracModeli.KOYU_CELIK
	var celik := AracModeli.CELIK
	var s := 1.0 if kimlik.ends_with("sol") else -1.0
	var u := -1.0 if kimlik.ends_with("arka") else 1.0
	match kimlik:
		"vagon_kapi_sol", "vagon_kapi_sag":
			k.kutu(Vector3(s * 0.92, 1.37, 0), Vector3(0.06, 1.02, 1.20), AracModeli.BOYA, 0.015)
			for z: float in [-0.55, 0.55]:
				k.kutu(Vector3(s * 0.955, 1.37, z), Vector3(0.03, 1.02, 0.08), koyu)
			k.cubuk(Vector3(s * 0.955, 0.90, -0.52), Vector3(s * 0.955, 1.84, 0.52), 0.06, koyu)
			k.kutu(Vector3(s * 0.98, 1.30, 0.40), Vector3(0.03, 0.05, 0.22), celik)
		"teker_takimi_on", "teker_takimi_arka":
			var z := u * AKS
			k.silindir(Vector3(-0.78, R, z), Vector3(0.78, R, z), 0.07, 0.07, 10, celik)
			for t: float in [-1.0, 1.0]:
				k.silindir(Vector3(t * 0.52, R, z), Vector3(t * 0.58, R, z), R, R, 18, Color(0.40, 0.38, 0.36), koyu)
				k.silindir(Vector3(t * 0.58, R, z), Vector3(t * 0.66, R, z), R - 0.05, R - 0.06, 18, Color(0.64, 0.62, 0.60), Color(0.50, 0.44, 0.38))
				k.silindir(Vector3(t * 0.66, R, z), Vector3(t * 0.74, R, z), 0.13, 0.12, 10, koyu)
		"makas_sol", "makas_sag":
			for z: float in [-AKS, AKS]:
				for i in 4:
					k.kutu(Vector3(s * 0.84, 0.50 + i * 0.045, z), Vector3(0.10, 0.04, 0.90 - (3 - i) * 0.18), koyu if i % 2 == 0 else Color(0.42, 0.38, 0.35))
				k.kutu(Vector3(s * 0.84, 0.36, z), Vector3(0.16, 0.24, 0.22), Color(0.36, 0.35, 0.34), 0.02)
		"tampon_on", "tampon_arka":
			for x: float in [-0.56, 0.56]:
				k.silindir(Vector3(x, 0.74, u * 2.06), Vector3(x, 0.74, u * 2.18), 0.09, 0.07, 10, koyu)
				k.silindir(Vector3(x, 0.74, u * 2.18), Vector3(x, 0.74, u * 2.23), 0.16, 0.15, 14, celik)
		"kanca_on", "kanca_arka":
			k.cubuk(Vector3(0, 0.74, u * 2.06), Vector3(0, 0.74, u * 2.20), 0.09, koyu)
			k.cubuk(Vector3(0, 0.74, u * 2.20), Vector3(0, 0.66, u * 2.25), 0.07, celik)
			for i in 3:
				k.kutu(Vector3(0, 0.60 - i * 0.09, u * 2.22), Vector3(0.09 if i % 2 == 0 else 0.03, 0.10, 0.03 if i % 2 == 0 else 0.09), celik)
		"fren":
			k.silindir(Vector3(-0.44, 0.48, -0.30), Vector3(0.14, 0.48, -0.30), 0.17, 0.17, 12, Color(0.30, 0.42, 0.52), koyu)
			k.cubuk(Vector3(0.14, 0.48, -0.30), Vector3(0.42, 0.44, -0.50), 0.05, celik)
		"jenerator":
			k.silindir(Vector3(0.02, 0.46, 0.38), Vector3(0.52, 0.46, 0.38), 0.19, 0.19, 12, Color(0.44, 0.47, 0.42), koyu)
			k.silindir(Vector3(0.12, 0.46, 0.38), Vector3(0.40, 0.46, 0.38), 0.20, 0.20, 12, Color(0.80, 0.45, 0.20))
			k.kutu(Vector3(0.27, 0.66, 0.38), Vector3(0.40, 0.06, 0.24), koyu)
		"cati_kapagi":
			k.kutu(Vector3(0, 2.07, 0), Vector3(0.72, 0.05, 0.90), AracModeli.BOYA, 0.02)
			k.kutu(Vector3(0, 2.10, 0.26), Vector3(0.24, 0.03, 0.04), celik)
	return k

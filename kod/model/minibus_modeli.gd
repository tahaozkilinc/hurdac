class_name MinibusModeli
extends RefCounted
## Hurda minibus: kisa burun, surgulu kapi, arkada cift kanat.

const YUKSEKLIK := 1.98
const ON := 1.45
const ARKA := -1.38
const X := 0.90
const SIVI_YERI := {"yakit": Vector3(0.74, 0.30, -0.70), "yag": Vector3(0.30, 0.32, 1.45), "antifriz": Vector3(-0.25, 0.32, 1.95)}
const SIVI_ISARET := {"yakit": Vector3(0.94, 0.55, -1.95), "yag": Vector3(0.62, 0.20, 1.92), "antifriz": Vector3(-0.32, 0.20, 2.18)}
static var YERLESIM := {
	"kaput": AracTurleri.yer(Vector3(0, 1.06, 1.42), Vector3(0, 1, 0.2), Vector3(0, 1.06, 1.78), Vector3(1, 0, 0), -50.0),
	"kapi_on_sol": AracTurleri.yer(Vector3(0.88, 1.0, 1.0), Vector3(1, 0, 0), Vector3(0.95, 0.80, 0.55), Vector3(0, 1, 0), -58.0),
	"kapi_on_sag": AracTurleri.yer(Vector3(-0.88, 1.0, 1.0), Vector3(-1, 0, 0), Vector3(-0.95, 0.80, 0.55), Vector3(0, 1, 0), 58.0),
	"surgu_kapi": AracTurleri.yer(Vector3(-0.92, 1.0, -0.36), Vector3(-1, 0, 0), Vector3(-0.96, 1.05, -0.36)),
	"arka_kapi": AracTurleri.yer(Vector3(0, 1.1, -2.12), Vector3(0, 0, -1), Vector3(0, 1.0, -2.2)),
	"teker_on_sol": AracTurleri.yer(Vector3(0.78, 0.34, ON), Vector3(1, 0, 0), Vector3(0.92, 0.34, ON)),
	"teker_on_sag": AracTurleri.yer(Vector3(-0.78, 0.34, ON), Vector3(-1, 0, 0), Vector3(-0.92, 0.34, ON)),
	"teker_arka_sol": AracTurleri.yer(Vector3(0.78, 0.34, ARKA), Vector3(1, 0, 0), Vector3(0.92, 0.34, ARKA)),
	"teker_arka_sag": AracTurleri.yer(Vector3(-0.78, 0.34, ARKA), Vector3(-1, 0, 0), Vector3(-0.92, 0.34, ARKA)),
	"on_tampon": AracTurleri.yer(Vector3(0, 0.45, 2.14), Vector3(0, 0, 1), Vector3(0, 0.42, 2.25)),
	"farlar": AracTurleri.yer(Vector3(0, 0.74, 2.08), Vector3(0, 0, 1), Vector3(0.56, 0.76, 2.16)),
	"aku": AracTurleri.yer(Vector3(0.52, 0.80, 1.62), Vector3(0, 1, 0), Vector3(0.52, 0.92, 1.62)),
	"radyator": AracTurleri.yer(Vector3(0, 0.66, 1.98), Vector3(0, 1, 0.15), Vector3(-0.34, 0.90, 1.98)),
	"motor": AracTurleri.yer(Vector3(0, 0.66, 1.58), Vector3(0, 1, 0), Vector3(0, 0.98, 1.58)).merged({"vinc": 3.33}),
	"on_koltuk": AracTurleri.yer(Vector3(0, 0.8, 0.45), Vector3(1, 0.15, 0), Vector3(0.48, 0.95, 0.42)),
	"yolcu_koltuk": AracTurleri.yer(Vector3(0, 0.8, -0.9), Vector3(-1, 0.15, 0), Vector3(-0.50, 0.95, -0.55)),
	"tesisat": AracTurleri.yer(Vector3(0, 0.95, 0.98), Vector3(1, 0.25, 0), Vector3(0.62, 1.05, 0.90)),
	"katalizor": AracTurleri.yer(Vector3(0.40, 0.22, 0.45), Vector3(1, -0.1, 0), Vector3(0.92, 0.24, 0.62)),
}


## Yukari dogru hafif daralma ve yumusak tavan kosesi.
static func sekil(v: Vector3) -> Vector3:
	var ust := clampf((v.y - 1.0) / 0.95, 0.0, 1.0)
	return Vector3(v.x * lerpf(1.0, 0.90, ust * ust), v.y, v.z)


static func govde_kur() -> Kalip:
	var k := Kalip.new()
	var ic := Color(0.24, 0.24, 0.26)
	var b := AracModeli.BOYA
	var bk := AracModeli.BOYA_KOYU
	k.kutu(Vector3(0, 0.36, -0.55), Vector3(1.60, 0.06, 3.10), ic)
	k.kutu(Vector3(0, 0.72, 1.06), Vector3(1.60, 0.70, 0.05), bk)
	k.kutu(Vector3(0, 1.93, -0.52), Vector3(1.78, 0.07, 3.20), b, 0.03)
	for z: float in [-1.7, -1.1, -0.5, 0.1]:
		k.kutu(Vector3(0, 1.965, z), Vector3(1.50, 0.02, 0.06), bk)
	k.kutu(Vector3(0, 0.40, 2.0), Vector3(1.50, 0.12, 0.07), AracModeli.KOYU_CELIK)
	k.kutu(Vector3(0, 0.90, 2.03), Vector3(1.56, 0.08, 0.08), b, 0.02)
	k.kutu(Vector3(0, 0.74, 2.02), Vector3(0.70, 0.20, 0.05), AracModeli.SIYAH, 0.01)
	for i in 4:
		k.kutu(Vector3(0, 0.67 + i * 0.045, 2.05), Vector3(0.64, 0.012, 0.02), AracModeli.CELIK)
	for s: float in [-1.0, 1.0]:
		var on := PackedVector2Array([Vector2(1.02, 0.36)])
		on.append_array(AracModeli.kemer(ON, 176.0, 4.0, 8))
		on.append_array([Vector2(2.03, 0.42), Vector2(2.06, 0.90), Vector2(1.62, 1.04), Vector2(1.02, 1.08)])
		k.levha(on, 0, s * 0.72, s * X, b, 0.035, bk)
		var arka := PackedVector2Array([Vector2(-0.88, 1.08), Vector2(-0.88, 0.36)])
		arka.append_array(AracModeli.kemer(ARKA, 4.0, 176.0, 8))
		arka.append_array([Vector2(-2.08, 0.42), Vector2(-2.08, 1.08)])
		k.levha(arka, 0, s * 0.74, s * X, b, 0.035, bk)
		k.kutu(Vector3(s * 0.62, 0.62, 1.52), Vector3(0.04, 0.50, 0.92), ic)
		k.kutu(Vector3(s * 0.64, 0.60, ARKA), Vector3(0.05, 0.44, 0.92), ic)
		# Direkler, tavan kirisi, arka camlar
		k.levha(PackedVector2Array([Vector2(1.50, 1.04), Vector2(1.62, 1.04), Vector2(1.14, 1.92), Vector2(1.02, 1.92)]), 0, s * 0.82, s * X, b, 0.02, bk)
		for z: float in [0.13, -0.88, -2.04]:
			k.kutu(Vector3(s * 0.86, 1.48, z), Vector3(0.08, 0.86, 0.10), b, 0.015)
		k.kutu(Vector3(s * 0.86, 1.84, -0.50), Vector3(0.08, 0.12, 3.10), b, 0.015)
		AracTurleri.yan_cam(k, s * 0.87, [Vector2(-0.94, 1.12), Vector2(-1.98, 1.12), Vector2(-1.98, 1.76), Vector2(-0.94, 1.76)])
		k.kutu(Vector3(s * 0.905, 0.96, -1.48), Vector3(0.02, 0.05, 1.16), AracModeli.SIYAH)
		k.kutu(Vector3(s * 0.80, 0.92, -2.10), Vector3(0.13, 0.30, 0.04), Color(0.72, 0.12, 0.10), 0.01)
	# Sol orta yan sabit, sagda surgulu kapi
	k.levha(PackedVector2Array([Vector2(0.14, 0.36), Vector2(0.14, 1.08), Vector2(-0.88, 1.08), Vector2(-0.88, 0.36)]), 0, 0.78, X, b, 0.02, bk)
	AracTurleri.yan_cam(k, 0.87, [Vector2(0.08, 1.12), Vector2(-0.83, 1.12), Vector2(-0.83, 1.76), Vector2(0.08, 1.76)])
	k.cift_dortgen(Vector3(-0.80, 1.07, 1.56), Vector3(0.80, 1.07, 1.56), Vector3(0.80, 1.88, 1.10), Vector3(-0.80, 1.88, 1.10), AracModeli.CAM)
	k.cubuk(Vector3(-0.5, 1.07, 1.59), Vector3(0.0, 1.30, 1.45), 0.02, AracModeli.SIYAH)
	k.cubuk(Vector3(0.15, 1.07, 1.59), Vector3(0.62, 1.30, 1.45), 0.02, AracModeli.SIYAH)
	k.kutu(Vector3(0, 1.02, 1.16), Vector3(1.56, 0.16, 0.30), AracModeli.PLASTIK, 0.04)
	k.cubuk(Vector3(0.42, 1.08, 1.05), Vector3(0.42, 1.16, 0.86), 0.05, AracModeli.SIYAH)
	k.silindir(Vector3(0.42, 1.15, 0.87), Vector3(0.42, 1.17, 0.84), 0.19, 0.19, 12, AracModeli.SIYAH)
	k.cubuk(Vector3(-0.35, 0.25, 0.2), Vector3(-0.35, 0.25, -2.1), 0.07, AracModeli.KOYU_CELIK)
	k.kutu(Vector3(0.45, 0.30, -0.70), Vector3(0.56, 0.18, 0.70), Color(0.28, 0.27, 0.27), 0.04)
	k.kutu(Vector3(0, 0.40, -2.12), Vector3(1.66, 0.14, 0.10), AracModeli.PLASTIK, 0.02)
	return k


static func _kapi(k: Kalip, s: float) -> void:
	k.levha(PackedVector2Array([Vector2(0.20, 0.38), Vector2(1.00, 0.38), Vector2(1.00, 1.08), Vector2(0.20, 1.08)]), 0, s * 0.80, s * (X + 0.012), AracModeli.BOYA, 0.03, Color(0.30, 0.29, 0.29))
	AracTurleri.yan_cam(k, s * 0.88, [Vector2(0.21, 1.08), Vector2(1.36, 1.08), Vector2(1.02, 1.80), Vector2(0.21, 1.80)], AracModeli.BOYA_KOYU)
	k.kutu(Vector3(s * (X + 0.025), 0.94, 0.32), Vector3(0.03, 0.035, 0.15), AracModeli.CELIK, 0.008)
	k.kutu(Vector3(s * (X + 0.02), 1.22, 1.24), Vector3(0.12, 0.24, 0.07), AracModeli.SIYAH, 0.02)


static func parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	var s := 1.0 if kimlik.ends_with("sol") else -1.0
	match kimlik:
		"kaput":
			k.levha(PackedVector2Array([Vector2(1.50, 1.045), Vector2(2.04, 0.95), Vector2(2.05, 0.985), Vector2(1.50, 1.085)]), 0, -0.74, 0.74, AracModeli.BOYA)
		"kapi_on_sol", "kapi_on_sag":
			_kapi(k, s)
		"surgu_kapi":
			k.levha(PackedVector2Array([Vector2(0.12, 0.38), Vector2(0.12, 1.08), Vector2(-0.86, 1.08), Vector2(-0.86, 0.38)]), 0, -0.80, -(X + 0.02), AracModeli.BOYA, 0.03, Color(0.30, 0.29, 0.29))
			AracTurleri.yan_cam(k, -0.89, [Vector2(0.08, 1.10), Vector2(-0.82, 1.10), Vector2(-0.82, 1.78), Vector2(0.08, 1.78)], AracModeli.BOYA_KOYU)
			k.kutu(Vector3(-0.935, 0.94, -0.04), Vector3(0.03, 0.16, 0.05), AracModeli.CELIK, 0.008)
			k.kutu(Vector3(-0.93, 0.62, -0.36), Vector3(0.02, 0.05, 0.92), AracModeli.SIYAH)
		"arka_kapi":
			for t: float in [-1.0, 1.0]:
				k.kutu(Vector3(t * 0.41, 0.80, -2.115), Vector3(0.78, 0.66, 0.05), AracModeli.BOYA, 0.015)
				k.kutu(Vector3(t * 0.41, 1.46, -2.115), Vector3(0.78, 0.62, 0.03), AracModeli.BOYA_KOYU)
				k.kutu(Vector3(t * 0.41, 1.46, -2.125), Vector3(0.62, 0.46, 0.03), AracModeli.CAM)
				k.kutu(Vector3(t * 0.08, 0.98, -2.15), Vector3(0.05, 0.16, 0.03), AracModeli.CELIK)
			k.kutu(Vector3(0.40, 0.66, -2.148), Vector3(0.44, 0.11, 0.01), Color(0.88, 0.88, 0.86))
		"teker_on_sol", "teker_on_sag":
			AracTurleri.teker(k, s, 0.78, ON, 0.34, 0.20, Color(0.80, 0.80, 0.80))
		"teker_arka_sol", "teker_arka_sag":
			AracTurleri.teker(k, s, 0.78, ARKA, 0.34, 0.20, Color(0.80, 0.80, 0.80))
		"on_tampon":
			k.kutu(Vector3(0, 0.45, 2.13), Vector3(1.76, 0.22, 0.14), AracModeli.PLASTIK, 0.04)
			k.kutu(Vector3(0, 0.42, 2.21), Vector3(0.46, 0.10, 0.02), Color(0.88, 0.88, 0.86))
		"farlar":
			for t: float in [-1.0, 1.0]:
				k.kutu(Vector3(t * 0.60, 0.74, 2.06), Vector3(0.36, 0.22, 0.06), Color(0.93, 0.92, 0.80), 0.02)
				k.kutu(Vector3(t * 0.83, 0.74, 2.04), Vector3(0.09, 0.20, 0.06), Color(0.93, 0.55, 0.18), 0.015)
		"aku":
			AracTurleri.hazir(k, "aku", Vector3(0.46, 0.63, 1.12), Vector3(0.52, 0.72, 1.62))
		"radyator":
			AracTurleri.hazir(k, "radyator", Vector3(0, 0.57, 1.84), Vector3(0, 0.66, 1.96), Vector3(1.05, 1.0, 1.0))
		"motor":
			AracTurleri.hazir(k, "motor", Vector3(0, 0.55, 1.30), Vector3(0, 0.62, 1.52), Vector3(1.05, 1.05, 0.95))
		"on_koltuk":
			for t: float in [-1.0, 1.0]:
				_koltuk(k, t * 0.42, 0.50, 0.56)
		"yolcu_koltuk":
			for z: float in [-0.55, -1.35]:
				for x: float in [-0.52, 0.0, 0.52]:
					_koltuk(k, x, z, 0.46)
		"tesisat":
			AracTurleri.kablo(k, Vector3(-0.68, 0.84, 0.98), Vector3(0.70, 0.84, 0.98))
		"katalizor":
			AracTurleri.hazir(k, "katalizor", Vector3(0.36, 0.22, 0.45), Vector3(0.40, 0.22, 0.45))
	return k


static func _koltuk(k: Kalip, x: float, z: float, en: float) -> void:
	var d := Color(0.30, 0.40, 0.52)
	k.kutu(Vector3(x, 0.62, z), Vector3(en, 0.14, 0.44), d, 0.04)
	k.kutu(Vector3(x, 0.94, z - 0.24), Vector3(en, 0.60, 0.12), d, 0.04, Basis(Vector3.RIGHT, -0.16))
	k.kutu(Vector3(x, 0.47, z), Vector3(en * 0.6, 0.18, 0.30), AracModeli.KOYU_CELIK)

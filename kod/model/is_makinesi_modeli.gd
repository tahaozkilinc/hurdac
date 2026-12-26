class_name IsMakinesiModeli
extends RefCounted
## Hurda is makinesi: onde kovali yukleyici, arkada motor.

const YUKSEKLIK := 2.08
const ON := 0.72
const ARKA := -1.30
const R := 0.50
const SIVI_YERI := {"yakit": Vector3(0.60, 0.60, -0.45), "yag": Vector3(0.40, 0.55, -1.75), "antifriz": Vector3(-0.30, 0.60, -2.0)}
const SIVI_ISARET := {"yakit": Vector3(0.94, 0.62, -0.32), "yag": Vector3(0.70, 0.30, -2.18), "antifriz": Vector3(-0.50, 0.40, -2.22)}
static var YERLESIM := {
	"kova": AracTurleri.yer(Vector3(0, 0.45, 1.90), Vector3(0, 0, 1), Vector3(0, 0.62, 2.10)),
	"bom": AracTurleri.yer(Vector3(0, 0.95, 1.0), Vector3(0, 1, 0.3), Vector3(0, 1.05, 1.15)),
	"hidrolik_sol": AracTurleri.yer(Vector3(0.40, 0.72, 0.95), Vector3(1, 0.2, 0), Vector3(0.72, 1.14, 0.80)),
	"hidrolik_sag": AracTurleri.yer(Vector3(-0.40, 0.72, 0.95), Vector3(-1, 0.2, 0), Vector3(-0.72, 1.14, 0.80)),
	"teker_on_sol": AracTurleri.yer(Vector3(0.74, R, ON), Vector3(1, 0, 0), Vector3(0.95, R, ON)),
	"teker_on_sag": AracTurleri.yer(Vector3(-0.74, R, ON), Vector3(-1, 0, 0), Vector3(-0.95, R, ON)),
	"teker_arka_sol": AracTurleri.yer(Vector3(0.74, R, ARKA), Vector3(1, 0, 0), Vector3(0.95, R, ARKA)),
	"teker_arka_sag": AracTurleri.yer(Vector3(-0.74, R, ARKA), Vector3(-1, 0, 0), Vector3(-0.95, R, ARKA)),
	"motor_kapagi": AracTurleri.yer(Vector3(0, 1.36, -0.78), Vector3(0, 1, 0), Vector3(0, 1.45, -1.35), Vector3(1, 0, 0), 55.0),
	"agir_motor": AracTurleri.yer(Vector3(0, 1.0, -1.30), Vector3(0, 1, 0), Vector3(0, 1.34, -1.35)),
	"radyator": AracTurleri.yer(Vector3(0, 1.0, -1.98), Vector3(0, 0, -1), Vector3(-0.25, 1.05, -2.10)),
	"buyuk_aku": AracTurleri.yer(Vector3(-0.56, 0.92, -0.92), Vector3(0, 1, 0), Vector3(-0.56, 1.20, -0.92)),
	"kabin_kapisi": AracTurleri.yer(Vector3(0.62, 1.4, 0.24), Vector3(1, 0, 0), Vector3(0.68, 1.52, -0.12), Vector3(0, 1, 0), -58.0),
	"on_koltuk": AracTurleri.yer(Vector3(0, 1.2, -0.25), Vector3(1, 0.15, 0), Vector3(0.25, 1.28, -0.22)),
	"hidrolik_pompa": AracTurleri.yer(Vector3(0, 0.62, 0.15), Vector3(1, 0, 0), Vector3(0.62, 0.80, 0.14)),
	"karsi_agirlik": AracTurleri.yer(Vector3(0, 0.62, -2.10), Vector3(0, 0, -1), Vector3(0.10, 0.66, -2.24)),
	"tesisat": AracTurleri.yer(Vector3(0, 0.98, 0.18), Vector3(-1, 0.25, 0), Vector3(-0.62, 1.06, 0.10)),
}


static func sekil(v: Vector3) -> Vector3:
	return v


static func govde_kur() -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var bk := AracModeli.BOYA_KOYU
	var koyu := AracModeli.KOYU_CELIK
	# Sasi, akslar, on cerceve
	k.kutu(Vector3(0, 0.66, -0.75), Vector3(0.86, 0.28, 2.40), koyu, 0.03)
	k.kutu(Vector3(0, 0.62, 0.72), Vector3(0.70, 0.32, 0.72), bk, 0.04)
	for z: float in [ON, ARKA]:
		k.silindir(Vector3(-0.66, R, z), Vector3(0.66, R, z), 0.12, 0.12, 8, koyu)
	for s: float in [-1.0, 1.0]:
		k.levha(PackedVector2Array([Vector2(0.44, 0.70), Vector2(0.95, 0.70), Vector2(0.62, 1.22), Vector2(0.44, 1.22)]), 0, s * 0.24, s * 0.34, b, 0.01)
		k.levha(PackedVector2Array([Vector2(-0.62, 0.82), Vector2(-0.78, 1.10), Vector2(-1.82, 1.10), Vector2(-1.96, 0.82), Vector2(-2.04, 0.82), Vector2(-1.90, 1.18), Vector2(-0.70, 1.18), Vector2(-0.52, 0.82)]), 0, s * 0.56, s * 0.95, bk, 0.01)
		# Motor bolmesi yanlari
		k.kutu(Vector3(s * 0.52, 1.10, -1.38), Vector3(0.05, 0.50, 1.20), b, 0.01)
		for i in 5:
			k.kutu(Vector3(s * 0.55, 0.96 + i * 0.075, -1.55), Vector3(0.02, 0.03, 0.60), AracModeli.SIYAH)
		# Kabin direkleri
		for z: float in [-0.68, 0.32]:
			k.kutu(Vector3(s * 0.58, 1.46, z), Vector3(0.08, 1.10, 0.08), AracModeli.SIYAH, 0.01)
		k.kutu(Vector3(s * 0.40, 2.05, 0.38), Vector3(0.16, 0.12, 0.08), Color(1.0, 0.95, 0.75), 0.02)
		k.kutu(Vector3(s * 0.74, 0.70, -0.20), Vector3(0.24, 0.06, 0.40), AracModeli.CELIK)
	k.kutu(Vector3(0, 0.90, -0.18), Vector3(1.24, 0.10, 1.10), b, 0.02)
	k.kutu(Vector3(0, 2.02, -0.18), Vector3(1.36, 0.09, 1.22), b, 0.03)
	k.kutu(Vector3(0, 1.48, 0.33), Vector3(1.08, 0.94, 0.02), AracModeli.CAM)
	k.kutu(Vector3(0, 1.62, -0.69), Vector3(1.08, 0.66, 0.02), AracModeli.CAM)
	k.kutu(Vector3(-0.585, 1.48, -0.18), Vector3(0.02, 0.94, 0.90), AracModeli.CAM)
	k.kutu(Vector3(0, 1.08, 0.22), Vector3(0.40, 0.28, 0.16), AracModeli.PLASTIK, 0.03)
	k.silindir(Vector3(0, 1.28, 0.10), Vector3(0, 1.31, 0.06), 0.17, 0.17, 12, AracModeli.SIYAH)
	k.silindir(Vector3(0.36, 1.30, -1.0), Vector3(0.36, 1.86, -1.0), 0.05, 0.05, 8, AracModeli.CELIK, AracModeli.SIYAH)
	k.silindir(Vector3(-0.30, 2.06, -0.40), Vector3(-0.30, 2.08, -0.40), 0.10, 0.08, 10, Color(1.0, 0.55, 0.12))
	k.kutu(Vector3(0.62, 0.62, -0.30), Vector3(0.26, 0.30, 0.52), koyu, 0.03)
	return k


static func parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var celik := AracModeli.CELIK
	var s := 1.0 if kimlik.ends_with("sol") else -1.0
	match kimlik:
		"kova":
			var p := PackedVector2Array([Vector2(1.52, 0.22), Vector2(1.64, 0.12), Vector2(2.24, 0.10), Vector2(2.24, 0.15), Vector2(1.70, 0.20), Vector2(1.60, 0.36), Vector2(1.62, 0.62), Vector2(1.76, 0.86), Vector2(1.70, 0.90), Vector2(1.54, 0.68)])
			k.levha(p, 0, -0.92, 0.92, b, 0.0, Color(0.55, 0.53, 0.50))
			for t: float in [-1.0, 1.0]:
				k.levha(PackedVector2Array([Vector2(1.56, 0.22), Vector2(1.64, 0.12), Vector2(2.22, 0.12), Vector2(1.74, 0.88), Vector2(1.56, 0.66)]), 0, t * 0.88, t * 0.93, AracModeli.BOYA_KOYU)
			for i in 7:
				k.kutu(Vector3(-0.81 + i * 0.27, 0.13, 2.23), Vector3(0.09, 0.05, 0.10), celik)
		"bom":
			for t: float in [-1.0, 1.0]:
				k.levha(PackedVector2Array([Vector2(0.46, 1.06), Vector2(0.62, 1.22), Vector2(1.15, 1.02), Vector2(1.62, 0.50), Vector2(1.56, 0.36), Vector2(1.44, 0.42), Vector2(1.05, 0.86)]), 0, t * 0.40, t * 0.50, b, 0.01)
			k.kutu(Vector3(0, 0.84, 1.16), Vector3(0.80, 0.14, 0.14), b, 0.02)
		"hidrolik_sol", "hidrolik_sag":
			k.silindir(Vector3(s * 0.60, 0.84, 0.50), Vector3(s * 0.60, 0.80, 1.02), 0.065, 0.065, 10, b, AracModeli.KOYU_CELIK)
			k.silindir(Vector3(s * 0.60, 0.80, 1.02), Vector3(s * 0.60, 0.74, 1.38), 0.035, 0.035, 8, Color(0.86, 0.88, 0.90))
			k.kutu(Vector3(s * 0.56, 0.74, 1.38), Vector3(0.12, 0.09, 0.09), AracModeli.KOYU_CELIK)
		"teker_on_sol", "teker_on_sag", "teker_arka_sol", "teker_arka_sag":
			var z := ON if kimlik.contains("_on_") else ARKA
			AracTurleri.teker(k, s, 0.76, z, R, 0.34, Color(0.95, 0.76, 0.22))
			for i in 14:
				var a := TAU * i / 14.0
				k.kutu(Vector3(s * 0.74, R + sin(a) * (R - 0.01), z + cos(a) * (R - 0.01)), Vector3(0.30, 0.05, 0.08), AracModeli.LASTIK, 0.0, Basis(Vector3.RIGHT, -a))
		"motor_kapagi":
			k.kutu(Vector3(0, 1.38, -1.38), Vector3(1.10, 0.08, 1.22), b, 0.03)
			k.kutu(Vector3(0, 1.43, -1.60), Vector3(0.50, 0.03, 0.40), AracModeli.SIYAH)
		"agir_motor":
			AracTurleri.hazir(k, "motor", Vector3(0, 0.55, 1.30), Vector3(0, 1.02, -1.34), Vector3(1.25, 1.20, 1.05), PI)
		"radyator":
			AracTurleri.hazir(k, "radyator", Vector3(0, 0.57, 1.84), Vector3(0, 1.06, -1.98), Vector3(0.95, 1.45, 1.1), PI)
			for i in 6:
				k.kutu(Vector3(0, 0.84 + i * 0.09, -2.06), Vector3(0.90, 0.03, 0.03), AracModeli.SIYAH)
		"buyuk_aku":
			for x: float in [-0.10, 0.10]:
				AracTurleri.hazir(k, "aku", Vector3(0.46, 0.63, 1.12), Vector3(-0.24 + x, 1.02, -0.84), Vector3(0.95, 1.2, 0.8))
		"kabin_kapisi":
			k.kutu(Vector3(0.62, 1.12, -0.18), Vector3(0.05, 0.34, 0.88), b, 0.015)
			AracTurleri.yan_cam(k, 0.62, [Vector2(-0.62, 1.30), Vector2(0.26, 1.30), Vector2(0.26, 1.94), Vector2(-0.62, 1.94)])
			k.kutu(Vector3(0.66, 1.20, -0.50), Vector3(0.03, 0.04, 0.14), celik)
		"on_koltuk":
			k.kutu(Vector3(0, 1.10, -0.22), Vector3(0.50, 0.14, 0.44), AracModeli.PLASTIK, 0.04)
			k.kutu(Vector3(0, 1.42, -0.45), Vector3(0.48, 0.60, 0.12), AracModeli.PLASTIK, 0.04, Basis(Vector3.RIGHT, -0.12))
		"hidrolik_pompa":
			k.silindir(Vector3(-0.10, 0.60, 0.15), Vector3(0.46, 0.60, 0.15), 0.15, 0.15, 12, Color(0.56, 0.58, 0.60), AracModeli.KOYU_CELIK)
			k.kutu(Vector3(0.20, 0.78, 0.15), Vector3(0.22, 0.10, 0.18), AracModeli.KOYU_CELIK)
			for t: float in [-0.05, 0.05]:
				k.cubuk(Vector3(0.20 + t, 0.82, 0.15), Vector3(0.42 + t, 0.86, 0.50), 0.035, AracModeli.SIYAH)
		"karsi_agirlik":
			k.kutu(Vector3(0, 0.62, -2.10), Vector3(1.30, 0.42, 0.24), AracModeli.BOYA_KOYU, 0.05)
			MakineModeli._serit(k, Vector3(0.62, 0.52, -2.222), Vector3(-0.62, 0.52, -2.222), 0.14, Vector3(0, 0, -1))
		"tesisat":
			AracTurleri.kablo(k, Vector3(-0.50, 0.98, 0.16), Vector3(0.44, 0.98, 0.16))
	return k

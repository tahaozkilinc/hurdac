class_name HurdaKamyonModeli
extends RefCounted
## Hurda kamyon: onde kabin, ortada acikta motor, arkada ahsap tabanli kasa.

const YUKSEKLIK := 2.08
const ON := 1.42
const ARKA := -1.35
const R := 0.42
const SIVI_YERI := {"yakit": Vector3(0.74, 0.40, 0.0), "yag": Vector3(0.20, 0.45, 0.62), "antifriz": Vector3(-0.25, 0.45, 2.0)}
const SIVI_ISARET := {"yakit": Vector3(0.96, 0.42, -0.42), "yag": Vector3(0.70, 0.98, 0.66), "antifriz": Vector3(-0.42, 0.30, 2.2)}
static var YERLESIM := {
	"kapi_on_sol": AracTurleri.yer(Vector3(0.88, 1.2, 1.86), Vector3(1, 0, 0), Vector3(0.94, 1.12, 1.45), Vector3(0, 1, 0), -58.0),
	"kapi_on_sag": AracTurleri.yer(Vector3(-0.88, 1.2, 1.86), Vector3(-1, 0, 0), Vector3(-0.94, 1.12, 1.45), Vector3(0, 1, 0), 58.0),
	"teker_on_sol": AracTurleri.yer(Vector3(0.76, R, ON), Vector3(1, 0, 0), Vector3(0.92, R, ON)),
	"teker_on_sag": AracTurleri.yer(Vector3(-0.76, R, ON), Vector3(-1, 0, 0), Vector3(-0.92, R, ON)),
	"teker_arka_sol": AracTurleri.yer(Vector3(0.70, R, ARKA), Vector3(1, 0, 0), Vector3(0.94, R, ARKA)),
	"teker_arka_sag": AracTurleri.yer(Vector3(-0.70, R, ARKA), Vector3(-1, 0, 0), Vector3(-0.94, R, ARKA)),
	"celik_tampon": AracTurleri.yer(Vector3(0, 0.50, 2.16), Vector3(0, 0, 1), Vector3(0, 0.46, 2.26)),
	"farlar": AracTurleri.yer(Vector3(0, 0.74, 2.12), Vector3(0, 0, 1), Vector3(0.62, 0.76, 2.20)),
	"radyator": AracTurleri.yer(Vector3(0, 0.95, 2.06), Vector3(0, 0, 1), Vector3(-0.10, 1.02, 2.20)),
	"kasa_sol": AracTurleri.yer(Vector3(0.92, 1.0, -0.95), Vector3(1, 0, 0), Vector3(0.96, 1.18, -0.95), Vector3(0, 0, 1), -70.0),
	"kasa_sag": AracTurleri.yer(Vector3(-0.92, 1.0, -0.95), Vector3(-1, 0, 0), Vector3(-0.96, 1.18, -0.95), Vector3(0, 0, 1), 70.0),
	"kasa_arka": AracTurleri.yer(Vector3(0, 1.0, -2.18), Vector3(0, 0, -1), Vector3(0, 1.2, -2.22), Vector3(1, 0, 0), -70.0),
	"agir_motor": AracTurleri.yer(Vector3(0, 0.98, 0.66), Vector3(0, 1, 0), Vector3(0, 1.40, 0.66)),
	"sanziman": AracTurleri.yer(Vector3(0, 0.55, 0.05), Vector3(-1, 0, 0), Vector3(-0.70, 0.62, 0.12)),
	"buyuk_aku": AracTurleri.yer(Vector3(-0.74, 0.50, -0.30), Vector3(-1, 0, 0), Vector3(-0.96, 0.50, -0.42)),
	"yakit_deposu": AracTurleri.yer(Vector3(0.72, 0.48, -0.05), Vector3(1, 0, 0), Vector3(0.96, 0.62, 0.22)),
	"on_koltuk": AracTurleri.yer(Vector3(0, 1.0, 1.35), Vector3(1, 0.15, 0), Vector3(0.45, 1.25, 1.35)),
	"tesisat": AracTurleri.yer(Vector3(0, 1.12, 1.84), Vector3(-1, 0.25, 0), Vector3(-0.50, 1.22, 1.75)),
}


static func sekil(v: Vector3) -> Vector3:
	return v


static func govde_kur() -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var bk := AracModeli.BOYA_KOYU
	var koyu := AracModeli.KOYU_CELIK
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.40, 0.62, 0.0), Vector3(0.12, 0.18, 4.2), koyu)
		# Kabin yanlari: kapi boslugu, tavan kirisi, camurluk
		k.kutu(Vector3(s * 0.86, 1.36, 1.02), Vector3(0.08, 1.30, 0.12), b, 0.02)
		k.levha(PackedVector2Array([Vector2(1.88, 0.80), Vector2(2.10, 0.80), Vector2(2.10, 1.30), Vector2(1.96, 2.0), Vector2(1.84, 2.0), Vector2(1.88, 1.30)]), 0, s * 0.80, s * 0.90, b, 0.02, bk)
		k.levha(PackedVector2Array([Vector2(0.96, 0.48), Vector2(1.06, 0.78), Vector2(1.42, 0.94), Vector2(1.80, 0.78), Vector2(1.90, 0.48), Vector2(2.06, 0.48), Vector2(2.06, 0.90), Vector2(0.96, 1.0)]), 0, s * 0.62, s * 0.92, bk, 0.02)
		k.kutu(Vector3(s * 0.94, 1.55, 2.02), Vector3(0.06, 0.34, 0.14), AracModeli.SIYAH, 0.02)
		k.kutu(Vector3(s * 0.70, 0.62, -2.14), Vector3(0.24, 0.12, 0.05), Color(0.72, 0.12, 0.10))
		k.kutu(Vector3(s * 0.52, 0.94, 0.62), Vector3(0.05, 0.40, 0.56), bk)
	k.silindir(Vector3(-0.7, R, ON), Vector3(0.7, R, ON), 0.07, 0.07, 8, koyu)
	k.silindir(Vector3(-0.7, R, ARKA), Vector3(0.7, R, ARKA), 0.10, 0.10, 8, koyu)
	k.silindir(Vector3(0, R, ARKA + 0.12), Vector3(0, R, ARKA - 0.12), 0.21, 0.21, 10, koyu)
	k.cubuk(Vector3(0, 0.50, -0.25), Vector3(0, 0.44, ARKA), 0.09, AracModeli.CELIK)
	k.kutu(Vector3(0, 0.76, 1.54), Vector3(1.60, 0.07, 1.10), koyu)
	k.kutu(Vector3(0, 1.36, 0.98), Vector3(1.66, 1.30, 0.05), b, 0.02)
	k.kutu(Vector3(0, 1.66, 0.95), Vector3(0.90, 0.36, 0.03), AracModeli.CAM)
	k.kutu(Vector3(0, 2.02, 1.44), Vector3(1.78, 0.08, 1.00), b, 0.03)
	k.kutu(Vector3(0, 1.26, 2.08), Vector3(1.66, 0.16, 0.06), b, 0.02)
	k.kutu(Vector3(0, 0.66, 2.08), Vector3(1.66, 0.08, 0.06), bk)
	k.cift_dortgen(Vector3(-0.80, 1.34, 2.09), Vector3(0.80, 1.34, 2.09), Vector3(0.80, 1.98, 1.92), Vector3(-0.80, 1.98, 1.92), AracModeli.CAM)
	k.kutu(Vector3(0, 1.32, 1.88), Vector3(1.60, 0.14, 0.24), AracModeli.PLASTIK, 0.03)
	k.silindir(Vector3(0.40, 1.44, 1.72), Vector3(0.40, 1.48, 1.68), 0.24, 0.24, 12, AracModeli.SIYAH)
	# Egzoz bacasi ve kasa tabani
	k.silindir(Vector3(-0.72, 0.7, 0.62), Vector3(-0.72, 2.02, 0.62), 0.06, 0.06, 8, AracModeli.CELIK, AracModeli.SIYAH)
	k.kutu(Vector3(0, 0.80, -0.95), Vector3(1.60, 0.10, 2.40), koyu)
	for i in 6:
		k.kutu(Vector3(-0.75 + i * 0.30, 0.88, -0.95), Vector3(0.27, 0.05, 2.38), Kalip.acik(Color(0.52, 0.38, 0.25), 0.06 if i % 2 == 0 else -0.06))
	k.kutu(Vector3(0, 1.22, 0.24), Vector3(1.78, 0.74, 0.07), b, 0.02)
	return k


static func parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var s := 1.0 if kimlik.ends_with("sol") else -1.0
	match kimlik:
		"kapi_on_sol", "kapi_on_sag":
			k.kutu(Vector3(s * 0.88, 1.06, 1.47), Vector3(0.07, 0.56, 0.78), b, 0.02)
			AracTurleri.yan_cam(k, s * 0.88, [Vector2(1.10, 1.36), Vector2(1.84, 1.36), Vector2(1.80, 1.92), Vector2(1.10, 1.92)], AracModeli.BOYA_KOYU)
			k.kutu(Vector3(s * 0.925, 1.20, 1.20), Vector3(0.03, 0.04, 0.15), AracModeli.CELIK)
			k.kutu(Vector3(s * 0.90, 1.0, 1.47), Vector3(0.05, 0.08, 0.76), Color(0.90, 0.88, 0.80))
		"teker_on_sol", "teker_on_sag":
			AracTurleri.teker(k, s, 0.76, ON, R, 0.26, Color(0.80, 0.30, 0.18))
		"teker_arka_sol", "teker_arka_sag":
			AracTurleri.teker(k, s, 0.56, ARKA, R, 0.20, Color(0.80, 0.30, 0.18))
			AracTurleri.teker(k, s, 0.80, ARKA, R, 0.22, Color(0.80, 0.30, 0.18))
		"celik_tampon":
			k.kutu(Vector3(0, 0.50, 2.16), Vector3(1.84, 0.22, 0.12), AracModeli.CELIK, 0.03)
			k.kutu(Vector3(0, 0.50, 2.225), Vector3(0.50, 0.12, 0.02), Color(0.88, 0.88, 0.86))
			for t: float in [-0.7, 0.7]:
				k.kutu(Vector3(t, 0.36, 2.16), Vector3(0.10, 0.12, 0.10), AracModeli.KOYU_CELIK)
		"farlar":
			for t: float in [-1.0, 1.0]:
				k.kutu(Vector3(t * 0.68, 0.80, 2.10), Vector3(0.30, 0.24, 0.05), AracModeli.KOYU_CELIK, 0.02)
				k.silindir(Vector3(t * 0.68, 0.80, 2.11), Vector3(t * 0.68, 0.80, 2.17), 0.11, 0.09, 12, AracModeli.CELIK, Color(1.0, 0.97, 0.82))
		"radyator":
			AracTurleri.hazir(k, "radyator", Vector3(0, 0.57, 1.84), Vector3(0, 0.96, 2.05), Vector3(0.95, 1.30, 1.0))
			for i in 6:
				k.kutu(Vector3(0, 0.76 + i * 0.08, 2.13), Vector3(0.92, 0.03, 0.03), AracModeli.CELIK)
		"kasa_sol", "kasa_sag":
			k.kutu(Vector3(s * 0.91, 1.22, -0.95), Vector3(0.06, 0.62, 2.36), b, 0.015)
			for i in 5:
				k.kutu(Vector3(s * 0.945, 1.22, -2.02 + i * 0.535), Vector3(0.03, 0.62, 0.08), AracModeli.BOYA_KOYU)
		"kasa_arka":
			k.kutu(Vector3(0, 1.22, -2.17), Vector3(1.76, 0.62, 0.06), b, 0.015)
			for x: float in [-0.6, 0.0, 0.6]:
				k.kutu(Vector3(x, 1.22, -2.205), Vector3(0.08, 0.62, 0.03), AracModeli.BOYA_KOYU)
		"agir_motor":
			AracTurleri.hazir(k, "motor", Vector3(0, 0.55, 1.30), Vector3(0, 0.98, 0.66), Vector3(1.35, 1.40, 0.92))
		"sanziman":
			k.silindir(Vector3(0, 0.56, 0.34), Vector3(0, 0.56, 0.12), 0.24, 0.20, 10, Color(0.52, 0.53, 0.55), AracModeli.KOYU_CELIK)
			k.kutu(Vector3(0, 0.56, -0.02), Vector3(0.34, 0.32, 0.36), Color(0.46, 0.47, 0.49), 0.04)
			k.silindir(Vector3(0, 0.56, -0.20), Vector3(0, 0.55, -0.30), 0.10, 0.08, 8, AracModeli.CELIK)
		"buyuk_aku":
			k.kutu(Vector3(-0.70, 0.36, -0.30), Vector3(0.40, 0.05, 0.66), AracModeli.KOYU_CELIK)
			for z: float in [-0.46, -0.14]:
				AracTurleri.hazir(k, "aku", Vector3(0.46, 0.63, 1.12), Vector3(-0.70, 0.49, z), Vector3(1.4, 1.1, 0.95))
		"yakit_deposu":
			k.silindir(Vector3(0.70, 0.50, 0.36), Vector3(0.70, 0.50, -0.50), 0.23, 0.23, 14, Color(0.78, 0.80, 0.82), Color(0.62, 0.64, 0.66))
			for z: float in [0.18, -0.32]:
				k.silindir(Vector3(0.70, 0.50, z + 0.03), Vector3(0.70, 0.50, z - 0.03), 0.245, 0.245, 14, AracModeli.KOYU_CELIK)
			k.silindir(Vector3(0.78, 0.70, 0.02), Vector3(0.80, 0.78, 0.02), 0.05, 0.05, 8, AracModeli.SIYAH)
		"on_koltuk":
			for t: float in [-1.0, 1.0]:
				k.kutu(Vector3(t * 0.42, 0.92, 1.42), Vector3(0.58, 0.16, 0.46), AracModeli.DOSEME, 0.04)
				k.kutu(Vector3(t * 0.42, 1.28, 1.16), Vector3(0.58, 0.60, 0.13), AracModeli.DOSEME, 0.04, Basis(Vector3.RIGHT, -0.12))
		"tesisat":
			AracTurleri.kablo(k, Vector3(-0.68, 1.02, 1.84), Vector3(0.68, 1.02, 1.84))
	return k

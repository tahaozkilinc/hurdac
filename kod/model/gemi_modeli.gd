class_name GemiModeli
extends RefCounted
## Kesilmis gemi burnu: arka yuzu acik, icinde yardimci motor ve bakir borular; guvertede irgat ve pervane.

const YUKSEKLIK := 2.05
## Kesitler: z, ust yari en, alt yari en, kupeste yuksekligi
const KESIT: Array[Vector4] = [Vector4(-2.10, 0.92, 0.62, 1.30), Vector4(-1.05, 0.92, 0.60, 1.30), Vector4(0.10, 0.90, 0.50, 1.34), Vector4(1.10, 0.68, 0.30, 1.42), Vector4(1.80, 0.36, 0.10, 1.52), Vector4(2.22, 0.05, 0.03, 1.60)]
const SIVI_YERI := {"yakit": Vector3(0.60, 0.40, -1.90), "yag": Vector3(-0.30, 0.40, -2.05)}
const SIVI_ISARET := {"yakit": Vector3(0.94, 0.50, -1.70), "yag": Vector3(-0.45, 0.30, -2.20)}
static var YERLESIM := {
	"pervane": AracTurleri.yer(Vector3(0, 1.35, -1.15), Vector3(0, 1, 0), Vector3(0, 1.55, -1.15)),
	"capa": AracTurleri.yer(Vector3(0.74, 0.95, 1.20), Vector3(1, 0, 0.3), Vector3(0.80, 0.92, 1.25)),
	"irgat": AracTurleri.yer(Vector3(0, 1.40, 0.72), Vector3(0, 1, 0), Vector3(0, 1.72, 0.72)),
	"zincir": AracTurleri.yer(Vector3(0, 1.38, 1.30), Vector3(0, 1, 0), Vector3(0.05, 1.55, 1.32)),
	"lumboz_sol": AracTurleri.yer(Vector3(0.90, 1.0, -0.6), Vector3(1, 0, 0), Vector3(0.97, 1.02, -0.62)),
	"lumboz_sag": AracTurleri.yer(Vector3(-0.90, 1.0, -0.6), Vector3(-1, 0, 0), Vector3(-0.97, 1.02, -0.62)),
	"baba_sol": AracTurleri.yer(Vector3(0.62, 1.40, -0.10), Vector3(0.3, 1, 0), Vector3(0.66, 1.66, -0.10)),
	"baba_sag": AracTurleri.yer(Vector3(-0.62, 1.40, -0.10), Vector3(-0.3, 1, 0), Vector3(-0.66, 1.66, -0.10)),
	"direk": AracTurleri.yer(Vector3(0, 1.36, 0.12), Vector3(0, 1, 0), Vector3(0, 2.0, 0.12)),
	"boru_demeti": AracTurleri.yer(Vector3(0.45, 0.8, -1.75), Vector3(0, 0, -1), Vector3(0.52, 0.98, -2.16)),
	"gemi_motoru": AracTurleri.yer(Vector3(-0.15, 0.72, -1.40), Vector3(0, 0, -1), Vector3(-0.18, 0.78, -2.16)),
	"tesisat": AracTurleri.yer(Vector3(0, 1.12, -1.95), Vector3(0, 0, -1), Vector3(0.0, 1.16, -2.18)),
}


static func sekil(v: Vector3) -> Vector3:
	return v


static func _kose(i: int, s: float, oran: float) -> Vector3:
	var q := KESIT[i]
	# Karinaya dogru yuvarlanan borda
	var en := lerpf(q.z, q.y, pow(oran, 0.55))
	return Vector3(s * en, lerpf(0.12 + maxf(0.0, q.x - 1.1) * 0.22, q.w, oran), q.x)


static func govde_kur() -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var bk := AracModeli.BOYA_KOYU
	var karina := Color(0.52, 0.18, 0.14)
	var ic := Color(0.36, 0.36, 0.34)
	var bant: Array[float] = [0.0, 0.22, 0.42, 0.50, 0.76, 1.0]
	var renk: Array[Color] = [karina, karina, Color(0.88, 0.87, 0.82), b, b]
	for i in KESIT.size() - 1:
		for s: float in [-1.0, 1.0]:
			for j in 5:
				k.cift_dortgen(_kose(i, s, bant[j]), _kose(i + 1, s, bant[j]), _kose(i + 1, s, bant[j + 1]), _kose(i, s, bant[j + 1]), renk[j])
			k.cubuk(_kose(i, s, 1.0), _kose(i + 1, s, 1.0), 0.08, bk)
		k.cift_dortgen(_kose(i, -1.0, 0.0), _kose(i, 1.0, 0.0), _kose(i + 1, 1.0, 0.0), _kose(i + 1, -1.0, 0.0), karina)
	# Guverte
	for i in KESIT.size() - 2:
		var a := _kose(i, 1.0, 0.95)
		var c := _kose(i + 1, 1.0, 0.95)
		k.cift_dortgen(Vector3(-a.x, a.y - 0.05, a.z), Vector3(a.x, a.y - 0.05, a.z), Vector3(c.x, c.y - 0.05, c.z), Vector3(-c.x, c.y - 0.05, c.z), Color(0.50, 0.42, 0.34))
	# Kesik yuz: ic bolme, kaburgalar, kaynak izi
	k.kutu(Vector3(0, 0.72, -0.95), Vector3(1.50, 1.0, 0.04), ic)
	k.kutu(Vector3(0, 0.36, -1.55), Vector3(1.36, 0.05, 1.15), Color(0.42, 0.40, 0.38))
	for z: float in [-1.98, -1.50]:
		for s: float in [-1.0, 1.0]:
			k.cubuk(Vector3(s * 0.66, 0.22, z), Vector3(s * 0.84, 0.70, z), 0.07, ic)
			k.cubuk(Vector3(s * 0.84, 0.70, z), Vector3(s * 0.87, 1.22, z), 0.07, ic)
		k.cubuk(Vector3(-0.86, 1.20, z), Vector3(0.86, 1.20, z), 0.07, ic)
	# Omurga, borda numarasi
	k.kutu(Vector3(0, 0.08, -0.5), Vector3(0.16, 0.14, 3.2), Kalip.acik(karina, -0.2))
	for s: float in [-1.0, 1.0]:
		for i in 3:
			k.kutu(Vector3(s * 0.905, 1.04, 0.0 + i * 0.12), Vector3(0.04, 0.16, 0.07), Color(0.92, 0.92, 0.88))
	return k


static func parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	var bronz := Color(0.80, 0.55, 0.22)
	var koyu := AracModeli.KOYU_CELIK
	var celik := AracModeli.CELIK
	var s := 1.0 if kimlik.ends_with("sol") else -1.0
	match kimlik:
		"pervane":
			k.silindir(Vector3(0, 1.28, -1.15), Vector3(0, 1.52, -1.15), 0.15, 0.10, 12, bronz)
			for i in 4:
				var a := TAU * i / 4.0 + 0.4
				var d := Vector3(cos(a), 0, sin(a))
				var y := Vector3(-d.z, 0, d.x)
				var m := Vector3(0, 1.38, -1.15)
				var p: Array[Vector3] = [m + d * 0.12 - y * 0.05, m + d * 0.38 - y * 0.24 + Vector3(0, 0.10, 0), m + d * 0.62 - y * 0.02 + Vector3(0, 0.04, 0), m + d * 0.40 + y * 0.20 - Vector3(0, 0.06, 0)]
				k.cift_dortgen(p[0], p[1], p[2], p[3], Kalip.acik(bronz, 0.08 if i % 2 == 0 else -0.04))
				k.cubuk(p[0], p[2], 0.06, bronz)
		"capa":
			k.cubuk(Vector3(0.78, 1.22, 1.16), Vector3(0.78, 0.70, 1.24), 0.08, koyu)
			k.cubuk(Vector3(0.78, 0.70, 1.24), Vector3(0.82, 0.92, 0.98), 0.09, koyu)
			k.cubuk(Vector3(0.78, 0.70, 1.24), Vector3(0.66, 0.92, 1.50), 0.09, koyu)
			k.kutu(Vector3(0.78, 1.14, 1.17), Vector3(0.06, 0.06, 0.34), celik)
			k.silindir(Vector3(0.75, 1.26, 1.16), Vector3(0.81, 1.26, 1.16), 0.07, 0.07, 10, celik)
		"irgat":
			k.kutu(Vector3(0, 1.36, 0.72), Vector3(0.80, 0.10, 0.46), koyu, 0.02)
			k.silindir(Vector3(-0.30, 1.54, 0.72), Vector3(0.30, 1.54, 0.72), 0.14, 0.14, 12, Color(0.24, 0.42, 0.36), koyu)
			for x: float in [-0.34, 0.34]:
				k.silindir(Vector3(x - 0.04, 1.54, 0.72), Vector3(x + 0.04, 1.54, 0.72), 0.20, 0.20, 12, celik)
			k.kutu(Vector3(0, 1.52, 0.48), Vector3(0.28, 0.24, 0.16), Color(0.24, 0.42, 0.36), 0.03)
		"zincir":
			for i in 9:
				var z := 1.02 + i * 0.075
				k.kutu(Vector3(sin(i * 0.9) * 0.05, 1.46 + i * 0.008, z), Vector3(0.13 if i % 2 == 0 else 0.05, 0.05 if i % 2 == 0 else 0.12, 0.10), koyu if i % 2 == 0 else celik, 0.01)
		"lumboz_sol", "lumboz_sag":
			for z: float in [-1.35, -0.85, -0.38]:
				k.silindir(Vector3(s * 0.86, 1.02, z), Vector3(s * 0.93, 1.02, z), 0.15, 0.14, 14, bronz, Color(0.35, 0.52, 0.58))
				for i in 6:
					var a := TAU * i / 6.0
					k.kutu(Vector3(s * 0.935, 1.02 + sin(a) * 0.12, z + cos(a) * 0.12), Vector3(0.02, 0.03, 0.03), Kalip.acik(bronz, 0.15))
		"baba_sol", "baba_sag":
			k.kutu(Vector3(s * 0.62, 1.32, -0.10), Vector3(0.24, 0.05, 0.52), koyu)
			for z: float in [-0.25, 0.05]:
				k.silindir(Vector3(s * 0.62, 1.32, z), Vector3(s * 0.62, 1.58, z), 0.075, 0.075, 10, Color(0.20, 0.21, 0.22))
				k.silindir(Vector3(s * 0.62, 1.58, z), Vector3(s * 0.62, 1.63, z), 0.11, 0.10, 10, Color(0.86, 0.76, 0.24))
		"direk":
			k.silindir(Vector3(0, 1.30, 0.12), Vector3(0, 2.02, 0.12), 0.06, 0.045, 8, Color(0.90, 0.88, 0.80))
			k.cubuk(Vector3(-0.34, 1.86, 0.12), Vector3(0.34, 1.86, 0.12), 0.05, Color(0.90, 0.88, 0.80))
			k.kutu(Vector3(-0.32, 1.93, 0.12), Vector3(0.09, 0.10, 0.09), Color(0.85, 0.20, 0.15), 0.01)
			k.kutu(Vector3(0.32, 1.93, 0.12), Vector3(0.09, 0.10, 0.09), Color(0.20, 0.70, 0.35), 0.01)
		"boru_demeti":
			for i in 5:
				var x := 0.34 + (i % 3) * 0.13
				var y := 0.55 + (i / 3) * 0.16 + (i % 3) * 0.05
				k.silindir(Vector3(x, y, -1.05), Vector3(x, y, -2.12), 0.05, 0.05, 8, Color(0.85, 0.47, 0.24), Color(0.45, 0.22, 0.12))
			for z: float in [-1.3, -1.9]:
				k.kutu(Vector3(0.47, 0.68, z), Vector3(0.46, 0.36, 0.04), koyu)
		"gemi_motoru":
			AracTurleri.hazir(k, "motor", Vector3(0, 0.55, 1.30), Vector3(-0.20, 0.70, -1.54), Vector3(1.2, 1.25, 1.3), PI)
		"tesisat":
			AracTurleri.kablo(k, Vector3(-0.62, 1.00, -2.02), Vector3(0.66, 1.00, -2.02))
	return k

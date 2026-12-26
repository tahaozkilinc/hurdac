class_name KlasikModeli
extends RefCounted
## Nadir klasik: yuvarlak camurluklu, krom izgarali iki kapili araba. Marka veya gercek model taklit edilmez.

const YUKSEKLIK := 1.52
const ON := 1.32
const ARKA := -1.28
const KROM := Color(0.86, 0.88, 0.90)
const BEYAZ := Color(0.93, 0.91, 0.85)
const SIVI_YERI := AracModeli.SIVI_YERI
const SIVI_ISARET := AracModeli.SIVI_ISARET
static var YERLESIM := {
	"kaput": AracTurleri.yer(Vector3(0, 0.98, 0.78), Vector3(0, 1, 0.1), Vector3(0, 1.04, 1.45), Vector3(1, 0, 0), -52.0),
	"bagaj": AracTurleri.yer(Vector3(0, 1.10, -1.22), Vector3(0, 1, -0.2), Vector3(0, 1.02, -1.72), Vector3(1, 0, 0), 55.0),
	"kapi_on_sol": AracTurleri.yer(Vector3(0.80, 0.8, 0.70), Vector3(1, 0, 0), Vector3(0.84, 0.74, 0.12), Vector3(0, 1, 0), -58.0),
	"kapi_on_sag": AracTurleri.yer(Vector3(-0.80, 0.8, 0.70), Vector3(-1, 0, 0), Vector3(-0.84, 0.74, 0.12), Vector3(0, 1, 0), 58.0),
	"teker_on_sol": AracTurleri.yer(Vector3(0.78, 0.34, ON), Vector3(1, 0, 0), Vector3(0.94, 0.34, ON)),
	"teker_on_sag": AracTurleri.yer(Vector3(-0.78, 0.34, ON), Vector3(-1, 0, 0), Vector3(-0.94, 0.34, ON)),
	"teker_arka_sol": AracTurleri.yer(Vector3(0.78, 0.34, ARKA), Vector3(1, 0, 0), Vector3(0.94, 0.34, ARKA)),
	"teker_arka_sag": AracTurleri.yer(Vector3(-0.78, 0.34, ARKA), Vector3(-1, 0, 0), Vector3(-0.94, 0.34, ARKA)),
	"krom_tampon_on": AracTurleri.yer(Vector3(0, 0.42, 2.14), Vector3(0, 0, 1), Vector3(0, 0.40, 2.24)),
	"krom_tampon_arka": AracTurleri.yer(Vector3(0, 0.44, -2.14), Vector3(0, 0, -1), Vector3(0, 0.44, -2.24)),
	"krom_izgara": AracTurleri.yer(Vector3(0, 0.72, 2.0), Vector3(0, 0, 1), Vector3(-0.08, 0.74, 2.12)),
	"klasik_farlar": AracTurleri.yer(Vector3(0, 0.80, 1.85), Vector3(0, 0, 1), Vector3(0.66, 0.82, 1.98)),
	"aku": AracTurleri.yer(Vector3(0.36, 0.70, 0.98), Vector3(0, 1, 0), Vector3(0.36, 0.88, 0.98)),
	"radyator": AracTurleri.yer(Vector3(0, 0.62, 1.84), Vector3(0, 1, 0.15), Vector3(-0.24, 0.86, 1.80)),
	"klasik_motor": AracTurleri.yer(Vector3(0, 0.62, 1.36), Vector3(0, 1, 0), Vector3(0, 0.96, 1.36)).merged({"vinc": 3.11}),
	"deri_koltuk": AracTurleri.yer(Vector3(0, 0.6, -0.1), Vector3(1, 0.15, 0), Vector3(0.45, 0.84, 0.0)),
	"tesisat": AracTurleri.yer(Vector3(0, 0.66, 0.58), Vector3(1, 0.25, 0), Vector3(0.62, 0.70, 0.50)),
}


## Yumurtamsi hatlar: burun ve kuyruk incelir, tavan kavislenir.
static func sekil(v: Vector3) -> Vector3:
	var x := v.x
	var ust := clampf((v.y - 0.95) / 0.55, 0.0, 1.0)
	x *= lerpf(1.0, 0.80, ust * ust)
	var uc := clampf((absf(v.z) - 1.30) / 0.85, 0.0, 1.0)
	x *= lerpf(1.0, 0.86, uc * uc)
	var y := v.y
	if v.y > 1.36:
		y += 0.07 * (1.0 - pow(clampf(absf(v.x) / 0.7, 0.0, 1.0), 2.0))
	return Vector3(x, y, v.z)


static func _camurluk(k: Kalip, s: float, z: float, r: float) -> void:
	# Tekeri saran yuvarlak kemer
	var p := PackedVector2Array()
	for i in 11:
		var a := deg_to_rad(lerpf(178.0, 2.0, i / 10.0))
		p.append(Vector2(z + cos(a) * 0.40, 0.34 + sin(a) * 0.40))
	for i in 11:
		var a := deg_to_rad(lerpf(-2.0, 182.0, i / 10.0))
		p.append(Vector2(z + cos(a) * (r + 0.06), 0.32 + sin(a) * r))
	k.levha(p, 0, s * 0.56, s * 0.93, AracModeli.BOYA, 0.07, AracModeli.BOYA_KOYU)


static func govde_kur() -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var bk := AracModeli.BOYA_KOYU
	var ic := Color(0.24, 0.22, 0.21)
	k.kutu(Vector3(0, 0.30, -0.05), Vector3(1.40, 0.06, 2.00), ic)
	k.kutu(Vector3(0, 0.42, -1.50), Vector3(1.05, 0.05, 1.00), ic)
	k.kutu(Vector3(0, 0.66, 0.76), Vector3(1.36, 0.66, 0.05), bk)
	k.kutu(Vector3(0, 0.44, 1.92), Vector3(1.10, 0.14, 0.08), AracModeli.KOYU_CELIK)
	k.kutu(Vector3(0, 0.91, 1.93), Vector3(0.80, 0.06, 0.10), b, 0.02)
	for s: float in [-1.0, 1.0]:
		_camurluk(k, s, ON, 0.58)
		_camurluk(k, s, ARKA, 0.60)
		# Kaput yanlari ve arka yan
		k.levha(PackedVector2Array([Vector2(0.76, 0.50), Vector2(1.96, 0.55), Vector2(1.98, 0.88), Vector2(1.40, 0.98), Vector2(0.76, 1.00)]), 0, s * 0.48, s * 0.56, b, 0.02, bk)
		k.levha(PackedVector2Array([Vector2(-0.62, 0.36), Vector2(-0.62, 1.00), Vector2(-1.25, 1.06), Vector2(-1.95, 0.86), Vector2(-2.08, 0.50), Vector2(-1.90, 0.46)]), 0, s * 0.62, s * 0.76, b, 0.04, bk)
		# Basamak, direkler, tavan kirisi
		k.kutu(Vector3(s * 0.84, 0.29, 0.03), Vector3(0.20, 0.06, 1.50), AracModeli.SIYAH, 0.02)
		k.kutu(Vector3(s * 0.945, 0.30, 0.03), Vector3(0.02, 0.03, 1.50), KROM)
		k.levha(PackedVector2Array([Vector2(0.68, 0.98), Vector2(0.80, 0.98), Vector2(0.36, 1.44), Vector2(0.26, 1.44)]), 0, s * 0.70, s * 0.78, b, 0.02, bk)
		k.levha(PackedVector2Array([Vector2(-0.60, 0.98), Vector2(-1.42, 1.02), Vector2(-1.02, 1.36), Vector2(-0.76, 1.44), Vector2(-0.60, 1.44)]), 0, s * 0.70, s * 0.78, b, 0.03, bk)
		k.kutu(Vector3(s * 0.74, 1.43, -0.15), Vector3(0.08, 0.06, 0.95), b, 0.01)
		k.silindir(Vector3(s * 0.66, 0.76, -2.00), Vector3(s * 0.66, 0.76, -2.08), 0.075, 0.06, 10, KROM, Color(0.80, 0.12, 0.10))
	k.kutu(Vector3(0, 1.45, -0.22), Vector3(1.54, 0.05, 1.10), b, 0.02)
	k.cift_dortgen(Vector3(-0.70, 1.00, 0.76), Vector3(0.70, 1.00, 0.76), Vector3(0.70, 1.43, 0.32), Vector3(-0.70, 1.43, 0.32), AracModeli.CAM)
	k.cubuk(Vector3(0, 1.00, 0.77), Vector3(0, 1.43, 0.33), 0.03, KROM)
	k.cift_dortgen(Vector3(-0.46, 1.10, -1.30), Vector3(0.46, 1.10, -1.30), Vector3(0.46, 1.42, -0.82), Vector3(-0.46, 1.42, -0.82), AracModeli.CAM)
	for s: float in [-1.0, 1.0]:
		k.cift_dortgen(Vector3(s * 0.46, 1.08, -1.32), Vector3(s * 0.74, 1.06, -1.36), Vector3(s * 0.74, 1.44, -0.76), Vector3(s * 0.46, 1.44, -0.78), b)
	k.kutu(Vector3(0, 0.62, -2.04), Vector3(1.24, 0.36, 0.05), b, 0.02)
	k.kutu(Vector3(0, 0.90, 0.62), Vector3(1.34, 0.16, 0.22), Color(0.42, 0.26, 0.16), 0.04)
	k.silindir(Vector3(0.36, 0.98, 0.42), Vector3(0.36, 1.00, 0.39), 0.19, 0.19, 14, BEYAZ)
	k.cubuk(Vector3(-0.30, 0.24, 0.4), Vector3(-0.30, 0.26, -2.12), 0.06, AracModeli.KOYU_CELIK)
	return k


static func parca_kur(kimlik: String) -> Kalip:
	var k := Kalip.new()
	var b := AracModeli.BOYA
	var s := 1.0 if kimlik.ends_with("sol") else -1.0
	match kimlik:
		"kaput":
			k.levha(PackedVector2Array([Vector2(0.80, 0.995), Vector2(1.42, 0.975), Vector2(1.94, 0.88), Vector2(1.96, 0.92), Vector2(1.44, 1.03), Vector2(0.80, 1.05)]), 0, -0.55, 0.55, b)
			k.levha(PackedVector2Array([Vector2(0.80, 1.04), Vector2(1.44, 1.02), Vector2(1.96, 0.92), Vector2(1.97, 0.96), Vector2(1.44, 1.09), Vector2(0.80, 1.09)]), 0, -0.22, 0.22, b)
			k.cubuk(Vector3(0, 1.10, 0.84), Vector3(0, 1.09, 1.50), 0.03, KROM)
			k.cubuk(Vector3(0, 1.09, 1.50), Vector3(0, 0.98, 1.97), 0.03, KROM)
		"bagaj":
			k.levha(PackedVector2Array([Vector2(-1.38, 1.06), Vector2(-1.80, 0.96), Vector2(-2.04, 0.72), Vector2(-2.08, 0.74), Vector2(-1.84, 1.02), Vector2(-1.38, 1.11)]), 0, -0.52, 0.52, b)
			k.kutu(Vector3(0, 0.84, -2.02), Vector3(0.18, 0.04, 0.05), KROM)
		"kapi_on_sol", "kapi_on_sag":
			k.levha(PackedVector2Array([Vector2(-0.58, 0.37), Vector2(0.70, 0.37), Vector2(0.72, 0.99), Vector2(-0.58, 0.99)]), 0, s * 0.68, s * 0.80, b, 0.03, Color(0.42, 0.26, 0.16))
			AracTurleri.yan_cam(k, s * 0.755, [Vector2(-0.56, 1.0), Vector2(0.66, 1.0), Vector2(0.27, 1.40), Vector2(-0.56, 1.40)], KROM)
			k.kutu(Vector3(s * 0.815, 0.84, -0.42), Vector3(0.04, 0.035, 0.16), KROM, 0.008)
			k.kutu(Vector3(s * 0.81, 0.70, 0.06), Vector3(0.02, 0.03, 1.22), KROM)
			k.silindir(Vector3(s * 0.84, 1.08, 0.60), Vector3(s * 0.84, 1.08, 0.55), 0.07, 0.07, 10, KROM)
		"teker_on_sol", "teker_on_sag":
			AracTurleri.teker(k, s, 0.80, ON, 0.34, 0.18, KROM, BEYAZ)
		"teker_arka_sol", "teker_arka_sag":
			AracTurleri.teker(k, s, 0.80, ARKA, 0.34, 0.18, KROM, BEYAZ)
		"krom_tampon_on", "krom_tampon_arka":
			var u := -1.0 if kimlik.ends_with("arka") else 1.0
			k.silindir(Vector3(-0.92, 0.42, u * 2.12), Vector3(0.92, 0.42, u * 2.12), 0.075, 0.075, 10, KROM)
			for x: float in [-0.36, 0.36]:
				k.kutu(Vector3(x, 0.46, u * 2.18), Vector3(0.09, 0.26, 0.09), KROM, 0.03)
			k.kutu(Vector3(0, 0.44, u * 2.20), Vector3(0.40, 0.10, 0.02), Color(0.16, 0.16, 0.17))
		"krom_izgara":
			k.kutu(Vector3(0, 0.70, 1.99), Vector3(0.70, 0.40, 0.03), AracModeli.SIYAH, 0.01)
			for i in 9:
				k.kutu(Vector3(-0.30 + i * 0.075, 0.70, 2.02), Vector3(0.028, 0.38, 0.03), KROM)
			for y: float in [0.50, 0.90]:
				k.kutu(Vector3(0, y, 2.015), Vector3(0.74, 0.04, 0.05), KROM)
		"klasik_farlar":
			for t: float in [-1.0, 1.0]:
				k.silindir(Vector3(t * 0.75, 0.80, 1.66), Vector3(t * 0.75, 0.80, 1.90), 0.10, 0.145, 14, b, b)
				k.silindir(Vector3(t * 0.75, 0.80, 1.90), Vector3(t * 0.75, 0.80, 1.94), 0.155, 0.13, 14, KROM, Color(1.0, 0.97, 0.82))
		"aku":
			AracTurleri.hazir(k, "aku", Vector3(0.46, 0.63, 1.12), Vector3(0.36, 0.66, 0.98), Vector3(0.9, 1.0, 0.8))
		"radyator":
			AracTurleri.hazir(k, "radyator", Vector3(0, 0.57, 1.84), Vector3(0, 0.64, 1.86), Vector3(0.80, 1.05, 1.0))
		"klasik_motor":
			AracTurleri.hazir(k, "motor", Vector3(0, 0.55, 1.30), Vector3(0, 0.62, 1.36), Vector3(0.95, 1.05, 1.0))
			k.silindir(Vector3(0, 0.86, 1.30), Vector3(0, 0.92, 1.30), 0.14, 0.14, 14, KROM)
		"deri_koltuk":
			var deri := Color(0.55, 0.24, 0.16)
			for z: float in [0.12, -0.72]:
				k.kutu(Vector3(0, 0.52, z), Vector3(1.24, 0.18, 0.46), deri, 0.05)
				k.kutu(Vector3(0, 0.80, z - 0.26), Vector3(1.24, 0.46, 0.13), deri, 0.05, Basis(Vector3.RIGHT, -0.2))
				for x: float in [-0.4, -0.2, 0.0, 0.2, 0.4]:
					k.kutu(Vector3(x, 0.615, z), Vector3(0.02, 0.012, 0.40), Kalip.acik(deri, -0.3))
		"tesisat":
			AracTurleri.kablo(k, Vector3(-0.56, 0.62, 0.56), Vector3(0.60, 0.62, 0.56))
	return k

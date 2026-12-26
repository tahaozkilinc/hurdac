class_name MakineModeli
extends RefCounted
## Pres, vagonet, raf, variller, motor vinci, kamyonlar ve balya modelleri.

const SARI := Color(0.95, 0.70, 0.16)
const SIYAH := Color(0.14, 0.14, 0.15)
const CELIK := Color(0.66, 0.68, 0.70)
const KOYU := Color(0.30, 0.32, 0.35)
const PRES_RENGI := Color(0.27, 0.45, 0.52)


static func _serit(k: Kalip, a: Vector3, b: Vector3, yukseklik: float, disari: Vector3) -> void:
	# Sari siyah ikaz seridi
	var n := int(a.distance_to(b) / 0.22)
	var d := (b - a) / n
	var u := Vector3(0, yukseklik, 0)
	for i in n:
		var renk := SARI if i % 2 == 0 else SIYAH
		k.dortgen(a + d * i, a + d * (i + 1), a + d * (i + 1) + u, a + d * i + u, renk, disari)


## Seviye 0 eski pres; yukseldikce boya, silindir ve guc unitesi buyur.
static func pres_govde(seviye: int = 0) -> Kalip:
	var k := Kalip.new()
	var renk: Color = [PRES_RENGI, Color(0.16, 0.40, 0.70), Color(0.84, 0.36, 0.12), Color(0.23, 0.25, 0.30)][seviye]
	var kalin := 0.30 + seviye * 0.05
	k.kutu(Vector3(0, 0.06, 0), Vector3(3.6, 0.10, 5.6), KOYU)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.kutu(Vector3(sx * 1.62, 1.75, sz * 2.45), Vector3(kalin, 3.4, kalin), renk, 0.04)
			k.kutu(Vector3(sx * 1.62, 0.18, sz * 2.45), Vector3(0.52, 0.20, 0.52), KOYU, 0.03)
			if seviye == 3:
				k.kutu(Vector3(sx * 1.62, 2.9, sz * 2.45), Vector3(kalin + 0.03, 0.22, kalin + 0.03), SARI)
		k.kutu(Vector3(sx * 1.62, 3.35, 0), Vector3(kalin + 0.04, 0.40, 5.2), renk, 0.04)
	for sz: float in [-1.0, 1.0]:
		k.kutu(Vector3(0, 3.35, sz * 2.45), Vector3(3.5, 0.46, 0.36), renk, 0.04)
	k.kutu(Vector3(0, 3.45, 0), Vector3(3.0, 0.34, 0.9), Kalip.acik(renk, -0.1), 0.04)
	_serit(k, Vector3(-1.75, 3.14, 2.635), Vector3(1.75, 3.14, 2.635), 0.16, Vector3(0, 0, 1))
	# Dikey silindirler
	var r := 0.24 + seviye * 0.045
	var ust := 4.45 + seviye * 0.12
	var silindir_rengi := SARI if seviye < 3 else Color(0.93, 0.40, 0.12)
	for sz: float in [-1.0, 1.0]:
		k.kutu(Vector3(0, 3.45, sz * 1.3), Vector3(3.1, 0.24, 0.5), Kalip.acik(renk, -0.1), 0.03)
		k.silindir(Vector3(0, 3.1, sz * 1.3), Vector3(0, ust, sz * 1.3), r, r, 12, silindir_rengi)
		k.silindir(Vector3(0, ust, sz * 1.3), Vector3(0, ust + 0.13, sz * 1.3), r + 0.04, r + 0.04, 12, KOYU)
	# Yan silindirler
	for sz: float in [-1.0, 1.0]:
		k.silindir(Vector3(1.55, 0.80, sz * 0.7), Vector3(2.75, 0.80, sz * 0.7), 0.15, 0.15, 10, silindir_rengi, KOYU)
	k.kutu(Vector3(2.2, 0.40, 0), Vector3(1.1, 0.75, 2.2), KOYU, 0.05)
	_guc_unitesi(k, Vector3(2.75, 0, 2.05), Color(0.78, 0.36, 0.20) if seviye == 0 else Kalip.acik(renk, 0.12))
	if seviye >= 1:
		# Yag tanki ve borusu
		k.silindir(Vector3(2.75, 0.55, -1.55), Vector3(2.75, 0.55, -2.55), 0.42, 0.42, 14, Kalip.acik(renk, 0.12), KOYU)
		k.cubuk(Vector3(2.75, 0.95, -1.9), Vector3(1.75, 3.2, -1.9), 0.08, SIYAH)
	if seviye >= 2:
		_guc_unitesi(k, Vector3(3.85, 0, 2.05), Kalip.acik(renk, 0.05))
		k.cubuk(Vector3(3.6, 1.40, 1.8), Vector3(1.75, 3.1, 1.5), 0.07, SIYAH)
		# Merdiven ve ust platform korkulugu
		for z: float in [-2.45, 2.45]:
			for x: float in [-1.6, 0.0, 1.6]:
				k.cubuk(Vector3(x, 3.55, z), Vector3(x, 4.05, z), 0.05, SARI)
			k.cubuk(Vector3(-1.6, 4.05, z), Vector3(1.6, 4.05, z), 0.05, SARI)
	if seviye == 3:
		# Kumanda kabini ve ikaz isiklari
		k.kutu(Vector3(3.55, 1.95, -0.2), Vector3(1.1, 1.1, 1.3), SARI, 0.05)
		k.kutu(Vector3(3.55, 2.05, 0.46), Vector3(0.90, 0.62, 0.03), Color(0.42, 0.60, 0.68))
		k.kutu(Vector3(4.115, 2.05, -0.2), Vector3(0.03, 0.62, 1.05), Color(0.42, 0.60, 0.68))
		for x: float in [3.1, 4.0]:
			for z: float in [-0.75, 0.35]:
				k.kutu(Vector3(x, 0.7, z), Vector3(0.12, 1.4, 0.12), KOYU)
		for x: float in [-1.5, 1.5]:
			k.silindir(Vector3(x, 3.58, 2.45), Vector3(x, 3.84, 2.45), 0.13, 0.11, 10, Color(1.0, 0.35, 0.10))
	return k


static func _guc_unitesi(k: Kalip, m: Vector3, renk: Color) -> void:
	k.kutu(m + Vector3(0, 0.75, 0), Vector3(1.0, 1.3, 1.1), renk, 0.05)
	for i in 5:
		k.kutu(m + Vector3(0, 0.45 + i * 0.13, 0.56), Vector3(0.70, 0.05, 0.03), SIYAH)
	k.silindir(m + Vector3(0.25, 1.4, -0.25), m + Vector3(0.25, 1.95, -0.25), 0.06, 0.06, 8, KOYU)
	if m.x < 3.0:
		k.cubuk(Vector3(2.5, 1.40, 1.8), Vector3(1.75, 2.9, 1.9), 0.07, SIYAH)


## Yukaridan inen plaka; orijini alt yuzunun ortasidir.
static func pres_plaka() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.14, 0), Vector3(2.45, 0.28, 4.55), Color(0.50, 0.52, 0.54), 0.03)
	_serit(k, Vector3(-1.225, 0.04, 2.285), Vector3(1.225, 0.04, 2.285), 0.20, Vector3(0, 0, 1))
	_serit(k, Vector3(1.235, 0.04, 2.25), Vector3(1.235, 0.04, -2.25), 0.20, Vector3(1, 0, 0))
	for sz: float in [-1.0, 1.0]:
		k.silindir(Vector3(0, 0.28, sz * 1.3), Vector3(0, 2.3, sz * 1.3), 0.13, 0.13, 10, CELIK)
	for sx: float in [-1.0, 1.0]:
		k.kutu(Vector3(sx * 0.7, 0.34, 0), Vector3(0.20, 0.14, 4.0), KOYU)
	return k


## Yan duvar: ic yuzu orijinde, disariya (+X) uzanir.
static func pres_yan_duvar(silindirli: bool) -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0.09, 0.37, 0), Vector3(0.18, 0.74, 4.3), Color(0.46, 0.48, 0.50), 0.03)
	if silindirli:
		for sz: float in [-1.0, 1.0]:
			k.silindir(Vector3(0.18, 0.48, sz * 0.7), Vector3(1.4, 0.48, sz * 0.7), 0.08, 0.08, 10, CELIK)
	return k


## On/arka kapak: ic yuzu orijinde, disariya (+Z) uzanir.
static func pres_kapak() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.40, 0.09), Vector3(1.05, 0.80, 0.18), Color(0.46, 0.48, 0.50), 0.03)
	_serit(k, Vector3(-0.52, 0.55, 0.185), Vector3(0.52, 0.55, 0.185), 0.16, Vector3(0, 0, 1))
	return k


static func ruloban() -> Kalip:
	var k := Kalip.new()
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(-2.72, 0.22, s * 0.85), Vector3(1.9, 0.16, 0.08), SARI)
		for x: float in [-3.5, -1.95]:
			k.kutu(Vector3(x, 0.08, s * 0.85), Vector3(0.1, 0.16, 0.1), KOYU)
	for i in 8:
		k.silindir(Vector3(-1.9 - i * 0.235, 0.25, -0.82), Vector3(-1.9 - i * 0.235, 0.25, 0.82), 0.065, 0.065, 8, CELIK)
	return k


static func vagonet() -> Kalip:
	var k := Kalip.new()
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.52, 0.22, 0), Vector3(0.14, 0.12, 4.5), Color(0.72, 0.38, 0.18), 0.02)
		for z: float in [-1.7, 1.7]:
			k.silindir(Vector3(s * 0.56, 0.17, z), Vector3(s * 0.68, 0.17, z), 0.12, 0.12, 10, KOYU, CELIK)
			k.kutu(Vector3(s * 0.40, 0.42, z * 0.28), Vector3(0.20, 0.36, 0.20), SARI, 0.02)
	for z: float in [-2.2, -0.72, 0.72, 2.2]:
		k.kutu(Vector3(0, 0.22, z), Vector3(1.1, 0.10, 0.14), Color(0.62, 0.32, 0.16))
	return k


## z boyunca uzanan raf: her sutun 1 m, her kat 0,95 m.
static func raf(kat_sayisi: int = 3, sutun: int = 8) -> Kalip:
	var k := Kalip.new()
	var mavi := Color(0.22, 0.38, 0.56)
	var turuncu := Color(0.88, 0.46, 0.16)
	var ust := kat_sayisi * 0.95 + 0.05
	var yari := sutun * 0.5
	for i in sutun / 2 + 1:
		var z := -yari + i * 2.0
		for x: float in [-0.5, 0.5]:
			k.kutu(Vector3(x, ust * 0.5, z), Vector3(0.09, ust, 0.09), mavi)
		for j in kat_sayisi - 1:
			var s := 1.0 if j % 2 == 0 else -1.0
			k.cubuk(Vector3(-0.5 * s, 0.5 + j, z), Vector3(0.5 * s, 1.5 + j, z), 0.04, mavi)
	for kat in kat_sayisi:
		var y := 0.30 + kat * 0.95
		for x: float in [-0.5, 0.5]:
			k.kutu(Vector3(x, y, 0), Vector3(0.06, 0.12, sutun), turuncu)
		k.kutu(Vector3(0, y + 0.05, 0), Vector3(0.92, 0.04, sutun - 0.1), Color(0.70, 0.58, 0.42))
	return k


static func varil(renk: Color) -> Kalip:
	var k := Kalip.new()
	var g := Color(0.28, 0.36, 0.44)
	k.silindir(Vector3.ZERO, Vector3(0, 0.90, 0), 0.30, 0.30, 14, g, Kalip.acik(g, -0.1))
	for y: float in [0.02, 0.30, 0.60, 0.86]:
		k.silindir(Vector3(0, y, 0), Vector3(0, y + 0.04, 0), 0.32, 0.32, 14, Kalip.acik(g, 0.12))
	k.silindir(Vector3(0, 0.36, 0), Vector3(0, 0.56, 0), 0.308, 0.308, 14, renk)
	k.silindir(Vector3(0.14, 0.90, 0), Vector3(0.14, 0.95, 0), 0.05, 0.05, 8, renk)
	return k


static func tava() -> Kalip:
	var k := Kalip.new()
	for i in 10:
		var a0 := TAU * i / 10.0
		var a1 := TAU * (i + 1) / 10.0
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		k.cift_dortgen(d0 * 0.24, d1 * 0.24, d1 * 0.30 + Vector3(0, 0.13, 0), d0 * 0.30 + Vector3(0, 0.13, 0), KOYU)
	k.silindir(Vector3(0, 0, 0), Vector3(0, 0.015, 0), 0.24, 0.24, 10, KOYU)
	return k


## Tekerlekli motor vinci; kolu -Z yonune uzanir, kancasi (0, y, -1.75) civarindadir.
static func motor_vinci() -> Kalip:
	var k := Kalip.new()
	var kirmizi := Color(0.80, 0.24, 0.16)
	for s: float in [-1.0, 1.0]:
		k.cubuk(Vector3(s * 0.35, 0.12, 0.25), Vector3(s * 0.62, 0.12, -1.2), 0.10, kirmizi)
		k.silindir(Vector3(s * 0.62 - 0.04, 0.06, -1.2), Vector3(s * 0.62 + 0.04, 0.06, -1.2), 0.06, 0.06, 8, SIYAH)
		k.silindir(Vector3(s * 0.35 - 0.04, 0.06, 0.25), Vector3(s * 0.35 + 0.04, 0.06, 0.25), 0.06, 0.06, 8, SIYAH)
	k.kutu(Vector3(0, 0.14, 0.2), Vector3(0.85, 0.10, 0.12), kirmizi)
	k.kutu(Vector3(0, 1.05, 0.2), Vector3(0.13, 1.9, 0.13), kirmizi)
	k.cubuk(Vector3(0, 1.98, 0.3), Vector3(0, 2.35, -1.80), 0.12, kirmizi)
	k.silindir(Vector3(0, 0.95, 0.12), Vector3(0, 1.6, -0.28), 0.06, 0.06, 8, SIYAH)
	k.silindir(Vector3(0, 1.5, -0.22), Vector3(0, 2.08, -0.55), 0.035, 0.035, 8, CELIK)
	k.cubuk(Vector3(-0.3, 1.2, 0.34), Vector3(0.3, 1.2, 0.34), 0.05, SIYAH)
	return k


static func _kamyon_tekeri(k: Kalip, x: float, z: float) -> void:
	var s := signf(x)
	var m := Vector3(x, 0.46, z)
	k.silindir(m - Vector3(s * 0.17, 0, 0), m + Vector3(s * 0.12, 0, 0), 0.46, 0.46, 14, AracModeli.LASTIK)
	k.silindir(m + Vector3(s * 0.12, 0, 0), m + Vector3(s * 0.17, 0, 0), 0.46, 0.40, 14, Kalip.acik(AracModeli.LASTIK, 0.08))
	k.silindir(m + Vector3(s * 0.15, 0, 0), m + Vector3(s * 0.185, 0, 0), 0.27, 0.22, 10, Color(0.78, 0.76, 0.70), Color(0.50, 0.50, 0.50))
	k.silindir(m + Vector3(s * 0.17, 0, 0), m + Vector3(s * 0.23, 0, 0), 0.09, 0.07, 8, KOYU)


## Sasi ve kabin. Orijin arka ucun yerdeki izdusumu, on taraf +Z.
static func kamyon(renk: Color) -> Kalip:
	var k := Kalip.new()
	var koyu := Kalip.acik(renk, -0.18)
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.45, 0.68, 3.1), Vector3(0.14, 0.20, 6.0), KOYU)
		_kamyon_tekeri(k, s * 0.88, 1.35)
		_kamyon_tekeri(k, s * 0.90, 5.55)
	k.silindir(Vector3(-0.8, 0.46, 1.35), Vector3(0.8, 0.46, 1.35), 0.09, 0.09, 8, KOYU)
	# Kabin: yandan gorunusu eski usul burunlu kamyon
	k.levha(PackedVector2Array([Vector2(4.75, 0.70), Vector2(6.60, 0.70), Vector2(6.62, 1.32), Vector2(6.50, 1.46), Vector2(5.92, 1.52), Vector2(5.62, 2.30), Vector2(5.45, 2.38), Vector2(4.80, 2.38), Vector2(4.75, 2.30)]), 0, -0.90, 0.90, renk)
	for s: float in [-1.0, 1.0]:
		k.levha(PackedVector2Array([Vector2(4.98, 1.50), Vector2(5.80, 1.50), Vector2(5.55, 2.18), Vector2(4.98, 2.18)]), 0, s * 0.88, s * 0.915, Color(0.42, 0.60, 0.68))
		k.levha(PackedVector2Array([Vector2(4.98, 0.86), Vector2(5.80, 0.86), Vector2(5.80, 1.42), Vector2(4.98, 1.42)]), 0, s * 0.88, s * 0.92, koyu, 0.02)
		k.kutu(Vector3(s * 0.94, 1.30, 5.10), Vector3(0.03, 0.04, 0.16), CELIK)
		# Camurluk
		k.levha(PackedVector2Array([Vector2(4.98, 0.72), Vector2(5.10, 1.00), Vector2(5.55, 1.14), Vector2(6.00, 1.00), Vector2(6.12, 0.72), Vector2(6.25, 0.72), Vector2(6.10, 1.10), Vector2(5.55, 1.26), Vector2(5.00, 1.10), Vector2(4.86, 0.72)]), 0, s * 0.80, s * 1.10, koyu)
		k.silindir(Vector3(s * 0.62, 1.04, 6.60), Vector3(s * 0.62, 1.04, 6.68), 0.14, 0.12, 12, CELIK, Color(1.0, 0.97, 0.82))
		k.kutu(Vector3(s * 1.05, 1.72, 5.85), Vector3(0.18, 0.30, 0.06), SIYAH, 0.02)
		k.cubuk(Vector3(s * 0.9, 1.62, 5.82), Vector3(s * 1.0, 1.68, 5.84), 0.03, SIYAH)
		k.kutu(Vector3(s * 0.75, 0.80, 0.02), Vector3(0.22, 0.12, 0.05), Color(0.78, 0.14, 0.10))
	k.dortgen(Vector3(-0.78, 1.56, 5.93), Vector3(0.78, 1.56, 5.93), Vector3(0.74, 2.22, 5.68), Vector3(-0.74, 2.22, 5.68), Color(0.42, 0.60, 0.68), Vector3(0, 0.4, 1))
	k.kutu(Vector3(0, 1.02, 6.62), Vector3(0.80, 0.46, 0.05), SIYAH, 0.02)
	for i in 5:
		k.kutu(Vector3(0, 0.86 + i * 0.08, 6.655), Vector3(0.74, 0.025, 0.02), CELIK)
	k.kutu(Vector3(0, 0.66, 6.70), Vector3(2.0, 0.20, 0.14), CELIK, 0.04)
	k.kutu(Vector3(0, 0.66, 6.775), Vector3(0.50, 0.12, 0.02), Color(0.88, 0.88, 0.86))
	k.silindir(Vector3(-0.95, 0.9, 4.72), Vector3(-0.95, 2.7, 4.72), 0.06, 0.06, 8, CELIK, SIYAH)
	return k


const CEKICI_RENKLERI: Array[Color] = [Color(0.80, 0.46, 0.20), Color(0.96, 0.54, 0.12), Color(0.78, 0.17, 0.13), Color(0.17, 0.24, 0.36)]


## Oyuncunun cekicisi: kasa, motor ve vinc seviyesi ayri ayri gorunur.
static func kendi_cekici(govde: int, motor: int, vinc: int) -> Kalip:
	var renk := CEKICI_RENKLERI[govde]
	var k := kamyon(renk)
	k.ekle(tepe_lambasi())
	var serit: Color = [Color(0.45, 0.28, 0.18), Color(0.95, 0.94, 0.90), SARI, Color(0.96, 0.50, 0.12)][govde]
	for s: float in [-1.0, 1.0]:
		if govde == 0:
			# Pas ve yama
			k.kutu(Vector3(s * 0.905, 0.98, 6.15), Vector3(0.02, 0.26, 0.42), serit)
			k.kutu(Vector3(s * 0.925, 1.02, 5.30), Vector3(0.02, 0.22, 0.30), Color(0.62, 0.62, 0.60))
		else:
			k.kutu(Vector3(s * 0.925, 1.24, 5.68), Vector3(0.02, 0.10, 1.75), serit)
			_kamyon_tekeri(k, s * 0.88, 2.36)
		if govde >= 2:
			_kamyon_tekeri(k, s * 0.88, 3.37)
			k.kutu(Vector3(s * 0.88, 0.62, 4.15), Vector3(0.34, 0.42, 0.56), KOYU, 0.03)
			k.cubuk(Vector3(s * 0.55, 0.55, 6.86), Vector3(s * 0.55, 1.42, 6.82), 0.08, CELIK)
			k.kutu(Vector3(s * 0.62, 2.50, 5.52), Vector3(0.26, 0.17, 0.10), Color(1.0, 0.96, 0.80), 0.02)
		if govde == 3:
			k.kutu(Vector3(s * 0.96, 0.62, 2.86), Vector3(0.05, 0.16, 2.2), serit)
			k.silindir(Vector3(s * 0.32, 2.62, 5.1), Vector3(s * 0.32, 2.72, 5.1), 0.08, 0.05, 10, Color(1.0, 0.42, 0.10))
	if govde >= 2:
		k.cubuk(Vector3(-0.62, 1.42, 6.82), Vector3(0.62, 1.42, 6.82), 0.08, CELIK)
		k.cubuk(Vector3(-0.62, 0.95, 6.84), Vector3(0.62, 0.95, 6.84), 0.06, CELIK)
	if govde == 3:
		_serit(k, Vector3(-1.02, 0.56, 6.80), Vector3(1.02, 0.56, 6.80), 0.20, Vector3(0, 0, 1))
		k.kutu(Vector3(0, 2.44, 5.05), Vector3(1.66, 0.16, 0.62), renk, 0.04)
	# Motor: egzozlar, kaput hava girisi, riglaj seritleri
	if motor >= 1:
		k.silindir(Vector3(0.95, 0.9, 4.72), Vector3(0.95, 2.7, 4.72), 0.06, 0.06, 8, CELIK, SIYAH)
		k.kutu(Vector3(0, 1.54, 6.20), Vector3(0.52, 0.13, 0.42), KOYU, 0.03)
	if motor >= 2:
		for s: float in [-1.0, 1.0]:
			k.silindir(Vector3(s * 0.95, 1.1, 4.72), Vector3(s * 0.95, 2.95, 4.72), 0.10, 0.10, 10, CELIK, SIYAH)
			for y: float in [1.35, 1.65, 1.95]:
				k.silindir(Vector3(s * 0.95, y, 4.72), Vector3(s * 0.95, y + 0.05, 4.72), 0.12, 0.12, 10, KOYU)
		k.kutu(Vector3(0, 1.62, 6.18), Vector3(0.44, 0.16, 0.40), Color(0.80, 0.20, 0.14), 0.03)
	if motor >= 3:
		for x: float in [-0.13, 0.13]:
			k.silindir(Vector3(x, 1.70, 6.16), Vector3(x, 1.94, 6.24), 0.08, 0.10, 10, CELIK, SIYAH)
		for s: float in [-1.0, 1.0]:
			# Alev seritleri
			for i in 3:
				k.levha(PackedVector2Array([Vector2(6.56, 1.02 + i * 0.11), Vector2(5.95 - i * 0.12, 1.12 + i * 0.12), Vector2(6.56, 1.12 + i * 0.11)]), 0, s * 0.90, s * 0.925, Color(1.0, 0.72, 0.15) if i % 2 == 0 else Color(0.95, 0.30, 0.10))
	# Vinc: kabin arkasinda kolon, bom kabinin ustune katli
	if vinc >= 1:
		var v := SARI if vinc == 1 else Color(0.95, 0.42, 0.10)
		var r := 0.08 + vinc * 0.03
		k.kutu(Vector3(0, 1.0, 4.70), Vector3(0.62, 0.40, 0.20), KOYU, 0.03)
		k.silindir(Vector3(0, 1.0, 4.68), Vector3(0, 3.0, 4.68), r + 0.05, r + 0.02, 10, v, KOYU)
		k.cubuk(Vector3(0, 3.0, 4.62), Vector3(0, 3.12, 6.45), r * 2.0, v)
		k.cubuk(Vector3(0, 2.55, 4.78), Vector3(0, 3.02, 5.40), 0.09, CELIK)
		if vinc == 1:
			k.cubuk(Vector3(0, 3.12, 6.45), Vector3(0, 2.72, 6.40), 0.04, SIYAH)
			k.kutu(Vector3(0, 2.66, 6.40), Vector3(0.12, 0.14, 0.12), SIYAH)
		else:
			k.cubuk(Vector3(0, 3.12, 6.40), Vector3(0, 3.42, 4.90), 0.20, v)
			k.cubuk(Vector3(0.16, 3.05, 5.0), Vector3(0.16, 3.30, 5.9), 0.08, CELIK)
			k.kutu(Vector3(0, 3.30, 4.84), Vector3(0.22, 0.26, 0.22), SIYAH, 0.03)
			for s: float in [-1.0, 1.0]:
				k.kutu(Vector3(s * 1.02, 0.80, 4.68), Vector3(0.22, 0.90, 0.18), v, 0.02)
				k.kutu(Vector3(s * 1.02, 0.30, 4.68), Vector3(0.32, 0.07, 0.32), KOYU)
	return k


## Gormeden alinan aracin uzerindeki branda; hangi arac oldugu belli olmaz.
static func branda() -> Kalip:
	var k := Kalip.new()
	var bez := Color(0.27, 0.42, 0.40)
	k.kutu(Vector3(0, 1.10, 0), Vector3(2.14, 2.16, 4.72), bez, 0.34)
	k.bol(0.42)
	k.donustur(func(v: Vector3) -> Vector3:
		var kat := sin(v.z * 5.3 + v.x * 1.7) * 0.045 + sin(v.z * 11.0 + v.y * 3.0) * 0.02
		var y := v.y
		if y > 1.6:
			# Ortasi cokuk, uclari alcalan ortu
			y -= 0.20 * pow(absf(v.z) / 2.36, 3.0) + 0.05 * sin(v.z * 3.1 + 1.0) + 0.08 * (1.0 - absf(v.x))
		return Vector3(v.x + signf(v.x) * kat * (1.4 - minf(v.y, 1.2)), maxf(0.02, y), v.z + signf(v.z) * kat * 0.5))
	for i in range(0, k._r.size(), 3):
		var t := Kalip.acik(bez, -0.10 if (i / 3) % 5 == 0 else (0.06 if (i / 3) % 7 == 0 else 0.0))
		for j in 3:
			k._r[i + j] = t
	var ip := Color(0.90, 0.82, 0.62)
	for z: float in [-1.25, 1.25]:
		for s: float in [-1.0, 1.0]:
			k.cubuk(Vector3(s * 1.13, 0.05, z), Vector3(s * 1.09, 1.86, z), 0.05, ip)
			k.cubuk(Vector3(s * 1.09, 1.86, z), Vector3(s * 0.78, 2.12, z), 0.05, ip)
		k.cubuk(Vector3(-0.78, 2.12, z), Vector3(0.78, 2.12, z), 0.05, ip)
	return k


static func tepe_lambasi() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 2.42, 5.1), Vector3(1.0, 0.08, 0.20), SIYAH, 0.02)
	for s: float in [-1.0, 1.0]:
		k.silindir(Vector3(s * 0.32, 2.46, 5.1), Vector3(s * 0.32, 2.60, 5.1), 0.10, 0.08, 10, Color(1.0, 0.60, 0.12))
	return k


## Cekicinin yatar kasasi: orijin arka uc, +Z one dogru.
static func kayar_kasa(renk: Color) -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, -0.06, 2.3), Vector3(2.05, 0.10, 4.6), Color(0.50, 0.50, 0.50))
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 1.02, 0.0, 2.3), Vector3(0.08, 0.18, 4.6), renk, 0.02)
		k.kutu(Vector3(s * 0.62, 0.005, 2.3), Vector3(0.34, 0.04, 4.5), Color(0.38, 0.39, 0.40))
	k.kutu(Vector3(0, 0.40, 4.55), Vector3(2.05, 0.10, 0.10), renk)
	for s: float in [-0.95, 0.0, 0.95]:
		k.kutu(Vector3(s, 0.2, 4.55), Vector3(0.08, 0.42, 0.08), renk)
	k.silindir(Vector3(-0.22, 0.16, 4.35), Vector3(0.22, 0.16, 4.35), 0.11, 0.11, 10, KOYU, SARI)
	_serit(k, Vector3(-1.0, -0.10, -0.01), Vector3(1.0, -0.10, -0.01), 0.10, Vector3(0, 0, -1))
	return k


## Alici kamyonunun acik kasasi.
static func acik_kasa(renk: Color) -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.86, 2.3), Vector3(2.1, 0.12, 4.6), Color(0.52, 0.42, 0.32))
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 1.05, 1.25, 2.3), Vector3(0.08, 0.72, 4.6), renk, 0.02)
		for i in 5:
			k.kutu(Vector3(s * 1.10, 1.25, 0.2 + i * 1.05), Vector3(0.06, 0.78, 0.10), Kalip.acik(renk, -0.2))
	k.kutu(Vector3(0, 1.25, 0.02), Vector3(2.1, 0.72, 0.08), renk, 0.02)
	k.kutu(Vector3(0, 1.40, 4.58), Vector3(2.1, 1.0, 0.08), renk, 0.02)
	return k


## Preslenmis balya: arac renginde burusuk kup.
static func balya(renk: Color, tohum: int) -> Kalip:
	var k := Kalip.new()
	var zar := RandomNumberGenerator.new()
	zar.seed = tohum
	var h := Vector3(0.54, 0.36, 0.68)
	k.kutu(Vector3(0, h.y, 0), h * 2.0, renk)
	k.bol(0.36)
	var tonlar: Array[Color] = [renk, Kalip.acik(renk, -0.18), Kalip.acik(renk, 0.10), Color(0.42, 0.25, 0.16), Color(0.56, 0.57, 0.58), Color(0.20, 0.20, 0.22), Kalip.acik(renk, -0.32)]
	var agirlik: Array[int] = [0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 5, 6]
	for i in range(0, k._r.size(), 3):
		var r := tonlar[agirlik[zar.randi() % agirlik.size()]]
		for j in 3:
			k._r[i + j] = r
	var kay := float(tohum % 97)
	k.donustur(func(v: Vector3) -> Vector3:
		var g := Vector3(sin(v.x * 23.0 + v.y * 31.0 + kay), sin(v.y * 27.0 + v.z * 19.0 + kay * 2.0), sin(v.z * 29.0 + v.x * 17.0 + kay * 3.0))
		var s := v + g * 0.035
		s.y = maxf(0.0, s.y)
		return s)
	# Tel baglari
	for z: float in [-0.38, 0.0, 0.38]:
		k.kutu(Vector3(0, h.y, z), Vector3(h.x * 2.0 + 0.09, h.y * 2.0 + 0.08, 0.025), Color(0.25, 0.25, 0.27))
	return k

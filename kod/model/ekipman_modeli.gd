class_name EkipmanModeli
extends RefCounted
## Yukseltilebilen ekipmanin seviye seviye modelleri. Her seviye uzaktan da ayirt edilir.

const SARI := MakineModeli.SARI
const SIYAH := MakineModeli.SIYAH
const CELIK := MakineModeli.CELIK
const KOYU := MakineModeli.KOYU
const KIRMIZI := Color(0.78, 0.20, 0.15)
const PAS := Color(0.48, 0.31, 0.22)
const BEYAZ := Color(0.92, 0.90, 0.84)


# --- El aletleri istasyonu (on yuzu +Z) ------------------------------------------------

static func aletler(seviye: int) -> Kalip:
	var k := Kalip.new()
	if seviye == 0:
		# Yerde pasli takim cantasi
		k.kutu(Vector3(0, 0.17, 0), Vector3(0.70, 0.30, 0.34), PAS, 0.02)
		k.kutu(Vector3(0, 0.34, 0), Vector3(0.72, 0.05, 0.36), Kalip.acik(PAS, -0.2), 0.01)
		k.cubuk(Vector3(-0.2, 0.45, 0), Vector3(0.2, 0.45, 0), 0.04, SIYAH)
		for s: float in [-0.2, 0.2]:
			k.cubuk(Vector3(s, 0.35, 0), Vector3(s, 0.45, 0), 0.04, SIYAH)
		k.cubuk(Vector3(0.55, 0.03, 0.30), Vector3(0.95, 0.03, 0.12), 0.06, CELIK)
		k.cubuk(Vector3(-0.35, 0.03, 0.42), Vector3(0.15, 0.03, 0.50), 0.05, KOYU)
		return k
	_takim_arabasi(k, Vector3(-0.55, 0, 0.1), KIRMIZI if seviye < 3 else Color(0.16, 0.30, 0.52))
	if seviye >= 2:
		_kompresor(k, Vector3(0.75, 0, 0.15), Color(0.85, 0.50, 0.12) if seviye == 2 else Color(0.20, 0.42, 0.70))
	if seviye >= 3:
		# Tente ve takim panosu
		var tente := Color(0.90, 0.30, 0.20)
		for x: float in [-1.45, 1.45]:
			for z: float in [-0.95, 0.95]:
				k.kutu(Vector3(x, 1.15 if z < 0.0 else 1.05, z), Vector3(0.09, 2.3 if z < 0.0 else 2.1, 0.09), KOYU)
		for i in 7:
			var x0 := -1.61 + i * 0.46
			var renk := tente if i % 2 == 0 else BEYAZ
			k.cift_dortgen(Vector3(x0, 2.42, -1.15), Vector3(x0 + 0.46, 2.42, -1.15), Vector3(x0 + 0.46, 2.08, 1.20), Vector3(x0, 2.08, 1.20), renk)
			k.cift_dortgen(Vector3(x0, 2.08, 1.20), Vector3(x0 + 0.46, 2.08, 1.20), Vector3(x0 + 0.46, 1.90, 1.22), Vector3(x0, 1.90, 1.22), Kalip.acik(renk, -0.08))
		k.kutu(Vector3(0, 1.35, -0.95), Vector3(2.8, 1.0, 0.06), Color(0.72, 0.56, 0.38))
		for i in 8:
			var x := -1.2 + i * 0.34
			k.cubuk(Vector3(x, 1.12, -0.90), Vector3(x, 1.32 + (i % 3) * 0.12, -0.90), 0.05, [CELIK, KIRMIZI, SARI][i % 3])
			k.kutu(Vector3(x, 1.40 + (i % 3) * 0.12, -0.90), Vector3(0.12, 0.08, 0.05), CELIK)
	return k


static func _takim_arabasi(k: Kalip, m: Vector3, renk: Color) -> void:
	k.kutu(m + Vector3(0, 0.55, 0), Vector3(0.86, 0.84, 0.52), renk, 0.03)
	for i in 5:
		k.kutu(m + Vector3(0, 0.24 + i * 0.155, 0.27), Vector3(0.76, 0.125, 0.02), Kalip.acik(renk, 0.12), 0.0)
		k.kutu(m + Vector3(0, 0.27 + i * 0.155, 0.29), Vector3(0.50, 0.022, 0.02), CELIK)
	k.kutu(m + Vector3(0, 0.98, 0), Vector3(0.92, 0.04, 0.58), SIYAH)
	for x: float in [-0.34, 0.34]:
		for z: float in [-0.18, 0.18]:
			k.silindir(m + Vector3(x - 0.03, 0.07, z), m + Vector3(x + 0.03, 0.07, z), 0.07, 0.07, 8, SIYAH)
	k.cubuk(m + Vector3(-0.50, 0.90, -0.2), m + Vector3(-0.50, 0.90, 0.2), 0.04, CELIK)
	# Ustunde krom takimlar
	k.cubuk(m + Vector3(-0.3, 1.02, 0.1), m + Vector3(0.05, 1.02, 0.16), 0.05, CELIK)
	k.kutu(m + Vector3(0.25, 1.05, -0.02), Vector3(0.24, 0.10, 0.18), SARI, 0.01)
	k.silindir(m + Vector3(-0.15, 1.0, -0.14), m + Vector3(-0.15, 1.10, -0.14), 0.05, 0.05, 8, CELIK)


static func _kompresor(k: Kalip, m: Vector3, renk: Color) -> void:
	k.silindir(m + Vector3(-0.50, 0.42, 0), m + Vector3(0.50, 0.42, 0), 0.25, 0.25, 12, renk, Kalip.acik(renk, -0.15))
	for s: float in [-1.0, 1.0]:
		k.silindir(m + Vector3(-0.32, 0.12, s * 0.26), m + Vector3(-0.32, 0.12, s * 0.32), 0.12, 0.12, 10, SIYAH, CELIK)
		k.kutu(m + Vector3(0.36, 0.10, s * 0.15), Vector3(0.05, 0.22, 0.05), KOYU)
	k.kutu(m + Vector3(-0.18, 0.80, 0), Vector3(0.36, 0.28, 0.30), KOYU, 0.03)
	for i in 4:
		k.kutu(m + Vector3(-0.18, 0.72 + i * 0.06, 0.16), Vector3(0.30, 0.02, 0.02), CELIK)
	k.silindir(m + Vector3(0.24, 0.66, 0), m + Vector3(0.24, 0.95, 0), 0.12, 0.12, 10, SIYAH, KIRMIZI)
	k.cubuk(m + Vector3(0.52, 0.75, 0.2), m + Vector3(0.62, 0.55, 0.2), 0.04, CELIK)
	# Yere kivrilan hortum
	var once := m + Vector3(0.45, 0.42, 0.22)
	for i in 8:
		var a := i * 0.75
		var son := m + Vector3(0.20 + cos(a) * 0.24, 0.05, 0.62 + sin(a) * 0.20)
		k.cubuk(once, son, 0.045, Color(0.88, 0.32, 0.12))
		once = son


## Ustanin elindeki takim; kolun ucunda, kol uzatilinca one bakar.
static func el_aleti(seviye: int) -> Kalip:
	var k := Kalip.new()
	if seviye <= 1:
		var sap := Color(0.52, 0.26, 0.16) if seviye == 0 else Color(0.80, 0.82, 0.85)
		var uc := Kalip.acik(PAS, 0.15) if seviye == 0 else Color(0.88, 0.90, 0.93)
		k.cubuk(Vector3(0, -0.46, 0.03), Vector3(0, -0.84, 0.06), 0.05, sap)
		k.kutu(Vector3(0, -0.88, 0.09), Vector3(0.06, 0.10, 0.17), uc, 0.01)
		k.kutu(Vector3(0, -0.97, 0.15), Vector3(0.06, 0.10, 0.05), uc, 0.01)
		k.kutu(Vector3(0, -0.95, 0.03), Vector3(0.06, 0.07, 0.05), uc, 0.01)
		if seviye == 1:
			k.kutu(Vector3(0, -0.54, 0.035), Vector3(0.065, 0.16, 0.065), KIRMIZI, 0.01)
		return k
	# Tabanca: govde kol dogrultusunda
	var renk := Color(0.90, 0.48, 0.12) if seviye == 2 else Color(0.98, 0.80, 0.12)
	k.kutu(Vector3(0, -0.52, 0.04), Vector3(0.09, 0.12, 0.16), SIYAH, 0.02)
	k.kutu(Vector3(0, -0.66, 0.10), Vector3(0.16, 0.26, 0.17), renk, 0.03)
	k.silindir(Vector3(0, -0.78, 0.10), Vector3(0, -0.90, 0.10), 0.06, 0.05, 10, SIYAH)
	k.silindir(Vector3(0, -0.90, 0.10), Vector3(0, -0.99, 0.10), 0.04, 0.04, 8, CELIK)
	if seviye == 3:
		k.kutu(Vector3(0, -0.54, -0.09), Vector3(0.15, 0.14, 0.10), SIYAH, 0.02)
		k.kutu(Vector3(0.082, -0.66, 0.10), Vector3(0.01, 0.10, 0.10), Color(0.35, 0.9, 0.45))
	return k


# --- Lift ----------------------------------------------------------------------------------

## Yandaki makas lift: taban (sabit). s: +1 sol, -1 sag.
static func lift_taban(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk := Color(0.20, 0.42, 0.66) if seviye == 1 else SARI
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.98, 0.05, 0), Vector3(0.36, 0.08, 1.95), renk if seviye == 1 else KOYU, 0.02)
		if seviye == 2:
			MakineModeli._serit(k, Vector3(s * 1.17, 0.012, 1.0), Vector3(s * 1.17, 0.012, -1.0), 0.08, Vector3(s, 0, 0))
	if seviye == 2:
		# Kumanda dolabi ve hidrolik tank
		k.kutu(Vector3(2.15, 0.60, -2.65), Vector3(0.50, 1.10, 0.36), SARI, 0.03)
		k.kutu(Vector3(2.15, 0.90, -2.46), Vector3(0.36, 0.26, 0.03), SIYAH)
		for i in 3:
			k.silindir(Vector3(2.03 + i * 0.12, 0.66, -2.47), Vector3(2.03 + i * 0.12, 0.66, -2.43), 0.035, 0.035, 8, [KIRMIZI, Color(0.3, 0.75, 0.35), BEYAZ][i])
		k.cubuk(Vector3(2.0, 0.05, -2.45), Vector3(1.15, 0.05, -0.9), 0.06, SIYAH)
	else:
		k.kutu(Vector3(1.75, 0.20, -2.55), Vector3(0.36, 0.36, 0.28), renk, 0.02)
		k.cubuk(Vector3(1.70, 0.05, -2.40), Vector3(1.05, 0.05, -0.9), 0.05, SIYAH)
	return k


## Kaldirma tablasi; orijin ust yuzu.
static func lift_tabla(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk := Color(0.24, 0.50, 0.78) if seviye == 1 else SARI
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.94, -0.05, 0), Vector3(0.40, 0.09, 1.80), renk, 0.02)
		for z: float in [-0.65, 0.65]:
			k.kutu(Vector3(s * 0.82, -0.005, z), Vector3(0.16, 0.03, 0.22), SIYAH)
	return k


## Birim boylu makas kolu (z yonunde -0.5..0.5); sahne olcekleyip dondurur.
static func lift_kol(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk := CELIK if seviye == 1 else Color(0.90, 0.55, 0.12)
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.98, 0, 0), Vector3(0.07 if seviye == 1 else 0.10, 0.07 if seviye == 1 else 0.10, 1.0), renk)
	return k


# --- Sivi unitesi -----------------------------------------------------------------------

static func sivi_unitesi(seviye: int) -> Kalip:
	var k := Kalip.new()
	if seviye == 0:
		return k
	if seviye == 1:
		k.silindir(Vector3(0, 0.25, 0), Vector3(0, 0.95, 0), 0.30, 0.30, 14, KIRMIZI, Kalip.acik(KIRMIZI, -0.1))
		k.silindir(Vector3(0, 0.95, 0), Vector3(0, 1.05, 0), 0.30, 0.16, 14, KIRMIZI)
		k.kutu(Vector3(0, 0.18, 0), Vector3(0.75, 0.08, 0.65), SIYAH)
		for x: float in [-0.32, 0.32]:
			for z: float in [-0.28, 0.28]:
				k.silindir(Vector3(x - 0.03, 0.08, z), Vector3(x + 0.03, 0.08, z), 0.08, 0.08, 8, SIYAH)
		k.cubuk(Vector3(0, 1.05, 0), Vector3(0, 1.75, 0), 0.06, CELIK)
		for i in 10:
			var a0 := TAU * i / 10.0
			var a1 := TAU * (i + 1) / 10.0
			k.cubuk(Vector3(0, 1.75, 0) + Vector3(cos(a0) * 0.36, sin(a0) * 0.10, sin(a0) * 0.30), Vector3(0, 1.75, 0) + Vector3(cos(a1) * 0.36, sin(a1) * 0.10, sin(a1) * 0.30), 0.05, CELIK)
		k.silindir(Vector3(0.05, 0.72, 0.29), Vector3(0.05, 0.72, 0.34), 0.10, 0.10, 12, SIYAH, BEYAZ)
		return k
	# Emis istasyonu: yatay tank, uc renkli gosterge, hortum makarasi
	var govde := Color(0.86, 0.88, 0.86)
	for z: float in [-0.55, 0.55]:
		for x: float in [-0.8, 0.8]:
			k.kutu(Vector3(x, 0.30, z * 0.8), Vector3(0.12, 0.6, 0.12), KOYU)
	k.silindir(Vector3(-1.15, 1.05, 0), Vector3(1.15, 1.05, 0), 0.56, 0.56, 16, govde, Kalip.acik(govde, -0.12))
	for x: float in [-1.0, 0.0, 1.0]:
		k.silindir(Vector3(x - 0.03, 1.05, 0), Vector3(x + 0.03, 1.05, 0), 0.585, 0.585, 16, Color(0.16, 0.50, 0.48))
	var i := 0
	for ad: String in Veri.sivilar():
		var renk := Color.html(Veri.sivilar()[ad]["renk"])
		k.silindir(Vector3(-0.55 + i * 0.52, 0.95, 0.54), Vector3(-0.55 + i * 0.52, 0.95, 0.64), 0.15, 0.15, 12, SIYAH, renk)
		k.cubuk(Vector3(-0.55 + i * 0.52, 0.78, 0.60), Vector3(-0.55 + i * 0.52, 0.30, 0.75), 0.07, renk)
		i += 1
	k.kutu(Vector3(0, 0.20, 0.72), Vector3(1.9, 0.36, 0.40), Color(0.16, 0.50, 0.48), 0.04)
	k.silindir(Vector3(-1.45, 0.75, 0), Vector3(-1.30, 0.75, 0), 0.34, 0.34, 14, Color(0.88, 0.32, 0.12), SIYAH)
	k.kutu(Vector3(-1.38, 0.35, 0), Vector3(0.12, 0.7, 0.3), KOYU)
	k.silindir(Vector3(0.6, 1.55, 0), Vector3(0.6, 1.95, 0), 0.08, 0.08, 8, KOYU, SARI)
	return k


# --- Forklift: on taraf +Z, orijin orta noktasi ------------------------------------------

static func forklift(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk := Color(0.80, 0.62, 0.20) if seviye == 1 else Color(0.90, 0.36, 0.10)
	k.kutu(Vector3(0, 0.55, -0.25), Vector3(1.0, 0.50, 1.35), renk, 0.06)
	k.kutu(Vector3(0, 0.75, -0.78), Vector3(1.02, 0.75, 0.42), Kalip.acik(renk, -0.22) if seviye == 1 else SIYAH, 0.08)
	k.kutu(Vector3(0, 0.90, -0.22), Vector3(0.50, 0.14, 0.44), SIYAH, 0.03)
	k.kutu(Vector3(0, 1.18, -0.44), Vector3(0.46, 0.46, 0.10), SIYAH, 0.03)
	k.kutu(Vector3(0, 0.95, 0.36), Vector3(0.80, 0.42, 0.12), renk, 0.03)
	k.cubuk(Vector3(0, 1.10, 0.32), Vector3(0, 1.30, 0.16), 0.04, SIYAH)
	k.silindir(Vector3(0, 1.30, 0.17), Vector3(0, 1.33, 0.14), 0.15, 0.15, 10, SIYAH)
	# Koruma kafesi
	for x: float in [-0.44, 0.44]:
		k.cubuk(Vector3(x, 0.80, 0.40), Vector3(x, 2.0, 0.22), 0.07, SIYAH)
		k.cubuk(Vector3(x, 1.10, -0.78), Vector3(x, 2.0, -0.62), 0.07, SIYAH)
		k.cubuk(Vector3(x, 2.0, 0.24), Vector3(x, 2.0, -0.64), 0.07, SIYAH)
	for i in 5:
		k.cubuk(Vector3(-0.44, 2.0, 0.22 - i * 0.21), Vector3(0.44, 2.0, 0.22 - i * 0.21), 0.05, SIYAH)
	if seviye == 2:
		k.kutu(Vector3(0, 2.05, -0.2), Vector3(0.95, 0.05, 0.95), renk, 0.01)
		k.silindir(Vector3(0.3, 2.08, -0.5), Vector3(0.3, 2.22, -0.5), 0.07, 0.06, 8, Color(1.0, 0.6, 0.1))
	for s: float in [-1.0, 1.0]:
		k.silindir(Vector3(s * 0.40, 0.30, 0.48), Vector3(s * 0.60, 0.30, 0.48), 0.30, 0.30, 14, AracModeli.LASTIK, CELIK)
		k.silindir(Vector3(s * 0.38, 0.24, -0.72), Vector3(s * 0.54, 0.24, -0.72), 0.24, 0.24, 14, AracModeli.LASTIK, CELIK)
		# Direk
		k.kutu(Vector3(s * 0.32, 1.10, 0.74), Vector3(0.10, 2.0, 0.12), KOYU)
	k.kutu(Vector3(0, 2.06, 0.74), Vector3(0.74, 0.08, 0.12), KOYU)
	k.silindir(Vector3(0, 0.3, 0.74), Vector3(0, 1.7, 0.74), 0.05, 0.05, 8, CELIK)
	return k


## Catallar; orijin catalin ust yuzunun direk dibi.
static func forklift_catal() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.16, 0.86), Vector3(0.86, 0.08, 0.06), SIYAH)
	k.kutu(Vector3(0, 0.44, 0.86), Vector3(0.86, 0.08, 0.06), SIYAH)
	for x: float in [-0.26, 0.26]:
		k.kutu(Vector3(x, 0.22, 0.88), Vector3(0.11, 0.56, 0.05), CELIK)
		k.kutu(Vector3(x, -0.03, 1.46), Vector3(0.11, 0.05, 1.16), CELIK)
	return k


# --- Metal kasalari -------------------------------------------------------------------------

const KASA_OLCU: Array[Vector3] = [Vector3(0.95, 0.50, 0.85), Vector3(1.15, 0.80, 1.10), Vector3(1.30, 1.25, 1.35), Vector3(1.34, 1.95, 1.50)]


static func metal_kasasi(seviye: int, renk: Color) -> Kalip:
	var k := Kalip.new()
	var o := KASA_OLCU[seviye]
	var h := o * 0.5
	if seviye == 0:
		# Tahta sandik
		for i in 3:
			var y := 0.12 + i * 0.16
			for s: float in [-1.0, 1.0]:
				k.kutu(Vector3(0, y, s * h.z), Vector3(o.x, 0.13, 0.05), Kalip.acik(SahaModeli.AHSAP, 0.10 - i * 0.04))
				k.kutu(Vector3(s * h.x, y, 0), Vector3(0.05, 0.13, o.z), Kalip.acik(SahaModeli.AHSAP, 0.05 - i * 0.04))
		k.kutu(Vector3(0, 0.05, 0), Vector3(o.x, 0.05, o.z), SahaModeli.AHSAP)
		k.kutu(Vector3(0, 0.27, h.z + 0.03), Vector3(o.x * 0.72, 0.22, 0.02), renk)
		return k
	var govde := Color(0.30, 0.45, 0.38) if seviye == 1 else (Color(0.22, 0.34, 0.52) if seviye == 2 else Color(0.80, 0.46, 0.14))
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(0, h.y + 0.05, s * h.z), Vector3(o.x, o.y, 0.06), govde)
		k.kutu(Vector3(s * h.x, h.y + 0.05, 0), Vector3(0.06, o.y, o.z), govde)
		k.kutu(Vector3(0, o.y + 0.05, s * h.z), Vector3(o.x + 0.12, 0.08, 0.12), Kalip.acik(govde, 0.15))
		k.kutu(Vector3(s * h.x, o.y + 0.05, 0), Vector3(0.12, 0.08, o.z), Kalip.acik(govde, 0.15))
		for i in 3 + seviye:
			var x := lerpf(-h.x, h.x, (i + 0.5) / (3.0 + seviye))
			if s < 0.0 or absf(x) > o.x * 0.36:
				k.kutu(Vector3(x, h.y + 0.05, s * (h.z + 0.05)), Vector3(0.07, o.y - 0.05, 0.06), Kalip.acik(govde, -0.15))
			k.kutu(Vector3(s * (h.x + 0.05), h.y + 0.05, lerpf(-h.z, h.z, (i + 0.5) / (3.0 + seviye))), Vector3(0.06, o.y - 0.05, 0.07), Kalip.acik(govde, -0.15))
	k.kutu(Vector3(0, 0.05, 0), Vector3(o.x, 0.06, o.z), Kalip.acik(govde, -0.2))
	k.kutu(Vector3(0, h.y + 0.12, h.z + 0.06), Vector3(o.x * 0.70, minf(0.42, o.y * 0.5), 0.03), renk)
	if seviye >= 2:
		for s: float in [-1.0, 1.0]:
			k.kutu(Vector3(s * 0.4, 0.02, 0), Vector3(0.12, 0.10, o.z + 0.1), SIYAH)
	return k


## Kasanin icindeki yigin; taban 0 da, birim yukseklikte (sahne y ile olcekler).
static func metal_yigini(metal: String, renk: Color, olcu: Vector3) -> Kalip:
	var k := Kalip.new()
	var zar := RandomNumberGenerator.new()
	zar.seed = metal.hash() % 1000
	var h := olcu * 0.5
	k.kutu(Vector3(0, 0.40, 0), Vector3(olcu.x - 0.10, 0.80, olcu.z - 0.10), Kalip.acik(renk, -0.25))
	for i in 30:
		var p := Vector3(zar.randf_range(-h.x + 0.16, h.x - 0.16), 0.0, zar.randf_range(-h.z + 0.16, h.z - 0.16))
		var orta := 1.0 - maxf(absf(p.x) / h.x, absf(p.z) / h.z)
		p.y = 0.78 + orta * 0.22
		var yon := Basis.from_euler(Vector3(zar.randf_range(-0.6, 0.6), zar.randf() * TAU, zar.randf_range(-0.6, 0.6)))
		var r := Kalip.acik(renk, zar.randf_range(-0.22, 0.22))
		match metal:
			"bakir":
				k.silindir(p - yon.x * 0.16, p + yon.x * 0.16, 0.035, 0.035, 6, r)
			"aluminyum":
				k.kutu(p, Vector3(0.26, 0.05, 0.18), r, 0.01, yon)
			_:
				k.kutu(p, Vector3(0.24, 0.10, 0.14), r, 0.0, yon)
	return k


## Kasaya ucan veya kamyona atilan tek parca metal.
static func metal_parcasi(metal: String, renk: Color) -> Kalip:
	var k := Kalip.new()
	match metal:
		"bakir":
			for i in 4:
				k.silindir(Vector3(-0.18, i * 0.05, (i % 2) * 0.06), Vector3(0.18, i * 0.05, (i % 2) * 0.06 + 0.04), 0.035, 0.035, 6, Kalip.acik(renk, i * 0.05 - 0.1))
		"aluminyum":
			k.kutu(Vector3(0, 0.05, 0), Vector3(0.34, 0.06, 0.24), renk, 0.01)
			k.kutu(Vector3(0.05, 0.13, 0.03), Vector3(0.28, 0.06, 0.20), Kalip.acik(renk, -0.12), 0.01, Basis(Vector3.UP, 0.5))
		_:
			k.kutu(Vector3(0, 0.08, 0), Vector3(0.32, 0.14, 0.22), renk, 0.01)
			k.kutu(Vector3(0.02, 0.20, 0), Vector3(0.24, 0.08, 0.10), Kalip.acik(renk, -0.15), 0.0, Basis(Vector3.UP, 0.7))
	return k


# --- Hurda toplama noktasi (on yuzu +Z) ------------------------------------------------------

static func toplama(seviye: int) -> Kalip:
	var k := Kalip.new()
	var yesil := Color(0.20, 0.52, 0.34)
	if seviye == 0:
		# Kesik varilden kumbara ve ok tabelasi
		k.silindir(Vector3(0, 0, 0), Vector3(0, 0.85, 0), 0.34, 0.34, 14, yesil, SIYAH)
		for y: float in [0.05, 0.42, 0.80]:
			k.silindir(Vector3(0, y, 0), Vector3(0, y + 0.04, 0), 0.36, 0.36, 14, Kalip.acik(yesil, 0.15))
		for i in 5:
			k.kutu(Vector3(-0.15 + i * 0.08, 0.88, 0.05 - (i % 2) * 0.12), Vector3(0.10, 0.16, 0.12), [CELIK, PAS, KOYU][i % 3], 0.0, Basis(Vector3.UP, i * 0.8))
		k.cubuk(Vector3(0.55, 0, 0), Vector3(0.55, 1.45, 0), 0.07, SahaModeli.AHSAP)
		_ok(k, Vector3(0.55, 1.45, 0.05), 0.5)
		return k
	# Kulube
	var en := 1.7 if seviye < 3 else 1.9
	var h := 1.65 if seviye < 3 else 1.85
	k.kutu(Vector3(0, h * 0.5 + 0.05, -0.15), Vector3(en, h, 1.1), yesil, 0.03)
	for i in 6:
		k.kutu(Vector3(-en * 0.42 + i * en * 0.168, h * 0.5 + 0.05, 0.41), Vector3(0.05, h - 0.1, 0.03), Kalip.acik(yesil, -0.15))
	k.kutu(Vector3(0, h + 0.10, -0.10), Vector3(en + 0.25, 0.12, 1.5), Color(0.86, 0.84, 0.78), 0.03)
	k.kutu(Vector3(-0.20, h * 0.60, 0.43), Vector3(en * 0.52, 0.62, 0.05), BEYAZ, 0.01)
	k.kutu(Vector3(-0.20, h * 0.60, 0.46), Vector3(en * 0.45, 0.50, 0.03), Color(0.20, 0.26, 0.30))
	k.kutu(Vector3(-0.20, h * 0.60 - 0.36, 0.55), Vector3(en * 0.58, 0.06, 0.26), SahaModeli.AHSAP)
	_ok(k, Vector3(0, h + 0.36, 0.50), 0.5)
	if seviye >= 2:
		# Kantar: tabla ve gosterge
		k.kutu(Vector3(1.60, 0.08, 0.15), Vector3(1.05, 0.12, 1.35), CELIK, 0.02)
		MakineModeli._serit(k, Vector3(1.08, 0.03, 0.835), Vector3(2.12, 0.03, 0.835), 0.10, Vector3(0, 0, 1))
		k.cubuk(Vector3(1.10, 0, -0.55), Vector3(1.10, 1.05, -0.55), 0.08, KOYU)
		k.kutu(Vector3(1.10, 1.18, -0.53), Vector3(0.38, 0.30, 0.12), SIYAH, 0.02)
		k.kutu(Vector3(1.10, 1.20, -0.465), Vector3(0.28, 0.14, 0.01), Color(0.45, 0.95, 0.45))
		for i in 6:
			k.kutu(Vector3(1.38 + (i % 2) * 0.40, 0.24 + int(i / 4) * 0.16, -0.22 + (i % 3) * 0.34), Vector3(0.30, 0.18, 0.24), [PAS, CELIK, KOYU][i % 3], 0.0, Basis(Vector3.UP, i * 0.7))
	if seviye >= 3:
		# Cati isiklari, sari tente ve ikinci konteyner
		for i in 7:
			k.kutu(Vector3(-0.9 + i * 0.3, h + 0.20, 0.62), Vector3(0.11, 0.11, 0.11), Color(1.0, 0.86, 0.40))
		for i in 6:
			var x0 := -0.95 + i * 0.317
			var renk := SARI if i % 2 == 0 else BEYAZ
			k.cift_dortgen(Vector3(x0, h * 0.90, 0.42), Vector3(x0 + 0.317, h * 0.90, 0.42), Vector3(x0 + 0.317, h * 0.76, 0.86), Vector3(x0, h * 0.76, 0.86), renk)
		k.kutu(Vector3(2.75, 0.50, 0.15), Vector3(0.85, 0.90, 1.4), Color(0.82, 0.42, 0.14), 0.03)
		for i in 5:
			k.kutu(Vector3(2.75, 0.50, -0.42 + i * 0.285), Vector3(0.91, 0.85, 0.05), Color(0.68, 0.33, 0.10))
		for i in 6:
			k.kutu(Vector3(2.60 + (i % 2) * 0.32, 1.00, -0.32 + i * 0.18), Vector3(0.30, 0.18, 0.26), [PAS, CELIK, KOYU][i % 3], 0.0, Basis(Vector3.UP, i * 0.9))
	return k


## Sari zeminli asagi ok tabelasi.
static func _ok(k: Kalip, m: Vector3, boy: float) -> void:
	k.kutu(m, Vector3(boy * 1.5, boy, 0.07), SARI, 0.02)
	var z := 0.045
	k.dortgen(m + Vector3(-0.07, boy * 0.36, z), m + Vector3(0.07, boy * 0.36, z), m + Vector3(0.07, -0.02, z), m + Vector3(-0.07, -0.02, z), SIYAH, Vector3(0, 0, 1))
	k.ucgen(m + Vector3(-0.19, 0.0, z), m + Vector3(0.19, 0.0, z), m + Vector3(0, -boy * 0.38, z), SIYAH, Vector3(0, 0, 1))

class_name HatModeli
extends RefCounted
## Shredder hatti: besleme vinci, shredder, konveyor, metal ayirici. Her makinenin orijini yerdeki
## orta noktasidir; hat +Z yonunde akar.

const KOYU := Color(0.20, 0.21, 0.24)
const SIYAH := Color(0.12, 0.12, 0.13)
const CELIK := Color(0.66, 0.69, 0.72)
const SARI := Color(0.98, 0.78, 0.16)
const RENKLER: Array[Color] = [Color(0.24, 0.52, 0.46), Color(0.85, 0.42, 0.13), Color(0.22, 0.27, 0.38)]
## Seviyeye gore govdenin yarim eni ve huninin agiz yuksekligi
const YARI: Array[float] = [1.05, 1.25, 1.45]
const AGIZ: Array[float] = [3.0, 3.35, 3.8]
const BANT_BAS := Vector3(0, 0.80, 1.5)
const BANT_SON := Vector3(0, 2.30, 6.75)
const BOM_Y := 5.6


static func shredder(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk := RENKLER[seviye]
	var r := YARI[seviye]
	var agiz := AGIZ[seviye]
	var govde := agiz - 1.05
	# Ayaklar ve govde
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.kutu(Vector3(x * (r - 0.12), 0.35, z * (r - 0.12)), Vector3(0.30, 0.70, 0.30), KOYU, 0.03)
	k.kutu(Vector3(0, 0.55 + (govde - 0.55) * 0.5, 0), Vector3(r * 2.0, govde - 0.55, r * 2.0), renk, 0.07)
	for x: float in [-1.0, 1.0]:
		for i in 3:
			k.kutu(Vector3(x * (r + 0.02), 0.55 + (govde - 0.55) * 0.5, -r * 0.7 + i * r * 0.7), Vector3(0.10, govde - 0.60, 0.14), Kalip.acik(renk, -0.16))
		# Donen rotorlarin yataklari
		k.silindir(Vector3(x * r, govde - 0.25, 0.36), Vector3(x * (r + 0.16), govde - 0.25, 0.36), 0.24, 0.22, 12, CELIK)
		k.silindir(Vector3(x * r, govde - 0.25, -0.36), Vector3(x * (r + 0.16), govde - 0.25, -0.36), 0.24, 0.22, 12, CELIK)
	# Cikis agzi ve uyari seridi
	k.kutu(Vector3(0, 0.98, r + 0.02), Vector3(1.10, 0.62, 0.10), SIYAH)
	for i in 8:
		k.kutu(Vector3(-0.63 + i * 0.18, 1.40, r + 0.05), Vector3(0.18, 0.14, 0.06), SARI if i % 2 == 0 else SIYAH)
	# Huni: yukari dogru acilan dort sac
	var a := r * 0.86
	var b := r + 0.28
	for i in 4:
		var y := Basis(Vector3.UP, i * PI / 2.0)
		var p0 := y * Vector3(-a, govde, a)
		var p1 := y * Vector3(a, govde, a)
		var p2 := y * Vector3(b, agiz, b)
		var p3 := y * Vector3(-b, agiz, b)
		k.cift_dortgen(p0, p1, p2, p3, Kalip.acik(renk, 0.10 if i % 2 == 0 else 0.0))
		k.cubuk(p3, p2, 0.10, SARI)
		k.cubuk(y * Vector3(0, govde, a + 0.03), y * Vector3(0, agiz, b + 0.03), 0.09, Kalip.acik(renk, -0.16))
	k.kutu(Vector3(0, govde - 0.02, 0), Vector3(a * 2.0, 0.04, a * 2.0), SIYAH)
	# Motorlar: seviye arttikca cogalir
	for i in seviye + 1:
		var m := Vector3(-r - 0.62, 0, -r * 0.62 + i * 0.95)
		k.kutu(m + Vector3(0, 0.22, 0), Vector3(0.80, 0.44, 0.70), KOYU, 0.04)
		k.silindir(m + Vector3(0, 0.80, -0.38), m + Vector3(0, 0.80, 0.38), 0.34, 0.34, 12, CELIK if seviye < 2 else SARI, KOYU)
		for j in 4:
			k.silindir(m + Vector3(0, 0.80, -0.27 + j * 0.17), m + Vector3(0, 0.80, -0.22 + j * 0.17), 0.37, 0.37, 12, KOYU)
		k.kutu(m + Vector3(0.34, 1.05, 0), Vector3(0.30, 0.50, 0.40), SARI, 0.03)
	# Bakim merdiveni ve platform
	var m := r + 0.45
	k.kutu(Vector3(m, govde - 0.55, -0.1), Vector3(0.80, 0.07, r * 1.7), CELIK)
	for z: float in [-r * 0.9, r * 0.7]:
		k.cubuk(Vector3(m + 0.36, 0, z), Vector3(m + 0.36, govde + 0.35, z), 0.07, SARI)
	k.cubuk(Vector3(m + 0.36, govde + 0.32, -r * 0.9), Vector3(m + 0.36, govde + 0.32, r * 0.7), 0.06, SARI)
	k.cubuk(Vector3(m + 0.36, govde - 0.10, -r * 0.9), Vector3(m + 0.36, govde - 0.10, r * 0.7), 0.05, SARI)
	for i in 6:
		k.kutu(Vector3(m, (govde - 0.55) * (i + 0.5) / 6.0, r * 0.82 + 0.62 - i * 0.10), Vector3(0.62, 0.05, 0.16), CELIK)
	# Egzoz
	if seviye >= 1:
		k.silindir(Vector3(-r + 0.2, govde, -r - 0.14), Vector3(-r + 0.2, agiz + 0.7, -r - 0.14), 0.10, 0.10, 8, CELIK, SIYAH)
	if seviye >= 2:
		k.silindir(Vector3(r - 0.2, govde, -r - 0.14), Vector3(r - 0.2, agiz + 0.7, -r - 0.14), 0.10, 0.10, 8, CELIK, SIYAH)
		k.kutu(Vector3(0, 1.72, r + 0.05), Vector3(1.7, 0.30, 0.05), SARI, 0.02)
	return k


static func rotor_y(seviye: int) -> float:
	return AGIZ[seviye] - 1.05 + 0.10


## Disli rotor: X ekseninde doner.
static func rotor(seviye: int) -> Kalip:
	var k := Kalip.new()
	var r := YARI[seviye] * 0.84
	k.silindir(Vector3(-r, 0, 0), Vector3(r, 0, 0), 0.17, 0.17, 8, KOYU)
	var n := 6 + seviye
	for i in n:
		var x := lerpf(-r + 0.10, r - 0.10, i / (n - 1.0))
		for j in 3:
			var y := Basis(Vector3.RIGHT, j * TAU / 3.0 + i * 0.7)
			k.kutu(Vector3(x, 0, 0) + y * Vector3(0, 0.26, 0), Vector3(0.12, 0.26, 0.20), CELIK, 0.0, y)
	return k


## Bant, shredder cikisindan ayiriciya tirmanir (shredderin uzayinda).
static func konveyor(ayirici: int) -> Kalip:
	var k := Kalip.new()
	var yon := (BANT_SON - BANT_BAS).normalized()
	var ust := yon.cross(Vector3.RIGHT).normalized()
	if ust.y < 0.0:
		ust = -ust
	var orta := (BANT_BAS + BANT_SON) * 0.5
	var boy := BANT_BAS.distance_to(BANT_SON)
	var b := Basis(Vector3.RIGHT, ust, Vector3.RIGHT.cross(ust))
	k.kutu(orta - ust * 0.08, Vector3(0.96, 0.10, boy), Color(0.17, 0.17, 0.19), 0.0, b)
	for i in 14:
		k.kutu(BANT_BAS.lerp(BANT_SON, (i + 0.5) / 14.0) - ust * 0.02, Vector3(0.94, 0.03, 0.07), Color(0.27, 0.27, 0.30), 0.0, b)
	var renk: Color = [Color(0.92, 0.74, 0.20), Color(0.30, 0.55, 0.80), Color(0.86, 0.36, 0.16)][ayirici]
	for s: float in [-1.0, 1.0]:
		k.kutu(orta + Vector3(s * 0.54, 0, 0) - ust * 0.04, Vector3(0.10, 0.26, boy + 0.1), renk, 0.0, b)
		for t: float in [0.30, 0.66, 0.97]:
			var p := BANT_BAS.lerp(BANT_SON, t)
			k.cubuk(Vector3(s * 0.54, 0, p.z), Vector3(s * 0.54, p.y - 0.1, p.z), 0.10, KOYU)
	return k


## Ayirici: tamburun cevresindeki govde ve kasalara inen uc oluk. Orijin: Yerler.AYIRICI
static func ayirici(seviye: int, kasa: Array[Vector3]) -> Kalip:
	var k := Kalip.new()
	var renk: Color = [Color(0.92, 0.74, 0.20), Color(0.30, 0.55, 0.80), Color(0.86, 0.36, 0.16)][seviye]
	for s: float in [-1.0, 1.0]:
		k.kutu(Vector3(s * 0.74, 1.45, 0), Vector3(0.12, 2.9, 0.16), KOYU, 0.02)
		k.kutu(Vector3(s * 0.74, 2.40, 0.1), Vector3(0.10, 1.1, 1.0), renk, 0.03)
	k.kutu(Vector3(0, 2.92, 0.1), Vector3(1.6, 0.12, 1.1), renk, 0.03)
	if seviye == 0:
		# Elle elenen basit elek
		k.kutu(Vector3(0, 2.0, 0.45), Vector3(1.4, 0.06, 0.8), CELIK, 0.0, Basis(Vector3.RIGHT, 0.4))
	if seviye == 2:
		k.kutu(Vector3(0, 3.18, 0.1), Vector3(0.9, 0.40, 0.7), SIYAH, 0.04)
		for i in 3:
			k.silindir(Vector3(-0.28 + i * 0.28, 3.38, 0.1), Vector3(-0.28 + i * 0.28, 3.52, 0.1), 0.07, 0.07, 8, [Color(0.95, 0.3, 0.2), SARI, Color(0.4, 0.85, 0.4)][i])
	for i in 3:
		var son := kasa[i] - Yerler.AYIRICI + Vector3(0, 2.05, 0)
		var bas := Vector3([0.45, 0.0, -0.45][i], 2.12 + 0.22, 0.5)
		son = bas.lerp(son, 0.80)
		var yan := (son - bas).cross(Vector3.UP).normalized() * 0.24
		k.cift_dortgen(bas - yan, bas + yan, son + yan, son - yan, CELIK)
		for s: float in [-1.0, 1.0]:
			k.cubuk(bas + yan * s + Vector3(0, 0.08, 0), son + yan * s + Vector3(0, 0.08, 0), 0.09, renk)
	return k


static func tambur(seviye: int) -> Kalip:
	var k := Kalip.new()
	k.silindir(Vector3(-0.66, 0, 0), Vector3(0.66, 0, 0), 0.30, 0.30, 14, CELIK if seviye == 0 else Color(0.80, 0.18, 0.14), KOYU)
	for i in 7:
		var y := Basis(Vector3.RIGHT, i * TAU / 7.0)
		k.kutu(y * Vector3(0, 0.30, 0), Vector3(1.28, 0.05, 0.07), KOYU if seviye == 0 else CELIK, 0.0, y)
	return k


## Vincin yerde duran kulesi
static func kule(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk: Color = [Color(0.95, 0.62, 0.12), Color(0.90, 0.30, 0.16), Color(0.24, 0.32, 0.46)][seviye]
	k.kutu(Vector3(0, 0.16, 0), Vector3(1.7, 0.32, 1.7), Color(0.55, 0.54, 0.52), 0.05)
	var r := 0.26 + seviye * 0.05
	for x: float in [-r, r]:
		for z: float in [-r, r]:
			k.cubuk(Vector3(x, 0.3, z), Vector3(x, BOM_Y - 0.4, z), 0.11, renk)
	for i in 5:
		var y0 := 0.4 + i * 0.95
		var c := [Vector3(-r, 0, r), Vector3(r, 0, r), Vector3(r, 0, -r), Vector3(-r, 0, -r)]
		for j in 4:
			k.cubuk(c[j] + Vector3(0, y0, 0), c[(j + 1) % 4] + Vector3(0, y0 + 0.95, 0), 0.06, Kalip.acik(renk, -0.12))
	k.silindir(Vector3(0, BOM_Y - 0.42, 0), Vector3(0, BOM_Y - 0.22, 0), 0.48, 0.48, 14, KOYU)
	return k


## Donen ust kisim: kabin, bom, karsi agirlik. Bom +Z yonune uzanir, orijin kule ustunde.
static func bom(seviye: int) -> Kalip:
	var k := Kalip.new()
	var renk: Color = [Color(0.95, 0.62, 0.12), Color(0.90, 0.30, 0.16), Color(0.24, 0.32, 0.46)][seviye]
	k.kutu(Vector3(0.52, 0.02, 0.15), Vector3(0.66, 0.86, 0.86), renk, 0.05)
	k.kutu(Vector3(0.52, 0.10, 0.59), Vector3(0.54, 0.52, 0.03), Color(0.55, 0.76, 0.85))
	k.kutu(Vector3(0.86, 0.10, 0.22), Vector3(0.03, 0.52, 0.56), Color(0.55, 0.76, 0.85))
	for x: float in [-0.17, 0.17]:
		k.cubuk(Vector3(x, 0.05, -1.7), Vector3(x, 0.05, 6.0), 0.10, renk)
	k.cubuk(Vector3(0, 0.44, -0.4), Vector3(0, 0.44, 5.7), 0.09, renk)
	for i in 12:
		var z := -0.4 + i * 0.5
		k.cubuk(Vector3(-0.17 if i % 2 == 0 else 0.17, 0.05, z), Vector3(0, 0.44, z + 0.5), 0.05, Kalip.acik(renk, -0.12))
	k.kutu(Vector3(0, 0.0, -1.6), Vector3(0.9, 0.62, 0.62), KOYU if seviye < 2 else SARI, 0.05)
	k.cubuk(Vector3(0, 0.0, 0), Vector3(0, 1.15, 0), 0.12, renk)
	k.cubuk(Vector3(0, 1.12, 0), Vector3(0, 0.44, 4.6), 0.045, SIYAH)
	k.cubuk(Vector3(0, 1.12, 0), Vector3(0, 0.25, -1.5), 0.045, SIYAH)
	return k


## Kancanin ucundaki tutucu: ahtapot kepce ya da miknatis. Orijin halatin ucu, asagi uzanir.
static func tutucu(seviye: int) -> Kalip:
	var k := Kalip.new()
	if seviye == 0:
		k.silindir(Vector3(0, -0.34, 0), Vector3(0, 0, 0), 0.26, 0.16, 8, KOYU)
		for i in 6:
			var y := Basis(Vector3.UP, i * TAU / 6.0)
			k.cubuk(y * Vector3(0.20, -0.22, 0), y * Vector3(0.66, -0.36, 0), 0.10, SARI)
			k.cubuk(y * Vector3(0.66, -0.36, 0), y * Vector3(0.72, -0.72, 0), 0.10, SARI)
			k.cubuk(y * Vector3(0.72, -0.72, 0), y * Vector3(0.52, -0.95, 0), 0.07, CELIK)
		return k
	var r := 0.56 if seviye == 1 else 0.76
	for i in 3:
		var y := Basis(Vector3.UP, i * TAU / 3.0)
		k.cubuk(Vector3.ZERO, y * Vector3(r * 0.7, -0.34, 0), 0.05, SIYAH)
	k.silindir(Vector3(0, -0.56, 0), Vector3(0, -0.32, 0), r, r * 0.88, 16, Color(0.80, 0.16, 0.13), CELIK)
	k.silindir(Vector3(0, -0.62, 0), Vector3(0, -0.56, 0), r * 0.92, r * 0.98, 16, CELIK)
	return k


static func satis_masasi() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.78, 0), Vector3(1.2, 0.07, 0.6), SahaModeli.AHSAP, 0.02)
	for x: float in [-0.52, 0.52]:
		k.kutu(Vector3(x, 0.38, 0), Vector3(0.08, 0.76, 0.5), Kalip.acik(SahaModeli.AHSAP, -0.15))
	k.kutu(Vector3(-0.3, 0.90, 0), Vector3(0.30, 0.18, 0.24), KOYU, 0.03)
	k.kutu(Vector3(0.22, 0.83, 0.02), Vector3(0.36, 0.03, 0.28), Color(0.95, 0.94, 0.88))
	k.silindir(Vector3(-0.75, 0, -0.35), Vector3(-0.75, 2.35, -0.35), 0.035, 0.035, 6, CELIK)
	for i in 8:
		var a := Vector3(-0.75, 2.45, -0.35)
		var b := a + Vector3(cos(i * TAU / 8.0), 0, sin(i * TAU / 8.0)) * 1.05 + Vector3(0, -0.38, 0)
		var c := a + Vector3(cos((i + 1) * TAU / 8.0), 0, sin((i + 1) * TAU / 8.0)) * 1.05 + Vector3(0, -0.38, 0)
		k.ucgen(a, b, c, Color(0.90, 0.36, 0.20) if i % 2 == 0 else Color(0.96, 0.94, 0.88), Vector3.UP)
		k.ucgen(a, b, c, Color(0.60, 0.26, 0.16), Vector3.DOWN)
	return k

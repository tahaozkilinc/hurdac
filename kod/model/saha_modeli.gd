class_name SahaModeli
extends RefCounted
## Arsa, yol, cit, baraka ve cevre susleri. Hepsi tek mesh: tek cizim cagrisi.

const BETON := Color(0.62, 0.61, 0.58)
const ASFALT := Color(0.30, 0.31, 0.34)
const AHSAP := Color(0.52, 0.38, 0.25)
const SAC_RENKLERI: Array[Color] = [Color(0.33, 0.46, 0.52), Color(0.55, 0.36, 0.26), Color(0.42, 0.50, 0.42), Color(0.60, 0.58, 0.53), Color(0.48, 0.33, 0.28), Color(0.36, 0.42, 0.50)]


## Zemin renkleri sehre gore degisir.
static var toprak := Color(0.62, 0.52, 0.40)
static var cim := Color(0.47, 0.56, 0.33)
## Sol citin x uzakligi; arsa buyuyunce artar.
static var _sol := Yerler.SAHA_X


static func sehre_gore(sehir: int) -> void:
	var s: Dictionary = Veri.gorevler()["sehir"]
	cim = Color.html(s["cim"][sehir % s["cim"].size()])
	toprak = Color.html(s["toprak"][sehir % s["toprak"].size()])


static func kur(genis: bool = false) -> Node3D:
	_sol = Yerler.SAHA_GENIS if genis else Yerler.SAHA_X
	var kok := Node3D.new()
	kok.name = "Saha"
	kok.add_child(_zemin().dugum())
	kok.add_child(_yapilar().dugum())
	var yazi := Label3D.new()
	yazi.text = "HURDA USTASI"
	yazi.font = load("res://fontlar/Baloo2-800.ttf")
	yazi.font_size = 150
	yazi.pixel_size = 0.0043
	yazi.outline_size = 0
	yazi.modulate = Color(0.16, 0.13, 0.10)
	yazi.position = Vector3(-3.6, 3.62, -10.02)
	kok.add_child(yazi)
	return kok


static func _zemin() -> Kalip:
	var k := Kalip.new()
	var zar := RandomNumberGenerator.new()
	zar.seed = 11
	k.dortgen(Vector3(-60, -0.03, -60), Vector3(60, -0.03, -60), Vector3(60, -0.03, 60), Vector3(-60, -0.03, 60), cim, Vector3.UP)
	_yer(k, -_sol - 0.6, Yerler.SAHA_X + 0.6, Yerler.SAHA_ARKA - 0.6, 10.2, 0.0, toprak)
	# Yol, kaldirim, seritler
	_yer(k, -60, 60, 10.2, 15.4, 0.002, ASFALT)
	k.kutu(Vector3(-32.0, 0.05, 9.95), Vector3(56.0, 0.12, 0.5), BETON)
	k.kutu(Vector3(6.0, 0.05, 9.95), Vector3(4.0, 0.12, 0.5), BETON)
	k.kutu(Vector3(35.9, 0.05, 9.95), Vector3(48.0, 0.12, 0.5), BETON)
	# Cekicinin park cebi
	_yer(k, 8.3, 11.6, 0.2, 10.2, 0.004, Kalip.acik(ASFALT, 0.10))
	for x: float in [8.42, 11.48]:
		_yer(k, x - 0.05, x + 0.05, 0.4, 9.4, 0.008, Color(0.90, 0.78, 0.30))
	k.kutu(Vector3(9.95, 0.08, 0.7), Vector3(2.4, 0.16, 0.22), Color(0.85, 0.65, 0.15), 0.03)
	k.kutu(Vector3(0, 0.05, 15.65), Vector3(120, 0.12, 0.5), BETON)
	for i in 21:
		_yer(k, -31.0 + i * 3.0, -29.4 + i * 3.0, 12.72, 12.88, 0.006, Color(0.86, 0.84, 0.76))
	# Beton platformlar
	_yer(k, -2.5, 2.5, -3.2, 3.3, 0.012, BETON)
	_yer(k, -3.0, 3.0, -12.0, -5.3, 0.012, Kalip.acik(BETON, -0.06))
	_yer(k, -7.0, -3.0, -10.4, -6.6, 0.010, Kalip.acik(BETON, -0.10))
	_yer(k, -7.2, -5.1, -4.4, 4.8, 0.010, Kalip.acik(BETON, -0.03))
	_yer(k, 3.2, 7.4, 4.0, 5.9, 0.010, Kalip.acik(BETON, -0.05))
	if _sol > Yerler.SAHA_X:
		# Shredder hatti: makine tabani, bant alti ve kasa yeri
		_yer(k, -15.9, -8.2, -11.0, -6.2, 0.012, Kalip.acik(BETON, -0.06))
		_yer(k, -14.8, -12.4, -6.2, -0.6, 0.011, Kalip.acik(BETON, -0.10))
		_yer(k, -17.0, -10.2, -0.6, 3.0, 0.010, Kalip.acik(BETON, -0.03))
		for i in 18:
			_leke(k, Vector2(zar.randf_range(-17.2, -8.4), zar.randf_range(-12.4, 9.0)), zar.randf_range(0.3, 1.1), 0.004 + i * 0.0001, Kalip.acik(toprak, zar.randf_range(-0.16, 0.10)), zar)
	for i in 5:
		_yer(k, -2.5, 2.5, -2.02 + i * 1.3, -1.99 + i * 1.3, 0.014, Kalip.acik(BETON, -0.22))
	for i in 26:
		var c := Vector2(zar.randf_range(-24, 24), zar.randf_range(-30, 30))
		if absf(c.x) > 10.5 or c.y < -16.0 or c.y > 19.0:
			_leke(k, c, zar.randf_range(1.0, 2.6), -0.025 + i * 0.0003, Kalip.acik(cim, zar.randf_range(-0.08, 0.08)), zar)
	# Toprak tonlari, yag lekeleri, tekerlek izleri
	for i in 46:
		var m := Vector2(zar.randf_range(-7.4, 7.4), zar.randf_range(-12.6, 9.6))
		_leke(k, m, zar.randf_range(0.25, 1.1), 0.004 + i * 0.0001, Kalip.acik(toprak, zar.randf_range(-0.16, 0.10)), zar)
	for i in 9:
		_leke(k, Vector2(zar.randf_range(-2.0, 2.0), zar.randf_range(-3.0, 3.0)), zar.randf_range(0.12, 0.42), 0.016 + i * 0.0002, Color(0.36, 0.34, 0.33), zar)
	for i in 5:
		_leke(k, Vector2(zar.randf_range(3.0, 6.8), zar.randf_range(-4, 6)), zar.randf_range(0.2, 0.5), 0.010 + i * 0.0002, Color(0.34, 0.29, 0.25), zar)
	for s: float in [-0.85, 0.85]:
		for i in 9:
			_yer(k, s - 0.13, s + 0.13, 3.5 + i * 0.75, 4.05 + i * 0.75, 0.011, Kalip.acik(toprak, -0.17))
	# Raylar
	for s: float in [-0.62, 0.62]:
		k.kutu(Vector3(s, 0.05, -4.3), Vector3(0.09, 0.10, 14.0), Color(0.45, 0.42, 0.40))
	for i in 20:
		k.kutu(Vector3(0, 0.022, 2.4 - i * 0.70), Vector3(1.75, 0.04, 0.20), Kalip.acik(AHSAP, -0.25))
	# Cakil ve ot
	for i in 70:
		var p := Vector3(zar.randf_range(-7.4, 7.4), 0.02, zar.randf_range(-12.6, 9.5))
		if absf(p.x) < 2.8 and p.z < 9.0:
			continue
		var b := zar.randf_range(0.04, 0.12)
		k.kutu(p, Vector3(b, b * 0.7, b), Kalip.acik(Color(0.52, 0.48, 0.43), zar.randf_range(-0.2, 0.15)), 0.0, Basis(Vector3.UP, zar.randf() * TAU))
	for i in 150:
		var p := Vector3(zar.randf_range(-22, 22), -0.02, zar.randf_range(-26, 26))
		if absf(p.x) < Yerler.SAHA_X + 0.8 and p.z > Yerler.SAHA_ARKA - 1.0 and p.z < 10.0:
			if absf(p.x) < Yerler.SAHA_X - 0.7:
				continue
		if p.z > 9.4 and p.z < 16.2:
			continue
		if p.x < 0.0 and p.x > -_sol + 0.4 and p.z > Yerler.SAHA_ARKA and p.z < 9.4:
			continue
		if p.x > 8.0 and p.x < 12.0 and p.z > 0.0 and p.z < 10.4:
			continue
		if p.x > Yerler.SUBE.x - Yerler.SUBE_YARI.x - 0.5 and p.z > -9.0 and p.z < 9.4:
			continue
		_ot(k, p, zar)
	return k


static func _yer(k: Kalip, x0: float, x1: float, z0: float, z1: float, y: float, renk: Color) -> void:
	k.dortgen(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), renk, Vector3.UP)


static func _leke(k: Kalip, m: Vector2, r: float, y: float, renk: Color, zar: RandomNumberGenerator) -> void:
	var n := 8
	var kenar: Array[Vector3] = []
	for i in n:
		var a := TAU * i / n
		var q := r * zar.randf_range(0.7, 1.15)
		kenar.append(Vector3(m.x + cos(a) * q, y, m.y + sin(a) * q * 0.8))
	for i in n:
		k.ucgen(Vector3(m.x, y, m.y), kenar[i], kenar[(i + 1) % n], renk, Vector3.UP)


static func _ot(k: Kalip, p: Vector3, zar: RandomNumberGenerator) -> void:
	for i in 3:
		var a := zar.randf() * TAU
		var d := Vector3(cos(a), 0, sin(a)) * 0.06
		var tepe := p + Vector3(zar.randf_range(-0.12, 0.12), zar.randf_range(0.18, 0.38), zar.randf_range(-0.12, 0.12))
		var renk := Color(0.40, 0.52, 0.26).lerp(Color(0.66, 0.62, 0.32), zar.randf())
		k.ucgen(p - d, p + d, tepe, renk, Vector3(0, 0.2, 1))
		k.ucgen(p - d, p + d, tepe, renk, Vector3(0, 0.2, -1))


static func _yapilar() -> Kalip:
	var k := Kalip.new()
	var zar := RandomNumberGenerator.new()
	zar.seed = 5
	var x := Yerler.SAHA_X
	# Arka ve sol cit: oluklu sac paneller
	_sac_cit(k, Vector3(-_sol, 0, Yerler.SAHA_ARKA), Vector3(x, 0, Yerler.SAHA_ARKA), 2.3, zar)
	_sac_cit(k, Vector3(-_sol, 0, Yerler.SAHA_ON), Vector3(-_sol, 0, Yerler.SAHA_ARKA), 2.3, zar)
	# Sag ve on cit alcak tutulur ki sahayi kapatmasin
	_tel_cit(k, Vector3(x, 0, Yerler.SAHA_ARKA), Vector3(x, 0, Yerler.SAHA_ON))
	_tel_cit(k, Vector3(x, 0, Yerler.SAHA_ON), Vector3(3.5, 0, Yerler.SAHA_ON))
	_tel_cit(k, Vector3(-3.7, 0, Yerler.SAHA_ON), Vector3(-_sol, 0, Yerler.SAHA_ON))
	for s: float in [-3.6, 3.5]:
		k.kutu(Vector3(s, 0.75, Yerler.SAHA_ON), Vector3(0.28, 1.5, 0.28), Color(0.85, 0.65, 0.15), 0.04)
		for i in 3:
			k.kutu(Vector3(s, 0.35 + i * 0.42, Yerler.SAHA_ON), Vector3(0.30, 0.16, 0.30), Color(0.15, 0.15, 0.16))
	_baraka(k, Vector3(-3.6, 0, -11.4))
	# Lastik yiginlari
	for t: Vector3 in [Vector3(6.6, 0, -4.4), Vector3(6.5, 0, -5.3), Vector3(5.8, 0, -4.9), Vector3(-3.7, 0, 5.4)]:
		var kat := 2 + zar.randi() % 4
		for i in kat:
			_lastik(k, t + Vector3(zar.randf_range(-0.05, 0.05), i * 0.22, zar.randf_range(-0.05, 0.05)))
	# Hurda yigini (sag arka)
	for i in 34:
		var a := zar.randf() * TAU
		var r := pow(zar.randf(), 0.7) * 2.0
		var h := maxf(0.05, (2.0 - r) * 0.55 * zar.randf_range(0.5, 1.1))
		var renk: Color = [Color(0.45, 0.29, 0.20), Color(0.50, 0.47, 0.44), Color(0.37, 0.24, 0.18), Color(0.58, 0.36, 0.22), Color(0.36, 0.40, 0.44), Color(0.66, 0.28, 0.20), Color(0.30, 0.42, 0.52)][zar.randi() % 7]
		var yon := Basis.from_euler(Vector3(zar.randf_range(-0.7, 0.7), zar.randf() * TAU, zar.randf_range(-0.7, 0.7)))
		var m := Vector3(5.2 + cos(a) * r, h, -10.2 + sin(a) * r)
		if i % 4 == 0:
			k.silindir(m - yon.x * zar.randf_range(0.5, 1.0), m + yon.x * zar.randf_range(0.4, 1.0), 0.07, 0.07, 7, renk)
		else:
			k.kutu(m, Vector3(zar.randf_range(0.4, 1.2), zar.randf_range(0.06, 0.4), zar.randf_range(0.3, 0.9)), renk, 0.0, yon)
	k.kutu(Vector3(5.2, 0.4, -10.2), Vector3(2.0, 0.8, 1.8), Color(0.34, 0.24, 0.19), 0.3)
	# Ahsap paletler
	for i in 4:
		k.kutu(Vector3(-4.6, 0.08 + i * 0.16, 7.8), Vector3(1.2, 0.05, 1.0), Kalip.acik(AHSAP, 0.12))
		for s: float in [-0.5, 0.0, 0.5]:
			k.kutu(Vector3(-4.6 + s, 0.02 + i * 0.16, 7.8), Vector3(0.10, 0.08, 1.0), AHSAP)
	# Aydinlatma diregi
	k.silindir(Vector3(7.0, 0, -6.4), Vector3(7.0, 5.2, -6.4), 0.09, 0.06, 7, Color(0.42, 0.44, 0.45))
	k.cubuk(Vector3(7.0, 5.1, -6.4), Vector3(6.0, 5.3, -6.4), 0.08, Color(0.42, 0.44, 0.45))
	k.kutu(Vector3(5.85, 5.26, -6.4), Vector3(0.55, 0.12, 0.28), Color(0.95, 0.90, 0.70), 0.03)
	# Agaclar
	for t: Vector3 in [Vector3(-10.5, 0, -8), Vector3(-11.5, 0, -1.5), Vector3(-10.2, 0, 5.5), Vector3(-7, 0, -16.5), Vector3(-1, 0, -17.5), Vector3(5, 0, -16.2), Vector3(10.5, 0, -12.5), Vector3(11.5, 0, -4), Vector3(13.4, 0, 5), Vector3(-9, 0, 19), Vector3(-2, 0, 20.5), Vector3(5, 0, 19), Vector3(12, 0, 20), Vector3(16, 0, -12.6), Vector3(-16, 0, -12), Vector3(2, 0, -22), Vector3(-9, 0, -22), Vector3(12, 0, -20)]:
		if t.x > -_sol - 1.2 and t.x < 0.0 and t.z > Yerler.SAHA_ARKA - 1.0 and t.z < 10.0:
			continue
		_agac(k, t, zar)
	return k


static func _sac_cit(k: Kalip, a: Vector3, b: Vector3, yukseklik: float, zar: RandomNumberGenerator) -> void:
	var boy := a.distance_to(b)
	var yon := (b - a) / boy
	var dik := Vector3(-yon.z, 0, yon.x)
	var adet := int(boy / 1.5)
	var en := boy / adet
	for i in adet:
		var renk := SAC_RENKLERI[zar.randi() % SAC_RENKLERI.size()]
		var h := yukseklik + zar.randf_range(-0.18, 0.18)
		var bas := a + yon * en * i
		var oluk := 6
		for j in oluk:
			var u0 := bas + yon * en * (float(j) / oluk) + dik * (0.05 if j % 2 == 0 else -0.03)
			var u1 := bas + yon * en * (float(j + 1) / oluk) + dik * (-0.03 if j % 2 == 0 else 0.05)
			k.cift_dortgen(u0 + Vector3(0, 0.05, 0), u1 + Vector3(0, 0.05, 0), u1 + Vector3(0, h, 0), u0 + Vector3(0, h, 0), renk if j % 2 == 0 else Kalip.acik(renk, -0.12))
		k.kutu(bas + Vector3(0, yukseklik * 0.5 + 0.1, 0) - dik * 0.10, Vector3(0.12, yukseklik + 0.2, 0.12), AHSAP)


static func _tel_cit(k: Kalip, a: Vector3, b: Vector3) -> void:
	var boy := a.distance_to(b)
	var adet := maxi(1, int(boy / 1.9))
	var renk := Color(0.55, 0.57, 0.56)
	for i in adet + 1:
		var p := a.lerp(b, float(i) / adet)
		k.kutu(p + Vector3(0, 0.5, 0), Vector3(0.09, 1.0, 0.09), Kalip.acik(renk, -0.2))
	for h: float in [0.35, 0.65, 0.95]:
		k.cubuk(a + Vector3(0, h, 0), b + Vector3(0, h, 0), 0.035, renk)


static func _baraka(k: Kalip, m: Vector3) -> void:
	var govde := Color(0.80, 0.55, 0.22)
	k.kutu(m + Vector3(0, 1.30, 0), Vector3(4.6, 2.3, 2.3), govde, 0.05)
	for i in 12:
		k.kutu(m + Vector3(-2.1 + i * 0.382, 1.30, 1.16), Vector3(0.10, 2.1, 0.04), Kalip.acik(govde, -0.14))
	k.kutu(m + Vector3(0, 2.52, 0.12), Vector3(4.9, 0.12, 2.8), Color(0.38, 0.32, 0.30), 0.03)
	# Kapi, pencere, basamak
	k.kutu(m + Vector3(1.35, 1.12, 1.18), Vector3(0.95, 1.90, 0.08), Color(0.32, 0.38, 0.44), 0.02)
	k.kutu(m + Vector3(1.68, 1.10, 1.24), Vector3(0.08, 0.08, 0.06), Color(0.9, 0.8, 0.4))
	k.kutu(m + Vector3(-0.75, 1.50, 1.18), Vector3(1.9, 0.90, 0.08), Color(0.92, 0.90, 0.84), 0.02)
	k.kutu(m + Vector3(-0.75, 1.50, 1.215), Vector3(1.7, 0.72, 0.04), Color(0.48, 0.66, 0.72))
	k.kutu(m + Vector3(-0.75, 1.50, 1.24), Vector3(0.06, 0.72, 0.03), Color(0.92, 0.90, 0.84))
	k.kutu(m + Vector3(1.35, 0.08, 1.45), Vector3(1.2, 0.16, 0.6), BETON, 0.02)
	# Tabela
	k.kutu(m + Vector3(0, 3.52, 1.26), Vector3(4.7, 1.15, 0.12), Color(0.98, 0.76, 0.20), 0.05)
	k.kutu(m + Vector3(0, 3.52, 1.20), Vector3(4.9, 1.35, 0.10), Color(0.16, 0.15, 0.16), 0.05)
	for s: float in [-1.7, 1.7]:
		k.kutu(m + Vector3(s, 2.8, 1.12), Vector3(0.10, 0.6, 0.10), Color(0.3, 0.3, 0.3))


static func _lastik(k: Kalip, m: Vector3) -> void:
	k.silindir(m + Vector3(0, 0.0, 0), m + Vector3(0, 0.05, 0), 0.30, 0.35, 12, AracModeli.LASTIK)
	k.silindir(m + Vector3(0, 0.05, 0), m + Vector3(0, 0.16, 0), 0.35, 0.35, 12, AracModeli.LASTIK)
	k.silindir(m + Vector3(0, 0.16, 0), m + Vector3(0, 0.21, 0), 0.35, 0.30, 12, Kalip.acik(AracModeli.LASTIK, 0.08), Color(0.07, 0.07, 0.07))


static func _agac(k: Kalip, m: Vector3, zar: RandomNumberGenerator) -> void:
	var b := zar.randf_range(0.85, 1.35)
	var renk := Color(0.33, 0.50, 0.28).lerp(Color(0.52, 0.58, 0.27), zar.randf())
	k.silindir(m, m + Vector3(0, 1.3 * b, 0), 0.17 * b, 0.11 * b, 6, AHSAP)
	k.silindir(m + Vector3(0, 0.9 * b, 0), m + Vector3(0, 1.8 * b, 0), 0.75 * b, 1.15 * b, 7, Kalip.acik(renk, -0.12))
	k.silindir(m + Vector3(0, 1.8 * b, 0), m + Vector3(0, 2.7 * b, 0), 1.15 * b, 0.75 * b, 7, renk)
	k.silindir(m + Vector3(0, 2.7 * b, 0), m + Vector3(0, 3.3 * b, 0), 0.75 * b, 0.12, 7, Kalip.acik(renk, 0.10))

class_name FirinModeli
extends RefCounted
## Metal ocagi, kulce kalibi ve ikinci hurdalik. Ocakta kazan yana (+X) devrilip kaliba doker.

const TUGLA := Color(0.62, 0.34, 0.25)
const KOYU := Color(0.20, 0.21, 0.24)
const CELIK := Color(0.62, 0.65, 0.68)
const SARI := Color(0.98, 0.78, 0.16)
const KAZAN_Y: Array[float] = [1.55, 1.75]
const KAZAN_R: Array[float] = [0.78, 1.0]
const KALIP := Vector3(1.62, 0.52, 0)
const ISTIF := Vector3(4.0, 0, 0)


static func ocak(s: int) -> Kalip:
	var k := Kalip.new()
	var y := KAZAN_Y[s]
	var r := KAZAN_R[s]
	k.kutu(Vector3(0.2, 0.10, 0), Vector3(4.4, 0.20, 3.0), Color(0.55, 0.54, 0.52), 0.04)
	for z: float in [-1.0, 1.0]:
		k.kutu(Vector3(0, y * 0.5, z * (r + 0.28)), Vector3(0.62, y + 0.3, 0.26), KOYU if s > 0 else TUGLA, 0.04)
		k.silindir(Vector3(0, y, z * (r + 0.10)), Vector3(0, y, z * (r + 0.52)), 0.20, 0.20, 10, SARI)
	# Baca ve davlumbaz
	k.kutu(Vector3(-1.55, 1.3, 0), Vector3(0.8, 2.3, 1.1), TUGLA, 0.05)
	for i in 5:
		k.kutu(Vector3(-1.55, 0.45 + i * 0.44, 0), Vector3(0.84, 0.05, 1.14), Kalip.acik(TUGLA, -0.18))
	k.silindir(Vector3(-1.55, 2.4, 0), Vector3(-1.55, 4.6 + s * 0.8, 0), 0.36, 0.26, 10, CELIK if s > 0 else TUGLA)
	k.silindir(Vector3(-1.55, 4.5 + s * 0.8, 0), Vector3(-1.55, 4.75 + s * 0.8, 0), 0.34, 0.34, 10, KOYU)
	if s > 0:
		# Trafo ve elektrot kolu
		k.kutu(Vector3(-0.2, 0.75, -2.05), Vector3(1.6, 1.1, 0.7), Color(0.24, 0.42, 0.52), 0.05)
		for i in 5:
			k.kutu(Vector3(-0.8 + i * 0.3, 0.75, -1.68), Vector3(0.08, 0.9, 0.08), KOYU)
		k.kutu(Vector3(-0.2, 2.2, -2.0), Vector3(0.3, 3.2, 0.3), SARI, 0.03)
		k.cubuk(Vector3(-0.2, 3.7, -2.05), Vector3(0, 3.7, 0.3), 0.22, SARI)
	# Kalip masasi
	k.kutu(KALIP - Vector3(0, 0.22, 0), Vector3(0.95, 0.28, 0.70), KOYU, 0.03)
	for z: float in [-0.2, 0.2]:
		k.kutu(KALIP + Vector3(0, -0.02, z), Vector3(0.80, 0.16, 0.06), CELIK)
	for x: float in [-0.38, 0.38]:
		k.kutu(KALIP + Vector3(x, -0.02, 0), Vector3(0.06, 0.16, 0.42), CELIK)
	# Kulce paleti
	for i in 4:
		k.kutu(ISTIF + Vector3(0, 0.10, -0.48 + i * 0.32), Vector3(1.4, 0.06, 0.20), Color(0.60, 0.45, 0.30))
	for x: float in [-0.55, 0.0, 0.55]:
		k.kutu(ISTIF + Vector3(x, 0.04, 0), Vector3(0.12, 0.08, 1.2), Color(0.46, 0.34, 0.23))
	return k


## Devrilen kazan; orijini mili.
static func kazan(s: int) -> Kalip:
	var k := Kalip.new()
	var r := KAZAN_R[s]
	k.silindir(Vector3(0, -r * 1.25, 0), Vector3(0, -r * 0.7, 0), r * 0.62, r, 14, KOYU)
	k.silindir(Vector3(0, -r * 0.7, 0), Vector3(0, 0.55, 0), r, r, 14, CELIK if s > 0 else Color(0.40, 0.42, 0.46))
	for y: float in [-0.35, 0.10, 0.50]:
		k.silindir(Vector3(0, y - 0.05, 0), Vector3(0, y + 0.05, 0), r + 0.05, r + 0.05, 14, KOYU)
	k.kutu(Vector3(r + 0.10, 0.50, 0), Vector3(0.34, 0.12, 0.36), KOYU)
	return k


static func elektrotlar() -> Kalip:
	var k := Kalip.new()
	for i in 3:
		var a := TAU * i / 3.0
		var m := Vector3(cos(a) * 0.36, 0, sin(a) * 0.36)
		k.silindir(m, m + Vector3(0, 1.7, 0), 0.11, 0.11, 8, Color(0.16, 0.16, 0.18))
	k.kutu(Vector3(0, 1.45, 0), Vector3(1.1, 0.16, 1.1), CELIK, 0.03)
	return k


## Beyaz kurulur, rengini orneklerden alir.
static func kulce() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.05, 0), Vector3(0.62, 0.10, 0.28), Color(0.82, 0.82, 0.82))
	k.kutu(Vector3(0, 0.135, 0), Vector3(0.54, 0.09, 0.21), Color.WHITE, 0.02)
	return k


static func sube(s: int) -> Kalip:
	var k := Kalip.new()
	var zar := RandomNumberGenerator.new()
	zar.seed = 21
	var x := Yerler.SUBE_YARI.x
	var z := Yerler.SUBE_YARI.y
	SahaModeli._yer(k, -x - 0.4, x + 0.4, -z - 0.4, 11.0, 0.004, Kalip.acik(SahaModeli.toprak, -0.04))
	SahaModeli._yer(k, -x + 0.8, x - 0.8, -z + 0.8, -1.0, 0.010, SahaModeli.BETON)
	SahaModeli._sac_cit(k, Vector3(-x, 0, -z), Vector3(x, 0, -z), 2.1, zar)
	SahaModeli._sac_cit(k, Vector3(x, 0, -z), Vector3(x, 0, z), 1.6, zar)
	SahaModeli._tel_cit(k, Vector3(-x, 0, -z), Vector3(-x, 0, z))
	SahaModeli._tel_cit(k, Vector3(-x, 0, z), Vector3(-2.0, 0, z))
	SahaModeli._tel_cit(k, Vector3(2.0, 0, z), Vector3(x, 0, z))
	# Yazihane ve tabela
	var m := Vector3(-3.0, 0, -z + 1.6)
	var renk := Color(0.24, 0.46, 0.56)
	k.kutu(m + Vector3(0, 1.2, 0), Vector3(3.6, 2.2, 2.0), renk, 0.05)
	k.kutu(m + Vector3(0, 2.38, 0.1), Vector3(3.9, 0.12, 2.4), KOYU, 0.03)
	k.kutu(m + Vector3(1.0, 1.0, 1.02), Vector3(0.8, 1.7, 0.08), KOYU)
	k.kutu(m + Vector3(-0.6, 1.4, 1.02), Vector3(1.5, 0.8, 0.08), Color(0.55, 0.72, 0.78))
	k.kutu(m + Vector3(0, 3.1, 1.0), Vector3(3.2, 1.0, 0.12), Color(0.98, 0.76, 0.20), 0.05)
	for i: float in [-1.2, 1.2]:
		k.kutu(m + Vector3(i, 2.55, 0.9), Vector3(0.10, 0.5, 0.10), KOYU)
	# Balya istifi ve hurda yiginlari
	for i in 6 + s * 6:
		k.kutu(Vector3(1.0 + (i % 3) * 1.15, 0.36 + (i / 6) * 0.72, -z + 1.6 + (i / 3 % 2) * 1.2), Vector3(1.0, 0.68, 1.0), [Color(0.62, 0.30, 0.24), Color(0.30, 0.44, 0.58), Color(0.72, 0.58, 0.28)][zar.randi() % 3], 0.06)
	for y in 1 + s:
		var o := Vector3(3.2, 0, 1.6) if y == 0 else Vector3(-3.4, 0, 3.0)
		for i in 26:
			var a := zar.randf() * TAU
			var r := pow(zar.randf(), 0.7) * 1.7
			k.kutu(o + Vector3(cos(a) * r, maxf(0.06, (1.7 - r) * 0.5), sin(a) * r), Vector3(zar.randf_range(0.4, 1.1), zar.randf_range(0.08, 0.4), zar.randf_range(0.3, 0.8)),
				[Color(0.45, 0.29, 0.20), Color(0.50, 0.47, 0.44), Color(0.66, 0.28, 0.20), Color(0.30, 0.42, 0.52)][i % 4], 0.0, Basis.from_euler(Vector3(zar.randf_range(-0.6, 0.6), a, zar.randf_range(-0.6, 0.6))))
	if s > 0:
		# Ogutucu
		k.kutu(Vector3(-3.3, 1.2, -1.6), Vector3(2.0, 2.2, 2.0), Color(0.85, 0.42, 0.13), 0.06)
		k.kutu(Vector3(-3.3, 2.5, -1.6), Vector3(2.4, 0.4, 2.4), SARI, 0.05)
		k.cubuk(Vector3(-3.3, 0.7, -0.6), Vector3(-3.3, 2.0, 2.0), 0.5, KOYU)
	# Vinc kulesi
	k.kutu(Vector3(0.4, 0.2, 0.2), Vector3(1.4, 0.4, 1.4), KOYU, 0.05)
	k.kutu(Vector3(0.4, 1.9, 0.2), Vector3(0.45, 3.2, 0.45), SARI, 0.04)
	return k


static func sube_bomu() -> Kalip:
	var k := Kalip.new()
	k.kutu(Vector3(0, 0.3, -0.3), Vector3(1.0, 0.8, 1.2), SARI, 0.06)
	k.kutu(Vector3(0.3, 0.4, 0.35), Vector3(0.4, 0.5, 0.1), Color(0.55, 0.72, 0.78))
	k.cubuk(Vector3(0, 0.5, 0), Vector3(0, 1.7, 3.0), 0.24, SARI)
	k.cubuk(Vector3(0, 1.7, 3.0), Vector3(0, -1.0, 3.0), 0.05, KOYU)
	k.silindir(Vector3(0, -1.2, 3.0), Vector3(0, -1.0, 3.0), 0.55, 0.45, 12, KOYU)
	return k

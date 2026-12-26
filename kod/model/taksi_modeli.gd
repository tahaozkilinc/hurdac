class_name TaksiModeli
extends RefCounted
## Hurda taksi: binek govdesi, tepe levhasi, taksimetre ve damali bant.

const YUKSEKLIK := 1.46
const SIVI_YERI := AracModeli.SIVI_YERI
const SIVI_ISARET := AracModeli.SIVI_ISARET
static var YERLESIM: Dictionary = AracModeli.YERLESIM.merged({
	"levha": AracTurleri.yer(Vector3(0, 1.50, -0.30), Vector3(0, 1, 0), Vector3(0, 1.62, -0.30)),
	"taksimetre": AracTurleri.yer(Vector3(0, 0.98, 0.62), Vector3(1, 0.4, 0), Vector3(0.40, 1.02, 0.60)),
})


static func sekil(v: Vector3) -> Vector3:
	return v if v.y > 1.455 else AracModeli.sekil(v)


static func govde_kur() -> Kalip:
	var k := AracModeli.govde_kur()
	_dama(k, 0.98, 1.86, 0.80)
	_dama(k, -1.95, -1.08, 0.80)
	return k


static func parca_kur(kimlik: String) -> Kalip:
	var k: Kalip
	match kimlik:
		"levha":
			k = Kalip.new()
			k.kutu(Vector3(0, 1.485, -0.30), Vector3(0.50, 0.03, 0.18), AracModeli.SIYAH)
			k.kutu(Vector3(0, 1.58, -0.30), Vector3(0.62, 0.17, 0.16), Color(1.0, 0.93, 0.62), 0.03)
			for s: float in [-1.0, 1.0]:
				for i in 6:
					k.kutu(Vector3(-0.22 + i * 0.088, 1.58, -0.30 + s * 0.085), Vector3(0.05, 0.075, 0.01), AracModeli.SIYAH)
		"taksimetre":
			k = Kalip.new()
			k.kutu(Vector3(0, 0.975, 0.62), Vector3(0.24, 0.13, 0.13), AracModeli.SIYAH, 0.015)
			k.kutu(Vector3(0, 0.985, 0.55), Vector3(0.18, 0.06, 0.01), Color(0.95, 0.25, 0.12))
		_:
			k = AracModeli.parca_kur(kimlik)
			if kimlik.begins_with("kapi_on"):
				_dama(k, -0.15, 0.76, 0.70, 1.0 if kimlik.ends_with("sol") else -1.0)
			elif kimlik.begins_with("kapi_arka"):
				_dama(k, -0.98, -0.28, 0.70, 1.0 if kimlik.ends_with("sol") else -1.0)
	return k


## Yandaki siyah kareli bant. yan 0 ise iki taraf.
static func _dama(k: Kalip, z0: float, z1: float, y: float, yan: float = 0.0) -> void:
	var n := maxi(2, int((z1 - z0) / 0.09))
	var b := (z1 - z0) / n
	for s: float in ([-1.0, 1.0] if yan == 0.0 else [yan]):
		for i in n:
			k.kutu(Vector3(s * 0.878, y - 0.0225 + 0.045 * (i % 2), z0 + (i + 0.5) * b), Vector3(0.012, 0.045, b), AracModeli.SIYAH)

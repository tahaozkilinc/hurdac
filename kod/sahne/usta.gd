class_name Usta
extends Node3D
## Oyuncunun ustasi: aracin etrafindan dolanarak ise gider, anahtar sallar.

const HIZ := 7.5
const YARI_EN := 1.75
const YARI_BOY := 3.05

var calisiyor := false
var tulum := Color(0.20, 0.36, 0.60)
var baret := Color(0.98, 0.76, 0.18)
var _e: Dictionary
var _yol: Array[Vector3] = []
var _bak := Vector3.ZERO
var _t := 0.0


func _ready() -> void:
	_e = UstaModeli.kur(tulum, baret)
	add_child(_e["kok"])


func alet_ver(seviye: int) -> void:
	(_e["alet"] as MeshInstance3D).mesh = EkipmanModeli.el_aleti(seviye).mesh()


func vardi_mi() -> bool:
	return _yol.is_empty()


func git(yer: Vector3, bak: Vector3) -> void:
	_bak = bak
	_yol = _dolan(global_position, yer)


## Sokum alanindaki aracin icinden gecmemek icin koselerden dolanir.
func _dolan(a: Vector3, b: Vector3) -> Array[Vector3]:
	var yol: Array[Vector3] = []
	var m := Yerler.SOKUM
	var a0 := atan2((a.x - m.x) / YARI_EN, (a.z - m.z) / YARI_BOY)
	var a1 := atan2((b.x - m.x) / YARI_EN, (b.z - m.z) / YARI_BOY)
	var fark := wrapf(a1 - a0, -PI, PI)
	var yon := signf(fark)
	if absf(fark) > 0.05:
		var kose := (floorf((a0 - PI / 4.0) / (PI / 2.0)) + (1.0 if yon > 0.0 else 0.0)) * PI / 2.0 + PI / 4.0
		for i in 4:
			if (kose - a0) * yon > absf(fark):
				break
			if (kose - a0) * yon > 0.01:
				yol.append(m + Vector3(signf(sin(kose)) * YARI_EN, 0, signf(cos(kose)) * YARI_BOY))
			kose += yon * PI / 2.0
	yol.append(b)
	return yol


func _process(delta: float) -> void:
	_t += delta
	var yuruyor := not _yol.is_empty()
	if yuruyor:
		var h := _yol[0]
		var v := h - global_position
		v.y = 0
		var adim := HIZ * delta
		if v.length() <= adim:
			global_position = Vector3(h.x, 0, h.z)
			_yol.pop_front()
		else:
			global_position += v.normalized() * adim
			_don(v, delta)
	else:
		_don(_bak - global_position, delta)
	var sal := sin(_t * 15.0) if yuruyor else 0.0
	_e["bacak_sol"].rotation.x = sal * 0.8
	_e["bacak_sag"].rotation.x = -sal * 0.8
	_e["kol_sol"].rotation.x = -sal * 0.7
	var is_acik := calisiyor and not yuruyor
	var hedef_sag := sal * 0.7
	if is_acik:
		hedef_sag = -1.35 + sin(_t * 13.0) * 0.32
	_e["kol_sag"].rotation.x = lerpf(_e["kol_sag"].rotation.x, hedef_sag, 1.0 - exp(-18.0 * delta))
	if is_acik:
		_e["kol_sol"].rotation.x = -1.1
	_e["govde"].rotation.x = lerpf(_e["govde"].rotation.x, 0.16 if is_acik else 0.0, 1.0 - exp(-10.0 * delta))
	_e["kok"].position.y = absf(sal) * 0.06 + (0.0 if yuruyor else sin(_t * 2.2) * 0.008)
	_e["bas"].rotation.y = 0.0 if is_acik or yuruyor else sin(_t * 0.7) * 0.35


func _don(v: Vector3, delta: float) -> void:
	if v.length_squared() < 0.001:
		return
	rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), 1.0 - exp(-14.0 * delta))

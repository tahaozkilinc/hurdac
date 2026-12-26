class_name Pres
extends Node3D
## Balya presi. ayarla(0..1): once plaka iner, sonra yan duvarlar ve kapaklar sikistirir.

const TEMEL := Yerler.VAGONET_Y
const PLAKA_UST := 2.62
const EZIK := 0.52
const BALYA_BOY := 0.74

var _govde: MeshInstance3D
var _plaka: MeshInstance3D
var _sag: MeshInstance3D
var _sol: MeshInstance3D
var _on: MeshInstance3D
var _arka: MeshInstance3D
var _oran := 0.0
var _yukseklik := 1.46


func _ready() -> void:
	_govde = _ekle(MakineModeli.pres_govde())
	add_child(MakineModeli.ruloban().dugum())
	_plaka = _ekle(MakineModeli.pres_plaka())
	_sag = _ekle(MakineModeli.pres_yan_duvar(true))
	_sol = _ekle(MakineModeli.pres_yan_duvar(false))
	_sol.rotation.y = PI
	_on = _ekle(MakineModeli.pres_kapak())
	_arka = _ekle(MakineModeli.pres_kapak())
	_arka.rotation.y = PI
	ayarla(0.0, null)


func seviye_ver(seviye: int) -> void:
	_govde.mesh = MakineModeli.pres_govde(seviye).mesh()


func _ekle(k: Kalip) -> MeshInstance3D:
	var d := k.dugum()
	add_child(d)
	return d


func ayarla(oran: float, arac: Arac) -> void:
	_oran = oran
	var inis := smoothstep(0.0, 0.10, oran)
	var a := clampf((oran - 0.10) / 0.50, 0.0, 1.0)
	var b := smoothstep(0.62, 1.0, oran)
	if arac != null:
		_yukseklik = arac.yukseklik()
	# Plaka: hizli yaklasma, sonra ezme, en son balya yuksekligine geri kabarma
	var y := lerpf(PLAKA_UST, TEMEL + _yukseklik + 0.04, inis)
	if a > 0.0:
		y = TEMEL + lerpf(_yukseklik + 0.04, EZIK, a)
	y += (BALYA_BOY - EZIK) * b
	_plaka.position = Vector3(0, y, 0)
	_sag.position = Vector3(lerpf(1.28, 0.56, b), TEMEL, 0)
	# Kameraya bakan sol duvar ve on kapak ezme bitene kadar asagida bekler, arac gorunur kalir
	var kapak_y := lerpf(-0.95, TEMEL, smoothstep(0.50, 0.62, oran))
	_sol.position = Vector3(-lerpf(1.28, 0.56, b), kapak_y, 0)
	_on.position = Vector3(0, kapak_y, lerpf(2.42, 0.72, b))
	_arka.position = Vector3(0, TEMEL, -lerpf(2.42, 0.72, b))
	if arac != null:
		var ezme := smoothstep(0.0, 0.35, a) * 0.55 + a * 0.45
		arac.ez(ezme, y - TEMEL, Vector2(lerpf(1.0, 0.56, b), lerpf(1.0, 0.31, b)))


## Pres bittikten sonra acilir ve balyayi rulolara iter.
func cikar(balya: Node3D) -> void:
	var t := create_tween()
	t.tween_method(func(x: float) -> void:
		_plaka.position.y = lerpf(TEMEL + BALYA_BOY, PLAKA_UST, x)
		_on.position.y = lerpf(TEMEL, -0.95, x)
		_on.position.z = lerpf(0.72, 1.6, x)
		_arka.position.z = -lerpf(0.72, 2.42, x)
		_sol.position = Vector3(-lerpf(0.56, 1.28, x), lerpf(TEMEL, -0.95, x), 0), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_interval(0.15)
	t.tween_method(func(x: float) -> void:
		_sag.position.x = lerpf(0.56, -1.00, x)
		balya.position.x = lerpf(0.0, -1.62, x), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	t.tween_property(balya, "position:x", -3.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_sag, "position:x", 1.28, 0.6)
	t.tween_callback(ayarla.bind(0.0, null))
	await t.finished


func plaka_yuksekligi() -> float:
	return global_position.y + _plaka.position.y

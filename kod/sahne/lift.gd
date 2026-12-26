class_name Lift
extends Node3D
## Arac altindaki makas lift. Seviye 0 da yoktur; arac vagonetin takozlarinda durur.

const YUKSELTI: Array[float] = [0.0, 0.30, 0.50]
## Tablanin bostaki ve arac esigine degdigi yukseklik.
const BOSTA := 0.21
const TEMAS := 0.60

var seviye := 0
var _taban: MeshInstance3D
var _tabla: MeshInstance3D
var _kollar: Array[MeshInstance3D] = []
var _y := BOSTA


func kur(yeni: int) -> void:
	seviye = yeni
	for c in get_children():
		c.queue_free()
	_kollar.clear()
	if seviye == 0:
		return
	_taban = EkipmanModeli.lift_taban(seviye).dugum()
	add_child(_taban)
	_tabla = EkipmanModeli.lift_tabla(seviye).dugum()
	add_child(_tabla)
	var kol := EkipmanModeli.lift_kol(seviye).mesh()
	for i in 2 * seviye:
		var d := MeshInstance3D.new()
		d.mesh = kol
		add_child(d)
		_kollar.append(d)
	_ayarla(_y)


func yukselti() -> float:
	return YUKSELTI[seviye]


func _ayarla(y: float) -> void:
	_y = y
	if seviye == 0:
		return
	_tabla.position.y = y
	var alt := 0.10
	var ust := maxf(alt + 0.03, y - 0.10)
	for i in _kollar.size():
		# Her katta capraz iki kol
		var kat := i / 2
		var y0 := lerpf(alt, ust, float(kat) / seviye)
		var y1 := lerpf(alt, ust, float(kat + 1) / seviye)
		var v := Vector3(0, y1 - y0, 1.45 if i % 2 == 0 else -1.45)
		var yon := v.normalized()
		_kollar[i].transform = Transform3D(Basis(Vector3.RIGHT, yon.cross(Vector3.RIGHT), yon * v.length()), Vector3(0, (y0 + y1) * 0.5, 0))


## Araci calisma yuksekligine kaldirir. hemen: kayittan yuklerken animasyonsuz.
func kaldir(arac: Arac, hemen: bool = false) -> void:
	arac.lift_yuksekligi = yukselti()
	if hemen or seviye == 0:
		_ayarla(TEMAS + yukselti() if seviye > 0 else BOSTA)
		arac.position.y = Yerler.VAGONET_Y + yukselti()
		return
	var t := create_tween()
	t.tween_method(_ayarla, _y, TEMAS, 0.35).set_trans(Tween.TRANS_SINE)
	t.tween_method(func(x: float) -> void:
		_ayarla(TEMAS + x)
		arac.position.y = Yerler.VAGONET_Y + x, 0.0, yukselti(), 0.8).set_trans(Tween.TRANS_SINE)
	await t.finished


## Araci vagonete geri birakir; tabla yere iner.
func indir(arac: Arac) -> void:
	if seviye == 0:
		return
	var t := create_tween()
	t.tween_method(func(x: float) -> void:
		_ayarla(TEMAS + x)
		arac.position.y = Yerler.VAGONET_Y + x, arac.position.y - Yerler.VAGONET_Y, 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	t.tween_method(_ayarla, TEMAS, BOSTA, 0.25)
	await t.finished

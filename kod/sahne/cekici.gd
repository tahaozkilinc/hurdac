class_name Cekici
extends Kamyon
## Saticinin cekicisi: yoldan gelir, geri geri kapidan girer, kasasini yatirip araci vagonete indirir.

const RENK := Color(0.40, 0.58, 0.42)
const KASA_Y := 0.95

var _kasa: Node3D
var _halat: MeshInstance3D


func _ready() -> void:
	_model_kur()
	_halat = MeshInstance3D.new()
	var s := CylinderMesh.new()
	s.top_radius = 0.018
	s.bottom_radius = 0.018
	s.height = 1.0
	s.radial_segments = 5
	s.rings = 0
	_halat.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.2, 0.2)
	_halat.material_override = m
	_halat.visible = false
	add_child(_halat)
	_kasa_yatir(0.0)


func _model_kur() -> void:
	var k := MakineModeli.kamyon(RENK)
	k.ekle(MakineModeli.tepe_lambasi())
	add_child(k.dugum())
	_kasa = MakineModeli.kayar_kasa(RENK).dugum()
	add_child(_kasa)


func _kasa_yatir(x: float) -> void:
	var arka := Vector3(0, lerpf(KASA_Y, Yerler.VAGONET_Y + 0.10, x), lerpf(0.0, -1.25, x))
	var egim := asin((lerpf(KASA_Y, 1.12, x) - arka.y) / 4.6)
	_kasa.position = arka
	_kasa.rotation.x = -egim


func yukle(arac: Arac) -> void:
	_kasa_yatir(0.0)
	if arac.get_parent() == null:
		_kasa.add_child(arac)
	else:
		arac.reparent(_kasa, false)
	arac.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0.03, 2.25))


func gel(arac: Arac) -> void:
	visible = true
	yukle(arac)
	var z := Yerler.YOL_Z
	await yol_izle(Vector3(26, 0, z), Vector3(-10, 0, 0), Vector3(-4.6, 0, z), Vector3(-6, 0, 0), 2.6, false)
	await _kapidan_gir()


func _kapidan_gir() -> void:
	await get_tree().create_timer(0.2).timeout
	await yol_izle(Vector3(-4.6, 0, Yerler.YOL_Z), Vector3(4.4, 0, 0), Yerler.CEKICI_BOSALTMA, Vector3(0, 0, -6.5), 2.6, true)


## Kasayi yatirir, araci halatla vagonetin ustune kaydirir.
func indir(arac: Arac, dunya: Node3D) -> void:
	var t := create_tween()
	t.tween_method(_kasa_yatir, 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	await t.finished
	arac.reparent(dunya, true)
	var bas := arac.global_transform
	var son := Transform3D(Basis.IDENTITY, Yerler.SOKUM + Vector3(0, Yerler.VAGONET_Y, 0))
	_halat.visible = true
	var k := create_tween()
	k.tween_method(func(x: float) -> void:
		var d := bas.interpolate_with(son, x)
		d.basis = Basis.from_euler(bas.basis.get_euler() * (1.0 - smoothstep(0.55, 1.0, x)))
		# Kasa boyunca kayarken yukseklik kasa egimini izler
		d.origin.y = lerpf(bas.origin.y, son.origin.y, smoothstep(0.0, 0.92, x))
		arac.global_transform = d
		_halat_ger(arac.to_global(Vector3(0, 0.42, 2.1))), 0.0, 1.0, 2.0).set_trans(Tween.TRANS_SINE)
	await k.finished
	_halat.visible = false
	Efekt.toz(dunya, Yerler.SOKUM + Vector3(0, 0.3, 0), 1.4, 18)
	var g := create_tween()
	g.tween_method(_kasa_yatir, 1.0, 0.0, 0.7).set_trans(Tween.TRANS_SINE)
	await g.finished


func _halat_ger(uc: Vector3) -> void:
	var bas := _kasa.to_global(Vector3(0, 0.16, 4.3))
	var v := uc - bas
	var y := v.normalized()
	var x := y.cross(Vector3.RIGHT).normalized()
	_halat.global_transform = Transform3D(Basis(x, y * v.length(), x.cross(y)), (bas + uc) * 0.5)


func git() -> void:
	var z := Yerler.YOL_Z
	await yol_izle(global_position, Vector3(0, 0, 5.0), Vector3(-7.5, 0, z), Vector3(-5, 0, 0), 2.0, false, Tween.TRANS_QUAD)
	await yol_izle(global_position, Vector3(-3, 0, 0), Vector3(-30, 0, z), Vector3(-6, 0, 0), 1.6, false, Tween.TRANS_LINEAR)
	visible = false

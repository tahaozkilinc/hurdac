class_name Raf
extends Node3D
## Parca rafi: 3 kat x 8 goz. Sokulen parca yay cizerek bos goze ucar.

const KAT := 3
const SUTUN := 8

var _gozler: Array[Node3D] = []


func _ready() -> void:
	add_child(MakineModeli.raf().dugum())
	_gozler.resize(KAT * SUTUN)


func _goz_yeri(i: int) -> Vector3:
	# Ust kattan baslar: yukaridan bakan kamerada yeni parca hemen gorunur
	var kat := KAT - 1 - i / SUTUN
	return Vector3(0.0, 0.30 + kat * 0.95 + 0.07, 3.5 - (i % SUTUN) * 1.0)


func yerlestir(parca: Node3D, disari: Vector3) -> void:
	var i := _gozler.find(null)
	if i < 0:
		parca.queue_free()
		return
	_gozler[i] = parca
	var mesh_dugumu := parca.get_child(0) as MeshInstance3D
	var kutu := mesh_dugumu.mesh.get_aabb()
	# En ince yuzu one gelecek sekilde cevir, goze sigdir
	var yon := Basis.IDENTITY
	if kutu.size.y < kutu.size.x and kutu.size.y < kutu.size.z:
		yon = Basis(Vector3(0, 0, 1), -PI / 2.0)
	elif kutu.size.z < kutu.size.x:
		yon = Basis(Vector3.UP, PI / 2.0)
	elif disari.x < 0.0:
		yon = Basis(Vector3.UP, PI)
	var b := (yon * kutu.size).abs()
	var olcek := minf(0.94 / b.z, minf(0.76 / b.y, 0.86 / b.x))
	olcek = minf(olcek, 1.15)
	var merkez := yon * kutu.get_center() * olcek
	var hedef_mesh := Transform3D(yon.scaled(Vector3.ONE * olcek), _goz_yeri(i) - merkez + Vector3(0, b.y * olcek * 0.5, 0))
	var bitis := global_transform * hedef_mesh * mesh_dugumu.transform.affine_inverse()
	var bas := parca.global_transform
	var ara := bas.translated(disari * 0.55 + Vector3(0, 0.45, 0))
	var t := parca.create_tween()
	t.tween_method(func(x: float) -> void: parca.global_transform = bas.interpolate_with(ara, x), 0.0, 1.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_method(func(x: float) -> void:
		var g := ara.interpolate_with(bitis, x)
		g.origin.y += sin(x * PI) * 1.9
		parca.global_transform = g, 0.0, 1.0, 0.62).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void: Efekt.toz(get_parent(), bitis * mesh_dugumu.transform * kutu.get_center(), 0.3, 6))
	parca.set_meta("tween", t)


## Raftaki butun parcalari verir ve gozleri bosaltir (satis icin).
func hepsini_al() -> Array[Node3D]:
	var liste: Array[Node3D] = []
	for i in _gozler.size():
		if _gozler[i] != null:
			var t: Tween = _gozler[i].get_meta("tween")
			if t != null and t.is_valid():
				t.kill()
			liste.append(_gozler[i])
			_gozler[i] = null
	return liste

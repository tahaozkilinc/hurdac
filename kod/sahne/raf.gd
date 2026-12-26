class_name Raf
extends Node3D
## Parca rafi. Sokulen parca yay cizerek bos goze ucar. Yukselince kat ve ikinci raf eklenir;
## eski gozlerin yeri degismez, parcalar oldugu yerde kalir.

const KAT_ARA := 0.95

var _yerler: Array[Vector3] = []
## Goz sirasina gore parca dugumu veya null
var _gozler: Array[Node3D] = []
## parca no -> goz sirasi
var _nolar: Dictionary = {}
var _iskelet: MeshInstance3D


func _ready() -> void:
	_iskelet = MeshInstance3D.new()
	add_child(_iskelet)
	seviye_ver(0)


func seviye_ver(seviye: int) -> void:
	var k := MakineModeli.raf(3 if seviye == 0 else 4, 8)
	_yerler.clear()
	for kat: int in ([2, 1, 0] if seviye == 0 else [2, 1, 0, 3]):
		for i in 8:
			_yerler.append(Vector3(0.0, 0.37 + kat * KAT_ARA, 3.5 - i))
	if seviye >= 2:
		k.ekle(MakineModeli.raf(4, 4), Transform3D(Basis.IDENTITY, Yerler.IKINCI_RAF))
		for kat: int in [3, 2, 1, 0]:
			for i in 4:
				_yerler.append(Yerler.IKINCI_RAF + Vector3(0.0, 0.37 + kat * KAT_ARA, 1.5 - i))
	_iskelet.mesh = k.mesh()
	_gozler.resize(_yerler.size())


## Bos gozlerden en ust kattakini secer: yukaridan bakan kamerada yeni parca hemen gorunur.
func _bos_goz() -> int:
	var en := -1
	for i in _gozler.size():
		if _gozler[i] == null and (en < 0 or _yerler[i].y > _yerler[en].y + 0.1):
			en = i
	return en


## hemen: kayittan yuklerken ucus olmadan yerine koyar.
func yerlestir(parca: Node3D, disari: Vector3, no: int, hemen: bool = false) -> void:
	var i := _bos_goz()
	if i < 0:
		parca.queue_free()
		return
	_gozler[i] = parca
	_nolar[no] = i
	var mesh_dugumu := parca.get_child(0) as MeshInstance3D
	var kutu := mesh_dugumu.mesh.get_aabb()
	# Raftaki onlarca parcanin golgesi gorunmez ama islemciyi yorar
	mesh_dugumu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	var hedef_mesh := Transform3D(yon.scaled(Vector3.ONE * olcek), _yerler[i] - merkez + Vector3(0, b.y * olcek * 0.5, 0))
	var bitis := global_transform * hedef_mesh * mesh_dugumu.transform.affine_inverse()
	if hemen:
		parca.global_transform = bitis
		return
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


## Tek parcayi raftan alir (hurdaya ayirma icin).
func al(no: int) -> Node3D:
	if not _nolar.has(no):
		return null
	var i: int = _nolar[no]
	_nolar.erase(no)
	var d := _gozler[i]
	_gozler[i] = null
	_ucusu_bitir(d)
	return d


## Raftaki butun parcalari verir ve gozleri bosaltir (satis icin).
func hepsini_al() -> Array[Node3D]:
	var liste: Array[Node3D] = []
	for no: int in _nolar.keys():
		liste.append(al(no))
	return liste


static func _ucusu_bitir(d: Node3D) -> void:
	if d.has_meta("tween"):
		var t: Tween = d.get_meta("tween")
		if t != null and t.is_valid():
			t.kill()

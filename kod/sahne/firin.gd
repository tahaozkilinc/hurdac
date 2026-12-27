class_name Firin
extends Node3D
## Kulce ocagi: kazan isinir, devrilip kaliba doker, soguyan kulce palete ucar.

const DOKUM_SN := 2.2
const EN_COK := 48

var _ocak: MeshInstance3D
var _kazan: MeshInstance3D
var _elektrot: MeshInstance3D
var _eriyik: MeshInstance3D
var _akinti: MeshInstance3D
var _dolgu: MeshInstance3D
var _parlak: StandardMaterial3D
var _istif: MultiMeshInstance3D
var _seviye := 0
var _efekt := 0.0
var _ucan := false
var _renkler: Array[Color] = []


func _ready() -> void:
	visible = false
	_ocak = _dugum(self)
	_kazan = _dugum(self)
	_elektrot = _dugum(self)
	_parlak = StandardMaterial3D.new()
	_parlak.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_eriyik = _silindir(_kazan, 0.66, 0.06)
	_eriyik.position.y = 0.52
	_akinti = _silindir(self, 0.07, 1.0)
	_dolgu = _dugum(self)
	_dolgu.mesh = FirinModeli.kulce().mesh()
	_dolgu.material_override = _parlak
	_dolgu.position = FirinModeli.KALIP - Vector3(0, 0.08, 0)
	_istif = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = FirinModeli.kulce().mesh()
	mm.instance_count = EN_COK
	mm.visible_instance_count = 0
	_istif.multimesh = mm
	_istif.position = FirinModeli.ISTIF + Vector3(0, 0.13, 0)
	_istif.custom_aabb = AABB(Vector3(-1, 0, -1), Vector3(2, 1.6, 2))
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.metallic = 0.25
	m.roughness = 0.45
	_istif.material_override = m
	for i in EN_COK:
		mm.set_instance_transform(i, _yer(i))
	add_child(_istif)


func _dugum(kok: Node3D) -> MeshInstance3D:
	var d := MeshInstance3D.new()
	d.material_override = Kalip.malzeme()
	kok.add_child(d)
	return d


func _silindir(kok: Node3D, r: float, boy: float) -> MeshInstance3D:
	var d := _dugum(kok)
	var s := CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = boy
	s.radial_segments = 12
	s.rings = 0
	d.mesh = s
	d.material_override = _parlak
	d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return d


## Her katta sekiz kulce; katlar carpraz dizilir.
static func _yer(i: int) -> Transform3D:
	var kat := i / 8
	var j := i % 8
	var yer := Vector3(-0.33 + (j % 2) * 0.66, 0, -0.48 + (j / 2) * 0.32)
	var b := Basis.IDENTITY
	if kat % 2 == 1:
		b = Basis(Vector3.UP, PI / 2.0)
		yer = b * yer
	return Transform3D(b, yer + Vector3(0, kat * 0.18, 0))


func seviye_ver(seviye: int) -> void:
	_seviye = seviye
	visible = seviye > 0
	if seviye == 0:
		return
	var s := seviye - 1
	_ocak.mesh = FirinModeli.ocak(s).mesh()
	_kazan.mesh = FirinModeli.kazan(s).mesh()
	_kazan.position.y = FirinModeli.KAZAN_Y[s]
	_eriyik.scale = Vector3(FirinModeli.KAZAN_R[s] / 0.78, 1, FirinModeli.KAZAN_R[s] / 0.78)
	_elektrot.mesh = FirinModeli.elektrotlar().mesh() if s > 0 else null


func doldur(isletme: Isletme) -> void:
	_renkler.clear()
	for metal: String in isletme.kulceler:
		for n in isletme.kulceler[metal]:
			_renkler.append(Color.html(Piyasa.metaller()[metal]["renk"]).lightened(0.12).srgb_to_linear())
	_ciz()


func _ciz() -> void:
	var n := clampi(_renkler.size() - int(_ucan), 0, EN_COK)
	for i in n:
		_istif.multimesh.set_instance_color(i, _renkler[i])
	_istif.multimesh.visible_instance_count = n


func istif_yeri() -> Vector3:
	return _istif.to_global(_yer(clampi(_renkler.size() - 1, 0, EN_COK - 1)).origin)


## Kaliptan cikan kulce palete ucar.
func dokuldu(metal: String) -> void:
	if _ucan or not visible:
		return
	_ucan = true
	var d := kulce_dugumu(metal)
	add_child(d)
	var bas := FirinModeli.KALIP
	var son := _istif.position + _yer(clampi(_renkler.size(), 0, EN_COK - 1)).origin
	var t := d.create_tween()
	t.tween_method(func(x: float) -> void: d.position = bas.lerp(son, x) + Vector3(0, sin(x * PI) * 1.1, 0), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	t.tween_callback(func() -> void:
		d.queue_free()
		_ucan = false
		_ciz())
	Efekt.toz(self, to_global(bas), 0.3, 8)


static func kulce_dugumu(metal: String) -> MeshInstance3D:
	var d := FirinModeli.kulce().dugum()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.html(Piyasa.metaller()[metal]["renk"]).lightened(0.12)
	m.vertex_color_use_as_albedo = true
	d.material_override = m
	return d


func guncelle(isletme: Isletme, delta: float) -> void:
	if not visible:
		return
	var eriyor := isletme.firin_durumu() == "eritme"
	var kalan: float = isletme.firin["kalan"]
	var toplam := maxf(0.1, isletme.etki("firin", "parti_sn"))
	var oran := 1.0 - kalan / toplam if eriyor else 0.0
	var d := clampf(1.0 - kalan / DOKUM_SN, 0.0, 1.0) if eriyor else 0.0
	# Once devrilir, doker, geri kalkar
	var egim := smoothstep(0.0, 0.35, d) - smoothstep(0.80, 1.0, d)
	_kazan.rotation.z = -egim * 1.15
	_parlak.albedo_color = Color(0.45, 0.14, 0.06).lerp(Color(1.0, 0.72, 0.22), smoothstep(0.0, 0.5, oran) * (0.9 + 0.1 * sin(Time.get_ticks_msec() * 0.012)))
	var akiyor := d > 0.35 and d < 0.80
	_akinti.visible = akiyor
	_dolgu.visible = d > 0.40
	_dolgu.scale = Vector3(1, clampf((d - 0.40) / 0.4, 0.05, 1.0), 1)
	if akiyor:
		var r := FirinModeli.KAZAN_R[_seviye - 1]
		var agiz := _kazan.position + Vector3(r + 0.2, 0.55, 0).rotated(Vector3.BACK, _kazan.rotation.z)
		var alt := FirinModeli.KALIP.y
		_akinti.position = Vector3(agiz.x, (agiz.y + alt) * 0.5, 0)
		_akinti.scale = Vector3(1, maxf(0.05, agiz.y - alt), 1)
	# Elektrotlar erirken kazana iner, dokerken kalkar
	var hedef_y: float = _kazan.position.y + (0.45 if eriyor and d <= 0.0 else 1.5)
	_elektrot.position.y = lerpf(_elektrot.position.y, hedef_y, 1.0 - exp(-4.0 * delta))
	_efekt += delta
	if eriyor and _efekt > 0.35:
		_efekt = 0.0
		if akiyor:
			Efekt.kivilcim(self, to_global(FirinModeli.KALIP), 9)
		else:
			Efekt.duman(self, to_global(Vector3(-1.55, 4.7 + (_seviye - 1) * 0.8, 0)))
			if _seviye > 1:
				Efekt.kivilcim(self, to_global(_kazan.position + Vector3(0, 0.6, 0)), 7)

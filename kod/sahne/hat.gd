class_name Hat
extends Node3D
## Shredder hattinin gorunen yani: vinc balyayi hunuye birakir, rotorlar ogutur, bant metalleri
## ayiriciya tasir, her metal kendi olugundan kasasina akar. Durum Isletme.hat tan okunur.

const TANE := 44
const BANT_SURE := 1.7
const OLUK_SURE := 0.75

var _shredder: MeshInstance3D
var _rotorlar: Array[MeshInstance3D] = []
var _bant: MeshInstance3D
var _ayirici: MeshInstance3D
var _tambur: MeshInstance3D
var _kule: MeshInstance3D
var _ust: Node3D
var _bom: MeshInstance3D
var _halat: MeshInstance3D
var _tutucu: MeshInstance3D
var _taneler: MultiMeshInstance3D
## Banttaki parcalar: {t, metal, x, yon}
var _akan: Array[Dictionary] = []
var _seviye := {"shredder": 0, "ayirici": 0, "kepce": 0}
var _balya: Node3D
var _balya_yeri := Vector3.ZERO
var _aci := -0.5
var _yaricap := 3.4
var _boy := 1.2
var _sayac := 0.0
var _efekt := 0.0


func _ready() -> void:
	visible = false
	_shredder = _dugum(self, Yerler.SHREDDER)
	for i in 2:
		_rotorlar.append(_dugum(_shredder, Vector3.ZERO))
	_bant = _dugum(self, Yerler.SHREDDER)
	_ayirici = _dugum(self, Yerler.AYIRICI)
	_tambur = _dugum(self, Yerler.AYIRICI + Vector3(0, 2.45, 0))
	_kule = _dugum(self, Yerler.KEPCE)
	_ust = Node3D.new()
	_ust.position = Yerler.KEPCE + Vector3(0, HatModeli.BOM_Y, 0)
	add_child(_ust)
	_bom = _dugum(_ust, Vector3.ZERO)
	_halat = _dugum(self, Vector3.ZERO)
	var h := Kalip.new()
	h.kutu(Vector3(0, -0.5, 0), Vector3(0.06, 1.0, 0.06), HatModeli.SIYAH)
	_halat.mesh = h.mesh()
	_tutucu = _dugum(self, Vector3.ZERO)
	_taneler = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var kup := BoxMesh.new()
	kup.size = Vector3(0.24, 0.13, 0.18)
	mm.mesh = kup
	mm.instance_count = TANE
	mm.visible_instance_count = 0
	_taneler.multimesh = mm
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.6
	_taneler.material_override = m
	_taneler.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_taneler.custom_aabb = AABB(Vector3(-18, 0, -12), Vector3(9, 5, 16))
	add_child(_taneler)


func _dugum(kok: Node3D, yer: Vector3) -> MeshInstance3D:
	var d := MeshInstance3D.new()
	d.material_override = Kalip.malzeme()
	d.position = yer
	kok.add_child(d)
	return d


func seviye_ver(ad: String, seviye: int) -> void:
	_seviye[ad] = seviye
	var s: int = _seviye["shredder"] - 1
	visible = s >= 0
	if s < 0:
		return
	if ad == "shredder" or _shredder.mesh == null:
		_shredder.mesh = HatModeli.shredder(s).mesh()
		for i in 2:
			_rotorlar[i].mesh = HatModeli.rotor(s).mesh()
			_rotorlar[i].position = Vector3(0, HatModeli.rotor_y(s), 0.36 if i == 0 else -0.36)
	if ad != "kepce":
		_bant.mesh = HatModeli.konveyor(_seviye["ayirici"]).mesh()
		_ayirici.mesh = HatModeli.ayirici(_seviye["ayirici"], Yerler.HAT_KASALAR).mesh()
		_tambur.mesh = HatModeli.tambur(_seviye["ayirici"]).mesh()
	if ad != "ayirici":
		_kule.mesh = HatModeli.kule(_seviye["kepce"]).mesh()
		_bom.mesh = HatModeli.bom(_seviye["kepce"]).mesh()
		_tutucu.mesh = HatModeli.tutucu(_seviye["kepce"]).mesh()


func parcalar(ad: String) -> Array[Node3D]:
	match ad:
		"ayirici":
			return [_ayirici]
		"kepce":
			return [_kule]
	return [_shredder]


## Balyanin sahipligi hatta gecer; is bitince silinir.
func balya_al(d: Node3D, yer: Vector3) -> void:
	if _balya != null:
		_balya.queue_free()
	_balya = d
	_balya_yeri = yer


func huni() -> Vector3:
	return Yerler.SHREDDER + Vector3(0, HatModeli.AGIZ[maxi(0, _seviye["shredder"] - 1)], 0)


## Tutucunun altinin halat ucuna uzakligi
func _tutma_payi() -> float:
	return 0.80 if _seviye["kepce"] == 0 else 0.62


func guncelle(isletme: Isletme, delta: float) -> void:
	if not visible:
		return
	var durum := isletme.hat_durumu()
	var besleme: float = isletme.hat["besleme"]
	if isletme.hat["balya"].is_empty() and _balya != null:
		_balya.queue_free()
		_balya = null
	_vinc(durum, besleme, delta)
	var calisiyor := durum == "parcalama"
	_ogut(isletme, calisiyor, delta)
	_akit(isletme, calisiyor, delta)


func _vinc(durum: String, f: float, delta: float) -> void:
	var tepe := HatModeli.BOM_Y - 0.1
	if durum != "besleme" or _balya == null:
		var t := 1.0 - exp(-1.6 * delta)
		_aci = lerpf(_aci, -0.35, t)
		_yaricap = lerpf(_yaricap, 3.4, t)
		_boy = lerpf(_boy, 1.3, t)
	else:
		var al := _balya_yeri - Yerler.KEPCE
		var ver := huni() - Yerler.KEPCE
		var al_aci := atan2(al.x, al.z)
		var ver_aci := atan2(ver.x, ver.z)
		var al_boy := tepe - (_balya_yeri.y + 0.74 + _tutma_payi())
		var ver_boy := tepe - (huni().y + 0.74 + _tutma_payi() + 0.05)
		var donus := smoothstep(0.0, 0.28, f)
		var tasi := smoothstep(0.52, 0.84, f)
		var ilk := lerpf(-0.35, al_aci, donus)
		_aci = lerpf(ilk, ver_aci, tasi)
		_yaricap = lerpf(lerpf(3.4, Vector2(al.x, al.z).length(), donus), Vector2(ver.x, ver.z).length(), tasi)
		var ust_boy := minf(1.2, ver_boy)
		var inis := smoothstep(0.26, 0.38, f) - smoothstep(0.42, 0.54, f)
		_boy = lerpf(ust_boy, al_boy, inis)
		_boy = lerpf(_boy, ver_boy, smoothstep(0.84, 0.92, f))
	_ust.rotation.y = _aci
	var uc := Yerler.KEPCE + Vector3(sin(_aci) * _yaricap, tepe, cos(_aci) * _yaricap)
	_halat.position = uc
	_halat.scale.y = maxf(0.05, _boy)
	_tutucu.position = uc - Vector3(0, _boy, 0)
	_tutucu.rotation.y = _aci
	if _balya == null or durum != "besleme":
		return
	if f < 0.40:
		_balya.global_position = _balya_yeri
		_balya.rotation.y = 0.0
	elif f < 0.93:
		_balya.global_position = _tutucu.position - Vector3(0, _tutma_payi() + 0.74, 0)
		_balya.rotation.y = lerp_angle(0.0, _aci - atan2(_balya_yeri.x - Yerler.KEPCE.x, _balya_yeri.z - Yerler.KEPCE.z), smoothstep(0.42, 0.6, f))
	else:
		var x := (f - 0.93) / 0.07
		_balya.global_position = huni() + Vector3(0, lerpf(0.0, -0.85, x * x), 0)


func _ogut(isletme: Isletme, calisiyor: bool, delta: float) -> void:
	_shredder.position = Yerler.SHREDDER
	if not calisiyor:
		return
	for i in 2:
		_rotorlar[i].rotate_x(delta * (4.5 if i == 0 else -4.5))
	_tambur.rotate_x(delta * 3.0)
	_shredder.position += Vector3(randf_range(-0.012, 0.012), 0, randf_range(-0.012, 0.012))
	var oran: float = isletme.hat["kalan"] / isletme.hat["balya"]["kg"]
	if _balya != null:
		_balya.global_position = huni() + Vector3(randf_range(-0.03, 0.03), -0.85 - (1.0 - oran) * 0.95, randf_range(-0.03, 0.03))
		_balya.rotation = Vector3(randf_range(-0.03, 0.03), _balya.rotation.y, randf_range(-0.03, 0.03))
	_efekt += delta
	if _efekt > 0.22:
		_efekt = 0.0
		Efekt.kivilcim(self, huni() + Vector3(randf_range(-0.6, 0.6), -0.7, randf_range(-0.6, 0.6)), 6)
		if randf() < 0.4:
			Efekt.toz(self, huni() + Vector3(0, -0.2, 0), 0.6, 5)


## Bilesime gore metal tanesi cikar; bant sonunda her biri kendi oluguna ayrilir.
func _akit(_isletme: Isletme, calisiyor: bool, delta: float) -> void:
	_sayac += delta
	if calisiyor and _sayac > 0.085 and _akan.size() < TANE:
		_sayac = 0.0
		var z := randf()
		_akan.append({"t": 0.0, "metal": 0 if z < 0.62 else (1 if z < 0.85 else 2), "x": randf_range(-0.34, 0.34), "yon": randf() * TAU})
	var mm := _taneler.multimesh
	var metaller := Piyasa.metaller().keys()
	var n := 0
	for a in _akan.duplicate():
		# Hat durunca banttakiler de durur
		if calisiyor or a["t"] > BANT_SURE:
			a["t"] += delta
		if a["t"] >= BANT_SURE + OLUK_SURE:
			_akan.erase(a)
			continue
		var yer: Vector3
		var son := Yerler.SHREDDER + HatModeli.BANT_SON + Vector3(a["x"], 0.08, 0)
		if a["t"] < BANT_SURE:
			yer = (Yerler.SHREDDER + HatModeli.BANT_BAS + Vector3(a["x"], 0.08, 0)).lerp(son, a["t"] / BANT_SURE)
		else:
			var x: float = (a["t"] - BANT_SURE) / OLUK_SURE
			var hedef := Yerler.HAT_KASALAR[a["metal"]] + Vector3(a["x"] * 0.6, 1.0, 0)
			yer = son.lerp(hedef, x)
			yer.y = lerpf(son.y, 1.95, x / 0.8) if x < 0.8 else lerpf(1.95, 1.0, (x - 0.8) / 0.2)
			yer.y += 0.10
		mm.set_instance_transform(n, Transform3D(Basis.from_euler(Vector3(a["yon"], a["yon"] * 2.0, 0)), yer))
		mm.set_instance_color(n, Color.html(Piyasa.metaller()[metaller[a["metal"]]]["renk"]).srgb_to_linear())
		n += 1
	mm.visible_instance_count = n

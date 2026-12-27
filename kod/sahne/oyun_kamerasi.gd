class_name OyunKamerasi
extends Camera3D
## Izometrik his veren dar acili kamera. Hedefe yumusakca suzulur; tek parmakla kaydirilir veya cevrilir.

const GENEL_HEDEF := Vector3(-1.1, 0, -2.2)
const GENEL_UZAKLIK := 40.0
const GENEL_YAW := 30.0
const GENEL_EGIM := 40.0
## Yatay yarim aci (derece) ve bunun korundugu en genis ekran orani (9:16).
const YARIM_ACI := 10.0
const EN_GENIS_ORAN := 0.5625

var hedef := GENEL_HEDEF
var uzaklik := GENEL_UZAKLIK
var yaw := GENEL_YAW
var egim := GENEL_EGIM
var hiz := 4.5
## Arsa buyuyunce sola daha cok kaydirilir.
var sol_sinir := -5.0
## Ikinci hurdalik alininca saga da kaydirilir.
var sag_sinir := 9.0

var _h := GENEL_HEDEF
var _u := GENEL_UZAKLIK
var _y := GENEL_YAW
var _e := GENEL_EGIM
var _sarsinti := 0.0
## Alt panel goruntunun altini kapattigi icin hedef ekranin biraz ustunde tutulur.
var _kayma := 0.0
var kayma := 0.0


func _ready() -> void:
	near = 1.0
	far = 120.0
	get_viewport().size_changed.connect(_ekrana_uy)
	_ekrana_uy()
	_uygula()


## Dar telefonda en, tablet ve genis ekranda boy sabit kalir; sahne hicbirinde kesilmez.
func _ekrana_uy() -> void:
	var b := get_viewport().get_visible_rect().size
	if b.x / b.y <= EN_GENIS_ORAN:
		keep_aspect = Camera3D.KEEP_WIDTH
		fov = YARIM_ACI * 2.0
	else:
		keep_aspect = Camera3D.KEEP_HEIGHT
		fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(YARIM_ACI)) / EN_GENIS_ORAN))


func genel() -> void:
	git(GENEL_HEDEF, GENEL_UZAKLIK, GENEL_YAW, GENEL_EGIM, 0.0)


func git(yeni_hedef: Vector3, yeni_uzaklik: float, yeni_yaw: float, yeni_egim: float, yeni_kayma: float = 0.0) -> void:
	hedef = yeni_hedef
	uzaklik = yeni_uzaklik
	# En kisa yonden don
	yaw = _y + wrapf(yeni_yaw - _y, -180.0, 180.0)
	egim = yeni_egim
	kayma = yeni_kayma


## Baska bir yere bakip donmek icin su anki hedefi saklar.
func bakis() -> Array:
	return [hedef, uzaklik, yaw, egim, kayma]


func bakisa_don(b: Array) -> void:
	git(b[0], b[1], b[2], b[3], b[4])


func cevir(piksel: Vector2) -> void:
	yaw -= piksel.x * 0.22
	egim = clampf(egim + piksel.y * 0.10, 18.0, 62.0)


func kaydir(piksel: Vector2, ekran: Vector2) -> void:
	var metre := 2.0 * uzaklik * tan(deg_to_rad(YARIM_ACI)) / minf(ekran.x, ekran.y * EN_GENIS_ORAN)
	var y := deg_to_rad(_y)
	var sag := Vector3(cos(y), 0, -sin(y))
	var ileri := Vector3(-sin(y), 0, -cos(y))
	hedef += (-sag * piksel.x + ileri * piksel.y / sin(deg_to_rad(_e))) * metre
	hedef.x = clampf(hedef.x, sol_sinir, sag_sinir)
	hedef.z = clampf(hedef.z, -9.0, 7.0)


func sars(siddet: float) -> void:
	_sarsinti = maxf(_sarsinti, siddet)


func bakis_yonu() -> Vector3:
	var y := deg_to_rad(_y)
	return Vector3(sin(y), 0, cos(y))


func _process(delta: float) -> void:
	var t := 1.0 - exp(-hiz * delta)
	_h = _h.lerp(hedef, t)
	_u = lerpf(_u, uzaklik, t)
	_y = lerpf(_y, yaw, t)
	_e = lerpf(_e, egim, t)
	_kayma = lerpf(_kayma, kayma, t)
	_sarsinti = maxf(0.0, _sarsinti - delta * 0.6)
	_uygula()


func _uygula() -> void:
	var y := deg_to_rad(_y)
	var e := deg_to_rad(_e)
	var yon := Vector3(sin(y) * cos(e), sin(e), cos(y) * cos(e))
	var s := _sarsinti * _u * 0.012
	var titreme := Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s, s)) if s > 0.0 else Vector3.ZERO
	look_at_from_position(_h + yon * _u + titreme, _h + titreme * 0.5)
	v_offset = -_kayma * _u * tan(deg_to_rad(YARIM_ACI))

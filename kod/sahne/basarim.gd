class_name Basarim
extends Node
## Kare hizini izler; telefon zorlaniyorsa 3B cozunurlugu kademe kademe dusurur.
## Dusurmek ise yaramiyorsa (ornegin pil tasarrufu ekrani 30 FPS'e kilitlediyse) geri alir.
## Yazilar ve dugmeler her zaman tam cozunurlukte kalir.

const OLCUM_SN := 2.0
const KADEMELER: Array[float] = [1.0, 0.85, 0.72, 0.6]
const EN_AZ_KAZANC := 1.08

var kademe := 0
var _hedef := 42.0
var _sure := 0.0
var _kare := 0
var _atla := 3.0
var _onceki_fps := 0.0
var _denendi := false
var _kilitli := false


func _ready() -> void:
	var tazeleme := DisplayServer.screen_get_refresh_rate()
	if tazeleme > 1.0:
		_hedef = minf(60.0, tazeleme) * 0.7


func _process(delta: float) -> void:
	# Acilistaki ilk saniyeler (golgelendirici derleme) olcume katilmaz
	if _atla > 0.0:
		_atla -= delta
		return
	# Uygulama arkadan donunce gelen tek uzun kareyi sayma
	if delta > 0.5 or _kilitli:
		return
	_sure += delta
	_kare += 1
	if _sure >= OLCUM_SN:
		var fps := _kare / _sure
		_sure = 0.0
		_kare = 0
		degerlendir(fps)


## Olculen kare hizina gore kademeyi ayarlar.
func degerlendir(fps: float) -> void:
	if _denendi:
		_denendi = false
		if fps < _onceki_fps * EN_AZ_KAZANC and fps >= 28.0:
			kademe -= 1
			_kilitli = true
			_uygula()
			return
	if fps < _hedef and kademe < KADEMELER.size() - 1:
		kademe += 1
		_onceki_fps = fps
		_denendi = true
		_uygula()


func _uygula() -> void:
	var v := get_viewport()
	v.scaling_3d_scale = KADEMELER[kademe]
	v.msaa_3d = Viewport.MSAA_DISABLED if kademe >= 2 else Viewport.MSAA_2X
	RenderingServer.directional_shadow_atlas_set_size(1024 if kademe >= 2 else 2048, true)

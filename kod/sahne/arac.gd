class_name Arac
extends Node3D
## Sahnedeki hurda arac. Parcalari ayri dugumdur; sokum ilerledikce menteseden acilir, sallanir, cikar.

const USTA_YERI := {
	"kaput": Vector3(1.55, 0, 1.0),
	"bagaj": Vector3(1.50, 0, -2.4),
	"aku": Vector3(1.55, 0, 0.55),
	"radyator": Vector3(1.45, 0, 1.9),
	"motor": Vector3(1.55, 0, 0.6),
	"koltuklar": Vector3(1.50, 0, -0.75),
	"tesisat": Vector3(1.50, 0, -0.35),
	"on_tampon": Vector3(1.35, 0, 2.6),
	"farlar": Vector3(1.40, 0, 2.4),
	"arka_tampon": Vector3(1.30, 0, -2.8),
	"yakit": Vector3(1.55, 0, -2.3),
	"yag": Vector3(1.55, 0, 0.9),
	"antifriz": Vector3(1.35, 0, 2.7),
}

var kayit: AracKaydi
var malzeme: ShaderMaterial
var _parcalar: Dictionary = {}
var _govde: MeshInstance3D
var _parlayan := ""
var _parlak_malzeme: ShaderMaterial
## Sokulen parcalarin malzemesi: ayni boya, ama arac preslenince ezilmez.
var _raf_malzemesi: ShaderMaterial
## Lift araci kaldirinca motor vinc kancasina carpmasin diye daha az yukselir.
var lift_yuksekligi := 0.0
var _branda: MeshInstance3D


func kur(yeni_kayit: AracKaydi) -> void:
	kayit = yeni_kayit
	malzeme = AracModeli.arac_malzemesi(kayit.renk, kayit.pas(), AracTurleri.yukseklik(kayit.tur))
	_parlak_malzeme = malzeme.duplicate()
	_parlak_malzeme.set_shader_parameter("parlama", 1.0)
	_raf_malzemesi = malzeme.duplicate()
	_govde = MeshInstance3D.new()
	_govde.mesh = AracTurleri.govde(kayit.tur)
	_govde.material_override = malzeme
	add_child(_govde)
	for kimlik: String in kayit.parcalar:
		if kayit.uzerinde_mi(kimlik):
			_parca_tak(kimlik)


func _parca_tak(kimlik: String) -> Node3D:
	var pivot := parca_yap(kayit.tur, kimlik, malzeme)
	add_child(pivot)
	_parcalar[kimlik] = pivot
	return pivot


func yukseklik() -> float:
	return AracTurleri.yukseklik(kayit.tur)


# --- Branda ve restorasyon --------------------------------------------------------------

## Gormeden alinan arac brandayla gelir.
func ortu() -> void:
	_branda = MakineModeli.branda().dugum()
	add_child(_branda)


func ortuyu_ac() -> void:
	if _branda == null:
		return
	var b := _branda
	_branda = null
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector3(1.05, 0.92, 1.05), 0.18)
	t.tween_property(b, "position", Vector3(-3.4, 2.6, -1.0), 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(b, "rotation", Vector3(0.5, 0.8, 1.3), 0.75)
	t.parallel().tween_property(b, "scale", Vector3(0.7, 0.25, 0.7), 0.75)
	t.tween_property(b, "scale", Vector3.ONE * 0.01, 0.2)
	t.tween_callback(b.queue_free)


## Pas silinir, eksik parcalar sirayla yerine oturur. Yeni takilan parca varsa kimligi doner.
func restore_goster(oran: float) -> String:
	malzeme.set_shader_parameter("pas", lerpf(kayit.pas(), -0.7, smoothstep(0.1, 0.95, oran)))
	malzeme.set_shader_parameter("cila", smoothstep(0.45, 1.0, oran))
	var eksik := kayit.parcalar.keys().filter(func(k: String) -> bool: return kayit.parcalar[k]["eksik"])
	for i in eksik.size():
		if oran >= 0.2 + 0.6 * i / eksik.size() and not _parcalar.has(eksik[i]):
			var p := _parca_tak(eksik[i])
			var yer := p.position
			p.position = yer + disari(eksik[i]) * 0.8
			p.create_tween().tween_property(p, "position", yer, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			return eksik[i]
	return ""


## Mentesesi orijinde olan tek parca dugumu.
static func parca_yap(tur: String, kimlik: String, m: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = AracTurleri.yerlesim(tur, kimlik)["pivot"]
	var d := MeshInstance3D.new()
	d.mesh = AracTurleri.parca(tur, kimlik)
	d.material_override = m
	d.position = -pivot.position
	pivot.add_child(d)
	return pivot


func isaret_yeri(kimlik: String) -> Vector3:
	return to_global(AracTurleri.yerlesim(kayit.tur, kimlik)["isaret"])


func sivi_isareti(ad: String) -> Vector3:
	return to_global(AracTurleri.model(kayit.tur).SIVI_ISARET[ad])


func sivi_yeri(ad: String) -> Vector3:
	return to_global(AracTurleri.model(kayit.tur).SIVI_YERI[ad])


func disari(kimlik: String) -> Vector3:
	return (AracTurleri.yerlesim(kayit.tur, kimlik)["disari"] as Vector3).normalized()


## Ustanin bu is icin duracagi yer (yerde).
func usta_yeri(kimlik: String) -> Vector3:
	var y: Vector3
	if kayit.tur in ["binek", "taksi"] and USTA_YERI.has(kimlik):
		y = USTA_YERI[kimlik]
	elif kayit.sivilar.has(kimlik):
		var i := AracTurleri.model(kayit.tur).SIVI_ISARET[kimlik] as Vector3
		y = Vector3(1.55 if i.x >= 0.0 else -1.55, 0, clampf(i.z - 0.6 * signf(i.z), -2.6, 2.6))
	elif absf(AracTurleri.yerlesim(kayit.tur, kimlik)["isaret"].x) < 0.6:
		# Ortadaki isler: uctaysa onunde ya da arkasinda, degilse yaninda durur
		var i: Vector3 = AracTurleri.yerlesim(kayit.tur, kimlik)["isaret"]
		y = Vector3(1.35, 0, signf(i.z) * 2.75) if absf(i.z) > 1.9 else Vector3(1.55 if i.x >= 0.0 else -1.55, 0, i.z - 0.7)
	else:
		# Isin biraz arkasinda dursun ki sokulen parca ekranda gorunsun
		var i: Vector3 = AracTurleri.yerlesim(kayit.tur, kimlik)["isaret"]
		y = Vector3(signf(i.x) * 1.55, 0, i.z - 0.95)
	return Vector3(global_position.x + y.x, 0, global_position.z + y.z)


## Secilen parcayi hafifce parlatir.
func parlat(kimlik: String) -> void:
	if _parlayan == kimlik:
		return
	_malzeme_ver(_parlayan, malzeme)
	_parlayan = kimlik
	_malzeme_ver(kimlik, _parlak_malzeme)


func _malzeme_ver(kimlik: String, m: Material) -> void:
	if _parcalar.has(kimlik):
		(_parcalar[kimlik].get_child(0) as MeshInstance3D).material_override = m


## Sokum ilerlemesini gosterir: once mentese acilir, sonra parca gevseyip sallanir.
func ilerleme_goster(kimlik: String, oran: float, calisiyor: bool) -> void:
	if not _parcalar.has(kimlik):
		return
	var y: Dictionary = AracTurleri.yerlesim(kayit.tur, kimlik)
	var pivot: Node3D = _parcalar[kimlik]
	var acilma := smoothstep(0.0, 0.35, oran)
	var taban := Basis.IDENTITY
	if y["mentese"] != Vector3.ZERO:
		taban = Basis(y["mentese"], deg_to_rad(y["aci"]) * acilma)
	var titreme := 0.0
	if calisiyor:
		titreme = sin(Time.get_ticks_msec() * 0.045) * (0.006 + 0.014 * oran)
	var cikis := disari(kimlik) * (0.10 * smoothstep(0.35, 1.0, oran))
	if y.has("vinc"):
		cikis = Vector3(0, (0.95 - lift_yuksekligi * 0.9) * smoothstep(0.45, 1.0, oran), 0)
		if oran > 0.45:
			titreme *= 2.0
	pivot.position = y["pivot"] + cikis
	pivot.basis = taban * Basis(Vector3(0.3, 0.2, 1).normalized(), titreme)


## Parcayi arabadan koparip cagirana verir (dunya konumu korunur).
func parca_al(kimlik: String, yeni_kok: Node3D) -> Node3D:
	parlat("")
	_malzeme_ver(kimlik, _raf_malzemesi)
	var pivot: Node3D = _parcalar[kimlik]
	_parcalar.erase(kimlik)
	pivot.reparent(yeni_kok, true)
	return pivot


func parca_dugumu(kimlik: String) -> Node3D:
	return _parcalar.get(kimlik)


func ez(oran: float, plaka_y: float, sikma: Vector2) -> void:
	malzeme.set_shader_parameter("ezme", oran)
	malzeme.set_shader_parameter("plaka_y", plaka_y)
	malzeme.set_shader_parameter("sikma", sikma)

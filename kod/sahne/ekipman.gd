class_name Ekipman
extends Node3D
## Sahadaki butun yukseltilebilir ekipman. Seviyeye gore modeli degistirir, yenisini gosterisle kurar.

var pres: Pres
var raf: Raf
var lift: Lift
var forklift: Forklift
var usta: Usta
var kendi: KendiCekici
var hat: Hat
var firin: Firin
var _sube: MeshInstance3D
var _sube_bomu: MeshInstance3D
## Isciler; ise alinana kadar null
var sokumcu: Usta
var presci: Usta
var satisci: Usta
var _saha: Node3D
var _genis := false
var _sabit: Dictionary = {}
## metal -> {kok, kasa, yigin, olcu}
var _kasalar: Dictionary = {}


func _ready() -> void:
	_saha = SahaModeli.kur()
	add_child(_saha)
	hat = Hat.new()
	add_child(hat)
	firin = Firin.new()
	firin.position = Yerler.FIRIN
	add_child(firin)
	pres = Pres.new()
	pres.position = Yerler.PRES
	add_child(pres)
	raf = Raf.new()
	raf.position = Yerler.RAF
	add_child(raf)
	lift = Lift.new()
	lift.position = Yerler.SOKUM
	add_child(lift)
	forklift = Forklift.new()
	forklift.position = Yerler.FORKLIFT_PARK
	add_child(forklift)
	kendi = KendiCekici.new()
	kendi.position = Yerler.CEKICI_PARK
	add_child(kendi)
	for ad: String in ["aletler", "sivi", "toplama"]:
		var d := MeshInstance3D.new()
		d.position = {"aletler": Yerler.ALETLER, "sivi": Yerler.SIVI_UNITESI, "toplama": Yerler.TOPLAMA}[ad]
		add_child(d)
		_sabit[ad] = d
	(_sabit["aletler"] as Node3D).rotation.y = 0.25
	var i := 0
	for metal: String in Piyasa.metaller():
		var kok := Node3D.new()
		kok.position = Yerler.KASALAR[i]
		add_child(kok)
		var yazi := Label3D.new()
		yazi.font = Stil.kalin()
		yazi.font_size = 64
		yazi.pixel_size = 0.0032
		yazi.outline_size = 0
		yazi.modulate = Color(0.13, 0.11, 0.08)
		yazi.text = tr(Piyasa.metaller()[metal]["ad"]).replace("i", "İ").to_upper()
		var kasa := MeshInstance3D.new()
		var yigin := MeshInstance3D.new()
		for d: Node3D in [kasa, yigin, yazi]:
			kok.add_child(d)
		_kasalar[metal] = {"kok": kok, "kasa": kasa, "yigin": yigin, "yazi": yazi, "olcu": Vector3.ONE}
		i += 1


func kur(ad: String, seviye: int) -> void:
	match ad:
		"cekici", "cekici_motor", "cekici_vinc":
			kendi.seviye_ver(ad, seviye)
		"shredder":
			hat.seviye_ver(ad, seviye)
			_arsayi_buyut(seviye > 0)
		"ayirici", "kepce":
			hat.seviye_ver(ad, seviye)
		"firin":
			firin.seviye_ver(seviye)
		"sube":
			_subeyi_kur(seviye)
		"isci_sokum":
			sokumcu = _isci(sokumcu, seviye, Yerler.SOKUMCU_PARK, Vector3(0, 0, 6), Color(0.86, 0.42, 0.14), Color(0.95, 0.95, 0.92))
		"isci_pres":
			presci = _isci(presci, seviye, Yerler.PRESCI, Yerler.PRES, Color(0.24, 0.46, 0.34), Color(0.90, 0.26, 0.18))
		"isci_satis":
			var yeni := satisci == null
			satisci = _isci(satisci, seviye, Yerler.SATISCI, Vector3(0, 0, 12), Color(0.42, 0.28, 0.50), Color(0.26, 0.60, 0.86))
			if yeni and satisci != null:
				var masa := HatModeli.satis_masasi().dugum()
				masa.position = Yerler.SATISCI + Vector3(-0.35, 0, 0.62)
				masa.rotation.y = -0.45
				add_child(masa)
		"pres":
			pres.seviye_ver(seviye)
		"raf":
			raf.seviye_ver(seviye)
		"lift":
			lift.kur(seviye)
		"forklift":
			forklift.kur(seviye)
		"kasa":
			_kasalari_kur(seviye)
		"aletler":
			_sabit[ad].mesh = EkipmanModeli.aletler(seviye).mesh()
			if usta != null:
				usta.alet_ver(seviye)
		"sivi":
			_sabit[ad].mesh = EkipmanModeli.sivi_unitesi(seviye).mesh() if seviye > 0 else null
		"toplama":
			_sabit[ad].mesh = EkipmanModeli.toplama(seviye).mesh()


## Ikinci hurdalik cekici cebinin sagindaki arsada kendi basina calisir.
func _subeyi_kur(seviye: int) -> void:
	if seviye == 0:
		return
	if _sube == null:
		_sube = MeshInstance3D.new()
		_sube.material_override = Kalip.malzeme()
		_sube.position = Yerler.SUBE
		add_child(_sube)
		_sube_bomu = FirinModeli.sube_bomu().dugum()
		_sube_bomu.position = Vector3(0.4, 3.4, 0.2)
		_sube.add_child(_sube_bomu)
		var yazi := Label3D.new()
		yazi.text = tr("SUBE_TABELA")
		yazi.font = Stil.kalin()
		yazi.font_size = 130
		yazi.pixel_size = 0.0045
		yazi.outline_size = 0
		yazi.modulate = Color(0.16, 0.13, 0.10)
		yazi.position = Vector3(-3.0, 3.1, -Yerler.SUBE_YARI.y + 2.68)
		_sube.add_child(yazi)
		var renk := Color(0.24, 0.46, 0.56)
		var kamyon := MakineModeli.kamyon(renk).dugum()
		kamyon.position = Vector3(0, 0, 4.4)
		kamyon.add_child(MakineModeli.acik_kasa(renk).dugum())
		_sube.add_child(kamyon)
	_sube.mesh = FirinModeli.sube(seviye - 1).mesh()


func _process(_delta: float) -> void:
	if _sube_bomu != null:
		_sube_bomu.rotation.y = sin(Time.get_ticks_msec() * 0.0005) * 1.3 + 1.2


func _isci(eski: Usta, seviye: int, yer: Vector3, bak: Vector3, tulum: Color, baret: Color) -> Usta:
	if seviye == 0:
		return null
	if eski == null:
		eski = Usta.new()
		eski.tulum = tulum
		eski.baret = baret
		eski.position = yer
		add_child(eski)
		eski.git(yer, bak)
	eski.alet_ver(seviye)
	return eski


## Shredder ile arsa sola buyur, metal kasalari hattin ucuna tasinir.
func _arsayi_buyut(genis: bool) -> void:
	if genis == _genis:
		return
	_genis = genis
	_saha.queue_free()
	_saha = SahaModeli.kur(genis)
	add_child(_saha)
	var i := 0
	for metal: String in _kasalar:
		_kasalar[metal]["kok"].position = (Yerler.HAT_KASALAR if genis else Yerler.KASALAR)[i]
		i += 1


func _kasalari_kur(seviye: int) -> void:
	for metal: String in _kasalar:
		var k: Dictionary = _kasalar[metal]
		var renk := Color.html(Piyasa.metaller()[metal]["renk"])
		var olcu := EkipmanModeli.KASA_OLCU[seviye]
		k["olcu"] = olcu
		k["kasa"].mesh = EkipmanModeli.metal_kasasi(seviye, renk.lightened(0.25)).mesh()
		k["yigin"].mesh = EkipmanModeli.metal_yigini(metal, renk, olcu).mesh()
		# Yazi plakaya sigsin: uzun metal adi kuculur
		var y: Label3D = k["yazi"]
		var genislik := Stil.kalin().get_string_size(y.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
		y.pixel_size = minf(0.0034 + seviye * 0.0004, olcu.x * 0.64 / genislik)
		k["yazi"].position = Vector3(0, 0.27 if seviye == 0 else olcu.y * 0.5 + 0.12, olcu.z * 0.5 + (0.045 if seviye == 0 else 0.08))


## Kasalarin dolulugunu gosterir.
func kasalari_doldur(isletme: Isletme) -> void:
	firin.doldur(isletme)
	for metal: String in _kasalar:
		var k: Dictionary = _kasalar[metal]
		var oran: float = isletme.metaller[metal] / isletme.kasa_kapasitesi(metal)
		var y: MeshInstance3D = k["yigin"]
		y.visible = oran > 0.001
		var boy: float = k["olcu"].y * lerpf(0.30, 1.12, minf(1.0, oran))
		if y.visible:
			y.create_tween().tween_property(y, "scale:y", boy, 0.3)


func kasa_yeri(metal: String) -> Vector3:
	return _kasalar[metal]["kok"].global_position + Vector3(0, _kasalar[metal]["olcu"].y * 0.8, 0)


## Kurulumda kameranin bakacagi yer: {hedef, uzaklik, yaw}
func bakis(ad: String) -> Dictionary:
	match ad:
		"aletler":
			return {"hedef": Yerler.ALETLER + Vector3(-0.4, 0.9, 0), "uzaklik": 17.0, "yaw": 30.0}
		"lift":
			return {"hedef": Yerler.SOKUM + Vector3(0, 0.6, 0), "uzaklik": 19.0, "yaw": 48.0}
		"sivi":
			return {"hedef": Yerler.SIVI_UNITESI + Vector3(-0.5, 0.8, -0.6), "uzaklik": 18.0, "yaw": 25.0}
		"pres":
			return {"hedef": Yerler.PRES + Vector3(0.6, 1.8, 0), "uzaklik": 27.0, "yaw": 30.0}
		"raf":
			return {"hedef": Yerler.RAF + Vector3(0, 1.8, 2.2), "uzaklik": 34.0, "yaw": 42.0}
		"forklift":
			return {"hedef": Yerler.FORKLIFT_PARK + Vector3(-0.6, 0.6, -1.4), "uzaklik": 20.0, "yaw": 35.0}
		"shredder":
			return {"hedef": Yerler.SHREDDER + Vector3(1.0, 1.6, 2.6), "uzaklik": 37.0, "yaw": 30.0}
		"kepce":
			return {"hedef": Yerler.KEPCE + Vector3(0, 3.0, 0), "uzaklik": 31.0, "yaw": 30.0}
		"firin":
			return {"hedef": Yerler.FIRIN + Vector3(1.4, 1.6, 0), "uzaklik": 30.0, "yaw": 26.0}
		"sube":
			return {"hedef": Yerler.SUBE + Vector3(0, 0.6, 0.6), "uzaklik": 50.0, "yaw": 26.0}
		"ayirici":
			return {"hedef": Yerler.AYIRICI + Vector3(0, 1.4, 0), "uzaklik": 24.0, "yaw": 30.0}
		"isci_sokum":
			return {"hedef": Yerler.SOKUM + Vector3(-0.6, 0.8, 0.8), "uzaklik": 19.0, "yaw": 20.0}
		"isci_pres":
			return {"hedef": Yerler.PRESCI + Vector3(-0.4, 0.9, 0), "uzaklik": 16.0, "yaw": 35.0}
		"isci_satis":
			return {"hedef": Yerler.SATISCI + Vector3(0, 0.9, 0), "uzaklik": 16.0, "yaw": 15.0}
		"kasa":
			if _genis:
				return {"hedef": Yerler.HAT_KASALAR[1] + Vector3(0, 0.8, -0.8), "uzaklik": 21.0, "yaw": 24.0}
			return {"hedef": Yerler.KASALAR[1] + Vector3(0, 0.6, 0), "uzaklik": 17.0, "yaw": 22.0}
	if ad.begins_with("cekici"):
		return {"hedef": Yerler.CEKICI_PARK + Vector3(0, 1.1, 3.6), "uzaklik": 27.0, "yaw": 38.0}
	return {"hedef": Yerler.TOPLAMA + Vector3(0.8, 0.9, 0), "uzaklik": 18.0, "yaw": 20.0}


func _dugumler(ad: String) -> Array[Node3D]:
	match ad:
		"shredder", "ayirici", "kepce":
			return hat.parcalar(ad)
		"isci_sokum", "isci_pres", "isci_satis":
			var u: Usta = {"isci_sokum": sokumcu, "isci_pres": presci, "isci_satis": satisci}[ad]
			var l: Array[Node3D] = []
			if u != null:
				l.append(u)
			return l
		"firin":
			return [firin]
		"sube":
			var l: Array[Node3D] = []
			if _sube != null:
				l.append(_sube)
			return l
		"pres":
			return [pres]
		"raf":
			return [raf]
		"lift":
			return [lift]
		"forklift":
			return [forklift]
		"kasa":
			var l: Array[Node3D] = []
			for m: String in _kasalar:
				l.append(_kasalar[m]["kok"])
			return l
	if ad.begins_with("cekici"):
		return [kendi]
	return [_sabit[ad]]


## Yeni ekipman yukaridan iner, yere vurur, toz kalkar.
func gosterisle_kur(ad: String, seviye: int) -> void:
	var ilk := seviye == 1 and ad in ["lift", "sivi", "forklift", "shredder", "isci_sokum", "isci_pres", "isci_satis", "firin", "sube"]
	if ilk and (ad.begins_with("isci") or ad == "sube"):
		kur(ad, seviye)
	var liste := _dugumler(ad)
	if not ilk:
		var t := create_tween().set_parallel()
		for d in liste:
			t.tween_property(d, "scale", Vector3(1.06, 0.82, 1.06), 0.16)
		await t.finished
	for d in liste:
		Efekt.toz(self, d.global_position + Vector3(0, 0.3, 0), 0.9, 16)
	kur(ad, seviye)
	if ad == "lift":
		# Aracin altinda yerden acilir
		lift.scale = Vector3(1, 0.05, 1)
		var l := create_tween()
		l.tween_property(lift, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await l.finished
		Efekt.parilti(self, lift.global_position + Vector3(1.4, 0.8, 0))
		return
	var g := create_tween().set_parallel()
	for i in liste.size():
		var d := liste[i]
		d.scale = Vector3(0.9, 1.15, 0.9)
		var y := d.position.y
		d.position.y = y + 1.6
		g.tween_property(d, "position:y", y, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(i * 0.12)
		g.tween_property(d, "scale", Vector3.ONE, 0.55).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT).set_delay(0.34 + i * 0.12)
	await get_tree().create_timer(0.36).timeout
	for d in liste:
		Efekt.toz(self, d.global_position + Vector3(0, 0.1, 0), 1.0, 20)
		Efekt.parilti(self, d.global_position + Vector3(0, 1.0, 0))
	await g.finished

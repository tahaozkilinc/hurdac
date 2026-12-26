class_name Oyun
extends Node3D
## Oyunun akisi: arac gelir, pazarlik, indirme, sivi, sokum, pres, balya, satis.
## Kurallar Isletme de, ekipman gorunumu Ekipman da; burasi ikisini sirayla calistirir ve kaydeder.

enum Durum { BOS, GELIYOR, TEKLIF, INIYOR, SOKUM, PRESE_GIDIYOR, PRES, BALYA }

const KAYIT_ARASI := 2.0
const DUZENLI_KAYIT := 15.0

var isletme: Isletme
var durum := Durum.BOS
var arayuz: Arayuz
var kamera: OyunKamerasi

var _arac: Arac
var _pazarlik: Pazarlik
var _cekici: Cekici
var _alici: Alici
var _usta: Usta
var _ekipman: Ekipman
var _raf: Raf
var _pres: Pres
var _lift: Lift
var _forklift: Forklift
var _vagonet: Node3D
var _vinc: Node3D
var _zincir: MeshInstance3D
var _tava: Node3D
var _akinti: MeshInstance3D
var _akinti_rengi: StandardMaterial3D
var _variller: Dictionary = {}
var _balyalar: Array[Node3D] = []
var _civatalar: Array[MeshInstance3D] = []

var _yakin := false
var _tutulan := ""
var _tutulan_sivi := false
var _pres_basili := false
var _pres_orani := 0.0
var _cam_kirildi := false
var _yol_mesgul := false
var _satis_suruyor := false
var _efekt_sayaci := 0.0
var _geri_zamani := -10000
## Yeni ekipman kurulurken kamera oradadir; akis bitmesini bekler.
var _kuruluyor := false
var _ucan_hurda := 0
var _hortum: MeshInstance3D
var _raf_malzemeleri: Dictionary = {}

var _kayit: Kayit
var _kirli := false
var _kayit_sayaci := 0.0
var _son_kayit_ani := 0.0
## Testler sahneyi yeniden yuklemek yerine kendi islerini baglar.
var yeniden_baslat := func() -> void: get_tree().reload_current_scene()


func _ready() -> void:
	TranslationServer.set_locale("tr")
	var tohum := int(_arg("tohum", "-1"))
	# Tohumlu test kosulari oyuncunun kaydina dokunmaz
	_kayit = Kayit.new(_arg("kayit", "kayit" if tohum < 0 else ""))
	isletme = Isletme.new(tohum)
	var eski := _kayit.oku()
	if eski.get("isletme") is Dictionary:
		isletme.yukle(eski["isletme"])
	Ortam.kur(self)
	add_child(Basarim.new())
	_saha_kur()
	_stogu_diz()
	kamera = OyunKamerasi.new()
	add_child(kamera)
	kamera.make_current()
	arayuz = Arayuz.new()
	add_child(arayuz)
	arayuz.pencereler.isletme = isletme
	_bagla()
	arayuz.para_goster(isletme.para, true)
	arayuz.stok_goster(isletme)
	if isletme.arac != null:
		_aractan_devam()
	else:
		_yeni_arac()
	_kayit.oturum_yedegi()
	match _kayit.kaynak:
		Kayit.Kaynak.YEDEK:
			arayuz.bildir(tr("BILDIRIM_YEDEK"), Stil.SARI, 3.5)
		Kayit.Kaynak.BOZUK:
			arayuz.bildir(tr("BILDIRIM_KAYIT_BOZUK"), Stil.KIRMIZI, 3.5)
	if not eski.is_empty():
		_kayit_saatini_yaz(float(eski.get("zaman", 0.0)))
		_ara_bitti(float(eski.get("zaman", 0.0)))


## Test ayarlari: "-- --tohum=5 --kayit=deneme"
static func _arg(ad: String, yoksa: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % ad):
			return a.trim_prefix("--%s=" % ad)
	return yoksa


func _saha_kur() -> void:
	add_child(SahaModeli.kur())
	_ekipman = Ekipman.new()
	add_child(_ekipman)
	_pres = _ekipman.pres
	_raf = _ekipman.raf
	_lift = _ekipman.lift
	_forklift = _ekipman.forklift
	_vagonet = MakineModeli.vagonet().dugum()
	_vagonet.position = Yerler.SOKUM
	add_child(_vagonet)
	_vinc = MakineModeli.motor_vinci().dugum()
	_vinc.position = Yerler.VINC_PARK
	_vinc.rotation.y = Yerler.VINC_ACI
	add_child(_vinc)
	var i := 0
	for ad: String in Veri.sivilar():
		var v := MakineModeli.varil(Color.html(Veri.sivilar()[ad]["renk"])).dugum()
		v.position = Yerler.VARILLER + Vector3(i * 0.78, 0, 0)
		add_child(v)
		_variller[ad] = v
		i += 1
	_tava = MakineModeli.tava().dugum()
	_tava.visible = false
	add_child(_tava)
	_akinti = _silindir(0.035)
	_akinti_rengi = _akinti.material_override
	_zincir = _silindir(0.03)
	(_zincir.material_override as StandardMaterial3D).albedo_color = Color(0.25, 0.25, 0.27)
	_usta = Usta.new()
	_usta.position = Yerler.USTA_PARK
	add_child(_usta)
	_usta.git(Yerler.USTA_PARK, Vector3(0, 0, 6))
	_ekipman.usta = _usta
	_hortum = MeshInstance3D.new()
	add_child(_hortum)
	_cekici = Cekici.new()
	_cekici.position = Vector3(40, 0, Yerler.YOL_Z)
	add_child(_cekici)
	_alici = Alici.new()
	_alici.position = Vector3(40, 0, Alici.Z)
	add_child(_alici)


## Ekipmani seviyesine gore kurar; kayittan gelen parca, balya ve metalleri yerine koyar.
func _stogu_diz() -> void:
	for ad: String in isletme.seviyeler:
		_ekipman.kur(ad, isletme.seviyeler[ad])
	for p in isletme.raf:
		var d := _raf_parcasi(p)
		add_child(d)
		_raf.yerlestir(d, AracModeli.YERLESIM[p["kimlik"]]["disari"], p["no"], true)
	for i in isletme.balyalar.size():
		var b := _balya_yap(isletme.balyalar[i])
		add_child(b)
		b.position = Yerler.balya_yeri(i)
		_balyalar.append(b)
	_ekipman.kasalari_doldur(isletme)


func _raf_parcasi(p: Dictionary) -> Node3D:
	var anahtar := "%s_%.1f" % [p["renk"], p["pas"]]
	if not _raf_malzemeleri.has(anahtar):
		_raf_malzemeleri[anahtar] = AracModeli.arac_malzemesi(Color.html(p["renk"]), p["pas"])
	return Arac.parca_yap(p["kimlik"], _raf_malzemeleri[anahtar])


func _balya_yap(b: Dictionary) -> MeshInstance3D:
	return MakineModeli.balya(Color.html(b["renk"]).darkened(0.08), b["tohum"]).dugum()


func _silindir(r: float) -> MeshInstance3D:
	var d := MeshInstance3D.new()
	var s := CylinderMesh.new()
	s.top_radius = r
	s.bottom_radius = r
	s.height = 1.0
	s.radial_segments = 6
	s.rings = 0
	d.mesh = s
	d.material_override = StandardMaterial3D.new()
	d.visible = false
	add_child(d)
	return d


func _bagla() -> void:
	isletme.para_degisti.connect(func(yeni: int, _fark: int) -> void:
		arayuz.para_goster(yeni)
		_degisti())
	isletme.stok_degisti.connect(func() -> void:
		arayuz.stok_goster(isletme)
		if _ucan_hurda == 0:
			_ekipman.kasalari_doldur(isletme)
		_degisti())
	isletme.piyasa.degisti.connect(func() -> void: arayuz.pencereler.yenile())
	isletme.piyasa.haber.connect(func(metal: String, yukari: bool) -> void:
		arayuz.bildir(tr("HABER_YUKARI" if yukari else "HABER_ASAGI") % tr(Piyasa.metaller()[metal]["ad"]), Stil.YESIL if yukari else Stil.SARI, 3.0))
	arayuz.dokunma.basildi.connect(_basildi)
	arayuz.dokunma.suruklendi.connect(_suruklendi)
	arayuz.dokunma.birakildi.connect(_birakildi)
	arayuz.al_basildi.connect(_al)
	arayuz.teklif_secildi.connect(_teklif)
	arayuz.gec_basildi.connect(_gec)
	arayuz.araca_git_basildi.connect(_yaklas)
	arayuz.geri_basildi.connect(_uzaklas)
	arayuz.diger_yan_basildi.connect(func() -> void: kamera.yaw += 100.0)
	arayuz.prese_basildi.connect(_prese_iste)
	arayuz.pres_tutuldu.connect(func(b: bool) -> void: _pres_basili = b)
	arayuz.pencere_istendi.connect(_pencere_ac)
	arayuz.pencereler.satis_secildi.connect(_sat)
	arayuz.pencereler.ayir_secildi.connect(_ayir)
	arayuz.pencereler.yukselt_secildi.connect(_yukselt)
	arayuz.pencereler.yeni_oyun_secildi.connect(_bastan)


func _pencere_ac(ad: String) -> void:
	if not _kuruluyor:
		arayuz.pencereler.ac(ad)


## Para veya stok degisti: dugmeler tazelenir, kayit siraya girer.
func _degisti() -> void:
	_kirli = true
	_genel_guncelle()
	arayuz.pencereler.yenile()


func _notification(ne: int) -> void:
	# Android geri tusu: once pencere, sonra yakin gorunum kapanir; genel gorunumde iki kez basinca cikar
	if ne == NOTIFICATION_WM_GO_BACK_REQUEST:
		if arayuz.pencere_acik():
			arayuz.pencereleri_kapat()
		elif _yakin:
			_uzaklas()
		elif Time.get_ticks_msec() - _geri_zamani < 2500:
			_kaydet()
			get_tree().quit()
		else:
			_geri_zamani = Time.get_ticks_msec()
			arayuz.bildir(tr("BILDIRIM_CIKIS"), Stil.SARI)
	elif ne == NOTIFICATION_APPLICATION_PAUSED:
		_pres_basili = false
		_kaydet()
	elif ne == NOTIFICATION_APPLICATION_RESUMED:
		if _son_kayit_ani > 0.0:
			_ara_bitti(_son_kayit_ani)
	elif ne == NOTIFICATION_APPLICATION_FOCUS_OUT or ne == NOTIFICATION_WM_CLOSE_REQUEST:
		_kaydet()


# --- Kayit ---------------------------------------------------------------------------

func _kaydet() -> void:
	if _kayit == null or not _kayit.acik() or arayuz == null:
		return
	_kirli = false
	_kayit_sayaci = 0.0
	_son_kayit_ani = Time.get_unix_time_from_system()
	if _kayit.yaz({"surum": 1, "zaman": _son_kayit_ani, "isletme": isletme.sozluge()}):
		_kayit_saatini_yaz(_son_kayit_ani)


func _kayit_saatini_yaz(an: float) -> void:
	var dilim := int(Time.get_time_zone_from_system()["bias"]) * 60
	arayuz.pencereler.son_kayit = Time.get_time_string_from_unix_time(int(an) + dilim).left(5)


## Oyun kapaliyken ya da arkadayken gecen sure: piyasa yurur, toplama noktasi doldurulur.
func _ara_bitti(eski_an: float) -> void:
	var gecen := Time.get_unix_time_from_system() - eski_an
	if gecen <= 1.0:
		return
	isletme.piyasa.uzun_ara(gecen)
	var gelir := isletme.kapali_gelir(gecen)
	if gelir > 0:
		isletme.gelir_ekle(gelir)
		arayuz.pencereler.donus(gecen, gelir)
	_kaydet()


func _bastan() -> void:
	_kayit.sil()
	# Kapanirken eski oyun yeniden yazilmasin
	_kayit = null
	yeniden_baslat.call()


## Kayitta alinmis arac varsa indirilmis halde, sokum kaldigi yerden surer.
func _aractan_devam() -> void:
	_arac = Arac.new()
	add_child(_arac)
	_arac.kur(isletme.arac)
	_arac.position = Yerler.SOKUM + Vector3(0, Yerler.VAGONET_Y, 0)
	_lift.kaldir(_arac, true)
	for kimlik: String in isletme.arac.parcalar:
		if isletme.arac.parcalar[kimlik]["ilerleme"] > 0.0:
			_arac.ilerleme_goster(kimlik, isletme.arac.parcalar[kimlik]["ilerleme"], false)
	durum = Durum.SOKUM
	arayuz.sivilari_goster(isletme.arac)
	arayuz.panel_ac("genel")
	_genel_guncelle()
	_ipucu_guncelle()


# --- Gelis ve pazarlik ------------------------------------------------------------

func _yeni_arac() -> void:
	durum = Durum.GELIYOR
	var ilk_kez: bool = isletme.istatistik["arac"] > 0 and isletme.alinabilir_yukseltme_sayisi() > 0 and isletme.seviyeler.values().max() == 0
	arayuz.ipucu("IPUCU_YUKSELT" if ilk_kez else "IPUCU_GELIYOR")
	_genel_guncelle()
	if not _kuruluyor:
		arayuz.panel_ac("genel")
	var kayit := isletme.yeni_arac()
	_arac = Arac.new()
	add_child(_arac)
	_arac.kur(kayit)
	await _yol_al()
	await _cekici.gel(_arac)
	_yol_mesgul = false
	await _kurulum_bitsin()
	_pazarlik = Pazarlik.new(kayit)
	durum = Durum.TEKLIF
	_teklife_bak()


func _teklife_bak() -> void:
	kamera.git(Vector3(0, 0.8, 5.4), 26.0, 32.0, 34.0, 0.35)
	arayuz.ipucu("IPUCU_TEKLIF")
	_teklif_goster()


func _kurulum_bitsin() -> void:
	while _kuruluyor:
		await get_tree().create_timer(0.1).timeout


## Cekici ile alici kamyonu yolu ayni anda kullanmasin.
func _yol_al() -> void:
	while _yol_mesgul:
		await get_tree().create_timer(0.2).timeout
	_yol_mesgul = true


func _teklif_goster() -> void:
	arayuz.teklif_goster(_pazarlik, isletme.para, isletme.pres_degeri(_pazarlik.arac), isletme.stok_degeri() > 0)


func _al() -> void:
	if durum != Durum.TEKLIF:
		return
	if not isletme.satin_al(_pazarlik.arac, _pazarlik.guncel_fiyat):
		if isletme.stok_degeri() > 0:
			arayuz.pencereler.ac("satis")
		else:
			arayuz.bildir(tr("BILDIRIM_PARA_YOK"), Stil.KIRMIZI)
		return
	_indir()


func _teklif(tutar: int) -> void:
	if durum != Durum.TEKLIF:
		return
	match _pazarlik.teklif_et(tutar):
		Pazarlik.Sonuc.KABUL:
			arayuz.bildir(tr("BILDIRIM_KABUL") % Stil.para(tutar))
			_al()
		Pazarlik.Sonuc.KARSI_TEKLIF:
			_teklif_goster()
		Pazarlik.Sonuc.VAZGECTI:
			arayuz.bildir(tr("BILDIRIM_KIZDI"), Stil.KIRMIZI)
			_gec()


func _gec() -> void:
	if durum != Durum.TEKLIF:
		return
	durum = Durum.GELIYOR
	arayuz.panel_ac("genel")
	_genel_guncelle()
	kamera.genel()
	await _yol_al()
	await _cekici.git()
	_yol_mesgul = false
	_arac.queue_free()
	_yeni_arac()


func _indir() -> void:
	durum = Durum.INIYOR
	arayuz.panel_ac("genel")
	_genel_guncelle()
	arayuz.ipucu("IPUCU_INIYOR")
	kamera.git(Vector3(0, 0.6, 2.4), 27.0, 38.0, 34.0)
	await _cekici.indir(_arac, self)
	_cekici_gonder()
	await _lift.kaldir(_arac)
	durum = Durum.SOKUM
	arayuz.sivilari_goster(isletme.arac)
	_genel_guncelle()
	_yaklas()


func _cekici_gonder() -> void:
	await _yol_al()
	await _cekici.git()
	_yol_mesgul = false


# --- Kamera ve dokunma ---------------------------------------------------------------

func _yaklas() -> void:
	if durum != Durum.SOKUM or _kuruluyor:
		return
	_yakin = true
	kamera.git(Yerler.SOKUM + Vector3(0, 0.75, 0), 17.0, 42.0, 33.0, 0.24)
	arayuz.panel_ac("sokum")
	arayuz.sokum_goster(isletme.arac, "", false)
	_ipucu_guncelle()


func _uzaklas() -> void:
	_birak()
	_yakin = false
	kamera.genel()
	arayuz.panel_ac("genel")
	_genel_guncelle()
	_ipucu_guncelle()


func _genel_guncelle() -> void:
	# Ilk arac alinmadan rozet cikmasin: oyuncu once oyunu gorsun
	arayuz.genel_guncelle(durum == Durum.SOKUM, isletme.alinabilir_yukseltme_sayisi() if isletme.istatistik["arac"] > 0 else 0)


func _ipucu_guncelle() -> void:
	if durum != Durum.SOKUM:
		return
	if isletme.arac.kalan_parca_sayisi() == 0:
		arayuz.ipucu("IPUCU_BITTI")
	elif not _yakin:
		arayuz.ipucu("IPUCU_ARACA_DOKUN")
	elif isletme.arac.dolu_sivilar().size() > 0:
		arayuz.ipucu("IPUCU_SIVI")
	elif arayuz.isaretler.liste.is_empty() and isletme.raf.size() > 0:
		arayuz.ipucu("IPUCU_DON")
	else:
		arayuz.ipucu("IPUCU_SOK")


func _basildi(yer: Vector2) -> void:
	if durum == Durum.PRES:
		_pres_basili = true
		return
	if durum != Durum.SOKUM or not _yakin:
		return
	var i := arayuz.isaretler.bul(yer)
	if i.is_empty():
		return
	if i["tur"] == "kilit":
		_once_soyle(i["kimlik"])
	elif i["tur"] == "parca" and not isletme.rafta_yer_var():
		_yer_ac("BILDIRIM_RAF_DOLU")
	else:
		_tut(i["kimlik"], i["tur"] == "sivi")


## Alan dolunca nedenini soyler ve satis penceresini acar.
func _yer_ac(neden: String) -> void:
	arayuz.bildir(tr(neden), Stil.KIRMIZI)
	if not _satis_suruyor:
		arayuz.pencereler.ac("satis")


func _once_soyle(kimlik: String) -> void:
	var adlar: PackedStringArray = []
	for o: String in isletme.arac.tanim()["parcalar"][kimlik]["once"]:
		if isletme.arac.uzerinde_mi(o):
			adlar.append(tr(Veri.parcalar()[isletme.arac.parcalar[o]["tur"]]["ad"]))
	arayuz.bildir(tr("BILDIRIM_ONCE") % ", ".join(adlar), Stil.SARI)


func _suruklendi(_yer: Vector2, fark: Vector2) -> void:
	if _tutulan != "" or durum == Durum.PRES or _kuruluyor:
		return
	if _yakin:
		kamera.cevir(fark)
	elif durum != Durum.TEKLIF:
		kamera.kaydir(fark, get_viewport().get_visible_rect().size)


func _birakildi(yer: Vector2, kisa: bool) -> void:
	_pres_basili = false
	_birak()
	if kisa and not _yakin and durum == Durum.SOKUM:
		var a := kamera.unproject_position(_arac.global_position + Vector3(0, 0.7, 0))
		if a.distance_to(yer) < 230.0:
			_yaklas()


# --- Sokum -----------------------------------------------------------------------------

func _tut(kimlik: String, sivi: bool) -> void:
	_tutulan = kimlik
	_tutulan_sivi = sivi
	arayuz.isaretler.tutulan = kimlik
	if sivi:
		_hortum_cek(kimlik)
	var yer := _arac.sivi_isareti(kimlik) if sivi else _arac.isaret_yeri(kimlik)
	_usta.git(_arac.usta_yeri(kimlik), yer)
	# Kamera isin oldugu tarafa gecsin ve yaklassin
	var yerel := yer - _arac.global_position
	var yaw := rad_to_deg(atan2(yerel.x * 1.6, yerel.z))
	if absf(yerel.x) < 0.65:
		yaw = 32.0 if yerel.z > 0.0 else 138.0
	else:
		yaw = signf(yerel.x) * clampf(absf(yaw), 38.0, 118.0)
	kamera.git((Yerler.SOKUM + Vector3(0, 0.75, 0)).lerp(yer, 0.6), 11.5, yaw, 30.0, 0.24)
	if not sivi:
		_arac.parlat(kimlik)
		_civata_tak(kimlik)
		if kimlik == "motor":
			_vinci_getir(true)
	arayuz.sokum_goster(isletme.arac, kimlik, sivi)


func _birak() -> void:
	if _tutulan == "":
		return
	if not _tutulan_sivi:
		_arac.parlat("")
		if isletme.arac != null and isletme.arac.uzerinde_mi(_tutulan):
			_arac.ilerleme_goster(_tutulan, isletme.arac.parcalar[_tutulan]["ilerleme"], false)
	_tutulan = ""
	arayuz.isaretler.tutulan = ""
	_usta.calisiyor = false
	_akinti.visible = false
	_tava.visible = false
	_hortum.visible = false
	_civatalari_topla()
	_kirli = true
	if isletme.arac != null and _yakin:
		# Ayni acidan aracin butununu goster ki siradaki parca secilebilsin
		kamera.git(Yerler.SOKUM + Vector3(0, 0.75, 0), 16.5, kamera.yaw, 33.0, 0.24)
		arayuz.sokum_goster(isletme.arac, "", false)
		_ipucu_guncelle()


func _process(delta: float) -> void:
	isletme.piyasa.ilerlet(delta)
	_kayit_sayaci += delta
	if _kayit_sayaci > (KAYIT_ARASI if _kirli else DUZENLI_KAYIT):
		_kaydet()
	if durum == Durum.SOKUM and _tutulan != "":
		if _tutulan_sivi:
			_sivi_ilerlet(delta)
		else:
			_sokum_ilerlet(delta)
	elif durum == Durum.PRES:
		_pres_ilerlet(delta)
	_isaretleri_guncelle()
	_zinciri_guncelle()


func _sokum_ilerlet(delta: float) -> void:
	if not _usta.vardi_mi():
		return
	_usta.calisiyor = true
	var kimlik := _tutulan
	var bitti := isletme.parca_sok(kimlik, delta)
	var oran: float = isletme.arac.parcalar[kimlik]["ilerleme"]
	_arac.ilerleme_goster(kimlik, oran, true)
	_civata_cevir(oran, delta)
	arayuz.sokum_goster(isletme.arac, kimlik, false)
	if not bitti:
		return
	var yer := _arac.isaret_yeri(kimlik)
	var deger := isletme.arac.parca_degeri(kimlik)
	_civatalari_topla()
	var parca := _arac.parca_al(kimlik, self)
	_raf.yerlestir(parca, _arac.disari(kimlik), isletme.raf[-1]["no"])
	Efekt.toz(self, yer, 0.3, 10)
	Efekt.parilti(self, yer)
	arayuz.ucan_yazi("+" + Stil.para(deger), kamera.unproject_position(yer), Stil.SARI)
	if kimlik == "motor":
		_vinci_getir(false)
		kamera.sars(0.25)
	arayuz.sivilari_goster(isletme.arac)
	_birak()


func _sivi_ilerlet(delta: float) -> void:
	if not _usta.vardi_mi():
		return
	_usta.calisiyor = true
	var ad := _tutulan
	var renk := Color.html(Veri.sivilar()[ad]["renk"])
	var agiz := _arac.sivi_yeri(ad)
	var once := isletme.sivi_litresi()
	var kalan := isletme.arac.dolu_sivilar()
	var bitti := isletme.sivi_bosalt(ad, delta)
	_tava.visible = isletme.seviyeler["sivi"] == 0
	_tava.position = Vector3(agiz.x, 0.12, agiz.z)
	var a := agiz
	var b := Vector3(agiz.x, 0.15, agiz.z)
	_akinti.visible = true
	_akinti_rengi.albedo_color = renk
	_akinti.position = (a + b) * 0.5
	var kalin := 1.0 + 0.25 * sin(Time.get_ticks_msec() * 0.03)
	_akinti.scale = Vector3(kalin, a.y - b.y, kalin)
	_efekt_sayaci += delta
	if _efekt_sayaci > 0.16:
		_efekt_sayaci = 0.0
		Efekt.sicrama(self, b, renk, 4)
	arayuz.sokum_goster(isletme.arac, ad, true)
	if not bitti:
		return
	arayuz.ucan_yazi("+%s L" % Stil.ondalik(isletme.sivi_litresi() - once), kamera.unproject_position(agiz), renk.lightened(0.35))
	for s in kalan:
		if not isletme.arac.sivilar[s]["bosaldi"]:
			continue
		var v: Node3D = _variller[s]
		Efekt.sicrama(self, v.position + Vector3(0, 1.0, 0), Color.html(Veri.sivilar()[s]["renk"]), 16)
		var t := v.create_tween()
		t.tween_property(v, "scale", Vector3(1.12, 0.88, 1.12), 0.1)
		t.tween_property(v, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	arayuz.sivilari_goster(isletme.arac)
	_birak()


## Emis unitesi varsa tapalara sivinin renginde hortum uzanir.
func _hortum_cek(kimlik: String) -> void:
	if isletme.seviyeler["sivi"] == 0:
		return
	var k := Kalip.new()
	var hepsi := isletme.etki("sivi", "hepsi_birden") > 0.0
	var i := 0
	for ad: String in (isletme.arac.dolu_sivilar() if hepsi else [kimlik] as Array[String]):
		var renk := Color.html(Veri.sivilar()[ad]["renk"]).lightened(0.1)
		var bas := Yerler.SIVI_UNITESI + Vector3(-0.55 + i * 0.52 if hepsi else 0.0, 0.35, 0.7 if hepsi else 0.35)
		var son := _arac.sivi_yeri(ad)
		var once := bas
		for j in 14:
			var x := (j + 1) / 14.0
			var p := bas.lerp(son, x)
			# Yerde kivrilarak gider, ucunda tapaya kalkar
			p.y = lerpf(bas.y, 0.05, minf(1.0, x * 6.0)) if x < 0.8 else lerpf(0.05, son.y - 0.05, (x - 0.8) / 0.2)
			p.z += sin(x * PI * 2.0 + i) * 0.35 * (1.0 - x)
			k.cubuk(once, p, 0.075, renk if j % 2 == 0 else renk.darkened(0.25))
			once = p
		i += 1
	_hortum.mesh = k.mesh()
	_hortum.material_override = Kalip.malzeme()
	_hortum.visible = true


# Civatalar: parcanin cevresinde belirir, sirayla cevrilip firlar.
func _civata_tak(kimlik: String) -> void:
	_civatalari_topla()
	var n := int(Veri.parcalar()[isletme.arac.parcalar[kimlik]["tur"]]["civata"])
	var yon := _arac.disari(kimlik)
	var yer := _arac.isaret_yeri(kimlik)
	var u := yon.cross(Vector3.UP if absf(yon.y) < 0.8 else Vector3.RIGHT).normalized()
	var w := yon.cross(u).normalized()
	var r := 0.12 if kimlik.begins_with("teker") else 0.21
	for i in n:
		var a := TAU * i / n + 0.4
		var c := MeshInstance3D.new()
		var s := CylinderMesh.new()
		s.top_radius = 0.032
		s.bottom_radius = 0.038
		s.height = 0.05
		s.radial_segments = 6
		s.rings = 0
		c.mesh = s
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.86, 0.80, 0.62)
		c.material_override = m
		add_child(c)
		c.global_transform = Transform3D(Basis(u, yon, u.cross(yon)), yer + (u * cos(a) + w * sin(a)) * r + yon * 0.02)
		_civatalar.append(c)


func _civata_cevir(oran: float, delta: float) -> void:
	var toplam := _civatalar.size()
	if toplam == 0:
		return
	for i in toplam:
		var c := _civatalar[i]
		if c == null:
			continue
		var bas := float(i) / toplam
		var son := float(i + 1) / toplam
		if oran >= son:
			_civatalar[i] = null
			_civata_firlat(c)
		elif oran >= bas:
			c.rotate_object_local(Vector3.UP, -delta * 22.0)
			c.translate_object_local(Vector3(0, delta * 0.05, 0))


func _civata_firlat(c: MeshInstance3D) -> void:
	Efekt.kivilcim(self, c.global_position, 6)
	var bas := c.global_position
	var hedef := bas + c.global_transform.basis.y * randf_range(0.5, 0.9) + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	hedef.y = 0.03
	var t := c.create_tween()
	t.tween_method(func(x: float) -> void:
		var p := bas.lerp(hedef, x)
		p.y += sin(x * PI) * 0.5
		c.global_position = p
		c.rotate_x(0.3), 0.0, 1.0, 0.45)
	t.tween_interval(0.5)
	t.tween_property(c, "scale", Vector3.ONE * 0.01, 0.2)
	t.tween_callback(c.queue_free)


func _civatalari_topla() -> void:
	for c in _civatalar:
		if c != null:
			c.queue_free()
	_civatalar.clear()


func _vinci_getir(gelsin: bool) -> void:
	var hedef := Vector3(0, 0, 3.05) if gelsin else Yerler.VINC_PARK
	var t := _vinc.create_tween()
	t.tween_property(_vinc, "position", hedef, 0.7).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(_vinc, "rotation:y", 0.0 if gelsin else Yerler.VINC_ACI, 0.7)


func _zinciri_guncelle() -> void:
	var motor: Node3D = _arac.parca_dugumu("motor") if is_instance_valid(_arac) else null
	_zincir.visible = motor != null and _vinc.position.distance_to(Vector3(0, 0, 3.05)) < 0.1
	if _zincir.visible:
		var ust := _vinc.to_global(Vector3(0, 2.32, -1.72))
		var alt := motor.global_position + Vector3(0, 0.22, 0)
		_zincir.position = (ust + alt) * 0.5
		_zincir.scale = Vector3(1, maxf(0.05, ust.y - alt.y), 1)


func _isaretleri_guncelle() -> void:
	var liste: Array[Dictionary] = []
	if durum == Durum.SOKUM and _yakin and isletme.arac != null:
		var a := isletme.arac
		var bak := kamera.bakis_yonu()
		for ad in a.dolu_sivilar():
			var yer := _arac.sivi_isareti(ad)
			var d := Vector3(1, 0, 0) if ad == "yakit" else Vector3(0.3, 0, 1).normalized()
			if d.dot(bak) > 0.05 or _tutulan == ad:
				liste.append({"kimlik": ad, "tur": "sivi", "yer": kamera.unproject_position(yer), "alt": "", "oran": a.sivilar[ad]["ilerleme"], "renk": Color.html(Veri.sivilar()[ad]["renk"])})
		for kimlik: String in a.parcalar:
			if not a.uzerinde_mi(kimlik):
				continue
			var acik := a.sokulebilir_mi(kimlik)
			if not acik and not _kilit_gosterilsin(a, kimlik):
				continue
			var d := _arac.disari(kimlik)
			if absf(d.y) < 0.6 and d.dot(bak) < 0.12 and _tutulan != kimlik:
				continue
			liste.append({
				"kimlik": kimlik, "tur": "parca" if acik else "kilit",
				"yer": kamera.unproject_position(_arac.isaret_yeri(kimlik)),
				"alt": Stil.sayi(a.parca_degeri(kimlik)) if acik else "",
				"oran": a.parcalar[kimlik]["ilerleme"], "renk": Color.WHITE})
	arayuz.isaretler.goster(liste)


## Onundeki parcalarin bir kismi ciktiysa kilitli isareti goster (ornegin kaput acik, aku duruyor).
func _kilit_gosterilsin(a: AracKaydi, kimlik: String) -> bool:
	var once: Array = a.tanim()["parcalar"][kimlik]["once"]
	return once.size() > 1 and once.any(func(o: String) -> bool: return not a.uzerinde_mi(o))


# --- Pres --------------------------------------------------------------------------------

func _prese_iste() -> void:
	if durum != Durum.SOKUM:
		return
	if not isletme.balyaya_yer_var():
		_yer_ac("BILDIRIM_BALYA_DOLU")
	elif isletme.beklenen_ceza() > 0:
		arayuz.pencereler.onay(tr("SIVI_UYARI_BASLIK"), tr("SIVI_UYARI_METIN") % Stil.para(isletme.beklenen_ceza()),
			tr("DUGME_ONCE_BOSALT"), "damla", tr("DUGME_YINE_PRESLE"), _prese_gonder)
	else:
		_prese_gonder()


func _prese_gonder() -> void:
	if durum != Durum.SOKUM:
		return
	_birak()
	_yakin = false
	durum = Durum.PRESE_GIDIYOR
	arayuz.panel_ac("")
	arayuz.ipucu("")
	_usta.git(Vector3(2.4, 0, -4.6), Yerler.PRES)
	await _lift.indir(_arac)
	kamera.git(Yerler.PRES + Vector3(0, 1.35, 0.6), 18.5, -15.0, 15.0, 0.20)
	var t := create_tween().set_parallel()
	t.tween_property(_vagonet, "position:z", Yerler.PRES.z, 2.2).set_trans(Tween.TRANS_SINE)
	t.tween_property(_arac, "position:z", Yerler.PRES.z, 2.2).set_trans(Tween.TRANS_SINE)
	await t.finished
	_pres_orani = 0.0
	_pres_basili = false
	_cam_kirildi = false
	durum = Durum.PRES
	arayuz.pres_goster(0.0, int(isletme.arac.kalan_kg()))
	arayuz.panel_ac("pres")
	arayuz.ipucu("IPUCU_PRES")


func _pres_ilerlet(delta: float) -> void:
	_usta.calisiyor = _pres_basili
	if not _pres_basili:
		return
	var once := _pres_orani
	_pres_orani = minf(1.0, _pres_orani + delta * isletme.etki("pres", "pres_hizi") / float(Veri.ekonomi()["pres"]["basma_suresi_sn"]))
	_pres.ayarla(_pres_orani, _arac)
	arayuz.pres_goster(_pres_orani, int(isletme.arac.kalan_kg()))
	if _pres_orani > 0.10:
		kamera.sars(0.20 if _pres_orani < 0.6 else 0.28)
		_efekt_sayaci += delta
		if _efekt_sayaci > 0.13:
			_efekt_sayaci = 0.0
			var y := _pres.plaka_yuksekligi()
			var yer := Yerler.PRES + Vector3(randf_range(-0.9, 0.9), y, randf_range(0.2, 2.1))
			Efekt.kivilcim(self, yer, 9)
			Efekt.toz(self, Vector3(yer.x, 0.4, yer.z + 0.2), 0.5, 5)
	if not _cam_kirildi and _pres_orani > 0.17:
		_cam_kirildi = true
		Efekt.cam_kirigi(self, Yerler.PRES + Vector3(0, 1.4, 0))
	if once <= 0.42 and _pres_orani > 0.42:
		for ad in isletme.arac.dolu_sivilar():
			Efekt.sicrama(self, Yerler.PRES + Vector3(randf_range(-0.6, 0.6), 0.6, 1.6), Color.html(Veri.sivilar()[ad]["renk"]), 50)
	if _pres_orani >= 1.0:
		_presi_bitir()


func _presi_bitir() -> void:
	durum = Durum.BALYA
	_pres_basili = false
	_usta.calisiyor = false
	var sonuc := isletme.presle()
	_arac.queue_free()
	_arac = null
	var balya := _balya_yap(sonuc["balya"])
	_pres.add_child(balya)
	balya.position = Vector3(0, Yerler.VAGONET_Y, 0)
	_balyalar.append(balya)
	kamera.sars(0.6)
	Efekt.toz(self, Yerler.PRES + Vector3(0, 0.5, 1.0), 1.2, 26)
	arayuz.panel_ac("")
	arayuz.ipucu("IPUCU_BALYA")
	if sonuc["ceza"] > 0:
		arayuz.bildir(tr("BILDIRIM_CEZA") % Stil.para(sonuc["ceza"]), Stil.KIRMIZI, 2.6)
	else:
		arayuz.bildir(tr("BILDIRIM_BALYA") % int(sonuc["kg"]))
	await _pres.cikar(balya)
	while _forklift.mesgul:
		await get_tree().create_timer(0.1).timeout
	balya.reparent(self, true)
	if _forklift.seviye > 0:
		_forklift.tasi(balya, Yerler.balya_yeri(_balyalar.find(balya)), self)
	else:
		await _balyayi_istifle(balya)
	_usta.git(Yerler.USTA_PARK, Vector3(0, 0, 6))
	kamera.genel()
	create_tween().tween_property(_vagonet, "position:z", Yerler.SOKUM.z, 1.6).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.0).timeout
	_yeni_arac()


func _balyayi_istifle(balya: Node3D) -> void:
	var hedef := Yerler.balya_yeri(_balyalar.find(balya))
	var bas := balya.global_position
	var t := balya.create_tween()
	t.tween_method(func(x: float) -> void:
		var p := bas.lerp(hedef, x)
		p.y += sin(x * PI) * 0.7
		balya.global_position = p, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	await t.finished
	Efekt.toz(self, hedef, 0.6, 12)
	kamera.sars(0.3)


# --- Yukseltme ---------------------------------------------------------------------------

func _yukselt(ad: String) -> void:
	if _kuruluyor or not durum in [Durum.GELIYOR, Durum.TEKLIF, Durum.SOKUM] or not isletme.yukselt(ad):
		return
	_kuruluyor = true
	arayuz.pencereleri_kapat()
	arayuz.panel_ac("")
	arayuz.ipucu("")
	_kaydet()
	var seviye: int = isletme.seviyeler[ad]
	var eski := kamera.bakis()
	var b := _ekipman.bakis(ad)
	kamera.git(b["hedef"], b["uzaklik"], b["yaw"], 36.0)
	await get_tree().create_timer(0.7).timeout
	while ad == "forklift" and _forklift.mesgul:
		await get_tree().create_timer(0.1).timeout
	arayuz.bildir(tr("BILDIRIM_YUKSELDI") % tr(Isletme.seviye_listesi(ad)[seviye]["ad"]), Stil.YESIL, 1.6)
	await _ekipman.gosterisle_kur(ad, seviye)
	_ekipman.kasalari_doldur(isletme)
	if ad == "lift" and durum == Durum.SOKUM:
		await _lift.kaldir(_arac)
	await get_tree().create_timer(0.7).timeout
	_kuruluyor = false
	if durum == Durum.TEKLIF:
		_teklife_bak()
		return
	kamera.bakisa_don(eski)
	arayuz.panel_ac("genel")
	_genel_guncelle()
	arayuz.ipucu("IPUCU_GELIYOR" if durum == Durum.GELIYOR else "")
	_ipucu_guncelle()


# --- Hurdaya ayirma ------------------------------------------------------------------------

## Tek parcada pencere acik kalir; topluca ayirirken kamera kasalara bakar.
func _ayir(nolar: Array[int]) -> void:
	var izle := nolar.size() > 1 and not _yakin and durum in [Durum.GELIYOR, Durum.SOKUM]
	if izle:
		kamera.git(Vector3(0.6, 0.8, 3.2), 34.0, 24.0, 38.0)
	var sira := 0
	for no in nolar:
		var p := isletme.raf_bul(no)
		if p.is_empty():
			continue
		var dolu := isletme.dolu_kasa(p["tur"])
		if dolu != "":
			arayuz.bildir(tr("BILDIRIM_KASA_DOLU") % tr(Piyasa.metaller()[dolu]["ad"]), Stil.KIRMIZI)
			continue
		var d := _raf.al(no)
		_ucan_hurda += 1
		if isletme.hurdaya_ayir(no):
			_kasaya_ucur(d, Isletme.parca_metali(p["tur"]), sira * 0.13)
			sira += 1
		else:
			_ucan_hurda -= 1
	if izle:
		await get_tree().create_timer(1.6 + sira * 0.13).timeout
		if not _yakin and not _kuruluyor and durum in [Durum.GELIYOR, Durum.SOKUM]:
			kamera.genel()


## Parca kasalarin ustune ucar, kivilcimla dagilir, metalleri kendi kasasina duser.
func _kasaya_ucur(d: Node3D, metaller: Dictionary, gecikme: float) -> void:
	var bas := d.global_transform
	var orta := _ekipman.kasa_yeri(metaller.keys()[0]) + Vector3(0, 1.5, 0)
	var t := d.create_tween()
	t.tween_interval(gecikme)
	t.tween_method(func(x: float) -> void:
		var o := bas.origin.lerp(orta, x)
		o.y += sin(x * PI) * 2.6
		d.global_transform = Transform3D(bas.basis.rotated(Vector3.UP, x * 5.0), o), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	await t.finished
	d.queue_free()
	Efekt.kivilcim(self, orta, 16)
	Efekt.toz(self, orta, 0.2, 8)
	for metal: String in metaller:
		var m := _metal_parcasi(metal)
		m.position = orta
		var son := _ekipman.kasa_yeri(metal)
		var u := m.create_tween()
		u.tween_method(func(x: float) -> void:
			m.position = orta.lerp(son, x) + Vector3(0, sin(x * PI) * 0.5, 0)
			m.rotation.y = x * 6.0, 0.0, 1.0, 0.4)
		u.tween_callback(m.queue_free)
	await get_tree().create_timer(0.4).timeout
	_ucan_hurda -= 1
	if _ucan_hurda == 0:
		_ekipman.kasalari_doldur(isletme)


func _metal_parcasi(metal: String) -> MeshInstance3D:
	var m := EkipmanModeli.metal_parcasi(metal, Color.html(Piyasa.metaller()[metal]["renk"])).dugum()
	add_child(m)
	return m


# --- Satis --------------------------------------------------------------------------------

func _sat(kalemler: Array[String]) -> void:
	if _satis_suruyor or isletme.stok_degeri() == 0:
		return
	_satis_ayarla(true)
	# Fiyat simdi anlasilir; kamyon gelene kadar piyasa degisse de bu gecerlidir
	var fiyatlar := isletme.piyasa.fiyatlar()
	arayuz.ipucu("IPUCU_SATIS")
	var izle := not _yakin and durum in [Durum.BOS, Durum.GELIYOR, Durum.SOKUM]
	if izle:
		kamera.git(Vector3(-2.6, 0, 4.2), 38.0, 30.0, 40.0)
	await _yol_al()
	await _alici.gel()
	# Presten cikan balya yerine oturmadan, yeni ekipman kurulmadan yukleme baslamasin
	while durum == Durum.BALYA or _forklift.mesgul or _kuruluyor or _ucan_hurda > 0:
		await get_tree().create_timer(0.1).timeout
	var yuk: Array[Node3D] = []
	for kalem in kalemler:
		match kalem:
			"parca":
				yuk.append_array(_raf.hepsini_al())
			"balya":
				yuk.append_array(_balyalar)
				_balyalar.clear()
			"sivi":
				for ad: String in isletme.sivi_stogu:
					Efekt.sicrama(self, _variller[ad].position + Vector3(0, 1.0, 0), Color.html(Veri.sivilar()[ad]["renk"]), 10)
			_:
				if isletme.metaller[kalem] > 0.0:
					for i in clampi(ceili(6.0 * isletme.metaller[kalem] / isletme.kasa_kapasitesi(kalem)), 1, 6):
						var m := _metal_parcasi(kalem)
						m.position = _ekipman.kasa_yeri(kalem)
						m.scale = Vector3.ONE * 1.6
						yuk.append(m)
	var tutar := isletme.sat(kalemler, fiyatlar)
	if durum == Durum.TEKLIF:
		_teklif_goster()
	# Cok yuk varken de yukleme uzamasin
	var ara := minf(0.07, 2.4 / maxf(1.0, yuk.size()))
	for i in yuk.size():
		_alici.yukle(yuk[i], i * ara)
	await get_tree().create_timer(0.75 + yuk.size() * ara).timeout
	Efekt.parilti(self, _alici.to_global(Vector3(0, 1.8, 2.3)))
	arayuz.ucan_yazi("+" + Stil.para(tutar), kamera.unproject_position(_alici.to_global(Vector3(0, 2.0, 2.3))), Color(0.55, 0.95, 0.45), 72)
	await _alici.git()
	_yol_mesgul = false
	_satis_ayarla(false)
	if _kuruluyor:
		return
	if durum == Durum.TEKLIF:
		arayuz.ipucu("IPUCU_TEKLIF")
	elif durum == Durum.GELIYOR:
		arayuz.ipucu("IPUCU_GELIYOR")
	if izle and not _yakin and durum in [Durum.GELIYOR, Durum.SOKUM]:
		kamera.genel()
	_ipucu_guncelle()


func _satis_ayarla(suruyor: bool) -> void:
	_satis_suruyor = suruyor
	arayuz.pencereler.satis_suruyor = suruyor
	arayuz.pencereler.yenile()

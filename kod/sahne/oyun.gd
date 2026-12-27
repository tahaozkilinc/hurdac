class_name Oyun
extends Node3D
## Oyunun akisi: arac gelir, pazarlik, indirme, sivi, sokum, pres, balya, satis.
## Kurallar Isletme de, ekipman gorunumu Ekipman da; burasi ikisini sirayla calistirir ve kaydeder.

enum Durum { BOS, GELIYOR, TEKLIF, INIYOR, SOKUM, PRESE_GIDIYOR, PRES, BALYA, RESTORE }

const KAYIT_ARASI := 2.0
const DUZENLI_KAYIT := 15.0

var isletme: Isletme
var durum := Durum.BOS
var arayuz: Arayuz
var kamera: OyunKamerasi

var _arac: Arac
var _pazarlik: Pazarlik
var _cekici: Cekici
var _kendi: KendiCekici
## Kendi cekicinin kasasindaki, sahaya henuz inmemis arac
var _yuk: Arac
var _yuk_hazir := false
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
## Sokumcunun elindeki is (sivi ya da parca kimligi)
var _isci_isi := ""
var _raf_uyarildi := false
var _presci_sayaci := 0.0
var _saniye := 0.0
var _bekleyen_gorev := -1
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
	_cekiciyi_diz()
	_kamera_siniri()
	isletme.gorevler.gunu_ver(Gorevler.bugun(), isletme)
	arayuz.para_goster(isletme.para, true)
	arayuz.stok_goster(isletme)
	if isletme.arac != null:
		_aractan_devam()
	else:
		_yeni_arac()
	if isletme.sehir > 0 and isletme.harcanan() == 0:
		var adlar: Array = Veri.gorevler()["sehir"]["adlar"]
		arayuz.bildir(tr("BILDIRIM_SEHIR") % tr(adlar[isletme.sehir % adlar.size()]), Stil.SARI, 3.5)
	_kayit.oturum_yedegi()
	match _kayit.kaynak:
		Kayit.Kaynak.YEDEK:
			arayuz.bildir(tr("BILDIRIM_YEDEK"), Stil.SARI, 3.5)
		Kayit.Kaynak.BOZUK:
			arayuz.bildir(tr("BILDIRIM_KAYIT_BOZUK"), Stil.KIRMIZI, 3.5)
	if not eski.is_empty():
		_kayit_saatini_yaz(float(eski.get("zaman", 0.0)))
		_ara_bitti(float(eski.get("zaman", 0.0)))


func _kamera_siniri() -> void:
	kamera.sol_sinir = -14.0 if isletme.hat_var() else -5.0
	kamera.sag_sinir = 20.0 if isletme.seviyeler["sube"] > 0 else 9.0


## Test ayarlari: "-- --tohum=5 --kayit=deneme"
static func _arg(ad: String, yoksa: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % ad):
			return a.trim_prefix("--%s=" % ad)
	return yoksa


func _saha_kur() -> void:
	SahaModeli.sehre_gore(isletme.sehir)
	_ekipman = Ekipman.new()
	add_child(_ekipman)
	_pres = _ekipman.pres
	_raf = _ekipman.raf
	_lift = _ekipman.lift
	_forklift = _ekipman.forklift
	_kendi = _ekipman.kendi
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
		_raf.yerlestir(d, AracTurleri.yerlesim(p["arac"], p["kimlik"])["disari"], p["no"], true)
	for i in isletme.balyalar.size():
		var b := _balya_yap(isletme.balyalar[i])
		add_child(b)
		b.position = Yerler.balya_yeri(i)
		_balyalar.append(b)
	_ekipman.kasalari_doldur(isletme)
	if not isletme.hat["balya"].is_empty():
		var b := _balya_yap(isletme.hat["balya"])
		add_child(b)
		_ekipman.hat.balya_al(b, Yerler.balya_yeri(isletme.balyalar.size()))


func _raf_parcasi(p: Dictionary) -> Node3D:
	var anahtar := "%s_%.1f" % [p["renk"], p["pas"]]
	if not _raf_malzemeleri.has(anahtar):
		_raf_malzemeleri[anahtar] = AracModeli.arac_malzemesi(Color.html(p["renk"]), p["pas"])
	return Arac.parca_yap(p["arac"], p["kimlik"], _raf_malzemeleri[anahtar])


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
	isletme.hat_aldi.connect(func() -> void:
		var b: Node3D = _balyalar.pop_back()
		_ekipman.hat.balya_al(b, Yerler.balya_yeri(_balyalar.size())))
	isletme.hat_bitirdi.connect(func() -> void:
		_kirli = true
		_ekipman.kasalari_doldur(isletme))
	isletme.kulce_dokuldu.connect(func(metal: String) -> void: _ekipman.firin.dokuldu(metal))
	isletme.siparisler.geldi.connect(func(_s: Dictionary) -> void: arayuz.bildir(tr("BILDIRIM_SIPARIS"), Stil.MAVI, 2.6))
	isletme.siparisler.kacti.connect(func(_s: Dictionary) -> void: arayuz.bildir(tr("BILDIRIM_SIPARIS_KACTI"), Stil.SARI))
	isletme.siparisler.degisti.connect(_degisti)
	isletme.ihale.acildi.connect(func() -> void: arayuz.bildir(tr("BILDIRIM_IHALE"), Stil.MAVI, 3.0))
	isletme.ihale.degisti.connect(func() -> void:
		arayuz.durumlari_goster(isletme)
		if arayuz.pencereler.acik == "ihale":
			if isletme.ihale.asama == Ihale.Asama.YOK:
				arayuz.pencereleri_kapat()
			else:
				arayuz.pencereler.yenile())
	isletme.ihale.bitti.connect(func(kazandi: bool, fiyat: int) -> void:
		arayuz.bildir(tr("BILDIRIM_IHALE_KAZANDIN") % Stil.para(fiyat) if kazandi else tr("BILDIRIM_IHALE_KAYIP"), Stil.YESIL if kazandi else Stil.SARI, 3.2)
		_kaydet())
	arayuz.pencereler.ihaleye_girildi.connect(isletme.ihale.gir)
	arayuz.pencereler.ihale_teklifi.connect(func() -> void: isletme.ihale.teklif_ver(isletme))
	arayuz.pencereler.gorev_secildi.connect(func(no: int) -> void:
		_odul_goster(isletme.gorevler.hepsini_al(isletme) if no < 0 else isletme.gorevler.odul_al(no, isletme)))
	arayuz.pencereler.basari_secildi.connect(func(kimlik: String) -> void: _odul_goster(isletme.gorevler.basari_al(kimlik, isletme)))
	arayuz.pencereler.siparis_secildi.connect(_siparis_ver)
	arayuz.pencereler.tasin_secildi.connect(_tasin)
	arayuz.sube_istendi.connect(func() -> void: _odul_goster(isletme.sube_topla()))
	arayuz.hat_istendi.connect(_hatta_bak)
	arayuz.hat_geri.connect(_hattan_don)
	arayuz.hat_cevir.connect(func() -> void:
		isletme.hat["acik"] = not isletme.hat["acik"]
		_kirli = true
		arayuz.hat_goster(isletme))
	isletme.ilanlar.degisti.connect(func() -> void:
		_kirli = true
		arayuz.pencereler.yenile())
	isletme.ilanlar.nadir_ilan.connect(func() -> void: arayuz.bildir(tr("BILDIRIM_NADIR_ILAN"), Stil.SARI, 3.0))
	isletme.ilanlar.sefer_dondu.connect(_cekici_dondu)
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
	arayuz.pencereler.ilan_secildi.connect(_sefere_gonder)
	arayuz.restore_basildi.connect(_restore_iste)
	arayuz.pencereler.yukselt_secildi.connect(_yukselt)
	arayuz.pencereler.yeni_oyun_secildi.connect(_bastan)


func _odul_goster(tutar: int) -> void:
	if tutar <= 0:
		return
	arayuz.bildir("+" + Stil.para(tutar), Stil.YESIL, 1.2)
	arayuz.durumlari_goster(isletme)
	_kaydet()


## Teslim edilen parcalar raftan kapiya ucar.
func _siparis_ver(no: int) -> void:
	var s := isletme.siparise_ver(no)
	if s["tutar"] <= 0:
		return
	var sira := 0
	for parca_no: int in s["nolar"]:
		var d := _raf.al(parca_no)
		var bas := d.global_position
		var son := Vector3(0, 1.0, 10.5)
		var t := d.create_tween()
		t.tween_interval(sira * 0.12)
		t.tween_method(func(x: float) -> void: d.global_position = bas.lerp(son, x) + Vector3(0, sin(x * PI) * 2.4, 0), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
		t.tween_property(d, "scale", Vector3.ONE * 0.05, 0.15)
		t.tween_callback(d.queue_free)
		sira += 1
	arayuz.bildir(tr("BILDIRIM_SIPARIS_TAMAM" if s["bitti"] else "BILDIRIM_TESLIM") % Stil.para(s["tutar"]), Stil.YESIL, 2.0)
	arayuz.durumlari_goster(isletme)
	_kaydet()


func _tasin() -> void:
	if _kuruluyor or not durum in [Durum.GELIYOR, Durum.TEKLIF, Durum.SOKUM] or not isletme.tasin():
		return
	_kaydet()
	# Kapanan sahne yeni sehrin kaydina dokunmasin
	_kayit = null
	yeniden_baslat.call()


func _pencere_ac(ad: String) -> void:
	if ad == "ihale" and isletme.ihale.asama == Ihale.Asama.YOK:
		return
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
		elif arayuz.acik_panel() == "hat":
			_hattan_don()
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
	isletme.zaman_ilerlet(gecen, true)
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
	if isletme.arac.restore >= 0.0:
		_restoreye_gec()
		return
	durum = Durum.SOKUM
	arayuz.sivilari_goster(isletme.arac)
	arayuz.panel_ac("genel")
	_genel_guncelle()
	_ipucu_guncelle()


# --- Kendi cekicimiz ----------------------------------------------------------------

## Kayittan acilista cekici ya cebinde bostur, ya yoldadir, ya da yukuyle bekler.
func _cekiciyi_diz() -> void:
	_kendi.visible = not isletme.ilanlar.yolda_mi()
	if isletme.ilanlar.yuk_hazir_mi():
		_kendi.yuklu_dur(_yuku_yap())
		_yuk_hazir = true


func _yuku_yap() -> Arac:
	var s := isletme.ilanlar.sefer
	_yuk = Arac.new()
	_yuk.kur(s["arac"])
	if s["sinif"] != "":
		_yuk.ortu()
	return _yuk


func _sefere_gonder(no: int) -> void:
	if _kuruluyor or _kendi.mesgul or not isletme.sefere_cik(no):
		return
	arayuz.pencereleri_kapat()
	arayuz.bildir(tr("BILDIRIM_YOLA_CIKTI"))
	_kaydet()
	_kendi.mesgul = true
	await _yol_al()
	# Saha sakinse kamera cekiciyi yolcu eder
	var izle := not _yakin and not _kuruluyor and not arayuz.pencere_acik() and durum in [Durum.GELIYOR, Durum.TEKLIF, Durum.SOKUM]
	var eski := kamera.bakis()
	if izle:
		_kuruluyor = true
		arayuz.panel_ac("")
		arayuz.ipucu("")
		kamera.git(Yerler.CEKICI_PARK + Vector3(0.5, 1.0, 5.0), 32.0, 38.0, 36.0)
		await get_tree().create_timer(0.5).timeout
	await _kendi.parktan_cik()
	_yol_mesgul = false
	_kendi.mesgul = false
	if izle:
		_kuruluyor = false
		_geri_bak(eski)


func _cekici_dondu() -> void:
	while _kendi.mesgul:
		await get_tree().create_timer(0.1).timeout
	_kendi.mesgul = true
	await _modeli_hazirla(isletme.ilanlar.sefer["arac"].tur)
	await _yol_al()
	arayuz.bildir(tr("BILDIRIM_CEKICI_DONDU"))
	await _kendi.don(_yuku_yap())
	_yol_mesgul = false
	_kendi.mesgul = false
	_yuk_hazir = true


## Buyuk modeller tek karede kurulursa telefonda takilma olur; her karede bir parca hazirlanir.
func _modeli_hazirla(tur: String) -> void:
	AracTurleri.govde(tur)
	for kimlik: String in Veri.araclar()[tur]["parcalar"]:
		if not AracTurleri.hazir_mi(tur, kimlik):
			AracTurleri.parca(tur, kimlik)
			await get_tree().process_frame


## Saha bos ve cekicimiz yuklu: cebinden cikip araci indirir. Pazarlik yok, arac zaten bizim.
func _kendi_yukunu_indir() -> void:
	durum = Durum.GELIYOR
	arayuz.ipucu("IPUCU_KENDI")
	_genel_guncelle()
	if not _kuruluyor:
		arayuz.panel_ac("genel")
	while not _yuk_hazir:
		await get_tree().create_timer(0.1).timeout
	_kendi.mesgul = true
	await _yol_al()
	await _kendi.iceri()
	await _kurulum_bitsin()
	_yuk_hazir = false
	_arac = _yuk
	_yuk = null
	var s := isletme.yuku_indir()
	_kaydet()
	durum = Durum.INIYOR
	arayuz.pencereleri_kapat()
	arayuz.panel_ac("genel")
	_genel_guncelle()
	arayuz.ipucu("IPUCU_INIYOR")
	kamera.git(Vector3(0, 0.6, 2.4), 27.0, 38.0, 34.0)
	await _kendi.indir(_arac, self)
	if s["sinif"] != "":
		await get_tree().create_timer(0.3).timeout
		_arac.ortuyu_ac()
		Efekt.toz(self, Yerler.SOKUM + Vector3(0, 1.2, 0), 1.4, 24)
		if isletme.arac.tanim().has("restore"):
			arayuz.bildir(tr("SONUC_KLASIK"), Stil.SARI, 2.6)
			Efekt.parilti(self, Yerler.SOKUM + Vector3(0, 1.8, 0))
		else:
			arayuz.bildir(tr(s["sonuc"]), {"SONUC_CURUK": Stil.KIRMIZI, "SONUC_NORMAL": Stil.MAVI, "SONUC_HAZINE": Stil.YESIL}[s["sonuc"]], 2.6)
			if s["sonuc"] == "SONUC_HAZINE":
				Efekt.parilti(self, Yerler.SOKUM + Vector3(0, 1.8, 0))
		await get_tree().create_timer(1.3).timeout
	_kendi_parka()
	await _sokume_basla()


func _kendi_parka() -> void:
	await _kendi.parka_git()
	_yol_mesgul = false
	_kendi.mesgul = false


# --- Gelis ve pazarlik ------------------------------------------------------------

func _yeni_arac() -> void:
	if isletme.ilanlar.yuk_hazir_mi():
		_kendi_yukunu_indir()
		return
	if not isletme.bekleyen.is_empty():
		_ihale_aracini_getir()
		return
	durum = Durum.GELIYOR
	var ilk_kez: bool = isletme.istatistik["arac"] > 0 and isletme.alinabilir_yukseltme_sayisi() > 0 and isletme.seviyeler.values().max() == 0
	arayuz.ipucu("IPUCU_YUKSELT" if ilk_kez else "IPUCU_GELIYOR")
	_genel_guncelle()
	if not _kuruluyor:
		arayuz.panel_ac("genel")
	var kayit := isletme.yeni_arac(isletme.gelen_tur())
	await _modeli_hazirla(kayit.tur)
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


## Ihaleden kazanilan arac: parasi odendi, pazarliksiz iner.
func _ihale_aracini_getir() -> void:
	durum = Durum.GELIYOR
	arayuz.ipucu("IPUCU_IHALE")
	_genel_guncelle()
	if not _kuruluyor:
		arayuz.panel_ac("genel")
	var kayit := isletme.bekleyen[0]
	await _modeli_hazirla(kayit.tur)
	_arac = Arac.new()
	add_child(_arac)
	_arac.kur(kayit)
	await _yol_al()
	await _cekici.gel(_arac)
	_yol_mesgul = false
	await _kurulum_bitsin()
	isletme.bekleyeni_al()
	_kaydet()
	arayuz.pencereleri_kapat()
	_indir()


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
	if _pazarlik.tur_sayisi > 0:
		isletme.istatistik["pazarlik"] += 1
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
	await _sokume_basla()


func _sokume_basla() -> void:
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
	kamera.git(_yakin_hedef(), 17.0 + _boy_farki() * 3.0, 42.0, 33.0, 0.24)
	arayuz.panel_ac("sokum")
	arayuz.sokum_goster(isletme.arac, "", false)
	_ipucu_guncelle()


## Yuksek araclarda kamera biraz yukari bakar ve uzaklasir.
func _boy_farki() -> float:
	return maxf(0.0, _arac.yukseklik() - AracModeli.YUKSEKLIK)


func _yakin_hedef() -> Vector3:
	return Yerler.SOKUM + Vector3(0, 0.75 + _boy_farki() * 0.45, 0)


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
	elif isletme.arac.restore_edilebilir_mi():
		arayuz.ipucu("IPUCU_KLASIK")
	elif not _yakin:
		arayuz.ipucu("IPUCU_ARACA_DOKUN")
	elif isletme.arac.dolu_sivilar().size() > 0:
		arayuz.ipucu("IPUCU_SIVI")
	elif arayuz.isaretler.liste.is_empty() and isletme.raf.size() > 0:
		arayuz.ipucu("IPUCU_DON")
	else:
		arayuz.ipucu("IPUCU_SOK")


func _basildi(yer: Vector2) -> void:
	if durum in [Durum.PRES, Durum.RESTORE]:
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
	if _tutulan != "" or durum in [Durum.PRES, Durum.RESTORE] or _kuruluyor:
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
	if _isci_isi == kimlik:
		_isci_birak()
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
	kamera.git(_yakin_hedef().lerp(yer, 0.6), 11.5 + _boy_farki() * 1.5, yaw, 30.0, 0.24)
	if not sivi:
		_arac.parlat(kimlik)
		_civata_tak(kimlik)
		if _vincli_mi(kimlik):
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
		kamera.git(_yakin_hedef(), 16.5 + _boy_farki() * 3.0, kamera.yaw, 33.0, 0.24)
		arayuz.sokum_goster(isletme.arac, "", false)
		_ipucu_guncelle()


func _process(delta: float) -> void:
	isletme.piyasa.ilerlet(delta)
	isletme.hat_beklet = durum == Durum.BALYA or _forklift.mesgul
	isletme.zaman_ilerlet(delta)
	_ekipman.hat.guncelle(isletme, delta)
	_ekipman.firin.guncelle(isletme, delta)
	_isci_yurut(delta)
	_saniye += delta
	if _saniye > 1.0:
		_saniye = 0.0
		_her_saniye()
	arayuz.sefer_goster(isletme.ilanlar)
	arayuz.pencereler.cekici_durumu(_kendi.mesgul)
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
	elif durum == Durum.RESTORE:
		_restore_ilerlet(delta)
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
	_civatalari_topla()
	_parca_cikti(kimlik)
	_birak()


## Sokulen parca rafa ucar; oyuncu da isci de sokse ayni.
func _parca_cikti(kimlik: String) -> void:
	var yer := _arac.isaret_yeri(kimlik)
	var deger: int = isletme.raf[-1]["deger"]
	var parca := _arac.parca_al(kimlik, self)
	_raf.yerlestir(parca, _arac.disari(kimlik), isletme.raf[-1]["no"])
	Efekt.toz(self, yer, 0.3, 10)
	Efekt.parilti(self, yer)
	arayuz.ucan_yazi("+" + Stil.para(deger), kamera.unproject_position(yer), Stil.SARI)
	if _vincli_mi(kimlik):
		_vinci_getir(false)
		if _yakin:
			kamera.sars(0.25)
	arayuz.sivilari_goster(isletme.arac)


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
	_sivi_bosaldi(kalan, once, agiz, renk)
	_birak()


func _sivi_bosaldi(kalan: Array[String], once: float, agiz: Vector3, renk: Color) -> void:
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


# --- Isciler ve hat ------------------------------------------------------------------------

## Sokumcu oyuncuyla ayni anda, baska bir parcada calisir.
func _isci_yurut(delta: float) -> void:
	var w := _ekipman.sokumcu
	if w == null:
		return
	if durum != Durum.SOKUM or _kuruluyor:
		_isci_birak()
		return
	var a := isletme.arac
	var parca := a.parcalar.has(_isci_isi)
	if _isci_isi != "" and (_isci_isi == _tutulan or (not a.sokulebilir_mi(_isci_isi) or not isletme.rafta_yer_var() if parca else not _isci_isi in a.dolu_sivilar())):
		_isci_birak()
	if _isci_isi == "":
		_isci_isi = isletme.isci_isi(_tutulan)
		if _isci_isi == "":
			if not isletme.rafta_yer_var() and a.kalan_parca_sayisi() > 0 and isletme.seviyeler["isci_satis"] == 0 and not _raf_uyarildi:
				_raf_uyarildi = true
				arayuz.bildir(tr("BILDIRIM_ISCI_RAF"), Stil.SARI, 2.6)
			return
		_raf_uyarildi = false
		parca = a.parcalar.has(_isci_isi)
		w.git(_arac.usta_yeri(_isci_isi), _arac.isaret_yeri(_isci_isi) if parca else _arac.sivi_isareti(_isci_isi))
		if parca and _vincli_mi(_isci_isi):
			_vinci_getir(true)
	if not w.vardi_mi():
		return
	w.calisiyor = true
	var ne := _isci_isi
	var kalan := a.dolu_sivilar()
	var once := isletme.sivi_litresi()
	var bitti := isletme.isci_calis(ne, delta)
	if parca:
		_arac.ilerleme_goster(ne, a.parcalar[ne]["ilerleme"], true)
	if bitti:
		_isci_isi = ""
		w.calisiyor = false
		if parca:
			_parca_cikti(ne)
		else:
			_sivi_bosaldi(kalan, once, _arac.sivi_yeri(ne), Color.html(Veri.sivilar()[ne]["renk"]))
		if _tutulan != "" and _tutulan_sivi and not _tutulan in a.dolu_sivilar():
			_birak()
		elif _yakin and _tutulan == "":
			arayuz.sokum_goster(a, "", false)
			_ipucu_guncelle()


func _isci_birak() -> void:
	var w := _ekipman.sokumcu
	if w == null or (_isci_isi == "" and not w.calisiyor):
		return
	w.calisiyor = false
	if _isci_isi != "" and is_instance_valid(_arac) and isletme.arac != null and isletme.arac.parcalar.has(_isci_isi):
		if _vincli_mi(_isci_isi):
			_vinci_getir(false)
		if isletme.arac.uzerinde_mi(_isci_isi):
			_arac.ilerleme_goster(_isci_isi, isletme.arac.parcalar[_isci_isi]["ilerleme"], false)
	_isci_isi = ""
	if durum != Durum.SOKUM:
		w.git(Yerler.SOKUMCU_PARK, Vector3(0, 0, 6))


## Seyrek isler: presci bosalan araci gonderir, satisci dolan stoku satar, kasalarin seviyesi yukselir.
func _her_saniye() -> void:
	arayuz.hat_goster(isletme)
	arayuz.durumlari_goster(isletme)
	if isletme.gorevler.gunu_ver(Gorevler.bugun(), isletme):
		_kirli = true
		arayuz.bildir(tr("BILDIRIM_YENI_GUN"), Stil.MAVI, 2.6)
	var hazir := isletme.gorevler.bekleyen_gorev(isletme) + isletme.gorevler.bekleyen_basari(isletme)
	if hazir > _bekleyen_gorev and _bekleyen_gorev >= 0 and not arayuz.pencere_acik():
		arayuz.bildir(tr("BILDIRIM_GOREV_HAZIR"), Stil.YESIL, 2.4)
	_bekleyen_gorev = hazir
	if isletme.hat_durumu() == "parcalama" and _ucan_hurda == 0:
		_ekipman.kasalari_doldur(isletme)
		if arayuz.pencereler.acik == "satis":
			arayuz.pencereler.yenile()
	if _kuruluyor or arayuz.pencere_acik():
		return
	var satilacak := isletme.satilacaklar()
	if not satilacak.is_empty() and not _satis_suruyor and durum != Durum.BALYA:
		arayuz.bildir(tr("BILDIRIM_SATISCI"))
		_sat(satilacak, true)
	_presci_sayaci = _presci_sayaci + 1.0 if durum == Durum.SOKUM and _tutulan == "" and isletme.presci_gondersin_mi() else 0.0
	if _presci_sayaci >= 2.0:
		_presci_sayaci = 0.0
		_prese_gonder()


func _hatta_bak() -> void:
	if _kuruluyor or not durum in [Durum.GELIYOR, Durum.TEKLIF, Durum.SOKUM]:
		return
	_birak()
	_yakin = false
	arayuz.pencereleri_kapat()
	kamera.git(Yerler.SHREDDER + Vector3(1.0, 1.2, 4.6), 40.0, 30.0, 38.0, 0.24)
	arayuz.hat_goster(isletme)
	arayuz.panel_ac("hat")
	arayuz.ipucu("")


func _hattan_don() -> void:
	if durum == Durum.TEKLIF:
		_teklife_bak()
		return
	kamera.genel()
	arayuz.panel_ac("genel")
	_genel_guncelle()
	arayuz.ipucu("IPUCU_GELIYOR" if durum == Durum.GELIYOR else "")
	_ipucu_guncelle()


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


## Kaput altindaki motorlar tekerlekli vincle cikar.
func _vincli_mi(kimlik: String) -> bool:
	return AracTurleri.yerlesim(_arac.kayit.tur, kimlik).has("vinc")


func _vinc_yeri() -> Vector3:
	for kimlik: String in _arac.kayit.parcalar:
		if _vincli_mi(kimlik):
			return Vector3(0, 0, AracTurleri.yerlesim(_arac.kayit.tur, kimlik)["vinc"])
	return Yerler.VINC_PARK


func _vinci_getir(gelsin: bool) -> void:
	var hedef := _vinc_yeri() if gelsin else Yerler.VINC_PARK
	var t := _vinc.create_tween()
	t.tween_property(_vinc, "position", hedef, 0.7).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(_vinc, "rotation:y", 0.0 if gelsin else Yerler.VINC_ACI, 0.7)


func _zinciri_guncelle() -> void:
	_zincir.visible = false
	if _vinc.position.distance_to(Yerler.VINC_PARK) < 0.1 or not is_instance_valid(_arac):
		return
	var motor: Node3D = null
	for kimlik: String in _arac.kayit.parcalar:
		if _vincli_mi(kimlik):
			motor = _arac.parca_dugumu(kimlik)
	_zincir.visible = motor != null and _vinc.position.distance_to(_vinc_yeri()) < 0.1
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
			# Tapa yandaysa yandan, uctaysa o uctan gorunur
			var t: Vector3 = AracTurleri.model(a.tur).SIVI_ISARET[ad]
			var d := Vector3(signf(t.x), 0, 0) if absf(t.x) > 0.85 else Vector3(0.3, 0, signf(t.z)).normalized()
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
	elif isletme.arac.restore_edilebilir_mi():
		arayuz.pencereler.onay(tr("RESTORE_BASLIK"), tr("RESTORE_PRES_METIN") % Stil.para(isletme.arac.restore_satisi()),
			tr("DUGME_VAZGEC"), "", tr("DUGME_YINE_PRESLE"), _prese_gonder)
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
	_isci_birak()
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
	arayuz.ipucu("IPUCU_PRES" if _ekipman.presci == null else "IPUCU_PRESCI")


func _pres_ilerlet(delta: float) -> void:
	# Presci tek basina da basar; oyuncu tutarsa ikisi birlikte hizlanir
	var hiz := isletme.etki("isci_pres", "hiz")
	_usta.calisiyor = _pres_basili
	if _ekipman.presci != null:
		_ekipman.presci.calisiyor = true
	if _pres_basili:
		hiz += 1.0
	if hiz <= 0.0:
		return
	var once := _pres_orani
	_pres_orani = minf(1.0, _pres_orani + delta * hiz * isletme.etki("pres", "pres_hizi") / float(Veri.ekonomi()["pres"]["basma_suresi_sn"]))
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
	if _ekipman.presci != null:
		_ekipman.presci.calisiyor = false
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


# --- Klasik restorasyonu --------------------------------------------------------------------

func _restore_iste() -> void:
	if durum != Durum.SOKUM or not isletme.arac.restore_edilebilir_mi():
		return
	var a := isletme.arac
	if a.restore_bedeli() > isletme.para:
		arayuz.bildir(tr("RESTORE_PARA_YOK") % Stil.para(a.restore_bedeli()), Stil.KIRMIZI, 2.4)
		return
	arayuz.pencereler.onay(tr("RESTORE_BASLIK"), tr("RESTORE_METIN") % [Stil.para(a.restore_bedeli()), Stil.para(a.restore_satisi()), Stil.para(a.kalan_parca_degeri())],
		tr("DUGME_VAZGEC"), "", tr("DUGME_RESTORE"), _restore_basla, Stil.YESIL)


func _restore_basla() -> void:
	if durum != Durum.SOKUM or not isletme.restore_basla():
		return
	_birak()
	_restoreye_gec()
	_kaydet()


func _restoreye_gec() -> void:
	durum = Durum.RESTORE
	_isci_birak()
	_yakin = false
	_pres_basili = false
	kamera.git(_yakin_hedef(), 17.5, 42.0, 32.0, 0.2)
	arayuz.restore_goster(isletme.arac.restore, isletme.arac.restore_satisi())
	arayuz.panel_ac("restore")
	arayuz.ipucu("IPUCU_RESTORE")
	while _arac.restore_goster(isletme.arac.restore) != "":
		pass


func _restore_ilerlet(delta: float) -> void:
	_usta.calisiyor = _pres_basili and _usta.vardi_mi()
	if not _pres_basili:
		return
	var kayit := isletme.arac
	var once := kayit.restore
	var tutar := isletme.restore_ilerlet(delta)
	var oran := kayit.restore
	arayuz.restore_goster(oran, kayit.restore_satisi())
	var takilan := _arac.restore_goster(oran)
	if takilan != "":
		Efekt.parilti(self, _arac.isaret_yeri(takilan))
	# Usta aracin cevresinde dolasarak calisir
	if floori(oran * 5.0) != floori(once * 5.0) or once == 0.0:
		var a := floori(oran * 5.0) * 1.9 + 1.2
		var yer := Vector3(sin(a) * 1.75, 0, cos(a) * 2.8)
		_usta.git(yer, Vector3(0, 0.8, 0))
	_efekt_sayaci += delta
	if _efekt_sayaci > 0.14:
		_efekt_sayaci = 0.0
		var nokta := Vector3(randf_range(-0.9, 0.9), randf_range(0.7, 1.7), randf_range(-1.9, 1.9)) + _arac.position
		if oran < 0.45:
			Efekt.kivilcim(self, nokta, 8)
		else:
			Efekt.sicrama(self, nokta, kayit.renk.lightened(0.15), 7)
	if tutar >= 0:
		_restore_bitti(tutar)


## Yenilenen klasik kendi tekerlekleri uzerinde koleksiyoncuya gider.
func _restore_bitti(tutar: int) -> void:
	durum = Durum.BALYA
	_pres_basili = false
	_usta.calisiyor = false
	arayuz.panel_ac("")
	arayuz.ipucu("")
	arayuz.bildir(tr("BILDIRIM_RESTORE_BITTI"), Stil.SARI, 2.6)
	for i in 4:
		Efekt.parilti(self, _arac.position + Vector3(0.8 if i % 2 == 0 else -0.8, 1.2, 1.4 if i < 2 else -1.4))
	arayuz.ucan_yazi("+" + Stil.para(tutar), kamera.unproject_position(_arac.position + Vector3(0, 1.6, 0)), Color(0.55, 0.95, 0.45), 80)
	_kaydet()
	_usta.git(Yerler.USTA_PARK, Vector3(0, 0, 6))
	await get_tree().create_timer(1.5).timeout
	await _lift.indir(_arac)
	kamera.genel()
	await _yol_al()
	var surucu := Kamyon.new()
	add_child(surucu)
	surucu.global_position = _arac.global_position
	_arac.reparent(surucu, true)
	await surucu.yol_izle(surucu.position, Vector3(0, 0, 1.5), Vector3(0, 0, 4.4), Vector3(0, 0, 1.5), 1.1, false, Tween.TRANS_LINEAR)
	await surucu.yol_izle(surucu.position, Vector3(0, 0, 5.5), Vector3(-7.5, 0, Yerler.YOL_Z), Vector3(-5, 0, 0), 1.2, false, Tween.TRANS_LINEAR)
	await surucu.yol_izle(surucu.position, Vector3(-4, 0, 0), Vector3(-30, 0, Yerler.YOL_Z), Vector3(-6, 0, 0), 1.3, false, Tween.TRANS_LINEAR)
	_yol_mesgul = false
	surucu.queue_free()
	_arac = null
	_yeni_arac()


# --- Yukseltme ---------------------------------------------------------------------------

func _yukselt(ad: String) -> void:
	if _kuruluyor or not durum in [Durum.GELIYOR, Durum.TEKLIF, Durum.SOKUM]:
		return
	# Cekici cebinde degilken ustunde calisilamaz
	if ad.begins_with("cekici") and (not isletme.ilanlar.sefer.is_empty() or _kendi.mesgul):
		return
	if not isletme.yukselt(ad):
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
	arayuz.bildir(tr("BILDIRIM_ISE_ALINDI" if ad.begins_with("isci") else "BILDIRIM_YUKSELDI") % tr(Isletme.seviye_listesi(ad)[seviye]["ad"]), Stil.YESIL, 1.6)
	await _ekipman.gosterisle_kur(ad, seviye)
	_ekipman.kasalari_doldur(isletme)
	_kamera_siniri()
	arayuz.hat_goster(isletme)
	arayuz.durumlari_goster(isletme)
	if ad == "lift" and durum == Durum.SOKUM:
		await _lift.kaldir(_arac)
	await get_tree().create_timer(0.7).timeout
	_kuruluyor = false
	_geri_bak(eski)


## Kurulum ya da cekici izlendikten sonra oyuncu kaldigi yere doner.
func _geri_bak(eski: Variant) -> void:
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

## oto: satiscinin kendi cagirdigi kamyon; kamera ve ipucu yerinde kalir.
func _sat(kalemler: Array[String], oto: bool = false) -> void:
	if _satis_suruyor or isletme.stok_degeri() == 0:
		return
	_satis_ayarla(true)
	# Fiyat simdi anlasilir; kamyon gelene kadar piyasa degisse de bu gecerlidir
	var fiyatlar := isletme.piyasa.fiyatlar()
	if not oto:
		arayuz.ipucu("IPUCU_SATIS")
	var izle := not oto and not _yakin and durum in [Durum.BOS, Durum.GELIYOR, Durum.SOKUM]
	if izle:
		kamera.git(Vector3(-2.6, 0, 4.2), 38.0, 30.0, 40.0)
	await _yol_al()
	await _alici.gel()
	# Presten cikan balya yerine oturmadan, yeni ekipman kurulmadan yukleme baslamasin
	while durum == Durum.BALYA or _forklift.mesgul or _kuruluyor or _ucan_hurda > 0:
		await get_tree().create_timer(0.1).timeout
	# Bekleyen siparisler toptan satistan once karsilanir: daha cok oderler
	for s in isletme.siparisler.liste.duplicate():
		if ("parca" if s["tip"] == "parca" else s["tur"]) in kalemler:
			_siparis_ver(s["no"])
	var yuk: Array[Node3D] = []
	for kalem in kalemler:
		match kalem:
			"parca":
				yuk.append_array(_raf.hepsini_al())
			"balya":
				yuk.append_array(_balyalar)
				_balyalar.clear()
			"kulce":
				for metal: String in isletme.kulceler:
					for n in mini(6, isletme.kulceler[metal]):
						var d := Firin.kulce_dugumu(metal)
						add_child(d)
						d.position = _ekipman.firin.istif_yeri()
						yuk.append(d)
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

class_name Arayuz
extends CanvasLayer
## Oyun arayuzu. Yalnizca gosterir ve dugme olaylarini bildirir; kural isletmez.

signal al_basildi
signal teklif_secildi(tutar: int)
signal gec_basildi
signal araca_git_basildi
signal geri_basildi
signal diger_yan_basildi
signal prese_basildi
signal pres_tutuldu(basili: bool)
signal restore_basildi
signal hat_istendi
signal hat_geri
signal hat_cevir
signal sube_istendi
signal pencere_istendi(ad: String)

var dokunma: DokunmaAlani
var isaretler: Isaretler
var pencereler: Pencereler

var _kok: Control
var _ust: HBoxContainer
var _para_yazi: Label
var _raf_yazi: Label
var _balya_yazi: Label
var _ipucu: PanelContainer
var _ipucu_yazi: Label
var _surum: Label
var _bildirim: PanelContainer
var _bildirim_yazi: Label
var _bildirim_tween: Tween
var _paneller: Dictionary = {}
var _acik_panel := ""
var _para_gorunen := 0
var _para_tween: Tween
var _kose: VBoxContainer
var _rozetler: Array[PanelContainer] = []

var _t_baslik: Label
var _t_renk: TextureRect
var _t_fiyat: Label
var _t_bilgi: GridContainer
var _t_al: Button
var _t_teklifler: HBoxContainer
var _t_pazarlik_yazi: Label
var _s_ad: Label
var _s_ek: Label
var _s_ilerleme: ProgressBar
var _s_bilgi: Label
var _s_sivilar: HBoxContainer
var _s_pres: Button
var _p_kg: Label
var _p_ilerleme: ProgressBar
var _p_dugme: Button
var _g_arac: Button
var _s_restore: Button
var _r_ilerleme: ProgressBar
var _r_yazi: Label
var _hat: Button
var _h_durum: Label
var _h_ilerleme: ProgressBar
var _h_kazanc: Label
var _h_dugme: Button
var _sefer: Button
## Sol kenarda ust uste dizilen durum dugmeleri
var _durumlar: VBoxContainer
var _sube: Button
var _ihale: Button
var _defter: Button
var _defter_rozeti: PanelContainer
var _sefer_yazi: String = "-"


func _ready() -> void:
	_kok = Control.new()
	_kok.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kok)
	dokunma = DokunmaAlani.new()
	_kok.add_child(dokunma)
	isaretler = Isaretler.new()
	_kok.add_child(isaretler)
	_ust_kur()
	_genel_kur()
	_teklif_kur()
	_sokum_kur()
	_pres_kur()
	_restore_kur()
	_hat_kur()
	_kose_kur()
	pencereler = Pencereler.new()
	_kok.add_child(pencereler)
	pencereler.kur(self)
	_bildirim_kur()
	get_viewport().size_changed.connect(_yerlestir)
	_yerlestir()


# --- Yerlesim -----------------------------------------------------------------

func _kenar_boslugu() -> Vector2:
	# Centik ve alt cubuk icin guvenli alan (x: ust, y: alt)
	var pencere := Vector2(DisplayServer.window_get_size())
	var olcek := _kok.get_viewport_rect().size.y / maxf(1.0, pencere.y)
	var ust := 0.0
	var alt := 0.0
	if OS.has_feature("mobile"):
		var g := DisplayServer.get_display_safe_area()
		if g.size.y > 0:
			ust = g.position.y * olcek
			alt = maxf(0.0, pencere.y - g.end.y) * olcek
	return Vector2(ust, alt)


func _yerlestir() -> void:
	var g := _kenar_boslugu()
	var boy := _kok.get_viewport_rect().size
	var ust_en := minf(boy.x - 56.0, 1300.0)
	_ust.position = Vector2((boy.x - ust_en) * 0.5, 28 + g.x)
	_ust.size = Vector2(ust_en, 84)
	_ipucu.offset_top = 132 + g.x
	_surum.position = Vector2(_ust.position.x + 12, 116 + g.x)
	_durumlar.position = Vector2(_ust.position.x, 200 + g.x)
	_defter.position = Vector2(_ust.position.x + ust_en - 100.0, 200 + g.x)
	_bildirim.offset_top = 230 + g.x
	for ad: String in _paneller:
		_panel_yeri(ad)


func _panel_yeri(ad: String) -> void:
	var p: Control = _paneller[ad]
	var boy := _kok.get_viewport_rect().size
	var en := minf(boy.x - 48.0, 1032.0)
	p.custom_minimum_size.x = en
	p.reset_size()
	var alt := 28.0 + _kenar_boslugu().y
	p.position = Vector2((boy.x - en) * 0.5, boy.y - p.size.y - alt)
	if ad == "teklif":
		_kose.reset_size()
		_kose.position = p.position + Vector2(en - _kose.size.x, -_kose.size.y - 20)


func panel(ad: String) -> Control:
	return _paneller[ad]


## Alta yaslanan panel kurar, icine konacak dikey kutuyu verir.
func panel_yap(ad: String, kok: Control, kutulu: bool = true) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU, 40, 34, 30) if kutulu else StyleBoxEmpty.new())
	p.mouse_filter = Control.MOUSE_FILTER_STOP if kutulu else Control.MOUSE_FILTER_IGNORE
	p.visible = false
	kok.add_child(p)
	var v := Stil.dikey(18)
	p.add_child(v)
	_paneller[ad] = p
	p.minimum_size_changed.connect(func() -> void: _panel_yeri.call_deferred(ad))
	return v


## Alttaki paneli degistirir: "", genel, teklif, sokum, pres, restore, hat
func panel_ac(ad: String) -> void:
	if _acik_panel == ad:
		return
	_acik_panel = ad
	for p: String in ["genel", "teklif", "sokum", "pres", "restore", "hat"]:
		_paneller[p].visible = p == ad
	_kose.visible = ad == "teklif"
	if ad != "":
		belir(ad)


func belir(ad: String) -> void:
	_panel_yeri(ad)
	var p: Control = _paneller[ad]
	p.modulate.a = 0.0
	p.create_tween().tween_property(p, "modulate:a", 1.0, 0.18)


func acik_panel() -> String:
	return _acik_panel


# --- Ust cubuk, ipucu, bildirim -------------------------------------------------

func _hap(ikon: String, ikon_renk: Color) -> Array:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(Color(Stil.KOYU, 0.88), 42, 22, 8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := Stil.yatay(12)
	p.add_child(h)
	h.add_child(Stil.resim(ikon, 50, ikon_renk))
	var y := Stil.yazi("", 42)
	h.add_child(y)
	return [p, y]


func _ust_kur() -> void:
	_ust = Stil.yatay(16)
	_kok.add_child(_ust)
	var a := _hap("para", Color.WHITE)
	_ust.add_child(a[0])
	_para_yazi = a[1]
	var bos := Control.new()
	bos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ust.add_child(bos)
	var b := _hap("raf", Color(0.62, 0.80, 1.0))
	_ust.add_child(b[0])
	_raf_yazi = b[1]
	var c := _hap("balya", Color(1.0, 0.72, 0.45))
	_ust.add_child(c[0])
	_balya_yazi = c[1]
	var ayar := _ikon_dugmesi("ayar", 84, 44, Color(Stil.KOYU, 0.88))
	ayar.pressed.connect(pencere_istendi.emit.bind("ayar"))
	_ust.add_child(ayar)
	_surum = Stil.yazi("", 24, Color(1, 1, 1, 0.6), false)
	_kok.add_child(_surum)
	# Cekici yoldayken ya da yukuyle beklerken gorunen dugme
	_durumlar = Stil.dikey(14)
	_kok.add_child(_durumlar)
	_sefer = _durum_dugmesi("kamyon", pencere_istendi.emit.bind("ilan"))
	_hat = _durum_dugmesi("shredder", hat_istendi.emit)
	_sube = _durum_dugmesi("sube", sube_istendi.emit)
	_ihale = _durum_dugmesi("ihale", pencere_istendi.emit.bind("ihale"))
	Stil.renk_ver(_ihale, Stil.KIRMIZI)
	_defter = _ikon_dugmesi("defter", 100, 56, Color(Stil.KOYU, 0.88))
	_defter.pressed.connect(pencere_istendi.emit.bind("defter"))
	_kok.add_child(_defter)
	_defter_rozeti = _rozet_yap(_defter)
	_ipucu = _serit(Color(Stil.KOYU, 0.80), 36)
	_ipucu_yazi = _ipucu.get_child(0)
	_ipucu.visible = false


func _durum_dugmesi(ikon: String, olay: Callable) -> Button:
	var b := Stil.dugme("", Color(0.20, 0.23, 0.30), ikon, 34, 84)
	b.visible = false
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(olay)
	_durumlar.add_child(b)
	return b


## Saniyede bir: sube kasasi, acik ihale ve defterdeki bekleyen isler.
func durumlari_goster(i: Isletme) -> void:
	_sube.visible = i.seviyeler["sube"] > 0
	_sube.text = Stil.para(int(snappedf(i.sube_kasa, 10)))
	_ihale.visible = i.ihale.asama != Ihale.Asama.YOK
	_ihale.text = tr("IHALE_KISA") % Stil.sure(i.ihale.kalan) if i.ihale.asama == Ihale.Asama.ACIK else tr("IHALE_SURUYOR")
	var n := i.gorevler.bekleyen_gorev(i) + i.gorevler.bekleyen_basari(i)
	for s in i.siparisler.liste:
		n += int(i.siparise_verilebilir(s) >= s["adet"] - s["verilen"] - 0.01)
	_defter_rozeti.visible = n > 0
	(_defter_rozeti.get_child(0) as Label).text = str(n)


## Cekicinin durumu: yoldaysa kalan sure, donduyse bekledigi yazar.
func sefer_goster(i: Ilanlar) -> void:
	var y := ""
	if i.yolda_mi():
		y = Stil.sure(i.sefer["kalan"])
	elif i.yuk_hazir_mi():
		y = tr("SEFER_KAPIDA")
	if y == _sefer_yazi:
		return
	_sefer_yazi = y
	_sefer.visible = y != ""
	_sefer.text = y


func _serit(renk: Color, boy: int) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(renk, 30, 30, 10))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var y := Stil.yazi("", boy)
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(y)
	_kok.add_child(p)
	return p


## Seridi yazisina gore boyutlayip yatayda ortalar; uzun metinde yaziyi kucultur.
func _ortala(p: PanelContainer, yazi: Label, boy: int) -> void:
	var sinir := _kok.get_viewport_rect().size.x - 60.0
	yazi.add_theme_font_size_override("font_size", boy)
	while p.get_combined_minimum_size().x > sinir and boy > 22:
		boy -= 2
		yazi.add_theme_font_size_override("font_size", boy)
	var b := p.get_combined_minimum_size()
	p.offset_left = -b.x * 0.5
	p.offset_right = b.x * 0.5
	p.offset_bottom = p.offset_top + b.y


func _bildirim_kur() -> void:
	_bildirim = _serit(Stil.YESIL, 44)
	_bildirim_yazi = _bildirim.get_child(0)
	_bildirim.visible = false


func _process(_delta: float) -> void:
	if Engine.get_process_frames() % 30 == 0:
		_surum.text = "v%s   %d FPS" % [ProjectSettings.get_setting("application/config/version"), Engine.get_frames_per_second()]


func ipucu(anahtar: String) -> void:
	var metin := tr(anahtar) if anahtar != "" else ""
	if _ipucu_yazi.text == metin:
		return
	_ipucu_yazi.text = metin
	_ipucu.visible = metin != ""
	_ortala(_ipucu, _ipucu_yazi, 36)
	_ipucu.modulate.a = 0.0
	_ipucu.create_tween().tween_property(_ipucu, "modulate:a", 1.0, 0.25)


func bildir(metin: String, renk: Color = Stil.YESIL, sure: float = 1.8) -> void:
	if _bildirim_tween != null:
		_bildirim_tween.kill()
	_bildirim_yazi.text = metin
	(_bildirim.get_theme_stylebox("panel") as StyleBoxFlat).bg_color = renk
	_bildirim_yazi.add_theme_color_override("font_color", Color(0.14, 0.12, 0.08) if renk.get_luminance() > 0.55 else Stil.YAZI)
	_bildirim.visible = true
	_ortala(_bildirim, _bildirim_yazi, 44)
	_bildirim.pivot_offset = _bildirim.size * 0.5
	_bildirim.modulate.a = 1.0
	_bildirim.scale = Vector2(0.7, 0.7)
	_bildirim_tween = create_tween()
	_bildirim_tween.tween_property(_bildirim, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_bildirim_tween.tween_interval(sure)
	_bildirim_tween.tween_property(_bildirim, "modulate:a", 0.0, 0.3)
	_bildirim_tween.tween_callback(_bildirim.hide)


## Ekranda yukselip kaybolan yazi (kazanc, ceza).
func ucan_yazi(metin: String, yer: Vector2, renk: Color, boy: int = 52) -> void:
	var y := Stil.yazi(metin, boy, renk)
	y.add_theme_color_override("font_outline_color", Color(0.10, 0.09, 0.08))
	y.add_theme_constant_override("outline_size", 14)
	_kok.add_child(y)
	y.reset_size()
	y.position = yer - y.size * 0.5
	y.position.x = clampf(y.position.x, 20, _kok.get_viewport_rect().size.x - y.size.x - 20)
	var t := y.create_tween()
	t.tween_property(y, "position:y", y.position.y - 170.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(y, "modulate:a", 0.0, 0.45).set_delay(0.75)
	t.tween_callback(y.queue_free)


func para_goster(tutar: int, hemen: bool = false) -> void:
	if _para_tween != null:
		_para_tween.kill()
	if hemen:
		_para_yaz(tutar)
		return
	_para_tween = create_tween()
	_para_tween.tween_method(_para_yaz, _para_gorunen, tutar, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _para_yaz(n: int) -> void:
	_para_gorunen = n
	_para_yazi.text = Stil.para(n)


func stok_goster(isletme: Isletme) -> void:
	_raf_yazi.text = "%d/%d" % [isletme.raf.size(), isletme.raf_kapasitesi()]
	_raf_yazi.add_theme_color_override("font_color", Stil.YAZI if isletme.rafta_yer_var() else Color(1.0, 0.5, 0.4))
	_balya_yazi.text = "%d/%d" % [isletme.balyalar.size(), isletme.balya_kapasitesi()]
	_balya_yazi.add_theme_color_override("font_color", Stil.YAZI if isletme.balyaya_yer_var() else Color(1.0, 0.5, 0.4))
	_ust.queue_sort()


# --- Genel panel ----------------------------------------------------------------

func _genel_kur() -> void:
	var v := panel_yap("genel", _kok, false)
	_g_arac = Stil.dugme(tr("DUGME_ARACA_GIT"), Stil.SARI, "anahtar", 50, 140)
	_g_arac.pressed.connect(araca_git_basildi.emit)
	v.add_child(_g_arac)
	var h := Stil.yatay(20)
	v.add_child(h)
	for t: Array in [["DUGME_SAT", Stil.YESIL, "etiket", "satis"], ["DUGME_ILAN", Color(0.93, 0.52, 0.20), "ilan", "ilan"], ["DUGME_YUKSELT", Stil.MAVI, "yukselt", "yukselt"]]:
		var b := Stil.dugme(tr(t[0]), t[1], t[2], 40, 132)
		Stil.dar_kenar(b, 12)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(pencere_istendi.emit.bind(t[3]))
		h.add_child(b)
		if t[3] == "yukselt":
			_rozet_ekle(b)


## Pazarlik sirasinda da depoya ve yukseltmelere ulasilsin: panelin sag ustunde iki kucuk dugme.
func _kose_kur() -> void:
	_kose = Stil.dikey(16)
	_kose.visible = false
	_kok.add_child(_kose)
	for t: Array in [["yukselt", Stil.MAVI, "yukselt"], ["ilan", Color(0.93, 0.52, 0.20), "ilan"], ["etiket", Stil.YESIL, "satis"]]:
		var b := _ikon_dugmesi(t[0], 124, 56, t[1])
		b.pressed.connect(pencere_istendi.emit.bind(t[2]))
		_kose.add_child(b)
		if t[2] == "yukselt":
			_rozet_ekle(b)


## Dugmenin kosesinde alinabilir yukseltme sayisi.
func _rozet_ekle(b: Button) -> void:
	_rozetler.append(_rozet_yap(b))


func _rozet_yap(b: Button) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(Stil.KIRMIZI, 26, 16, 0))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.offset_right = 10
	p.offset_top = -16
	var y := Stil.yazi("", 34)
	y.custom_minimum_size.x = 22
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(y)
	b.add_child(p)
	p.visible = false
	return p


func genel_guncelle(sokum_var: bool, alinabilir: int) -> void:
	_g_arac.visible = sokum_var
	for p in _rozetler:
		p.visible = alinabilir > 0
		(p.get_child(0) as Label).text = str(alinabilir)


# --- Teklif -----------------------------------------------------------------------

func _teklif_kur() -> void:
	var v := panel_yap("teklif", _kok)
	var ust := Stil.yatay(20)
	v.add_child(ust)
	var renk_kutu := PanelContainer.new()
	renk_kutu.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU2, 20, 12, 12))
	renk_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_t_renk = Stil.resim("arac_binek", 84)
	renk_kutu.add_child(_t_renk)
	ust.add_child(renk_kutu)
	var yazilar := Stil.dikey(-8)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(yazilar)
	_t_baslik = Stil.yazi("", 52)
	yazilar.add_child(_t_baslik)
	_t_fiyat = Stil.yazi("", 38, Stil.SARI)
	yazilar.add_child(_t_fiyat)
	_t_bilgi = GridContainer.new()
	_t_bilgi.columns = 2
	_t_bilgi.add_theme_constant_override("h_separation", 24)
	_t_bilgi.add_theme_constant_override("v_separation", 2)
	_t_bilgi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_t_bilgi)
	var h := Stil.yatay(18)
	v.add_child(h)
	_t_al = Stil.dugme("", Stil.YESIL, "", 48)
	_t_al.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t_al.pressed.connect(al_basildi.emit)
	h.add_child(_t_al)
	var gec := Stil.dugme(tr("DUGME_GEC"), Stil.GRI, "", 44)
	gec.custom_minimum_size.x = 190
	gec.pressed.connect(gec_basildi.emit)
	h.add_child(gec)
	_t_pazarlik_yazi = Stil.yazi(tr("DUGME_PAZARLIK"), 32, Stil.YAZI_SOLUK, false)
	_t_pazarlik_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_t_pazarlik_yazi)
	_t_teklifler = Stil.yatay(16)
	v.add_child(_t_teklifler)


func teklif_goster(pazarlik: Pazarlik, para: int, preslenmis_deger: int, stok_var: bool) -> void:
	var a := pazarlik.arac
	_t_baslik.text = tr(a.tanim()["ad"])
	_t_renk.texture = Stil.ikon("arac_" + a.tur)
	_t_renk.modulate = a.renk.lightened(0.25)
	if a.istenen <= 0:
		_t_fiyat.text = tr("TEKLIF_BEDAVA")
	elif pazarlik.tur_sayisi == 0:
		_t_fiyat.text = tr("TEKLIF_BASLIK") % Stil.para(pazarlik.guncel_fiyat)
	else:
		_t_fiyat.text = tr("TEKLIF_KARSI") % Stil.para(pazarlik.guncel_fiyat)
	for c in _t_bilgi.get_children():
		c.queue_free()
	var ort := a.genel_durum()
	var eksik := 0
	for kimlik: String in a.parcalar:
		eksik += int(a.parcalar[kimlik]["eksik"])
	_bilgi_satiri(tr("TEKLIF_GENEL"), Stil.durum_yazisi(ort), Stil.durum_rengi(ort))
	_bilgi_satiri(tr("TEKLIF_EKSIK"), tr("TEKLIF_YOK") if eksik == 0 else tr("TEKLIF_ADET") % eksik, Stil.YAZI if eksik == 0 else Color(0.96, 0.52, 0.36))
	_bilgi_satiri(tr("TEKLIF_HURDA"), "%s  (%d kg)" % [Stil.para(preslenmis_deger), int(a.kalan_kg())], Stil.YAZI)
	var yeter := para >= pazarlik.guncel_fiyat
	_t_al.text = tr("DUGME_AL") % (Stil.para(pazarlik.guncel_fiyat) if a.istenen > 0 else "") if yeter else tr("DUGME_ONCE_SAT" if stok_var else "DUGME_PARA_YOK")
	_t_al.disabled = not yeter and not stok_var
	for c in _t_teklifler.get_children():
		c.queue_free()
	var pazarlik_var := a.istenen > 0 and not pazarlik.bitti
	_t_pazarlik_yazi.visible = pazarlik_var
	_t_teklifler.visible = pazarlik_var
	if pazarlik_var:
		_t_pazarlik_yazi.text = tr("DUGME_PAZARLIK") if pazarlik.tur_sayisi == 0 else tr("TEKLIF_SON")
		for tutar in pazarlik.teklifler():
			var b := Stil.dugme(Stil.para(tutar), Stil.MAVI, "", 38, 104)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.disabled = tutar > para
			b.pressed.connect(func() -> void: teklif_secildi.emit(tutar))
			_t_teklifler.add_child(b)
	panel_ac("teklif")


func _bilgi_satiri(ad: String, deger: String, renk: Color) -> void:
	var a := Stil.yazi(ad, 34, Stil.YAZI_SOLUK, false)
	a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_t_bilgi.add_child(a)
	_t_bilgi.add_child(Stil.yazi(deger, 36, renk))


# --- Sokum -------------------------------------------------------------------------

func _ikon_dugmesi(ikon: String, en: int = 128, boy: int = 52, renk: Color = Stil.KOYU2.lightened(0.12)) -> Button:
	var b := Stil.dugme("", renk, ikon, boy, en)
	b.custom_minimum_size.x = en
	for d: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var k := b.get_theme_stylebox(d).duplicate() as StyleBoxFlat
		k.content_margin_left = 8
		k.content_margin_right = 8
		b.add_theme_stylebox_override(d, k)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


func _sokum_kur() -> void:
	var v := panel_yap("sokum", _kok)
	var ust := Stil.yatay(16)
	v.add_child(ust)
	_s_ad = Stil.yazi("", 46)
	_s_ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(_s_ad)
	_s_ek = Stil.yazi("", 40, Stil.SARI)
	ust.add_child(_s_ek)
	_s_ilerleme = Stil.ilerleme(Stil.SARI)
	v.add_child(_s_ilerleme)
	var orta := Stil.yatay(14)
	v.add_child(orta)
	_s_bilgi = Stil.yazi("", 34, Stil.YAZI_SOLUK, false)
	_s_bilgi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	orta.add_child(_s_bilgi)
	_s_sivilar = Stil.yatay(10)
	orta.add_child(_s_sivilar)
	_s_restore = Stil.dugme(tr("DUGME_RESTORE"), Stil.YESIL, "yildiz", 46, 120)
	_s_restore.pressed.connect(restore_basildi.emit)
	v.add_child(_s_restore)
	var alt := Stil.yatay(16)
	v.add_child(alt)
	var geri := _ikon_dugmesi("geri")
	geri.pressed.connect(geri_basildi.emit)
	alt.add_child(geri)
	var don := _ikon_dugmesi("dondur")
	don.pressed.connect(diger_yan_basildi.emit)
	alt.add_child(don)
	_s_pres = Stil.dugme(tr("DUGME_PRESE"), Stil.SARI, "pres", 46)
	_s_pres.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_s_pres.pressed.connect(prese_basildi.emit)
	alt.add_child(_s_pres)


## Tutulan is yoksa aracin ozetini, varsa isin ilerlemesini yazar.
func sokum_goster(a: AracKaydi, kimlik: String, sivi: bool) -> void:
	_s_restore.visible = a.restore_edilebilir_mi()
	if kimlik == "":
		var n := a.kalan_parca_sayisi()
		_s_ad.text = tr("SOKUM_KALAN") % n if n > 0 else tr("SOKUM_BOS")
		_s_ek.text = Stil.para(a.kalan_parca_degeri()) if n > 0 else ""
		_s_ek.add_theme_color_override("font_color", Stil.SARI)
		_s_ilerleme.value = 0.0
		_s_ilerleme.modulate.a = 0.35
	elif sivi:
		_s_ad.text = tr(Veri.sivilar()[kimlik]["ad"])
		_s_ek.text = "%s L" % Stil.ondalik(float(a.sivilar[kimlik]["litre"]) * float(a.sivilar[kimlik]["ilerleme"]))
		_s_ilerleme.value = a.sivilar[kimlik]["ilerleme"]
		_s_ilerleme.modulate.a = 1.0
	else:
		var p: Dictionary = a.parcalar[kimlik]
		_s_ad.text = tr(Veri.parcalar()[p["tur"]]["ad"])
		_s_ek.text = "%s  %s" % [Stil.durum_yazisi(p["durum"]), Stil.para(a.parca_degeri(kimlik))]
		_s_ek.add_theme_color_override("font_color", Stil.durum_rengi(p["durum"]))
		_s_ilerleme.value = p["ilerleme"]
		_s_ilerleme.modulate.a = 1.0


func sivilari_goster(a: AracKaydi) -> void:
	for c in _s_sivilar.get_children():
		_s_sivilar.remove_child(c)
		c.queue_free()
	for ad: String in a.sivilar:
		var bos: bool = a.sivilar[ad]["bosaldi"]
		_s_sivilar.add_child(Stil.resim("tamam" if bos else "damla", 46, Stil.YESIL if bos else Color.html(Veri.sivilar()[ad]["renk"]).lightened(0.15)))
	_s_bilgi.text = tr("PRES_KG") % int(a.kalan_kg())


# --- Pres --------------------------------------------------------------------------

func _pres_kur() -> void:
	var v := panel_yap("pres", _kok)
	var h := Stil.yatay(16)
	v.add_child(h)
	var b := Stil.yazi(tr("PRES_BASLIK"), 46)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(b)
	_p_kg = Stil.yazi("", 38, Stil.SARI)
	h.add_child(_p_kg)
	_p_ilerleme = Stil.ilerleme(Stil.KIRMIZI, 44)
	v.add_child(_p_ilerleme)
	_p_dugme = Stil.dugme(tr("DUGME_PRESLE"), Stil.SARI, "pres", 50, 160)
	_p_dugme.button_down.connect(func() -> void: pres_tutuldu.emit(true))
	_p_dugme.button_up.connect(func() -> void: pres_tutuldu.emit(false))
	v.add_child(_p_dugme)


func pres_goster(oran: float, kg: int) -> void:
	_p_ilerleme.value = oran
	_p_kg.text = tr("PRES_KG") % kg


func _restore_kur() -> void:
	var v := panel_yap("restore", _kok)
	var h := Stil.yatay(16)
	v.add_child(h)
	var b := Stil.yazi(tr("RESTORE_BASLIK"), 46)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(b)
	_r_yazi = Stil.yazi("", 38, Stil.SARI)
	h.add_child(_r_yazi)
	_r_ilerleme = Stil.ilerleme(Stil.YESIL, 44)
	v.add_child(_r_ilerleme)
	var d := Stil.dugme(tr("DUGME_RESTORE_TUT"), Stil.YESIL, "yildiz", 46, 160)
	d.button_down.connect(func() -> void: pres_tutuldu.emit(true))
	d.button_up.connect(func() -> void: pres_tutuldu.emit(false))
	v.add_child(d)


func restore_goster(oran: float, satis: int) -> void:
	_r_ilerleme.value = oran
	_r_yazi.text = tr("RESTORE_SATIS") % Stil.para(satis)


func _hat_kur() -> void:
	var v := panel_yap("hat", _kok)
	v.add_child(Stil.yazi(tr("HAT_BASLIK"), 48))
	_h_durum = Stil.yazi("", 38, Stil.SARI)
	v.add_child(_h_durum)
	_h_ilerleme = Stil.ilerleme(Stil.SARI, 36)
	v.add_child(_h_ilerleme)
	_h_kazanc = Stil.yazi("", 32, Stil.YAZI_SOLUK, false)
	v.add_child(_h_kazanc)
	var alt := Stil.yatay(16)
	v.add_child(alt)
	var geri := _ikon_dugmesi("geri", 128, 56, Stil.GRI)
	geri.pressed.connect(hat_geri.emit)
	alt.add_child(geri)
	_h_dugme = Stil.dugme("", Stil.YESIL, "shredder", 44, 128)
	_h_dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_h_dugme.pressed.connect(hat_cevir.emit)
	alt.add_child(_h_dugme)


## Ustteki hat dugmesi ve acilan panel saniyede bir tazelenir.
func hat_goster(i: Isletme) -> void:
	var d := i.hat_durumu()
	_hat.visible = d != ""
	if d == "":
		return
	var dolu := d.begins_with("dolu:")
	var kisa := tr("HAT_KISA_CALISIYOR") % ceili(i.hat["kalan"])
	if dolu:
		kisa = tr("HAT_KISA_DOLU")
	elif d == "bekliyor":
		kisa = tr("HAT_KISA_BEKLIYOR")
	elif d == "kapali":
		kisa = tr("HAT_KISA_KAPALI")
	if _hat.text != kisa:
		_hat.text = kisa
		Stil.renk_ver(_hat, Stil.KIRMIZI if dolu else Color(0.20, 0.23, 0.30))
	var oran := 0.0
	match d:
		"kapali", "bekliyor":
			_h_durum.text = tr("HAT_" + d.to_upper())
		"besleme":
			_h_durum.text = tr("HAT_BESLEME")
		_:
			oran = 1.0 - i.hat["kalan"] / i.hat["balya"]["kg"]
			_h_durum.text = tr("HAT_DOLU") % tr(Piyasa.metaller()[d.trim_prefix("dolu:")]["ad"]) if dolu else tr("HAT_PARCALAMA") % Stil.kg(i.hat["kalan"])
	_h_durum.add_theme_color_override("font_color", Color(1.0, 0.5, 0.4) if dolu else Stil.SARI)
	_h_ilerleme.value = oran
	_h_kazanc.text = tr("HAT_KAZANC") % [Stil.ondalik(i.piyasa.fiyat("demir") * i.etki("pres", "balya_carpani"), 1), Stil.ondalik(i.hat_kg_degeri(), 1)]
	_h_dugme.text = tr("HAT_DURDUR" if i.hat["acik"] else "HAT_CALISTIR")
	Stil.renk_ver(_h_dugme, Stil.GRI if i.hat["acik"] else Stil.YESIL)
	var yazi := Stil.YAZI if i.hat["acik"] else Color(0.14, 0.12, 0.08)
	for r: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_hover_pressed_color"]:
		_h_dugme.add_theme_color_override(r, yazi)


# --- Pencereler ------------------------------------------------------------------------

func pencere_acik() -> bool:
	return pencereler.acik != ""


func pencereleri_kapat() -> void:
	pencereler.kapat()

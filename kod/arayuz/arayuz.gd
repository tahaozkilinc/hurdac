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
signal sivi_onaylandi
signal pres_tutuldu(basili: bool)
signal satis_acildi
signal satis_secildi(parca: bool, balya: bool, sivi: bool)

var dokunma: DokunmaAlani
var isaretler: Isaretler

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
var _ortu: ColorRect

var _t_baslik: Label
var _t_renk: ColorRect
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
var _g_sat: Button
var _satis_liste: VBoxContainer
var _satis_hepsi: Button
var _uyari_metin: Label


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
	_ortu = ColorRect.new()
	_ortu.color = Color(0, 0, 0, 0.45)
	_ortu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ortu.visible = false
	_kok.add_child(_ortu)
	_satis_kur()
	_uyari_kur()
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


func _panel(ad: String, kutulu: bool = true) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU, 40, 34, 30) if kutulu else StyleBoxEmpty.new())
	p.mouse_filter = Control.MOUSE_FILTER_STOP if kutulu else Control.MOUSE_FILTER_IGNORE
	p.visible = false
	_kok.add_child(p)
	var v := Stil.dikey(18)
	p.add_child(v)
	_paneller[ad] = p
	p.minimum_size_changed.connect(func() -> void: _panel_yeri.call_deferred(ad))
	return v


## Alttaki paneli degistirir: "", genel, teklif, sokum, pres
func panel_ac(ad: String) -> void:
	if _acik_panel == ad:
		return
	_acik_panel = ad
	for p: String in ["genel", "teklif", "sokum", "pres"]:
		_paneller[p].visible = p == ad
	if ad != "":
		_belir(ad)


func _belir(ad: String) -> void:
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
	_surum = Stil.yazi("", 24, Color(1, 1, 1, 0.6), false)
	_kok.add_child(_surum)
	_ipucu = _serit(Color(Stil.KOYU, 0.80), 36)
	_ipucu_yazi = _ipucu.get_child(0)
	_ipucu.visible = false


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
	var v := _panel("genel", false)
	var h := Stil.yatay(20)
	v.add_child(h)
	_g_arac = Stil.dugme(tr("DUGME_ARACA_GIT"), Stil.SARI, "anahtar", 50, 140)
	_g_arac.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_g_arac.size_flags_stretch_ratio = 1.5
	_g_arac.pressed.connect(araca_git_basildi.emit)
	h.add_child(_g_arac)
	_g_sat = Stil.dugme(tr("DUGME_SAT"), Stil.YESIL, "kamyon", 50, 140)
	_g_sat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_g_sat.pressed.connect(satis_acildi.emit)
	h.add_child(_g_sat)


func genel_guncelle(sokum_var: bool, satis_olur: bool) -> void:
	_g_arac.visible = sokum_var
	_g_sat.visible = satis_olur


# --- Teklif -----------------------------------------------------------------------

func _teklif_kur() -> void:
	var v := _panel("teklif")
	var ust := Stil.yatay(20)
	v.add_child(ust)
	var renk_kutu := PanelContainer.new()
	renk_kutu.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU2, 20, 12, 12))
	renk_kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_t_renk = ColorRect.new()
	_t_renk.custom_minimum_size = Vector2(70, 70)
	_t_renk.mouse_filter = Control.MOUSE_FILTER_IGNORE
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


func teklif_goster(pazarlik: Pazarlik, para: int, preslenmis_deger: int) -> void:
	var a := pazarlik.arac
	_t_baslik.text = tr(a.tanim()["ad"])
	_t_renk.color = a.renk
	if a.istenen <= 0:
		_t_fiyat.text = tr("TEKLIF_BEDAVA")
	elif pazarlik.tur_sayisi == 0:
		_t_fiyat.text = tr("TEKLIF_BASLIK") % Stil.para(pazarlik.guncel_fiyat)
	else:
		_t_fiyat.text = tr("TEKLIF_KARSI") % Stil.para(pazarlik.guncel_fiyat)
	for c in _t_bilgi.get_children():
		c.queue_free()
	var ort := 0.0
	var eksik := 0
	for kimlik: String in a.parcalar:
		ort += a.parcalar[kimlik]["durum"]
		eksik += int(a.parcalar[kimlik]["eksik"])
	ort /= a.parcalar.size()
	_bilgi_satiri(tr("TEKLIF_GENEL"), Stil.durum_yazisi(ort), Stil.durum_rengi(ort))
	_bilgi_satiri(tr("TEKLIF_EKSIK"), tr("TEKLIF_YOK") if eksik == 0 else tr("TEKLIF_ADET") % eksik, Stil.YAZI if eksik == 0 else Color(0.96, 0.52, 0.36))
	_bilgi_satiri(tr("TEKLIF_HURDA"), "%s  (%d kg)" % [Stil.para(preslenmis_deger), int(a.kalan_kg())], Stil.YAZI)
	var yeter := para >= pazarlik.guncel_fiyat
	_t_al.text = tr("DUGME_AL") % (Stil.para(pazarlik.guncel_fiyat) if a.istenen > 0 else "") if yeter else tr("DUGME_ONCE_SAT")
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

func _yuvarlak(ikon: String) -> Button:
	var b := Stil.dugme("", Stil.KOYU2.lightened(0.12), ikon, 52, 128)
	b.custom_minimum_size.x = 128
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


func _sokum_kur() -> void:
	var v := _panel("sokum")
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
	var alt := Stil.yatay(16)
	v.add_child(alt)
	var geri := _yuvarlak("geri")
	geri.pressed.connect(geri_basildi.emit)
	alt.add_child(geri)
	var don := _yuvarlak("dondur")
	don.pressed.connect(diger_yan_basildi.emit)
	alt.add_child(don)
	_s_pres = Stil.dugme(tr("DUGME_PRESE"), Stil.SARI, "pres", 46)
	_s_pres.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_s_pres.pressed.connect(prese_basildi.emit)
	alt.add_child(_s_pres)


## Tutulan is yoksa aracin ozetini, varsa isin ilerlemesini yazar.
func sokum_goster(a: AracKaydi, kimlik: String, sivi: bool) -> void:
	if kimlik == "":
		var n := a.kalan_parca_sayisi()
		_s_ad.text = tr("SOKUM_KALAN") % n if n > 0 else tr("SOKUM_BOS")
		_s_ek.text = Stil.para(a.kalan_parca_degeri()) if n > 0 else ""
		_s_ek.add_theme_color_override("font_color", Stil.SARI)
		_s_ilerleme.value = 0.0
		_s_ilerleme.modulate.a = 0.35
	elif sivi:
		_s_ad.text = tr(Veri.sivilar()[kimlik]["ad"])
		_s_ek.text = "%.1f L" % (float(a.sivilar[kimlik]["litre"]) * float(a.sivilar[kimlik]["ilerleme"]))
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
	var v := _panel("pres")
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


# --- Uyari ve satis pencereleri --------------------------------------------------------

func _pencere_ac(ad: String, acik: bool) -> void:
	_ortu.visible = acik
	_paneller[ad].visible = acik
	if acik:
		_belir(ad)


func pencere_acik() -> bool:
	return _ortu.visible


func pencereleri_kapat() -> void:
	_pencere_ac("satis", false)
	_pencere_ac("uyari", false)


func _uyari_kur() -> void:
	var v := _panel("uyari")
	var h := Stil.yatay(20)
	v.add_child(h)
	h.add_child(Stil.resim("uyari", 84))
	h.add_child(Stil.yazi(tr("SIVI_UYARI_BASLIK"), 52))
	_uyari_metin = Stil.yazi("", 38, Stil.YAZI, false)
	_uyari_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_uyari_metin)
	var d := Stil.yatay(18)
	v.add_child(d)
	var once := Stil.dugme(tr("DUGME_ONCE_BOSALT"), Stil.YESIL, "damla", 42)
	once.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	once.pressed.connect(pencereleri_kapat)
	d.add_child(once)
	var yine := Stil.dugme(tr("DUGME_YINE_PRESLE"), Stil.KIRMIZI, "", 42)
	yine.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yine.pressed.connect(func() -> void:
		pencereleri_kapat()
		sivi_onaylandi.emit())
	d.add_child(yine)


func sivi_uyarisi(ceza: int) -> void:
	_uyari_metin.text = tr("SIVI_UYARI_METIN") % Stil.para(ceza)
	_pencere_ac("uyari", true)


func _satis_kur() -> void:
	var v := _panel("satis")
	v.add_child(Stil.yazi(tr("SATIS_BASLIK"), 52))
	_satis_liste = Stil.dikey(14)
	v.add_child(_satis_liste)
	var h := Stil.yatay(18)
	v.add_child(h)
	_satis_hepsi = Stil.dugme("", Stil.YESIL, "kamyon", 44, 136)
	_satis_hepsi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_satis_hepsi.pressed.connect(_satis_sec.bind(true, true, true))
	h.add_child(_satis_hepsi)
	var kapat := Stil.dugme(tr("DUGME_KAPAT"), Stil.GRI, "", 40, 136)
	kapat.custom_minimum_size.x = 210
	kapat.pressed.connect(pencereleri_kapat)
	h.add_child(kapat)


func _satis_sec(parca: bool, balya: bool, sivi: bool) -> void:
	pencereleri_kapat()
	satis_secildi.emit(parca, balya, sivi)


func satis_goster(isletme: Isletme) -> void:
	for c in _satis_liste.get_children():
		_satis_liste.remove_child(c)
		c.queue_free()
	_satis_satiri("raf", tr("SATIS_PARCALAR"), tr("SATIS_ADET") % isletme.raf.size(), isletme.raf_degeri(), _satis_sec.bind(true, false, false))
	_satis_satiri("balya", tr("SATIS_BALYALAR"), tr("SATIS_ADET") % isletme.balyalar.size(), isletme.balya_degeri(), _satis_sec.bind(false, true, false))
	_satis_satiri("damla", tr("SATIS_SIVILAR"), tr("SATIS_LITRE") % int(isletme.sivi_litresi()), isletme.sivi_degeri(), _satis_sec.bind(false, false, true))
	_satis_hepsi.text = tr("DUGME_HEPSINI_SAT") % Stil.para(isletme.stok_degeri())
	_pencere_ac("satis", true)


func _satis_satiri(ikon: String, ad: String, miktar: String, deger: int, olay: Callable) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU2, 26, 22, 14))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := Stil.yatay(20)
	p.add_child(h)
	h.add_child(Stil.resim(ikon, 62))
	var y := Stil.dikey(-10)
	y.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	y.add_child(Stil.yazi(ad, 42))
	y.add_child(Stil.yazi(miktar, 32, Stil.YAZI_SOLUK, false))
	h.add_child(y)
	var b := Stil.dugme(Stil.para(deger), Stil.YESIL, "", 40, 100)
	b.custom_minimum_size.x = 290
	b.disabled = deger <= 0
	b.pressed.connect(olay)
	h.add_child(b)
	_satis_liste.add_child(p)

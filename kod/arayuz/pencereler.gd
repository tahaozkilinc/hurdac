class_name Pencereler
extends Control
## Ekrani karartip acilan pencereler: depo ve piyasa, parca rafi, yukseltmeler, ayarlar, onay, donus.
## Isletmeyi yalnizca okur; secimleri isaretle bildirir.

signal satis_secildi(kalemler: Array[String])
signal ayir_secildi(nolar: Array[int])
signal yukselt_secildi(ad: String)
signal ilan_secildi(no: int)
signal yeni_oyun_secildi
## -1: uc gorevin ek odulu
signal gorev_secildi(no: int)
signal basari_secildi(kimlik: String)
signal siparis_secildi(no: int)
signal tasin_secildi
signal ihaleye_girildi
signal ihale_teklifi

const RAF_SAYFASI := 6
const GRUPLAR: Array[String] = ["sokum", "isleme", "cekici", "hat", "isci"]
const DEFTER: Array[String] = ["gorev", "siparis", "album", "basari", "sehir"]

var isletme: Isletme
## Alici kamyonu yoldayken yeni satis baslatilamaz.
var satis_suruyor := false
var son_kayit := ""
var acik := ""

var _ara: Arayuz
var _ortu: ColorRect
var _satis: Dictionary = {}
var _satis_hepsi: Button
var _raf_baslik: Label
var _raf_liste: VBoxContainer
var _raf_sayfa := 0
var _raf_sayfa_yazi: Label
var _raf_cevirme: HBoxContainer
var _raf_hepsi: Button
var _yuk_sekmeler: Dictionary = {}
var _yuk_liste: VBoxContainer
var _yuk_grup := "sokum"
var _ilan_durum: Label
var _ilan_ilerleme: ProgressBar
var _ilan_satirlari: Array[Dictionary] = []
var _ilan_saati := 0.0
var _cekici_mesgul := false
var _ayar_metin: Label
var _onay_baslik: Label
var _onay_metin: Label
var _onay_hayir: Button
var _onay_evet: Button
var _onay_olayi: Callable
var _donus_metin: Label
var _donus_para: Label
var _donus_alt: Label
var _yenile_bekliyor := false
var _defter_sekmeler: Dictionary = {}
var _defter_liste: VBoxContainer
var _defter_sayfa := "gorev"
var _defter_saati := 0.0
var _i_araclar: HBoxContainer
var _i_deger: Label
var _i_fiyat: Label
var _i_lider: Label
var _i_sayac: ProgressBar
var _i_dugme: Button


func _process(_delta: float) -> void:
	if _yenile_bekliyor and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		yenile()
	if acik == "ihale":
		_ihale_canli()
	elif acik == "defter" and _defter_sayfa == "siparis":
		_defter_saati += _delta
		if _defter_saati > 1.0:
			_defter_saati = 0.0
			yenile()


func kur(ara: Arayuz) -> void:
	_ara = ara
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ortu = ColorRect.new()
	_ortu.color = Color(0, 0, 0, 0.45)
	_ortu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ortu.visible = false
	add_child(_ortu)
	_satis_kur()
	_raf_kur()
	_yukselt_kur()
	_ilan_kur()
	_ayar_kur()
	_onay_kur()
	_donus_kur()
	_defter_kur()
	_ihale_kur()


func ac(ad: String) -> void:
	if acik != "":
		_ara.panel(acik).visible = false
	acik = ad
	_ortu.visible = ad != ""
	if ad == "":
		return
	_raf_sayfa = 0
	yenile()
	_ara.panel(ad).visible = true
	_ara.belir(ad)


func kapat() -> void:
	ac("")


## Stok, para veya fiyat degisince acik pencereyi tazeler. Parmak ekrandayken bekler: isciler
## surekli stok degistirirken basilan dugme parmagin altindan silinmesin.
func yenile() -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_yenile_bekliyor = true
		return
	_yenile_bekliyor = false
	match acik:
		"satis":
			_satis_yaz()
		"raf":
			_raf_yaz()
		"yukselt":
			_yukselt_yaz()
		"ilan":
			_ilan_yaz()
		"ayar":
			_ayar_yaz()
		"defter":
			_defter_yaz()
		"ihale":
			_ihale_yaz()


# --- Ortak parcalar -----------------------------------------------------------------

func _satir(kok: Control, bosluk: int = 14) -> HBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU2, 26, 22, bosluk))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := Stil.yatay(20)
	p.add_child(h)
	kok.add_child(p)
	return h


func _genis(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


func _ortada(c: Control) -> Control:
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c


func _kapat_dugmesi(metin: String = "DUGME_KAPAT", olay: Callable = kapat) -> Button:
	var b := Stil.dugme(tr(metin), Stil.GRI, "", 40, 128)
	b.custom_minimum_size.x = 210
	b.pressed.connect(olay)
	return b


static func _bosalt(kok: Node) -> void:
	for c in kok.get_children():
		kok.remove_child(c)
		c.queue_free()


# --- Depo ve piyasa -------------------------------------------------------------------

func _satis_kur() -> void:
	var v := _ara.panel_yap("satis", self)
	v.add_child(Stil.yazi(tr("SATIS_BASLIK"), 52))
	var liste := Stil.dikey(12)
	v.add_child(liste)
	for kalem in Isletme.KALEMLER:
		var metal := Piyasa.metaller().has(kalem)
		var h := _satir(liste, 12)
		var ikon_adi: String = "kasa" if metal else {"parca": "raf", "balya": "balya", "kulce": "kulce", "sivi": "damla"}[kalem]
		h.add_child(_ortada(Stil.resim(ikon_adi, 62, Color.html(Piyasa.metaller()[kalem]["renk"]).lightened(0.3) if metal else Color.WHITE)))
		var y := Stil.dikey(-10)
		h.add_child(_genis(y))
		var ad: String = Piyasa.metaller()[kalem]["ad"] if metal else {"parca": "SATIS_PARCALAR", "balya": "SATIS_BALYALAR", "kulce": "SATIS_KULCELER", "sivi": "SATIS_SIVILAR"}[kalem]
		y.add_child(Stil.yazi(tr(ad), 40))
		var s := {"miktar": Stil.yazi("", 32, Stil.YAZI_SOLUK, false)}
		y.add_child(s["miktar"])
		if metal:
			var o := Stil.dikey(0)
			h.add_child(_ortada(o))
			s["grafik"] = Grafik.new()
			s["grafik"].custom_minimum_size = Vector2(250, 50)
			o.add_child(s["grafik"])
			var f := Stil.yatay(10)
			o.add_child(f)
			s["fiyat"] = Stil.yazi("", 32, Stil.YAZI, false)
			f.add_child(_genis(s["fiyat"]))
			s["oran"] = Stil.yazi("", 32)
			f.add_child(s["oran"])
		elif kalem == "parca":
			s["raf"] = Stil.dugme(tr("DUGME_RAFA_BAK"), Stil.MAVI, "", 34, 92)
			s["raf"].custom_minimum_size.x = 200
			s["raf"].pressed.connect(ac.bind("raf"))
			h.add_child(_ortada(s["raf"]))
		var b := Stil.dugme("", Stil.YESIL, "", 38, 92)
		b.custom_minimum_size.x = 262
		b.pressed.connect(_satis_sec.bind([kalem] as Array[String]))
		h.add_child(_ortada(b))
		s["dugme"] = b
		s["satir"] = h.get_parent()
		_satis[kalem] = s
	var alt := Stil.yatay(18)
	v.add_child(alt)
	_satis_hepsi = Stil.dugme("", Stil.YESIL, "kamyon", 44, 128)
	_satis_hepsi.pressed.connect(func() -> void: _satis_sec(Isletme.KALEMLER))
	alt.add_child(_genis(_satis_hepsi))
	alt.add_child(_kapat_dugmesi())


func _satis_sec(kalemler: Array[String]) -> void:
	kapat()
	satis_secildi.emit(kalemler)


func _satis_yaz() -> void:
	for kalem: String in _satis:
		var s: Dictionary = _satis[kalem]
		var deger := isletme.kalem_degeri(kalem)
		var b: Button = s["dugme"]
		b.text = Stil.para(deger)
		b.disabled = deger <= 0 or satis_suruyor
		match kalem:
			"parca":
				s["miktar"].text = tr("SATIS_DOLULUK") % [isletme.raf.size(), isletme.raf_kapasitesi()]
				s["raf"].disabled = isletme.raf.is_empty()
			"balya":
				s["miktar"].text = tr("SATIS_BALYA") % [isletme.balyalar.size(), isletme.balya_kapasitesi(), Stil.kg(isletme.balya_kg())]
			"kulce":
				s["satir"].visible = isletme.seviyeler["firin"] > 0
				s["miktar"].text = tr("SATIS_KULCE") % [isletme.kulce_sayisi(), isletme.kulce_kapasitesi()]
			"sivi":
				s["miktar"].text = tr("SATIS_LITRE") % int(isletme.sivi_litresi())
			_:
				s["miktar"].text = "%s / %s" % [Stil.ondalik(isletme.metaller[kalem], 1), Stil.kg(isletme.kasa_kapasitesi(kalem))]
				s["fiyat"].text = tr("SATIS_KG_FIYATI") % Stil.ondalik(isletme.piyasa.fiyat(kalem), 1)
				var oran := isletme.piyasa.oran(kalem)
				s["oran"].text = Stil.yuzde(oran - 1.0)
				s["oran"].add_theme_color_override("font_color", Stil.fiyat_rengi(oran))
				s["grafik"].goster(isletme.piyasa.durum[kalem]["gecmis"])
	var toplam := isletme.stok_degeri()
	_satis_hepsi.disabled = toplam <= 0 or satis_suruyor
	_satis_hepsi.text = tr("DUGME_KAMYON_YOLDA") if satis_suruyor else (tr("DUGME_HEPSINI_SAT") % Stil.para(toplam) if toplam > 0 else tr("SATIS_BOS"))


# --- Parca rafi --------------------------------------------------------------------------

func _raf_kur() -> void:
	var v := _ara.panel_yap("raf", self)
	_raf_baslik = Stil.yazi("", 50)
	v.add_child(_raf_baslik)
	var acik_metin := Stil.yazi(tr("RAF_ACIKLAMA"), 32, Stil.YAZI_SOLUK, false)
	acik_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(acik_metin)
	_raf_liste = Stil.dikey(10)
	v.add_child(_raf_liste)
	_raf_cevirme = Stil.yatay(20)
	_raf_cevirme.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(_raf_cevirme)
	for yon: int in [-1, 1]:
		var b := Stil.dugme("", Stil.MAVI, "geri" if yon < 0 else "ileri", 40, 92)
		b.custom_minimum_size.x = 170
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(func() -> void:
			_raf_sayfa += yon
			_raf_yaz())
		_raf_cevirme.add_child(b)
	_raf_sayfa_yazi = Stil.yazi("", 40)
	_raf_sayfa_yazi.custom_minimum_size.x = 160
	_raf_sayfa_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raf_cevirme.add_child(_raf_sayfa_yazi)
	_raf_cevirme.move_child(_raf_sayfa_yazi, 1)
	var alt := Stil.yatay(18)
	v.add_child(alt)
	_raf_hepsi = Stil.dugme("", Stil.SARI, "ayir", 40, 128)
	_raf_hepsi.pressed.connect(func() -> void:
		var liste := isletme.ayirmasi_karli()
		kapat()
		ayir_secildi.emit(liste))
	alt.add_child(_genis(_raf_hepsi))
	alt.add_child(_kapat_dugmesi("DUGME_GERI", ac.bind("satis")))


func _raf_yaz() -> void:
	_bosalt(_raf_liste)
	_raf_baslik.text = tr("RAF_BASLIK") % [isletme.raf.size(), isletme.raf_kapasitesi()]
	# Ayirmasi en karli parca en ustte
	var sirali := isletme.raf.duplicate()
	sirali.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var fa: int = isletme.hurda_degeri(a["tur"]) - a["deger"]
		var fb: int = isletme.hurda_degeri(b["tur"]) - b["deger"]
		return a["no"] < b["no"] if fa == fb else fa > fb)
	var sayfa_sayisi := maxi(1, ceili(sirali.size() / float(RAF_SAYFASI)))
	_raf_sayfa = clampi(_raf_sayfa, 0, sayfa_sayisi - 1)
	for p: Dictionary in sirali.slice(_raf_sayfa * RAF_SAYFASI, (_raf_sayfa + 1) * RAF_SAYFASI):
		_raf_satiri(p)
	if sirali.is_empty():
		_raf_liste.add_child(Stil.yazi(tr("RAF_BOS"), 36, Stil.YAZI_SOLUK, false))
	_raf_cevirme.visible = sayfa_sayisi > 1
	_raf_sayfa_yazi.text = "%d / %d" % [_raf_sayfa + 1, sayfa_sayisi]
	(_raf_cevirme.get_child(0) as Button).disabled = _raf_sayfa == 0
	(_raf_cevirme.get_child(2) as Button).disabled = _raf_sayfa == sayfa_sayisi - 1
	var n := isletme.ayirmasi_karli().size()
	_raf_hepsi.disabled = n == 0
	_raf_hepsi.text = tr("DUGME_KARLIYI_AYIR") % n if n > 0 else tr("RAF_KARLI_YOK")


func _raf_satiri(p: Dictionary) -> void:
	var h := _satir(_raf_liste, 8)
	var y := Stil.dikey(-10)
	h.add_child(_genis(y))
	y.add_child(Stil.yazi(tr(Veri.parcalar()[p["tur"]]["ad"]), 39))
	y.add_child(Stil.yazi(Stil.durum_yazisi(p["durum"]), 31, Stil.durum_rengi(p["durum"]), false))
	var s := Stil.dikey(-10)
	h.add_child(_ortada(s))
	for metin: Array in [[tr("RAF_SATIS"), 28, Stil.YAZI_SOLUK], [Stil.para(p["deger"]), 37, Stil.YAZI]]:
		var l := Stil.yazi(metin[0], metin[1], metin[2])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		s.add_child(l)
	var hurda := isletme.hurda_degeri(p["tur"])
	var b := Stil.dugme(tr("DUGME_AYIR") % Stil.para(hurda) if hurda > 0 else tr("RAF_METAL_YOK"), Stil.SARI if hurda > int(p["deger"]) else Stil.GRI, "ayir" if hurda > 0 else "", 35, 92)
	b.custom_minimum_size.x = 350
	b.disabled = hurda <= 0
	b.pressed.connect(func() -> void: ayir_secildi.emit([p["no"]] as Array[int]))
	h.add_child(_ortada(b))


# --- Yukseltmeler ----------------------------------------------------------------------------

func _yukselt_kur() -> void:
	var v := _ara.panel_yap("yukselt", self)
	var ust := Stil.yatay(16)
	v.add_child(ust)
	for g in GRUPLAR:
		var b := Stil.dugme("", Stil.GRI, "", 28, 108)
		Stil.dar_kenar(b, 8)
		b.pressed.connect(func() -> void:
			_yuk_grup = g
			_yukselt_yaz())
		ust.add_child(_genis(b))
		_yuk_sekmeler[g] = b
	_yuk_liste = Stil.dikey(12)
	v.add_child(_yuk_liste)
	v.add_child(_kapat_dugmesi())


func _yukselt_yaz() -> void:
	for g: String in _yuk_sekmeler:
		var n := 0
		for ad: String in Veri.yukseltmeler():
			n += int(Veri.yukseltmeler()[ad]["grup"] == g and isletme.yukseltilebilir_mi(ad))
		var b: Button = _yuk_sekmeler[g]
		b.text = tr("GRUP_" + g.to_upper()) + (" (%d)" % n if n > 0 else "")
		b.modulate = Color.WHITE if g == _yuk_grup else Color(1, 1, 1, 0.5)
	_bosalt(_yuk_liste)
	for ad: String in Veri.yukseltmeler():
		if Veri.yukseltmeler()[ad]["grup"] == _yuk_grup:
			_yukselt_karti(ad)


func _yukselt_karti(ad: String) -> void:
	var y: Dictionary = Veri.yukseltmeler()[ad]
	var liste: Array = y["seviyeler"]
	var s: int = isletme.seviyeler[ad]
	var son := s >= liste.size() - 1
	var h := _satir(_yuk_liste, 14)
	h.add_child(_ortada(Stil.resim(y["ikon"], 84, Stil.SARI if s > 0 else Color.WHITE)))
	var o := Stil.dikey(-4)
	h.add_child(_genis(o))
	var ust := Stil.yatay(16)
	o.add_child(ust)
	ust.add_child(Stil.yazi(tr(y["ad"]), 42))
	var noktalar := Stil.yatay(6)
	ust.add_child(_ortada(noktalar))
	for i in liste.size():
		var n := Panel.new()
		n.custom_minimum_size = Vector2(26, 12)
		n.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.add_theme_stylebox_override("panel", Stil.kutu(Stil.SARI if i <= s else Color(1, 1, 1, 0.18), 6, 0, 0))
		noktalar.add_child(n)
	o.add_child(Stil.yazi(tr(liste[mini(s + 1, liste.size() - 1)]["ad"]), 34, Stil.YESIL.lightened(0.3)))
	if y.has("aciklama"):
		var a := Stil.yazi(tr(y["aciklama"]), 30, Stil.YAZI, false)
		a.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		o.add_child(a)
	for g: Array in y["goster"]:
		# Degeri henuz degismeyen etki yer kaplamasin
		if y.has("aciklama") and not son and liste[s][g[0]] == liste[s + 1][g[0]]:
			continue
		var e := Stil.yatay(10)
		o.add_child(e)
		e.add_child(Stil.yazi(tr(g[1]), 32, Stil.YAZI_SOLUK, false))
		if g[2] == "vinc" and not son:
			# Yazi uzun: yalniz yeni kazanilan yazilir
			e.add_child(Stil.yazi(_etki_yazisi(liste[s + 1][g[0]], g[2]), 33, Stil.SARI))
			continue
		e.add_child(Stil.yazi(_etki_yazisi(liste[s][g[0]], g[2]), 33))
		if not son and liste[s][g[0]] != liste[s + 1][g[0]]:
			e.add_child(_ortada(Stil.resim("ileri", 20, Stil.YAZI_SOLUK)))
			e.add_child(Stil.yazi(_etki_yazisi(liste[s + 1][g[0]], g[2]), 33, Stil.SARI))
	if son:
		var t := Stil.yazi(tr("YUKSELT_SON"), 32, Stil.YESIL.lightened(0.2))
		t.custom_minimum_size.x = 250
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_child(_ortada(t))
		return
	var b := Stil.dugme(Stil.para(isletme.yukseltme_bedeli(ad)), Stil.SARI, "", 38, 108)
	b.custom_minimum_size.x = 262
	b.disabled = not isletme.yukseltilebilir_mi(ad)
	if isletme.eksik_gerek(ad) != "":
		b.text = tr("GEREK_" + isletme.eksik_gerek(ad).to_upper())
		b.add_theme_font_size_override("font_size", 30)
	if ad.begins_with("cekici") and _cekici_disarida():
		b.text = tr("YUKSELT_YOLDA")
		b.add_theme_font_size_override("font_size", 32)
		b.disabled = true
	b.pressed.connect(func() -> void: yukselt_secildi.emit(ad))
	h.add_child(_ortada(b))


func _etki_yazisi(deger: float, tip: String) -> String:
	match tip:
		"kat":
			return "x" + Stil.ondalik(deger, 2)
		"calisma":
			return Stil.oran(deger) if deger > 0.0 else tr("ETKI_YOK")
		"oran":
			return Stil.oran(deger)
		"sure":
			return Stil.ondalik(deger, 1) + " sn"
		"yuzde":
			return Stil.yuzde(deger - 1.0)
		"kg":
			return Stil.kg(deger)
		"para":
			return Stil.para(int(deger))
		"vinc":
			return tr("VINC_%d" % int(deger))
		"var":
			return tr("ETKI_VAR") if deger > 0.0 else tr("ETKI_YOK")
	return Stil.sayi(int(deger))


# --- Ilanlar ---------------------------------------------------------------------------------

func _cekici_disarida() -> bool:
	return _cekici_mesgul or not isletme.ilanlar.sefer.is_empty()


## Oyun her karede bildirir; acik ilan penceresindeki sure saniyede birkac kez tazelenir.
func cekici_durumu(mesgul: bool) -> void:
	var degisti := mesgul != _cekici_mesgul
	_cekici_mesgul = mesgul
	_ilan_saati += get_process_delta_time()
	if degisti or (acik == "ilan" and _ilan_saati > 0.25):
		_ilan_saati = 0.0
		if acik in ["ilan", "yukselt"]:
			yenile()


func _ilan_kur() -> void:
	var v := _ara.panel_yap("ilan", self)
	v.add_child(Stil.yazi(tr("ILAN_BASLIK"), 52))
	_ilan_durum = Stil.yazi("", 36, Stil.YAZI_SOLUK, false)
	v.add_child(_ilan_durum)
	_ilan_ilerleme = Stil.ilerleme(Stil.SARI, 22)
	v.add_child(_ilan_ilerleme)
	var liste := Stil.dikey(12)
	v.add_child(liste)
	for n in int(Veri.ilanlar()["adet"]):
		var h := _satir(liste, 12)
		var s := {"satir": h.get_parent(), "no": -1}
		s["ikon"] = Stil.resim("arac_binek", 104)
		h.add_child(_ortada(s["ikon"]))
		var o := Stil.dikey(-8)
		h.add_child(_genis(o))
		s["ad"] = Stil.yazi("", 40)
		s["bilgi"] = Stil.yazi("", 32, Stil.YAZI_SOLUK, false)
		s["durum"] = Stil.yazi("", 32)
		for l: String in ["ad", "bilgi", "durum"]:
			(s[l] as Label).clip_text = true
			(s[l] as Label).text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			o.add_child(s[l])
		var b := Stil.dugme("", Stil.YESIL, "", 38, 108)
		b.custom_minimum_size.x = 290
		Stil.dar_kenar(b, 12)
		b.pressed.connect(func() -> void: ilan_secildi.emit(s["no"]))
		h.add_child(_ortada(b))
		s["dugme"] = b
		_ilan_satirlari.append(s)
	v.add_child(_kapat_dugmesi())


func _ilan_yaz() -> void:
	var l := isletme.ilanlar
	_ilan_ilerleme.modulate.a = 1.0 if l.yolda_mi() else 0.0
	if l.yolda_mi():
		_ilan_durum.text = tr("ILAN_YOLDA") % Stil.sure(l.sefer["kalan"])
		_ilan_ilerleme.value = 1.0 - l.sefer["kalan"] / l.sefer["toplam"]
	elif l.yuk_hazir_mi():
		_ilan_durum.text = tr("ILAN_KAPIDA")
	else:
		_ilan_durum.text = tr("ILAN_BOSTA") % Stil.kg(isletme.cekici_kapasitesi())
	for n in _ilan_satirlari.size():
		var s := _ilan_satirlari[n]
		# Satir gorunmese de yerini korur ki pencere ziplamasin
		s["satir"].modulate.a = 1.0 if n < l.liste.size() else 0.0
		(s["dugme"] as Button).disabled = n >= l.liste.size()
		if n >= l.liste.size():
			s["no"] = -1
			continue
		_ilan_satiri(s, l.liste[n])


func _ilan_satiri(s: Dictionary, i: Dictionary) -> void:
	s["no"] = i["no"]
	var a: AracKaydi = i["arac"]
	var gizli: bool = i["sinif"] != ""
	var klasik := not gizli and a.tanim().has("restore")
	(s["ikon"] as TextureRect).texture = Stil.ikon("arac_" + ("gizli" if gizli else a.tur))
	(s["ikon"] as TextureRect).modulate = Color(0.62, 0.82, 0.78) if gizli else (Stil.SARI if klasik else a.renk.lightened(0.35))
	s["ad"].text = tr(i["sinif"]) if gizli else tr(a.tanim()["ad"])
	s["ad"].add_theme_color_override("font_color", Stil.SARI if klasik else Stil.YAZI)
	s["bilgi"].text = tr("ILAN_BILGI") % [Stil.kg(i["kg"] if gizli else a.kalan_kg()), i["km"], Stil.sure(isletme.sefer_suresi(i))]
	if gizli:
		s["durum"].text = tr("ILAN_GORMEDEN")
		s["durum"].add_theme_color_override("font_color", Stil.SARI)
	else:
		var eksik := a.eksik_sayisi()
		var ort := a.genel_durum()
		s["durum"].text = tr("ILAN_TAM") % Stil.durum_yazisi(ort) if eksik == 0 else tr("ILAN_DURUM") % [Stil.durum_yazisi(ort), eksik]
		s["durum"].add_theme_color_override("font_color", Stil.durum_rengi(ort))
	var b: Button = s["dugme"]
	var engel := isletme.ilan_engeli(i)
	b.disabled = engel != "" or _cekici_mesgul
	var metin := Stil.para(isletme.ilan_bedeli(i))
	if engel == "kg":
		metin = tr("ILAN_KG") % Stil.kg(ceilf(i["kg"] / 100.0) * 100.0)
	elif engel == "vinc":
		metin = tr("ILAN_VINC_%d" % i["vinc"])
	b.text = metin
	b.add_theme_font_size_override("font_size", 27 if engel in ["kg", "vinc"] else 38)


# --- Ayarlar, onay, donus -------------------------------------------------------------------------

func _ayar_kur() -> void:
	var v := _ara.panel_yap("ayar", self)
	v.add_child(Stil.yazi(tr("AYAR_BASLIK"), 52))
	_ayar_metin = Stil.yazi("", 36, Stil.YAZI, false)
	_ayar_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_ayar_metin)
	var h := Stil.yatay(18)
	v.add_child(h)
	var yeni := Stil.dugme(tr("DUGME_YENI_OYUN"), Stil.KIRMIZI, "", 42)
	yeni.pressed.connect(func() -> void:
		onay(tr("YENI_OYUN_BASLIK"), tr("YENI_OYUN_METIN"), tr("DUGME_VAZGEC"), "", tr("DUGME_SIFIRLA"), yeni_oyun_secildi.emit))
	h.add_child(_genis(yeni))
	h.add_child(_kapat_dugmesi())


func _ayar_yaz() -> void:
	var i := isletme.istatistik
	_ayar_metin.text = "\n".join([
		tr("AYAR_SURUM") % ProjectSettings.get_setting("application/config/version"),
		tr("AYAR_KAYIT") % son_kayit if son_kayit != "" else tr("AYAR_KAYIT_YOK"),
		tr("AYAR_ARAC") % Stil.sayi(i["arac"]),
		tr("AYAR_PARCA") % Stil.sayi(i["parca"]),
		tr("AYAR_SATIS") % Stil.para(i["satis"]),
		tr("AYAR_SEFER") % Stil.sayi(i["sefer"]),
		tr("AYAR_PARCALANAN") % Stil.sayi(i["parcalanan"]),
		tr("AYAR_RESTORE") % Stil.sayi(i["restore"]),
	])


func _onay_kur() -> void:
	var v := _ara.panel_yap("onay", self)
	var h := Stil.yatay(20)
	v.add_child(h)
	h.add_child(Stil.resim("uyari", 84))
	_onay_baslik = Stil.yazi("", 50)
	h.add_child(_onay_baslik)
	_onay_metin = Stil.yazi("", 38, Stil.YAZI, false)
	_onay_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_onay_metin)
	var d := Stil.yatay(18)
	v.add_child(d)
	_onay_hayir = Stil.dugme("", Stil.YESIL, "damla", 42)
	_onay_hayir.pressed.connect(kapat)
	d.add_child(_genis(_onay_hayir))
	_onay_evet = Stil.dugme("", Stil.KIRMIZI, "", 42)
	_onay_evet.pressed.connect(func() -> void:
		kapat()
		_onay_olayi.call())
	d.add_child(_genis(_onay_evet))


func onay(baslik: String, metin: String, hayir: String, hayir_ikonu: String, evet: String, olay: Callable, evet_rengi: Color = Stil.KIRMIZI) -> void:
	_onay_baslik.text = baslik
	_onay_metin.text = metin
	_onay_hayir.text = hayir
	_onay_hayir.icon = Stil.ikon(hayir_ikonu) if hayir_ikonu != "" else null
	_onay_evet.text = evet
	Stil.renk_ver(_onay_evet, evet_rengi)
	Stil.renk_ver(_onay_hayir, Stil.YESIL if evet_rengi == Stil.KIRMIZI else Stil.GRI)
	_onay_olayi = olay
	ac("onay")


func _donus_kur() -> void:
	var v := _ara.panel_yap("donus", self)
	var h := Stil.yatay(22)
	v.add_child(h)
	h.add_child(Stil.resim("toplama", 92, Stil.SARI))
	var y := Stil.dikey(-8)
	h.add_child(_genis(y))
	y.add_child(Stil.yazi(tr("DONUS_BASLIK"), 52))
	_donus_metin = Stil.yazi("", 36, Stil.YAZI_SOLUK, false)
	y.add_child(_donus_metin)
	_donus_para = Stil.yazi("", 92, Stil.SARI)
	_donus_para.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_donus_para)
	_donus_alt = Stil.yazi("", 32, Stil.YAZI_SOLUK, false)
	_donus_alt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_donus_alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_donus_alt)
	var b := Stil.dugme(tr("DUGME_TAMAM"), Stil.YESIL, "", 48)
	b.pressed.connect(kapat)
	v.add_child(b)


func donus(gecen_sn: float, gelir: int) -> void:
	var dakika := int(gecen_sn / 60.0)
	_donus_metin.text = tr("DONUS_SAAT") % [Stil.sayi(dakika / 60), dakika % 60] if dakika >= 60 else tr("DONUS_DAKIKA") % dakika
	_donus_para.text = "+" + Stil.para(gelir)
	var en_fazla := int(Veri.ekonomi()["kapali_gelir"]["en_fazla_saat"])
	_donus_alt.text = tr("DONUS_DOLU") % en_fazla if gecen_sn > en_fazla * 3600.0 else tr("DONUS_KAYNAK_ISCI" if isletme.kapali_saatlik() > isletme.etki("toplama", "tl_saat") else "DONUS_KAYNAK")
	ac("donus")


# --- Defter: gorev, siparis, album, basari, sehir -----------------------------------------------

func _defter_kur() -> void:
	var v := _ara.panel_yap("defter", self)
	var ust := Stil.yatay(14)
	v.add_child(ust)
	for s in DEFTER:
		var b := Stil.dugme("", Stil.GRI, "", 27, 108)
		Stil.dar_kenar(b, 6)
		b.pressed.connect(func() -> void:
			_defter_sayfa = s
			_defter_yaz())
		ust.add_child(_genis(b))
		_defter_sekmeler[s] = b
	_defter_liste = Stil.dikey(10)
	v.add_child(_defter_liste)
	v.add_child(_kapat_dugmesi())


func _defter_yaz() -> void:
	var sayi := {"gorev": isletme.gorevler.bekleyen_gorev(isletme), "basari": isletme.gorevler.bekleyen_basari(isletme),
		"siparis": isletme.siparisler.liste.filter(func(s: Dictionary) -> bool: return isletme.siparise_verilebilir(s) > 0.0).size()}
	for s: String in _defter_sekmeler:
		var b: Button = _defter_sekmeler[s]
		b.text = tr("DEFTER_" + s.to_upper()) + (" (%d)" % sayi[s] if sayi.get(s, 0) > 0 else "")
		b.modulate = Color.WHITE if s == _defter_sayfa else Color(1, 1, 1, 0.5)
	_bosalt(_defter_liste)
	match _defter_sayfa:
		"gorev":
			_gorevleri_yaz()
		"siparis":
			_siparisleri_yaz()
		"album":
			_albumu_yaz()
		"basari":
			_basarilari_yaz()
		"sehir":
			_sehri_yaz()


func _defter_aciklama(metin: String, renk: Color = Stil.YAZI_SOLUK) -> void:
	var y := Stil.yazi(metin, 32, renk, false)
	y.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_defter_liste.add_child(y)


## Hedefli satir: ikon, baslik, ilerleme ve odul dugmesi.
func _odul_satiri(ikon: String, baslik: String, oran: float, sayi: String, odul: int, alindi: bool, olay: Callable, bosluk: int = 12) -> void:
	var h := _satir(_defter_liste, bosluk)
	var hazir := oran >= 1.0 and not alindi
	h.add_child(_ortada(Stil.resim(ikon, 64, Stil.SARI if hazir else (Stil.YESIL if alindi else Color.WHITE))))
	var o := Stil.dikey(-2)
	h.add_child(_genis(_ortada(o)))
	var ust := Stil.yatay(10)
	o.add_child(ust)
	var ad := Stil.yazi(baslik, 34)
	ad.clip_text = true
	ust.add_child(_genis(ad))
	ust.add_child(Stil.yazi(sayi, 30, Stil.YAZI_SOLUK, false))
	var p := Stil.ilerleme(Stil.YESIL if oran >= 1.0 else Stil.SARI, 18)
	p.value = minf(1.0, oran)
	o.add_child(p)
	var b := Stil.dugme(tr("DEFTER_ALINDI") if alindi else Stil.para(odul), Stil.YESIL if hazir else Stil.GRI, "", 34, 88)
	b.custom_minimum_size.x = 240
	Stil.dar_kenar(b, 12)
	b.disabled = not hazir
	b.pressed.connect(olay)
	h.add_child(_ortada(b))


func _gorevleri_yaz() -> void:
	var g := isletme.gorevler
	_defter_aciklama(tr("GOREV_ACIKLAMA"))
	for n in g.liste.size():
		var d: Dictionary = Veri.gorevler()["gunluk"][g.liste[n]["kimlik"]]
		var simdi := g.ilerleme(g.liste[n], isletme)
		var hedef: int = g.liste[n]["hedef"]
		_odul_satiri(d["ikon"], tr(d["ad"]) % Stil.sayi(hedef), float(simdi) / hedef, "%d / %d" % [simdi, hedef], g.odul(isletme), g.liste[n]["alindi"], gorev_secildi.emit.bind(n))
	var alinan := g.liste.filter(func(x: Dictionary) -> bool: return x["alindi"]).size()
	_odul_satiri("yildiz", tr("GOREV_HEPSI"), float(alinan) / maxi(1, g.liste.size()), "%d / %d" % [alinan, g.liste.size()], g.hepsi_odulu(isletme), g.hepsi_alindi, gorev_secildi.emit.bind(-1))


func _basarilari_yaz() -> void:
	for kimlik: String in Veri.gorevler()["basarilar"]:
		var d: Dictionary = Veri.gorevler()["basarilar"][kimlik]
		var b := isletme.gorevler.basari(kimlik, isletme)
		var para: bool = d.has("para")
		var hedef: String = Stil.para(b["hedef"]) if para else Stil.sayi(b["hedef"])
		var oran: float = float(b["simdi"]) / b["hedef"]
		_odul_satiri(d["ikon"], tr(d["ad"]) % hedef, oran, Stil.oran(minf(1.0, floorf(oran * 100.0) / 100.0)) if para else Stil.sayi(mini(b["simdi"], b["hedef"])), b["odul"], b["bitti"], basari_secildi.emit.bind(kimlik), 6)


func _siparisleri_yaz() -> void:
	_defter_aciklama(tr("SIPARIS_ACIKLAMA") if not isletme.siparisler.liste.is_empty() else tr("SIPARIS_YOK"))
	for s in isletme.siparisler.liste:
		var h := _satir(_defter_liste, 14)
		var metal: bool = s["tip"] == "metal"
		h.add_child(_ortada(Stil.resim("kasa" if metal else "raf", 84, Color.html(Piyasa.metaller()[s["tur"]]["renk"]).lightened(0.3) if metal else Color(0.62, 0.80, 1.0))))
		var o := Stil.dikey(-4)
		h.add_child(_genis(o))
		o.add_child(Stil.yazi(tr("SIPARIS_METAL") % [Stil.kg(s["adet"]), tr(Piyasa.metaller()[s["tur"]]["ad"])] if metal else tr("SIPARIS_PARCA") % [int(s["adet"]), tr(Veri.parcalar()[s["tur"]]["ad"])], 40))
		o.add_child(Stil.yazi(tr("SIPARIS_FIYAT") % [Stil.yuzde(s["carpan"] - 1.0), Stil.para(s["prim"])], 32, Stil.SARI, false))
		o.add_child(Stil.yazi(tr("SIPARIS_DURUM") % [int(s["verilen"]), int(s["adet"]), Stil.sure(s["kalan"])], 32, Color(1.0, 0.5, 0.4) if s["kalan"] < 120.0 else Stil.YAZI_SOLUK, false))
		var n := isletme.siparise_verilebilir(s)
		var b := Stil.dugme(tr("DUGME_TESLIM") % (Stil.kg(n) if metal else Stil.sayi(int(n))) if n > 0.0 else tr("SIPARIS_STOK_YOK"), Stil.YESIL, "", 32, 108)
		b.custom_minimum_size.x = 262
		b.disabled = n <= 0.0
		b.pressed.connect(siparis_secildi.emit.bind(s["no"]))
		h.add_child(_ortada(b))


func _albumu_yaz() -> void:
	var a: Dictionary = Veri.gorevler()["album"]
	_defter_aciklama(tr("ALBUM_ACIKLAMA") % [Stil.oran(a["arac_primi"]), Stil.oran(a["tamam_primi"])])
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_defter_liste.add_child(g)
	for renk: String in a["araclar"]:
		var var_mi := isletme.album.has(renk)
		var h := _satir(g, 14)
		_genis(h.get_parent())
		h.add_child(_ortada(Stil.resim("arac_klasik", 110, Color.html(renk).lightened(0.25) if var_mi else Color(1, 1, 1, 0.16))))
		var o := Stil.dikey(-6)
		h.add_child(_ortada(o))
		o.add_child(Stil.yazi(tr(a["araclar"][renk]) if var_mi else "?", 38, Stil.YAZI if var_mi else Stil.YAZI_SOLUK))
		o.add_child(Stil.yazi(tr("ALBUM_VAR") if var_mi else tr("ALBUM_ARANIYOR"), 28, Stil.YESIL.lightened(0.3) if var_mi else Stil.YAZI_SOLUK, false))
	_defter_aciklama(tr("ALBUM_TOPLAM") % [isletme.album.size(), a["araclar"].size(), Stil.yuzde(isletme.album_primi())], Stil.SARI)


func _sehri_yaz() -> void:
	var s: Dictionary = Veri.gorevler()["sehir"]
	var adlar: Array = s["adlar"]
	_defter_liste.add_child(Stil.yazi(tr(adlar[isletme.sehir % adlar.size()]), 52))
	_defter_aciklama(tr("SEHIR_PRIM") % Stil.yuzde(isletme.satis_carpani() - 1.0), Stil.SARI)
	_defter_aciklama(tr("SEHIR_ACIKLAMA") % [tr(adlar[(isletme.sehir + 1) % adlar.size()]), Stil.yuzde(s["satis_primi"])], Stil.YAZI)
	var b := Stil.dugme(tr("DUGME_TASIN") if isletme.tasinabilir_mi() else tr("SEHIR_GEREK"), Stil.MAVI, "sube", 38, 120)
	b.disabled = not isletme.tasinabilir_mi()
	b.pressed.connect(func() -> void:
		onay(tr("SEHIR_ONAY_BASLIK"), tr("SEHIR_ONAY_METIN"), tr("DUGME_VAZGEC"), "", tr("DUGME_TASIN_EVET"), tasin_secildi.emit))
	_defter_liste.add_child(b)


# --- Ihale ------------------------------------------------------------------------------------------

func _ihale_kur() -> void:
	var v := _ara.panel_yap("ihale", self)
	v.add_child(Stil.yazi(tr("IHALE_BASLIK"), 52))
	_i_araclar = Stil.yatay(12)
	v.add_child(_i_araclar)
	_i_deger = Stil.yazi("", 34, Stil.YAZI_SOLUK, false)
	v.add_child(_i_deger)
	_i_fiyat = Stil.yazi("", 80, Stil.SARI)
	_i_fiyat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_i_fiyat)
	_i_lider = Stil.yazi("", 40)
	_i_lider.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_i_lider)
	_i_sayac = Stil.ilerleme(Stil.KIRMIZI, 30)
	v.add_child(_i_sayac)
	var h := Stil.yatay(18)
	v.add_child(h)
	_i_dugme = Stil.dugme("", Stil.YESIL, "ihale", 44, 140)
	_i_dugme.pressed.connect(func() -> void:
		if isletme.ihale.asama == Ihale.Asama.ACIK:
			ihaleye_girildi.emit()
		else:
			ihale_teklifi.emit())
	h.add_child(_genis(_i_dugme))
	h.add_child(_kapat_dugmesi())


func _ihale_yaz() -> void:
	_bosalt(_i_araclar)
	for k in isletme.ihale.araclar:
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", Stil.kutu(Stil.KOYU2, 24, 10, 10))
		_i_araclar.add_child(_genis(p))
		var o := Stil.dikey(-4)
		p.add_child(o)
		var r := Stil.resim("arac_" + k.tur, 110, k.renk.lightened(0.35))
		r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		o.add_child(r)
		var y := Stil.yazi(tr(k.tanim()["ad"]), 28)
		y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		y.clip_text = true
		o.add_child(y)
	_i_deger.text = tr("IHALE_DEGER") % Stil.para(isletme.ihale.deger)
	_ihale_canli()


func _ihale_canli() -> void:
	var i := isletme.ihale
	_i_fiyat.text = Stil.para(i.fiyat)
	var yeter := isletme.para >= i.sonraki_teklif()
	if i.asama == Ihale.Asama.ACIK:
		_i_lider.text = tr("IHALE_ACILIS")
		_i_lider.add_theme_color_override("font_color", Stil.YAZI_SOLUK)
		_i_sayac.value = i.kalan / float(Ihale.ayar()["acik_sn"])
		_i_dugme.text = tr("DUGME_IHALEYE_GIR")
		_i_dugme.disabled = false
		return
	_i_lider.text = tr("IHALE_TEKLIF_YOK") if i.lider < 0 else (tr("IHALE_SENDE") if i.lider == 0 else tr("IHALE_RAKIPTE") % tr(Ihale.ayar()["rakipler"][i.lider - 1]))
	_i_lider.add_theme_color_override("font_color", Stil.YAZI if i.lider < 0 else (Stil.YESIL.lightened(0.3) if i.lider == 0 else Color(1.0, 0.5, 0.4)))
	_i_sayac.value = i.geri_sayim / float(Ihale.ayar()["sayac_sn"])
	_i_dugme.disabled = i.lider == 0 or not yeter
	_i_dugme.text = tr("IHALE_BEKLE") if i.lider == 0 else (tr("DUGME_TEKLIF_VER") % Stil.para(i.sonraki_teklif()) if yeter else tr("DUGME_PARA_YOK"))

class_name Stil
extends RefCounted
## Arayuzun renkleri, yazi tipleri ve hazir parcalari.

const KOYU := Color(0.13, 0.15, 0.20, 0.96)
const KOYU2 := Color(0.20, 0.23, 0.30, 1.0)
const SARI := Color(1.0, 0.77, 0.18)
const YESIL := Color(0.36, 0.75, 0.36)
const KIRMIZI := Color(0.88, 0.30, 0.24)
const MAVI := Color(0.30, 0.55, 0.85)
const GRI := Color(0.40, 0.44, 0.52)
const YAZI := Color(0.97, 0.97, 0.95)
const YAZI_SOLUK := Color(0.72, 0.76, 0.83)

static var _kalin: Font
static var _orta: Font


static func kalin() -> Font:
	if _kalin == null:
		_kalin = load("res://fontlar/Baloo2-800.ttf")
	return _kalin


static func orta() -> Font:
	if _orta == null:
		_orta = load("res://fontlar/Baloo2-600.ttf")
	return _orta


static func ikon(ad: String) -> Texture2D:
	return load("res://ikonlar/%s.svg" % ad)


static func sayi(n: int) -> String:
	var s := str(absi(n))
	var c := ""
	while s.length() > 3:
		c = "." + s.right(3) + c
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + c


static func para(n: int) -> String:
	return TranslationServer.translate("PARA_BIRIMI") % sayi(n)


## Virgullu ondalik sayi; gereksiz sifirlar atilir.
static func ondalik(x: float, hane: int = 1) -> String:
	var m := "%.*f" % [hane, x]
	if m.contains("."):
		m = m.rstrip("0").rstrip(".")
	var p := m.split(".")
	return sayi(int(p[0])) + ("," + p[1] if p.size() > 1 else "")


static func kg(x: float) -> String:
	return TranslationServer.translate("KG_BIRIMI") % ondalik(x, 1 if x < 100.0 else 0)


## 0.76 -> %76
static func oran(deger: float) -> String:
	return "%" + str(roundi(deger * 100.0))


static func sure(sn: float) -> String:
	var n := ceili(sn)
	return TranslationServer.translate("SURE_SN") % n if n < 60 else TranslationServer.translate("SURE_DK") % [n / 60, n % 60]


## Yan yana uc dugme sigsin diye ic boslugu daraltir.
static func dar_kenar(b: Button, bosluk: int) -> void:
	for d: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var k := b.get_theme_stylebox(d).duplicate() as StyleBoxFlat
		k.content_margin_left = bosluk
		k.content_margin_right = bosluk
		b.add_theme_stylebox_override(d, k)


## Isaretli yuzde: +%5, -%12
static func yuzde(x: float) -> String:
	var n := roundi(x * 100.0)
	return "%s%%%d" % ["-" if n < 0 else "+", absi(n)]


## Normalin ustundeki fiyat yesil, altindaki kirmizi.
static func fiyat_rengi(oran: float) -> Color:
	if absf(oran - 1.0) < 0.03:
		return SARI
	return Color(0.50, 0.88, 0.46) if oran > 1.0 else Color(0.98, 0.50, 0.42)


static func kutu(renk: Color, yaricap: int = 28, ic_yatay: int = 28, ic_dikey: int = 20) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = renk
	s.set_corner_radius_all(yaricap)
	s.content_margin_left = ic_yatay
	s.content_margin_right = ic_yatay
	s.content_margin_top = ic_dikey
	s.content_margin_bottom = ic_dikey
	return s


static func yazi(metin: String, boy: int, renk: Color = YAZI, kalin_mi: bool = true) -> Label:
	var l := Label.new()
	l.text = metin
	l.add_theme_font_override("font", kalin() if kalin_mi else orta())
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Alti kalin, basilinca coken buyuk oyun dugmesi.
static func dugme(metin: String, renk: Color, ikon_adi: String = "", boy: int = 46, yukseklik: int = 128) -> Button:
	var b := Button.new()
	b.text = metin
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, yukseklik)
	b.add_theme_font_override("font", kalin())
	b.add_theme_font_size_override("font_size", boy)
	var koyu_yazi := renk.get_luminance() > 0.45
	for d: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(d, Color(0.14, 0.12, 0.08) if koyu_yazi else YAZI)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.45))
	if ikon_adi != "":
		b.icon = ikon(ikon_adi)
		b.expand_icon = false
		b.add_theme_constant_override("icon_max_width", int(boy * 1.25))
		b.add_theme_constant_override("h_separation", 16)
		var ir := Color(0.14, 0.12, 0.08) if koyu_yazi else Color.WHITE
		for d: String in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_hover_pressed_color"]:
			b.add_theme_color_override(d, ir)
		b.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.45))
	var normal := kutu(renk, 30, 30, 12)
	normal.border_width_bottom = 12
	normal.border_color = renk.darkened(0.32)
	var basili := kutu(renk.darkened(0.10), 30, 30, 12)
	basili.border_width_bottom = 4
	basili.border_color = renk.darkened(0.32)
	basili.expand_margin_top = -8
	basili.content_margin_top = 20
	var kapali := kutu(Color(0.32, 0.35, 0.42), 30, 30, 12)
	kapali.border_width_bottom = 12
	kapali.border_color = Color(0.24, 0.27, 0.33)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", basili)
	b.add_theme_stylebox_override("hover_pressed", basili)
	b.add_theme_stylebox_override("disabled", kapali)
	return b


## Var olan dugmenin rengini degistirir.
static func renk_ver(b: Button, renk: Color) -> void:
	for d: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var k := b.get_theme_stylebox(d) as StyleBoxFlat
		k.bg_color = renk.darkened(0.10) if d.ends_with("pressed") else renk
		k.border_color = renk.darkened(0.32)


static func resim(ad: String, boy: int, renk: Color = Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = ikon(ad)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(boy, boy)
	t.modulate = renk
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


static func yatay(ara: int = 16) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", ara)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h


static func dikey(ara: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", ara)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


static func ilerleme(renk: Color, yukseklik: int = 34) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.max_value = 1.0
	p.step = 0.0
	p.custom_minimum_size = Vector2(0, yukseklik)
	p.add_theme_stylebox_override("background", kutu(Color(0.08, 0.09, 0.12), yukseklik / 2, 0, 0))
	p.add_theme_stylebox_override("fill", kutu(renk, yukseklik / 2, 0, 0))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func durum_yazisi(durum: float) -> String:
	if durum >= 0.75:
		return TranslationServer.translate("DURUM_IYI")
	if durum >= 0.52:
		return TranslationServer.translate("DURUM_ORTA")
	return TranslationServer.translate("DURUM_KOTU")


static func durum_rengi(durum: float) -> Color:
	if durum >= 0.75:
		return Color(0.52, 0.86, 0.46)
	if durum >= 0.52:
		return SARI
	return Color(0.96, 0.52, 0.36)

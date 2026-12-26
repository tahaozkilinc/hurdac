extends Node
## Oyunu gercek dokunuslarla bastan sona oynayan test. Dugmelere ve isaretlere ekrandaki
## yerlerinden basar; her asamada ekran goruntusu alir ve kurallari denetler.
## godot --fixed-fps 30 res://testler/otomatik_oyna.tscn -- --tohum=5 --cikti=/klasor --senaryo=tam

var oyun: Oyun
var cikti := ""
var senaryo := "tam"
var hata := 0
var _no := 0
var en_cok_cizim := 0
var en_cok_ucgen := 0


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cikti="):
			cikti = a.trim_prefix("--cikti=")
		elif a.begins_with("--senaryo="):
			senaryo = a.trim_prefix("--senaryo=")
	oyun = Oyun.new()
	add_child(oyun)
	# Test makinesinde ekran karti yok; kalite dusurucu goruntuleri bozmasin
	for c in oyun.get_children():
		if c is Basarim:
			c.process_mode = Node.PROCESS_MODE_DISABLED
	# Kayda girmeyen kareleri cizmeyerek testi hizlandirir. --fixed-fps ile calistirilmali;
	# oyuna GPU parcacigi eklenirse bu satir kaldirilmali.
	RenderingServer.render_loop_enabled = false
	_oyna()


func _process(_d: float) -> void:
	en_cok_cizim = maxi(en_cok_cizim, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
	en_cok_ucgen = maxi(en_cok_ucgen, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)))


func _oyna() -> void:
	match senaryo:
		"tam":
			await _tam()
		"ceza":
			await _ceza()
		"pazarlik":
			await _pazarlik()
		"dolu":
			await _dolu()
	print("BITTI senaryo=%s hata=%d cizim=%d ucgen=%d" % [senaryo, hata, en_cok_cizim, en_cok_ucgen])
	get_tree().quit(1 if hata > 0 else 0)


func _tam() -> void:
	await bekle(1.4)
	await cek("gelis")
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await bekle(1.0)
	await cek("teklif")
	var para := oyun.isletme.para
	var fiyat := oyun._pazarlik.guncel_fiyat
	await dugme("SATIN AL")
	denetle(oyun.isletme.para == para - fiyat, "satin alma parayi dusurdu")
	await bekle(1.9)
	await cek("indirme")
	await durum_bekle(Oyun.Durum.SOKUM, 12)
	await bekle(1.2)
	await cek("sokum_basi")
	# Sivilar
	for ad: String in ["yakit", "yag", "antifriz"]:
		await isaret_tut(ad, ad == "yag")
	denetle(oyun.isletme.arac.dolu_sivilar().is_empty(), "sivilar bosaldi")
	denetle(oyun.isletme.beklenen_ceza() == 0, "ceza kalmadi")
	# Parcalari sira sira sok
	var tur := 0
	while oyun.isletme.arac.kalan_parca_sayisi() > 0 and tur < 30:
		tur += 1
		var secilen := ""
		for kimlik in ["kaput", "aku", "radyator", "motor", "kapi_on_sol"]:
			if oyun.isletme.arac.sokulebilir_mi(kimlik):
				secilen = kimlik
				break
		if secilen == "":
			secilen = oyun.isletme.arac.sokulebilirler()[0]
		await isaret_tut(secilen, secilen in ["kaput", "motor", "kapi_on_sol", "teker_on_sol", "koltuklar"])
		if tur == 6:
			await bekle(1.0)
			await cek("yarim")
	denetle(oyun.isletme.arac.kalan_parca_sayisi() == 0, "butun parcalar sokuldu")
	await bekle(1.0)
	await cek("bos_govde")
	await dugme_ikon("geri")
	await bekle(1.5)
	await cek("genel")
	await dugme("ARACI SÖK")
	await bekle(0.6)
	await dugme("PRESE GÖNDER")
	await durum_bekle(Oyun.Durum.PRES, 8)
	await bekle(0.8)
	await cek("pres_basi")
	await _presle()
	denetle(oyun.isletme.balyalar.size() == 1, "balya olustu")
	await bekle(1.3)
	await cek("balya_cikis")
	await durum_bekle(Oyun.Durum.GELIYOR, 12)
	await bekle(1.0)
	await cek("balya_istif")
	para = oyun.isletme.para
	var stok := oyun.isletme.stok_degeri()
	await dugme("SAT")
	await bekle(0.4)
	await cek("satis_pencere")
	await dugme("HEPSİNİ SAT")
	var t := 0.0
	while oyun.isletme.stok_degeri() > 0 and t < 25.0:
		await bekle(0.2)
		t += 0.2
	await bekle(0.6)
	await cek("satis")
	denetle(oyun.isletme.para == para + stok, "satis parasi dogru")
	await durum_bekle(Oyun.Durum.TEKLIF, 20)
	await bekle(0.8)
	await cek("ikinci_teklif")
	print("para sonuc: ", oyun.isletme.para)
	denetle(oyun._raf.hepsini_al().is_empty(), "satistan sonra raf bos")


## Hicbir sey sokmeden, sivi dolu presle: uyari ve ceza.
func _ceza() -> void:
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 12)
	await bekle(0.8)
	await dugme("PRESE GÖNDER")
	await bekle(0.4)
	await cek("ceza_uyari")
	denetle(oyun.durum == Oyun.Durum.SOKUM, "uyari presi durdurdu")
	var para := oyun.isletme.para
	await dugme("Yine de presle")
	await durum_bekle(Oyun.Durum.PRES, 8)
	await _presle()
	denetle(oyun.isletme.para == para - mini(6000, para), "uc sivi icin ceza kesildi")
	await bekle(0.4)
	await cek("ceza")


## Raf doluyken sokum durur, satis penceresi acilir; geri tusu bir basista cikmaz.
func _dolu() -> void:
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 12)
	await bekle(1.0)
	await cek("genis")
	while oyun.isletme.rafta_yer_var():
		oyun.isletme.raf.append({"kimlik": "bagaj", "tur": "bagaj", "durum": 1.0, "deger": 100})
	var i := _isaret(oyun.isletme.arac.sokulebilirler().filter(func(k: String) -> bool: return not _isaret(k).is_empty())[0])
	bas(i["yer"], true)
	await bekle(0.3)
	bas(i["yer"], false)
	await bekle(0.3)
	await cek("raf_dolu")
	denetle(oyun._tutulan == "" and oyun.arayuz.pencere_acik(), "raf doluyken satis penceresi acildi")
	await dugme("2.400 TL")
	var t := 0.0
	while oyun.isletme.raf.size() > 0 and t < 10.0:
		await bekle(0.2)
		t += 0.2
	denetle(oyun.isletme.raf.is_empty() and oyun._yakin, "yakin gorunumden cikmadan satildi")
	oyun.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	denetle(not oyun._yakin, "geri tusu once uzaklasir")
	oyun.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await bekle(0.3)
	denetle(true, "tek geri basista oyun kapanmadi")


func _pazarlik() -> void:
	for i in 4:
		await durum_bekle(Oyun.Durum.TEKLIF, 20)
		await bekle(0.5)
		var p := oyun._pazarlik
		var teklif := p.teklifler()[1]
		var kabul := teklif >= p.arac.taban
		await dugme(Stil.para(teklif))
		await bekle(0.3)
		await cek("pazarlik")
		if kabul:
			denetle(oyun.isletme.arac == p.arac, "kabul edilen teklifte arac alindi")
			return
		if oyun.durum == Oyun.Durum.TEKLIF:
			denetle(oyun._pazarlik.guncel_fiyat < p.arac.istenen, "satici fiyat kirdi")
			await dugme("Geç")
			await bekle(0.5)


func _presle() -> void:
	var b := _dugme_bul("BASILI TUT")
	denetle(b != null, "pres dugmesi var")
	if b == null:
		return
	var yer := b.get_global_rect().get_center()
	bas(yer, true)
	await bekle(1.7)
	await cek("pres_orta")
	bas(yer, false)
	var o := oyun._pres_orani
	await bekle(0.5)
	denetle(is_equal_approx(o, oyun._pres_orani), "parmak kalkinca pres durdu")
	bas(yer, true)
	await bekle(1.9)
	await cek("pres_son")
	var t := 0.0
	while oyun.durum == Oyun.Durum.PRES and t < 6.0:
		await bekle(0.1)
		t += 0.1
	bas(yer, false)
	denetle(oyun.durum == Oyun.Durum.BALYA, "pres bitti")


## Isaretin ekrandaki yerine basili tutar. Gorunmuyorsa once "diger yan" ile doner.
func isaret_tut(kimlik: String, resim: bool = false) -> void:
	var i := _isaret(kimlik)
	var deneme := 0
	while i.is_empty() and deneme < 4:
		await dugme_ikon("dondur")
		await bekle(1.2)
		i = _isaret(kimlik)
		deneme += 1
	if i.is_empty():
		denetle(false, "isaret bulunamadi: " + kimlik)
		return
	bas(i["yer"], true)
	await get_tree().process_frame
	await get_tree().process_frame
	var t := 0.0
	while oyun._tutulan == kimlik and t < 12.0:
		await get_tree().process_frame
		t += 1.0 / 30.0
		if resim and t > 1.9:
			resim = false
			await cek("tut_" + kimlik)
	bas(i["yer"], false)
	denetle(t < 12.0 and t > 0.3, "tutma bitti: %s (%.1f sn)" % [kimlik, t])
	await bekle(0.7)


func _isaret(kimlik: String) -> Dictionary:
	for i in oyun.arayuz.isaretler.liste:
		if i["kimlik"] == kimlik and i["tur"] != "kilit" and Rect2(0, 120, 1080, get_viewport().get_visible_rect().size.y - 620).has_point(i["yer"]):
			if oyun.arayuz.isaretler.bul(i["yer"])["kimlik"] == kimlik:
				return i
	return {}


func bas(yer: Vector2, basili: bool) -> void:
	var o := InputEventMouseButton.new()
	o.button_index = MOUSE_BUTTON_LEFT
	o.pressed = basili
	o.position = get_viewport().get_screen_transform() * yer
	o.global_position = o.position
	Input.parse_input_event(o)


func dugme(metin: String) -> void:
	await _dugmeye_bas(_dugme_bul(metin), metin)


func dugme_ikon(ad: String) -> void:
	var ik := Stil.ikon(ad)
	for b: Button in _dugmeler(oyun.arayuz):
		if b.icon == ik and b.text == "":
			await _dugmeye_bas(b, ad)
			return
	denetle(false, "dugme yok: " + ad)


func _dugmeye_bas(b: Button, ad: String) -> void:
	if b == null:
		denetle(false, "dugme yok: " + ad)
		return
	var yer := b.get_global_rect().get_center()
	bas(yer, true)
	await get_tree().process_frame
	await get_tree().process_frame
	bas(yer, false)
	await get_tree().process_frame
	await get_tree().process_frame


func _dugme_bul(metin: String) -> Button:
	for b: Button in _dugmeler(oyun.arayuz):
		if b.text.begins_with(metin):
			return b
	return null


func _dugmeler(n: Node) -> Array[Button]:
	var liste: Array[Button] = []
	for c in n.find_children("*", "Button", true, false):
		if c.is_visible_in_tree() and not c.is_queued_for_deletion():
			liste.append(c)
	return liste


func durum_bekle(d: Oyun.Durum, sinir: float) -> void:
	var t := 0.0
	while oyun.durum != d and t < sinir:
		await bekle(0.1)
		t += 0.1
	denetle(oyun.durum == d, "duruma ulasildi: %s (%.1f sn)" % [Oyun.Durum.find_key(d), t])


func bekle(sn: float) -> void:
	await get_tree().create_timer(sn).timeout


func denetle(kosul: bool, ne: String) -> void:
	print(("  tamam  " if kosul else "  HATA   ") + ne)
	if not kosul:
		hata += 1


func cek(ad: String) -> void:
	if cikti == "" or DisplayServer.get_name() == "headless":
		return
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_no += 1
	get_viewport().get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [cikti, senaryo, _no, ad])
	RenderingServer.render_loop_enabled = false

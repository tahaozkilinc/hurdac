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
	if senaryo in ["kayit", "uzun", "sehir"]:
		Kayit.new(Oyun._arg("kayit", "")).sil()
	_oyunu_ac()
	# Kayda girmeyen kareleri cizmeyerek testi hizlandirir. --fixed-fps ile calistirilmali;
	# oyuna GPU parcacigi eklenirse bu satir kaldirilmali.
	RenderingServer.render_loop_enabled = false
	_oyna()


func _oyunu_ac() -> void:
	oyun = Oyun.new()
	# "Yeni oyun" test sahnesini degil yalnizca oyunu yeniden kurar
	oyun.yeniden_baslat = _yeniden_ac
	add_child(oyun)
	# Test makinesinde ekran karti yok; kalite dusurucu goruntuleri bozmasin
	for c in oyun.get_children():
		if c is Basarim:
			c.process_mode = Node.PROCESS_MODE_DISABLED


## Uygulamayi kapatip acmis gibi: oyun dugumu silinir, kayittan yenisi kurulur.
func _yeniden_ac() -> void:
	oyun.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame
	_oyunu_ac()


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
		"yukselt":
			await _yukselt()
		"tam_seviye":
			await _tam_seviye()
		"hurda":
			await _hurda()
		"kayit":
			await _kayit()
		"uzun":
			await _uzun()
		"sefer":
			await _sefer()
		"restore":
			await _restore()
		"hat":
			await _hat()
		"isci":
			await _isci()
		"defter":
			await _defter()
		"ihale":
			await _ihale()
		"firin":
			await _firin()
		"sehir":
			await _sehir()
		_:
			# a_taksi, a_gemi ...: o araci bastan sona isler
			await _arac_isle(senaryo.trim_prefix("a_"))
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
	await bekle(0.2)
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
		_rafa_koy("bagaj", 100)
	var i := _isaret(oyun.isletme.arac.sokulebilirler().filter(func(k: String) -> bool: return not _isaret(k).is_empty())[0])
	bas(i["yer"], true)
	await bekle(0.3)
	bas(i["yer"], false)
	await bekle(0.3)
	await cek("raf_dolu")
	denetle(oyun._tutulan == "" and oyun.arayuz.pencereler.acik == "satis", "raf doluyken satis penceresi acildi")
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


## Sahneye ugramadan rafa parca koyar.
func _rafa_koy(kimlik: String, deger: int) -> void:
	oyun.isletme._sira += 1
	oyun.isletme.raf.append({"no": oyun.isletme._sira, "kimlik": kimlik, "tur": Veri.araclar()["binek"]["parcalar"][kimlik]["tur"], "durum": 0.6, "deger": deger, "arac": "binek", "renk": "b8433a", "pas": 0.4})
	var p := oyun.isletme.raf[-1]
	var d := oyun._raf_parcasi(p)
	oyun.add_child(d)
	oyun._raf.yerlestir(d, Vector3.RIGHT, p["no"], true)


## Her yukseltmeyi dugmesinden alir: kurulum gorunur, kamera doner, oyun surer.
func _yukselt() -> void:
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await bekle(0.8)
	await cek("teklif")
	oyun.isletme.gelir_ekle(200000)
	await bekle(0.8)
	await dugme_ikon("yukselt")
	await bekle(0.4)
	await cek("pencere")
	var para := oyun.isletme.para
	var bedel := oyun.isletme.yukseltme_bedeli("aletler")
	await dugme(_bedel("aletler"))
	denetle(oyun.isletme.seviyeler["aletler"] == 1 and oyun.isletme.para == para - bedel, "el aletleri alindi")
	denetle(oyun._kuruluyor and not oyun.arayuz.pencere_acik(), "pencere kapandi, kurulum basladi")
	await bekle(1.5)
	await cek("aletler")
	await _kurulum_bekle()
	await bekle(1.0)
	denetle(oyun.durum == Oyun.Durum.TEKLIF and oyun.arayuz.acik_panel() == "teklif", "pazarliga geri donuldu")
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 12)
	await bekle(0.8)
	await dugme_ikon("geri")
	await bekle(0.8)
	oyun.isletme.gelir_ekle(200000000)
	await bekle(0.8)
	await cek("genel_sokum")
	for ad: String in ["lift", "sivi", "pres", "raf", "forklift", "kasa", "toplama", "aletler", "lift", "cekici", "cekici_motor", "cekici_vinc"]:
		var s: int = oyun.isletme.seviyeler[ad]
		await dugme("YÜKSELT")
		await bekle(0.3)
		await dugme(tr("GRUP_" + str(Veri.yukseltmeler()[ad]["grup"]).to_upper()))
		if ad in ["pres", "forklift", "cekici_vinc"]:
			await cek("pencere_" + ad)
		await dugme(Stil.para(oyun.isletme.yukseltme_bedeli(ad)))
		denetle(oyun.isletme.seviyeler[ad] == s + 1, ad + " yukseldi")
		await bekle(1.7)
		await cek(ad)
		await _kurulum_bekle()
		await bekle(0.5)
	denetle(oyun.arayuz.acik_panel() == "genel", "genel gorunume donuldu")
	denetle(is_equal_approx(oyun._arac.position.y, Yerler.VAGONET_Y + 0.5), "arac hidrolik liftte")
	await bekle(1.0)
	await cek("son_genel")


func _kurulum_bekle() -> void:
	var t := 0.0
	while oyun._kuruluyor and t < 12.0:
		await bekle(0.1)
		t += 0.1
	denetle(not oyun._kuruluyor, "kurulum bitti (%.1f sn)" % t)


## En ust seviye ekipmanla bir arac: sivilar birden bosalir, sokum ve pres hizlanir, forklift istifler.
func _tam_seviye() -> void:
	for ad: String in oyun.isletme.seviyeler:
		if Veri.yukseltmeler()[ad]["grup"] in ["hat", "isci"]:
			continue
		oyun.isletme.seviyeler[ad] = Isletme.seviye_listesi(ad).size() - 1
		oyun._ekipman.kur(ad, oyun.isletme.seviyeler[ad])
	oyun._ekipman.kasalari_doldur(oyun.isletme)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 14)
	await bekle(1.2)
	await cek("liftte")
	var i := _isaret("yag")
	bas(i["yer"], true)
	while oyun.isletme.arac.sivilar["yag"]["ilerleme"] < 0.3:
		await get_tree().process_frame
	await cek("hortum")
	while oyun._tutulan == "yag":
		await get_tree().process_frame
	bas(i["yer"], false)
	denetle(oyun.isletme.arac.dolu_sivilar().is_empty() and oyun.isletme.sivi_stogu.size() == 3, "uc sivi birden bosaldi")
	await bekle(0.7)
	for kimlik in ["kaput", "aku", "radyator"]:
		if oyun.isletme.arac.sokulebilir_mi(kimlik):
			await isaret_tut(kimlik)
	await isaret_tut("motor", true)
	# Bazi araclar eksik tekerle gelir
	for teker in ["teker_on_sag", "teker_arka_sag", "teker_arka_sol"]:
		if oyun.isletme.arac.sokulebilir_mi(teker):
			await isaret_tut(teker, true)
			break
	await dugme("PRESE GÖNDER")
	await durum_bekle(Oyun.Durum.PRES, 10)
	await bekle(0.8)
	await cek("pres")
	var yer := _dugme_bul("BASILI TUT").get_global_rect().get_center()
	bas(yer, true)
	var t := 0.0
	while oyun.durum == Oyun.Durum.PRES and t < 6.0:
		await bekle(0.05)
		t += 0.05
	bas(yer, false)
	denetle(t < 2.6, "agir pres hizli: %.2f sn" % t)
	await durum_bekle(Oyun.Durum.GELIYOR, 12)
	denetle(oyun._forklift.mesgul, "forklift balyayi aldi")
	for n in 5:
		await bekle(0.75)
		await cek("forklift")
	while oyun._forklift.mesgul:
		await bekle(0.1)
	denetle(oyun._balyalar[0].global_position.distance_to(Yerler.balya_yeri(0)) < 0.05, "balya istifte")
	denetle(oyun._forklift.position.distance_to(Yerler.FORKLIFT_PARK) < 0.05, "forklift yerine dondu")
	await cek("istif")


func _bedel(ad: String) -> String:
	return Stil.para(oyun.isletme.yukseltme_bedeli(ad))


func _seviye(ad: String, n: int) -> void:
	oyun.isletme.seviyeler[ad] = n
	oyun._ekipman.kur(ad, n)


## Shredder hatti: dugmeden alinir, istifteki balyayi kepce tasir, metaller kasalara akar.
func _hat() -> void:
	oyun.isletme.gelir_ekle(200000000)
	_seviye("kasa", 2)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 14)
	await bekle(1.0)
	for n in 3:
		oyun.isletme.balyalar.append({"kg": 700.0, "carpan": 1.0, "renk": ["b8433a", "3f6f9e", "d9a13b"][n], "tohum": n})
		var b := oyun._balya_yap(oyun.isletme.balyalar[-1])
		oyun.add_child(b)
		b.position = Yerler.balya_yeri(n)
		oyun._balyalar.append(b)
	await dugme_ikon("geri")
	await bekle(0.6)
	await dugme("YÜKSELT")
	await bekle(0.4)
	await dugme("HAT")
	await bekle(0.4)
	await cek("sekme")
	denetle(_dugmeler(oyun.arayuz).filter(func(b: Button) -> bool: return b.text == "Önce shredder" and b.disabled).size() == 3, "ayirici, kepce ve firin shredder bekliyor")
	await dugme(_bedel("shredder"))
	await _kurulum_bekle()
	denetle(oyun.isletme.hat_var(), "shredder alindi")
	await _hat_dugmesi()
	await bekle(1.2)
	var istif := oyun._balyalar[1].global_position if oyun._balyalar.size() > 1 else Vector3.ZERO
	denetle(oyun._balyalar.size() == 2 and istif != Vector3.ZERO, "kepce bir balya aldi")
	for f: float in [0.36, 0.62, 0.86]:
		while oyun.isletme.hat["besleme"] < f and oyun.isletme.hat_durumu() == "besleme":
			await bekle(0.05)
		await cek("besleme")
	await bekle(5.0)
	await cek("parcalama")
	denetle(oyun.isletme.hat_durumu() == "parcalama" and oyun.isletme.metaller["demir"] > 0.0, "metaller ayriliyor")
	await dugme("DURDUR")
	while oyun.isletme.istatistik["parcalanan"] == 0:
		await bekle(0.2)
	await bekle(1.5)
	denetle(oyun.isletme.hat_durumu() == "kapali" and oyun._balyalar.size() == 2, "durdurulan hat yeni balya almadi")
	await cek("durdu")
	oyun.isletme.metaller["bakir"] = oyun.isletme.kasa_kapasitesi("bakir")
	await dugme("ÇALIŞTIR")
	while oyun.isletme.hat_durumu() == "besleme":
		await bekle(0.2)
	await bekle(2.0)
	denetle(oyun.isletme.hat_durumu() == "dolu:bakir", "bakir kasasi dolunca hat bekliyor")
	await cek("dolu")
	oyun.notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await bekle(1.5)
	denetle(oyun.arayuz.acik_panel() == "genel", "geri tusu genel gorunume dondurur")
	await cek("genel")
	for ad: String in ["shredder", "ayirici", "kepce", "kasa", "pres"]:
		_seviye(ad, Isletme.seviye_listesi(ad).size() - 1)
	oyun._ekipman.kasalari_doldur(oyun.isletme)
	oyun.isletme.sat(["bakir"] as Array[String])
	await _hat_dugmesi()
	await bekle(4.0)
	await cek("en_ust")


## Butun isciler: oyuncu yalniz satin alir, gerisi kendiliginden yurur.
func _isci() -> void:
	oyun.isletme.gelir_ekle(200000000)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 14)
	await bekle(1.0)
	await dugme_ikon("geri")
	await bekle(0.6)
	for kim: String in ["isci_sokum", "isci_pres", "isci_satis"]:
		await dugme("YÜKSELT")
		await bekle(0.4)
		if oyun.arayuz.pencereler._yuk_grup != "isci":
			await dugme("EKİP")
			await bekle(0.4)
		if kim == "isci_sokum":
			await cek("sekme")
		await dugme(_bedel(kim))
		await bekle(1.6)
		await cek("ise_alindi")
		await _kurulum_bekle()
	denetle(oyun._ekipman.sokumcu != null and oyun._ekipman.presci != null and oyun._ekipman.satisci != null, "uc isci de sahada")
	await dugme("ARACI SÖK")
	await bekle(6.0)
	await cek("sokumcu")
	# Oyuncu yardim eder: isciyle ayni anda baska parcada
	var once := oyun.isletme.raf.size()
	for n in 3:
		var bos := oyun.arayuz.isaretler.liste.filter(func(i: Dictionary) -> bool: return i["kimlik"] != oyun._isci_isi)
		if not bos.is_empty():
			await isaret_tut(bos[0]["kimlik"], n == 1)
	denetle(oyun.isletme.raf.size() > once, "ikisi birlikte sokuyor")
	await dugme_ikon("geri")
	var t := 0.0
	while oyun.durum != Oyun.Durum.PRES and t < 200.0:
		await bekle(0.5)
		t += 0.5
	denetle(oyun.durum == Oyun.Durum.PRES, "dokunmadan sokuldu ve prese gitti: %.0f sn" % t)
	await bekle(3.0)
	await cek("presci")
	t = 0.0
	while oyun.isletme.istatistik["balya"] == 0 and t < 30.0:
		await bekle(0.5)
		t += 0.5
	denetle(oyun.isletme.istatistik["balya"] == 1 and oyun.isletme.istatistik["ceza"] == 0, "presci cezasiz basti")
	await durum_bekle(Oyun.Durum.TEKLIF, 30)
	while oyun.isletme.rafta_yer_var():
		_rafa_koy("bagaj", 100)
	var para := oyun.isletme.para
	await bekle(4.0)
	await cek("satisci")
	t = 0.0
	while oyun.isletme.raf.size() > 0 and t < 25.0:
		await bekle(0.5)
		t += 0.5
	denetle(oyun.isletme.raf.is_empty() and oyun.isletme.para > para, "satisci dolan rafi satti")


## Defter: gorev odulu, siparis teslimi, album ve basari sayfalari.
func _defter() -> void:
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	var i := oyun.isletme
	for g in i.gorevler.liste.slice(0, 2):
		i.istatistik[Veri.gorevler()["gunluk"][g["kimlik"]]["stat"]] += 50
	i.siparisler.liste.append({"no": 900, "tip": "parca", "tur": "bagaj", "adet": 2.0, "verilen": 0.0, "kalan": 500.0, "toplam": 600.0, "carpan": 1.7, "birim": 300.0, "prim": 450})
	i.siparisler.liste.append({"no": 901, "tip": "metal", "tur": "bakir", "adet": 10.0, "verilen": 0.0, "kalan": 90.0, "toplam": 600.0, "carpan": 1.3, "birim": 380.0, "prim": 1300})
	for n in 3:
		_rafa_koy("bagaj", 300)
	i.album.append("7a2430")
	i.album.append("8fb3c2")
	await bekle(1.2)
	await cek("rozet")
	await dugme_ikon("defter")
	await bekle(0.4)
	await cek("gorev")
	var para := i.para
	await dugme(Stil.para(i.gorevler.odul(i)))
	await bekle(0.3)
	denetle(i.para == para + i.gorevler.odul(i) and i.istatistik["gorev"] == 1, "gorev odulu alindi")
	await dugme("SİPARİŞ")
	await bekle(0.3)
	await cek("siparis")
	para = i.para
	await dugme("Teslim et")
	denetle(i.para > para + 450 and i.raf.size() == 1 and oyun._raf._nolar.size() == 1 and i.istatistik["siparis"] == 1, "siparis teslim edildi, raf eslesiyor")
	await bekle(0.4)
	await dugme("ALBÜM")
	await bekle(0.3)
	await cek("album")
	i.istatistik["arac"] = 12
	await dugme("BAŞARI")
	await bekle(0.3)
	await cek("basari")
	para = i.para
	await dugme("5.000 TL")
	await bekle(0.3)
	denetle(i.para >= para + 5000, "basari odulu alindi")
	await dugme("ŞEHİR")
	await bekle(0.3)
	await cek("sehir")
	denetle(_dugmeler(oyun.arayuz).any(func(b: Button) -> bool: return b.text == tr("SEHIR_GEREK") and b.disabled), "ikinci hurdalik olmadan tasinma kapali")
	await dugme("Kapat")


## Canli ihale: girilir, teklif verilir, kazanilan araclar sirayla pazarliksiz iner.
func _ihale() -> void:
	var i := oyun.isletme
	i.gelir_ekle(20000000)
	_seviye("shredder", 1)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	var kazandi := false
	for deneme in 4:
		i.ihale.sayac = 10000.0
		await bekle(1.2)
		if deneme == 0:
			await cek("acildi")
		await _dugmeye_bas(oyun.arayuz._ihale, "ihale")
		await bekle(0.4)
		if deneme == 0:
			await cek("pencere")
		await dugme("İHALEYE GİR")
		var n := 0
		var tur := 0
		while i.ihale.asama == Ihale.Asama.CANLI:
			if i.ihale.lider != 0 and (tur > 0 or i.ihale.lider > 0):
				await dugme("Teklif ver")
				n += 1
				if n == 1:
					await cek("teklif")
			await bekle(0.4)
			if deneme == 0 and n == 1 and i.ihale.lider > 0:
				await cek("rakip")
			tur += 1
		kazandi = not i.bekleyen.is_empty()
		if kazandi:
			break
	denetle(kazandi and i.istatistik["ihale"] == 1, "ihale kazanildi")
	denetle(not oyun.arayuz.pencere_acik(), "ihale bitince pencere kapandi")
	await cek("sonuc")
	var ilk := i.bekleyen[0]
	var adet := i.bekleyen.size()
	await bekle(0.5)
	await dugme("Geç")
	await durum_bekle(Oyun.Durum.SOKUM, 40)
	denetle(i.arac == ilk and i.bekleyen.size() == adet - 1, "kazanilan arac pazarliksiz indi")
	await bekle(1.0)
	await cek("arac")


## Ocak ve ikinci hurdalik dugmelerinden alinir; kulce dokulur, satilir, sube kasasi toplanir.
func _firin() -> void:
	var i := oyun.isletme
	i.gelir_ekle(200000000)
	for ad: String in ["shredder", "kasa"]:
		_seviye(ad, 1)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 14)
	await bekle(0.8)
	await dugme_ikon("geri")
	await bekle(0.6)
	for ad: String in ["firin", "sube"]:
		await dugme("YÜKSELT")
		await bekle(0.4)
		await dugme(tr("GRUP_" + str(Veri.yukseltmeler()[ad]["grup"]).to_upper()))
		await bekle(0.3)
		await cek("sekme_" + ad)
		await dugme(_bedel(ad))
		if ad == "firin":
			for m: String in i.metaller:
				i.metaller[m] = i.kasa_kapasitesi(m)
		await bekle(2.1)
		await cek(ad)
		await _kurulum_bekle()
		await bekle(0.5)
	oyun.kamera.git(Yerler.FIRIN + Vector3(1.4, 1.6, 0), 26.0, 26.0, 34.0)
	while i.firin_durumu() != "eritme" or i.firin["kalan"] > 1.1 or i.firin["kalan"] < 0.7:
		await get_tree().process_frame
	await cek("dokum")
	i.zaman_ilerlet(130.0)
	await bekle(1.5)
	await cek("kulceler")
	denetle(i.kulce_sayisi() > 5 and oyun._ekipman.firin._istif.multimesh.visible_instance_count >= i.kulce_sayisi() - 1, "kulceler palette")
	i.firin["acik"] = false
	await bekle(11.0)
	await dugme("SAT")
	await bekle(0.4)
	await cek("satis")
	var para := i.para
	var deger := i.kalem_degeri("kulce")
	await dugme(Stil.para(deger))
	var t := 0.0
	while i.kulce_sayisi() > 0 and t < 25.0:
		await bekle(0.3)
		t += 0.3
	denetle(i.kulce_sayisi() == 0 and i.para == para + deger, "kulceler satildi")
	i.zaman_ilerlet(3600.0)
	await bekle(1.2)
	para = i.para
	await _dugmeye_bas(oyun.arayuz._sube, "sube")
	denetle(i.para > para and i.sube_kasa < 100.0, "sube kasasi toplandi")
	await bekle(8.0)
	for ad: String in i.seviyeler:
		_seviye(ad, Isletme.seviye_listesi(ad).size() - 1)
	oyun._kamera_siniri()
	oyun.kamera.git(Vector3(19, 0, -1), 50.0, 30.0, 40.0)
	await bekle(1.5)
	await cek("sube_2")
	i.firin["acik"] = true
	i.metaller["bakir"] = i.kasa_kapasitesi("bakir")
	oyun.kamera.git(Yerler.FIRIN + Vector3(1.4, 1.6, 0), 28.0, 26.0, 34.0)
	await bekle(2.5)
	await cek("firin_2")


## Yeni sehir: her sey bastan, album ve prim kalir, zemin rengi degisir.
func _sehir() -> void:
	var i := oyun.isletme
	for ad: String in ["shredder", "sube", "lift"]:
		_seviye(ad, 1)
	i.album.append("7a2430")
	i.istatistik["arac"] = 30
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme_ikon("defter")
	await bekle(0.3)
	await dugme("ŞEHİR")
	await bekle(0.3)
	await cek("sayfa")
	await dugme(tr("DUGME_TASIN"))
	await bekle(0.3)
	await cek("onay")
	await dugme(tr("DUGME_TASIN_EVET"))
	await bekle(1.5)
	i = oyun.isletme
	denetle(i.sehir == 1 and i.seviyeler["lift"] == 0 and i.album.size() == 1 and i.istatistik["arac"] == 30, "yeni sehir acildi")
	await cek("yeni")
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 14)
	await dugme_ikon("geri")
	await bekle(1.5)
	await cek("genel")


func _hat_dugmesi() -> void:
	await _dugmeye_bas(oyun.arayuz._hat, "hat")


## Hurdaya ayirma ve metal satisi pencerelerden.
func _hurda() -> void:
	for n in 3:
		for k: String in ["on_tampon", "tesisat", "radyator", "kaput"]:
			_rafa_koy(k, 300 if k == "tesisat" else 700)
	await bekle(0.5)
	await dugme("SAT")
	await bekle(0.4)
	await cek("depo")
	await dugme("RAFA BAK")
	await bekle(0.4)
	await cek("raf")
	var n := oyun.isletme.raf.size()
	await dugme("Ayır")
	denetle(oyun.isletme.raf.size() == n - 1 and oyun.isletme.metaller["bakir"] > 4.0, "tek parca ayrildi")
	await bekle(0.3)
	await dugme_ikon("ileri")
	await bekle(0.2)
	await cek("raf_2")
	var karli := oyun.isletme.ayirmasi_karli().size()
	n = oyun.isletme.raf.size()
	await dugme("KÂRLI OLANLARI AYIR")
	denetle(karli > 0 and oyun.isletme.raf.size() == n - karli, "karli %d parca topluca ayrildi" % karli)
	await bekle(0.7)
	await cek("ucus")
	await bekle(0.7)
	await cek("ucus")
	await bekle(2.5)
	denetle(oyun._ucan_hurda == 0 and oyun._raf._nolar.size() == oyun.isletme.raf.size(), "ucuslar bitti, raf eslesiyor")
	await cek("kasalar")
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await dugme_ikon("etiket")
	await bekle(0.4)
	await cek("depo_dolu")
	var bakir := oyun.isletme.kalem_degeri("bakir")
	var para := oyun.isletme.para
	await dugme(Stil.para(bakir))
	oyun.isletme.piyasa.ilerlet(400.0)
	var t := 0.0
	while oyun.isletme.metaller["bakir"] > 0.0 and t < 15.0:
		await bekle(0.2)
		t += 0.2
	await bekle(0.5)
	await cek("bakir_satis")
	denetle(oyun.isletme.para == para + bakir and oyun.isletme.raf.size() == n - karli, "bakir anlasilan fiyattan satildi, raf durdu")


## Kapat ve ac: her sey yerinde mi, kapali gelir geliyor mu, bozuk kayit ve yeni oyun.
func _kayit() -> void:
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	oyun.isletme.gelir_ekle(5000000)
	await dugme("SATIN AL")
	await durum_bekle(Oyun.Durum.SOKUM, 12)
	for ad: String in ["raf", "forklift", "lift", "toplama", "kasa"]:
		oyun.isletme.yukselt(ad)
	for k: String in ["bagaj", "tesisat", "radyator"]:
		_rafa_koy(k, 500)
	oyun.isletme.hurdaya_ayir(oyun.isletme.raf[1]["no"])
	oyun.isletme.balyalar.append({"kg": 800.0, "carpan": 1.0, "renk": "3f6f9e", "tohum": 4})
	oyun._balyalar.append(Node3D.new())
	await bekle(0.6)
	var kimlik: String = oyun.isletme.arac.sokulebilirler().filter(func(k: String) -> bool: return not _isaret(k).is_empty())[0]
	var i := _isaret(kimlik)
	bas(i["yer"], true)
	await bekle(0.9)
	bas(i["yer"], false)
	await bekle(0.1)
	var yarim: float = oyun.isletme.arac.parcalar[kimlik]["ilerleme"]
	denetle(yarim > 0.05 and yarim < 1.0, "%s yarim kaldi: %.2f" % [kimlik, yarim])
	oyun.notification(NOTIFICATION_APPLICATION_PAUSED)
	var once := JSON.stringify(oyun.isletme.sozluge(), "", true)
	await _yeniden_ac()
	denetle(oyun.durum == Oyun.Durum.SOKUM and is_equal_approx(oyun.isletme.arac.parcalar[kimlik]["ilerleme"], yarim), "sokum kaldigi yerden")
	var a: Dictionary = JSON.parse_string(once)
	denetle(oyun.isletme.para == int(a["para"]) and oyun.isletme.raf.size() == 2 and oyun._raf._nolar.size() == 2 and oyun._balyalar.size() == 1, "para, raf ve balya geri geldi")
	denetle(oyun._forklift.seviye == 1 and oyun._lift.seviye == 1 and oyun.isletme.raf_kapasitesi() == 32, "ekipman geri geldi")
	await bekle(1.0)
	await cek("devam")
	# 100 saat kapali kalmis gibi
	oyun._kayit.yaz({"surum": 1, "zaman": Time.get_unix_time_from_system() - 360000.0, "isletme": oyun.isletme.sozluge()})
	var para := oyun.isletme.para
	oyun._kayit = null
	await _yeniden_ac()
	await bekle(1.0)
	denetle(oyun.isletme.para == para + int(8 * oyun.isletme.etki("toplama", "tl_saat")), "8 saatlik gelir eklendi")
	denetle(oyun.arayuz.pencereler.acik == "donus", "donus penceresi acildi")
	await cek("donus")
	await dugme("TAMAM")
	para = oyun.isletme.para
	# Ana kayit bozulursa yedekten acilir
	oyun._kaydet()
	oyun._kaydet()
	oyun._kayit = null
	var d := FileAccess.open("user://%s.json" % Oyun._arg("kayit", ""), FileAccess.WRITE)
	d.store_string("bozuk")
	d.close()
	await _yeniden_ac()
	await bekle(0.6)
	denetle(oyun.isletme.para == para, "yedekten acildi")
	await cek("yedek")
	await dugme_ikon("ayar")
	await bekle(0.4)
	await cek("ayarlar")
	await dugme("Yeni oyun")
	await bekle(0.4)
	await cek("yeni_oyun")
	await dugme("Evet, sil")
	await bekle(1.0)
	denetle(oyun.isletme.arac == null and oyun.isletme.para == int(Veri.ekonomi()["baslangic_parasi"]) and oyun.isletme.seviyeler["raf"] == 0, "yeni oyun sifirdan basladi")


## Rastgele oyuncu: gorunen dugmelere ve isaretlere gelisiguzel basar, arada uygulamayi kapatip acar.
## Sahne ile kurallar birbirinden kopmamali, oyun hic takilmamali.
func _uzun() -> void:
	var zar := RandomNumberGenerator.new()
	zar.seed = int(Oyun._arg("tohum", "1"))
	var dakika := float(Oyun._arg("dakika", "20"))
	# Tek tohumlar fakir baslar, ciftler butun ekipmana ulasacak kadar zengin
	var zengin := zar.seed % 2 == 0
	oyun.isletme.gelir_ekle(60000000 if zengin else 30000)
	var gecen := 0.0
	var son_durum := oyun.durum
	var ayni := 0.0
	var acilis := 0
	var basilan := {}
	var toplam_balya := 0
	var sifirlama := 0
	var son_balya := 0
	var gercek := Time.get_ticks_msec()
	if zengin:
		oyun.isletme.seviyeler["cekici"] = 3
		oyun.isletme.seviyeler["cekici_vinc"] = 2
		oyun._ekipman.kur("cekici", 3)
		oyun._ekipman.kur("cekici_vinc", 2)
	while gecen < dakika * 60.0 and Time.get_ticks_msec() - gercek < 50000:
		var once := Engine.get_process_frames()
		if oyun.durum in [Oyun.Durum.PRES, Oyun.Durum.RESTORE] and not oyun.arayuz.pencere_acik():
			var yer := Vector2(540, 900)
			bas(yer, true)
			await bekle(zar.randf_range(0.5, 4.0))
			bas(yer, false)
		elif oyun._yakin and not oyun.arayuz.pencere_acik() and zar.randf() < 0.85 and not oyun.arayuz.isaretler.liste.is_empty():
			var i: Dictionary = oyun.arayuz.isaretler.liste[zar.randi() % oyun.arayuz.isaretler.liste.size()]
			bas(i["yer"], true)
			await bekle(zar.randf_range(0.2, 5.0))
			bas(i["yer"], false)
			await bekle(0.4)
		else:
			if zengin and oyun.arayuz.pencereler.acik in ["ayar", "onay"]:
				oyun.arayuz.pencereleri_kapat()
			var liste := _dugmeler(oyun.arayuz).filter(func(b: Button) -> bool: return not b.disabled and b.text not in ["Yeni oyun", "Evet, sil", tr("DUGME_TASIN_EVET")])
			if not liste.is_empty():
				var b: Button = liste[zar.randi() % liste.size()]
				var ad := b.text.rstrip(" 0123456789.TL()") if b.text != "" else b.icon.resource_path.get_file()
				basilan[ad] = basilan.get(ad, 0) + 1
				await _dugmeye_bas(b, b.text)
			await bekle(zar.randf_range(0.05, 1.2))
		if zar.randf() < 0.012:
			acilis += 1
			oyun.notification(NOTIFICATION_APPLICATION_PAUSED)
			var para := oyun.isletme.para
			await _yeniden_ac()
			if oyun.isletme.para != para:
				denetle(false, "kapatip acinca para degisti")
		gecen += (Engine.get_process_frames() - once) / 30.0
		ayni = ayni + (Engine.get_process_frames() - once) / 30.0 if oyun.durum == son_durum else 0.0
		son_durum = oyun.durum
		var balya: int = oyun.isletme.istatistik["balya"]
		sifirlama += int(balya < son_balya)
		toplam_balya += maxi(0, balya - son_balya)
		son_balya = balya
		var saglam := oyun._raf._nolar.size() == oyun.isletme.raf.size() and oyun._balyalar.size() == oyun.isletme.balyalar.size() and oyun.isletme.para >= 0
		saglam = saglam and oyun.isletme.raf.size() <= oyun.isletme.raf_kapasitesi() and oyun.isletme.balyalar.size() <= oyun.isletme.balya_kapasitesi()
		saglam = saglam and (oyun._ekipman.hat._balya != null) == not oyun.isletme.hat["balya"].is_empty()
		if saglam and ayni > 240.0 and oyun.durum == Oyun.Durum.SOKUM:
			# Rastgele oyuncu oyalanmis olabilir: duzgun basinca ilerliyorsa oyun takilmamistir
			print("  oyalanma: yakin %s panel %s pencere %s kurulum %s" % [oyun._yakin, oyun.arayuz.acik_panel(), oyun.arayuz.pencereler.acik, oyun._kuruluyor])
			oyun.arayuz.pencereleri_kapat()
			if oyun.arayuz.acik_panel() == "hat":
				await dugme_ikon("geri")
				await bekle(0.5)
			if not oyun._yakin:
				await dugme("ARACI SÖK")
				await bekle(0.8)
			await dugme("PRESE GÖNDER")
			await bekle(0.5)
			if oyun.arayuz.pencereler.acik == "onay":
				await dugme("Yine de presle")
			await bekle(1.0)
			ayni = 0.0 if oyun.durum != Oyun.Durum.SOKUM else ayni
		if not saglam or ayni > 240.0:
			denetle(false, "dakika %.1f durum %s sure %.0f raf %d/%d balya %d/%d para %d kurulum %s satis %s" % [gecen / 60.0, Oyun.Durum.find_key(oyun.durum), ayni, oyun._raf._nolar.size(), oyun.isletme.raf.size(), oyun._balyalar.size(), oyun.isletme.balyalar.size(), oyun.isletme.para, oyun._kuruluyor, oyun._satis_suruyor])
			break
	print("  basilanlar: ", basilan)
	print("  %.1f dakika (%d sn surdu), %d yeniden acilis, %d yeni oyun, %d balya, %s, seviyeler %s, para %d" % [gecen / 60.0, (Time.get_ticks_msec() - gercek) / 1000, acilis, sifirlama, toplam_balya, oyun.isletme.istatistik, oyun.isletme.seviyeler, oyun.isletme.para])
	denetle(toplam_balya >= 3, "uzun kosu takilmadan surdu")
	oyun._kayit.sil()
	oyun._kayit = null


## Listenin basina istenen ilani koyar; sinif verilirse arac gormeden alinir.
func _ilan_koy(tur: String, sinif: String = "", sonuc: String = "") -> void:
	var l := oyun.isletme.ilanlar
	var k := AracKaydi.uret(tur, l.zar)
	l.liste.pop_back()
	l._kaydet(k, k.istenen, AracKaydi.tur_agirligi(tur), int(k.tanim()["ilan"]["vinc"]), k.tanim()["ilan"]["km"], sinif, sonuc, false)
	l.liste.push_front(l.liste.pop_back())
	l.degisti.emit()


func _cekici_seviyesi(n: int) -> void:
	for ad: String in ["cekici", "cekici_motor", "cekici_vinc"]:
		oyun.isletme.seviyeler[ad] = mini(n, Isletme.seviye_listesi(ad).size() - 1)
		oyun._ekipman.kur(ad, oyun.isletme.seviyeler[ad])


## Ilk ilani alir, yolu hizlandirir, yuk sahaya inene kadar bekler.
func _getir(resim: bool) -> void:
	await dugme_ikon("ilan")
	await bekle(0.4)
	if resim:
		await cek("ilanlar")
	var ilan := oyun.isletme.ilanlar.liste[0]
	var para := oyun.isletme.para
	var bedel := oyun.isletme.ilan_bedeli(ilan)
	await dugme(Stil.para(bedel))
	denetle(oyun.isletme.para == para - bedel and oyun.isletme.ilanlar.yolda_mi() and not oyun.arayuz.pencere_acik(), "ilan alindi, cekici yola cikti")
	if resim:
		await bekle(1.1)
		await cek("yola_cikis")
	while oyun._kendi.mesgul:
		await bekle(0.1)
	denetle(not oyun._kendi.visible, "cekici sahneden cikti")
	if resim:
		await cek("yolda")
		await dugme_ikon("ilan")
		await bekle(0.4)
		await cek("ilan_yolda")
		await dugme("Kapat")
	oyun.isletme.zaman_ilerlet(oyun.isletme.ilanlar.sefer["kalan"] - 0.2)
	var t := 0.0
	while not oyun._yuk_hazir and t < 15.0:
		await bekle(0.1)
		t += 0.1
	denetle(oyun._yuk_hazir and oyun._kendi.visible, "cekici yuklu dondu (%.1f sn)" % t)
	await bekle(0.3)
	if resim:
		await cek("donus")
	await dugme("Geç")
	t = 0.0
	while oyun.durum != Oyun.Durum.INIYOR and t < 20.0:
		await bekle(0.1)
		t += 0.1
	await bekle(1.6)
	if resim:
		await cek("iniyor")
	await durum_bekle(Oyun.Durum.SOKUM, 15)
	denetle(oyun.isletme.arac == ilan["arac"], "sahadaki arac ilandaki arac")


func _sefer() -> void:
	oyun.isletme.gelir_ekle(500000)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	await bekle(0.8)
	_ilan_koy("taksi", "SINIF_HAFIF", "SONUC_HAZINE")
	await _getir(true)
	await bekle(0.4)
	await cek("acildi")
	var t := 0.0
	while oyun._kendi.mesgul and t < 10.0:
		await bekle(0.1)
		t += 0.1
	denetle(oyun._kendi.position.distance_to(Yerler.CEKICI_PARK) < 0.05 and not oyun._yol_mesgul, "cekici cebine dondu")
	await bekle(1.0)
	await cek("sokum")


## Klasik: brandadan cikar, restore edilir, koleksiyoncuya gider.
func _restore() -> void:
	oyun.isletme.gelir_ekle(900000)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	_ilan_koy("klasik")
	oyun.isletme.ilanlar.liste[0]["arac"].parcalar["krom_tampon_on"]["eksik"] = true
	await _getir(false)
	await bekle(1.5)
	await cek("klasik")
	await dugme("PRESE GÖNDER")
	await bekle(0.3)
	await cek("pres_uyari")
	denetle(oyun.durum == Oyun.Durum.SOKUM and oyun.arayuz.pencereler.acik == "onay", "klasik preslenmeden once soruldu")
	await dugme("Vazgeç")
	await bekle(0.3)
	await dugme("RESTORE ET")
	await bekle(0.3)
	await cek("restore_onay")
	var para := oyun.isletme.para
	var bedel := oyun.isletme.arac.restore_bedeli()
	var satis := oyun.isletme.arac.restore_satisi()
	await _dugmeye_bas(oyun.arayuz.pencereler._onay_evet, "RESTORE ET")
	denetle(oyun.durum == Oyun.Durum.RESTORE and oyun.isletme.para == para - bedel, "restorasyon basladi")
	await bekle(1.0)
	var yer := _dugme_bul("BASILI TUT").get_global_rect().get_center()
	bas(yer, true)
	await bekle(3.2)
	await cek("restore_orta")
	bas(yer, false)
	var o := oyun.isletme.arac.restore
	await bekle(0.5)
	denetle(is_equal_approx(o, oyun.isletme.arac.restore) and o > 0.2, "birakinca durdu: %.2f" % o)
	bas(yer, true)
	var t := 0.0
	while oyun.durum == Oyun.Durum.RESTORE and t < 15.0:
		await bekle(0.1)
		t += 0.1
	bas(yer, false)
	denetle(oyun.isletme.para == para - bedel + satis and oyun.isletme.istatistik["restore"] == 1, "koleksiyoncu odedi")
	await bekle(0.4)
	await cek("bitti")
	await bekle(2.9)
	await cek("gidiyor")
	await durum_bekle(Oyun.Durum.TEKLIF, 20)


## Buyuk araclar: her sivi ve parca ekrandan ulasilabilir olmali, pres hepsini alabilmeli.
func _arac_isle(tur: String) -> void:
	oyun.isletme.gelir_ekle(2000000)
	_cekici_seviyesi(3)
	oyun.isletme.seviyeler["raf"] = 2
	oyun._ekipman.kur("raf", 2)
	await durum_bekle(Oyun.Durum.TEKLIF, 15)
	_ilan_koy(tur)
	for kimlik: String in oyun.isletme.ilanlar.liste[0]["arac"].parcalar:
		oyun.isletme.ilanlar.liste[0]["arac"].parcalar[kimlik]["eksik"] = false
	await _getir(false)
	await bekle(1.0)
	await cek("sahada")
	for ad: String in oyun.isletme.arac.dolu_sivilar():
		await isaret_tut(ad, true)
	denetle(oyun.isletme.arac.dolu_sivilar().is_empty(), "sivilar bosaldi")
	var n := 0
	while oyun.isletme.arac.kalan_parca_sayisi() > 0 and n < 25:
		n += 1
		var l := oyun.isletme.arac.sokulebilirler()
		var secilen := l[0]
		for k in l:
			if not _isaret(k).is_empty():
				secilen = k
				break
		var once := oyun.isletme.arac.kalan_parca_sayisi()
		await isaret_tut(secilen, n % 3 == 1)
		if oyun.isletme.arac.kalan_parca_sayisi() == once:
			break
		if n == 6:
			await cek("yarim")
	denetle(oyun.isletme.arac.kalan_parca_sayisi() == 0, "butun parcalar sokuldu")
	await cek("bos")
	await dugme("PRESE GÖNDER")
	await durum_bekle(Oyun.Durum.PRES, 8)
	await bekle(0.8)
	await cek("pres")
	await _presle()
	await bekle(1.3)
	await cek("balya")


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


## Acik panellerin hicbiri ekranin disina cikmamali.
func _tasma_denetle(ad: String) -> void:
	var ekran := get_viewport().get_visible_rect()
	for p: String in oyun.arayuz._paneller:
		var k: Control = oyun.arayuz.panel(p)
		if k.is_visible_in_tree() and not ekran.encloses(k.get_global_rect().grow(-1.0)):
			denetle(false, "%s: '%s' paneli ekrandan tasiyor %s / %s" % [ad, p, k.get_global_rect(), ekran.size])


func cek(ad: String) -> void:
	if cikti == "" or DisplayServer.get_name() == "headless":
		return
	_tasma_denetle(ad)
	RenderingServer.render_loop_enabled = true
	for i in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	_no += 1
	print("  %s cizim=%d ucgen=%d" % [ad, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	get_viewport().get_texture().get_image().save_png("%s/%s_%02d_%s.png" % [cikti, senaryo, _no, ad])
	RenderingServer.render_loop_enabled = false

extends SceneTree
## Kural testleri (3B sahne acilmaz): godot --headless -s res://testler/mantik_testi.gd

var hata := 0


func _initialize() -> void:
	await process_frame
	_veri_tutarli()
	_sokum_sirasi()
	_presleme_ve_ceza()
	_satis()
	_pazarlik()
	_kilitlenmez()
	_sokmek_daha_kazancli()
	_kalite_ayari()
	print("BITTI hata=%d" % hata)
	quit(1 if hata > 0 else 0)


func denetle(kosul: bool, ne: String) -> void:
	print(("  tamam  " if kosul else "  HATA   ") + ne)
	if not kosul:
		hata += 1


func _isletme(tohum: int) -> Isletme:
	var i := Isletme.new(tohum)
	var k := i.yeni_arac()
	for kimlik: String in k.parcalar:
		k.parcalar[kimlik]["eksik"] = false
	i.para = 1000000
	i.satin_al(k, k.istenen)
	return i


func _veri_tutarli() -> void:
	var tamam := true
	for tur: String in Veri.araclar():
		var t: Dictionary = Veri.araclar()[tur]
		for kimlik: String in t["parcalar"]:
			tamam = tamam and Veri.parcalar().has(t["parcalar"][kimlik]["tur"]) and AracModeli.YERLESIM.has(kimlik)
			for o: String in t["parcalar"][kimlik]["once"]:
				tamam = tamam and t["parcalar"].has(o)
		for s: String in t["sivilar"]:
			tamam = tamam and Veri.sivilar().has(s) and AracModeli.SIVI_ISARET.has(s)
	denetle(tamam, "veri dosyalari birbiriyle ve modellerle uyumlu")
	# Bos ceviri: anahtar aynen geri donuyorsa metin eksiktir
	var eksik: Array[String] = []
	TranslationServer.set_locale("tr")
	for d: Dictionary in [Veri.parcalar(), Veri.sivilar(), Veri.araclar()]:
		for a: String in d:
			if TranslationServer.translate(d[a]["ad"]) == d[a]["ad"]:
				eksik.append(d[a]["ad"])
	denetle(eksik.is_empty(), "butun adlarin Turkcesi var %s" % [eksik])
	denetle(TranslationServer.translate("DUGME_AL").contains("%s"), "yer tutuculu metinler okunuyor")


func _sokum_sirasi() -> void:
	var i := _isletme(1)
	denetle(not i.parca_sok("motor", 100.0), "kaput dururken motor sokulmez")
	for k in ["kaput", "aku", "radyator"]:
		denetle(i.parca_sok(k, 100.0), k + " sokuldu")
	i.parca_sok("motor", 2.0)
	denetle(not i.arac.parcalar["motor"]["sokuldu"] and i.arac.parcalar["motor"]["ilerleme"] > 0.3, "yarim kalan is saklaniyor")
	denetle(i.parca_sok("motor", 100.0), "sira gelince motor sokuldu")
	denetle(i.raf.size() == 4, "rafta 4 parca")
	while i.rafta_yer_var():
		i.raf.append(i.raf[0])
	denetle(not i.parca_sok("bagaj", 100.0), "raf doluyken sokum durur")


func _presleme_ve_ceza() -> void:
	var i := _isletme(2)
	var tam := i.arac.kalan_kg()
	i.parca_sok("kaput", 100.0)
	denetle(is_equal_approx(i.arac.kalan_kg(), tam - 16.0), "sokulen parca balya agirligindan duser")
	i.sivi_bosalt("yag", 100.0)
	denetle(i.beklenen_ceza() == 4000, "iki dolu sivi icin 4000 ceza")
	var para := i.para
	var s := i.presle()
	denetle(i.para == para - 4000 and s["ceza"] == 4000 and i.arac == null and i.balyalar.size() == 1, "ceza kesildi, balya olustu")


func _satis() -> void:
	var i := _isletme(3)
	i.parca_sok("kaput", 100.0)
	i.sivi_bosalt("yakit", 100.0)
	for ad in i.arac.dolu_sivilar():
		i.sivi_bosalt(ad, 100.0)
	i.presle()
	var once := i.para
	var stok := i.stok_degeri()
	denetle(stok > 0 and i.parcalari_sat() + i.balyalari_sat() + i.sivilari_sat() == stok, "satis tutari stok degerine esit")
	denetle(i.para == once + stok and i.stok_degeri() == 0, "para eklendi, stok bosaldi")


func _pazarlik() -> void:
	var zar := RandomNumberGenerator.new()
	zar.seed = 4
	var sayac := {Pazarlik.Sonuc.KABUL: 0, Pazarlik.Sonuc.KARSI_TEKLIF: 0, Pazarlik.Sonuc.VAZGECTI: 0}
	var taban_korundu := true
	for n in 600:
		var p := Pazarlik.new(AracKaydi.uret("binek", zar))
		sayac[p.teklif_et(p.teklifler()[n % 3])] += 1
		taban_korundu = taban_korundu and p.guncel_fiyat >= p.arac.taban
	denetle(taban_korundu, "satici tabaninin altina inmez")
	denetle(sayac.values().min() > 30, "uc sonuc da goruluyor: %s" % [sayac.values()])


func _kilitlenmez() -> void:
	var i := Isletme.new(5)
	i.para = 0
	var tamam := true
	for n in 50:
		tamam = tamam and i.yeni_arac().istenen <= 0
	denetle(tamam, "parasiz ve stoksuz oyuncuya bedava arac gelir")


## Asama 1 dengesi: tam sokum, direkt preslemeden belirgin kazancli; ikisi de ortalamada kar etmeli.
func _sokmek_daha_kazancli() -> void:
	var direkt := 0.0
	var sokum := 0.0
	var n := 400
	for t in n:
		for yontem in 2:
			var i := Isletme.new(1000 + t)
			i.para = 100000
			var k := i.yeni_arac()
			i.satin_al(k, k.istenen)
			for ad in k.dolu_sivilar():
				i.sivi_bosalt(ad, 100.0)
			if yontem == 1:
				while not k.sokulebilirler().is_empty():
					i.parca_sok(k.sokulebilirler()[0], 100.0)
			i.presle()
			var kar := i.para + i.stok_degeri() - 100000
			if yontem == 0:
				direkt += kar
			else:
				sokum += kar
	print("  ortalama kar: direkt %d TL, tam sokum %d TL" % [direkt / n, sokum / n])
	denetle(direkt > 0 and sokum > direkt * 2.5, "sokmek direkt preslemekten en az 2.5 kat kazancli")


func _kalite_ayari() -> void:
	var b := Basarim.new()
	root.add_child(b)
	b.degerlendir(24.0)
	b.degerlendir(33.0)
	b.degerlendir(50.0)
	denetle(b.kademe == 2, "yavas telefonda cozunurluk kademe kademe duser")
	var c := Basarim.new()
	root.add_child(c)
	c.degerlendir(30.0)
	c.degerlendir(30.0)
	denetle(c.kademe == 0, "dusurmek ise yaramiyorsa tam cozunurluge doner")

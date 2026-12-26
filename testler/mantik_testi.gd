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
	_piyasa()
	_hurdaya_ayirma()
	_yukseltmeler()
	_kapali_gelir()
	_kayit()
	_sokmek_daha_kazancli()
	_ilerleme_hizi()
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
	for m: String in Piyasa.metaller():
		if TranslationServer.translate(Piyasa.metaller()[m]["ad"]) == Piyasa.metaller()[m]["ad"]:
			eksik.append(Piyasa.metaller()[m]["ad"])
	var yuk_tamam := true
	for ad: String in Veri.yukseltmeler():
		var y: Dictionary = Veri.yukseltmeler()[ad]
		var adlar: Array = [y["ad"]]
		var onceki := -1
		for g: Array in y["goster"]:
			adlar.append(g[1])
		for s: Dictionary in y["seviyeler"]:
			adlar.append(s["ad"])
			yuk_tamam = yuk_tamam and int(s["bedel"]) > onceki
			onceki = int(s["bedel"])
			for g: Array in y["goster"]:
				yuk_tamam = yuk_tamam and s.has(g[0])
		for a: String in adlar:
			if TranslationServer.translate(a) == a:
				eksik.append(a)
		yuk_tamam = yuk_tamam and ResourceLoader.exists("res://ikonlar/%s.svg" % y["ikon"])
	denetle(yuk_tamam, "yukseltme verisi tam: bedeller artiyor, etkiler ve ikonlar var")
	for tur: String in Veri.parcalar():
		var kg := 0.0
		for m: String in Veri.parcalar()[tur]["metal"]:
			tamam = tamam and Piyasa.metaller().has(m)
			kg += float(Veri.parcalar()[tur]["metal"][m])
		tamam = tamam and kg <= float(Veri.parcalar()[tur]["kg"])
	denetle(tamam, "parcadan cikan metal parcanin agirligini asmiyor")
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
	i.parca_sok("radyator", 100.0)
	i.hurdaya_ayir(i.raf[1]["no"])
	i.sivi_bosalt("yakit", 100.0)
	for ad in i.arac.dolu_sivilar():
		i.sivi_bosalt(ad, 100.0)
	i.presle()
	var once := i.para
	var stok := i.stok_degeri()
	denetle(stok > 0 and i.sat(Isletme.KALEMLER) == stok, "satis tutari stok degerine esit")
	denetle(i.para == once + stok and i.stok_degeri() == 0, "para eklendi, stok bosaldi")
	# Kamyon yoldayken fiyat degisse de anlasilan fiyat gecerli
	var j := _isletme(3)
	j.presle()
	var f := j.piyasa.fiyatlar()
	var soz := j.kalem_degeri("balya", f)
	for n in 30:
		j.piyasa.ilerlet(40.0)
	denetle(j.kalem_degeri("balya") != soz and j.sat(["balya"] as Array[String], f) == soz, "anlasilan fiyattan odenir")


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


func _piyasa() -> void:
	var p := Piyasa.new(6)
	var haberler := [0]
	p.haber.connect(func(_m: String, _y: bool) -> void: haberler[0] += 1)
	var en_az := {}
	var en_cok := {}
	var toplam := {}
	var n := 5000
	for t in n:
		p.ilerlet(float(Piyasa.ayar()["adim_sn"]))
		for m: String in Piyasa.metaller():
			en_az[m] = minf(en_az.get(m, 9.0), p.oran(m))
			en_cok[m] = maxf(en_cok.get(m, 0.0), p.oran(m))
			toplam[m] = toplam.get(m, 0.0) + p.oran(m) / n
	print("  piyasa en az %s\n  en cok %s\n  ortalama %s  haber %d" % [en_az, en_cok, toplam, haberler[0]])
	var tamam := true
	for m: String in Piyasa.metaller():
		tamam = tamam and en_az[m] >= 0.65 and en_cok[m] <= 1.5 and en_cok[m] - en_az[m] > 0.35 and absf(toplam[m] - 1.0) < 0.06
	denetle(tamam, "fiyatlar sinir icinde dalgalaniyor, uzun vadede ortalamaya donuyor")
	denetle(haberler[0] > 100 and p.durum["demir"]["gecmis"].size() == 24, "haber dalgalari ve grafik gecmisi var")
	var a := Piyasa.new(3)
	var b := Piyasa.new(3)
	for t in 10:
		a.ilerlet(40.0)
	b.ilerlet(400.0)
	denetle(is_equal_approx(a.fiyat("bakir"), b.fiyat("bakir")), "kare hizi fiyati etkilemiyor")


func _hurdaya_ayirma() -> void:
	var i := _isletme(8)
	i.arac.parcalar["tesisat"]["durum"] = 0.4
	for k in ["on_tampon", "kapi_on_sol", "koltuklar", "tesisat"]:
		denetle(i.parca_sok(k, 100.0), k + " sokuldu")
	denetle(not i.hurdaya_ayir(i.raf[0]["no"]) and i.hurda_degeri("on_tampon") == 0, "metalsiz parca ayrilmaz")
	var no: int = i.raf[3]["no"]
	denetle(no in i.ayirmasi_karli(), "yipranmis kablo hurda olarak daha degerli")
	denetle(i.hurdaya_ayir(no) and is_equal_approx(i.metaller["bakir"], 4.2) and i.raf.size() == 3, "kablodan 4,2 kg bakir cikti")
	denetle(not i.hurdaya_ayir(no), "ayni parca iki kez ayrilmaz")
	i.metaller["bakir"] = i.kasa_kapasitesi("bakir")
	denetle(i.dolu_kasa("on_kapi") == "bakir" and not i.hurdaya_ayir(i.raf[1]["no"]) and i.raf.size() == 3, "kasa doluyken ayirma durur")


func _yukseltmeler() -> void:
	var i := _isletme(9)
	var sure := i.sokum_suresi("teker")
	i.para = 9999
	denetle(not i.yukselt("aletler") and i.seviyeler["aletler"] == 0, "para yetmezse yukselmez")
	i.para = 38000
	denetle(i.yukselt("aletler") and i.para == 28000 and i.yukselt("lift") and i.para == 0, "bedel dusuldu")
	denetle(is_equal_approx(i.sokum_suresi("teker"), sure / 1.35 / 1.4), "alet ve lift hizlari birlikte isliyor")
	denetle(i.arac.deger_carpani > 1.0, "lift sokulen parcanin degerini artiriyor")
	i.para = 10000000
	for ad: String in i.seviyeler:
		while i.yukselt(ad):
			pass
	denetle(i.yukseltme_bedeli("pres") == -1 and i.alinabilir_yukseltme_sayisi() == 0, "son seviyede durur")
	denetle(i.raf_kapasitesi() == 48 and i.balya_kapasitesi() == 18, "alanlar buyudu")
	i.sivi_bosalt("yag", 100.0)
	denetle(i.arac.dolu_sivilar().is_empty(), "emis istasyonu butun sivilari birden cekti")


func _kapali_gelir() -> void:
	var i := Isletme.new(1)
	denetle(i.kapali_gelir(200) == 0 and i.kapali_gelir(-5000) == 0, "kisa ara ve geri alinan saat gelir vermez")
	denetle(i.kapali_gelir(3600 * 2) == 1000 and i.kapali_gelir(3600 * 100) == 4000, "gelir en fazla 8 saat birikir")


func _kayit() -> void:
	var k := Kayit.new("birim_testi")
	k.sil()
	denetle(k.oku().is_empty() and k.kaynak == Kayit.Kaynak.YOK, "kayit yoksa yeni oyun")
	var i := _isletme(12)
	i.piyasa.ilerlet(1000.0)
	i.yukselt("raf")
	for p in ["kaput", "radyator", "bagaj"]:
		i.parca_sok(p, 100.0)
	i.parca_sok("kapi_on_sag", 1.0)
	i.hurdaya_ayir(i.raf[1]["no"])
	i.sivi_bosalt("yag", 100.0)
	denetle(k.yaz({"isletme": i.sozluge()}), "kayit yazildi")
	var j := Isletme.new(99)
	j.yukle(k.oku()["isletme"])
	denetle(k.kaynak == Kayit.Kaynak.ANA and JSON.stringify(_yuvarla(j.sozluge())) == JSON.stringify(_yuvarla(i.sozluge())), "okunan oyun kaydedilenle ayni")
	denetle(j.raf[0]["no"] is int and j.para is int and j.arac.parcalar["kapi_on_sag"]["ilerleme"] > 0.3, "turler ve yarim kalan is korunuyor")
	i.piyasa.ilerlet(400.0)
	j.piyasa.ilerlet(400.0)
	denetle(i.yeni_arac().istenen == j.yeni_arac().istenen and is_equal_approx(i.piyasa.fiyat("bakir"), j.piyasa.fiyat("bakir")), "zar ve piyasa kaldigi yerden suruyor")
	# Ana dosya bozulursa bir onceki kayda donulur
	var once := j.para
	k.oturum_yedegi()
	i.gelir_ekle(5000)
	k.yaz({"isletme": i.sozluge()})
	var yol := "user://birim_testi.json"
	var ham := FileAccess.get_file_as_string(yol)
	_dosyaya(yol, ham.left(ham.length() / 2))
	denetle(int(k.oku()["isletme"]["para"]) == once and k.kaynak == Kayit.Kaynak.YEDEK, "yarim yazilmis kayit atlandi, yedek acildi")
	_dosyaya(yol, ham.replace('"para":', '"para":9'))
	denetle(int(k.oku()["isletme"]["para"]) == once, "elle degistirilmis kayit ozetten yakalandi")
	k.yaz({"isletme": i.sozluge()})
	denetle(int(k.oku()["isletme"]["para"]) == i.para and k.kaynak == Kayit.Kaynak.ANA, "bozuk dosyanin ustune saglam kayit yazildi")
	_dosyaya(yol, "x")
	_dosyaya(yol + ".yedek1", "")
	denetle(int(k.oku()["isletme"]["para"]) == once, "iki dosya bozuksa oturum basi yedegi acilir")
	_dosyaya(yol + ".yedek2", "HURDA1")
	denetle(k.oku().is_empty() and k.kaynak == Kayit.Kaynak.BOZUK, "hepsi bozuksa oyun cokmeden yeni baslar")
	k.sil()
	denetle(not FileAccess.file_exists(yol), "kayit silindi")
	# Eski surum kaydi: yeni parca ve alanlar eksik olabilir
	var eski := i.sozluge()
	eski["arac"]["parcalar"].erase("tesisat")
	eski.erase("metaller")
	eski["seviyeler"] = {"pres": 99, "yok_boyle": 3}
	var e := Isletme.new(1)
	e.yukle(eski)
	denetle(e.arac.parcalar["tesisat"]["eksik"] and e.seviyeler["pres"] == 3 and not e.seviyeler.has("yok_boyle"), "eksik alanli eski kayit acilir")


## Metne cevrilen ondalik sayilarin son basamagi oynayabilir; karsilastirmadan once kirpilir.
func _yuvarla(v: Variant) -> Variant:
	if v is float:
		return snappedf(v, 0.000001)
	if v is Array:
		return (v as Array).map(_yuvarla)
	if v is Dictionary:
		var d := {}
		for a: Variant in v:
			d[a] = _yuvarla(v[a])
		return d
	return v


func _dosyaya(yol: String, metin: String) -> void:
	var d := FileAccess.open(yol, FileAccess.WRITE)
	d.store_string(metin)
	d.close()


## Tam sokum, direkt preslemeden belirgin kazancli olmali; ikisi de ortalamada kar etmeli.
func _sokmek_daha_kazancli() -> void:
	var direkt := 0.0
	var sokum := 0.0
	var ayirarak := 0.0
	var n := 400
	for t in n:
		for yontem in 3:
			var i := Isletme.new(1000 + t)
			i.para = 100000
			var k := i.yeni_arac()
			i.satin_al(k, k.istenen)
			_isle(i, yontem > 0)
			if yontem == 2:
				for no in i.ayirmasi_karli():
					i.hurdaya_ayir(no)
			var kar := i.para + i.stok_degeri() - 100000
			match yontem:
				0:
					direkt += kar
				1:
					sokum += kar
				2:
					ayirarak += kar
	print("  ortalama kar: direkt %d TL, tam sokum %d TL, ayirarak %d TL" % [direkt / n, sokum / n, ayirarak / n])
	denetle(direkt > 0 and sokum > direkt * 2.5, "sokmek direkt preslemekten en az 2.5 kat kazancli")
	denetle(ayirarak > sokum * 1.03, "dogru parcayi hurdaya ayirmak fark yaratiyor")


## Araci bastan sona isler; oyuncunun harcayacagi yaklasik sureyi doner (saniye).
func _isle(i: Isletme, sok: bool) -> float:
	# Gelis, pazarlik, indirme, vagonetin gidisi, balyanin cikisi
	var sure := 26.0
	for ad in i.arac.dolu_sivilar():
		if not i.arac.sivilar[ad]["bosaldi"]:
			sure += 1.6 / i.etki("sivi", "sivi_hizi") / i.etki("lift", "alt_hizi") + 1.3
			i.sivi_bosalt(ad, 100.0)
	while sok and not i.arac.sokulebilirler().is_empty():
		var kimlik := i.arac.sokulebilirler()[0]
		sure += i.sokum_suresi(i.arac.parcalar[kimlik]["tur"]) + 1.3
		i.parca_sok(kimlik, 100.0)
	i.presle()
	return sure + float(Veri.ekonomi()["pres"]["basma_suresi_sn"]) / i.etki("pres", "pres_hizi")


## Kaba tempo: parasi yettikce en ucuz yukseltmeyi alan oyuncu ne kadar surede nereye gelir.
func _ilerleme_hizi() -> void:
	var ilk := 0.0
	var son := 0.0
	var tekrar := 12
	for t in tekrar:
		var i := Isletme.new(500 + t)
		var sure := 0.0
		var ilk_alindi := false
		var satir := ""
		while i.alinabilir_yukseltme_sayisi() > 0 or i.seviyeler.keys().any(func(a: String) -> bool: return i.yukseltme_bedeli(a) >= 0):
			var k := i.yeni_arac()
			i.satin_al(k, k.istenen)
			if i.arac == null:
				i.sat(Isletme.KALEMLER)
				continue
			sure += _isle(i, true)
			i.piyasa.ilerlet(sure)
			for no in i.ayirmasi_karli():
				i.hurdaya_ayir(no)
			i.sat(Isletme.KALEMLER)
			sure += 8.0
			while true:
				var secilen := ""
				for ad: String in i.seviyeler:
					# Bir sonraki araci alacak para kalsin
					if i.yukseltme_bedeli(ad) >= 0 and i.para - i.yukseltme_bedeli(ad) >= 11500 and (secilen == "" or i.yukseltme_bedeli(ad) < i.yukseltme_bedeli(secilen)):
						secilen = ad
				if secilen == "":
					break
				i.yukselt(secilen)
				satir += " %s%d@%d" % [secilen, i.seviyeler[secilen] + 1, sure / 60.0]
				if not ilk_alindi:
					ilk_alindi = true
					ilk += sure / 60.0 / tekrar
			if i.istatistik["arac"] > 400:
				break
		son += sure / 60.0 / tekrar
		if t == 0:
			print("  ornek oyuncu (dakika):%s  arac=%d" % [satir, i.istatistik["arac"]])
	print("  ilk yukseltme %.1f dk, hepsi %.0f dk aktif oyun" % [ilk, son])
	denetle(ilk < 5.0, "ilk yukseltme ilk oturumda alinabiliyor")
	denetle(son > 90.0 and son < 260.0, "butun Asama 2 yukseltmeleri 1,5-4,5 saat aktif oyuna yayiliyor")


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

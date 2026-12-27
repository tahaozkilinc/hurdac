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
	_ilan_ve_sefer()
	_gormeden_alma()
	_klasik_restore()
	_arac_dengesi()
	_isciler()
	_shredder_hatti()
	_firin_ve_sube()
	_gorev_ve_basari()
	_siparis()
	_ihale()
	_sehir_ve_album()
	_eski_kayit()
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
			tamam = tamam and Veri.parcalar().has(t["parcalar"][kimlik]["tur"]) and AracTurleri.model(tur).YERLESIM.has(kimlik)
			for o: String in t["parcalar"][kimlik]["once"]:
				tamam = tamam and t["parcalar"].has(o)
		# Oyuncu her parcaya ulasabilmeli: sira kendi icinde donmemeli
		var k := AracKaydi.uret(tur, RandomNumberGenerator.new())
		for n in 40:
			for kimlik in k.sokulebilirler():
				k.parcalar[kimlik]["sokuldu"] = true
		tamam = tamam and k.kalan_parca_sayisi() == 0 and AracTurleri.model(tur).YERLESIM.size() == t["parcalar"].size()
		for s: String in t["sivilar"]:
			tamam = tamam and Veri.sivilar().has(s) and AracTurleri.model(tur).SIVI_ISARET.has(s) and AracTurleri.model(tur).SIVI_YERI.has(s)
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
		if y.has("aciklama"):
			adlar.append(y["aciklama"])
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
	for c: Dictionary in Veri.ilanlar()["gormeden"]["siniflar"] + Veri.ilanlar()["gormeden"]["sonuclar"]:
		if TranslationServer.translate(c["ad"]) == c["ad"]:
			eksik.append(c["ad"])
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
	i.para = i.yukseltme_bedeli("aletler") - 1
	denetle(not i.yukselt("aletler") and i.seviyeler["aletler"] == 0, "para yetmezse yukselmez")
	i.para = i.yukseltme_bedeli("aletler") + i.yukseltme_bedeli("lift")
	var lift_bedeli := i.yukseltme_bedeli("lift")
	denetle(i.yukselt("aletler") and i.para == lift_bedeli and i.yukselt("lift") and i.para == 0, "bedel dusuldu")
	denetle(is_equal_approx(i.sokum_suresi("teker"), sure / 1.35 / 1.4), "alet ve lift hizlari birlikte isliyor")
	denetle(i.arac.deger_carpani > 1.0, "lift sokulen parcanin degerini artiriyor")
	i.para = 1000000000
	for ad: String in i.seviyeler:
		while i.yukselt(ad):
			pass
	denetle(i.yukseltme_bedeli("pres") == -1 and i.alinabilir_yukseltme_sayisi() == 0, "son seviyede durur")
	denetle(i.raf_kapasitesi() == 48 and i.balya_kapasitesi() == 18, "alanlar buyudu")
	i.sivi_bosalt("yag", 100.0)
	denetle(i.arac.dolu_sivilar().is_empty(), "emis istasyonu butun sivilari birden cekti")


func _ilan_ve_sefer() -> void:
	var i := Isletme.new(21)
	var l := i.ilanlar
	var hep_dolu := true
	var hep_uygun := true
	var turler := {}
	for n in 400:
		i.zaman_ilerlet(20.0)
		var uygun := 0
		for x in l.liste:
			uygun += int(Ilanlar.alinabilir_mi(x, i.cekici_kapasitesi(), i.cekici_vinci()))
			turler[x["arac"].tur] = true
			hep_dolu = hep_dolu and x["arac"].kalan_kg() <= x["kg"] + 0.01
		hep_dolu = hep_dolu and l.liste.size() >= 2 and l.liste.size() <= 4
		hep_uygun = hep_uygun and uygun >= 1
	denetle(hep_dolu and hep_uygun, "ilan listesi hep dolu, eldeki cekiciye hep is var, agirlik siniri dogru")
	denetle(turler.size() >= 5, "ilanlarda cesit var: %s" % [turler.keys()])
	i.para = 10000000
	var agir := {}
	while agir.is_empty():
		i.zaman_ilerlet(50.0)
		for x in l.liste:
			if x["kg"] > i.cekici_kapasitesi():
				agir = x
	denetle(i.ilan_engeli(agir) == "kg" and not i.sefere_cik(agir["no"]), "kapasitesi yetmeyen cekici agir ise gidemez")
	while i.yukselt("cekici"):
		pass
	denetle(l.liste.any(func(x: Dictionary) -> bool: return x["kg"] > 1300.0), "cekici guclenince buyuk ilan gelir")
	var secilen: Dictionary = l.liste.filter(func(x: Dictionary) -> bool: return i.ilan_engeli(x) == "")[0]
	var para := i.para
	var bedel := i.ilan_bedeli(secilen)
	var sure := i.sefer_suresi(secilen)
	denetle(bedel > secilen["fiyat"] and i.sefere_cik(secilen["no"]) and i.para == para - bedel, "fiyat ve yakit odendi, cekici yola cikti")
	denetle(l.bul(secilen["no"]).is_empty() and i.ilan_engeli(l.liste[0]) in ["yolda", "vinc", "kg"], "cekici yoldayken ikinci is alinmaz")
	i.zaman_ilerlet(sure - 1.0)
	denetle(l.yolda_mi() and i.yuku_indir().is_empty(), "sure dolmadan yuk inmez")
	# Kapatip acinca sefer kaldigi yerden, gecen sure kadar ilerler
	var j := Isletme.new(5)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.ilanlar.yolda_mi() and j.ilanlar.sefer["arac"].tur == secilen["arac"].tur and j.ilanlar.liste.size() == l.liste.size(), "sefer ve ilanlar kayittan acildi")
	j.zaman_ilerlet(3600.0)
	denetle(j.ilanlar.yuk_hazir_mi() and not j.yuku_indir().is_empty() and j.arac.tur == secilen["arac"].tur and j.ilanlar.sefer.is_empty(), "donen cekici araci indirdi")
	var ornek := l.liste[0]
	var yavas := i.sefer_suresi(ornek)
	while i.yukselt("cekici_motor") or i.yukselt("cekici_vinc"):
		pass
	denetle(i.sefer_suresi(ornek) < yavas * 0.5, "motor ve vinc seferi kisaltiyor")
	# 0.2.0 kaydinda ilan ve cekici yoktu
	var eski := Isletme.new(3).sozluge()
	eski.erase("ilanlar")
	for ad in ["cekici", "cekici_motor", "cekici_vinc"]:
		eski["seviyeler"].erase(ad)
	j.yukle(JSON.parse_string(JSON.stringify(eski)))
	denetle(j.seviyeler["cekici"] == 0 and j.ilanlar.liste.size() == 4 and j.ilanlar.sefer.is_empty(), "0.2.0 kaydi acilir, ilanlar gelir")
	# Kapiya gelenler
	var gelen := {}
	i.istatistik["arac"] = 5
	for n in 500:
		var t := i.gelen_tur()
		gelen[t] = gelen.get(t, 0) + 1
	denetle(gelen.size() == 3 and gelen["binek"] > gelen["taksi"] and gelen["taksi"] > gelen["minibus"], "kapiya gelenler: %s" % [gelen])


## Direkt presleme ve tam sokum kari (yakit haric), piyasa ortalamadayken.
func _kar(k: AracKaydi, fiyat: int) -> Array:
	var direkt := k.kalan_kg() * 12.0 - fiyat
	var tam := k.kalan_parca_degeri() - fiyat + float(k.tanim()["govde_kg"]) * k.govde_carpani * 12.0
	return [direkt, tam]


func _arac_dengesi() -> void:
	var zar := RandomNumberGenerator.new()
	zar.seed = 77
	var onceki := 0.0
	var artan := true
	var presten_iyi := true
	for tur: String in Veri.araclar():
		var d := 0.0
		var t := 0.0
		for n in 400:
			var k := AracKaydi.uret(tur, zar)
			var kar := _kar(k, k.istenen)
			d += kar[0] / 400.0
			t += kar[1] / 400.0
		print("  %s: agirlik %d kg, direkt %d TL, tam sokum %d TL" % [tur, AracKaydi.tur_agirligi(tur), d, t])
		if tur != "klasik":
			artan = artan and t > onceki * 0.93
			presten_iyi = presten_iyi and d > -500.0 and t > d * 2.5
			onceki = t
	denetle(artan, "buyuk arac daha cok kazandiriyor")
	denetle(presten_iyi, "her aracta sokmek presten kazancli, pres zarar ettirmiyor")


## Gormeden alinan arac ortalamada kotu degil ama sonucu cok oynak olmali.
func _gormeden_alma() -> void:
	var i := Isletme.new(31)
	i.para = 100000000
	while i.yukselt("cekici") or i.yukselt("cekici_vinc"):
		pass
	var kar := {}
	var n := {}
	var toplam := 0.0
	var gorulen := 0.0
	var gorulen_n := 0
	for t in 6000:
		i.zaman_ilerlet(60.0)
		for x in i.ilanlar.liste:
			var k: AracKaydi = x["arac"]
			var y: float = _kar(k, x["fiyat"])[1] / float(k.istenen)
			if k.tur == "klasik":
				y = (k.restore_satisi() - k.restore_bedeli() - x["fiyat"]) / float(k.istenen)
			if x["sinif"] == "":
				gorulen += y
				gorulen_n += 1
				continue
			kar[x["sonuc"]] = kar.get(x["sonuc"], 0.0) + y
			n[x["sonuc"]] = n.get(x["sonuc"], 0) + 1
			toplam += y
	var adet: int = n.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
	for s: String in kar:
		kar[s] = snappedf(kar[s] / n[s], 0.01)
	print("  gormeden kar/arac degeri: %s ortalama %.2f, gorerek %.2f" % [kar, toplam / adet, gorulen / gorulen_n])
	denetle(kar["SONUC_CURUK"] < 0.45 and kar["SONUC_HAZINE"] > kar["SONUC_CURUK"] * 3.0, "gormeden alimda sonuc cok degisken")
	denetle(toplam / adet > gorulen / gorulen_n * 0.95 and toplam / adet < gorulen / gorulen_n * 1.4, "risk ortalamada biraz odullendiriliyor")


func _klasik_restore() -> void:
	var zar := RandomNumberGenerator.new()
	zar.seed = 8
	var fark := 0.0
	for n in 200:
		var k := AracKaydi.uret("klasik", zar)
		fark += (k.restore_satisi() - k.restore_bedeli() - maxi(0, k.kalan_parca_degeri() + 9000)) / 200.0
	print("  klasik: restore, parcalamaktan ortalama %d TL fazla" % fark)
	denetle(fark > 40000, "restore etmek parcalamaktan kazancli")
	var i := Isletme.new(2)
	i.para = 1000000
	i.satin_al(i.yeni_arac("klasik"), 1000)
	denetle(i.arac.restore_edilebilir_mi() and not i.beklenen_ceza() == 0, "el surulmemis klasik restore edilebilir")
	var j := Isletme.new(2)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	j.parca_sok(j.arac.sokulebilirler()[0], 100.0)
	denetle(not j.arac.restore_edilebilir_mi() and not j.restore_basla(), "parcasi sokulen klasik restore edilemez")
	var bedel := i.arac.restore_bedeli()
	var satis := i.arac.restore_satisi()
	var para := i.para
	denetle(i.restore_basla() and i.para == para - bedel and i.restore_ilerlet(3.0) == -1, "restorasyon basladi")
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.arac.restore > 0.2 and j.restore_ilerlet(100.0) == satis and j.arac == null and j.para == para - bedel + satis, "yarim restorasyon kayittan surdu, koleksiyoncu odedi")
	i.arac = null
	i.satin_al(i.yeni_arac("taksi"), 100)
	denetle(not i.arac.restore_edilebilir_mi(), "taksi restore edilmez")


func _isciler() -> void:
	var i := Isletme.new(4)
	i.para = 100000000
	i.satin_al(i.yeni_arac("binek"), 100)
	denetle(i.isci_isi() == "" and not i.presci_gondersin_mi() and i.satilacaklar().is_empty(), "isci yokken kimse kendiliginden calismaz")
	i.yukselt("isci_sokum")
	denetle(i.arac.sivilar.has(i.isci_isi()) and i.isci_isi("yakit") != "yakit", "sokumcu once sivilari bosaltir, oyuncunun isine karismaz")
	var n := 0
	var pay_dogru := true
	while i.isci_isi() != "" and n < 100:
		n += 1
		var ne := i.isci_isi()
		var deger := i.arac.parca_degeri(ne) if i.arac.parcalar.has(ne) else 0
		var oldu := i.isci_calis(ne, 1000.0)
		pay_dogru = pay_dogru and oldu and (deger == 0 or i.raf[-1]["deger"] == int(snappedf(deger * 0.85, 10)))
	denetle(pay_dogru and i.arac.kalan_parca_sayisi() == 0 and i.arac.dolu_sivilar().is_empty(), "sokumcu araci bastan sona soker, payi kesilir")
	denetle(not i.presci_gondersin_mi() and i.yukselt("isci_pres") and i.presci_gondersin_mi(), "presci bosalan araci gonderir")
	i.presle()
	i.satin_al(i.yeni_arac("klasik"), 100)
	denetle(i.isci_isi() == "" and not i.presci_gondersin_mi(), "isciler klasik araca el surmez")
	i.yukselt("isci_satis")
	denetle(i.satilacaklar().is_empty(), "yer varken satisci beklemede")
	while i.rafta_yer_var():
		i.raf.append(i.raf[0].duplicate())
	i.metaller["bakir"] = i.kasa_kapasitesi("bakir")
	denetle(i.satilacaklar() == (["parca", "bakir"] as Array[String]), "satisci yalniz dolan stoklari satar")
	var once := i.kalem_degeri("parca")
	i.yukselt("isci_satis")
	denetle(i.kalem_degeri("parca") > once, "usta satisci parcayi daha pahali satar")
	denetle(i.kapali_gelir(3600.0) > 500 + 2500, "isciler kapaliyken de kazandirir")


func _shredder_hatti() -> void:
	var i := Isletme.new(4)
	i.para = 100000000
	denetle(not i.yukselt("ayirici") and not i.yukselt("kepce") and i.eksik_gerek("kepce") == "shredder", "shredder olmadan hattin digerleri alinamaz")
	var b := {"kg": 800.0, "carpan": 1.0, "renk": "ffffff", "tohum": 1}
	i.balyalar.append(b.duplicate())
	i.zaman_ilerlet(500.0)
	denetle(i.balyalar.size() == 1 and i.hat_durumu() == "", "hat yokken balya yerinde durur")
	i.yukselt("shredder")
	for n in 3:
		i.yukselt("kasa")
	i.hat_beklet = true
	i.zaman_ilerlet(5.0)
	denetle(i.balyalar.size() == 1, "balya yerine oturmadan kepce almaz")
	i.hat_beklet = false
	i.zaman_ilerlet(7.0)
	denetle(i.hat_durumu() == "besleme" and i.balyalar.is_empty() and is_equal_approx(i.hat["besleme"], 0.5), "kepce balyayi tasiyor")
	i.zaman_ilerlet(7.0 + 25.0)
	denetle(i.hat_durumu() == "parcalama" and is_equal_approx(i.hat["kalan"], 400.0) and is_equal_approx(i.metaller["demir"], 400.0 * 0.80 * 0.76), "yarisi parcalandi, metaller ayrildi")
	var j := Isletme.new(9)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.hat_durumu() == "parcalama" and is_equal_approx(j.hat["kalan"], 400.0), "hat kayittan kaldigi yerden acildi")
	i.zaman_ilerlet(1000.0)
	denetle(i.hat_durumu() == "bekliyor" and i.istatistik["parcalanan"] == 1 and is_equal_approx(i.metaller["bakir"], 800.0 * 0.015 * 0.76), "balya bitti")
	# Kasa dolunca durur, bosalinca surer
	i.metaller["bakir"] = i.kasa_kapasitesi("bakir") - 1.0
	i.balyalar.append(b.duplicate())
	i.balyalar.append(b.duplicate())
	i.zaman_ilerlet(3600.0)
	denetle(i.hat_durumu() == "dolu:bakir" and i.balyalar.size() == 1 and i.metaller["bakir"] <= i.kasa_kapasitesi("bakir"), "kasa dolunca hat bekler")
	i.sat(["bakir"] as Array[String])
	i.hat["acik"] = false
	i.zaman_ilerlet(3600.0)
	denetle(i.hat_durumu() == "kapali" and i.balyalar.size() == 1, "durdurulan hat elindekini bitirir, yenisini almaz")
	print("  balyanin kilosu hatta %.1f TL, satilsa %.1f TL" % [i.hat_kg_degeri(), 12.0 * i.etki("pres", "balya_carpani")])
	var az := 0.0
	for m: String in Veri.ekonomi()["govde_bilesimi"]:
		az += float(Veri.ekonomi()["govde_bilesimi"][m]) * float(Piyasa.metaller()[m]["tl_kg"])
	denetle(az * 0.76 > 12.0 * 1.2 and az > 12.0 * 1.2 * 1.35, "parcalamak balyayi satmaktan karli")
	var eski := i.sozluge()
	eski.erase("hat")
	for ad in ["shredder", "ayirici", "kepce", "isci_sokum", "isci_pres", "isci_satis"]:
		eski["seviyeler"].erase(ad)
	j.yukle(JSON.parse_string(JSON.stringify(eski)))
	denetle(not j.hat_var() and j.hat["balya"].is_empty() and j.seviyeler["isci_pres"] == 0, "0.3.0 kaydi acilir")


func _firin_ve_sube() -> void:
	var i := Isletme.new(4)
	i.para = 1000000000
	denetle(not i.yukselt("firin") and i.firin_durumu() == "", "firin shredderdan once alinamaz")
	for ad: String in ["shredder", "kasa", "kasa", "firin", "sube"]:
		i.yukselt(ad)
	i.metaller["demir"] = 250.0
	i.zaman_ilerlet(4.0)
	denetle(i.firin_durumu() == "eritme" and is_equal_approx(i.metaller["demir"], 150.0) and i.kulce_sayisi() == 0, "firin bir parti metal aldi")
	var j := Isletme.new(9)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.firin_durumu() == "eritme" and is_equal_approx(j.firin["kalan"], 6.0), "firin kayittan surer")
	i.zaman_ilerlet(100.0)
	denetle(i.kulceler["demir"] == 2 and i.firin_durumu() == "bekliyor" and is_equal_approx(i.metaller["demir"], 50.0), "iki kulce dokuldu, kalan parti olmaya yetmedi")
	denetle(i.kalem_degeri("kulce") > int(200.0 * i.piyasa.fiyat("demir") * 1.2), "kulce ham metalden pahali")
	i.metaller["bakir"] = i.kasa_kapasitesi("bakir")
	i.kulceler["demir"] = i.kulce_kapasitesi()
	i.zaman_ilerlet(60.0)
	denetle(i.firin_durumu() == "dolu" and i.metaller["bakir"] == i.kasa_kapasitesi("bakir"), "kulce yeri dolunca firin durur")
	i.sat(["kulce"] as Array[String])
	denetle(i.kulce_sayisi() == 0, "kulceler satildi")
	i.sube_kasa = 0.0
	i.zaman_ilerlet(3600.0)
	denetle(absf(i.sube_kasa - i.etki("sube", "sube_saat")) < 1.0, "sube saatlik kazancini biriktirir")
	i.zaman_ilerlet(3600.0 * 50.0)
	denetle(is_equal_approx(i.sube_kasa, i.sube_siniri()), "sube en fazla 8 saat biriktirir")
	var para := i.para
	denetle(i.sube_topla() == i.para - para and i.para > para and i.sube_kasa == 0.0, "sube kasasi toplandi")


func _gorev_ve_basari() -> void:
	var i := Isletme.new(4)
	denetle(i.gorevler.gunu_ver(100, i) and i.gorevler.liste.size() == 3, "her gun uc gorev")
	var adlar := i.gorevler.liste.map(func(g: Dictionary) -> String: return g["kimlik"])
	denetle(adlar[0] != adlar[1] and adlar[1] != adlar[2] and adlar[0] != adlar[2] and not adlar.has("kulce") and not adlar.has("ihale"), "gorevler farkli ve yapilabilir")
	denetle(not i.gorevler.gunu_ver(100, i) and not i.gorevler.gunu_ver(90, i), "saati geri almak gorevleri yenilemez")
	denetle(i.gorevler.odul_al(0, i) == 0, "bitmeyen gorevin odulu alinmaz")
	for g in i.gorevler.liste:
		i.istatistik[Veri.gorevler()["gunluk"][g["kimlik"]]["stat"]] += 100
	var para := i.para
	var t := 0
	for n in 3:
		t += i.gorevler.odul_al(n, i)
	denetle(t > 0 and i.para == para + t and i.gorevler.odul_al(0, i) == 0, "odul bir kez alinir")
	denetle(i.gorevler.hepsini_al(i) > 0 and i.gorevler.hepsini_al(i) == 0, "ucu bitince ek odul")
	i.istatistik["arac"] = 60
	denetle(i.gorevler.basari_al("arac", i) == 5000 and i.gorevler.basari_al("arac", i) == 25000 and i.gorevler.basari_al("arac", i) == 0, "basari kademe kademe")
	var j := Isletme.new(9)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.gorevler.liste.size() == 3 and j.gorevler.hepsi_alindi and j.gorevler.kademeler["arac"] == 2 and not j.gorevler.gunu_ver(100, j), "gorevler kayittan acildi")
	denetle(j.gorevler.gunu_ver(101, j) and not j.gorevler.hepsi_alindi, "ertesi gun yenilenir")
	var tamam := true
	for grup: String in ["gunluk", "basarilar"]:
		for k: String in Veri.gorevler()[grup]:
			var g: Dictionary = Veri.gorevler()[grup][k]
			tamam = tamam and TranslationServer.translate(g["ad"]) != g["ad"] and i.istatistik.has(g["stat"]) and ResourceLoader.exists("res://ikonlar/%s.svg" % g["ikon"])
	for a: String in Veri.gorevler()["album"]["araclar"].values() + Veri.gorevler()["sehir"]["adlar"] + Veri.gorevler()["ihale"]["rakipler"]:
		tamam = tamam and TranslationServer.translate(a) != a
	denetle(tamam, "gorev verisi tam: metin, ikon, istatistik")
	var renkler: Array = Veri.araclar()["klasik"]["renkler"].map(func(r: String) -> String: return r.trim_prefix("#"))
	denetle(renkler.size() == Veri.gorevler()["album"]["araclar"].size() and renkler.all(func(r: String) -> bool: return Veri.gorevler()["album"]["araclar"].has(r)), "albumdeki her klasik oyunda cikar")


func _siparis() -> void:
	var i := Isletme.new(4)
	i.zaman_ilerlet(1000.0)
	denetle(i.siparisler.liste.is_empty(), "yeni oyuncuya hemen siparis gelmez")
	i.istatistik["arac"] = 5
	for n in 6:
		i.zaman_ilerlet(100.0)
	denetle(i.siparisler.liste.size() >= 1 and i.siparisler.liste.size() <= 2, "siparis geldi")
	i.siparisler.liste.clear()
	i.siparisler.liste.append({"no": 7, "tip": "parca", "tur": "teker", "adet": 3.0, "verilen": 0.0, "kalan": 500.0, "toplam": 500.0, "carpan": 1.5, "birim": 200.0, "prim": 400})
	var k := i.yeni_arac("binek")
	for kimlik: String in k.parcalar:
		k.parcalar[kimlik]["eksik"] = false
	i.para = 100000
	i.satin_al(k, 100)
	var tekerler := k.parcalar.keys().filter(func(x: String) -> bool: return k.parcalar[x]["tur"] == "teker")
	i.parca_sok(tekerler[0], 1000.0)
	var deger: int = i.raf[0]["deger"]
	var s := i.siparise_ver(7)
	denetle(s["tutar"] == int(snappedf(deger * 1.5, 10)) and not s["bitti"] and i.raf.is_empty() and i.siparisler.liste[0]["verilen"] == 1.0, "tek parca teslim edilebilir")
	for n in [1, 2, 3]:
		i.parca_sok(tekerler[n], 1000.0)
	var j := Isletme.new(9)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.siparise_verilebilir(j.siparisler.bul(7)) == 2.0, "siparis kayittan acildi")
	s = i.siparise_ver(7)
	denetle(s["bitti"] and s["nolar"].size() == 2 and i.raf.size() == 1 and i.istatistik["siparis"] == 1 and i.siparisler.bul(7).is_empty(), "siparis tamamlandi, fazlasi rafta kaldi")
	i.siparisler.liste.append({"no": 8, "tip": "metal", "tur": "bakir", "adet": 10.0, "verilen": 0.0, "kalan": 50.0, "toplam": 500.0, "carpan": 1.3, "birim": 380.0, "prim": 0})
	i.metaller["bakir"] = 12.5
	denetle(i.siparise_ver(8)["tutar"] == 4940 and is_equal_approx(i.metaller["bakir"], 2.5), "metal siparisi")
	i.siparisler.liste.append({"no": 9, "tip": "metal", "tur": "bakir", "adet": 10.0, "verilen": 0.0, "kalan": 50.0, "toplam": 500.0, "carpan": 1.3, "birim": 380.0, "prim": 0})
	i.zaman_ilerlet(51.0)
	denetle(i.siparisler.bul(9).is_empty(), "suresi dolan siparis kalkar")


func _ihale() -> void:
	var kazanilan := 0
	var oran := 0.0
	for t in 30:
		var i := Isletme.new(700 + t)
		i.zaman_ilerlet(2000.0)
		if t == 0:
			denetle(i.ihale.asama == Ihale.Asama.YOK, "shredder yokken ihale acilmaz")
		i.para = 100000000
		i.yukselt("shredder")
		i.zaman_ilerlet(425.0)
		i.ihale.gir()
		var para := i.para
		var n := 0
		while i.ihale.asama == Ihale.Asama.CANLI and n < 2000:
			n += 1
			i.zaman_ilerlet(0.1)
			if i.ihale.asama == Ihale.Asama.CANLI and i.ihale.sonraki_teklif() <= i.ihale.deger * 0.6:
				i.ihale.teklif_ver(i)
		if not i.bekleyen.is_empty():
			kazanilan += 1
			var d := i.bekleyen.reduce(func(x: float, k: AracKaydi) -> float: return x + k.kalan_parca_degeri() + k.tanim()["govde_kg"] * 12.0, 0.0) as float
			oran += (para - i.para) / d
			if kazanilan == 1:
				var j := Isletme.new(9)
				j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
				var adet := j.bekleyen.size()
				denetle(adet >= 2 and j.bekleyeni_al() and j.arac != null and j.bekleyen.size() == adet - 1 and not j.bekleyeni_al(), "ihale araclari kayittan sirayla gelir")
		elif i.para != para:
			denetle(false, "kaybedilen ihalede para gitti")
	print("  ihale: 30 da %d kazanildi, odenen/deger %.2f" % [kazanilan, oran / maxi(1, kazanilan)])
	denetle(kazanilan >= 6 and kazanilan <= 27, "ihale ne bedava ne imkansiz")


func _sehir_ve_album() -> void:
	var i := Isletme.new(4)
	i.para = 1000000000
	denetle(not i.tasin(), "ikinci hurdalik olmadan tasinilmaz")
	i.yukselt("shredder")
	i.yukselt("sube")
	i.metaller["demir"] = 100.0
	var once := i.kalem_degeri("demir")
	var k := i.yeni_arac("klasik")
	i.satin_al(k, 100)
	i.restore_basla()
	i.restore_ilerlet(1000.0)
	denetle(i.album.size() == 1 and i.album_eksikleri().size() == 7 and i.kalem_degeri("demir") > once, "restore edilen klasik albume girer, satis primi verir")
	i.istatistik["arac"] = 40
	denetle(i.tasin() and i.sehir == 1 and i.album.size() == 1 and i.istatistik["arac"] == 40 and i.seviyeler.values().max() == 0 and i.para == 30000, "yeni sehirde hurdalik sifirlanir, album kalir")
	denetle(is_equal_approx(i.satis_carpani(), 1.21), "kalici satis primi")
	var j := Isletme.new(9)
	j.yukle(JSON.parse_string(JSON.stringify(i.sozluge())))
	denetle(j.sehir == 1 and j.album == i.album and is_equal_approx(j.satis_carpani(), 1.21), "sehir ve album kayittan acildi")


## 0.4.0 kaydinda gorev, siparis, ihale, firin ve sube yoktu.
func _eski_kayit() -> void:
	var i := _isletme(6)
	i.para = 777000
	var d := i.sozluge()
	for a: String in ["firin", "kulceler", "sube", "bekleyen", "gorevler", "siparisler", "ihale", "album", "sehir"]:
		denetle(d.erase(a), "kayitta var: " + a)
	for a: String in ["firin", "sube"]:
		d["seviyeler"].erase(a)
	for a: String in ["sivi", "ayrilan", "kulce", "siparis", "ihale", "pazarlik", "gorev"]:
		d["istatistik"].erase(a)
	var j := Isletme.new(9)
	j.yukle(JSON.parse_string(JSON.stringify(d)))
	denetle(j.para == 777000 and j.arac != null and j.sehir == 0 and j.seviyeler["firin"] == 0 and j.istatistik["arac"] == i.istatistik["arac"], "0.4.0 kaydi acilir")
	denetle(j.gorevler.gunu_ver(5, j) and j.gorevler.liste.size() == 3, "eski kayda gorevler gelir")


func _kapali_gelir() -> void:
	var i := Isletme.new(1)
	denetle(i.kapali_gelir(200) == 0 and i.kapali_gelir(-5000) == 0, "kisa ara ve geri alinan saat gelir vermez")
	denetle(i.kapali_gelir(3600 * 2) == int(2 * i.etki("toplama", "tl_saat")) and i.kapali_gelir(3600 * 100) == int(8 * i.etki("toplama", "tl_saat")), "gelir en fazla 8 saat birikir")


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


## Kaba tempo: parasi yettikce en ucuz yukseltmeyi alan, bos kaldikca cekicisini en karli ilana
## gonderen oyuncu ne kadar surede nereye gelir.
func _ilerleme_hizi() -> void:
	var ilk := 0.0
	var son := 0.0
	var tekrar := 8
	var turler := {}
	for t in tekrar:
		var i := Isletme.new(500 + t)
		var sure := 0.0
		var ilk_alindi := false
		var satir := ""
		while i.seviyeler.keys().any(func(a: String) -> bool: return i.yukseltme_bedeli(a) >= 0):
			var once := sure
			if i.ilanlar.yuk_hazir_mi():
				i.yuku_indir()
			else:
				var k := i.yeni_arac(i.gelen_tur())
				i.satin_al(k, k.istenen)
			if i.arac == null:
				i.sat(Isletme.KALEMLER)
				continue
			turler[i.arac.tur] = turler.get(i.arac.tur, 0) + 1
			if i.arac.restore_edilebilir_mi() and i.restore_basla():
				i.restore_ilerlet(1000.0)
				sure += 30.0
			else:
				# Sokumcu oyuncuyla ayni anda calisir
				sure += _isle(i, true) / (1.0 + i.etki("isci_sokum", "hiz"))
			for no in i.ayirmasi_karli():
				i.hurdaya_ayir(no)
			# Hat varsa balyalar satilmaz, parcalanir
			i.sat(Isletme.KALEMLER.filter(func(k: String) -> bool: return k != "balya" or not i.hat_var() or not i.balyaya_yer_var()))
			sure += 8.0
			i.piyasa.ilerlet(sure - once)
			i.zaman_ilerlet(sure - once)
			while true:
				var secilen := ""
				for ad: String in i.seviyeler:
					# Bir sonraki araci alacak para kalsin
					if i.yukseltme_bedeli(ad) >= 0 and i.eksik_gerek(ad) == "" and i.para - i.yukseltme_bedeli(ad) >= 11500 and (secilen == "" or i.yukseltme_bedeli(ad) < i.yukseltme_bedeli(secilen)):
						secilen = ad
				if secilen == "" or not i.yukselt(secilen):
					break
				satir += " %s%d@%d" % [secilen, i.seviyeler[secilen] + 1, sure / 60.0]
				if not ilk_alindi:
					ilk_alindi = true
					ilk += sure / 60.0 / tekrar
			if i.ilanlar.sefer.is_empty():
				var en := {}
				for x in i.ilanlar.liste:
					if i.ilan_engeli(x) == "" and i.para - i.ilan_bedeli(x) >= 11500 and (en.is_empty() or x["fiyat"] > en["fiyat"]):
						en = x
				if not en.is_empty():
					i.sefere_cik(en["no"])
			if i.istatistik["arac"] > 60:
				break
		son += sure / 60.0 / tekrar
		if t == 0:
			print("  ornek oyuncu (dakika):%s  arac=%d" % [satir, i.istatistik["arac"]])
	print("  ilk yukseltme %.1f dk, 60 arac %.0f dk, araclar %s" % [ilk, son, turler])
	denetle(ilk < 5.0, "ilk yukseltme ilk oturumda alinabiliyor")
	# 30 gune yayilma testler/benzetim.gd ile denetlenir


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

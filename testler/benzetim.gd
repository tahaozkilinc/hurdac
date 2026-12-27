extends SceneTree
## 30 gunluk denge benzetimi: gunde 3-4 kez 5-10 dakika oynayan oyuncu hangi gun neyi alir?
## godot --headless -s res://testler/benzetim.gd -- --oyuncu=8
## --ayarla: her yukseltmenin bedelini HEDEF gunune kadar biriken kazanctan hesaplayip yazar.

## Yukseltmenin alinmasi istenen an (gun, kesirli)
const HEDEF := [
	["aletler", 0.06], ["kasa", 0.22], ["raf", 0.45], ["toplama", 0.75], ["sivi", 1.2], ["cekici_motor", 1.7], ["aletler", 2.3], ["toplama", 2.9],
	["pres", 3.6], ["lift", 4.3], ["isci_sokum", 5.0], ["forklift", 5.6], ["isci_pres", 6.3], ["kasa", 7.0], ["raf", 7.6], ["sivi", 8.2], ["cekici", 8.9], ["isci_satis", 9.6],
	["cekici", 10.6], ["pres", 11.4], ["cekici_motor", 12.2], ["lift", 12.9], ["cekici_vinc", 13.6], ["isci_sokum", 14.3], ["aletler", 15.0], ["kasa", 15.7], ["toplama", 16.4],
	["shredder", 17.4], ["ayirici", 18.3], ["kepce", 19.1], ["forklift", 19.8], ["isci_pres", 20.5], ["cekici", 21.3], ["cekici_vinc", 22.0], ["shredder", 22.7], ["ayirici", 23.4],
	["firin", 24.3], ["pres", 25.0], ["cekici_motor", 25.7], ["sube", 26.6], ["isci_satis", 27.3], ["kepce", 27.9], ["shredder", 28.5], ["isci_sokum", 29.0], ["firin", 29.5], ["sube", 30.0],
]

const SONUC := {
	"lift": [1, 4, 10], "forklift": [1, 4, 10], "pres": [1, 3, 10], "isci_sokum": [1, 4, 10], "isci_pres": [1, 4, 11],
	"cekici": [2, 10, 17], "kasa": [2, 5, 17], "raf": [2, 5, 17],
	"shredder": [1, 17, 24], "ayirici": [1, 18, 25], "kepce": [1, 18, 25],
	"firin": [1, 24, 30], "sube": [1, 24, 31],
}


func _initialize() -> void:
	var oyuncu := 8
	if OS.get_cmdline_user_args().has("--ayarla"):
		_ayarla()
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--oyuncu="):
			oyuncu = int(a.trim_prefix("--oyuncu="))
	# {ad + seviye: [gunler]}
	var gunler := {}
	var para := {}
	var kaynak := {}
	var bas := Time.get_ticks_msec()
	var album := 0.0
	for t in oyuncu:
		var s := _oyna(900 + t, 40)
		for k: String in s["gunler"]:
			gunler.get_or_add(k, []).append(s["gunler"][k])
		for g: int in s["kazanc"]:
			para[g] = para.get(g, 0.0) + s["kazanc"][g] / oyuncu
		for k: String in s["kaynak"]:
			kaynak[k] = kaynak.get(k, 0.0) + s["kaynak"][k] / oyuncu
		album += s["album"] / float(oyuncu)
	var sirali := gunler.keys()
	sirali.sort_custom(func(a: String, b: String) -> bool: return _orta(gunler[a]) < _orta(gunler[b]))
	var satir := ""
	for k: String in sirali:
		satir += "  %s gun %.0f (%d-%d)%s\n" % [k.rpad(16), _orta(gunler[k]), gunler[k].min(), gunler[k].max(), "" if gunler[k].size() == oyuncu else "  yalniz %d oyuncu" % gunler[k].size()]
	print(satir)
	var p := ""
	for g in [1, 2, 3, 5, 7, 10, 14, 17, 21, 24, 28, 30, 35]:
		p += " g%d:%dk" % [g, para.get(g, 0.0) / 1000.0]
	print("  gunluk kazanc", p)
	print("  30 gunluk kaynaklar ", kaynak, "  album %.1f/8" % album)
	var hata := 0
	for ad: String in SONUC:
		var k := "%s%d" % [ad, SONUC[ad][0]]
		var g := _orta(gunler[k]) if gunler.has(k) and gunler[k].size() > oyuncu / 2 else 99.0
		if g < SONUC[ad][1] or g > SONUC[ad][2]:
			hata += 1
			print("  HATA   %s hedef gun %d-%d, cikan %.0f" % [k, SONUC[ad][1], SONUC[ad][2], g])
	print("BENZETIM BITTI hata=%d (%d ms)" % [hata, Time.get_ticks_msec() - bas])
	quit(1 if hata > 0 else 0)


## Hedef ani gelen yukseltmeyi elindeki paraya alan oyuncularin odedigi: bedelin kendisi.
func _ayarla() -> void:
	var odenen := []
	for h in HEDEF:
		odenen.append([])
	for tur in 5:
		_hedefte = 0
		_odenen.clear()
		_oyna(300 + tur, 33)
		for n in _odenen.size():
			odenen[n].append(_odenen[n])
	_hedefte = -1
	var yazi := FileAccess.get_file_as_string("res://veri/yukseltmeler.json")
	var sira := {}
	var onceki := 0.0
	for n in HEDEF.size():
		var ad: String = HEDEF[n][0]
		sira[ad] = int(sira.get(ad, 0)) + 1
		# Oyuncu bedeli tam denk getiremez, bekler; %8 pay birakilir
		var ort: float = 0.92 * odenen[n].reduce(func(t: float, x: float) -> float: return t + x, 0.0) / maxf(1.0, odenen[n].size())
		# Sira bozulmasin diye her bedel oncekinden buyuk olur
		var b := maxf(ort, onceki * 1.015)
		var basamak := pow(10.0, floorf(log(b) / log(10.0)) - 1.0) * 5.0
		b = ceilf(b / basamak) * basamak if b < 100000.0 else ceilf(b / (basamak * 0.2)) * basamak * 0.2
		onceki = b
		var kimlik: String = Isletme.seviye_listesi(ad)[sira[ad]]["ad"]
		var r := RegEx.create_from_string("(\"ad\": \"%s\", \"bedel\": )\\d+" % kimlik)
		yazi = r.sub(yazi, "${1}%d" % int(b))
		print("  %s %d: gun %.1f, %d TL" % [ad, sira[ad], HEDEF[n][1], int(b)])
	FileAccess.open("res://veri/yukseltmeler.json", FileAccess.WRITE).store_string(yazi)
	quit()


var _hedefte := -1
var _an := 0.0
var _odenen: Array[float] = []


func _orta(l: Array) -> float:
	var s := l.duplicate()
	s.sort()
	return float(s[s.size() / 2])


func _oyna(tohum: int, gun_sayisi: int) -> Dictionary:
	var i := Isletme.new(tohum)
	var zar := RandomNumberGenerator.new()
	zar.seed = tohum
	var gunler := {}
	var kazanc := {}
	var kaynak := {"satis": 0.0, "gorev": 0.0, "basari": 0.0, "siparis": 0.0, "kapali": 0.0, "sube": 0.0}
	for gun in range(1, gun_sayisi + 1):
		i.gorevler.gunu_ver(gun, i)
		var bas: int = i.para + i.harcanan()
		var oturum := zar.randi_range(3, 4)
		for o in oturum:
			# Gunduz arasi 3-5 saat, gece 10 saat
			var ara := (zar.randf_range(3.0, 5.0) if o > 0 else 10.0) * 3600.0
			if gun > 1 or o > 0:
				i.piyasa.uzun_ara(ara)
				i.zaman_ilerlet(ara, true)
				var k := i.kapali_gelir(ara)
				i.gelir_ekle(k)
				kaynak["kapali"] += k if gun <= 30 else 0
			var kalan := zar.randf_range(5.0, 10.0) * 60.0
			var toplam := kalan
			while kalan > 0.0:
				kalan -= _arac_isle(i, zar, kaynak, gun)
				_an = gun - 1 + (o + 1.0 - maxf(0.0, kalan) / toplam) / oturum
				_harca(i, gun, gunler)
		kazanc[gun] = i.para + i.harcanan() - bas
	return {"gunler": gunler, "kazanc": kazanc, "kaynak": kaynak, "album": i.album.size()}


## Bir araci bastan sona isler, stogu satar; gecen sureyi verir.
func _arac_isle(i: Isletme, zar: RandomNumberGenerator, kaynak: Dictionary, gun: int) -> float:
	# Gelis, bakinma, pazarlik, indirme
	var sure := 34.0
	if i.ilanlar.yuk_hazir_mi():
		i.yuku_indir()
	elif not i.bekleyeni_al():
		var k := i.yeni_arac(i.gelen_tur())
		i.satin_al(k, maxi(k.taban, int(k.istenen * 0.95)))
	if i.arac != null:
		if i.arac.restore_edilebilir_mi() and i.restore_basla():
			i.restore_ilerlet(1000.0)
			sure += 30.0
		else:
			var is_suresi := 0.0
			for ad in i.arac.dolu_sivilar():
				if not i.arac.sivilar[ad]["bosaldi"]:
					is_suresi += 1.6 / i.etki("sivi", "sivi_hizi") / i.etki("lift", "alt_hizi") + 1.8
					i.sivi_bosalt(ad, 100.0)
			while not i.arac.sokulebilirler().is_empty():
				if not i.rafta_yer_var():
					i.sat(["parca"] as Array[String])
					sure += 6.0
				var kimlik := i.arac.sokulebilirler()[0]
				is_suresi += i.sokum_suresi(i.arac.parcalar[kimlik]["tur"]) + 1.8
				i.parca_sok(kimlik, 100.0)
			# Sokumcu oyuncuyla ayni anda calisir
			sure += is_suresi / (1.0 + i.etki("isci_sokum", "hiz"))
			if not i.balyaya_yer_var():
				i.sat(["balya"] as Array[String])
			i.presle()
			sure += float(Veri.ekonomi()["pres"]["basma_suresi_sn"]) / i.etki("pres", "pres_hizi")
	var once := i.para
	for s in i.siparisler.liste.duplicate():
		i.siparise_ver(s["no"])
	kaynak["siparis"] += i.para - once if gun <= 30 else 0
	for no in i.ayirmasi_karli():
		i.hurdaya_ayir(no)
	once = i.para
	i.sat(Isletme.KALEMLER.filter(func(k: String) -> bool:
		if k == "balya":
			return not i.hat_var() or not i.balyaya_yer_var()
		# Firin varsa metal kasada birikir, kulce satilir
		return not Piyasa.metaller().has(k) or i.seviyeler["firin"] == 0 or i.metaller[k] > i.kasa_kapasitesi(k) * 0.9))
	kaynak["satis"] += i.para - once if gun <= 30 else 0
	sure += 6.0
	once = i.para
	i.sube_topla()
	kaynak["sube"] += i.para - once if gun <= 30 else 0
	once = i.para
	for n in 3:
		i.gorevler.odul_al(n, i)
	i.gorevler.hepsini_al(i)
	kaynak["gorev"] += i.para - once if gun <= 30 else 0
	once = i.para
	for b: String in Veri.gorevler()["basarilar"]:
		i.gorevler.basari_al(b, i)
	kaynak["basari"] += i.para - once if gun <= 30 else 0
	i.piyasa.ilerlet(sure)
	if i.ihale.asama == Ihale.Asama.ACIK:
		i.ihale.gir()
		while i.ihale.asama == Ihale.Asama.CANLI:
			if i.ihale.lider != 0 and i.ihale.sonraki_teklif() < i.ihale.deger * 0.7:
				i.ihale.teklif_ver(i)
			i.zaman_ilerlet(1.0)
			sure += 1.0
	i.zaman_ilerlet(sure)
	if i.ilanlar.sefer.is_empty():
		var en := {}
		for x in i.ilanlar.liste:
			if i.ilan_engeli(x) == "" and i.para - i.ilan_bedeli(x) >= 11500 and (en.is_empty() or x["fiyat"] > en["fiyat"]):
				en = x
		if not en.is_empty():
			i.sefere_cik(en["no"])
	return sure


func _harca(i: Isletme, gun: int, gunler: Dictionary) -> void:
	if _hedefte >= 0:
		while _hedefte < HEDEF.size() and _an >= HEDEF[_hedefte][1] and i.para > 12000 + (5000 if _hedefte == 0 else 8000):
			var ad: String = HEDEF[_hedefte][0]
			var bedel := i.para - 12000
			Isletme.seviye_listesi(ad)[i.seviyeler[ad] + 1]["bedel"] = bedel
			_odenen.append(float(bedel))
			_hedefte += 1
			if not i.yukselt(ad):
				push_error("alinamadi " + ad)
		return
	while true:
		var secilen := ""
		for ad: String in i.seviyeler:
			var b := i.yukseltme_bedeli(ad)
			if b >= 0 and i.eksik_gerek(ad) == "" and (secilen == "" or b < i.yukseltme_bedeli(secilen)):
				secilen = ad
		# Bir sonraki araci alacak para kalsin
		if secilen == "" or i.para - i.yukseltme_bedeli(secilen) < 12000 or not i.yukselt(secilen):
			return
		gunler["%s%d" % [secilen, i.seviyeler[secilen]]] = gun

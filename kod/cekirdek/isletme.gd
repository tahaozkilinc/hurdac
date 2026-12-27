class_name Isletme
extends RefCounted
## Oyunun kurallari: para, raf, balyalar, metal kasalari, sivi stogu, yukseltmeler.
## 3B sahne yalnizca bu sinifa haber verir. Sahneden bagimsiz oldugu icin denge benzetimi
## (5. asama) ayni kodu kullanabilir.

signal para_degisti(yeni: int, fark: int)
signal stok_degisti
signal yukseltildi(ad: String)
## Kepce istiften bir balya aldi (listenin sonundaki).
signal hat_aldi
signal hat_bitirdi
signal kulce_dokuldu(metal: String)

## Satilabilen stok kalemleri; metal adlari veri/ekonomi.json ile aynidir.
const KALEMLER: Array[String] = ["parca", "balya", "demir", "aluminyum", "bakir", "kulce", "sivi"]

var zar := RandomNumberGenerator.new()
var piyasa: Piyasa
var ilanlar: Ilanlar
var para: int
## Raftaki parcalar: {no, kimlik, tur, durum, deger, arac, renk, pas}
var raf: Array[Dictionary] = []
## Balyalar: {kg, carpan, renk, tohum}
var balyalar: Array[Dictionary] = []
## metal -> kasadaki kg
var metaller: Dictionary = {}
## ad -> litre
var sivi_stogu: Dictionary = {}
## yukseltme adi -> seviye (0 dan baslar)
var seviyeler: Dictionary = {}
var istatistik := {"arac": 0, "balya": 0, "parca": 0, "satis": 0, "ceza": 0, "sefer": 0, "restore": 0, "parcalanan": 0,
	"sivi": 0, "ayrilan": 0, "kulce": 0, "siparis": 0, "ihale": 0, "pazarlik": 0, "gorev": 0}
var arac: AracKaydi
## Shredder hatti: {acik, balya, kalan, besleme}. balya bos degilse hattadir; besleme 0..1 kepcenin
## yolu, kalan parcalanmayi bekleyen kg.
var hat := {"acik": true, "balya": {}, "kalan": 0.0, "besleme": 0.0}
## Sahne, istifteki balya yerine oturana kadar hatti bekletir.
var hat_beklet := false
## Firin: metal bos degilse o metalden bir parti eriyor.
var firin := {"acik": true, "metal": "", "kalan": 0.0}
## metal -> dokulmus kulce sayisi
var kulceler: Dictionary = {}
## Ikinci hurdaligin biriken kazanci
var sube_kasa := 0.0
## Ihaleden kazanilip kapiya gelmeyi bekleyen araclar
var bekleyen: Array[AracKaydi] = []
var gorevler: Gorevler
var siparisler: Siparisler
var ihale: Ihale
## Restore edilen klasiklerin renkleri
var album: Array[String] = []
## Kacinci sehir; her tasinma kalici satis primi verir.
var sehir := 0
var _sira := 0


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum
	else:
		zar.randomize()
	piyasa = Piyasa.new(tohum)
	para = int(Veri.ekonomi()["baslangic_parasi"])
	for m: String in Piyasa.metaller():
		metaller[m] = 0.0
		kulceler[m] = 0
	for ad: String in Veri.yukseltmeler():
		seviyeler[ad] = 0
	gorevler = Gorevler.new(tohum)
	siparisler = Siparisler.new(tohum)
	ihale = Ihale.new(tohum)
	ilanlar = Ilanlar.new(tohum)
	ilanlar.aranan = album_eksikleri()
	ilanlar.doldur(cekici_kapasitesi(), cekici_vinci())


# --- Yukseltmeler ------------------------------------------------------------------

static func seviye_listesi(ad: String) -> Array:
	return Veri.yukseltmeler()[ad]["seviyeler"]


## Yukseltmenin su anki seviyesindeki bir etkisi, ornegin etki("pres", "pres_hizi").
func etki(ad: String, alan: String) -> float:
	return float(seviye_listesi(ad)[seviyeler[ad]][alan])


## Sonraki seviyenin bedeli; son seviyedeyse -1.
func yukseltme_bedeli(ad: String) -> int:
	var s: int = seviyeler[ad] + 1
	return int(seviye_listesi(ad)[s]["bedel"]) if s < seviye_listesi(ad).size() else -1


## Baska bir ekipmana bagliysa onun adi; yoksa ya da alinmissa bos.
func eksik_gerek(ad: String) -> String:
	var g: String = Veri.yukseltmeler()[ad].get("gerek", "")
	return g if g != "" and seviyeler[g] == 0 else ""


func yukseltilebilir_mi(ad: String) -> bool:
	var b := yukseltme_bedeli(ad)
	return b >= 0 and b <= para and eksik_gerek(ad) == ""


func alinabilir_yukseltme_sayisi() -> int:
	var n := 0
	for ad: String in seviyeler:
		n += int(yukseltilebilir_mi(ad))
	return n


func yukselt(ad: String) -> bool:
	if not yukseltilebilir_mi(ad):
		return false
	var bedel := yukseltme_bedeli(ad)
	seviyeler[ad] += 1
	_araca_carpan_ver()
	_para_ekle(-bedel)
	if ad in ["cekici", "cekici_vinc"]:
		ilanlar.guclendi(cekici_kapasitesi(), cekici_vinci())
	stok_degisti.emit()
	yukseltildi.emit(ad)
	return true


func _araca_carpan_ver() -> void:
	if arac != null:
		arac.deger_carpani = etki("lift", "parca_carpani")


# --- Alan --------------------------------------------------------------------------

func raf_kapasitesi() -> int:
	return int(etki("raf", "raf_kapasitesi"))


func balya_kapasitesi() -> int:
	return int(etki("forklift", "balya_kapasitesi"))


func kasa_kapasitesi(metal: String) -> float:
	return etki("kasa", metal)


func rafta_yer_var() -> bool:
	return raf.size() < raf_kapasitesi()


func balyaya_yer_var() -> bool:
	return balyalar.size() < balya_kapasitesi()


# --- Arac --------------------------------------------------------------------------

## Yeni araci uretir. Oyuncu parasiz ve stoksuz kaldiysa alabilecegi fiyata arac gelir,
## boylece oyun kilitlenmez.
func yeni_arac(tur: String = "binek") -> AracKaydi:
	var ust_sinir := -1
	if stok_degeri() == 0:
		ust_sinir = para
	return AracKaydi.uret(tur, zar, ust_sinir)


func satin_al(kayit: AracKaydi, fiyat: int) -> bool:
	if fiyat > para or arac != null:
		return false
	arac = kayit
	istatistik["arac"] += 1
	_araca_carpan_ver()
	_para_ekle(-fiyat)
	return true


## Kapiya kendiliginden gelen aracin turu. Ilk araclar ve parasiz kalan oyuncunun araci binektir.
func gelen_tur() -> String:
	var a := Veri.ilanlar()
	if istatistik["arac"] < int(a["ilk_binek_sayisi"]) or para + stok_degeri() < int(Veri.araclar()["minibus"]["istenen_fiyat"][1]):
		return "binek"
	var x := zar.randf() * float((a["gelen_araclar"] as Dictionary).values().reduce(func(t: float, b: float) -> float: return t + b, 0.0))
	for tur: String in a["gelen_araclar"]:
		x -= float(a["gelen_araclar"][tur])
		if x < 0.0:
			return tur
	return "binek"


# --- Cekiciyle alim ------------------------------------------------------------------

func cekici_kapasitesi() -> float:
	return etki("cekici", "kapasite_kg")


func cekici_vinci() -> int:
	return int(etki("cekici_vinc", "vinc"))


## Yakit dahil odenecek tutar.
func ilan_bedeli(ilan: Dictionary) -> int:
	return ilan["fiyat"] + int(snappedf(ilan["km"] * float(Veri.ilanlar()["yakit_tl_km"]) * etki("cekici_motor", "yakit_carpani"), 10))


## Gidis, yukleme ve donus (saniye).
func sefer_suresi(ilan: Dictionary) -> float:
	var a := Veri.ilanlar()
	return 2.0 * ilan["km"] * float(a["km_sn"]) / etki("cekici_motor", "yol_hizi") + float(a["yukleme_sn"]) / etki("cekici_vinc", "yukleme_hizi")


## Ilanin alinmasina engel: "", "yolda", "kg", "vinc", "para"
func ilan_engeli(ilan: Dictionary) -> String:
	if ilan["kg"] > cekici_kapasitesi():
		return "kg"
	if ilan["vinc"] > cekici_vinci():
		return "vinc"
	if not ilanlar.sefer.is_empty():
		return "yolda"
	return "para" if ilan_bedeli(ilan) > para else ""


func sefere_cik(no: int) -> bool:
	var i := ilanlar.bul(no)
	if i.is_empty() or ilan_engeli(i) != "":
		return false
	var bedel := ilan_bedeli(i)
	istatistik["sefer"] += 1
	ilanlar.baslat(no, sefer_suresi(i))
	_para_ekle(-bedel)
	return true


## kapali: oyun acik degilken gecen sure. Siparislerin suresi yalniz oynarken isler.
func zaman_ilerlet(sn: float, kapali: bool = false) -> void:
	# Uzun arada hat ile firin sirayla calissin diye sure dilimlenir
	var kalan := minf(sn, float(Veri.ekonomi()["kapali_gelir"]["en_fazla_saat"]) * 3600.0)
	while kalan > 0.0:
		var dilim := minf(kalan, 30.0)
		hat_ilerlet(dilim)
		firin_ilerlet(dilim)
		kalan -= dilim
	if seviyeler["sube"] > 0:
		sube_kasa = minf(sube_siniri(), sube_kasa + sn * etki("sube", "sube_saat") / 3600.0)
	if kapali:
		siparisler.ara_verildi(sn, self)
	else:
		siparisler.ilerlet(sn, self)
	ihale.ilerlet(sn, self)
	ilanlar.ilerlet(sn, cekici_kapasitesi(), cekici_vinci())


## Cekicinin getirdigi arac sahaya iner. Donen: {sinif, sonuc} (gorerek alindiysa bos metinler)
func yuku_indir() -> Dictionary:
	if arac != null or not ilanlar.yuk_hazir_mi():
		return {}
	var s := ilanlar.sefer
	arac = s["arac"]
	ilanlar.sefer = {}
	istatistik["arac"] += 1
	_araca_carpan_ver()
	stok_degisti.emit()
	return {"sinif": s["sinif"], "sonuc": s["sonuc"]}


# --- Restorasyon -----------------------------------------------------------------------

func restore_basla() -> bool:
	if arac == null or not arac.restore_edilebilir_mi() or arac.restore_bedeli() > para:
		return false
	var bedel := arac.restore_bedeli()
	arac.restore = 0.0
	_para_ekle(-bedel)
	return true


## Bitince arac koleksiyoncuya gider; odenen tutar doner, bitmediyse -1.
func restore_ilerlet(sn: float) -> int:
	arac.restore = minf(1.0, arac.restore + sn * etki("aletler", "sokum_hizi") / float(arac.tanim()["restore"]["sure_sn"]))
	if arac.restore < 1.0:
		return -1
	var tutar := arac.restore_satisi()
	var renk := arac.renk.to_html(false)
	if Veri.gorevler()["album"]["araclar"].has(renk) and not album.has(renk):
		album.append(renk)
		ilanlar.aranan = album_eksikleri()
	arac = null
	istatistik["restore"] += 1
	istatistik["satis"] += tutar
	_para_ekle(tutar)
	return tutar


# --- Sokum ve sivi -----------------------------------------------------------------------

## Sivi bosaltmayi ilerletir. Bittiyse true doner. En iyi unite butun sivilari birden ceker.
func sivi_bosalt(ad: String, sure: float) -> bool:
	var bitti := _sivi_ilerlet(ad, sure)
	if etki("sivi", "hepsi_birden") > 0.0:
		for diger in arac.dolu_sivilar():
			if diger != ad:
				_sivi_ilerlet(diger, 1000.0 if bitti else sure)
	return bitti


func _sivi_ilerlet(ad: String, sure: float) -> bool:
	var s: Dictionary = arac.sivilar[ad]
	if s["bosaldi"]:
		return false
	var hiz := etki("sivi", "sivi_hizi") * etki("lift", "alt_hizi")
	s["ilerleme"] = minf(1.0, s["ilerleme"] + sure * hiz / float(Veri.sivilar()[ad]["sure_sn"]))
	if s["ilerleme"] < 1.0:
		return false
	s["bosaldi"] = true
	sivi_stogu[ad] = sivi_stogu.get(ad, 0.0) + s["litre"]
	istatistik["sivi"] += 1
	stok_degisti.emit()
	return true


## Parcanin su anki ekipmanla sokum suresi (saniye).
func sokum_suresi(tur: String) -> float:
	var p: Dictionary = Veri.parcalar()[tur]
	var hiz := etki("aletler", "sokum_hizi")
	if p["alt"]:
		hiz *= etki("lift", "alt_hizi")
	return float(p["sure_sn"]) / hiz


## Parca sokumunu ilerletir. Bittiyse parca rafa girer ve true doner.
## pay: parcayi isci sokerse degerinden kesilen oran.
func parca_sok(kimlik: String, sure: float, pay: float = 0.0) -> bool:
	if not arac.sokulebilir_mi(kimlik) or not rafta_yer_var():
		return false
	var p: Dictionary = arac.parcalar[kimlik]
	p["ilerleme"] = minf(1.0, p["ilerleme"] + sure / sokum_suresi(p["tur"]))
	if p["ilerleme"] < 1.0:
		return false
	p["sokuldu"] = true
	_sira += 1
	istatistik["parca"] += 1
	raf.append({"no": _sira, "kimlik": kimlik, "tur": p["tur"], "durum": p["durum"], "deger": int(snappedf(arac.parca_degeri(kimlik) * (1.0 - pay), 10)),
		"arac": arac.tur, "renk": arac.renk.to_html(false), "pas": arac.pas()})
	stok_degisti.emit()
	return true


# --- Isciler ---------------------------------------------------------------------------------

## Sokumcunun siradaki isi: once sivilar, sonra suresine gore en degerli parca. Is yoksa bos.
## Klasik arac icin karar oyuncunundur, isci el surmez.
func isci_isi(oyuncunun: String = "") -> String:
	if arac == null or seviyeler["isci_sokum"] == 0 or arac.restore >= 0.0 or arac.restore_edilebilir_mi():
		return ""
	for ad in arac.dolu_sivilar():
		if ad != oyuncunun:
			return ad
	if not rafta_yer_var():
		return ""
	var en := ""
	var en_iyi := -1.0
	for kimlik in arac.sokulebilirler():
		var p: Dictionary = arac.parcalar[kimlik]
		var puan := arac.parca_degeri(kimlik) / sokum_suresi(p["tur"]) + float(p["ilerleme"]) * 1e6
		if kimlik != oyuncunun and puan > en_iyi:
			en_iyi = puan
			en = kimlik
	return en


## Isci ilerletir; is bittiyse true.
func isci_calis(is_adi: String, sn: float) -> bool:
	var sure := sn * etki("isci_sokum", "hiz")
	if arac.sivilar.has(is_adi):
		return sivi_bosalt(is_adi, sure)
	return parca_sok(is_adi, sure, etki("isci_sokum", "pay"))


## Presci arabayi ancak uzerinde is kalmayinca prese gonderir.
func presci_gondersin_mi() -> bool:
	return arac != null and seviyeler["isci_pres"] > 0 and arac.restore < 0.0 and not arac.restore_edilebilir_mi() \
		and arac.kalan_parca_sayisi() == 0 and arac.dolu_sivilar().is_empty() and balyaya_yer_var()


## Satiscinin kamyon cagirip satacagi, yeri dolan stoklar.
func satilacaklar() -> Array[String]:
	var l: Array[String] = []
	if seviyeler["isci_satis"] == 0:
		return l
	if not rafta_yer_var():
		l.append("parca")
	if not balyaya_yer_var():
		l.append("balya")
	for m: String in metaller:
		if metaller[m] >= kasa_kapasitesi(m) - 0.5:
			l.append(m)
	if seviyeler["firin"] > 0 and kulce_sayisi() >= kulce_kapasitesi():
		l.append("kulce")
	return l


# --- Shredder hatti ------------------------------------------------------------------------------

func hat_var() -> bool:
	return seviyeler["shredder"] > 0


## "", "kapali", "bekliyor", "besleme", "parcalama", "dolu:<metal>"
func hat_durumu() -> String:
	if not hat_var():
		return ""
	if hat["balya"].is_empty():
		return "bekliyor" if hat["acik"] else "kapali"
	if hat["besleme"] < 1.0:
		return "besleme"
	var m := _dolan_metal()
	return "dolu:" + m if m != "" else "parcalama"


func _dolan_metal() -> String:
	for m: String in metaller:
		if metaller[m] >= kasa_kapasitesi(m) - 0.01:
			return m
	return ""


## Hattin zamanini yurutur; oyun kapaliyken gecen uzun sure de tek seferde verilebilir.
func hat_ilerlet(sn: float) -> void:
	if not hat_var():
		return
	while sn > 0.0001:
		if hat["balya"].is_empty():
			if not hat["acik"] or hat_beklet or balyalar.is_empty():
				return
			hat["balya"] = balyalar.pop_back()
			hat["kalan"] = hat["balya"]["kg"]
			hat["besleme"] = 0.0
			hat_aldi.emit()
			stok_degisti.emit()
		if hat["besleme"] < 1.0:
			var kalan_sn: float = (1.0 - hat["besleme"]) * etki("kepce", "besleme_sn")
			if sn < kalan_sn:
				hat["besleme"] += sn / etki("kepce", "besleme_sn")
				return
			sn -= kalan_sn
			hat["besleme"] = 1.0
		# Kasalardan hangisi once dolarsa hat orada durur
		var kg := minf(hat["kalan"], sn * etki("shredder", "kg_sn"))
		var bilesim: Dictionary = Veri.ekonomi()["govde_bilesimi"]
		var verim := etki("ayirici", "verim")
		for m: String in bilesim:
			kg = minf(kg, maxf(0.0, kasa_kapasitesi(m) - metaller[m]) / (float(bilesim[m]) * verim))
		for m: String in bilesim:
			metaller[m] = minf(kasa_kapasitesi(m), metaller[m] + kg * float(bilesim[m]) * verim)
		hat["kalan"] -= kg
		sn -= kg / etki("shredder", "kg_sn")
		if hat["kalan"] > 0.01:
			return
		hat["balya"] = {}
		hat["kalan"] = 0.0
		hat["besleme"] = 0.0
		istatistik["parcalanan"] += 1
		hat_bitirdi.emit()


## Balyanin bir kilosu hatta kac liralik metal verir.
func hat_kg_degeri() -> float:
	var t := 0.0
	for m: String in Veri.ekonomi()["govde_bilesimi"]:
		t += float(Veri.ekonomi()["govde_bilesimi"][m]) * etki("ayirici", "verim") * piyasa.fiyat(m)
	return t


# --- Firin -------------------------------------------------------------------------------------

func kulce_kapasitesi() -> int:
	return int(etki("firin", "kulce_kapasitesi"))


func kulce_sayisi() -> int:
	return kulceler.values().reduce(func(t: int, n: int) -> int: return t + n, 0)


## "", "kapali", "dolu", "bekliyor", "eritme"
func firin_durumu() -> String:
	if seviyeler["firin"] == 0:
		return ""
	if firin["metal"] != "":
		return "eritme"
	if not firin["acik"]:
		return "kapali"
	return "dolu" if kulce_sayisi() >= kulce_kapasitesi() else "bekliyor"


## Kasasi en dolu olup bir partiye yeten metal
func _eritilecek() -> String:
	var en := ""
	var en_oran := 0.0
	for m: String in metaller:
		var oran: float = metaller[m] / kasa_kapasitesi(m)
		if metaller[m] >= float(Veri.ekonomi()["kulce_kg"][m]) and oran > en_oran:
			en = m
			en_oran = oran
	return en


func firin_ilerlet(sn: float) -> void:
	if seviyeler["firin"] == 0:
		return
	while sn > 0.0001:
		if firin["metal"] == "":
			var m := _eritilecek() if firin["acik"] and kulce_sayisi() < kulce_kapasitesi() else ""
			if m == "":
				return
			metaller[m] -= float(Veri.ekonomi()["kulce_kg"][m])
			firin["metal"] = m
			firin["kalan"] = etki("firin", "parti_sn")
			stok_degisti.emit()
		var gecen := minf(sn, firin["kalan"])
		firin["kalan"] -= gecen
		sn -= gecen
		if firin["kalan"] <= 0.0001:
			var m: String = firin["metal"]
			firin["metal"] = ""
			kulceler[m] += 1
			istatistik["kulce"] += 1
			kulce_dokuldu.emit(m)
			stok_degisti.emit()


# --- Ikinci hurdalik, album, sehir ----------------------------------------------------------------

func sube_siniri() -> float:
	return etki("sube", "sube_saat") * float(Veri.ekonomi()["kapali_gelir"]["en_fazla_saat"])


func sube_topla() -> int:
	var t := int(snappedf(sube_kasa, 10))
	sube_kasa = 0.0
	if t > 0:
		istatistik["satis"] += t
		_para_ekle(t)
	return t


func album_eksikleri() -> Array[String]:
	var l: Array[String] = []
	for r: String in Veri.gorevler()["album"]["araclar"]:
		if not album.has(r):
			l.append(r)
	return l


func album_primi() -> float:
	var a: Dictionary = Veri.gorevler()["album"]
	return album.size() * float(a["arac_primi"]) + (float(a["tamam_primi"]) if album_eksikleri().is_empty() else 0.0)


## Album ve sehirden gelen kalici satis carpani
func satis_carpani() -> float:
	return 1.0 + album_primi() + sehir * float(Veri.gorevler()["sehir"]["satis_primi"])


func tasinabilir_mi() -> bool:
	return seviyeler[Veri.gorevler()["sehir"]["gerek"]] > 0


## Yeni sehir: hurdalik bastan kurulur; album, basarilar ve istatistik kalir, satis primi artar.
func tasin() -> bool:
	if not tasinabilir_mi():
		return false
	sehir += 1
	para = int(Veri.gorevler()["sehir"]["baslangic_parasi"])
	raf.clear()
	balyalar.clear()
	sivi_stogu.clear()
	bekleyen.clear()
	arac = null
	sube_kasa = 0.0
	hat = {"acik": true, "balya": {}, "kalan": 0.0, "besleme": 0.0}
	firin = {"acik": true, "metal": "", "kalan": 0.0}
	for m: String in metaller:
		metaller[m] = 0.0
		kulceler[m] = 0
	for ad: String in seviyeler:
		seviyeler[ad] = 0
	siparisler.liste.clear()
	ihale.kapat()
	ilanlar.sefer = {}
	ilanlar.liste.clear()
	ilanlar.doldur(cekici_kapasitesi(), cekici_vinci())
	return true


## Yukseltmelere bugune kadar harcanan; gorev odulleri buna gore buyur.
func harcanan() -> int:
	var t := 0
	for ad: String in seviyeler:
		for n in seviyeler[ad] + 1:
			t += int(seviye_listesi(ad)[n]["bedel"])
	return t


## Ihaleden kalan ilk arac sahaya iner.
func bekleyeni_al() -> bool:
	if arac != null or bekleyen.is_empty():
		return false
	arac = bekleyen.pop_front()
	istatistik["arac"] += 1
	_araca_carpan_ver()
	stok_degisti.emit()
	return true


# --- Siparis --------------------------------------------------------------------------------------

## Siparise uyan raftaki parcalar (parca no listesi), en ucuzdan baslar.
func siparise_uyanlar(s: Dictionary) -> Array[int]:
	var l: Array[int] = []
	if s["tip"] != "parca":
		return l
	var uygun := raf.filter(func(p: Dictionary) -> bool: return p["tur"] == s["tur"])
	uygun.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["deger"] < b["deger"])
	for p: Dictionary in uygun.slice(0, int(s["adet"] - s["verilen"])):
		l.append(p["no"])
	return l


func siparise_verilebilir(s: Dictionary) -> float:
	return float(siparise_uyanlar(s).size()) if s["tip"] == "parca" else minf(s["adet"] - s["verilen"], floorf(metaller[s["tur"]]))


## Eldekini teslim eder. Donen: {tutar, nolar, bitti}
func siparise_ver(no: int) -> Dictionary:
	var s := siparisler.bul(no)
	var sonuc := {"tutar": 0, "nolar": [] as Array[int], "bitti": false}
	if s.is_empty():
		return sonuc
	var n := siparise_verilebilir(s)
	if n <= 0.0:
		return sonuc
	var t := 0.0
	if s["tip"] == "parca":
		for parca_no in siparise_uyanlar(s):
			var p := raf_bul(parca_no)
			t += p["deger"] * s["carpan"]
			raf.erase(p)
			sonuc["nolar"].append(parca_no)
	else:
		metaller[s["tur"]] -= n
		t = n * s["birim"] * s["carpan"]
	s["verilen"] += n
	t *= satis_carpani()
	if s["verilen"] >= s["adet"] - 0.01:
		sonuc["bitti"] = true
		t += s["prim"]
		istatistik["siparis"] += 1
		siparisler.kaldir(no)
	sonuc["tutar"] = int(snappedf(t, 10))
	istatistik["satis"] += sonuc["tutar"]
	stok_degisti.emit()
	_para_ekle(sonuc["tutar"])
	return sonuc


func beklenen_ceza() -> int:
	return 0 if arac == null else arac.dolu_sivilar().size() * int(Veri.ekonomi()["cevre_cezasi_sivi_basina"])


## Aracin su haliyle preslenince edecegi para (bugunku demir fiyatiyla).
func pres_degeri(k: AracKaydi) -> int:
	return int(snappedf(k.kalan_kg() * etki("pres", "balya_carpani") * piyasa.fiyat("demir") * satis_carpani(), 10))


## Pres isini bitirir: balya uretir, sivi kaldiysa cezayi keser. Sonuc: {kg, ceza, balya}
func presle() -> Dictionary:
	var kg := arac.kalan_kg()
	var ceza := mini(beklenen_ceza(), para)
	var b := {"kg": kg, "carpan": etki("pres", "balya_carpani"), "renk": arac.renk.to_html(false), "tohum": zar.randi() % 1000}
	balyalar.append(b)
	istatistik["balya"] += 1
	istatistik["ceza"] += ceza
	arac = null
	if ceza > 0:
		_para_ekle(-ceza)
	stok_degisti.emit()
	return {"kg": kg, "ceza": ceza, "balya": b}


# --- Hurdaya ayirma ----------------------------------------------------------------------

func raf_bul(no: int) -> Dictionary:
	for p in raf:
		if p["no"] == no:
			return p
	return {}


static func parca_metali(tur: String) -> Dictionary:
	return Veri.parcalar()[tur]["metal"]


## Parca hurdaya ayrilirsa icindeki metalin bugunku degeri; metali yoksa 0.
func hurda_degeri(tur: String) -> int:
	var t := 0.0
	var m := parca_metali(tur)
	for metal: String in m:
		t += float(m[metal]) * piyasa.fiyat(metal)
	return int(snappedf(t, 10))


## Kasasi dolu olan ilk metal; yer varsa bos metin.
func dolu_kasa(tur: String) -> String:
	var m := parca_metali(tur)
	for metal: String in m:
		if metaller[metal] + float(m[metal]) > kasa_kapasitesi(metal) + 0.001:
			return metal
	return ""


## Raftaki parcayi metale ayirir. Olmazsa false.
func hurdaya_ayir(no: int) -> bool:
	var p := raf_bul(no)
	if p.is_empty() or parca_metali(p["tur"]).is_empty() or dolu_kasa(p["tur"]) != "":
		return false
	var m := parca_metali(p["tur"])
	for metal: String in m:
		metaller[metal] += float(m[metal])
	raf.erase(p)
	istatistik["ayrilan"] += 1
	stok_degisti.emit()
	return true


## Hurdasi parcasindan cok eden raftaki parcalar.
func ayirmasi_karli() -> Array[int]:
	var liste: Array[int] = []
	for p in raf:
		if hurda_degeri(p["tur"]) > p["deger"]:
			liste.append(p["no"])
	return liste


# --- Satis ------------------------------------------------------------------------------

func sivi_litresi() -> float:
	var toplam := 0.0
	for ad: String in sivi_stogu:
		toplam += sivi_stogu[ad]
	return toplam


func balya_kg() -> float:
	return balyalar.reduce(func(t: float, b: Dictionary) -> float: return t + b["kg"], 0.0)


## Bir stok kaleminin degeri. fiyatlar verilirse (anlasilan fiyat) piyasa yerine o kullanilir.
func kalem_degeri(kalem: String, fiyatlar: Dictionary = {}) -> int:
	var f := fiyatlar if not fiyatlar.is_empty() else piyasa.fiyatlar()
	var t := 0.0
	var prim := satis_carpani()
	match kalem:
		"parca":
			for p in raf:
				t += snappedf(p["deger"] * etki("isci_satis", "parca_fiyati") * prim, 10)
		"balya":
			for b in balyalar:
				t += snappedf(b["kg"] * b["carpan"] * f["demir"] * prim, 10)
		"sivi":
			for ad: String in sivi_stogu:
				t += float(sivi_stogu[ad]) * float(Veri.sivilar()[ad]["tl_litre"]) * etki("sivi", "sivi_carpani")
			t = snappedf(t * prim, 10)
		"kulce":
			for m: String in kulceler:
				t += kulceler[m] * float(Veri.ekonomi()["kulce_kg"][m]) * f[m] * maxf(1.0, etki("firin", "carpan"))
			t = snappedf(t * prim, 10)
		_:
			t = snappedf(metaller[kalem] * f[kalem] * prim, 10)
	return int(t)


func stok_degeri(fiyatlar: Dictionary = {}) -> int:
	var t := 0
	for k in KALEMLER:
		t += kalem_degeri(k, fiyatlar)
	return t


func sat(kalemler: Array[String], fiyatlar: Dictionary = {}) -> int:
	var tutar := 0
	for k in kalemler:
		tutar += kalem_degeri(k, fiyatlar)
		match k:
			"parca":
				raf.clear()
			"balya":
				balyalar.clear()
			"sivi":
				sivi_stogu.clear()
			"kulce":
				for m: String in kulceler:
					kulceler[m] = 0
			_:
				metaller[k] = 0.0
	istatistik["satis"] += tutar
	stok_degisti.emit()
	if tutar > 0:
		_para_ekle(tutar)
	return tutar


func _para_ekle(tutar: int) -> void:
	para += tutar
	para_degisti.emit(para, tutar)


# --- Oyun kapaliyken ------------------------------------------------------------------

## Kapali gecen surede toplama noktasina birakilan hurdanin degeri (en fazla 8 saat).
func kapali_gelir(gecen_sn: float) -> int:
	var a: Dictionary = Veri.ekonomi()["kapali_gelir"]
	if gecen_sn < float(a["en_az_dakika"]) * 60.0:
		return 0
	var saat := minf(gecen_sn / 3600.0, float(a["en_fazla_saat"]))
	return int(snappedf(saat * kapali_saatlik(), 10))


## Kapaliyken saatte kazanilan: toplama noktasi, isciler ve hat.
func kapali_saatlik() -> float:
	var t := 0.0
	for ad: String in ["toplama", "shredder", "firin", "isci_sokum", "isci_pres", "isci_satis"]:
		t += etki(ad, "tl_saat")
	return t


func gelir_ekle(tutar: int) -> void:
	if tutar > 0:
		_para_ekle(tutar)


# --- Kayit ------------------------------------------------------------------------------

func sozluge() -> Dictionary:
	return {
		"para": para, "raf": raf.duplicate(true), "balyalar": balyalar.duplicate(true), "metaller": metaller.duplicate(),
		"sivi": sivi_stogu.duplicate(), "seviyeler": seviyeler.duplicate(), "istatistik": istatistik.duplicate(),
		"arac": arac.sozluge() if arac != null else null, "piyasa": piyasa.sozluge(), "ilanlar": ilanlar.sozluge(), "hat": hat.duplicate(true),
		"firin": firin.duplicate(), "kulceler": kulceler.duplicate(), "sube": sube_kasa, "bekleyen": bekleyen.map(func(k: AracKaydi) -> Dictionary: return k.sozluge()),
		"gorevler": gorevler.sozluge(), "siparisler": siparisler.sozluge(), "ihale": ihale.sayac, "album": album.duplicate(), "sehir": sehir, "zar": str(zar.state), "sira": _sira,
	}


## JSON butun sayilari ondalik okur; burada dogru turlere cevrilir. Taninmayan kayitlar atlanir.
func yukle(d: Dictionary) -> void:
	para = maxi(0, int(d.get("para", para)))
	zar.state = str(d.get("zar", zar.state)).to_int()
	_sira = int(d.get("sira", 0))
	raf.clear()
	for p: Dictionary in d.get("raf", []):
		if Veri.parcalar().has(p.get("tur", "")) and Veri.araclar().get(p.get("arac", ""), {}).get("parcalar", {}).has(p.get("kimlik", "")):
			raf.append({"no": int(p["no"]), "kimlik": p["kimlik"], "tur": p["tur"], "durum": float(p["durum"]), "deger": int(p["deger"]),
				"arac": p["arac"], "renk": p["renk"], "pas": float(p["pas"])})
	balyalar.clear()
	for b: Dictionary in d.get("balyalar", []):
		balyalar.append({"kg": float(b["kg"]), "carpan": float(b["carpan"]), "renk": b["renk"], "tohum": int(b["tohum"])})
	for m: String in metaller:
		metaller[m] = maxf(0.0, float(d.get("metaller", {}).get(m, 0.0)))
	sivi_stogu.clear()
	for ad: String in d.get("sivi", {}):
		if Veri.sivilar().has(ad):
			sivi_stogu[ad] = float(d["sivi"][ad])
	for ad: String in seviyeler:
		seviyeler[ad] = clampi(int(d.get("seviyeler", {}).get(ad, 0)), 0, seviye_listesi(ad).size() - 1)
	var h: Dictionary = d.get("hat", {})
	var hb: Dictionary = h.get("balya", {})
	hat = {"acik": bool(h.get("acik", true)), "balya": {}, "kalan": 0.0, "besleme": 0.0}
	if hb.has("kg") and hat_var():
		hat["balya"] = {"kg": float(hb["kg"]), "carpan": float(hb["carpan"]), "renk": hb["renk"], "tohum": int(hb["tohum"])}
		hat["kalan"] = clampf(float(h.get("kalan", hb["kg"])), 0.0, float(hb["kg"]))
		hat["besleme"] = clampf(float(h.get("besleme", 0.0)), 0.0, 1.0)
	var f: Dictionary = d.get("firin", {})
	firin = {"acik": bool(f.get("acik", true)), "metal": "", "kalan": 0.0}
	if seviyeler["firin"] > 0 and metaller.has(f.get("metal", "")):
		firin["metal"] = f["metal"]
		firin["kalan"] = clampf(float(f.get("kalan", 0.0)), 0.0, etki("firin", "parti_sn"))
	for m: String in kulceler:
		kulceler[m] = maxi(0, int(d.get("kulceler", {}).get(m, 0)))
	sube_kasa = clampf(float(d.get("sube", 0.0)), 0.0, sube_siniri())
	bekleyen.clear()
	for b: Dictionary in d.get("bekleyen", []):
		var bk := AracKaydi.yukle(b)
		if bk != null:
			bekleyen.append(bk)
	album.clear()
	for r: String in d.get("album", []):
		if Veri.gorevler()["album"]["araclar"].has(r):
			album.append(r)
	sehir = maxi(0, int(d.get("sehir", 0)))
	ilanlar.aranan = album_eksikleri()
	gorevler.yukle(d.get("gorevler", {}))
	siparisler.yukle(d.get("siparisler", {}))
	ihale.sayac = float(d.get("ihale", 0.0))
	for a: String in istatistik:
		istatistik[a] = int(d.get("istatistik", {}).get(a, 0))
	var k: Variant = d.get("arac")
	arac = AracKaydi.yukle(k) if k is Dictionary else null
	_araca_carpan_ver()
	piyasa.yukle(d.get("piyasa", {}))
	if d.get("ilanlar") is Dictionary:
		ilanlar.yukle(d["ilanlar"])
	else:
		ilanlar.liste.clear()
	if ilanlar.liste.is_empty():
		ilanlar.doldur(cekici_kapasitesi(), cekici_vinci())

class_name Isletme
extends RefCounted
## Oyunun kurallari: para, raf, balyalar, metal kasalari, sivi stogu, yukseltmeler.
## 3B sahne yalnizca bu sinifa haber verir. Sahneden bagimsiz oldugu icin denge benzetimi
## (5. asama) ayni kodu kullanabilir.

signal para_degisti(yeni: int, fark: int)
signal stok_degisti
signal yukseltildi(ad: String)

## Satilabilen stok kalemleri; metal adlari veri/ekonomi.json ile aynidir.
const KALEMLER: Array[String] = ["parca", "balya", "demir", "aluminyum", "bakir", "sivi"]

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
var istatistik := {"arac": 0, "balya": 0, "parca": 0, "satis": 0, "ceza": 0, "sefer": 0, "restore": 0}
var arac: AracKaydi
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
	for ad: String in Veri.yukseltmeler():
		seviyeler[ad] = 0
	ilanlar = Ilanlar.new(tohum)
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


func yukseltilebilir_mi(ad: String) -> bool:
	var b := yukseltme_bedeli(ad)
	return b >= 0 and b <= para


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


func zaman_ilerlet(sn: float) -> void:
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
func parca_sok(kimlik: String, sure: float) -> bool:
	if not arac.sokulebilir_mi(kimlik) or not rafta_yer_var():
		return false
	var p: Dictionary = arac.parcalar[kimlik]
	p["ilerleme"] = minf(1.0, p["ilerleme"] + sure / sokum_suresi(p["tur"]))
	if p["ilerleme"] < 1.0:
		return false
	p["sokuldu"] = true
	_sira += 1
	istatistik["parca"] += 1
	raf.append({"no": _sira, "kimlik": kimlik, "tur": p["tur"], "durum": p["durum"], "deger": arac.parca_degeri(kimlik),
		"arac": arac.tur, "renk": arac.renk.to_html(false), "pas": arac.pas()})
	stok_degisti.emit()
	return true


func beklenen_ceza() -> int:
	return 0 if arac == null else arac.dolu_sivilar().size() * int(Veri.ekonomi()["cevre_cezasi_sivi_basina"])


## Aracin su haliyle preslenince edecegi para (bugunku demir fiyatiyla).
func pres_degeri(k: AracKaydi) -> int:
	return int(snappedf(k.kalan_kg() * etki("pres", "balya_carpani") * piyasa.fiyat("demir"), 10))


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
	match kalem:
		"parca":
			for p in raf:
				t += p["deger"]
		"balya":
			for b in balyalar:
				t += snappedf(b["kg"] * b["carpan"] * f["demir"], 10)
		"sivi":
			for ad: String in sivi_stogu:
				t += float(sivi_stogu[ad]) * float(Veri.sivilar()[ad]["tl_litre"]) * etki("sivi", "sivi_carpani")
			t = snappedf(t, 10)
		_:
			t = snappedf(metaller[kalem] * f[kalem], 10)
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
	return int(snappedf(saat * etki("toplama", "tl_saat"), 10))


func gelir_ekle(tutar: int) -> void:
	if tutar > 0:
		_para_ekle(tutar)


# --- Kayit ------------------------------------------------------------------------------

func sozluge() -> Dictionary:
	return {
		"para": para, "raf": raf.duplicate(true), "balyalar": balyalar.duplicate(true), "metaller": metaller.duplicate(),
		"sivi": sivi_stogu.duplicate(), "seviyeler": seviyeler.duplicate(), "istatistik": istatistik.duplicate(),
		"arac": arac.sozluge() if arac != null else null, "piyasa": piyasa.sozluge(), "ilanlar": ilanlar.sozluge(), "zar": str(zar.state), "sira": _sira,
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

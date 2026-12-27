class_name Gorevler
extends RefCounted
## Gunluk gorevler ve basarilar. Ilerleme Isletme.istatistik ten okunur.

var zar := RandomNumberGenerator.new()
## Yerel takvime gore gun sirasi; saat geri alinirsa gorevler yenilenmez.
var gun := 0
## {kimlik, hedef, bas, alindi}
var liste: Array[Dictionary] = []
var hepsi_alindi := false
## basari kimligi -> odulu alinan kademe sayisi
var kademeler: Dictionary = {}


func _init(tohum: int = -1) -> void:
	if tohum >= 0:
		zar.seed = tohum + 104729
	else:
		zar.randomize()


static func ayar() -> Dictionary:
	return Veri.gorevler()


static func bugun() -> int:
	return floori((Time.get_unix_time_from_system() + float(Time.get_time_zone_from_system()["bias"]) * 60.0) / 86400.0)


## Yeni gun geldiyse gorevleri yeniler. Yenilendiyse true.
func gunu_ver(yeni: int, i: Isletme) -> bool:
	if yeni <= gun and not liste.is_empty():
		return false
	gun = maxi(gun, yeni)
	liste.clear()
	hepsi_alindi = false
	var aday: Array = ayar()["gunluk"].keys().filter(func(k: String) -> bool:
		var g: String = ayar()["gunluk"][k].get("gerek", "")
		return g == "" or i.seviyeler[g] > 0)
	while liste.size() < int(ayar()["gunluk_adet"]):
		var k: String = aday.pop_at(zar.randi() % aday.size())
		var h: Array = ayar()["gunluk"][k]["hedef"]
		liste.append({"kimlik": k, "hedef": zar.randi_range(int(h[0]), int(h[1])), "bas": i.istatistik[ayar()["gunluk"][k]["stat"]], "alindi": false})
	return true


func ilerleme(g: Dictionary, i: Isletme) -> int:
	return clampi(i.istatistik[ayar()["gunluk"][g["kimlik"]]["stat"]] - int(g["bas"]), 0, g["hedef"])


func odul(i: Isletme) -> int:
	return int(snappedf(float(ayar()["odul_tabani"]) + i.harcanan() * float(ayar()["odul_harcama_orani"]), 100))


func hepsi_odulu(i: Isletme) -> int:
	return int(snappedf(odul(i) * float(ayar()["hepsi_carpani"]), 100))


func odul_al(no: int, i: Isletme) -> int:
	if no < 0 or no >= liste.size() or liste[no]["alindi"] or ilerleme(liste[no], i) < liste[no]["hedef"]:
		return 0
	liste[no]["alindi"] = true
	i.istatistik["gorev"] += 1
	var t := odul(i)
	i.gelir_ekle(t)
	return t


func hepsi_hazir_mi() -> bool:
	return not hepsi_alindi and not liste.is_empty() and liste.all(func(g: Dictionary) -> bool: return g["alindi"])


func hepsini_al(i: Isletme) -> int:
	if not hepsi_hazir_mi():
		return 0
	hepsi_alindi = true
	var t := hepsi_odulu(i)
	i.gelir_ekle(t)
	return t


# --- Basarilar -----------------------------------------------------------------------------

## Siradaki kademe: {hedef, odul, simdi, kademe, bitti}
func basari(kimlik: String, i: Isletme) -> Dictionary:
	var b: Dictionary = ayar()["basarilar"][kimlik]
	var k: int = kademeler.get(kimlik, 0)
	var son: bool = k >= b["hedef"].size()
	var n := mini(k, b["hedef"].size() - 1)
	return {"hedef": int(b["hedef"][n]), "odul": int(b["odul"][n]), "simdi": i.istatistik[b["stat"]], "kademe": k, "bitti": son}


func basari_hazir_mi(kimlik: String, i: Isletme) -> bool:
	var b := basari(kimlik, i)
	return not b["bitti"] and b["simdi"] >= b["hedef"]


func basari_al(kimlik: String, i: Isletme) -> int:
	if not basari_hazir_mi(kimlik, i):
		return 0
	var t: int = basari(kimlik, i)["odul"]
	kademeler[kimlik] = int(kademeler.get(kimlik, 0)) + 1
	i.gelir_ekle(t)
	return t


func bekleyen_gorev(i: Isletme) -> int:
	var n := int(hepsi_hazir_mi())
	for g in liste:
		n += int(not g["alindi"] and ilerleme(g, i) >= g["hedef"])
	return n


func bekleyen_basari(i: Isletme) -> int:
	var n := 0
	for k: String in ayar()["basarilar"]:
		n += int(basari_hazir_mi(k, i))
	return n


func sozluge() -> Dictionary:
	return {"gun": gun, "liste": liste.duplicate(true), "hepsi": hepsi_alindi, "kademeler": kademeler.duplicate(), "zar": str(zar.state)}


func yukle(d: Dictionary) -> void:
	gun = int(d.get("gun", 0))
	hepsi_alindi = bool(d.get("hepsi", false))
	zar.state = str(d.get("zar", zar.state)).to_int()
	liste.clear()
	for g: Dictionary in d.get("liste", []):
		if ayar()["gunluk"].has(g.get("kimlik", "")):
			liste.append({"kimlik": g["kimlik"], "hedef": int(g["hedef"]), "bas": int(g["bas"]), "alindi": bool(g["alindi"])})
	kademeler.clear()
	for k: String in d.get("kademeler", {}):
		if ayar()["basarilar"].has(k):
			kademeler[k] = int(d["kademeler"][k])

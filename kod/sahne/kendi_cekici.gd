class_name KendiCekici
extends Cekici
## Oyuncunun kendi cekicisi: arsanin yanindaki cepte durur, ilana gider, yukuyle doner.
## Kasa, motor ve vinc yukseltmeleri uzerinde gorunur.

## Hareket ederken yeni is baslatilmaz, yukseltme bekler.
var mesgul := false
var _seviye := {"cekici": 0, "cekici_motor": 0, "cekici_vinc": 0}
var _govde: MeshInstance3D


func _model_kur() -> void:
	_govde = MeshInstance3D.new()
	_govde.material_override = Kalip.malzeme()
	add_child(_govde)
	_kasa = MeshInstance3D.new()
	(_kasa as MeshInstance3D).material_override = Kalip.malzeme()
	add_child(_kasa)
	_yenile()


func seviye_ver(ad: String, seviye: int) -> void:
	if _seviye[ad] == seviye:
		return
	_seviye[ad] = seviye
	_yenile()


func _yenile() -> void:
	var g: int = _seviye["cekici"]
	_govde.mesh = MakineModeli.kendi_cekici(g, _seviye["cekici_motor"], _seviye["cekici_vinc"]).mesh()
	(_kasa as MeshInstance3D).mesh = MakineModeli.kayar_kasa(MakineModeli.CEKICI_RENKLERI[g]).mesh()


func _hiz() -> float:
	return 1.0 + _seviye["cekici_motor"] * 0.12


func parktan_cik() -> void:
	await yol_izle(Yerler.CEKICI_PARK, Vector3(0, 0, 7), Vector3(34, 0, Yerler.YOL_Z), Vector3(12, 0, 0), 2.6 / _hiz(), false, Tween.TRANS_QUAD)
	visible = false


## Yukuyle doner, cebine geri geri girer.
func don(arac: Arac) -> void:
	visible = true
	yukle(arac)
	var z := Yerler.YOL_Z
	await yol_izle(Vector3(32, 0, z), Vector3(-8, 0, 0), Vector3(5.2, 0, z), Vector3(-6, 0, 0), 2.2 / _hiz(), false)
	await get_tree().create_timer(0.15).timeout
	await yol_izle(Vector3(5.2, 0, z), Vector3(4.6, 0, 0), Yerler.CEKICI_PARK, Vector3(0, 0, -7), 2.4 / _hiz(), true)


## Kayittan acilista yukuyle cebinde bekler.
func yuklu_dur(arac: Arac) -> void:
	yukle(arac)


## Cebinden cikip sahaya geri geri girer.
func iceri() -> void:
	await yol_izle(Yerler.CEKICI_PARK, Vector3(0, 0, 8), Vector3(-4.6, 0, Yerler.YOL_Z), Vector3(-7, 0, 0), 2.6 / _hiz(), false)
	await _kapidan_gir()


func parka_git() -> void:
	var z := Yerler.YOL_Z
	await yol_izle(global_position, Vector3(0, 0, 8), Vector3(14.6, 0, z), Vector3(6, 0, 0), 2.2 / _hiz(), false)
	await get_tree().create_timer(0.15).timeout
	await yol_izle(Vector3(14.6, 0, z), Vector3(-4.6, 0, 0), Yerler.CEKICI_PARK, Vector3(0, 0, -7), 2.2 / _hiz(), true)

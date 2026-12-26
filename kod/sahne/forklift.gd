class_name Forklift
extends Kamyon
## Presten cikan balyayi rulolardan alir, istifteki yerine kaldirir, yerine doner.

const CATAL_Z := 1.46
const TASIMA_Y := 0.42

var seviye := 0
var mesgul := false
var _catal: Node3D


func kur(yeni: int) -> void:
	seviye = yeni
	for c in get_children():
		c.queue_free()
	_catal = null
	if seviye == 0:
		return
	add_child(EkipmanModeli.forklift(seviye).dugum())
	_catal = EkipmanModeli.forklift_catal().dugum()
	_catal.position.y = 0.12
	add_child(_catal)
	position = Yerler.FORKLIFT_PARK
	rotation.y = PI


func _catal_git(y: float, sure: float) -> void:
	var t := create_tween()
	t.tween_property(_catal, "position:y", y, sure).set_trans(Tween.TRANS_SINE)
	await t.finished


## balya dunyada durur; is bitince yeni kokun cocugu olur.
func tasi(balya: Node3D, hedef: Vector3, dunya: Node3D) -> void:
	mesgul = true
	var hiz := 1.0 if seviye == 1 else 0.72
	var ileri := Vector3(0, 0, -1)
	var al_z := balya.global_position.z + CATAL_Z
	var x0 := balya.global_position.x
	await yol_izle(global_position, ileri * 0.4, Vector3(x0, 0, al_z + 1.2), ileri * 0.6, 0.8 * hiz, false)
	await _catal_git(Yerler.VAGONET_Y, 0.2 * hiz)
	await yol_izle(global_position, ileri * 0.3, Vector3(x0, 0, al_z), ileri * 0.3, 0.5 * hiz, false)
	balya.reparent(_catal, true)
	await _catal_git(TASIMA_Y + 0.1, 0.3 * hiz)
	var birak_z := Yerler.BALYA_ALANI.z + 0.85 + CATAL_Z
	await yol_izle(global_position, Vector3(0, 0, 0.9), Vector3(hedef.x, 0, birak_z + 1.25), Vector3(0, 0, 0.5), 1.1 * hiz, true)
	await _catal_git(hedef.y + 0.10, (0.25 + hedef.y * 0.5) * hiz)
	await yol_izle(global_position, ileri * 0.4, Vector3(hedef.x, 0, birak_z), ileri * 0.4, 0.7 * hiz, false)
	# Arka siraya itilir, on siraya oldugu yerde birakilir
	balya.reparent(dunya, true)
	var t := balya.create_tween()
	t.tween_property(balya, "global_position", Vector3(hedef.x, hedef.y + 0.02, hedef.z), 0.15 + absf(balya.global_position.z - hedef.z) * 0.28 * hiz).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(balya, "rotation", Vector3.ZERO, 0.15)
	t.tween_property(balya, "global_position:y", hedef.y, 0.08)
	await t.finished
	Efekt.toz(dunya, hedef, 0.5, 10)
	await yol_izle(global_position, Vector3(0, 0, 0.8), Vector3(hedef.x, 0, birak_z + 1.25), Vector3(0, 0, 0.5), 0.6 * hiz, true)
	_catal_git(0.12, 0.5)
	await yol_izle(global_position, ileri * 0.2, Yerler.FORKLIFT_PARK, ileri * 0.3, 0.7 * hiz, false)
	rotation.y = PI
	mesgul = false

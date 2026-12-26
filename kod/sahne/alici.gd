class_name Alici
extends Kamyon
## Alici kamyonu: yolda durur, satilanlar kasasina atlar, gider.

const RENK := Color(0.24, 0.40, 0.62)
const DURAK_X := 0.6
const Z := 11.7

var _yuk := 0


func _ready() -> void:
	add_child(MakineModeli.kamyon(RENK).dugum())
	add_child(MakineModeli.acik_kasa(RENK).dugum())
	visible = false


func gel() -> void:
	_yuk = 0
	visible = true
	await yol_izle(Vector3(26, 0, Z), Vector3(-8, 0, 0), Vector3(DURAK_X, 0, Z), Vector3(-5, 0, 0), 1.9, false, Tween.TRANS_QUAD)


## Bir dugumu kasaya atar.
func yukle(d: Node3D, gecikme: float) -> void:
	var i := _yuk
	_yuk += 1
	var yer := Vector3(((i % 3) - 1) * 0.55, 1.15 + int(i / 21) * 0.4, 0.55 + (int(i / 3) % 7) * 0.58)
	var bas := d.global_transform
	d.reparent(self, true)
	var yerel_bas := d.transform
	var t := d.create_tween()
	t.tween_interval(gecikme)
	t.tween_method(func(x: float) -> void:
		var o := yerel_bas.origin.lerp(yer, x)
		o.y += sin(x * PI) * 3.0
		d.transform = Transform3D(yerel_bas.basis.rotated(Vector3.UP, x * 2.0), o), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)


func git() -> void:
	await yol_izle(global_position, Vector3(-4, 0, 0), Vector3(-32, 0, Z), Vector3(-6, 0, 0), 2.0, false, Tween.TRANS_QUAD)
	visible = false
	for c in get_children():
		if c.get_index() >= 2:
			c.queue_free()

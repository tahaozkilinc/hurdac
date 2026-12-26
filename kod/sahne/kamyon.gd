class_name Kamyon
extends Node3D
## Cekici ve alici kamyonunun ortak hareketi. Orijin arka uctadir, on taraf +Z.

signal vardi


## Noktalardan gecen yumusak bir yolu izler. geri ise kamyon geri geri gider.
func yol_izle(bas: Vector3, bas_yon: Vector3, son: Vector3, son_yon: Vector3, sure: float, geri: bool, gecis: Tween.TransitionType = Tween.TRANS_SINE) -> void:
	var egri := Curve3D.new()
	egri.bake_interval = 0.1
	egri.add_point(bas, Vector3.ZERO, bas_yon)
	egri.add_point(son, -son_yon, Vector3.ZERO)
	var boy := egri.get_baked_length()
	var t := create_tween()
	t.tween_method(func(x: float) -> void:
		var d := x * boy
		var a := egri.sample_baked(maxf(0.0, d - 0.15))
		var b := egri.sample_baked(minf(boy, d + 0.15))
		global_position = egri.sample_baked(d)
		var yon := (a - b) if geri else (b - a)
		if yon.length_squared() > 0.0001:
			rotation.y = atan2(yon.x, yon.z)
		# Toprak yolda hafif sarsilma
		rotation.z = sin(d * 5.0) * 0.006, 0.0, 1.0, sure).set_trans(gecis).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	rotation.z = 0.0
	vardi.emit()

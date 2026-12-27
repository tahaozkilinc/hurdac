class_name Efekt
extends RefCounted
## Kisa omurlu parcaciklar. CPU parcaciklari: eski telefon surucularinda da ayni calisir.

static var _kup: BoxMesh


static func _patlama(kok: Node, yer: Vector3, adet: int, renk: Color, boy: float, hiz: float, omur: float, yercekimi: float, yayilma: float = 180.0, yon: Vector3 = Vector3.UP) -> CPUParticles3D:
	if _kup == null:
		_kup = BoxMesh.new()
		_kup.size = Vector3.ONE
	var p := CPUParticles3D.new()
	p.mesh = _kup
	var m := StandardMaterial3D.new()
	m.albedo_color = renk
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p.material_override = m
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = adet
	p.one_shot = true
	p.explosiveness = 0.95
	p.lifetime = omur
	p.direction = yon
	p.spread = yayilma
	p.initial_velocity_min = hiz * 0.4
	p.initial_velocity_max = hiz
	p.gravity = Vector3(0, -yercekimi, 0)
	p.scale_amount_min = boy * 0.5
	p.scale_amount_max = boy
	p.angle_min = 0.0
	p.angle_max = 180.0
	var egri := Curve.new()
	egri.add_point(Vector2(0, 1))
	egri.add_point(Vector2(0.6, 0.8))
	egri.add_point(Vector2(1, 0))
	p.scale_amount_curve = egri
	kok.add_child(p)
	p.global_position = yer
	p.finished.connect(p.queue_free)
	p.emitting = true
	return p


static func kivilcim(kok: Node, yer: Vector3, adet: int = 10) -> void:
	_patlama(kok, yer, adet, Color(1.0, 0.82, 0.35), 0.05, 3.2, 0.45, 7.0)


static func toz(kok: Node, yer: Vector3, genislik: float = 0.5, adet: int = 14) -> void:
	var p := _patlama(kok, yer, adet, Color(0.80, 0.72, 0.60), 0.24, 1.3, 0.8, -0.4, 80.0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(genislik, 0.05, genislik)


static func cam_kirigi(kok: Node, yer: Vector3) -> void:
	var p := _patlama(kok, yer, 46, Color(0.72, 0.90, 0.95), 0.10, 4.6, 0.9, 9.0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.7, 0.2, 1.2)


static func parilti(kok: Node, yer: Vector3) -> void:
	_patlama(kok, yer, 14, Color(1.0, 0.93, 0.60), 0.08, 2.6, 0.55, 2.0)


static func sicrama(kok: Node, yer: Vector3, renk: Color, adet: int = 24) -> void:
	_patlama(kok, yer, adet, renk, 0.12, 3.6, 0.8, 9.0, 70.0)


static func duman(kok: Node, yer: Vector3) -> void:
	_patlama(kok, yer, 4, Color(0.62, 0.62, 0.64), 0.42, 1.1, 1.6, -0.9, 25.0)

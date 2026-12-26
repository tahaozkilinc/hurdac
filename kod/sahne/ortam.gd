class_name Ortam
extends RefCounted
## Isik ve hava. Tek yonlu isik + sabit ortam isigi: orta seviye telefonda ucuz.


static func kur(kok: Node3D) -> void:
	var o := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.66, 0.80, 0.90)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.66, 0.74, 0.92)
	e.ambient_light_energy = 0.58
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	o.environment = e
	kok.add_child(o)
	var g := DirectionalLight3D.new()
	g.name = "Gunes"
	g.rotation_degrees = Vector3(-50, 62, 0)
	g.light_color = Color(1.0, 0.93, 0.80)
	g.light_energy = 0.86
	g.shadow_enabled = true
	g.shadow_opacity = 0.78
	g.shadow_bias = 0.06
	g.shadow_normal_bias = 2.2
	g.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	g.directional_shadow_max_distance = 62.0
	kok.add_child(g)

extends Node3D
## Gelistirme araci: sahayi ve modelleri dizip ekran goruntusu alir.
## godot res://testler/vitrin.tscn -- cikti.png genel|pres|kamyon|usta


func _ready() -> void:
	var arg := OS.get_cmdline_user_args()
	var gorunum := arg[1] if arg.size() > 1 else "genel"
	Ortam.kur(self)
	var t0 := Time.get_ticks_msec()
	add_child(SahaModeli.kur())
	print("saha ms ", Time.get_ticks_msec() - t0)
	_koy(MakineModeli.vagonet(), Yerler.SOKUM)
	_koy(MakineModeli.pres_govde(), Yerler.PRES)
	_koy(MakineModeli.pres_plaka(), Yerler.PRES + Vector3(0, 2.3, 0))
	_koy(MakineModeli.pres_yan_duvar(true), Yerler.PRES + Vector3(1.28, 0.32, 0))
	_koy(MakineModeli.pres_yan_duvar(false), Yerler.PRES + Vector3(-1.28, 0.32, 0)).rotation.y = PI
	_koy(MakineModeli.pres_kapak(), Yerler.PRES + Vector3(0, 0.32, -2.45)).rotation.y = PI
	_koy(MakineModeli.ruloban(), Yerler.PRES)
	_koy(MakineModeli.raf(), Yerler.RAF)
	for i in 3:
		_koy(MakineModeli.varil(Color.html(["#e8a33a", "#3a2a1c", "#3fc48a"][i])), Yerler.VARILLER + Vector3(i * 0.75, 0, 0))
	_koy(MakineModeli.motor_vinci(), Yerler.VINC_PARK)
	for i in 3:
		_koy(MakineModeli.balya(Color.html(["#b8433a", "#3f6f9e", "#d9a13b"][i]), i + 3), Yerler.BALYA_ALANI + Vector3(-1.5 + i * 1.35, 0, 0))
	var kmy := _koy(MakineModeli.kamyon(Color(0.86, 0.48, 0.16)), Yerler.CEKICI_BOSALTMA)
	kmy.add_child(MakineModeli.tepe_lambasi().dugum())
	var kasa := MakineModeli.kayar_kasa(Color(0.86, 0.48, 0.16)).dugum()
	kasa.position = Vector3(0, 0.95, 0)
	kmy.add_child(kasa)
	var kmy2 := _koy(MakineModeli.kamyon(Color(0.25, 0.42, 0.62)), Yerler.ALICI_DURAK + Vector3(8, 0, 0))
	kmy2.rotation.y = -PI / 2
	kmy2.add_child(MakineModeli.acik_kasa(Color(0.25, 0.42, 0.62)).dugum())
	var u: Dictionary = UstaModeli.kur()
	u["kok"].position = Vector3(2.0, 0, 0.6)
	u["kok"].rotation.y = -PI / 2
	u["kol_sag"].rotation.x = -1.2
	add_child(u["kok"])
	var m := AracModeli.arac_malzemesi(Color("#b8433a"), 0.45)
	var a := Node3D.new()
	a.position = Yerler.SOKUM + Vector3(0, Yerler.VAGONET_Y, 0)
	add_child(a)
	var d := MeshInstance3D.new()
	d.mesh = AracModeli.govde()
	d.material_override = m
	a.add_child(d)
	for kimlik: String in AracModeli.YERLESIM:
		if kimlik.begins_with("kapi_on") and gorunum == "usta":
			continue
		var p := MeshInstance3D.new()
		p.mesh = AracModeli.parca(kimlik)
		p.material_override = m
		a.add_child(p)
	var k := Camera3D.new()
	k.keep_aspect = Camera3D.KEEP_WIDTH
	k.fov = 20
	add_child(k)
	var hedef := Vector3(-0.6, 0, -2.0)
	var uzak := 40.0
	var yaw := 30.0
	match gorunum:
		"pres":
			hedef = Yerler.PRES + Vector3(0, 1.4, 0)
			uzak = 24.0
		"kamyon":
			hedef = Vector3(1, 1.0, 7)
			uzak = 26.0
		"usta":
			hedef = Vector3(0.6, 0.9, 0.4)
			uzak = 14.0
			yaw = 45.0
	var y := deg_to_rad(yaw)
	var e := deg_to_rad(40.0)
	k.look_at_from_position(hedef + Vector3(sin(y) * cos(e), sin(e), cos(y) * cos(e)) * uzak, hedef)
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("cizim cagrisi ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " ucgen ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_viewport().get_texture().get_image().save_png(arg[0])
	get_tree().quit()


func _koy(k: Kalip, yer: Vector3) -> MeshInstance3D:
	var d := k.dugum()
	d.position = yer
	add_child(d)
	return d

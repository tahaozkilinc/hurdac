extends Node3D
## Gelistirme araci: sahayi ve modelleri dizip ekran goruntusu alir.
## godot res://testler/vitrin.tscn -- cikti.png genel|pres|kamyon|usta|<yukseltme adi> <seviye>


func _ready() -> void:
	var arg := OS.get_cmdline_user_args()
	var gorunum := arg[1] if arg.size() > 1 else "genel"
	Ortam.kur(self)
	var t0 := Time.get_ticks_msec()
	add_child(SahaModeli.kur())
	print("saha ms ", Time.get_ticks_msec() - t0)
	_koy(MakineModeli.vagonet(), Yerler.SOKUM)
	var seviye := int(arg[2]) if arg.size() > 2 else 0
	var ek := Ekipman.new()
	add_child(ek)
	var is_ := Isletme.new(1)
	for ad: String in Veri.yukseltmeler():
		is_.seviyeler[ad] = mini(seviye, Isletme.seviye_listesi(ad).size() - 1)
		ek.kur(ad, is_.seviyeler[ad])
	for m: String in is_.metaller:
		is_.metaller[m] = is_.kasa_kapasitesi(m) * 0.7
	ek.kasalari_doldur(is_)
	var pas := AracModeli.arac_malzemesi(Color("#3f6f9e"), 0.4)
	for i in is_.raf_kapasitesi():
		var kimlik: String = AracModeli.YERLESIM.keys()[(i * 7) % AracModeli.YERLESIM.size()]
		var pr := Arac.parca_yap("binek", kimlik, pas)
		add_child(pr)
		ek.raf.yerlestir(pr, AracModeli.YERLESIM[kimlik]["disari"], i, true)
	for i in is_.balya_kapasitesi():
		_koy(MakineModeli.balya(Color.html(["#b8433a", "#3f6f9e", "#d9a13b"][i % 3]), i + 3), Yerler.balya_yeri(i))
	for i in 3:
		_koy(MakineModeli.varil(Color.html(["#e8a33a", "#3a2a1c", "#3fc48a"][i])), Yerler.VARILLER + Vector3(i * 0.75, 0, 0))
	_koy(MakineModeli.motor_vinci(), Yerler.VINC_PARK).rotation.y = Yerler.VINC_ACI
	var kmy := _koy(MakineModeli.kamyon(Cekici.RENK), Yerler.CEKICI_BOSALTMA)
	kmy.add_child(MakineModeli.tepe_lambasi().dugum())
	var kasa := MakineModeli.kayar_kasa(Cekici.RENK).dugum()
	kasa.position = Vector3(0, 0.95, 0)
	kmy.add_child(kasa)
	var kmy2 := _koy(MakineModeli.kamyon(Color(0.25, 0.42, 0.62)), Yerler.ALICI_DURAK + Vector3(8, 0, 0))
	kmy2.rotation.y = -PI / 2
	kmy2.add_child(MakineModeli.acik_kasa(Color(0.25, 0.42, 0.62)).dugum())
	var u: Dictionary = UstaModeli.kur()
	u["alet"].mesh = EkipmanModeli.el_aleti(mini(seviye, 3)).mesh()
	u["kok"].position = Vector3(1.55, 0, 0.6)
	u["kok"].rotation.y = -PI / 2
	u["kol_sag"].rotation.x = -1.2
	add_child(u["kok"])
	var m := AracModeli.arac_malzemesi(Color("#b8433a"), 0.45)
	var a := Arac.new()
	a.position = Yerler.SOKUM + Vector3(0, Yerler.VAGONET_Y, 0)
	add_child(a)
	ek.lift.kaldir(a, true)
	var d := MeshInstance3D.new()
	d.mesh = AracTurleri.govde("binek")
	d.material_override = m
	a.add_child(d)
	for kimlik: String in AracModeli.YERLESIM:
		if kimlik.begins_with("kapi_on") and gorunum == "usta":
			continue
		var p := MeshInstance3D.new()
		p.mesh = AracTurleri.parca("binek", kimlik)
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
		_:
			if Veri.yukseltmeler().has(gorunum):
				hedef = ek.bakis(gorunum)["hedef"]
				uzak = ek.bakis(gorunum)["uzaklik"]
				yaw = ek.bakis(gorunum)["yaw"]
	var y := deg_to_rad(yaw)
	var e := deg_to_rad(40.0)
	k.look_at_from_position(hedef + Vector3(sin(y) * cos(e), sin(e), cos(y) * cos(e)) * uzak, hedef)
	# Bekleme karelerini cizmez; --fixed-fps ile calistirilmali, GPU parcacigi eklenirse kaldirilmali
	RenderingServer.render_loop_enabled = false
	for i in 40:
		await get_tree().process_frame
	RenderingServer.render_loop_enabled = true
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

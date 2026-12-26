extends Node3D
## Uygulama ikonunu oyunun kendi modellerinden uretir (saydam on plan + duz zemin).
func _ready() -> void:
	Ortam.kur(self)
	get_viewport().transparent_bg = true
	for i in 2:
		var b := MakineModeli.balya(Color.html(["#3f6f9e", "#5d8a5a"][i]), 21 + i).dugum()
		b.scale = Vector3(1.7, 1.25, 1.55)
		b.position = Vector3(0, 0, 1.08 - i * 2.16)
		add_child(b)
	var m := AracModeli.arac_malzemesi(Color("#d8402f"), 0.30)
	var a := Node3D.new()
	a.position = Vector3(0, 0.86, 0)
	a.rotation = Vector3(-0.05, 0, 0.04)
	add_child(a)
	var g := MeshInstance3D.new()
	g.mesh = AracTurleri.govde("binek")
	g.material_override = m
	a.add_child(g)
	for kimlik: String in AracModeli.YERLESIM:
		var p := MeshInstance3D.new()
		p.mesh = AracTurleri.parca("binek", kimlik)
		p.material_override = m
		a.add_child(p)
	var k := Camera3D.new()
	k.fov = 18
	add_child(k)
	k.look_at_from_position(Vector3(12.5, 8.0, 13.0), Vector3(0, 1.10, 0))
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0])
	get_tree().quit()

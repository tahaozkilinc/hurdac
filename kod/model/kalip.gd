class_name Kalip
extends RefCounted
## Kod ile low-poly model ureten yardimci. Duz golgeli ucgenleri ve kose renklerini biriktirir,
## tek bir ArrayMesh verir; boylece bir model tek cizim cagrisina iner.

var _k := PackedVector3Array()
var _r := PackedColorArray()

static var _ortak: StandardMaterial3D


## Butun duz renkli modellerin paylastigi malzeme.
static func malzeme() -> StandardMaterial3D:
	if _ortak == null:
		_ortak = StandardMaterial3D.new()
		_ortak.vertex_color_use_as_albedo = true
		_ortak.vertex_color_is_srgb = true
		_ortak.roughness = 0.82
	return _ortak


static func acik(renk: Color, oran: float) -> Color:
	var s := renk.lightened(oran) if oran >= 0.0 else renk.darkened(-oran)
	s.a = renk.a
	return s


## Ucgeni, verilen dis yone bakacak sekilde ekler.
func ucgen(a: Vector3, b: Vector3, c: Vector3, renk: Color, disari: Vector3) -> void:
	_k.push_back(a)
	if (b - a).cross(c - a).dot(disari) > 0.0:
		_k.push_back(c)
		_k.push_back(b)
	else:
		_k.push_back(b)
		_k.push_back(c)
	_r.push_back(renk)
	_r.push_back(renk)
	_r.push_back(renk)


func dortgen(a: Vector3, b: Vector3, c: Vector3, d: Vector3, renk: Color, disari: Vector3) -> void:
	ucgen(a, b, c, renk, disari)
	ucgen(a, c, d, renk, disari)


## Iki yuzu de gorunen ince dortgen.
func cift_dortgen(a: Vector3, b: Vector3, c: Vector3, d: Vector3, renk: Color) -> void:
	var n := (b - a).cross(c - a)
	dortgen(a, b, c, d, renk, n)
	dortgen(a, b, c, d, renk, -n)


func kutu(merkez: Vector3, boyut: Vector3, renk: Color, pah: float = 0.0, yon: Basis = Basis.IDENTITY) -> void:
	var h := boyut * 0.5
	var p := minf(pah, minf(h.x, minf(h.y, h.z)) * 0.9)
	if p <= 0.0:
		for eksen in 3:
			for isaret: float in [-1.0, 1.0]:
				var n := Vector3.ZERO
				n[eksen] = isaret
				var u := Vector3.ZERO
				u[(eksen + 1) % 3] = h[(eksen + 1) % 3]
				var w := Vector3.ZERO
				w[(eksen + 2) % 3] = h[(eksen + 2) % 3]
				var m := n * h[eksen]
				dortgen(merkez + yon * (m - u - w), merkez + yon * (m + u - w), merkez + yon * (m + u + w), merkez + yon * (m - u + w), renk, yon * n)
		return
	# Pahli kutu: 6 yuz + 12 kenar + 8 kose
	var ic := h - Vector3(p, p, p)
	var parlak := acik(renk, 0.10)
	for eksen in 3:
		var e1 := (eksen + 1) % 3
		var e2 := (eksen + 2) % 3
		for isaret: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[eksen] = isaret
			var koseler: Array[Vector3] = []
			for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var q := Vector3.ZERO
				q[eksen] = isaret * h[eksen]
				q[e1] = s.x * ic[e1]
				q[e2] = s.y * ic[e2]
				koseler.append(merkez + yon * q)
			dortgen(koseler[0], koseler[1], koseler[2], koseler[3], renk, yon * n)
		for s1: float in [-1.0, 1.0]:
			for s2: float in [-1.0, 1.0]:
				var nk := Vector3.ZERO
				nk[e1] = s1
				nk[e2] = s2
				var a := Vector3.ZERO
				a[eksen] = -ic[eksen]
				a[e1] = s1 * h[e1]
				a[e2] = s2 * ic[e2]
				var b := a
				b[eksen] = ic[eksen]
				var c := b
				c[e1] = s1 * ic[e1]
				c[e2] = s2 * h[e2]
				var d := c
				d[eksen] = -ic[eksen]
				dortgen(merkez + yon * a, merkez + yon * b, merkez + yon * c, merkez + yon * d, parlak, yon * nk)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				var s := Vector3(sx, sy, sz)
				ucgen(
					merkez + yon * (Vector3(h.x, ic.y, ic.z) * s),
					merkez + yon * (Vector3(ic.x, h.y, ic.z) * s),
					merkez + yon * (Vector3(ic.x, ic.y, h.z) * s), parlak, yon * s)


## Iki nokta arasinda silindir veya kesik koni.
func silindir(a: Vector3, b: Vector3, ra: float, rb: float, dilim: int, renk: Color, kapak_rengi: Color = Color(0, 0, 0, -1)) -> void:
	var eksen := (b - a).normalized()
	var yan := eksen.cross(Vector3.UP if absf(eksen.y) < 0.9 else Vector3.RIGHT).normalized()
	var ust := yan.cross(eksen).normalized()
	var kapak := renk if kapak_rengi.a < 0.0 else kapak_rengi
	for i in dilim:
		var t0 := TAU * i / dilim
		var t1 := TAU * (i + 1) / dilim
		var d0 := yan * cos(t0) + ust * sin(t0)
		var d1 := yan * cos(t1) + ust * sin(t1)
		dortgen(a + d0 * ra, a + d1 * ra, b + d1 * rb, b + d0 * rb, renk, d0 + d1 + eksen * (ra - rb) * 0.5)
		if ra > 0.001:
			ucgen(a, a + d0 * ra, a + d1 * ra, kapak, -eksen)
		if rb > 0.001:
			ucgen(b, b + d0 * rb, b + d1 * rb, kapak, eksen)


## Ince cubuk (kutu kesitli), iki nokta arasinda.
func cubuk(a: Vector3, b: Vector3, en: float, renk: Color, yukseklik: float = -1.0) -> void:
	var z := (b - a).normalized()
	var x := z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized()
	var y := x.cross(z).normalized()
	kutu((a + b) * 0.5, Vector3(en, yukseklik if yukseklik > 0.0 else en, a.distance_to(b)), renk, 0.0, Basis(x, y, -z))


## Kapali bir poligonu (delik yok, icbukey olabilir) verilen eksen boyunca kalinlastirir.
## eksen 0: poligon (z, y) duzleminde; 1: (x, z); 2: (x, y).
## d0 ic yuz, d1 dis yuz; pah dis yuzun kenarini kirar.
func levha(poligon: PackedVector2Array, eksen: int, d0: float, d1: float, renk: Color, pah: float = 0.0, ic_renk: Color = Color(0, 0, 0, -1)) -> void:
	var ucgenler := Geometry2D.triangulate_polygon(poligon)
	if ucgenler.is_empty():
		push_error("Poligon ucgenlenemedi")
		return
	var n := poligon.size()
	var saat := Geometry2D.is_polygon_clockwise(poligon)
	var isaret := signf(d1 - d0)
	var ic := renk if ic_renk.a < 0.0 else ic_renk
	var dis_pol := PackedVector2Array()
	var normaller := PackedVector2Array()
	for i in n:
		var kenar := (poligon[(i + 1) % n] - poligon[i]).normalized()
		normaller.append(Vector2(kenar.y, -kenar.x) * (-1.0 if saat else 1.0))
	for i in n:
		var ort := normaller[i] + normaller[(i - 1 + n) % n]
		var boy := maxf(ort.length_squared() * 0.5, 0.35)
		dis_pol.append(poligon[i] - ort / boy * pah)
	var ara := d1 - isaret * pah
	var disari := _esle(Vector2.ZERO, eksen, isaret) - _esle(Vector2.ZERO, eksen, 0.0)
	for i in range(0, ucgenler.size(), 3):
		var a := ucgenler[i]
		var b := ucgenler[i + 1]
		var c := ucgenler[i + 2]
		ucgen(_esle(dis_pol[a], eksen, d1), _esle(dis_pol[b], eksen, d1), _esle(dis_pol[c], eksen, d1), renk, disari)
		ucgen(_esle(poligon[a], eksen, d0), _esle(poligon[b], eksen, d0), _esle(poligon[c], eksen, d0), ic, -disari)
	for i in n:
		var j := (i + 1) % n
		var yon := _esle(normaller[i], eksen, 0.0)
		dortgen(_esle(poligon[i], eksen, d0), _esle(poligon[j], eksen, d0), _esle(poligon[j], eksen, ara), _esle(poligon[i], eksen, ara), ic, yon)
		if pah > 0.0:
			dortgen(_esle(poligon[i], eksen, ara), _esle(poligon[j], eksen, ara), _esle(dis_pol[j], eksen, d1), _esle(dis_pol[i], eksen, d1), acik(renk, 0.08), yon + disari)


static func _esle(p: Vector2, eksen: int, d: float) -> Vector3:
	match eksen:
		0:
			return Vector3(d, p.y, p.x)
		1:
			return Vector3(p.x, d, p.y)
	return Vector3(p.x, p.y, d)


## Uzun kenarlari boler; ezilme ve sekillendirme icin yeterli kose saglar.
## Bolme yalnizca kenar uzunluguna bagli oldugu icin komsu ucgenler arasinda catlak olusmaz.
func bol(en_uzun: float) -> void:
	var sinir := en_uzun * en_uzun
	var yk := PackedVector3Array()
	var yr := PackedColorArray()
	var yigin: Array[Vector3] = []
	for i in range(0, _k.size(), 3):
		yigin.append_array([_k[i], _k[i + 1], _k[i + 2]])
		var renk := _r[i]
		while not yigin.is_empty():
			var c: Vector3 = yigin.pop_back()
			var b: Vector3 = yigin.pop_back()
			var a: Vector3 = yigin.pop_back()
			var ab := a.distance_squared_to(b)
			var bc := b.distance_squared_to(c)
			var ca := c.distance_squared_to(a)
			var en := maxf(ab, maxf(bc, ca))
			if en <= sinir:
				yk.push_back(a)
				yk.push_back(b)
				yk.push_back(c)
				yr.push_back(renk)
				yr.push_back(renk)
				yr.push_back(renk)
			elif en == ab:
				var m := (a + b) * 0.5
				yigin.append_array([a, m, c, m, b, c])
			elif en == bc:
				var m := (b + c) * 0.5
				yigin.append_array([a, b, m, a, m, c])
			else:
				var m := (c + a) * 0.5
				yigin.append_array([a, b, m, m, b, c])
	_k = yk
	_r = yr


## Butun koselere bir fonksiyon uygular (ornegin tavana dogru daralma).
func donustur(f: Callable) -> void:
	for i in _k.size():
		_k[i] = f.call(_k[i])


func kaydir(t: Transform3D) -> void:
	_k = t * _k


func ekle(diger: Kalip, t: Transform3D = Transform3D.IDENTITY) -> void:
	_k.append_array(t * diger._k)
	_r.append_array(diger._r)


func ucgen_sayisi() -> int:
	return _k.size() / 3


func mesh(ozel_malzeme: Material = null) -> ArrayMesh:
	var n := PackedVector3Array()
	n.resize(_k.size())
	for i in range(0, _k.size(), 3):
		var dik := (_k[i + 2] - _k[i]).cross(_k[i + 1] - _k[i]).normalized()
		n[i] = dik
		n[i + 1] = dik
		n[i + 2] = dik
	var diziler := []
	diziler.resize(Mesh.ARRAY_MAX)
	diziler[Mesh.ARRAY_VERTEX] = _k
	diziler[Mesh.ARRAY_NORMAL] = n
	diziler[Mesh.ARRAY_COLOR] = _r
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, diziler)
	m.surface_set_material(0, ozel_malzeme if ozel_malzeme != null else malzeme())
	return m


func dugum(ozel_malzeme: Material = null) -> MeshInstance3D:
	var d := MeshInstance3D.new()
	d.mesh = mesh(ozel_malzeme)
	return d

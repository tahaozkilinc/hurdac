class_name UstaModeli
extends RefCounted
## Hurda ustasi (ileride isciler de bu modeli kullanir). Eklemler ayri dugum: kod ile canlandirilir.

const TEN := Color(0.86, 0.64, 0.49)
const BOT := Color(0.20, 0.16, 0.14)


static func kur(tulum: Color = Color(0.20, 0.36, 0.60), baret: Color = Color(0.98, 0.76, 0.18)) -> Dictionary:
	var kok := Node3D.new()
	var e := {"kok": kok}
	var g := Kalip.new()
	g.kutu(Vector3(0, 0.90, 0), Vector3(0.44, 0.22, 0.28), tulum, 0.05)
	g.kutu(Vector3(0, 1.17, 0), Vector3(0.50, 0.42, 0.30), Color(0.84, 0.80, 0.70), 0.06)
	g.kutu(Vector3(0, 1.12, 0.10), Vector3(0.34, 0.34, 0.14), tulum, 0.03)
	for s: float in [-1.0, 1.0]:
		g.kutu(Vector3(s * 0.13, 1.30, 0.02), Vector3(0.07, 0.22, 0.32), tulum)
	g.kutu(Vector3(0, 0.99, 0), Vector3(0.47, 0.06, 0.31), Color(0.32, 0.22, 0.15))
	g.kutu(Vector3(0.25, 0.93, 0.05), Vector3(0.08, 0.16, 0.16), Color(0.42, 0.29, 0.18), 0.02)
	e["govde"] = _ekle(kok, g, Vector3(0, 0, 0))
	var b := Kalip.new()
	b.kutu(Vector3(0, 0.16, 0), Vector3(0.30, 0.30, 0.28), TEN, 0.06)
	b.kutu(Vector3(0, 0.13, 0.16), Vector3(0.07, 0.08, 0.06), Kalip.acik(TEN, -0.08))
	b.kutu(Vector3(0, 0.075, 0.15), Vector3(0.20, 0.05, 0.05), Color(0.25, 0.18, 0.13), 0.01)
	for s: float in [-1.0, 1.0]:
		b.kutu(Vector3(s * 0.07, 0.19, 0.141), Vector3(0.035, 0.045, 0.01), Color(0.12, 0.10, 0.10))
		b.kutu(Vector3(s * 0.07, 0.235, 0.143), Vector3(0.08, 0.018, 0.012), Color(0.25, 0.18, 0.13))
		b.kutu(Vector3(s * 0.16, 0.16, 0), Vector3(0.04, 0.08, 0.07), TEN)
	b.silindir(Vector3(0, 0.28, 0), Vector3(0, 0.38, 0), 0.20, 0.17, 12, baret)
	b.silindir(Vector3(0, 0.38, 0), Vector3(0, 0.44, 0), 0.17, 0.07, 12, Kalip.acik(baret, 0.1))
	b.kutu(Vector3(0, 0.285, 0.17), Vector3(0.28, 0.025, 0.14), baret)
	b.kutu(Vector3(0, 0.40, 0), Vector3(0.05, 0.08, 0.34), Kalip.acik(baret, -0.08), 0.01)
	e["bas"] = _ekle(kok, b, Vector3(0, 1.38, 0))
	for s: float in [-1.0, 1.0]:
		var ad := "sol" if s > 0.0 else "sag"
		var kol := Kalip.new()
		kol.kutu(Vector3(0, -0.13, 0), Vector3(0.13, 0.28, 0.14), Color(0.84, 0.80, 0.70), 0.03)
		kol.kutu(Vector3(0, -0.34, 0), Vector3(0.10, 0.18, 0.11), TEN, 0.02)
		kol.kutu(Vector3(0, -0.46, 0), Vector3(0.13, 0.12, 0.13), Color(0.74, 0.42, 0.20), 0.03)
		if ad == "sag":
			# Buyuk boru anahtari: kol uzatilinca one bakar
			kol.cubuk(Vector3(0, -0.46, 0.03), Vector3(0, -0.84, 0.06), 0.05, Color(0.72, 0.16, 0.12))
			kol.kutu(Vector3(0, -0.88, 0.09), Vector3(0.06, 0.10, 0.17), AracModeli.CELIK, 0.01)
			kol.kutu(Vector3(0, -0.97, 0.15), Vector3(0.06, 0.10, 0.05), AracModeli.CELIK, 0.01)
			kol.kutu(Vector3(0, -0.95, 0.03), Vector3(0.06, 0.07, 0.05), AracModeli.CELIK, 0.01)
		e["kol_" + ad] = _ekle(kok, kol, Vector3(s * 0.31, 1.34, 0))
		var bacak := Kalip.new()
		bacak.kutu(Vector3(0, -0.32, 0), Vector3(0.17, 0.62, 0.20), tulum, 0.03)
		bacak.kutu(Vector3(0, -0.74, 0.03), Vector3(0.18, 0.20, 0.30), BOT, 0.04)
		e["bacak_" + ad] = _ekle(kok, bacak, Vector3(s * 0.115, 0.84, 0))
	return e


static func _ekle(kok: Node3D, k: Kalip, yer: Vector3) -> MeshInstance3D:
	var d := k.dugum()
	d.position = yer
	kok.add_child(d)
	return d

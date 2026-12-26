class_name Grafik
extends Control
## Kucuk fiyat grafigi. Yatay cizgi normal fiyattir (oran 1).

var degerler: Array = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func goster(yeni: Array) -> void:
	degerler = yeni
	queue_redraw()


func _draw() -> void:
	draw_style_box(Stil.kutu(Color(0.08, 0.09, 0.12), 12, 0, 0), Rect2(Vector2.ZERO, size))
	if degerler.size() < 2:
		return
	var a := Piyasa.ayar()
	var alt := float(a["en_dusuk_oran"])
	var ust := float(a["en_yuksek_oran"])
	var y := func(o: float) -> float: return lerpf(size.y - 7.0, 7.0, (o - alt) / (ust - alt))
	draw_dashed_line(Vector2(8, y.call(1.0)), Vector2(size.x - 8, y.call(1.0)), Color(1, 1, 1, 0.28), 2.0, 7.0)
	var noktalar := PackedVector2Array()
	for i in degerler.size():
		noktalar.append(Vector2(lerpf(9.0, size.x - 12.0, float(i) / (degerler.size() - 1)), y.call(degerler[i])))
	var renk := Stil.fiyat_rengi(degerler[-1])
	draw_polyline(noktalar, renk, 4.0, true)
	draw_circle(noktalar[-1], 6.5, renk, true, -1.0, true)

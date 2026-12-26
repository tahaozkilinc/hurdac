class_name Isaretler
extends Control
## Sokulebilir parcalarin ve sivi tapalarinin ustundeki yuvarlak isaretler.

const YARICAP := 46.0
const DOKUNMA := 105.0

## Her biri: {kimlik, tur: parca|sivi|kilit|arac, yer: Vector2, alt: String, oran: float, renk: Color}
var liste: Array[Dictionary] = []
var tutulan := ""

var _ikonlar := {}
var _t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ad: String in ["anahtar", "damla", "kilit"]:
		_ikonlar[ad] = Stil.ikon(ad)


func goster(yeni: Array[Dictionary]) -> void:
	liste = yeni
	# Ust uste binen isaretleri hafifce ayir
	for tekrar in 3:
		for i in liste.size():
			for j in range(i + 1, liste.size()):
				var v: Vector2 = liste[j]["yer"] - liste[i]["yer"]
				var d := v.length()
				if d < 112.0:
					var it := (v / d if d > 0.1 else Vector2.RIGHT) * (112.0 - d) * 0.5
					liste[i]["yer"] -= it
					liste[j]["yer"] += it
	queue_redraw()


## Dokunulan yere en yakin isaret; yoksa bos sozluk.
func bul(yer: Vector2) -> Dictionary:
	var en := DOKUNMA
	var sonuc := {}
	for i in liste:
		var d := yer.distance_to(i["yer"])
		if d < en:
			en = d
			sonuc = i
	return sonuc


func _process(delta: float) -> void:
	_t += delta


func _draw() -> void:
	for i in liste:
		var yer: Vector2 = i["yer"]
		var tut: bool = i["kimlik"] == tutulan
		if tutulan != "" and not tut:
			continue
		if tut:
			# Parmak altta kalan parcayi kapatmasin: yalnizca genis bir ilerleme halkasi
			draw_arc(yer, 104, 0, TAU, 48, Color(0.10, 0.12, 0.16, 0.55), 22.0, true)
			draw_arc(yer, 104, -PI / 2, -PI / 2 + TAU * i["oran"], 48, Color(0.45, 0.9, 0.4), 16.0, true)
			continue
		var kilit: bool = i["tur"] == "kilit"
		var r := YARICAP * (1.0 + 0.05 * sin(_t * 4.0 + yer.x * 0.01))
		draw_circle(yer + Vector2(0, 5), r + 5, Color(0, 0, 0, 0.25), true, -1.0, true)
		draw_circle(yer, r + 4, Color(1, 1, 1, 0.95 if not kilit else 0.4), true, -1.0, true)
		draw_circle(yer, r - 2, Color(0.15, 0.17, 0.22), true, -1.0, true)
		if i["tur"] == "sivi":
			draw_circle(yer, r - 9, i["renk"], true, -1.0, true)
		if i["oran"] > 0.0:
			draw_arc(yer, r + 1, -PI / 2, -PI / 2 + TAU * i["oran"], 40, Stil.SARI, 11.0, true)
		var ik: Texture2D = _ikonlar["damla" if i["tur"] == "sivi" else ("kilit" if kilit else "anahtar")]
		var b := r * 1.05
		draw_texture_rect(ik, Rect2(yer - Vector2(b, b) * 0.5, Vector2(b, b)), false, Color(1, 1, 1, 0.55 if kilit else 1.0))
		if i["alt"] != "":
			var f := Stil.kalin()
			var en := f.get_string_size(i["alt"], HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x
			var kutu := Rect2(yer + Vector2(-en * 0.5 - 12, r - 8), Vector2(en + 24, 35))
			draw_style_box(_etiket_kutusu(), kutu)
			draw_string(f, kutu.position + Vector2(12, 27), i["alt"], HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color(0.13, 0.11, 0.06))


static var _etiket: StyleBoxFlat


static func _etiket_kutusu() -> StyleBoxFlat:
	if _etiket == null:
		_etiket = Stil.kutu(Stil.SARI, 16, 0, 0)
	return _etiket

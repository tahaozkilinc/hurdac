class_name DokunmaAlani
extends Control
## 3B sahneye giden dokunuslari toplar. Tek parmakla oynanir; dugmeler bu alanin ustundedir.

signal basildi(yer: Vector2)
signal suruklendi(yer: Vector2, fark: Vector2)
signal birakildi(yer: Vector2, kisa_dokunus: bool)

const ESIK := 22.0

var _bas := Vector2.ZERO
var _uzadi := false
var _basili := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(olay: InputEvent) -> void:
	if olay is InputEventMouseButton and olay.button_index == MOUSE_BUTTON_LEFT:
		if olay.pressed:
			_bas = olay.position
			_uzadi = false
			_basili = true
			basildi.emit(olay.position)
		elif _basili:
			_basili = false
			birakildi.emit(olay.position, not _uzadi)
	elif olay is InputEventMouseMotion and _basili:
		if not _uzadi and olay.position.distance_to(_bas) > ESIK:
			_uzadi = true
		if _uzadi:
			suruklendi.emit(olay.position, olay.relative)


func _notification(ne: int) -> void:
	# Uygulama arkaya atilirsa parmak birakilmis sayilir
	if (ne == NOTIFICATION_APPLICATION_FOCUS_OUT or ne == NOTIFICATION_APPLICATION_PAUSED) and _basili:
		_basili = false
		birakildi.emit(_bas, false)

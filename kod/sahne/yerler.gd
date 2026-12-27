class_name Yerler
extends RefCounted
## Sahadaki sabit noktalar tek yerde dursun: modeller, hareketler ve kamera ayni olculeri kullanir.
## Burun yonu +Z (yola dogru), sahanin arkasi -Z.

const VAGONET_Y := 0.32
const SOKUM := Vector3(0, 0, 0)
const PRES := Vector3(0, 0, -8.5)
const RAF := Vector3(-6.2, 0, 0.2)
const BALYA_ALANI := Vector3(-4.6, 0, -8.5)
const VARILLER := Vector3(3.0, 0, -3.7)
const VINC_PARK := Vector3(4.1, 0, 3.5)
const VINC_ACI := 0.3
const ALETLER := Vector3(5.5, 0, 0.6)
const SIVI_UNITESI := Vector3(5.5, 0, -1.9)
const KASALAR: Array[Vector3] = [Vector3(4.1, 0, 5.3), Vector3(5.5, 0, 5.3), Vector3(6.9, 0, 5.3)]
const TOPLAMA := Vector3(3.9, 0, 7.9)
const FORKLIFT_PARK := Vector3(-3.6, 0, -4.9)
## Ikinci raf, birincinin on tarafinda (Raf dugumunun uzayinda).
const IKINCI_RAF := Vector3(0, 0, 6.5)
const USTA_PARK := Vector3(2.4, 0, 1.9)
const CEKICI_BOSALTMA := Vector3(0, 0, 3.7)
## Oyuncunun kendi cekicisi arsanin sagindaki cepte durur; burnu yola bakar.
const CEKICI_PARK := Vector3(9.9, 0, 1.6)
const YOL_Z := 12.6
const ALICI_DURAK := Vector3(-1.2, 0, 11.6)
const SAHA_X := 7.6
## Shredder alininca arsa sola dogru buyur.
const SAHA_GENIS := 17.8
const SHREDDER := Vector3(-13.6, 0, -8.6)
const KEPCE := Vector3(-9.6, 0, -8.6)
const AYIRICI := Vector3(-13.6, 0, -1.7)
## Hat kurulunca metal kasalari ayiricinin agizlarina tasinir.
const HAT_KASALAR: Array[Vector3] = [Vector3(-11.5, 0, 0.5), Vector3(-13.6, 0, 1.9), Vector3(-15.7, 0, 0.5)]
## Ocak genis arsanin on solunda, ikinci hurdalik cekici cebinin saginda.
const FIRIN := Vector3(-15.0, 0, 6.2)
const SUBE := Vector3(20.6, 0, -1.0)
const SUBE_YARI := Vector2(5.6, 7.0)
const PRESCI := Vector3(3.0, 0, -5.6)
const SATISCI := Vector3(2.9, 0, 6.4)
const SOKUMCU_PARK := Vector3(-2.5, 0, 2.4)
const SAHA_ARKA := -13.0
const SAHA_ON := 9.0


## Balyanin istifteki yeri: her katta 6 balya, once arka sira dolar.
static func balya_yeri(i: int) -> Vector3:
	var j := i % 6
	return Vector3(-4.35 - (j % 3) * 1.18, (i / 6) * 0.73, BALYA_ALANI.z + (-0.85 if j < 3 else 0.85))

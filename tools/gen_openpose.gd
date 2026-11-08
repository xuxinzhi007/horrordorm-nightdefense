extends SceneTree

## 标准 openpose 18 点骨架（带 NECK），limbSeq / 颜色严格按 openpose 渲染约定（BGR→RGB）。
## ControlNet control_v11p_sd15_openpose 按这套格式训练。

const OUT_DIR := "D:/xuxinzhi/ComfyUI_windows_portable_nvidia/ComfyUI_windows_portable/ComfyUI/input"
const W := 512
const H := 768

## openpose 18 点（下标）
const NOSE := 0
const NECK := 1
const R_SHO := 2
const R_ELB := 3
const R_WRI := 4
const L_SHO := 5
const L_ELB := 6
const L_WRI := 7
const R_HIP := 8
const R_KNE := 9
const R_ANK := 10
const L_HIP := 11
const L_KNE := 12
const L_ANK := 13
const R_EYE := 14
const L_EYE := 15
const R_EAR := 16
const L_EAR := 17

## openpose limbSeq（0-indexed）
const LIMBS := [
	[NECK, R_SHO], [NECK, L_SHO], [R_SHO, R_ELB], [R_ELB, R_WRI],
	[L_SHO, L_ELB], [L_ELB, L_WRI],
	[NECK, R_HIP], [R_HIP, R_KNE], [R_KNE, R_ANK],
	[NECK, L_HIP], [L_HIP, L_KNE], [L_KNE, L_ANK],
	[NECK, NOSE], [NOSE, R_EYE], [R_EYE, R_EAR],
	[NOSE, L_EYE], [L_EYE, L_EAR],
]

## openpose colors（BGR），转 RGB：Color(b, g, r)
const LIMB_BGR := [
	[255, 0, 0], [255, 85, 0], [255, 170, 0], [255, 255, 0],
	[170, 255, 0], [85, 255, 0],
	[0, 255, 0], [0, 255, 85], [0, 255, 170],
	[0, 255, 255], [0, 170, 255], [0, 85, 255],
	[0, 0, 255], [85, 0, 255], [170, 0, 255],
	[255, 0, 255], [255, 0, 170],
]


func _initialize() -> void:
	## 头部共用（正面）
	var face := {
		NOSE: Vector2(256, 108), R_EYE: Vector2(248, 102), L_EYE: Vector2(264, 102),
		R_EAR: Vector2(238, 106), L_EAR: Vector2(274, 106),
	}
	const NECK_P := Vector2(256, 148)

	var poses := {
		## ---- 走路 4 帧 ----
		"walk0": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(298, 228), L_ELB: Vector2(214, 228),
			R_WRI: Vector2(302, 290), L_WRI: Vector2(210, 290),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(276, 505), L_KNE: Vector2(236, 505),
			R_ANK: Vector2(279, 640), L_ANK: Vector2(233, 640),
		}),
		"walk1": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(294, 226), L_ELB: Vector2(218, 232),
			R_WRI: Vector2(312, 262), L_WRI: Vector2(232, 286),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(258, 512), L_KNE: Vector2(262, 498),
			R_ANK: Vector2(228, 655), L_ANK: Vector2(288, 632),
		}),
		"walk2": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(298, 228), L_ELB: Vector2(214, 228),
			R_WRI: Vector2(304, 290), L_WRI: Vector2(208, 290),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(270, 502), L_KNE: Vector2(244, 508),
			R_ANK: Vector2(262, 632), L_ANK: Vector2(254, 646),
		}),
		"walk3": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(218, 232), L_ELB: Vector2(294, 226),
			R_WRI: Vector2(232, 286), L_WRI: Vector2(312, 262),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(262, 498), L_KNE: Vector2(258, 512),
			R_ANK: Vector2(288, 632), L_ANK: Vector2(228, 655),
		}),
		## ---- 攻击 3 帧（右手为主：举剑 -> 劈下 -> 收势）----
		"atk0": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(304, 190), L_ELB: Vector2(222, 224),
			R_WRI: Vector2(318, 126), L_WRI: Vector2(232, 282),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(280, 508), L_KNE: Vector2(232, 502),
			R_ANK: Vector2(290, 628), L_ANK: Vector2(224, 638),
		}),
		"atk1": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(306, 238), L_ELB: Vector2(216, 240),
			R_WRI: Vector2(338, 312), L_WRI: Vector2(206, 306),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(284, 514), L_KNE: Vector2(228, 496),
			R_ANK: Vector2(300, 632), L_ANK: Vector2(214, 630),
		}),
		"atk2": _p(face, {
			R_SHO: Vector2(282, 158), L_SHO: Vector2(230, 158),
			R_ELB: Vector2(298, 232), L_ELB: Vector2(214, 232),
			R_WRI: Vector2(322, 294), L_WRI: Vector2(210, 292),
			R_HIP: Vector2(272, 385), L_HIP: Vector2(240, 385),
			R_KNE: Vector2(278, 508), L_KNE: Vector2(234, 502),
			R_ANK: Vector2(286, 634), L_ANK: Vector2(226, 638),
		}),
	}

	var report := []
	for pose_name in poses:
		var pts: Dictionary = poses[pose_name]
		pts[NECK] = NECK_P
		var img := Image.create(W, H, false, Image.FORMAT_RGB8)
		img.fill(Color.BLACK)
		for i in LIMBS.size():
			var a: Vector2 = pts.get(LIMBS[i][0], Vector2.ZERO)
			var b: Vector2 = pts.get(LIMBS[i][1], Vector2.ZERO)
			if a == Vector2.ZERO or b == Vector2.ZERO:
				continue
			var c: Array = LIMB_BGR[i]
			var col := Color(c[2] / 255.0, c[1] / 255.0, c[0] / 255.0)
			_draw_limb(img, a, b, col)
		for k in pts:
			_draw_point(img, pts[k], Color(1, 1, 1))
		var path: String = OUT_DIR + "/pose_" + pose_name + ".png"
		img.save_png(path)
		report.append(pose_name)
	print("[RESULT]" + String(JSON.stringify({"poses": report})))
	quit(0)


func _p(face: Dictionary, body: Dictionary) -> Dictionary:
	var out := face.duplicate()
	for k in body:
		out[k] = body[k]
	return out


func _draw_limb(img: Image, a: Vector2, b: Vector2, col: Color) -> void:
	var steps := int(a.distance_to(b) / 2.0) + 1
	for i in steps + 1:
		var t: float = float(i) / float(steps)
		var p := a.lerp(b, t)
		var r := 8.0
		for dy in range(-int(r), int(r) + 1):
			for dx in range(-int(r), int(r) + 1):
				if Vector2(dx, dy).length() <= r:
					img.set_pixel(int(p.x) + dx, int(p.y) + dy, col)


func _draw_point(img: Image, p: Vector2, col: Color) -> void:
	var r := 10.0
	for dy in range(-int(r), int(r) + 1):
		for dx in range(-int(r), int(r) + 1):
			if Vector2(dx, dy).length() <= r:
				img.set_pixel(int(p.x) + dx, int(p.y) + dy, col)

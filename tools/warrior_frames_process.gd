extends SceneTree

## 战士序列帧后处理：
## 1) flood fill 抠白/浅色背景（去掉背景装饰）
## 2) bbox 裁剪
## 3) 统一 512x768 画布：水平居中 + 脚底对齐（走路动画不跳动的前提）
## 4) webp q92 -> Assets/characters/warrior_frames/

const SRC := "D:/xuxinzhi/ComfyUI_windows_portable_nvidia/ComfyUI_windows_portable/ComfyUI/output/mcp"
const DST := "res://Assets/characters/warrior_frames"
const CANVAS := Vector2i(512, 768)
const WHITE_DIST := 0.115

## 帧名 -> ComfyUI 文件 id
const FRAMES := {
	"idle": "83",
	"walk0": "84",
	"walk1": "85",
	"walk2": "86",
	"walk3": "87",
	"atk0": "88",
	"atk1": "89",
	"atk2": "89",  # 占位，见下
}


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DST))
	var report := []
	for frame in FRAMES:
		var img := Image.new()
		var err := img.load_png_from_buffer(FileAccess.get_file_as_bytes(SRC + "/comfyui-mcp_000" + FRAMES[frame] + "_.png"))
		if err != OK:
			report.append({"frame": frame, "error": err})
			continue
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		_flood_clear_white(img)
		var rect := _content_rect(img)
		if rect.size.x < 8:
			report.append({"frame": frame, "error": "empty"})
			continue
		var piece := img.get_region(rect)
		# 统一画布：脚底对齐 + 水平居中
		var out := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
		var ox := int((CANVAS.x - piece.get_width()) * 0.5)
		var oy := CANVAS.y - piece.get_height() - 6
		out.blend_rect(piece, Rect2i(0, 0, piece.get_width(), piece.get_height()), Vector2i(ox, maxi(0, oy)))
		var path: String = ProjectSettings.globalize_path(DST + "/" + frame + ".webp")
		var werr := out.save_webp(path, true, 0.92)
		report.append({
			"frame": frame,
			"src": [rect.size.x, rect.size.y],
			"err": werr,
			"bytes": FileAccess.get_file_as_bytes(path).size() if werr == OK else 0,
		})
	print("[RESULT]" + String(JSON.stringify({"report": report})))
	quit(0)


func _flood_clear_white(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var visited := PackedByteArray()
	visited.resize(w * h)
	var stack: Array[int] = []
	for x in w:
		for y in [0, h - 1]:
			var i: int = y * w + x
			if visited[i] == 0:
				visited[i] = 1
				stack.append(i)
	for y in h:
		for x in [0, w - 1]:
			var i: int = y * w + x
			if visited[i] == 0:
				visited[i] = 1
				stack.append(i)
	while not stack.is_empty():
		var cur: int = stack.pop_back()
		var cx := cur % w
		var cy := int(cur / w)
		var c := img.get_pixel(cx, cy)
		var dist := sqrt(pow(c.r - 1.0, 2.0) + pow(c.g - 1.0, 2.0) + pow(c.b - 1.0, 2.0))
		if dist < WHITE_DIST:
			img.set_pixel(cx, cy, Color(c.r, c.g, c.b, 0.0))
			for nb in [cur - 1, cur + 1, cur - w, cur + w]:
				if nb < 0 or nb >= w * h or visited[nb] != 0:
					continue
				if absi((nb % w) - cx) > 1:
					continue
				visited[nb] = 1
				stack.append(nb)


func _content_rect(img: Image) -> Rect2i:
	var w := img.get_width()
	var h := img.get_height()
	var minx := w
	var maxx := -1
	var miny := h
	var maxy := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a > 0.02:
				minx = mini(minx, x)
				maxx = maxi(maxx, x)
				miny = mini(miny, y)
				maxy = maxi(maxy, y)
	if maxx < 0:
		return Rect2i(0, 0, 0, 0)
	return Rect2i(minx, miny, maxx - minx + 1, maxy - miny + 1)

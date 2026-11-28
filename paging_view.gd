extends Control
const UiTheme = preload("res://ui_theme.gd")

var info: Dictionary = {}
var step := 0
var font: Font

func _ready():
	custom_minimum_size = Vector2(700, 290)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_diagram(data: Dictionary, current_step: int):
	info = data
	step = current_step
	queue_redraw()

func _draw():
	if font == null or not info.get("ok", false): return
	var size_y = 29.0
	var top = 38.0
	var lx = 14.0
	var cx = size.x * 0.36
	var rx = size.x * 0.72
	draw_string(font, Vector2(lx, 20), "程序页面", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_SECONDARY))
	draw_string(font, Vector2(cx, 20), "页表：页 → 页框", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_SECONDARY))
	draw_string(font, Vector2(rx, 20), "物理内存页框", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_SECONDARY))
	for n in info.page_count:
		var y = top + n * size_y
		var chosen = n == info.page and step >= 1
		var p_box = StyleBoxFlat.new()
		p_box.bg_color = Color(UiTheme.SEM_WARN_BG) if chosen else Color(UiTheme.SEM_SUCCESS_BG)
		p_box.border_color = Color("d97706") if chosen else Color(UiTheme.SEM_SUCCESS_BORDER)
		p_box.set_border_width_all(2 if chosen else 1)
		p_box.set_corner_radius_all(6)
		draw_style_box(p_box, Rect2(lx, y, 108, 24))
		draw_string(font, Vector2(lx + 10, y + 17), "页 %d" % n, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_PRIMARY))

		var table_hl = chosen and step >= 2
		var t_box = StyleBoxFlat.new()
		t_box.bg_color = Color(UiTheme.SEM_WARN_BG) if table_hl else Color(UiTheme.SEM_INFO_BG)
		t_box.border_color = Color("d97706") if table_hl else Color(UiTheme.SEM_INFO_BORDER)
		t_box.set_border_width_all(2 if table_hl else 1)
		t_box.set_corner_radius_all(6)
		draw_style_box(t_box, Rect2(cx, y, 152, 24))
		draw_string(font, Vector2(cx + 12, y + 17), "%d      →      %d" % [n, info.mapping[n]], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_PRIMARY))

		if chosen and step >= 1:
			_draw_bezier_arrow(Vector2(lx + 112, y + 12), Vector2(cx - 4, y + 12), Color("d97706"))
		if table_hl:
			var target_y = top + info.frame * size_y + 12.0
			_draw_bezier_arrow(Vector2(cx + 156, y + 12), Vector2(rx - 5, target_y), Color("d97706"))
	for frame in info.frame_count:
		var y = top + frame * size_y
		var selected = frame == info.frame and step >= 2
		var index = info.mapping.find(frame)
		var f_box = StyleBoxFlat.new()
		f_box.bg_color = Color(UiTheme.SEM_WARN_BG) if selected else (Color(UiTheme.SEM_INFO_BG) if index >= 0 else Color(UiTheme.BG_SUBTLE))
		f_box.border_color = Color("d97706") if selected else (Color(UiTheme.SEM_INFO_BORDER) if index >= 0 else Color(UiTheme.BORDER_SUBTLE))
		f_box.set_border_width_all(2 if selected else 1)
		f_box.set_corner_radius_all(6)
		draw_style_box(f_box, Rect2(rx, y, 156, 24))
		var text = "框 %d   %s" % [frame, ("页 %d" % index) if index >= 0 else "空闲"]
		draw_string(font, Vector2(rx + 10, y + 17), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_PRIMARY))

func _draw_bezier_arrow(start: Vector2, end: Vector2, col: Color):
	var dx = absf(end.x - start.x) * 0.48
	var c1 = start + Vector2(dx, 0)
	var c2 = end - Vector2(dx, 0)
	var pts: PackedVector2Array = []
	var steps_n := 16
	for i in steps_n + 1:
		var t = float(i) / float(steps_n)
		pts.append(start.bezier_interpolate(c1, c2, end, t))
	draw_polyline(pts, col, 2.2, true)
	draw_line(end, end + Vector2(-7, -4), col, 2.2, true)
	draw_line(end, end + Vector2(-7, 4), col, 2.2, true)

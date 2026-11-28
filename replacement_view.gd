extends Control
const UiTheme = preload("res://ui_theme.gd")

var font: Font
var data: Dictionary = {}
var shown := 0

func _ready():
	custom_minimum_size = Vector2(720, 250)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_grid(value: Dictionary, count: int):
	data = value
	shown = count
	queue_redraw()

func _draw():
	if font == null or not data.get("ok", false): return
	var left = 88.0
	var top = 46.0
	var count = data.events.size()
	var width = minf(60.0, (size.x - left - 12.0) / count)
	draw_string(font, Vector2(6, 30), "访问页号", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_SECONDARY))
	for frame in data.frame_count:
		draw_string(font, Vector2(6, top + frame * 30 + 19), "页框 %d" % frame, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_SECONDARY))
	for i in count:
		var x = left + i * width
		var seen = i < shown
		draw_string(font, Vector2(x + 10, 30), str(data.references[i]) if seen else "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_PRIMARY) if seen else Color(UiTheme.INK_MUTED))
		for frame in data.frame_count:
			var y = top + frame * 30
			var value = data.events[i].frames[frame]
			var selected = seen and i == shown - 1 and frame == data.events[i].frame
			var cell_box = StyleBoxFlat.new()
			cell_box.bg_color = Color(UiTheme.SEM_WARN_BG) if selected else (Color(UiTheme.SEM_SUCCESS_BG) if seen else Color(UiTheme.BG_SUBTLE))
			cell_box.border_color = Color("d97706") if selected else (Color(UiTheme.SEM_SUCCESS_BORDER) if seen else Color(UiTheme.BORDER_SUBTLE))
			cell_box.set_border_width_all(2 if selected else 1)
			cell_box.set_corner_radius_all(6)
			draw_style_box(cell_box, Rect2(x, y, width - 4, 26))
			if seen and value >= 0:
				draw_string(font, Vector2(x + 10, y + 18), str(value), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_PRIMARY))
		if seen:
			var is_fault = data.events[i].fault
			var badge_y = top + data.frame_count * 30 + 6
			var badge = StyleBoxFlat.new()
			badge.bg_color = Color(UiTheme.SEM_DANGER_BG if is_fault else UiTheme.SEM_SUCCESS_BG)
			badge.border_color = Color(UiTheme.SEM_DANGER_BORDER if is_fault else UiTheme.SEM_SUCCESS_BORDER)
			badge.set_border_width_all(1)
			badge.set_corner_radius_all(5)
			draw_style_box(badge, Rect2(x + 2, badge_y, minf(width - 8, 28.0), 22))
			var outcome = "缺" if is_fault else "中"
			draw_string(font, Vector2(x + 9, badge_y + 16), outcome, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(UiTheme.SEM_DANGER_INK if is_fault else UiTheme.SEM_SUCCESS_INK))

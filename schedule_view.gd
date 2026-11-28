extends Control
const UiTheme = preload("res://ui_theme.gd")

var font: Font
var data: Dictionary = {}
var shown := 0

const PROC_PALETTE = [
	["dbeafe", "3b82f6", "1e40af"],
	["d1fae5", "10b981", "065f46"],
	["ede9fe", "8b5cf6", "5b21b6"],
	["ffedd5", "f97316", "9a3412"],
	["fce7f3", "ec4899", "9d174d"],
	["cffafe", "06b6d4", "155e75"]
]

func _ready():
	custom_minimum_size = Vector2(720, 152)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_timeline(value: Dictionary, count: int):
	data = value
	shown = count
	queue_redraw()

func _proc_colors(id: String) -> Array:
	var idx := 0
	if id.length() >= 2 and id.substr(1).is_valid_int():
		idx = maxi(0, int(id.substr(1)) - 1) % PROC_PALETTE.size()
	return PROC_PALETTE[idx]

func _draw():
	if font == null or not data.get("ok", false): return
	var events: Array = data.events
	if events.is_empty(): return
	var end: float = events.back().end
	if end <= 0: return
	var left = 12.0
	var width = size.x - 30.0
	draw_string(font, Vector2(left, 22), "CPU 调度时间线（从左到右）", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(UiTheme.INK_SECONDARY))
	draw_line(Vector2(left, 102), Vector2(left + width, 102), Color(UiTheme.BORDER_DEFAULT), 1.5)
	for i in events.size():
		var event = events[i]
		var x = left + width * event.start / end
		var w = width * (event.end - event.start) / end
		var seen = i < shown
		var is_current = i == shown - 1
		var bg = Color(UiTheme.BG_SUBTLE)
		var border = Color(UiTheme.BORDER_SUBTLE)
		var text_col = Color(UiTheme.INK_MUTED)
		var bw := 1
		if seen:
			if event.kind == "idle":
				bg = Color(UiTheme.BG_MUTED)
				border = Color("cbd5e1")
				text_col = Color(UiTheme.INK_SECONDARY)
			else:
				var pal = _proc_colors(event.id)
				bg = Color(pal[0])
				border = Color(pal[1])
				text_col = Color(pal[2])
		if is_current:
			bg = bg.lerp(Color(UiTheme.SEM_WARN_BG), 0.35)
			border = Color("d97706")
			bw = 2
		var box = StyleBoxFlat.new()
		box.bg_color = bg
		box.border_color = border
		box.set_border_width_all(bw)
		box.set_corner_radius_all(6)
		draw_style_box(box, Rect2(x + 1, 42, maxf(w - 2, 2.0), 50))
		if w > 30:
			var name = "空闲" if event.kind == "idle" else event.id
			draw_string(font, Vector2(x + 8, 72), name, HORIZONTAL_ALIGNMENT_LEFT, maxf(0.0, w - 12), 14, text_col)
		if w > 34 or i == 0:
			draw_line(Vector2(x, 98), Vector2(x, 106), Color(UiTheme.INK_MUTED), 1.0)
			draw_string(font, Vector2(x, 123), str(event.start), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(UiTheme.INK_MUTED))
	draw_line(Vector2(left + width, 98), Vector2(left + width, 106), Color(UiTheme.INK_MUTED), 1.0)
	draw_string(font, Vector2(left + width - 14, 123), str(events.back().end), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(UiTheme.INK_MUTED))

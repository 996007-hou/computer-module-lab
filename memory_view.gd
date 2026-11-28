extends Control
signal released(index: int)
const UiTheme = preload("res://ui_theme.gd")

var segments: Array = []
var focus_index := -1
var candidate_index := -1
var hover_index := -1
var font: Font
var unit := "MB"
var hitboxes: Array = []
var focus_intensity := 1.0
var focus_tween: Tween

func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(620, 248)

func highlight(index: int):
	focus_index = index
	if focus_tween: focus_tween.kill()
	focus_intensity = 0.25
	focus_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	focus_tween.tween_property(self, "focus_intensity", 1.0, 0.4)

func _process(_delta):
	if focus_tween and focus_tween.is_running(): queue_redraw()

func _draw():
	if font == null: return
	draw_string(font, Vector2(8, 18), "低地址  0", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(UiTheme.INK_MUTED))
	draw_string(font, Vector2(size.x - 84, 18), "高地址 →", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(UiTheme.INK_MUTED))
	hitboxes.clear()
	var total := 0.0
	for seg in segments: total += seg.size
	if total <= 0: return
	var usable := size.x - 16.0
	var x := 8.0
	var y := 54.0
	var height := 108.0

	# Top ruler baseline
	draw_line(Vector2(x, y - 8), Vector2(x + usable, y - 8), Color(UiTheme.BORDER_DEFAULT), 1.5)
	var last_tick_x := -999.0
	for i in segments.size():
		var seg = segments[i]
		var width: float = usable * seg.size / total
		var rect = Rect2(x, y, maxf(width - 2.0, 2.0), height)
		hitboxes.append(Rect2(x, y, width, height))

		var fill = Color(UiTheme.SEM_SUCCESS_BG) if seg.free else Color(UiTheme.SEM_INFO_BG)
		var edge = Color(UiTheme.SEM_SUCCESS_BORDER) if seg.free else Color(UiTheme.SEM_INFO_BORDER)
		var bw := 1.5
		if i == candidate_index:
			fill = Color("d1fae5")
			edge = Color("059669")
			bw = 2.0
		if i == hover_index and not seg.free:
			fill = Color("dbeafe")
			edge = Color(UiTheme.ACCENT_PRIMARY)
			bw = 2.0
		if i == focus_index:
			fill = fill.lerp(Color(UiTheme.SEM_WARN_BG), focus_intensity)
			edge = Color("d97706")
			bw = 2.5

		var box = StyleBoxFlat.new()
		box.bg_color = fill
		box.border_color = edge
		box.set_border_width_all(roundi(bw))
		box.set_corner_radius_all(8)
		draw_style_box(box, rect)

		if x - last_tick_x >= 48.0:
			draw_line(Vector2(x, y - 11), Vector2(x, y - 5), Color(UiTheme.INK_MUTED), 1.0)
			if i > 0:
				draw_string(font, Vector2(x - 12, y - 14), _fmt(seg.start), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(UiTheme.INK_MUTED))
			last_tick_x = x

		if width >= 58:
			var caption = "空闲" if seg.free else seg.name
			draw_string(font, Vector2(x + 10, y + 38), caption, HORIZONTAL_ALIGNMENT_LEFT, max(0, width - 16), 15, Color(UiTheme.INK_PRIMARY))
			draw_string(font, Vector2(x + 10, y + 64), _fmt(seg.size) + " " + unit, HORIZONTAL_ALIGNMENT_LEFT, max(0, width - 16), 13, Color(UiTheme.INK_SECONDARY))
			if i == candidate_index and width >= 86:
				draw_string(font, Vector2(x + 10, y + 90), "★ 算法选中", HORIZONTAL_ALIGNMENT_LEFT, max(0, width - 16), 12, Color(UiTheme.SEM_SUCCESS_INK))
		x += width

	draw_line(Vector2(x, y - 11), Vector2(x, y - 5), Color(UiTheme.INK_MUTED), 1.0)
	draw_string(font, Vector2(x - 36, y - 14), _fmt(int(total)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(UiTheme.INK_MUTED))

	var ly := 184.0
	_draw_legend_item(8.0, ly, Color(UiTheme.SEM_SUCCESS_BG), Color(UiTheme.SEM_SUCCESS_BORDER), "空闲分区")
	_draw_legend_item(118.0, ly, Color(UiTheme.SEM_INFO_BG), Color(UiTheme.SEM_INFO_BORDER), "已分配（点击回收）")
	_draw_legend_item(284.0, ly, Color("d1fae5"), Color("059669"), "算法选中")
	_draw_legend_item(394.0, ly, Color(UiTheme.SEM_WARN_BG), Color("d97706"), "当前检查")

func _draw_legend_item(x: float, y: float, fill: Color, border: Color, text: String):
	var swatch = StyleBoxFlat.new()
	swatch.bg_color = fill
	swatch.border_color = border
	swatch.set_border_width_all(1)
	swatch.set_corner_radius_all(3)
	draw_style_box(swatch, Rect2(x, y, 12, 12))
	draw_string(font, Vector2(x + 18, y + 11), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(UiTheme.INK_SECONDARY))

func index_at(pos: Vector2) -> int:
	for i in hitboxes.size():
		if hitboxes[i].has_point(pos): return i
	return -1

func _gui_input(event):
	if event is InputEventMouseMotion:
		var i = index_at(event.position)
		if i != hover_index:
			hover_index = i
			queue_redraw()
		tooltip_text = "地址 %s–%s %s · %s · %s %s" % [_fmt(segments[i].start), _fmt(segments[i].start + segments[i].size), unit, "空闲" if segments[i].free else "已占用（点击回收）", _fmt(segments[i].size), unit] if i >= 0 else ""
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var i = index_at(event.position)
		if i >= 0 and not segments[i].free: released.emit(i)

func _fmt(value: int) -> String:
	var magnitude = absi(value)
	var whole = floori(float(magnitude) / 10.0)
	var frac = magnitude % 10
	return ("-" if value < 0 else "") + str(whole) + ("." + str(frac) if frac else "")

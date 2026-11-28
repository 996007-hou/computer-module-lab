class_name UiTheme
extends RefCounted

const BG_CANVAS = "f3f6fa"
const BG_SURFACE = "ffffff"
const BG_SUBTLE = "f8fafc"
const BG_MUTED = "f1f5f9"
const BORDER_DEFAULT = "dce4ee"
const BORDER_SUBTLE = "e2e8f0"
const BORDER_HOVER = "93b4dc"

const INK_PRIMARY = "1e293b"
const INK_SECONDARY = "475569"
const INK_MUTED = "64748b"

const ACCENT_PRIMARY = "2563eb"
const ACCENT_HOVER = "1d4ed8"
const ACCENT_PRESSED = "1e40af"

const SEM_SUCCESS_BG = "ecfdf5"
const SEM_SUCCESS_BORDER = "6ee7b7"
const SEM_SUCCESS_INK = "047857"

const SEM_INFO_BG = "eff6ff"
const SEM_INFO_BORDER = "93c5fd"
const SEM_INFO_INK = "1d4ed8"

const SEM_WARN_BG = "fffbeb"
const SEM_WARN_BORDER = "fcd34d"
const SEM_WARN_INK = "b45309"

const SEM_DANGER_BG = "fef2f2"
const SEM_DANGER_BORDER = "fca5a5"
const SEM_DANGER_INK = "b91c1c"

const CHAPTER_COLORS = {
	1: {"accent": "475569", "bg": "f1f5f9", "border": "cbd5e1", "ink": "334155"},
	2: {"accent": "2563eb", "bg": "eff6ff", "border": "bfdbfe", "ink": "1d4ed8"},
	3: {"accent": "d97706", "bg": "fffbeb", "border": "fde68a", "ink": "b45309"},
	4: {"accent": "0284c7", "bg": "f0f9ff", "border": "bae6fd", "ink": "0369a1"},
	5: {"accent": "e11d48", "bg": "fff1f2", "border": "fecdd3", "ink": "be123c"},
	6: {"accent": "0d9488", "bg": "f0fdfa", "border": "99f6e4", "ink": "0f766e"},
	7: {"accent": "4f46e5", "bg": "eef2ff", "border": "c7d2fe", "ink": "4338ca"},
	8: {"accent": "7c3aed", "bg": "f5f3ff", "border": "ddd6fe", "ink": "6d28d9"},
	9: {"accent": "059669", "bg": "ecfdf5", "border": "a7f3d0", "ink": "047857"}
}

static func create_default_font() -> SystemFont:
	var f = SystemFont.new()
	f.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "SimHei"])
	return f

static func style_box(fill: String, border: String, radius: int = 10, border_w: int = 1, pad_x: int = 12, pad_y: int = 8, shadow_size: int = 0) -> StyleBoxFlat:
	var box = StyleBoxFlat.new()
	box.bg_color = Color(fill)
	box.border_color = Color(border)
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	if shadow_size > 0:
		box.shadow_color = Color(0.06, 0.12, 0.22, 0.06)
		box.shadow_size = shadow_size
		box.shadow_offset = Vector2(0, 3)
	return box

static func build_theme(font: Font = null) -> Theme:
	var theme = Theme.new()
	theme.default_font = font if font != null else create_default_font()
	theme.default_font_size = 16

	theme.set_color("font_color", "Label", Color(INK_PRIMARY))

	theme.set_color("font_color", "Button", Color(INK_PRIMARY))
	theme.set_color("font_hover_color", "Button", Color(ACCENT_HOVER))
	theme.set_color("font_pressed_color", "Button", Color(ACCENT_PRESSED))
	theme.set_color("font_focus_color", "Button", Color(ACCENT_HOVER))
	theme.set_color("font_hover_pressed_color", "Button", Color(ACCENT_PRESSED))
	theme.set_color("font_disabled_color", "Button", Color(INK_SECONDARY))

	theme.set_stylebox("normal", "Button", style_box(BG_SURFACE, BORDER_DEFAULT, 9, 1, 14, 8))
	theme.set_stylebox("hover", "Button", style_box(SEM_INFO_BG, BORDER_HOVER, 9, 1, 14, 8))
	theme.set_stylebox("pressed", "Button", style_box("dbeafe", ACCENT_PRIMARY, 9, 1, 14, 8))
	theme.set_stylebox("focus", "Button", style_box("00000000", ACCENT_PRIMARY, 9, 2, 14, 8))
	theme.set_stylebox("disabled", "Button", style_box(BG_MUTED, BORDER_SUBTLE, 9, 1, 14, 8))

	theme.set_color("font_color", "OptionButton", Color(INK_PRIMARY))
	theme.set_color("font_hover_color", "OptionButton", Color(ACCENT_HOVER))
	theme.set_color("font_pressed_color", "OptionButton", Color(ACCENT_PRESSED))
	theme.set_color("font_focus_color", "OptionButton", Color(ACCENT_HOVER))
	theme.set_color("font_hover_pressed_color", "OptionButton", Color(ACCENT_PRESSED))
	theme.set_color("font_disabled_color", "OptionButton", Color(INK_SECONDARY))
	theme.set_stylebox("normal", "OptionButton", style_box(BG_SURFACE, BORDER_DEFAULT, 9, 1, 12, 8))
	theme.set_stylebox("hover", "OptionButton", style_box(SEM_INFO_BG, BORDER_HOVER, 9, 1, 12, 8))
	theme.set_stylebox("pressed", "OptionButton", style_box("dbeafe", ACCENT_PRIMARY, 9, 1, 12, 8))
	theme.set_stylebox("focus", "OptionButton", style_box("00000000", ACCENT_PRIMARY, 9, 2, 12, 8))
	theme.set_stylebox("disabled", "OptionButton", style_box(BG_MUTED, BORDER_SUBTLE, 9, 1, 12, 8))

	theme.set_color("font_color", "CheckButton", Color(INK_PRIMARY))
	theme.set_color("font_hover_color", "CheckButton", Color(ACCENT_HOVER))
	theme.set_color("font_pressed_color", "CheckButton", Color(ACCENT_PRESSED))
	theme.set_color("font_focus_color", "CheckButton", Color(ACCENT_HOVER))
	theme.set_color("font_hover_pressed_color", "CheckButton", Color(ACCENT_PRESSED))
	theme.set_color("font_disabled_color", "CheckButton", Color(INK_SECONDARY))

	theme.set_color("font_color", "LineEdit", Color(INK_PRIMARY))
	theme.set_color("font_placeholder_color", "LineEdit", Color(INK_SECONDARY))
	theme.set_color("font_uneditable_color", "LineEdit", Color(INK_SECONDARY))
	theme.set_color("font_selected_color", "LineEdit", Color(INK_PRIMARY))
	theme.set_color("selection_color", "LineEdit", Color("bfdbfe"))
	theme.set_color("caret_color", "LineEdit", Color(ACCENT_PRIMARY))
	theme.set_stylebox("normal", "LineEdit", style_box(BG_SURFACE, BORDER_DEFAULT, 8, 1, 10, 7))
	theme.set_stylebox("focus", "LineEdit", style_box(BG_SURFACE, ACCENT_PRIMARY, 8, 2, 10, 7))
	theme.set_stylebox("read_only", "LineEdit", style_box(BG_MUTED, BORDER_SUBTLE, 8, 1, 10, 7))

	var scroll_grabber = style_box("cbd5e1", "cbd5e1", 4, 0, 2, 2)
	var scroll_grabber_hl = style_box("94a3b8", "94a3b8", 4, 0, 2, 2)
	var scroll_track = style_box(BG_SUBTLE, BG_SUBTLE, 4, 0, 2, 2)
	theme.set_stylebox("grabber", "VScrollBar", scroll_grabber)
	theme.set_stylebox("grabber_highlight", "VScrollBar", scroll_grabber_hl)
	theme.set_stylebox("grabber_pressed", "VScrollBar", scroll_grabber_hl)
	theme.set_stylebox("scroll", "VScrollBar", scroll_track)

	return theme

static func apply_primary_button(btn: Button, pad_x: int = 16, pad_y: int = 8):
	btn.add_theme_stylebox_override("normal", style_box(ACCENT_PRIMARY, ACCENT_PRIMARY, 9, 1, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", style_box(ACCENT_HOVER, ACCENT_HOVER, 9, 1, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", style_box(ACCENT_PRESSED, ACCENT_PRESSED, 9, 1, pad_x, pad_y))
	btn.add_theme_stylebox_override("focus", style_box(ACCENT_PRIMARY, "93c5fd", 9, 2, pad_x, pad_y))
	btn.add_theme_stylebox_override("disabled", style_box(BG_MUTED, BORDER_SUBTLE, 9, 1, pad_x, pad_y))
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		btn.add_theme_color_override(state, Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(INK_SECONDARY))

static func apply_subtle_button(btn: Button, pad_x: int = 12, pad_y: int = 6):
	btn.add_theme_stylebox_override("normal", style_box(BG_MUTED, BORDER_SUBTLE, 8, 1, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", style_box(SEM_INFO_BG, BORDER_HOVER, 8, 1, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", style_box("dbeafe", ACCENT_PRIMARY, 8, 1, pad_x, pad_y))
	btn.add_theme_stylebox_override("disabled", style_box(BG_SUBTLE, BORDER_SUBTLE, 8, 1, pad_x, pad_y))
	btn.add_theme_color_override("font_color", Color(INK_SECONDARY))
	btn.add_theme_color_override("font_hover_color", Color(ACCENT_HOVER))
	btn.add_theme_color_override("font_pressed_color", Color(ACCENT_PRESSED))
	btn.add_theme_color_override("font_disabled_color", Color(INK_SECONDARY))

static func make_card(pad_x: int = 20, pad_y: int = 18, shadow: bool = true, bg: String = BG_SURFACE, border: String = BORDER_DEFAULT, radius: int = 14) -> PanelContainer:
	var p = PanelContainer.new()
	p.add_theme_stylebox_override("panel", style_box(bg, border, radius, 1, pad_x, pad_y, 10 if shadow else 0))
	return p

static func make_pill(text: String, bg: String = SEM_INFO_BG, border: String = SEM_INFO_BORDER, ink: String = SEM_INFO_INK, font_size: int = 12) -> Label:
	var l = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color(ink))
	l.add_theme_stylebox_override("normal", style_box(bg, border, 99, 1, 10, 3))
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

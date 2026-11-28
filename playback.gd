extends HBoxContainer
const UiTheme = preload("res://ui_theme.gd")

signal advance_requested
signal finish_requested
signal restart_requested
var play_button: Button
var finish_button: Button
var restart_button: Button
var speed_button: Button
var progress_bar: ProgressBar
var status: Label
var timer: Timer
var valid := false
var current := 0
var total := 0
var speed_index := 1
const SPEEDS = [
	{"label": "0.5x", "wait": 2.2},
	{"label": "1x", "wait": 1.2},
	{"label": "2x", "wait": 0.6}
]

func _ready():
	add_theme_constant_override("separation", 8)
	play_button = Button.new()
	play_button.text = "▶ 自动演示"
	play_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiTheme.apply_primary_button(play_button)
	play_button.pressed.connect(_toggle)
	add_child(play_button)

	speed_button = Button.new()
	speed_button.text = SPEEDS[speed_index].label
	speed_button.tooltip_text = "切换自动演示倍速（0.5x / 1x / 2x）"
	speed_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiTheme.apply_subtle_button(speed_button, 10, 6)
	speed_button.pressed.connect(_cycle_speed)
	add_child(speed_button)

	finish_button = Button.new()
	finish_button.text = "直接看结果"
	finish_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	finish_button.pressed.connect(_finish)
	add_child(finish_button)

	restart_button = Button.new()
	restart_button.text = "重新开始"
	restart_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	restart_button.pressed.connect(_restart)
	add_child(restart_button)

	progress_bar = ProgressBar.new()
	progress_bar.custom_minimum_size = Vector2(96, 8)
	progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress_bar.show_percentage = false
	progress_bar.max_value = 1.0
	progress_bar.value = 0.0
	progress_bar.add_theme_stylebox_override("background", UiTheme.style_box(UiTheme.BG_MUTED, UiTheme.BORDER_SUBTLE, 99, 0, 0, 0))
	progress_bar.add_theme_stylebox_override("fill", UiTheme.style_box(UiTheme.ACCENT_PRIMARY, UiTheme.ACCENT_PRIMARY, 99, 0, 0, 0))
	add_child(progress_bar)

	status = Label.new()
	status.add_theme_font_size_override("font_size", 13)
	status.add_theme_color_override("font_color", Color(UiTheme.INK_MUTED))
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(status)

	timer = Timer.new()
	timer.wait_time = SPEEDS[speed_index].wait
	timer.timeout.connect(_tick)
	add_child(timer)
	visibility_changed.connect(_visibility_changed)
	_update_buttons()

func set_state(is_valid: bool, current_step: int, total_steps: int):
	valid = is_valid
	current = current_step
	total = total_steps
	if not valid or current >= total: stop()
	_update_buttons()

func _update_buttons():
	if not is_instance_valid(play_button): return
	play_button.disabled = not valid or total <= 0
	finish_button.disabled = not valid or total <= 0 or current >= total
	restart_button.disabled = not valid or current <= 0
	var show_progress = valid and total > 0
	progress_bar.visible = show_progress
	if show_progress:
		progress_bar.max_value = float(total)
		progress_bar.value = float(current)
	status.text = "步骤 %d / %d" % [current, total] if show_progress else ""

func _cycle_speed():
	speed_index = (speed_index + 1) % SPEEDS.size()
	speed_button.text = SPEEDS[speed_index].label
	if is_instance_valid(timer):
		timer.wait_time = SPEEDS[speed_index].wait

func _toggle():
	if not valid or total <= 0: return
	if not timer.is_stopped():
		stop()
		return
	if current >= total: restart_requested.emit()
	if not valid or current >= total: return
	play_button.text = "Ⅱ 暂停"
	timer.start()
	_tick()

func _tick():
	if not valid or current >= total:
		stop()
		return
	advance_requested.emit()
	if not valid or current >= total: stop()

func _finish():
	stop()
	if valid and current < total: finish_requested.emit()

func _restart():
	stop()
	if valid and current > 0: restart_requested.emit()

func stop():
	if is_instance_valid(timer): timer.stop()
	if is_instance_valid(play_button): play_button.text = "▶ 自动演示"

func _visibility_changed():
	if not is_visible_in_tree(): stop()

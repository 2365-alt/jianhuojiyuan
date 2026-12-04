extends Node2D
## First playable foundation: a compact turn-based grid with keyboard and touch input.
## This intentionally avoids external assets until the ranger package is integrated.

const GRID_SIZE := Vector2i(17, 17)
const TILE_PX := 32
const BOARD_TOP := 210.0

var player_cell := Vector2i(1, 1)
var exit_cell := Vector2i(15, 15)
var walls: Dictionary = {}
var turn_count := 0
var status_text := "Reach the glowing exit."

var status_label: Label
var turn_label: Label

func _ready() -> void:
	_build_dungeon()
	_build_ui()
	queue_redraw()

func _build_dungeon() -> void:
	# Fixed starter layout. The guaranteed route runs along the top and right edges.
	for x in range(GRID_SIZE.x):
		walls[Vector2i(x, 0)] = true
		walls[Vector2i(x, GRID_SIZE.y - 1)] = true
	for y in range(GRID_SIZE.y):
		walls[Vector2i(0, y)] = true
		walls[Vector2i(GRID_SIZE.x - 1, y)] = true

	var blocks := [
		Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2),
		Vector2i(4, 3), Vector2i(8, 4), Vector2i(9, 4),
		Vector2i(10, 4), Vector2i(3, 6), Vector2i(4, 6),
		Vector2i(5, 6), Vector2i(11, 7), Vector2i(12, 7),
		Vector2i(6, 9), Vector2i(7, 9), Vector2i(8, 9),
		Vector2i(3, 11), Vector2i(4, 11), Vector2i(12, 12)
	]
	for cell in blocks:
		walls[cell] = true

	# Keep the first move and the guaranteed outer route clear.
	walls.erase(player_cell)
	for x in range(1, GRID_SIZE.x - 1):
		walls.erase(Vector2i(x, 1))
	for y in range(1, GRID_SIZE.y - 1):
		walls.erase(Vector2i(GRID_SIZE.x - 2, y))
	walls.erase(exit_cell)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)

	var title := Label.new()
	title.text = "EMBER DUNGEON  ·  PROTOTYPE"
	title.position = Vector2(28, 36)
	title.size = Vector2(664, 42)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color(0.91, 0.82, 0.62))
	ui.add_child(title)

	turn_label = Label.new()
	turn_label.position = Vector2(28, 92)
	turn_label.size = Vector2(664, 32)
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_label.add_theme_font_size_override("font_size", 19)
	turn_label.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88))
	ui.add_child(turn_label)

	status_label = Label.new()
	status_label.position = Vector2(24, 790)
	status_label.size = Vector2(672, 48)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 18)
	status_label.add_theme_color_override("font_color", Color(0.92, 0.86, 0.68))
	ui.add_child(status_label)

	_add_direction_button(ui, "↑", Vector2(318, 1035), Vector2i.UP)
	_add_direction_button(ui, "←", Vector2(222, 1125), Vector2i.LEFT)
	_add_direction_button(ui, "↓", Vector2(318, 1125), Vector2i.DOWN)
	_add_direction_button(ui, "→", Vector2(414, 1125), Vector2i.RIGHT)
	_refresh_labels()

func _add_direction_button(parent: Control, caption: String, at: Vector2, direction: Vector2i) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.size = Vector2(84, 84)
	button.add_theme_font_size_override("font_size", 30)
	button.add_theme_color_override("font_color", Color(0.95, 0.9, 0.78))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _button_style(Color(0.16, 0.19, 0.22, 0.96)))
	button.add_theme_stylebox_override("hover", _button_style(Color(0.25, 0.29, 0.31, 1.0)))
	button.add_theme_stylebox_override("pressed", _button_style(Color(0.36, 0.29, 0.19, 1.0)))
	button.pressed.connect(_try_move.bind(direction))
	parent.add_child(button)

func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color(0.61, 0.52, 0.36)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	return style

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_UP, KEY_W:
				_try_move(Vector2i.UP)
			KEY_DOWN, KEY_S:
				_try_move(Vector2i.DOWN)
			KEY_LEFT, KEY_A:
				_try_move(Vector2i.LEFT)
			KEY_RIGHT, KEY_D:
				_try_move(Vector2i.RIGHT)

func _try_move(direction: Vector2i) -> void:
	if player_cell == exit_cell:
		return
	var destination := player_cell + direction
	if walls.has(destination):
		status_text = "A stone wall blocks the way."
		_refresh_labels()
		return

	player_cell = destination
	turn_count += 1
	if player_cell == exit_cell:
		status_text = "Exit found! The next build will add combat and loot."
	else:
		status_text = "You move one tile. Every move costs one turn."
	_refresh_labels()
	queue_redraw()

func _refresh_labels() -> void:
	if is_instance_valid(turn_label):
		turn_label.text = "FLOOR 01     ·     TURN %03d" % turn_count
	if is_instance_valid(status_label):
		status_label.text = status_text

func _draw() -> void:
	var board_width := float(GRID_SIZE.x * TILE_PX)
	var origin := Vector2((720.0 - board_width) * 0.5, BOARD_TOP)
	for y in range(GRID_SIZE.y):
		for x in range(GRID_SIZE.x):
			var cell := Vector2i(x, y)
			var rect := Rect2(origin + Vector2(x, y) * TILE_PX, Vector2(TILE_PX - 1, TILE_PX - 1))
			var color := Color(0.19, 0.22, 0.23)
			if walls.has(cell):
				color = Color(0.075, 0.09, 0.105)
			elif (x + y) % 2 == 0:
				color = Color(0.23, 0.26, 0.25)
			draw_rect(rect, color)

			if cell == exit_cell:
				draw_rect(rect.grow(-7), Color(0.83, 0.65, 0.28))
				draw_rect(rect.grow(-12), Color(0.98, 0.85, 0.52))
			elif cell == player_cell:
				draw_circle(rect.get_center(), 11.0, Color(0.25, 0.72, 0.58))
				draw_circle(rect.get_center() + Vector2(0, -3), 5.0, Color(0.91, 0.94, 0.83))

	var font := ThemeDB.fallback_font
	if font:
		draw_string(font, origin + Vector2(0, -16), "WASD / ARROWS OR TOUCH D-PAD", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.65, 0.69, 0.69))

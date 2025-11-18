extends Node2D

const BOARD_SIZE = 8
const CELL_WIDTH = 18

# --- Textures (black) ---
const BLACK_BISHOP = preload("res://Assets/black_bishop.png")
const BLACK_KING   = preload("res://Assets/black_king.png")
const BLACK_KNIGHT = preload("res://Assets/black_knight.png")
const BLACK_PAWN   = preload("res://Assets/black_pawn.png")
const BLACK_QUEEN  = preload("res://Assets/black_queen.png")
const BLACK_ROOK   = preload("res://Assets/black_rook.png")
# --- Textures (white) ---
const WHITE_BISHOP = preload("res://Assets/white_bishop.png")
const WHITE_KING   = preload("res://Assets/white_king.png")
const WHITE_KNIGHT = preload("res://Assets/white_knight.png")
const WHITE_PAWN   = preload("res://Assets/white_pawn.png")
const WHITE_QUEEN  = preload("res://Assets/white_queen.png")
const WHITE_ROOK   = preload("res://Assets/white_rook.png")

const PIECE_MOVE   = preload("res://Assets/Piece_move.png")
const TURN_BLACK   = preload("res://Assets/turn-black.png")
const TURN_WHITE   = preload("res://Assets/turn-white.png")

# Nodes
@onready var pieces = $pieces
@onready var dots   = $dots
@onready var turn   = $Turn

# Scene for sprites
const TEXTURE_HOLDER = preload("res://Scenes/texture_holder.tscn")

# variables
var board: Array = []
var white: bool = true
var state: bool = false
var moves: Array = []
var selected_piece: Vector2i = Vector2i(-1, -1)

func _ready() -> void:
	board.append([ 4, 2, 3, 5, 6, 3, 2, 4 ])
	board.append([ 1, 1, 1, 1, 1, 1, 1, 1 ])
	board.append([ 0, 0, 0, 0, 0, 0, 0, 0 ])
	board.append([ 0, 0, 0, 0, 0, 0, 0, 0 ])
	board.append([ 0, 0, 0, 0, 0, 0, 0, 0 ])
	board.append([ 0, 0, 0, 0, 0, 0, 0, 0 ])
	board.append([-1,-1,-1,-1,-1,-1,-1,-1 ])
	board.append([-4,-2,-3,-5,-6,-3,-2,-4 ])
	display_board()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := _mouse_to_cell()
		if cell.x == -1:
			return  # out of board
		var piece = board[cell.y][cell.x]

		if not state:
			# Only allow selecting current side's piece
			if (white and piece > 0) or (!white and piece < 0):
				selected_piece = cell
				show_options()
				print(board[selected_piece.y][selected_piece.x]) # board[y][x]
				state = true
			# else ignore
		else:
			# If a piece is already selected, either move to a valid square
			# or change selection when clicking another of the same side
			# If clicked on a valid move, perform the move
			for m in moves:
				if m == cell:
					set_move(cell)
					return
			# If clicked another own piece, switch selection
			if (white and piece > 0) or (!white and piece < 0):
				selected_piece = cell
				show_options()
			else:
				# clicked elsewhere: cancel selection
				clear_dots()
				state = false

# ---------- Helpers ----------

func _mouse_to_cell() -> Vector2i:
	var local_pos: Vector2 = to_local(get_global_mouse_position())
	if local_pos.x < 0 or local_pos.y < 0:
		return Vector2i(-1, -1)
	var cx := int(floor(local_pos.x / CELL_WIDTH))
	var cy := int(floor(local_pos.y / CELL_WIDTH))
	if cx < 0 or cx >= BOARD_SIZE or cy < 0 or cy >= BOARD_SIZE:
		return Vector2i(-1, -1)
	return Vector2i(cx, cy)

func is_mouse_out() -> bool:
	var local_pos: Vector2 = to_local(get_global_mouse_position())
	return local_pos.x < 0 or local_pos.y < 0 or \
		local_pos.x >= BOARD_SIZE * CELL_WIDTH or \
		local_pos.y >= BOARD_SIZE * CELL_WIDTH

func display_board() -> void:
	for c in pieces.get_children():
		c.queue_free()

	for x in range(BOARD_SIZE):
		for y in range(BOARD_SIZE):
			var holder = TEXTURE_HOLDER.instantiate()
			pieces.add_child(holder)
			holder.position = Vector2(x * CELL_WIDTH + CELL_WIDTH * 0.5, y * CELL_WIDTH + CELL_WIDTH * 0.5)

			match board[y][x]:
				-6: holder.texture = BLACK_KING
				-5: holder.texture = BLACK_QUEEN
				-4: holder.texture = BLACK_ROOK
				-3: holder.texture = BLACK_BISHOP
				-2: holder.texture = BLACK_KNIGHT
				-1: holder.texture = BLACK_PAWN
				0: holder.texture = null
				6: holder.texture = WHITE_KING
				5: holder.texture = WHITE_QUEEN
				4: holder.texture = WHITE_ROOK
				3: holder.texture = WHITE_BISHOP
				2: holder.texture = WHITE_KNIGHT
				1: holder.texture = WHITE_PAWN

# ---------- Moves / UI ----------

func show_options() -> void:
	moves = get_moves()
	if moves.is_empty():
		state = false
		clear_dots()
		return
	show_dots()

func clear_dots() -> void:
	for c in dots.get_children():
		c.queue_free()

func show_dots() -> void:
	clear_dots()
	for i in moves:
		var holder = TEXTURE_HOLDER.instantiate()
		dots.add_child(holder)
		holder.texture = PIECE_MOVE
		var cell: Vector2i = i
		holder.position = Vector2(cell.x * CELL_WIDTH + CELL_WIDTH * 0.5, cell.y * CELL_WIDTH + CELL_WIDTH * 0.5)
func delete_dots():
	# Remove any dot indicators (should act on `dots` node)
	for c in dots.get_children():
		c.queue_free()

func set_move(target: Vector2i) -> void:
	# Apply the move from selected_piece -> target
	if selected_piece.x < 0:
		return
	# target is Vector2i(x, y) where x is column, y is row
	var sx := selected_piece.x
	var sy := selected_piece.y
	var tx := target.x
	var ty := target.y
	# Validate that target is in moves
	var valid := false
	for m in moves:
		if m.x == tx and m.y == ty:
			valid = true
			break
	if not valid:
		return
	# Move piece on board (board indexed as board[row][col])
	board[ty][tx] = board[sy][sx]
	board[sy][sx] = 0
	white = !white
	display_board()
	delete_dots()
	state = false
	
func get_moves() -> Array:
	var _moves: Array = []
	if selected_piece.x < 0:
		return _moves
	var val = board[selected_piece.y][selected_piece.x]
	match abs(val):
		1: _moves = get_pawn_moves()
		2: _moves = get_knight_moves()
		3: _moves = get_bishop_moves()
		4: _moves = get_rook_moves()
		5: _moves = get_queen_moves()
		6: _moves = get_king_moves()
	return _moves

# ---- Sliding helpers ----
func _slide(directions: Array) -> Array:
	var _moves: Array = []
	for d in directions:
		var pos: Vector2i = selected_piece + d
		while is_valid_position(pos):
			if is_empty(pos):
				_moves.append(pos)
			elif is_enemy(pos):
				_moves.append(pos)
				break
			else:
				break
			pos += d
	return _moves

func get_rook_moves() -> Array:
	return _slide([Vector2i(0,-1), Vector2i(0,1), Vector2i(-1,0), Vector2i(1,0)])

func get_bishop_moves() -> Array:
	return _slide([Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)])

func get_queen_moves() -> Array:
	return _slide([
		Vector2i(0,1), Vector2i(0,-1), Vector2i(1,0), Vector2i(-1,0),
		Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)
	])

func get_king_moves() -> Array:
	var _moves: Array = []
	var dirs = [
		Vector2i(0,1), Vector2i(0,-1), Vector2i(1,0), Vector2i(-1,0),
		Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)
	]
	for d in dirs:
		var pos: Vector2i = selected_piece + d
		if is_valid_position(pos) and (is_empty(pos) or is_enemy(pos)):
			_moves.append(pos)
	return _moves

func get_knight_moves() -> Array:
	var _moves: Array = []
	var dirs = [
		Vector2i( 2, 1), Vector2i( 2,-1), Vector2i(-2, 1), Vector2i(-2,-1),
		Vector2i( 1, 2), Vector2i( 1,-2), Vector2i(-1, 2), Vector2i(-1,-2)
	]
	for d in dirs:
		var pos: Vector2i = selected_piece + d
		if is_valid_position(pos) and (is_empty(pos) or is_enemy(pos)):
			_moves.append(pos)
	return _moves

func get_pawn_moves() -> Array:
	var _moves: Array = []
	if selected_piece.x < 0:
		return _moves

	# White moves down (+y) from row 1; Black moves up (-y) from row 6
	var forward: int
	if white:
		forward = 1
	else:
		forward = -1

	var start_row: int
	if white:
		start_row = 1
	else:
		start_row = 6


	# One step forward
	var one: Vector2i = selected_piece + Vector2i(0, forward)
	if is_valid_position(one) and is_empty(one):
		_moves.append(one)

		# Two steps forward if on start row and path clear
		var two: Vector2i = selected_piece + Vector2i(0, 2 * forward)
		if selected_piece.y == start_row and is_valid_position(two) and is_empty(two):
			_moves.append(two)

	# Diagonal captures
	for dx in [-1, 1]:
		var cap: Vector2i = selected_piece + Vector2i(dx, forward)
		if is_valid_position(cap) and is_enemy(cap):
			_moves.append(cap)

	# (En passant & promotion not implemented)
	return _moves

# ---- Board queries ----

func is_valid_position(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x < BOARD_SIZE and pos.y >= 0 and pos.y < BOARD_SIZE

func is_empty(pos: Vector2i) -> bool:
	return board[pos.y][pos.x] == 0

func is_enemy(pos: Vector2i) -> bool:
	var v: int = board[pos.y][pos.x]
	return (white and v < 0) or (!white and v > 0)

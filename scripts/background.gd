@tool
extends Node2D

func _ready():
	# 1. Deep Royal Purple Casino Wall (320x148)
	add_box(Vector2(0, 0), Vector2(320, 148), Color("#241136"))
	
	# 2. Gold Wall Trim (320x4)
	add_box(Vector2(0, 144), Vector2(320, 4), Color("#FFD700"))
	
	# 3. Red Casino Carpet Floor (320x32)
	add_box(Vector2(0, 148), Vector2(320, 32), Color("#7A1424"))
	
	# 4. Two Slot Machines in the background
	make_slot_machine(Vector2(45, 98))
	make_slot_machine(Vector2(245, 98))

func make_slot_machine(pos: Vector2):
	# Machine Body
	add_box(pos, Vector2(30, 46), Color("#1B3B5A"))
	# Gold Top Sign
	add_box(pos + Vector2(3, 3), Vector2(24, 8), Color("#FFD700"))
	# Glowing "777" Screen
	add_box(pos + Vector2(4, 15), Vector2(22, 12), Color("#FFF8DC"))
	# Three Red 7s
	add_box(pos + Vector2(6, 18), Vector2(4, 6), Color("#E63946"))
	add_box(pos + Vector2(13, 18), Vector2(4, 6), Color("#E63946"))
	add_box(pos + Vector2(20, 18), Vector2(4, 6), Color("#E63946"))

func add_box(pos: Vector2, box_size: Vector2, col: Color):
	var rect = ColorRect.new()
	rect.position = pos
	rect.size = box_size
	rect.color = col
	add_child(rect)

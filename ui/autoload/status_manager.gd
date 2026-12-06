extends Node


signal tile_focus_changed(focus_tile:Vector2i)


var is_editing:bool = false ## 正在编辑（包括课程名称和教师名称）
var current_focus_tile:Vector2i = Vector2i(-1,-1): ## 当前焦点 Tile
	set(value):
		tile_focus_changed.emit(value)
		current_focus_tile = value

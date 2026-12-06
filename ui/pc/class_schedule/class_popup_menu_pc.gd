extends PopupMenu


@export var current_tile_position:Vector2i = Vector2i(0,0)
@export var tile_parent:Node ## 课程 Tile 的父节点


func init_and_show(tile_position:Vector2i) -> void:
	if tile_position.x > 7:
		push_error("The range of days of the week must not exceed 7.")
	
	# 目前暂时定为一周6节，看情况后续再支持更多节
	if tile_position.y > 6:
		push_error("The number of periods for courses in a single day must not exceed 6.")
	
	current_tile_position = tile_position
	
	self.position = get_parent().get_viewport().get_mouse_position() # 使用当前场景的 Viewport 的 get_mouse_position()，否则会导致位置偏移（PopupMenu 自己就有一个 Viewport）
	
	if (self.position.y + self.size.y) > get_parent().get_window().size.y: # 防止在底部时菜单被遮挡
		self.position.y -= self.size.y
	
	self.show()
	
	StatusManager.current_focus_tile = tile_position


func _on_index_pressed(index: int) -> void:
	if index == 0:
		if tile_parent == null:
			return
		
		var tile = tile_parent.get_child(current_tile_position.x + current_tile_position.y * 7)
		
		if tile == null:
			return
		
		tile.edit_class_name()
	
	elif index == 1:
		if tile_parent == null:
			return
		
		var tile = tile_parent.get_child(current_tile_position.x + current_tile_position.y * 7)
		
		if tile == null:
			return
		
		tile.edit_teacher_name()


func _on_popup_hide() -> void:
	StatusManager.current_focus_tile = Vector2i(-1,-1)

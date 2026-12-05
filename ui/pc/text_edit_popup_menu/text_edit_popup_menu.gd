extends PopupMenu


var line_edit_node:Node ## LineEdit 节点位置。这是因为 PopupMenu 的父节点会自动改变，导致 get_parent() 失效，因此改用直接获取引用来规避这个问题。


func _on_id_pressed(id: int) -> void:
	if line_edit_node == null:
		return
	
	match id:
		0:
			line_edit_node.menu_option(LineEdit.MENU_COPY)
		1:
			line_edit_node.insert_text_at_caret(DisplayServer.clipboard_get())
		2:
			line_edit_node.menu_option(LineEdit.MENU_CUT)
		4:
			line_edit_node.menu_option(LineEdit.MENU_SELECT_ALL)
		6:
			line_edit_node.menu_option(LineEdit.MENU_UNDO)
		7:
			line_edit_node.menu_option(LineEdit.MENU_REDO)
		_:
			return


func _on_popup_hide() -> void:
	get_parent().remove_child(self)

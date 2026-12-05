extends Node


## 根数据的 Schema
const data_schema = {
	"type":"object",
	"required":["classes","students"],
	"properties":{
		"classes":{
			"type":"array"
		},
		"students":{
			"type":"array"
		}
	}
}



## 单个学生的 Schema
const student_schema = {
	"type":"object",
	"required":["name","student_id"],
	"properties":{
		"name":{
			"type":"string",
		},
		"student_id":{
			"type":"integer",
			"minimum": 1
		}
	}
}


## 单个课程的 Schema
const class_schema = {
	"type":"object",
	"required":["class_name","teacher_name","x","y"],
	"properties":{
		"class_name":{
			"type":"string",
		},
		
		"teacher_name":{
			"type":"string",
		},
		
		"x":{
			"type":"integer",
			"minimum": 0
		},
		
		"y":{
			"type":"integer",
			"minimum": 0
		}
	}
}


## 当前的数据
var current_data = {
	"class":[]
}


func save_data() -> void: ## 保存数据
	var file = FileAccess.open("user://config.json", FileAccess.WRITE)
	if file:
		pass


func load_data() -> void: ## 加载数据
	pass

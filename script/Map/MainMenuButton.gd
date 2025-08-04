extends Button

# 返回主菜单按钮脚本

func _ready():
	# 连接按钮点击信号
	pressed.connect(_on_pressed)

func _on_pressed():
	# 返回主菜单
	get_tree().change_scene_to_file("res://scenes/Main.tscn") 

extends Control

# 主场景脚本 - 处理主菜单逻辑

# 节点引用
@onready var build_button: Button = $ButtonContainer/BuildButton
@onready var map_button: Button = $ButtonContainer/MapButton

func _ready():
	# 连接按钮信号
	if build_button:
		build_button.pressed.connect(_on_build_button_pressed)
	
	if map_button:
		map_button.pressed.connect(_on_map_button_pressed)

# 构筑卡组按钮
func _on_build_button_pressed():
	print("跳转到构筑场景")
	get_tree().change_scene_to_file("res://scenes/Build/Build.tscn")

# 开始冒险按钮
func _on_map_button_pressed():
	print("跳转到地图场景")
	get_tree().change_scene_to_file("res://scenes/Map/Map.tscn") 
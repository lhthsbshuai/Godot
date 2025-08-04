extends TextureButton

# 战斗卡牌项目脚本

# 卡牌数据
var card_data: Dictionary = {}

# 信号
signal card_clicked(card_data: Dictionary)
signal card_hovered(card_data: Dictionary)
signal card_exited

# 节点引用
@onready var card_image: TextureRect = $CardImage
@onready var card_name: Label = $CardName
@onready var card_cost: Label = $CardCost

func _ready():
	# 连接信号
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_pressed)

# 设置卡牌数据
func set_card_data(data: Dictionary):
	card_data = data
	update_display()

# 更新显示
func update_display():
	if card_data.is_empty():
		return
	
	var name = card_data.get("name", "")
	var cost = card_data.get("cost", 0)
	var description = card_data.get("description", "")
	
	# 更新文本
	if card_name:
		card_name.text = name
	
	if card_cost:
		card_cost.text = str(cost)
	
	# 更新图片
	if card_image:
		var image_path = card_data.get("image_path", "")
		if image_path != "":
			var texture = load(image_path)
			if texture:
				card_image.texture = texture
			else:
				card_image.texture = load("res://assets/default_card.jpg")
		else:
			card_image.texture = load("res://assets/default_card.jpg")

# 鼠标进入
func _on_mouse_entered():
	modulate = Color(1.2, 1.2, 1.2)
	emit_signal("card_hovered", card_data)

# 鼠标离开
func _on_mouse_exited():
	modulate = Color(1.0, 1.0, 1.0)
	emit_signal("card_exited")

# 点击
func _on_pressed():
	emit_signal("card_clicked", card_data) 
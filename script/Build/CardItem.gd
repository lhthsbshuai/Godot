extends TextureButton

# 卡牌项组件 - 用于在卡牌池中显示单张卡牌
class_name CardItem

# 卡牌数据
var card_data: Dictionary = {}

# 信号
signal card_clicked(card_id: int)
signal card_hovered(card_data: Dictionary)
signal card_exited()

# 节点引用
@onready var card_image: TextureRect = $CardImage
@onready var card_name: Label = $CardName
@onready var card_cost: Label = $CardCost

func _ready():
	# 连接信号
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

# 设置卡牌数据
func set_card_data(data: Dictionary):
	card_data = data
	update_display()

# 更新显示
func update_display():
	if card_data.is_empty():
		return
	
	# 设置卡牌名称
	if card_name:
		card_name.text = card_data.get("name", "未知卡牌")
	
	# 设置卡牌费用
	if card_cost:
		card_cost.text = str(card_data.get("cost", 0))
	
	# 设置卡牌图片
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

# 设置卡牌图片
func set_card_image(texture: Texture2D):
	if card_image:
		card_image.texture = texture

# 设置卡牌名称
func set_card_name(name: String):
	if card_name:
		card_name.text = name

# 设置卡牌费用
func set_card_cost(cost: int):
	if card_cost:
		card_cost.text = str(cost)

# 获取卡牌ID
func get_card_id() -> int:
	return card_data.get("id", -1)

# 获取卡牌数据
func get_card_data() -> Dictionary:
	return card_data

# 点击事件
func _on_pressed():
	emit_signal("card_clicked", get_card_id())

# 鼠标进入
func _on_mouse_entered():
	emit_signal("card_hovered", card_data)
	# 可以添加悬停效果
	modulate = Color(1.2, 1.2, 1.2)

# 鼠标离开
func _on_mouse_exited():
	modulate = Color(1.0, 1.0, 1.0)
	emit_signal("card_exited")

# 设置是否可用
func set_enabled(enabled: bool):
	disabled = not enabled
	modulate = Color(1.0, 1.0, 1.0) if enabled else Color(0.5, 0.5, 0.5) 

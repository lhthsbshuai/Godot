extends TextureButton

# 已选卡牌项组件 - 用于在卡组中显示已选择的卡牌
class_name DeckCardItem

# 卡牌数据
var card_data: Dictionary = {}
var card_count: int = 0

# 信号
signal card_clicked(card_id: int)
signal card_hovered(card_data: Dictionary)
signal card_exited()

# 节点引用
@onready var card_image: TextureRect = $CardImage
@onready var card_name: RichTextLabel = $CardName
@onready var card_cost: Label = $CardCost

func _ready():
	# 连接信号
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

# 设置卡牌数据和数量
func set_card_data(data: Dictionary, count: int = 1):
	card_data = data
	card_count = count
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
				# 如果图片加载失败，使用默认图片
				card_image.texture = preload("res://assets/default_card.jpg") if ResourceLoader.exists("res://assets/default_card.jpg") else null
	
	# 更新数量显示（如果有数量标签的话）
	update_count_display()

# 更新数量显示
func update_count_display():
	# 如果有数量标签，可以在这里添加
	# 或者通过修改卡牌名称来显示数量
	if card_name and card_count > 1:
		# 使用BBCode为数量部分添加荧光的深蓝色
		card_name.text = card_data.get("name", "未知卡牌") + " [color=#0080FF]x" + str(card_count) + "[/color]"

# 设置卡牌数量
func set_card_count(count: int):
	card_count = count
	update_count_display()

# 获取卡牌数量
func get_card_count() -> int:
	return card_count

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

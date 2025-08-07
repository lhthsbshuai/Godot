extends Control

# Build场景主脚本 - 负责卡组构筑的整体流程控制

# 节点引用
@onready var title: Label = $Title
@onready var main_container: Control = $MainContainer
@onready var left_panel: Control = $MainContainer/LeftPanel
@onready var right_panel: Control = $MainContainer/RightPanel
@onready var card_pool_label: Label = $MainContainer/LeftPanel/CardPoolLabel
@onready var search_bar: LineEdit = $MainContainer/LeftPanel/SearchBar
@onready var card_pool_scroll: ScrollContainer = $MainContainer/LeftPanel/CardPoolScroll
@onready var card_pool_grid: GridContainer = $MainContainer/LeftPanel/CardPoolScroll/CardPoolGrid
@onready var deck_info: HBoxContainer = $MainContainer/RightPanel/DeckInfo
@onready var deck_label: Label = $MainContainer/RightPanel/DeckInfo/DeckLabel
@onready var deck_scroll: ScrollContainer = $MainContainer/RightPanel/DeckScroll
@onready var deck_grid: GridContainer = $MainContainer/RightPanel/DeckScroll/DeckGrid
@onready var button_container: HBoxContainer = $MainContainer/RightPanel/ButtonContainer
@onready var clear_deck_button: Button = $MainContainer/RightPanel/ButtonContainer/ClearDeck
@onready var card_detail_panel: Panel = $CardDetailPanel
@onready var message_panel: Panel = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageContent/MessageLabel
@onready var ok_button: Button = $MessagePanel/MessageContent/OKButton

# 管理器引用
var data_manager: DataManager
var deck_builder: DeckBuilder

# 当前显示的卡牌列表
var current_cards: Array = []
var card_items: Array = []
var deck_card_items: Array = []

# 卡牌项场景
var card_item_scene: PackedScene
var deck_card_item_scene: PackedScene

# 详情面板相关
var detail_hide_timer: Timer
var current_hovered_card: Dictionary = {}

func _ready():
	# 初始化管理器
	data_manager = DataManager.instance
	if not data_manager:
		# 使用 preload 加载 DataManager
		data_manager = preload("res://script/Build/DataManager.gd").new()
		add_child(data_manager)
	
	# 使用 preload 加载 DeckBuilder
	deck_builder = preload("res://script/Build/DeckBuilder.gd").new()
	add_child(deck_builder)
	
	# 加载卡牌项场景
	card_item_scene = preload("res://scenes/Build/CardItem.tscn") if ResourceLoader.exists("res://scenes/Build/CardItem.tscn") else null
	deck_card_item_scene = preload("res://scenes/Build/DeckCardItem.tscn") if ResourceLoader.exists("res://scenes/Build/DeckCardItem.tscn") else null
	
	# 初始化详情面板隐藏定时器
	detail_hide_timer = Timer.new()
	detail_hide_timer.wait_time = 0.3  # 0.3秒延迟
	detail_hide_timer.one_shot = true
	detail_hide_timer.timeout.connect(_on_detail_hide_timer_timeout)
	add_child(detail_hide_timer)
	
	# 连接信号
	connect_signals()
	
	# 初始化UI
	initialize_ui()
	
	# 加载卡牌数据
	if data_manager.all_cards.is_empty():
		data_manager.data_loaded.connect(_on_data_loaded)
	else:
		_on_data_loaded()

# 连接信号
func connect_signals():
	# 搜索框信号
	if search_bar:
		search_bar.text_changed.connect(_on_search_text_changed)
	
	# 按钮信号
	if clear_deck_button:
		clear_deck_button.pressed.connect(_on_clear_deck_pressed)
	
	# 卡组管理器信号
	deck_builder.deck_changed.connect(_on_deck_changed)
	deck_builder.deck_invalid.connect(_on_deck_invalid)
	deck_builder.deck_full.connect(_on_deck_full)
	
	# 消息面板信号
	if ok_button:
		ok_button.pressed.connect(_on_ok_button_pressed)
	
	# 详情面板鼠标检测
	if card_detail_panel:
		card_detail_panel.mouse_entered.connect(_on_detail_panel_mouse_entered)
		card_detail_panel.mouse_exited.connect(_on_detail_panel_mouse_exited)

# 初始化UI
func initialize_ui():
	# 设置标题
	if title:
		title.text = "卡组构筑"
	
	# 设置标签
	if card_pool_label:
		card_pool_label.text = "卡牌池"
	
	if deck_label:
		deck_label.text = "我的卡组"
	
	# 设置搜索框占位符
	if search_bar:
		search_bar.placeholder_text = "搜索卡牌..."
	
	# 设置按钮文本
	if clear_deck_button:
		clear_deck_button.text = "清空卡组"
	
	# 隐藏面板
	if card_detail_panel:
		card_detail_panel.visible = false
	
	if message_panel:
		message_panel.visible = false

# 数据加载完成
func _on_data_loaded():
	# 显示所有卡牌
	display_all_cards()

# 显示所有卡牌
func display_all_cards():
	current_cards = data_manager.get_all_cards()
	create_card_items(current_cards)

# 创建卡牌项
func create_card_items(cards: Array):
	# 清除现有卡牌项
	clear_card_items()
	
	# 创建新的卡牌项
	for card in cards:
		if card_item_scene:
			var card_item = card_item_scene.instantiate()
			card_pool_grid.add_child(card_item)
			card_item.set_card_data(card)
			card_item.card_clicked.connect(_on_card_pool_clicked)
			card_item.card_hovered.connect(_on_card_hovered)
			card_item.card_exited.connect(_on_card_exited)
			card_items.append(card_item)
		else:
			# 如果没有场景文件，直接创建
			var card_item = preload("res://script/Build/CardItem.gd").new()
			card_pool_grid.add_child(card_item)
			card_item.set_card_data(card)
			card_item.card_clicked.connect(_on_card_pool_clicked)
			card_item.card_hovered.connect(_on_card_hovered)
			card_item.card_exited.connect(_on_card_exited)
			card_items.append(card_item)

# 清除卡牌项
func clear_card_items():
	for item in card_items:
		if is_instance_valid(item):
			item.queue_free()
	card_items.clear()

# 更新卡组显示
func update_deck_display():
	# 清除现有卡组项
	clear_deck_items()
	
	# 获取当前卡组
	var deck = deck_builder.get_current_deck()
	
	# 创建卡组项
	for card_id in deck:
		var count = deck[card_id]
		var card_data = data_manager.get_card_by_id(card_id)
		
		if not card_data.is_empty():
			if deck_card_item_scene:
				var deck_card_item = deck_card_item_scene.instantiate()
				deck_grid.add_child(deck_card_item)
				deck_card_item.set_card_data(card_data, count)
				deck_card_item.card_clicked.connect(_on_deck_card_clicked)
				deck_card_item.card_hovered.connect(_on_card_hovered)
				deck_card_item.card_exited.connect(_on_card_exited)
				deck_card_items.append(deck_card_item)
			else:
				var deck_card_item = preload("res://script/Build/DeckCardItem.gd").new()
				deck_grid.add_child(deck_card_item)
				deck_card_item.set_card_data(card_data, count)
				deck_card_item.card_clicked.connect(_on_deck_card_clicked)
				deck_card_item.card_hovered.connect(_on_card_hovered)
				deck_card_item.card_exited.connect(_on_card_exited)
				deck_card_items.append(deck_card_item)
	
	# 更新卡组信息
	update_deck_info()

# 清除卡组项
func clear_deck_items():
	for item in deck_card_items:
		if is_instance_valid(item):
			item.queue_free()
	deck_card_items.clear()

# 更新卡组信息
func update_deck_info():
	var deck_info = deck_builder.get_deck_info()
	var info_text = str(deck_info.total_count) + "/" + str(deck_info.max_size)
	
	# 这里可以添加一个卡组信息标签来显示
	print("卡组信息: ", info_text)

# 搜索文本改变
func _on_search_text_changed(new_text: String):
	if new_text.is_empty():
		display_all_cards()
	else:
		var search_results = data_manager.search_cards_by_name(new_text)
		create_card_items(search_results)

# 卡牌池点击
func _on_card_pool_clicked(card_id: int):
	deck_builder.add_card(card_id)

# 卡组卡牌点击
func _on_deck_card_clicked(card_id: int):
	deck_builder.remove_card(card_id)

# 卡牌悬停
func _on_card_hovered(card_data: Dictionary):
	# 停止隐藏定时器
	detail_hide_timer.stop()
	
	# 更新当前悬停的卡牌
	current_hovered_card = card_data
	
	# 显示卡牌详情
	show_card_detail(card_data)

# 卡牌鼠标离开
func _on_card_exited():
	# 开始隐藏定时器
	start_detail_hide_timer()

# 显示卡牌详情
func show_card_detail(card_data: Dictionary):
	if card_detail_panel:
		card_detail_panel.visible = true
		
		# 设置详情面板的内容
		set_detail_panel_content(card_data)

# 设置详情面板内容
func set_detail_panel_content(card_data: Dictionary):
	if not card_detail_panel:
		return
	
	# 查找详情面板中的子节点
	var detail_name = card_detail_panel.get_node_or_null("DetailName")
	var detail_description = card_detail_panel.get_node_or_null("DetailDescription")
	var detail_cost = card_detail_panel.get_node_or_null("DetailCost")
	var detail_image = card_detail_panel.get_node_or_null("DetailImage")
	
	# 设置卡牌名称
	if detail_name:
		detail_name.text = card_data.get("name", "未知卡牌")
	
	# 设置卡牌描述（从JSON的description字段获取）
	if detail_description:
		var description = card_data.get("description", "")
		# 使用BBCode格式化文本，确保更好的显示效果
		detail_description.text = "[center]" + description + "[/center]"
		# print("显示卡牌描述: ", description)
	
	# 设置卡牌费用
	if detail_cost:
		detail_cost.text = "费用: " + str(card_data.get("cost", 0))
	
	# 设置卡牌图片
	if detail_image:
		var image_path = card_data.get("image_path", "")
		if image_path != "":
			var texture = load(image_path)
			if texture:
				detail_image.texture = texture
				# 确保图片正确缩放
				detail_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			else:
				detail_image.texture = load("res://assets/default_card.jpg")
		else:
			detail_image.texture = load("res://assets/default_card.jpg")

# 开始隐藏详情面板的定时器
func start_detail_hide_timer():
	detail_hide_timer.start()

# 详情面板隐藏定时器超时
func _on_detail_hide_timer_timeout():
	if card_detail_panel:
		card_detail_panel.visible = false
		current_hovered_card = {}

# 详情面板鼠标进入
func _on_detail_panel_mouse_entered():
	# 停止隐藏定时器
	detail_hide_timer.stop()

# 详情面板鼠标离开
func _on_detail_panel_mouse_exited():
	# 开始隐藏定时器
	start_detail_hide_timer()

# 获取DeckBuilder实例（供其他脚本使用）
func get_deck_builder():
	return deck_builder

# 清空卡组
func _on_clear_deck_pressed():
	deck_builder.clear_deck()

# 卡组改变
func _on_deck_changed():
	update_deck_display()

# 卡组无效
func _on_deck_invalid(message: String):
	show_message(message, "卡组错误")

# 卡组已满
func _on_deck_full():
	show_message("卡组已满！", "卡组错误")

# 显示消息
func show_message(message: String, title: String = "提示"):
	if message_panel:
		var message_label = message_panel.get_node_or_null("MessageContent/MessageLabel")
		if message_label:
			message_label.text = message
		# 设置标题
		var title_label = message_panel.get_node_or_null("MessageContent/MessageTitle")
		if title_label:
			title_label.text = title
		message_panel.visible = true
		# 确保消息面板在最上层
		message_panel.z_index = 100

# 确认按钮
func _on_ok_button_pressed():
	if message_panel:
		message_panel.visible = false

 

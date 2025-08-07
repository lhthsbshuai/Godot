extends Control

# 主战斗场景脚本 - 负责协调UI和战斗逻辑

# 管理器引用
var battle_manager: BattleManager
var data_manager: DataManager

# 节点引用
@onready var player_sprite: TextureRect = $BattleArea/PlayerArea/PlayerSprite
@onready var player_info: Label = $BattleArea/PlayerArea/PlayerInfo
@onready var player_detail: RichTextLabel = $BattleArea/PlayerDetails/PlayerDetailsLabel
@onready var enemy_sprite: TextureRect = $BattleArea/EnemyArea/EnemySprite
@onready var enemy_info: Label = $BattleArea/EnemyArea/EnemyInfo
@onready var enemy_details: RichTextLabel = $BattleArea/EnemyDetails/EnemyDetailsLabel
@onready var card_container: HBoxContainer = $CardArea/CardContainer
@onready var turn_end_button: Button = $TurnEndButton
@onready var deck_label: Label = $CardArea/DeckLabel
@onready var discard_label: Label = $CardArea/DiscardLabel
@onready var left_mana_label: Label = $BattleArea/PlayerArea/LeftMana
@onready var message_panel: Panel = $MessagePanel
@onready var message_label: Label = $MessagePanel/MessageContent/MessageLabel
@onready var ok_button: Button = $MessagePanel/MessageContent/OKButton

# 卡牌相关
var battle_card_scene: PackedScene
var current_cards: Array = []

# 战斗数据
var current_enemy_id: int
var player_deck: Array = []

func _ready():
	# 初始化管理器
	initialize_managers()
	
	# 加载卡牌场景
	battle_card_scene = preload("res://scenes/Battle/BattleCardItem.tscn") if ResourceLoader.exists("res://scenes/Battle/BattleCardItem.tscn") else null
	
	# 连接信号
	connect_signals()
	
	# 初始化战斗
	initialize_battle()

# 初始化管理器
func initialize_managers():
	# 战斗管理器
	battle_manager = preload("res://script/Battle/BattleManager.gd").new()
	add_child(battle_manager)
	
	# 数据管理器
	data_manager = preload("res://script/Build/DataManager.gd").new()
	add_child(data_manager)
	
	# 等待数据加载完成
	await data_manager.data_loaded
	print("数据管理器初始化完成")

# 连接信号
func connect_signals():
	# 战斗管理器信号
	battle_manager.battle_state_changed.connect(_on_battle_state_changed)
	battle_manager.player_hp_changed.connect(_on_player_hp_changed)
	battle_manager.enemy_hp_changed.connect(_on_enemy_hp_changed)
	battle_manager.energy_changed.connect(_on_energy_changed)
	battle_manager.hand_changed.connect(_on_hand_changed)
	battle_manager.deck_changed.connect(_on_deck_changed)
	battle_manager.discard_changed.connect(_on_discard_changed)
	battle_manager.battle_ended.connect(_on_battle_ended)
	
	# 玩家属性信号
	battle_manager.player_stats.stats_changed.connect(_on_player_stats_changed)
	
	# 按钮信号
	if turn_end_button:
		turn_end_button.pressed.connect(_on_turn_end_pressed)
	
	# 消息面板信号
	if ok_button:
		ok_button.pressed.connect(_on_ok_button_pressed)

# 初始化战斗
func initialize_battle():
	# 设置默认敌人ID（如果还没有设置的话）
	if current_enemy_id == 0:
		current_enemy_id = 1
	
	print("初始化战斗，敌人ID: ", current_enemy_id)
	
	# 加载玩家卡组（这里应该从DeckBuilder获取）
	load_player_deck()
	
	# 加载敌人数据
	load_enemy_data()
	
	# 初始化战斗
	battle_manager.initialize_battle(current_enemy_id, player_deck)
	
	# 更新显示
	update_display()

# 加载玩家卡组
func load_player_deck():
	# 尝试从保存的文件加载卡组
	var deck_builder = preload("res://script/Build/DeckBuilder.gd").new()
	add_child(deck_builder)
	
	# 尝试加载保存的卡组
	if deck_builder.load_deck("default"):
		print("成功加载保存的卡组")
		# 将卡组数据转换为卡牌对象数组
		var saved_deck = deck_builder.get_current_deck()
		player_deck = []
		
		# 从数据管理器获取所有卡牌数据
		var all_cards = data_manager.get_all_cards()
		
		# 根据保存的卡组数据重建卡牌数组
		for card_id in saved_deck:
			var count = saved_deck[card_id]
			# 查找对应的卡牌数据
			for card_data in all_cards:
				# 确保类型一致进行比较
				if card_data.get("id") == int(card_id):
					# 添加指定数量的卡牌
					for i in range(count):
						player_deck.append(card_data)
					break
		
		print("卡组加载完成，共 ", player_deck.size(), " 张牌")
	else:
		print("未找到保存的卡组，使用默认卡组")
		# 使用默认卡组
		player_deck = []
		var all_cards = data_manager.get_all_cards()
		
		# 添加一些示例卡牌到卡组
		for i in range(min(20, all_cards.size())):
			player_deck.append(all_cards[i])
		
		print("默认卡组加载完成，共 ", player_deck.size(), " 张牌")

# 加载敌人数据
func load_enemy_data():
	var all_enemies = data_manager.get_all_enemies()
	print("加载敌人数据，当前敌人ID: ", current_enemy_id)
	print("可用敌人数量: ", all_enemies.size())
	
	# 查找指定ID的敌人
	for enemy_data in all_enemies:
		print("检查敌人ID: ", enemy_data.get("id"), " 名称: ", enemy_data.get("name"))
		if enemy_data.get("id") == current_enemy_id:
			# 设置敌人数据到战斗管理器
			battle_manager.set_enemy_data(enemy_data)
			print("成功加载敌人: ", enemy_data.get("name", ""))
			return
	
	print("警告: 未找到ID为 ", current_enemy_id, " 的敌人")

# 更新显示
func update_display():
	update_enemy_info()
	update_player_info()
	update_card_display()
	
	# 初始化牌堆和弃牌区显示
	if deck_label:
		deck_label.text = "牌堆: " + str(battle_manager.player_deck.size())
	if discard_label:
		discard_label.text = "弃牌区: " + str(battle_manager.player_discard.size())
	
	# 初始化能量显示
	update_mana_display(battle_manager.player_stats.get_current_energy(), battle_manager.player_stats.get_max_energy())

# 更新敌人信息
func update_enemy_info():
	if enemy_details:
		var enemy_data = battle_manager.enemy_data
		var enemy_info = "[b]敌人详细信息[/b]\n\n"
		
		if not enemy_data.is_empty():
			enemy_info += "名称: " + enemy_data.get("name", "未知") + "\n"
			enemy_info += "生命值: " + str(battle_manager.enemy_hp) + "/" + str(battle_manager.enemy_max_hp) + "\n"
			enemy_info += "意图: " + battle_manager.enemy_intent + "\n"
			enemy_info += "描述: " + enemy_data.get("description", "无描述") + "\n"
		else:
			enemy_info += "生命值: " + str(battle_manager.enemy_hp) + "/" + str(battle_manager.enemy_max_hp) + "\n"
			enemy_info += "意图: " + battle_manager.enemy_intent + "\n"
		
		enemy_details.text = enemy_info

# 更新玩家信息
func update_player_info():
	# 更新简单的玩家信息（在PlayerInfo中）
	if player_info:
		var stats = battle_manager.player_stats
		player_info.text = "玩家\nHP: " + str(stats.get_current_hp()) + "/" + str(stats.get_max_hp()) + "\n手牌: " + str(battle_manager.player_hand.size())
	
	# 更新详细的玩家信息（在PlayerDetail中）
	if player_detail:
		var stats = battle_manager.player_stats
		var detail_info = "[b]玩家详细信息[/b]\n\n"
		detail_info += "等级: " + str(stats.get_current_level()) + "\n"
		detail_info += "经验: " + str(stats.get_current_exp()) + "/" + str(stats.get_exp_to_next_level()) + "\n"
		detail_info += "生命值: " + str(stats.get_current_hp()) + "/" + str(stats.get_max_hp()) + "\n"
		detail_info += "能量: " + str(stats.get_current_energy()) + "/" + str(stats.get_max_energy()) + "\n"
		detail_info += "基础攻击力: " + str(stats.get_base_attack()) + "\n"
		detail_info += "幸运值: " + str(stats.get_luck()) + "\n"
		detail_info += "手牌: " + str(battle_manager.player_hand.size())
		
		player_detail.text = detail_info
		print("PlayerDetails已更新: ", detail_info)
	else:
		print("警告: player_detail节点未找到")

# 更新卡牌显示
func update_card_display():
	# 清除现有卡牌
	for card in current_cards:
		card.queue_free()
	current_cards.clear()
	
	# 创建新卡牌
	var hand = battle_manager.player_hand
	for card_data in hand:
		var card_item
		if battle_card_scene:
			card_item = battle_card_scene.instantiate()
		else:
			card_item = preload("res://script/Battle/BattleCardItem.gd").new()
		
		card_container.add_child(card_item)
		card_item.set_card_data(card_data)
		card_item.card_clicked.connect(_on_card_clicked)
		card_item.card_hovered.connect(_on_card_hovered)
		card_item.card_exited.connect(_on_card_exited)
		
		current_cards.append(card_item)

# 卡牌点击
func _on_card_clicked(card_data: Dictionary):
	battle_manager.use_card(card_data)

# 卡牌悬停
func _on_card_hovered(card_data: Dictionary):
	# 可以显示卡牌详细信息
	print("悬停卡牌: ", card_data.get("name", ""))

# 卡牌离开
func _on_card_exited():
	# 隐藏卡牌详细信息
	pass

# 回合结束按钮
func _on_turn_end_pressed():
	battle_manager.end_player_turn()

# 战斗状态改变
func _on_battle_state_changed(new_state: BattleManager.BattleState):
	match new_state:
		BattleManager.BattleState.PLAYER_TURN:
			turn_end_button.disabled = false
			turn_end_button.text = "回合结束"
		BattleManager.BattleState.ENEMY_TURN:
			turn_end_button.disabled = true
			turn_end_button.text = "敌人回合"
		BattleManager.BattleState.BATTLE_END:
			turn_end_button.disabled = true
			turn_end_button.text = "战斗结束"

# 玩家生命值改变
func _on_player_hp_changed(_current: int, _max_hp: int):
	update_player_info()

# 玩家属性改变
func _on_player_stats_changed():
	update_player_info()

# 敌人生命值改变
func _on_enemy_hp_changed(_current: int, _max_hp: int):
	update_enemy_info()

# 能量改变
func _on_energy_changed(current: int, max_energy: int):
	update_player_info()
	update_mana_display(current, max_energy)

# 手牌改变
func _on_hand_changed(_hand: Array):
	update_card_display()
	update_player_info()  # 更新手牌数量显示

# 牌堆改变
func _on_deck_changed(deck_count: int):
	if deck_label:
		deck_label.text = "牌堆: " + str(deck_count)

# 弃牌区改变
func _on_discard_changed(discard_count: int):
	if discard_label:
		discard_label.text = "弃牌区: " + str(discard_count)

# 更新能量显示
func update_mana_display(current: int, max_energy: int):
	if left_mana_label:
		left_mana_label.text = "能量: " + str(current) + "/" + str(max_energy)

# 战斗结束
func _on_battle_ended(victory: bool):
	if victory:
		print("战斗胜利！")
		# 进入下一个战斗节点
		enter_next_battle_node()
	else:
		print("战斗失败！")
		# 显示失败消息面板
		show_failure_message()

# 显示失败消息
func show_failure_message():
	print("显示失败消息面板")
	if message_panel and message_label:
		message_label.text = "失败"
		message_panel.visible = true
		# 确保消息面板在最上层
		message_panel.z_index = 100
		print("失败消息面板已显示")
	else:
		print("警告: MessagePanel或MessageLabel未找到")

# 确认按钮处理
func _on_ok_button_pressed():
	print("确认按钮被点击")
	if message_panel:
		message_panel.visible = false
		print("消息面板已隐藏")
		# 返回主菜单
		if get_tree():
			get_tree().change_scene_to_file("res://scenes/Main.tscn")
			print("正在返回主菜单")
		else:
			print("警告: get_tree()返回null")
	else:
		print("警告: MessagePanel未找到")

# 进入下一个战斗节点
func enter_next_battle_node():
	print("战斗胜利，通知地图管理器节点完成")
	
	# 使用一个简单的全局变量来传递战斗结果
	# 在Godot中，我们可以使用Autoload或者直接使用全局变量
	
	# 方法：使用全局变量
	# 设置全局变量表示战斗胜利
	if not Engine.has_meta("battle_victory"):
		Engine.set_meta("battle_victory", true)
		Engine.set_meta("completed_enemy_id", current_enemy_id)
	else:
		Engine.set_meta("battle_victory", true)
		Engine.set_meta("completed_enemy_id", current_enemy_id)
	
	print("战斗结果已保存，返回地图")
	
	# 返回地图，让玩家选择下一个节点
	if get_tree():
		get_tree().change_scene_to_file("res://scenes/Map/Map.tscn") 

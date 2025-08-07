extends Node

# 预加载类型
const PlayerStats = preload("res://script/Battle/PlayerStats.gd")

# 战斗管理器 - 负责管理战斗状态和逻辑

# 战斗状态
enum BattleState {
	PLAYER_TURN,
	ENEMY_TURN,
	BATTLE_END
}

# 战斗数据
var current_state: BattleState = BattleState.PLAYER_TURN
var current_enemy_id: int = 1
var player_deck: Array = []  # 牌堆
var player_hand: Array = []  # 手牌
var player_discard: Array = []  # 弃牌区

# 卡牌效果管理器
var card_effect_manager: Node

# 玩家属性管理器
var player_stats: PlayerStats

# 敌人状态
var enemy_hp: int
var enemy_max_hp: int
var enemy_intent: String
var enemy_data: Dictionary = {}

# 信号
signal battle_state_changed(new_state: BattleState)
signal player_hp_changed(current: int, max_hp: int)
signal enemy_hp_changed(current: int, max_hp: int)
signal energy_changed(current: int, max_energy: int)
signal hand_changed(hand: Array)
signal deck_changed(deck_count: int)
signal discard_changed(discard_count: int)
signal battle_ended(victory: bool)

func _ready():
	# 初始化玩家属性管理器
	initialize_player_stats()
	# 初始化卡牌效果管理器
	initialize_card_effect_manager()

# 初始化玩家属性管理器
func initialize_player_stats():
	player_stats = preload("res://script/Battle/PlayerStats.gd").new()
	add_child(player_stats)
	
	# 从默认配置文件加载属性
	player_stats.load_from_default_config()
	
	# 连接玩家属性信号
	player_stats.hp_changed.connect(_on_player_hp_changed)
	player_stats.energy_changed.connect(_on_player_energy_changed)
	player_stats.level_changed.connect(_on_player_level_changed)
	player_stats.exp_changed.connect(_on_player_exp_changed)

# 初始化卡牌效果管理器
func initialize_card_effect_manager():
	card_effect_manager = preload("res://script/Battle/CardEffectManager.gd").new()
	add_child(card_effect_manager)
	card_effect_manager.initialize(self)

# 设置敌人数据
func set_enemy_data(enemy: Dictionary):
	enemy_data = enemy
	enemy_max_hp = enemy.get("hp")
	enemy_hp = enemy_max_hp
	enemy_intent = enemy.get("intent", "攻击")

# 初始化战斗
func initialize_battle(enemy_id: int, deck: Array):
	current_enemy_id = enemy_id
	player_deck = deck.duplicate()
	player_hand.clear()
	player_discard.clear()
	
	# 初始化敌人状态（从敌人数据读取）
	if not enemy_data.is_empty():
		enemy_hp = enemy_max_hp
		enemy_intent = enemy_data.get("intent", "攻击")
	
	# 洗牌并抽初始手牌
	shuffle_deck()
	draw_cards(4)  # 开局抽4张牌
	
	# 切换到玩家回合
	start_player_turn()

# 洗牌
func shuffle_deck():
	player_deck.shuffle()

# 抽卡
func draw_cards(count: int):
	for i in range(count):
		if player_deck.size() > 0:
			var card = player_deck.pop_front()
			player_hand.append(card)
		else:
			# 如果牌堆空了，无法继续抽牌
			print("牌堆已空，无法继续抽牌")
			break
	
	emit_signal("hand_changed", player_hand)
	emit_signal("deck_changed", player_deck.size())
	
	# 检查手牌数量限制
	check_hand_limit()

# 检查手牌数量限制（可选，用于防止手牌过多）
func check_hand_limit():
	var max_hand_size = 7  # 最大手牌数量
	if player_hand.size() > max_hand_size:
		# 可以选择丢弃多余的手牌到弃牌区
		var excess_cards = player_hand.size() - max_hand_size
		for i in range(excess_cards):
			var discarded_card = player_hand.pop_back()
			player_discard.append(discarded_card)
		emit_signal("hand_changed", player_hand)
		emit_signal("discard_changed", player_discard.size())
		print("手牌超过限制，丢弃 ", excess_cards, " 张牌到弃牌区")

# 洗牌弃牌区（暂时保留，供特殊卡牌效果使用）
func reshuffle_discard():
	if player_discard.size() > 0:
		player_deck = player_discard.duplicate()
		player_discard.clear()
		player_deck.shuffle()
		emit_signal("discard_changed", player_discard.size())
		print("弃牌区洗牌，牌堆现在有 ", player_deck.size(), " 张牌")

# 开始玩家回合
func start_player_turn():
	current_state = BattleState.PLAYER_TURN
	
	# 玩家回合开始
	player_stats.on_turn_start()
	
	# 抽一张牌
	draw_cards(1)
	
	emit_signal("battle_state_changed", current_state)

# 结束玩家回合
func end_player_turn():
	# 玩家回合结束
	player_stats.on_turn_end()
	
	# 手牌保留，不进入弃牌区
	# 切换到敌人回合
	start_enemy_turn()

# 开始敌人回合
func start_enemy_turn():
	current_state = BattleState.ENEMY_TURN
	emit_signal("battle_state_changed", current_state)
	
	# 执行敌人行动
	execute_enemy_action()

# 执行敌人行动
func execute_enemy_action():
	# 根据敌人数据执行行动
	if not enemy_data.is_empty():
		var actions = enemy_data.get("actions", [])
		if actions.size() > 0:
			# 暂时使用第一个行动
			var action = actions[0]
			var damage = action.get("damage")
			enemy_intent = action.get("name", "攻击")
			
			print("敌人执行行动: ", enemy_intent, "，造成 ", damage, " 点伤害")
			player_take_damage(damage)
		else:
			# 如果没有行动数据，不造成伤害
			print("敌人没有行动数据")
	else:
		# 如果没有敌人数据，不造成伤害
		print("没有敌人数据")
	
	# 切换到玩家回合
	start_player_turn()

# 玩家受到伤害
func player_take_damage(damage: int):
	player_stats.take_damage(damage)
	
	# 检查玩家是否死亡
	if player_stats.is_dead():
		end_battle(false)

# 敌人受到伤害
func enemy_take_damage(damage: int):
	enemy_hp -= damage
	enemy_hp = max(0, enemy_hp)
	
	emit_signal("enemy_hp_changed", enemy_hp, enemy_max_hp)
	
	# 检查敌人是否死亡
	if enemy_hp <= 0:
		end_battle(true)

# 使用卡牌
func use_card(card_data: Dictionary):
	if current_state != BattleState.PLAYER_TURN:
		return
	
	var cost = card_data.get("cost", 0)
	if not player_stats.has_enough_energy(cost):
		return
	
	# 消耗能量
	player_stats.consume_energy(cost)
	
	# 从手牌中移除卡牌并放入弃牌区
	var card_index = -1
	for i in range(player_hand.size()):
		# 通过卡牌ID来比较，避免直接比较Dictionary
		if player_hand[i].get("id") == card_data.get("id"):
			card_index = i
			break
	
	if card_index >= 0:
		var used_card = player_hand[card_index]
		player_hand.remove_at(card_index)
		player_discard.append(used_card)
		emit_signal("hand_changed", player_hand)
		emit_signal("discard_changed", player_discard.size())
	
	# 执行卡牌效果
	execute_card_effect(card_data)

# 执行卡牌效果
func execute_card_effect(card_data: Dictionary):
	# 使用卡牌效果管理器执行效果
	if card_effect_manager:
		card_effect_manager.execute_card_effect(card_data)
	else:
		print("卡牌效果管理器未初始化")

# 结束战斗
func end_battle(victory: bool):
	current_state = BattleState.BATTLE_END
	emit_signal("battle_state_changed", current_state)
	emit_signal("battle_ended", victory)

# 获取敌人信息文本
func get_enemy_info_text() -> String:
	var text = "[b]敌人信息[/b]\n\n"
	text += "生命值: " + str(enemy_hp) + "/" + str(enemy_max_hp) + "\n"
	text += "意图: " + enemy_intent + "\n"
	return text

# 获取玩家信息文本
func get_player_info_text() -> String:
	var text = "[b]玩家信息[/b]\n\n"
	text += "等级: " + str(player_stats.get_current_level()) + "\n"
	text += "经验: " + str(player_stats.get_current_exp()) + "/" + str(player_stats.get_exp_to_next_level()) + "\n"
	text += "生命值: " + str(player_stats.get_current_hp()) + "/" + str(player_stats.get_max_hp()) + "\n"
	text += "能量: " + str(player_stats.get_current_energy()) + "/" + str(player_stats.get_max_energy()) + "\n"
	text += "基础攻击力: " + str(player_stats.get_base_attack()) + "\n"
	text += "幸运值: " + str(player_stats.get_luck()) + "\n"
	return text

# ==================== 信号处理函数 ====================

# 玩家生命值改变
func _on_player_hp_changed(current: int, max_hp: int):
	emit_signal("player_hp_changed", current, max_hp)

# 玩家能量改变
func _on_player_energy_changed(current: int, max_energy: int):
	emit_signal("energy_changed", current, max_energy)

# 玩家等级改变
func _on_player_level_changed(level: int):
	print("玩家等级提升至: ", level)

# 玩家经验值改变
func _on_player_exp_changed(current: int, required: int):
	pass  # 可以在这里添加经验值变化的处理 

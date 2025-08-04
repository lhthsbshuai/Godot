extends Node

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
var player_energy: int = 3
var max_energy: int = 3

# 玩家状态
var player_hp: int = 100
var player_max_hp: int = 100
var player_block: int = 0

# 敌人状态
var enemy_hp: int = 50
var enemy_max_hp: int = 50
var enemy_block: int = 0
var enemy_intent: String = "攻击"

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
	pass

# 初始化战斗
func initialize_battle(enemy_id: int, deck: Array):
	current_enemy_id = enemy_id
	player_deck = deck.duplicate()
	player_hand.clear()
	player_discard.clear()
	
	# 初始化玩家状态
	player_hp = player_max_hp
	player_block = 0
	player_energy = max_energy
	
	# 初始化敌人状态（这里应该从敌人数据中读取）
	enemy_hp = enemy_max_hp
	enemy_block = 0
	enemy_intent = "攻击"
	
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
	player_energy = max_energy
	player_block = 0
	
	# 抽一张牌
	draw_cards(1)
	
	emit_signal("battle_state_changed", current_state)
	emit_signal("energy_changed", player_energy, max_energy)

# 结束玩家回合
func end_player_turn():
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
	# 这里应该根据敌人类型执行不同的行动
	# 暂时简单实现
	var damage = 10
	player_take_damage(damage)
	
	# 切换到玩家回合
	start_player_turn()

# 玩家受到伤害
func player_take_damage(damage: int):
	var actual_damage = max(0, damage - player_block)
	player_hp -= actual_damage
	player_block = max(0, player_block - damage)
	
	emit_signal("player_hp_changed", player_hp, player_max_hp)
	
	# 检查玩家是否死亡
	if player_hp <= 0:
		end_battle(false)

# 敌人受到伤害
func enemy_take_damage(damage: int):
	var actual_damage = max(0, damage - enemy_block)
	enemy_hp -= actual_damage
	enemy_block = max(0, enemy_block - damage)
	
	emit_signal("enemy_hp_changed", enemy_hp, enemy_max_hp)
	
	# 检查敌人是否死亡
	if enemy_hp <= 0:
		end_battle(true)

# 使用卡牌
func use_card(card_data: Dictionary):
	if current_state != BattleState.PLAYER_TURN:
		return
	
	var cost = card_data.get("cost", 0)
	if player_energy < cost:
		return
	
	# 消耗能量
	player_energy -= cost
	emit_signal("energy_changed", player_energy, max_energy)
	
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
	var card_type = card_data.get("type", "")
	var description = card_data.get("description", "")
	
	match card_type:
		"攻击":
			# 简单实现：造成8点伤害
			enemy_take_damage(8)
		"防御":
			# 简单实现：获得5点格挡
			player_block += 5
			emit_signal("player_hp_changed", player_hp, player_max_hp)
		_:
			# 其他类型的卡牌
			print("使用卡牌: ", card_data.get("name", ""))

# 结束战斗
func end_battle(victory: bool):
	current_state = BattleState.BATTLE_END
	emit_signal("battle_state_changed", current_state)
	emit_signal("battle_ended", victory)

# 获取敌人信息文本
func get_enemy_info_text() -> String:
	var text = "[b]敌人信息[/b]\n\n"
	text += "生命值: " + str(enemy_hp) + "/" + str(enemy_max_hp) + "\n"
	text += "格挡: " + str(enemy_block) + "\n"
	text += "意图: " + enemy_intent + "\n"
	return text

# 获取玩家信息文本
func get_player_info_text() -> String:
	var text = "[b]玩家信息[/b]\n\n"
	text += "生命值: " + str(player_hp) + "/" + str(player_max_hp) + "\n"
	text += "格挡: " + str(player_block) + "\n"
	text += "能量: " + str(player_energy) + "/" + str(max_energy) + "\n"
	return text 

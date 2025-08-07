extends Node2D

# A Godot node that draws rarity probability curves based on Luck
# Exported parameters for tuning
@export var k: float = 0.03  # 调整k值使曲线更平滑
@export var max_luck: float = 100.0
@export var graph_size := Vector2(600, 400) # 减小图表尺寸
@export var margin := 80                  # 增大边距
@export var line_thickness := 3
@export var font: Font
@export var font_size: int = 16

# 当前显示的幸运值（用于交互）
var current_luck: float = 0.0

# Colors for lines
var colors := [
	Color.WHITE,
	Color.GREEN,
	Color.BLUE,
	Color.PURPLE,
	Color(1, 0.843, 0, 1),  # 金色 (RGB 255,215,0)
	Color.RED
]

var labels := ["白", "绿", "蓝", "紫", "金", "红"]

# 关键节点数据：幸运值 -> [白, 绿, 蓝, 紫, 金, 红]
var key_points = {
	0: [80, 20, 0, 0, 0, 0],
	10: [75, 25, 10, 0, 0, 0],
	20: [50, 35, 14, 1, 0, 0],
	30: [35, 40, 20, 5, 0, 0],
	40: [20, 45, 25, 9, 1, 0],
	50: [15, 35, 30, 15, 5, 0],
	60: [10, 25, 35, 20, 10, 0],
	70: [9, 20, 33, 25, 12, 1],
	80: [5, 15, 29, 30, 15, 6],
	90: [0, 7, 25, 42, 23, 13],
	100: [0, 0, 20, 35, 25, 20]
}

# 平滑插值函数 - 使用Catmull-Rom样条，并确保概率合理性
func smooth_interpolate(x: float, x_values: Array, y_values: Array) -> float:
	if x_values.size() != y_values.size() or x_values.size() < 2:
		return 0.0
	
	# 如果x超出范围，返回边界值
	if x <= x_values[0]:
		return y_values[0]
	if x >= x_values[x_values.size() - 1]:
		return y_values[y_values.size() - 1]
	
	# 找到x所在的区间
	var i = 0
	for j in range(x_values.size() - 1):
		if x >= x_values[j] and x <= x_values[j + 1]:
			i = j
			break
	
	# 获取四个控制点用于Catmull-Rom插值
	var p0 = y_values[max(0, i - 1)]
	var p1 = y_values[i]
	var p2 = y_values[i + 1]
	var p3 = y_values[min(y_values.size() - 1, i + 2)]
	
	# 计算插值参数t (0到1之间)
	var t = (x - x_values[i]) / (x_values[i + 1] - x_values[i])
	
	# Catmull-Rom插值公式
	var t2 = t * t
	var t3 = t2 * t
	var result = 0.5 * (
		(-p0 + 3*p1 - 3*p2 + p3) * t3 +
		(2*p0 - 5*p1 + 4*p2 - p3) * t2 +
		(-p0 + p2) * t +
		(2*p1)
	)
	
	# 确保结果非负且在合理范围内
	result = max(0.0, result)
	result = min(100.0, result)
	
	return result

# Compute rarity probabilities for a given luck value
func get_rarity_probs(luck: float) -> PackedFloat32Array:
	var probs := []
	
	# 准备插值数据
	var x_values = key_points.keys()
	x_values.sort()
	
	# 对每个稀有度进行平滑插值
	for rarity_index in range(6):  # 0=白, 1=绿, 2=蓝, 3=紫, 4=金, 5=红
		var y_values = []
		for x in x_values:
			y_values.append(key_points[x][rarity_index])
		
		var prob = smooth_interpolate(luck, x_values, y_values) / 100.0  # 转换为0-1范围
		probs.append(prob)
	
	# 确保所有概率非负
	for i in range(probs.size()):
		probs[i] = max(0.0, probs[i])
	
	# 归一化概率总和为1
	var total_prob = 0.0
	for p in probs:
		total_prob += p
	
	if total_prob > 0:
		for i in range(probs.size()):
			probs[i] = probs[i] / total_prob
	else:
		# 如果总和为0，给白色一个默认概率
		probs[0] = 1.0
	
	return probs

# Public interface: query probability of a specific rarity at a given luck
func get_probability(rarity_index: int, luck: float) -> float:
	var probs = get_rarity_probs(luck)
	if rarity_index >= 0 and rarity_index < probs.size():
		return probs[rarity_index]
	return 0.0

# 简单的文本绘制函数，不依赖字体
func draw_simple_text(pos: Vector2, text: String, color: Color = Color.WHITE):
	# 尝试使用默认字体，如果失败则跳过
	if font:
		draw_string(font, pos, text, 0, -1.0, font_size, color)
	elif ThemeDB.fallback_font:
		draw_string(ThemeDB.fallback_font, pos, text, 0, -1.0, font_size, color)

func _ready():
	queue_redraw()
	test_probabilities()

# 添加测试函数
func test_probabilities():
	print("=== 概率测试 ===")
	
	# 测试多个幸运值点
	var test_luck_values = [0, 7, 24, 36, 46, 59, 68, 70, 80, 90, 100]
	
	for luck in test_luck_values:
		var probs = get_rarity_probs(luck)
		var total = 0.0
		
		print("幸运值 ", luck, " 时:")
		for i in range(probs.size()):
			var prob_percent = round(probs[i] * 1000) / 10.0
			print("  ", labels[i], ": ", prob_percent, "%")
			total += probs[i]
		
		print("  总和: ", round(total * 1000) / 10.0, "%")
		print("")

func _draw():
	# Draw background
	draw_rect(Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size), Color(0.1, 0.1, 0.1))
	
	# Draw title
	draw_simple_text(Vector2(20, 30), "幸运值概率曲线图", Color.WHITE)
	
	# Draw axes
	var origin = Vector2(margin, graph_size.y + margin)
	var end_x = origin.x + graph_size.x
	var end_y = origin.y - graph_size.y
	draw_line(origin, Vector2(end_x, origin.y), Color.GRAY, 2)  # X轴
	draw_line(origin, Vector2(origin.x, end_y), Color.GRAY, 2)  # Y轴
	
	# Draw axis labels
	# X轴标题
	draw_simple_text(Vector2(origin.x + graph_size.x/2, origin.y + 40), "幸运值", Color.WHITE)
	
	# Y轴标题
	draw_simple_text(Vector2(origin.x - 60, origin.y - graph_size.y/2), "概率", Color.WHITE)
	
	# X轴端点标签
	draw_simple_text(Vector2(origin.x, origin.y + 20), "0", Color.GRAY)
	draw_simple_text(Vector2(end_x - 15, origin.y + 20), str(int(max_luck)), Color.GRAY)
	
	# Y轴端点标签
	draw_simple_text(Vector2(origin.x - 40, origin.y - 10), "1.0", Color.GRAY)
	draw_simple_text(Vector2(origin.x - 40, end_y + 10), "0.0", Color.GRAY)

	# Draw grid lines and tick marks
	for i in range(1, 10):
		var x = origin.x + (graph_size.x / 10) * i
		draw_line(Vector2(x, origin.y), Vector2(x, end_y), Color(0.3, 0.3, 0.3), 1)
		
		var y = origin.y - (graph_size.y / 10) * i
		draw_line(Vector2(origin.x, y), Vector2(end_x, y), Color(0.3, 0.3, 0.3), 1)
		
		# X轴刻度标签
		var tick_value = (max_luck / 10) * i
		draw_simple_text(Vector2(x - 8, origin.y + 20), str(int(tick_value)), Color.GRAY)
		
		# Y轴刻度标签
		var tick_value_y = i / 10.0
		draw_simple_text(Vector2(origin.x - 35, y + 5), str(tick_value_y), Color.GRAY)

	# Plot curves
	var points_count = 200
	for i in range(colors.size()):
		var verts = PackedVector2Array()
		for j in range(points_count):
			var t = float(j) / (points_count - 1)
			var luck = t * max_luck
			var prob = get_probability(i, luck)
			var x = origin.x + t * graph_size.x
			var y = origin.y - prob * graph_size.y
			verts.append(Vector2(x, y))
		
		draw_polyline(verts, colors[i], line_thickness)

	# Draw legend
	draw_legend(origin + Vector2(graph_size.x + 10, 0))

# 绘制图例
func draw_legend(pos: Vector2):
	draw_simple_text(pos, "图例:", Color.WHITE)
	pos.y += 25
	
	for i in range(labels.size()):
		# 绘制颜色方块
		var rect_pos = pos + Vector2(0, i * 20)
		draw_rect(Rect2(rect_pos, Vector2(15, 12)), colors[i])
		draw_rect(Rect2(rect_pos, Vector2(15, 12)), Color.WHITE, false, 1)
		
		# 绘制标签
		draw_simple_text(rect_pos + Vector2(20, 8), labels[i], colors[i])

# 设置当前幸运值（用于交互）
func set_current_luck(luck: float):
	current_luck = clamp(luck, 0, max_luck)
	queue_redraw()

# Example API for battle use:
# Call roll_drop(level) within battle logic to spawn based on luck
func roll_drop(level: int) -> int:
	# Returns index of rarity dropped
	var luck = clamp(level, 0, max_luck)
	var ps = get_rarity_probs(luck)
	var r = randf()
	var cum = 0.0
	for i in range(ps.size()):
		cum += ps[i]
		if r < cum:
			return i
	return 0  # fallback

extends Node2D

# 网格设置
@export var grid_width = 9
@export var grid_height = 5
@export var cell_size = 64
@export var cell_spacing = 10

# 网格偏移
@export var grid_offset = Vector2(50, 50)

# 网格状态 - 存储每个格子的植物
var grid = {}

# 容器引用
onready var plants_container = $PlantsContainer
onready var zombies_container = $ZombiesContainer
onready var debug_draw = $DebugDraw

func _ready():
	# 初始化网格
	initialize_grid()

	# 启用调试绘制（开发时）
	# set_debug_draw(true)

func initialize_grid():
	grid.clear()
	for x in range(grid_width):
		for y in range(grid_height):
			grid[Vector2i(x, y)] = null

func _draw():
	# 绘制网格线（调试用）
	if Engine.is_editor_hint():
		draw_grid_lines()

func draw_grid_lines():
	var total_cell_size = cell_size + cell_spacing

	# 绘制垂直线
	for x in range(grid_width + 1):
		var start_pos = grid_offset + Vector2(x * total_cell_size, 0)
		var end_pos = grid_offset + Vector2(x * total_cell_size, grid_height * total_cell_size)
		draw_line(start_pos, end_pos, Color(0.5, 0.5, 0.5, 0.3), 1)

	# 绘制水平线
	for y in range(grid_height + 1):
		var start_pos = grid_offset + Vector2(0, y * total_cell_size)
		var end_pos = grid_offset + Vector2(grid_width * total_cell_size, y * total_cell_size)
		draw_line(start_pos, end_pos, Color(0.5, 0.5, 0.5, 0.3), 1)

func set_debug_draw(enabled):
	if enabled:
		set_process(true)
		queue_redraw()
	else:
		set_process(false)

# 世界坐标转网格坐标
func world_to_grid(world_pos):
	var local_pos = world_pos - global_position - grid_offset
	var total_cell_size = cell_size + cell_spacing
	var grid_x = int(local_pos.x / total_cell_size)
	var grid_y = int(local_pos.y / total_cell_size)
	return Vector2i(grid_x, grid_y)

# 网格坐标转世界坐标（格子中心）
func grid_to_world(grid_pos):
	var total_cell_size = cell_size + cell_spacing
	var local_pos = Vector2(
		grid_pos.x * total_cell_size + total_cell_size / 2,
		grid_pos.y * total_cell_size + total_cell_size / 2
	)
	return global_position + grid_offset + local_pos

# 检查网格坐标是否有效
func is_valid_grid_position(grid_pos):
	return grid_pos.x >= 0 and grid_pos.x < grid_width and grid_pos.y >= 0 and grid_pos.y < grid_height

# 检查格子是否为空
func is_cell_empty(grid_pos):
	if not is_valid_grid_position(grid_pos):
		return false
	return grid.get(grid_pos) == null

# 在指定格子放置植物
func place_plant(plant_scene, grid_pos):
	if not is_cell_empty(grid_pos):
		print("Cell is already occupied: ", grid_pos)
		return null

	var plant = plant_scene.instantiate()
	plant.global_position = grid_to_world(grid_pos)
	plant.add_to_group("plants")

	# 添加到容器
	plants_container.add_child(plant)

	# 更新网格状态
	grid[grid_pos] = plant

	# 监听植物死亡信号，清理网格
	if plant.has_signal("tree_exited"):
		plant.tree_exited.connect(_on_plant_removed.bind(grid_pos))

	print("Plant placed at: ", grid_pos)
	return plant

# 获取指定格子的植物
func get_plant_at(grid_pos):
	if not is_valid_grid_position(grid_pos):
		return null
	return grid.get(grid_pos)

# 移除指定格子的植物
func remove_plant_at(grid_pos):
	var plant = get_plant_at(grid_pos)
	if plant:
		plant.queue_free()
		grid[grid_pos] = null
		return true
	return false

# 清理已移除植物的网格引用
func _on_plant_removed(grid_pos):
	if grid.has(grid_pos) and (grid[grid_pos] == null or not is_instance_valid(grid[grid_pos])):
		grid[grid_pos] = null

# 获取最近的空格子
func get_nearest_empty_cell(world_pos):
	var grid_pos = world_to_grid(world_pos)
	if is_cell_empty(grid_pos):
		return grid_pos

	# 搜索最近的空格子
	var nearest_dist = INF
	var nearest_cell = grid_pos

	for x in range(grid_width):
		for y in range(grid_height):
			var pos = Vector2i(x, y)
			if is_cell_empty(pos):
				var world = grid_to_world(pos)
				var dist = world_pos.distance_squared_to(world)
				if dist < nearest_dist:
					nearest_dist = dist
					nearest_cell = pos

	return nearest_cell

# 获取指定行的所有植物
func get_plants_in_row(row):
	var plants = []
	for x in range(grid_width):
		var grid_pos = Vector2i(x, row)
		var plant = get_plant_at(grid_pos)
		if plant:
			plants.append(plant)
	return plants

# 获取指定列的所有植物
func get_plants_in_column(column):
	var plants = []
	for y in range(grid_height):
		var grid_pos = Vector2i(column, y)
		var plant = get_plant_at(grid_pos)
		if plant:
			plants.append(plant)
	return plants

# 清除所有植物
func clear_all_plants():
	for pos in grid.keys():
		if grid[pos] != null:
			grid[pos].queue_free()
			grid[pos] = null

# 获取网格尺寸信息
func get_grid_dimensions():
	return {
		"width": grid_width,
		"height": grid_height,
		"cell_size": cell_size,
		"cell_spacing": cell_spacing,
		"total_width": grid_width * (cell_size + cell_spacing),
		"total_height": grid_height * (cell_size + cell_spacing)
	}

# 获取行Y坐标（世界坐标）
func get_row_y_position(row):
	var total_cell_size = cell_size + cell_spacing
	return global_position.y + grid_offset.y + row * total_cell_size + total_cell_size / 2

# 获取列X坐标（世界坐标）
func get_column_x_position(column):
	var total_cell_size = cell_size + cell_spacing
	return global_position.x + grid_offset.x + column * total_cell_size + total_cell_size / 2

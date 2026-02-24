extends Node2D

# 游戏状态
enum GameState { PLAYING, PAUSED, GAME_OVER }
var current_state = GameState.PLAYING

# 游戏数据
var score = 0
var sun = 100
var wave = 1
var zombies_killed = 0

# 生成设置
@export var zombie_spawn_interval = 3.0
@export var sun_spawn_interval = 5.0
@export var wave_zombie_increase = 2

# 僵尸生成计数
var zombies_spawned_this_wave = 0
var zombies_per_wave = 5

# 场景引用
@onready var score_label = $UI/ScoreLabel
@onready var sun_label = $UI/SunLabel
@onready var wave_label = $UI/WaveLabel
@onready var game_over_panel = $UI/GameOverPanel
@onready var final_score_label = $UI/GameOverPanel/FinalScoreLabel
@onready var shooter_card = $UI/PlantCardBar/ShooterCard
@onready var defender_card = $UI/PlantCardBar/DefenderCard
@onready var spawn_timer = $SpawnTimer
@onready var zombie_spawn_timer = $ZombieSpawnTimer
@onready var game_board = $GameBoard

# 植物选择
var selected_plant = "shooter"  # "shooter" 或 "defender"
var plant_costs = {"shooter": 100, "defender": 50}

# 预加载场景
var zombie_scene = preload("res://scenes/zombie.tscn")
var plant_shooter_scene = preload("res://scenes/plant_shooter.tscn")
var plant_defender_scene = preload("res://scenes/plant_defender.tscn")

func _ready():
	# 初始化UI
	update_ui()
	update_card_selection()

	# 设置计时器
	zombie_spawn_timer.wait_time = zombie_spawn_interval
	spawn_timer.wait_time = sun_spawn_interval

	print("Game started! Wave: ", wave)

func _on_shooter_card_pressed():
	selected_plant = "shooter"
	update_card_selection()

func _on_defender_card_pressed():
	selected_plant = "defender"
	update_card_selection()

func update_card_selection():
	if shooter_card:
		shooter_card.modulate = Color(1.0, 0.9, 0.2) if selected_plant == "shooter" else Color(0.55, 0.55, 0.55)
	if defender_card:
		defender_card.modulate = Color(1.0, 0.9, 0.2) if selected_plant == "defender" else Color(0.55, 0.55, 0.55)

func _unhandled_input(event):
	if current_state != GameState.PLAYING:
		return

	# 左键点击放置植物
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cost = plant_costs[selected_plant]
		if not can_afford(cost):
			print("Not enough sun! Need: ", cost)
			return

		var grid_pos = game_board.world_to_grid(get_global_mouse_position())
		if not game_board.is_valid_grid_position(grid_pos):
			return
		if not game_board.is_cell_empty(grid_pos):
			print("Cell occupied: ", grid_pos)
			return

		spend_sun(cost)
		var scene = plant_shooter_scene if selected_plant == "shooter" else plant_defender_scene
		game_board.place_plant(scene, grid_pos)

func _process(delta):
	# 检查游戏状态
	match current_state:
		GameState.PLAYING:
			check_wave_complete()
		GameState.GAME_OVER:
			pass

func _on_zombie_spawn_timer_timeout():
	if current_state != GameState.PLAYING:
		return
	spawn_zombie()

func _on_spawn_timer_timeout():
	if current_state != GameState.PLAYING:
		return
	# 生成阳光（在随机位置）
	spawn_sun()

func spawn_zombie():
	if not game_board:
		return

	# 获取随机行
	var row = randi() % 5 # 假设有5行

	# 计算生成位置
	var spawn_pos = game_board.grid_to_world(Vector2i(9, row)) # 从右侧生成
	spawn_pos.x += 100 # 稍微偏右，从屏幕外进入

	# 实例化僵尸
	var zombie = zombie_scene.instantiate()
	zombie.global_position = spawn_pos

	# 根据波数增加僵尸强度
	var health_multiplier = 1.0 + (wave - 1) * 0.2
	zombie.health = int(zombie.health * health_multiplier)

	game_board.get_node("ZombiesContainer").add_child(zombie)
	zombies_spawned_this_wave += 1

	# 调整生成速度（随着波数增加，生成更快）
	var new_interval = max(1.0, zombie_spawn_interval - (wave * 0.2))
	zombie_spawn_timer.wait_time = new_interval

func spawn_sun():
	# 增加阳光值
	add_sun(25)

	# 显示阳光掉落效果（可选）
	show_sun_drop_effect()

func show_sun_drop_effect():
	# 可以在这里添加阳光掉落的视觉反馈
	pass

func check_wave_complete():
	# 检查是否生成完当前波次的所有僵尸
	if zombies_spawned_this_wave >= zombies_per_wave:
		# 检查是否还有僵尸存活
		var zombies_remaining = get_tree().get_nodes_in_group("zombies").size()
		if zombies_remaining == 0:
			start_next_wave()

func start_next_wave():
	wave += 1
	zombies_spawned_this_wave = 0
	zombies_per_wave += wave_zombie_increase

	# 增加难度
	zombie_spawn_interval = max(1.0, zombie_spawn_interval - 0.1)
	zombie_spawn_timer.wait_time = zombie_spawn_interval

	# 奖励阳光
	add_sun(50)

	update_ui()
	print("Wave ", wave, " started! Zombies this wave: ", zombies_per_wave)

func add_score(points):
	score += points
	zombies_killed += 1
	update_ui()

func add_sun(amount):
	sun += amount
	update_ui()

func spend_sun(amount):
	if sun >= amount:
		sun -= amount
		update_ui()
		return true
	return false

func can_afford(amount):
	return sun >= amount

func update_ui():
	if score_label:
		score_label.text = "Score: %d" % score
	if sun_label:
		sun_label.text = "Sun: %d" % sun
	if wave_label:
		wave_label.text = "Wave: %d" % wave

func game_over():
	if current_state == GameState.GAME_OVER:
		return

	current_state = GameState.GAME_OVER

	# 暂停整个场景树（僵尸、子弹、植物全部停止）
	get_tree().paused = true

	# 显示游戏结束面板
	if game_over_panel:
		game_over_panel.visible = true
	if final_score_label:
		final_score_label.text = "Final Score: %d" % score

	print("Game Over! Final Score: ", score)

func _on_restart_button_pressed():
	restart_game()

func restart_game():
	# 先恢复场景树
	get_tree().paused = false

	# 重置游戏数据
	score = 0
	sun = 100
	wave = 1
	zombies_killed = 0
	zombies_spawned_this_wave = 0
	zombies_per_wave = 5
	current_state = GameState.PLAYING

	# 清除所有僵尸
	var zombies = get_tree().get_nodes_in_group("zombies")
	for zombie in zombies:
		zombie.queue_free()

	# 清除所有子弹
	var bullets = get_tree().get_nodes_in_group("bullets")
	for bullet in bullets:
		bullet.queue_free()

	# 清除所有植物（可选，或者保留）
	var plants = get_tree().get_nodes_in_group("plants")
	for plant in plants:
		plant.queue_free()

	# 重置计时器
	zombie_spawn_timer.wait_time = zombie_spawn_interval
	zombie_spawn_timer.start()
	spawn_timer.start()

	# 隐藏游戏结束面板
	if game_over_panel:
		game_over_panel.visible = false

	update_ui()
	print("Game restarted!")

func pause_game():
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		get_tree().paused = true

func resume_game():
	if current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		get_tree().paused = false

func get_game_state():
	return current_state

func is_playing():
	return current_state == GameState.PLAYING

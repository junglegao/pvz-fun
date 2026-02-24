extends CharacterBody2D

@export var health = 100
@export var speed = 30.0
@export var damage = 10
@export var eat_interval = 1.0
@export var score_value = 10

var is_eating = false
var current_target = null
var can_eat = true

onready var sprite = $Sprite2D
onready var eat_timer = $EatTimer
onready var collision_shape = $CollisionShape2D
onready var hit_area = $HitArea

func _ready():
	add_to_group("zombies")

	# 设置吃食计时器
	eat_timer.wait_time = eat_interval
	eat_timer.one_shot = true
	eat_timer.timeout.connect(_on_eat_timer_timeout)

	# 创建碰撞形状
	if not collision_shape:
		collision_shape = CollisionShape2D.new()
		collision_shape.name = "CollisionShape2D"
		var shape = RectangleShape2D.new()
		shape.size = Vector2(50, 70)
		collision_shape.shape = shape
		add_child(collision_shape)

	# 创建打击区域（检测前方的植物）
	if not hit_area:
		hit_area = Area2D.new()
		hit_area.name = "HitArea"
		add_child(hit_area)

		var hit_shape = CollisionShape2D.new()
		hit_shape.name = "HitShape"
		var shape = RectangleShape2D.new()
		shape.size = Vector2(20, 60)
		hit_shape.shape = shape
		hit_shape.position = Vector2(-35, 0)
		hit_area.add_child(hit_shape)

	# 连接信号
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	hit_area.body_exited.connect(_on_hit_area_body_exited)

func _physics_process(delta):
	if is_eating:
		velocity = Vector2.ZERO
	else:
		velocity = Vector2(-speed, 0)

	move_and_slide()

	# 检查是否到达左边界（游戏结束条件）
	if global_position.x < 150:
		reach_house()

func _on_hit_area_body_entered(body):
	if body.is_in_group("plants"):
		is_eating = true
		current_target = body
		try_eat()

func _on_hit_area_body_exited(body):
	if body == current_target:
		is_eating = false
		current_target = null

func try_eat():
	if not can_eat or not is_instance_valid(current_target):
		return

	can_eat = false
	eat_timer.start()

	# 对植物造成伤害
	if current_target.has_method("take_damage"):
		current_target.take_damage(damage)

func _on_eat_timer_timeout():
	can_eat = true
	if is_eating and is_instance_valid(current_target):
		try_eat()

func take_damage(damage_amount):
	health -= damage_amount

	# 受伤闪烁效果
	if sprite:
		sprite.modulate = Color(1, 0.5, 0.5)
		await get_tree().create_timer(0.1).timeout
		if is_instance_valid(sprite):
			sprite.modulate = Color(1, 1, 1)

	if health <= 0:
		die()

func die():
	# 通知游戏管理器增加分数
	var game_manager = get_tree().current_scene
	if game_manager and game_manager.has_method("add_score"):
		game_manager.add_score(score_value)

	# 播放死亡动画（如果有）
	# 简单淡出效果
	if sprite:
		var tween = create_tween()
		tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
		tween.tween_callback(queue_free)
	else:
		queue_free()

func reach_house():
	# 僵尸到达房子，游戏结束
	var game_manager = get_tree().current_scene
	if game_manager and game_manager.has_method("game_over"):
		game_manager.game_over()

	queue_free()

func get_grid_row():
	# 返回僵尸所在的网格行
	var game_board = get_parent()
	if game_board and game_board.has_method("world_to_grid"):
		var grid_pos = game_board.world_to_grid(global_position)
		return grid_pos.y
	return -1

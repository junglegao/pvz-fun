extends StaticBody2D

@export var health = 100
@export var shoot_damage = 25
@export var shoot_interval = 1.5

var bullet_scene = preload("res://scenes/bullet.tscn")
var can_shoot = false

@onready var shoot_timer = $ShootTimer
@onready var detection_area = $DetectionArea

func _ready():
	shoot_timer.wait_time = shoot_interval
	shoot_timer.start()

	# 创建碰撞形状
	var collision_shape = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(60, 60)
	collision_shape.shape = shape
	$CollisionShape2D.queue_free()
	add_child(collision_shape)
	collision_shape.name = "CollisionShape2D"

	# 创建检测区域碰撞形状（检测前方是否有僵尸）
	var detect_shape = CollisionShape2D.new()
	var detect_rect = RectangleShape2D.new()
	detect_rect.size = Vector2(800, 64) # 向前检测
	detect_shape.shape = detect_rect
	detect_shape.position = Vector2(400, 0)
	detection_area.add_child(detect_shape)
	detect_shape.name = "DetectionShape"

	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)

func _on_detection_body_entered(body):
	if body.is_in_group("zombies"):
		can_shoot = true

func _on_detection_body_exited(body):
	if body.is_in_group("zombies"):
		# 检查是否还有僵尸
		can_shoot = false
		for b in detection_area.get_overlapping_bodies():
			if b.is_in_group("zombies"):
				can_shoot = true
				break

func _on_shoot_timer_timeout():
	if can_shoot:
		shoot()

func shoot():
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position + Vector2(40, 0)
	bullet.damage = shoot_damage
	get_tree().current_scene.add_child(bullet)

func take_damage(damage):
	health -= damage
	if health <= 0:
		die()

func die():
	queue_free()

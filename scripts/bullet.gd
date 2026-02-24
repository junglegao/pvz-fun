extends Area2D

@export var speed = 300.0
@export var damage = 25
@export var max_distance = 1000.0

var start_position
var traveled_distance = 0.0

func _ready():
	add_to_group("bullets")
	start_position = global_position

	# 创建碰撞形状
	var collision_shape = CollisionShape2D.new()
	collision_shape.name = "CollisionShape2D"
	var shape = RectangleShape2D.new()
	shape.size = Vector2(20, 10)
	collision_shape.shape = shape
	add_child(collision_shape)

	# 创建视觉效果（子弹精灵）
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"

	# 使用简单的渐变纹理创建子弹外观
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color(0.2, 0.8, 0.2), Color(0.1, 0.5, 0.1)])
	var texture = GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 20
	texture.height = 10
	texture.fill = GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0, 0.5)
	texture.fill_to = Vector2(1, 0.5)

	sprite.texture = texture
	add_child(sprite)

	# 连接碰撞信号
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta):
	# 向右移动
	var velocity = Vector2.RIGHT * speed * delta
	position += velocity

	# 计算移动距离
	traveled_distance = global_position.distance_to(start_position)

	# 超出最大距离销毁
	if traveled_distance > max_distance:
		queue_free()

	# 超出屏幕右边界销毁
	if global_position.x > 1300:
		queue_free()

func _on_body_entered(body):
	# 击中僵尸（CharacterBody2D）
	if body.is_in_group("zombies"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		hit_effect()

func _on_area_entered(area):
	# 击中僵尸的Area2D（如果有）
	if area.is_in_group("zombies") or (area.get_parent() and area.get_parent().is_in_group("zombies")):
		var zombie = area if area.is_in_group("zombies") else area.get_parent()
		if zombie and zombie.has_method("take_damage"):
			zombie.take_damage(damage)
		hit_effect()

func hit_effect():
	# 创建击中效果
	create_hit_particle()
	queue_free()

func create_hit_particle():
	# 简单的击中粒子效果
	var particle = CPUParticles2D.new()
	particle.global_position = global_position
	particle.emitting = true
	particle.one_shot = true
	particle.explosiveness = 1.0
	particle.lifetime = 0.3
	particle.initial_velocity_min = 50
	particle.initial_velocity_max = 100
	particle.scale_amount_min = 2
	particle.scale_amount_max = 4
	particle.color = Color(0.2, 0.8, 0.2)

	get_tree().current_scene.add_child(particle)

	# 自动清理粒子
	await get_tree().create_timer(0.5).timeout
	if is_instance_valid(particle):
		particle.queue_free()

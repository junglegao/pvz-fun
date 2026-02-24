extends StaticBody2D

@export var health = 300

func _ready():
	# 创建碰撞形状
	var collision_shape = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(60, 60)
	collision_shape.shape = shape
	$CollisionShape2D.queue_free()
	add_child(collision_shape)
	collision_shape.name = "CollisionShape2D"

func take_damage(damage):
	health -= damage
	if health <= 0:
		die()

func die():
	queue_free()

extends Node

var bullet_pool: Array = []
var active_bullets: Array = []
var max_pool_size: int = 100
var bullet_scene: PackedScene = null

var total_bullets_fired: int = 0
var total_bullets_hit: int = 0

func _ready():
    bullet_scene = preload("res://scenes/bullet.tscn")
    initialize_pool()

func initialize_pool():
    for i in range(min(20, max_pool_size)):
        create_bullet_in_pool()

func create_bullet_in_pool():
    if bullet_pool.size() >= max_pool_size:
        return null
    
    var bullet = bullet_scene.instantiate()
    bullet.visible = false
    add_child(bullet)
    bullet_pool.append(bullet)
    return bullet

func spawn_bullet(start_pos: Vector2, damage: int = 25, speed: float = 300.0):
    var bullet = get_bullet_from_pool()
    if not bullet:
        bullet = bullet_scene.instantiate()
        add_child(bullet)
    
    bullet.global_position = start_pos
    bullet.damage = damage
    bullet.speed = speed
    bullet.visible = true
    
    active_bullets.append(bullet)
    total_bullets_fired += 1
    
    bullet.add_to_group("bullets")
    
    return bullet

func get_bullet_from_pool():
    if bullet_pool.size() == 0:
        return null
    
    var bullet = bullet_pool.pop_back()
    return bullet

func return_bullet(bullet):
    if is_instance_valid(bullet):
        bullet.visible = false
        if bullet in active_bullets:
            active_bullets.erase(bullet)
        
        if bullet_pool.size() < max_pool_size:
            bullet_pool.append(bullet)
        else:
            bullet.queue_free()

func cleanup_bullet(bullet):
    if is_instance_valid(bullet):
        if bullet in active_bullets:
            active_bullets.erase(bullet)
        bullet.queue_free()

func cleanup_all_bullets():
    for bullet in active_bullets:
        if is_instance_valid(bullet):
            bullet.queue_free()
    active_bullets.clear()

func clear_pool():
    for bullet in bullet_pool:
        if is_instance_valid(bullet):
            bullet.queue_free()
    bullet_pool.clear()

func get_stats():
    return {
        "total_fired": total_bullets_fired,
        "total_hit": total_bullets_hit,
        "active_count": active_bullets.size(),
        "pool_size": bullet_pool.size()
    }

func record_hit():
    total_bullets_hit += 1

extends Node2D
class_name Enemy

@export var health_component: HealthComponent
@export var enemy_data: EnemyData

@onready var sprite2D: Sprite2D = $Sprite2D

var texture: Texture2D = preload("res://assets/monsters.png")

func _ready() -> void:
	sprite2D.set_texture(texture)
	sprite2D.set_region_enabled(true)
	sprite2D.set_region_rect(enemy_data.enemy_database[0].atlas_region)
	
	health_component.reset(enemy_data.enemy_database[0].max_health)

func respawn() -> void:
	var new_enemy: EnemyData = enemy_data.enemy_database[randi_range(0, enemy_data.enemy_database.size())]
	health_component.reset(new_enemy.max_health)

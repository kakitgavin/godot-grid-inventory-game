extends Node2D
class_name Enemy

@export var health_component: HealthComponent
@export var enemy_data: EnemyData

@onready var sprite2D: Sprite2D = $Sprite2D

var texture: Texture2D = preload("res://assets/monsters.png")

func _ready() -> void:
	var new_enemy_data: EnemyData = enemy_data.enemy_database[randi_range(0, enemy_data.enemy_database.size() - 1)]
	sprite2D.set_texture(texture)
	sprite2D.set_region_enabled(true)
	sprite2D.set_region_rect(new_enemy_data.atlas_region)
	
	health_component.reset(new_enemy_data.max_health)

func respawn() -> void:
	var new_enemy_data: EnemyData = enemy_data.enemy_database[randi_range(0, enemy_data.enemy_database.size() - 1)]
	health_component.reset(new_enemy_data.max_health)
	sprite2D.set_region_rect(new_enemy_data.atlas_region)

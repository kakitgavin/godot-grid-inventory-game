extends Node2D
class_name Enemy

@export var health_component: HealthComponent
var current_data: EnemyData
var texture: Texture2D = preload("res://assets/monsters.png")
const ENEMY_CATALOG: EnemyCatalog = preload("res://resources/enemy_catalog.tres")

@onready var sprite2D: Sprite2D = $Sprite2D

func _ready() -> void:
	current_data = ENEMY_CATALOG.enemies.pick_random()
	apply_enemy_data()

func apply_enemy_data() -> void:
	sprite2D.set_texture(texture)
	sprite2D.set_region_enabled(true)
	sprite2D.set_region_rect(current_data.atlas_region)
	health_component.reset(current_data.max_health)

func respawn() -> void:
	current_data = ENEMY_CATALOG.enemies.pick_random()
	health_component.reset(current_data.max_health)
	sprite2D.set_region_rect(current_data.atlas_region)

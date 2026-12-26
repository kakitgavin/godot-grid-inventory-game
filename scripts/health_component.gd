extends Node2D
class_name HealthComponent

@export var max_health: int
var current_health: int

signal health_changed(current_health: int, max_health: int)
signal died

@onready var health_bar: ProgressBar = $HealthBar

func _ready() -> void:
	current_health = max_health
	health_bar.max_value = max_health
	health_bar.value = max_health

func damage(damage: int) -> void:
	current_health -= damage
	_emit()
	if current_health <= 0:
		died.emit()

func heal(heal: int) -> void:
	current_health += heal
	_emit()

func _emit() -> void:
	health_changed.emit(current_health, max_health)
	health_bar.value = current_health
	print("HP: %d / %d" % [current_health, max_health])
	
func reset(_max_health: int) -> void:
	max_health = _max_health
	current_health = _max_health
	health_bar.set_max(_max_health)
	health_bar.set_value_no_signal(_max_health)

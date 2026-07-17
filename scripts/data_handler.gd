extends Node

var item_data: Dictionary = {}
var item_coords_data: Dictionary = {}
var item_value_data: Dictionary = {}
@onready var item_data_path = "res://resources/Item_data.json"

func _ready():
	load_data(item_data_path)
	set_grid_data()
	set_item_value()

func load_data(path : String) -> void:
	if not FileAccess.file_exists(path):
		print("Item Data file not found")
	var item_data_file = FileAccess.open(path, FileAccess.READ)
	item_data = JSON.parse_string(item_data_file.get_as_text())
	item_data_file.close()
	#print(item_data)	#check value
	
#process the json and put the grid information into accessable array format for iterating
func set_grid_data() -> void:
	for item in item_data.keys():
		var temp_coords_array := []
		for point in item_data[item]["Coords"].split("/"):
			temp_coords_array.push_back(point.split(","))
		item_coords_data[item] = temp_coords_array
	#print(item_grid_data)	#check values

func set_item_value() -> void:
	for item in item_data.keys():
		item_value_data[item] = item_data[item]["Value"]

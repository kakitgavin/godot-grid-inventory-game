extends Control
class_name Inventory

signal change_to_inventory

@export var slot_scene: PackedScene
@export var dimensions: Vector2i
@export var item_scene: PackedScene

@onready var grid_container: GridContainer = %GridContainer
@onready var reward_spawn_marker: Marker2D = %RewardSpawnMarker

var is_enabled: bool = false

var grid_data: Array[Item] = []
var item_held: Item = null

func _ready() -> void:
	create_slots()
	init_grid_data()


func _process(_delta: float) -> void:
	if not is_enabled:
		return

#func _gui_input(event: InputEvent) -> void:
	#if not is_enabled:
		#return
	#if event is InputEventMouseButton:
		#if event.button_index == MOUSE_BUTTON_LEFT && event.is_pressed():
			#var hovered_index = get_slot_index_from_coords(get_global_mouse_position())
			#if item_held != null:
				#attempt_to_place_item(hovered_index, item_held)
			#else:
				#var item_to_pick = grid_data[hovered_index]
				#if item_to_pick == null:
					#return
				#item_to_pick.get_picked_up()
				#item_held = item_to_pick
				#remove_item_data_from_grid(item_to_pick)

func _on_grid_container_gui_input(event: InputEvent) -> void:
	if not is_enabled:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.is_pressed():
			print('clicked on the grid!')
			var hovered_index = get_slot_index_from_coords(get_global_mouse_position())
			if item_held != null:
				attempt_to_place_item(hovered_index, item_held)
			else:
				var item_to_pick = grid_data[hovered_index]
				if item_to_pick == null:
					return
				item_to_pick.get_picked_up()
				item_held = item_to_pick
				remove_item_data_from_grid(item_to_pick)

func _on_item_clicked_outside(event: InputEvent, clicked_item:Item) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT && event.is_pressed():
			print('clicked on item')
			if item_held != null:
				return
			clicked_item.get_picked_up()
			item_held = clicked_item
			clicked_item.icon.mouse_filter = Control.MOUSE_FILTER_IGNORE

func create_slots() -> void:
	grid_container.columns = dimensions.x
	for y in dimensions.y:
		for x in dimensions.x:
			var new_slot = slot_scene.instantiate()
			grid_container.add_child(new_slot)

func init_grid_data() -> void:
	grid_data.resize(dimensions.x * dimensions.y)
	grid_data.fill(null)

func spawn_item(item_id: int = randi_range(1, 4), target_pos: Vector2 = reward_spawn_marker.global_position) -> void:
	var new_item:Item = item_scene.instantiate()
	#to do: spawn item in some location in the game, mouse pos? or some specific point
	add_child(new_item)
	new_item.global_position = target_pos
	new_item.load_item(item_id)
	new_item.item_ID = item_id
	new_item.icon.gui_input.connect(_on_item_clicked_outside.bind(new_item))

func get_slot_index_from_coords(coords: Vector2i) -> int:
	coords -= Vector2i(self.global_position)
	coords = coords / Globals.SLOT_SIZE
	var index = coords.x + coords.y * grid_container.columns
	if index > dimensions.x * dimensions.y || index < 0:
		return - 1
	#print(index)
	return index

func get_coords_from_slot_index(slot_index: int) -> Vector2i:
	var column = slot_index % grid_container.columns
	var row = slot_index / grid_container.columns
	return Vector2i(global_position) + Vector2i(column * Globals.SLOT_SIZE, row * Globals.SLOT_SIZE)

func attempt_to_place_item(hovered_index: int, item_to_add: Item) -> bool:
	if not item_fits(hovered_index, item_to_add.item_coords):
		return false
	if item_in_area(hovered_index, item_to_add.item_coords):
		return false
	var icon_anchor: Vector2 = Vector2(1000, 1000)
	for coords in item_to_add.item_coords:
		if icon_anchor.x > coords[0]:
			icon_anchor.x = coords[0]
		if icon_anchor.y > coords[1]:
			icon_anchor.y = coords[1]
	var target_index = hovered_index + icon_anchor.x + icon_anchor.y * grid_container.columns
	item_to_add.snap_item_to_grid(get_coords_from_slot_index(target_index))
	add_item_data_to_grid(hovered_index, item_to_add)
	item_held = null
	change_to_inventory.emit()
	return true

func item_fits(slot_index: int, item_coords: Array) -> bool:
	for coords in item_coords:
		var slot_to_check: int = slot_index + coords[0] + coords[1] * grid_container.columns
		var line_switch_check = slot_index % grid_container.columns + coords[0]
		if slot_to_check < 0 || slot_to_check >= grid_data.size():
			return false
		if line_switch_check < 0 or line_switch_check >= grid_container.columns:
			return false
	return true

func add_item_data_to_grid(slot_index: int, item_to_add: Item) -> void:
	for coords in item_to_add.item_coords:
		var index_to_add_data: int = slot_index + coords[0] + coords[1] * grid_container.columns
		grid_data[index_to_add_data] = item_to_add

func remove_item_data_from_grid(item_to_remove: Item) -> void:
	for i in grid_data.size():
		if grid_data[i] == item_to_remove:
			grid_data[i] = null
	change_to_inventory.emit()

func item_in_area(slot_index: int, item_coords: Array) -> bool:
	for coords in item_coords:
		var slot_to_check: int = slot_index + coords[0] + coords[1] * grid_container.columns
		if grid_data[slot_to_check] != null:
			return true
	return false

func get_item_list_in_inventory() -> Array:
	var temp_dictionary = {}
	for item in grid_data:
		if item != null:
			item.name = "Item" #add this so that the keys in dict dont have random generated name
			temp_dictionary[item] = null
	return temp_dictionary.keys()

func enable() -> void:
	is_enabled = true

func disable() -> void:
	is_enabled = false

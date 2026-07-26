extends Sprite2D
class_name Item

#things to remind myself, when drawing new item, i have to draw it in a square coordinate plane
#otherwise the item anchor can be inconsistent, the center should be [0, 0]

var item_ID: int
var item_coords: Array = []
var is_picked = false
var grid_anchor = null
var item_value: float = -1.0

func _process(delta: float) -> void:
	if is_picked:
		follow_mouse(delta)
		if Input.is_action_just_pressed("rotate item"):
			rotate_item()

func load_item(a_ItemID : int) -> void:
	var Icon_path = "res://assets/" + DataHandler.item_data[str(a_ItemID)]["Name"] + ".png"
	texture = load(Icon_path)
	for coords in DataHandler.item_coords_data[str(a_ItemID)]:
		var converter_array := []
		for i in coords :
			converter_array.push_back(int(i))
		item_coords.push_back(converter_array)
	#print(item_coords)
	item_value = DataHandler.item_value_data[str(a_ItemID)]

func follow_mouse(delta: float) -> void:
	global_position = lerp(global_position, get_global_mouse_position(), 25 * delta)

func snap_item_to_grid(target_pos: Vector2i) -> void:
	var tween: Tween = get_tree().create_tween()
	var sprite_rect_center = Vector2i(texture.get_size().x / 2, texture.get_size().y / 2)
	var destination: Vector2 = Vector2(target_pos + sprite_rect_center)
	if int(rotation_degrees) % 180 != 0:
		destination = Vector2(target_pos.x + sprite_rect_center.y, target_pos.y + sprite_rect_center.x)
	tween.tween_property(self, "global_position", destination, 0.15)
	is_picked = false
	z_index = 0

func get_picked_up() -> void:
	is_picked = true
	z_index = 10

func rotate_item() -> void:
	for coords in item_coords:
		var temp_y = coords[1]
		coords[1] = coords[0]
		coords[0] = -1 * temp_y
	rotation_degrees += 90
	if rotation_degrees == 360:
		rotation_degrees = 0

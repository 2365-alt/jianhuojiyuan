extends Node2D
class_name ModularRanger

const BASE_PATH := "res://assets/characters/base/"
const GEAR_PATH := "res://assets/characters/gear/"

var facing := "front"
var frame := 0
var gear_set := "forest"
var equipped := {"head": true, "armor": true, "cape": true}
var animation_clock := 0.0
var animating := false
var cape_sprite: Sprite2D
var body_sprite: Sprite2D
var armor_sprite: Sprite2D
var head_sprite: Sprite2D

func _ready() -> void:
	cape_sprite = _make_layer("Cape", -1)
	body_sprite = _make_layer("Body", 0)
	armor_sprite = _make_layer("Armor", 1)
	head_sprite = _make_layer("Headgear", 2)
	_update_appearance()

func _make_layer(layer_name: String, layer_z: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = layer_name
	sprite.centered = true
	sprite.position = Vector2(0, -8)
	sprite.z_index = layer_z
	add_child(sprite)
	return sprite

func play_step(direction: Vector2i) -> void:
	if abs(direction.x) > abs(direction.y):
		facing = "right" if direction.x > 0 else "left"
	else:
		facing = "back" if direction.y < 0 else "front"
	frame = 1
	animation_clock = 0.0
	animating = true
	_update_appearance()

func _process(delta: float) -> void:
	if not animating:
		return
	animation_clock += delta
	if animation_clock >= 0.075:
		animation_clock = 0.0
		frame += 1
		if frame > 3:
			frame = 0
			animating = false
		_update_appearance()

func set_gear_set(value: String) -> void:
	if value in ["forest", "knight", "mage"]:
		gear_set = value
		_update_appearance()

func toggle_equipment(slot: String, enabled: bool) -> void:
	if equipped.has(slot):
		equipped[slot] = enabled
		_update_appearance()

func _texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null

func _update_appearance() -> void:
	if not is_instance_valid(body_sprite):
		return
	body_sprite.texture = _texture(BASE_PATH + "ranger_%s_%d.png" % [facing, frame])
	cape_sprite.texture = _texture(GEAR_PATH + "%s/cape_%s.png" % [gear_set, facing]) if equipped.cape else null
	armor_sprite.texture = _texture(GEAR_PATH + "%s/armor_%s.png" % [gear_set, facing]) if equipped.armor else null
	head_sprite.texture = _texture(GEAR_PATH + "%s/head_%s.png" % [gear_set, facing]) if equipped.head else null

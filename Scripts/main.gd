class_name Main extends Node2D

@export var kicker: Kicker
@export var dude_prefab: PackedScene
@export var ball: Ball
@export var cam: Camera

var dudes: Array[Dude] = []
var spots: Array[Vector2] = []
var count := 0

func _ready() -> void:
	kicker.line.hide()
	add_dude(true, global_position)
	await dudes.back().moved
	kicker.line.show()
	kicker.placing = true

func add_dude(player: bool, pos: Vector2):
	if player: count += 1
	var dude := dude_prefab.instantiate() as Dude
	dudes.push_back(dude)
	add_child(dude)
	dude.position = Vector2(0, 300) if player else Vector2(0, -1000)
	dude.move_to(pos)
	dude.player = player
	if not player: dude.make_enemy()
	dude.set_number(count)

func get_closest(pos: Vector2) -> Dude:
	var sorted := dudes.duplicate()
	sorted.sort_custom(func(a: Dude, b: Dude): return pos.distance_to(a.global_position) < pos.distance_to(b.global_position))
	return sorted.front()

func next_level():
	kicker.line.hide()
	await get_tree().create_timer(0.5).timeout
	# ball.global_position = global_position
	if spots.size() > 0:
		add_dude(false, spots.pick_random())
	add_dude(true, global_position)
	await dudes.back().moved
	kicker.placing = true
	kicker.line.show()
	spots.clear()

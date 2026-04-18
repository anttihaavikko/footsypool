class_name Main extends Node2D

@export var kicker: Kicker
@export var dude_prefab: PackedScene
@export var ball: Ball
@export var cam: Camera
@export var multi_label: RichTextLabel
@export var score_label: RichTextLabel
@export var goal_score_label: RichTextLabel

var dudes: Array[Dude] = []
var spots: Array[Vector2] = []
var count := 0
var multi := 1
var score := 100
var level := 0
var total_score := 0
var shown_score := 0

func _ready() -> void:
	kicker.line.hide()
	add_dude(true, get_start_pos())
	await dudes.back().moved
	kicker.line.show()
	kicker.placing = true

func _process(_delta: float) -> void:
	var diff := maxi(roundi(absi(score - shown_score) * 0.2), 5)
	shown_score = roundi(move_toward(shown_score, score, diff))
	goal_score_label.text = Utils.as_score(shown_score)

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
	total_score += score
	score_label.text = "%s " % [Utils.as_score(total_score)]
	Effects.singleton.pop("[wave][font_size=60]+%s[/font_size][/wave]" % [Utils.as_score(score)], ball.global_position + Vector2.DOWN * 50)
	shown_score = 0
	score = 0
	level += 1
	kicker.line.hide()
	await get_tree().create_timer(0.5).timeout
	# ball.global_position = global_position
	if spots.size() > 0:
		add_dude(false, spots.pick_random())
	add_dude(true, get_start_pos())
	await dudes.back().moved
	kicker.placing = true
	kicker.line.show()
	spots.clear()
	await get_tree().create_timer(0.5).timeout
	score = 100 * (level + 1) * multi

func get_start_pos() -> Vector2:
	return global_position + Vector2.UP * 50

func pop_multi(pos: Vector2):
	multi += 1
	Effects.singleton.pop("[wave]x%d[/wave] " % [multi], pos)
	multi_label.text = "x%d " % [multi]

func add_score(amount: int, pos: Vector2):
	score += amount * multi
	Effects.singleton.pop("[wave][font_size=60]+%s[/font_size][/wave]" % [Utils.as_score(amount * multi)], pos)
	goal_score_label.text = Utils.as_score(score)

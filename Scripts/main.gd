class_name Main extends Node2D

@export var kicker: Kicker
@export var dude_prefab: PackedScene
@export var ball: Ball
@export var cam: Camera
@export var multi_label: RichTextLabel
@export var score_label: RichTextLabel
@export var goal_score_label: RichTextLabel
@export var round_label: RichTextLabel
@export var name_label: LineEdit
@export var buttons: Array[Button]
@export var menu: OptionsMenu
@export var appearers: Array[Appearer]
@export var floating_help: RichTextLabel
@export var burst: Burst
@export var hide_on_start: Array[Node]
@export var start_stuff: Array[Appearer]
@export var leaderboards: Leaderboards
@export var rename_help: Node2D
@export var music: AudioStreamPlayer

var dudes: Array[Dude] = []
var spots: Array[Vector2] = []
var player_count := 0
var enemy_count := 0
var multi := 1
var score := 100
var level := 0
var total_score := 0
var shown_score := 0
var has_failed := false
var shown_kick_help := false
var shown_opponent_help := false
var has_moved := false
var started := false

func _ready() -> void:
	# MusicEffector.singleton.pitch(1, 1, false)
	var p := cam.global_position
	cam.global_position += Vector2.UP * 200
	cam.zoom = Vector2.ONE * 0.8
	get_tree().create_tween().tween_property(cam, "global_position", p, 1).set_trans(Tween.TRANS_SPRING)
	get_tree().create_tween().tween_property(cam, "zoom", Vector2.ONE, 1).set_trans(Tween.TRANS_SPRING)
	name_label.focus_entered.connect(input_focused)
	name_label.focus_exited.connect(change_name)
	name_label.text_changed.connect(text_changed)
	for hh in hide_on_start: hh.hide()
	kicker.line.hide()
	add_dude(true, get_start_pos())
	await dudes.back().moved
	
func pan_off():
	get_tree().create_tween().tween_property(cam, "global_position", cam.global_position + Vector2.UP * 300, 0.3).set_trans(Tween.TRANS_SPRING)
	get_tree().create_tween().tween_property(cam, "zoom", Vector2.ONE * 0.8, 0.3).set_trans(Tween.TRANS_SPRING)

func text_changed(content: String):
	var regex = RegEx.new()
	regex.compile("[^A-Za-z0-9]")
	name_label.text = regex.sub(content, "", true)
	name_label.caret_column = len(name_label.text)
	
func input_focused():
	# name_label.clear()
	await get_tree().create_timer(0.1).timeout
	name_label.select_all()
	name_label.caret_column = len(name_label.text)
	rename_help.hide()
	
func change_name():
	if name_label.text.is_empty(): name_label.text = "Anon"
	leaderboards.change_name(name_label.text)
	
func play():
	name_label.text = leaderboards.player.name
	if name_label.text != "Anon": rename_help.hide()
	cam.shake(5, 0.15)
	kicker.line.show()
	kicker.placing = true
	for ss in start_stuff:
		ss.disappear()
	started = true
	for hh in hide_on_start: hh.show()
	if has_moved: return
	await get_tree().create_timer(0.5).timeout
	show_help("(Move) the (player) to the (field)!", "(Click) on the (spot) you desire...")

func _process(_delta: float) -> void:
	var diff := maxi(roundi(absi(score - shown_score) * 0.2), 5)
	shown_score = roundi(move_toward(shown_score, score, diff))
	goal_score_label.text = Utils.as_score(shown_score)

func hide_help():
	appearers[0].disappear(0.15)
	appearers[1].disappear()

func show_floating_help(text: String, pos: Vector2):
	floating_help.global_position = pos + Vector2.UP * 120 - 0.5 * floating_help.size
	floating_help.text = Utils.as_wavy(text)
	floating_help.show()

func add_dude(player: bool, pos: Vector2):
	if player: player_count += 1
	else: enemy_count += 1
	var dude := dude_prefab.instantiate() as Dude
	dude.looker.target = ball
	dude.looker.ignore_target = player
	dude.looker.look_speed = randf_range(0.8, 1.2)
	dudes.push_back(dude)
	add_child(dude)
	var offset = randf_range(-200, 200)
	dude.position = Vector2(offset, 300) if player else Vector2(offset, -1000)
	dude.move_to(pos)
	dude.player = player
	if not player: dude.make_enemy()
	dude.set_number(player_count if player else enemy_count)

func get_closest(pos: Vector2, include_enemies: bool) -> Dude:
	var sorted := dudes.filter(func(d: Dude): return d.player or include_enemies).duplicate()
	sorted.sort_custom(func(a: Dude, b: Dude): return pos.distance_to(a.global_position) < pos.distance_to(b.global_position))
	return sorted.front()

func show_help(first: String, second: String):
	appearers[0].show_with_text(Utils.as_wavy(mark(first)))
	appearers[1].show_with_text(Utils.as_wavy(mark(second)), 0.2)
	pitch_music(1.1)
	SoundEffects.singleton.add(17, global_position, 0.8)
	
func mark(text: String):
	return Utils.colorize(text, "#FFA69E")

func next_level():
	total_score += score
	score_label.text = "%s " % [Utils.as_score(total_score)]
	Effects.singleton.pop("[wave][font_size=60]+%s[/font_size][/wave]" % [Utils.as_score(score)], ball.global_position + Vector2.DOWN * 60)
	shown_score = 0
	score = 0
	level += 1
	kicker.line.hide()
	await get_tree().create_timer(0.5).timeout
	# ball.global_position = global_position
	for amt in floori(level / 5.0) + 1:
		if spots.size() > 0:
			var spot := spots.pick_random() as Vector2
			add_dude(false, spot)
			spots.remove_at(spots.find(spot))
	add_dude(true, get_start_pos())
	await dudes.back().moved
	kicker.placing = true
	kicker.line.show()
	spots.clear()
	for d in dudes: d.touched = false
	round_label.text = " Round %d" % [(level + 1)]
	await get_tree().create_timer(0.5).timeout
	score = 100 * (level + 1) * multi
	if not shown_opponent_help:
		shown_opponent_help = true
		show_help("Don't let (them) get the (ball)!", "How long can you (survive) and (score)...")

func get_start_pos() -> Vector2:
	return global_position + Vector2.UP * 50

func pop_multi(pos: Vector2):
	multi += ball.bounces
	Effects.singleton.pop("[wave]x%d[/wave] " % [ball.bounces], pos)
	multi_label.text = "x%d " % [multi]

func add_score(amount: int, pos: Vector2):
	score += amount * multi
	Effects.singleton.pop("[wave][font_size=80]+%s[/font_size][/wave]" % [Utils.as_score(amount * multi)], pos)
	SoundEffects.singleton.add(12, pos, 0.3)
	SoundEffects.singleton.add(13, pos, 1.3)
	goal_score_label.text = Utils.as_score(score)

func bad(text: String, pos: Vector2):
	Effects.singleton.pop("[wave][font_size=40][color=#FFA69E]%s" % [text], pos + Vector2.UP * 60)

func raise_hands():
	for d in dudes:
		if d.player and not d.touched:
			d.raise()

func lower_hands():
	for d in dudes:
		d.reset()

func reset_multi():
	multi = 1
	multi_label.text = "x1 "

func pitch_music(target: float, duration: float = 0.75):
	get_tree().create_tween().tween_property(music, "pitch_scale", target, duration).set_trans(Tween.TRANS_QUAD)
	await get_tree().create_timer(duration).timeout
	get_tree().create_tween().tween_property(music, "pitch_scale", 1, duration).set_trans(Tween.TRANS_QUAD)

func failed():
	if has_failed:
		leaderboards.submit(total_score, level)
		await get_tree().create_timer(0.9).timeout
		SoundEffects.singleton.add(4, global_position, 3)
		# MusicEffector.singleton.pitch(0, 1, false)
		get_tree().create_tween().tween_property(music, "pitch_scale", 0, 2).set_trans(Tween.TRANS_QUAD)
		cam.shake(20, 0.25)
		appearers[2].appear()
		appearers[3].appear(0.2)
		appearers[4].appear(0.4)
	else:
		cam.shake(10, 0.2)
		await get_tree().create_timer(0.75).timeout
		cam.shake(15, 0.2)
		pitch_music(0.5, 0.4)
		SoundEffects.singleton.add(4, global_position, 3)
		# MusicEffector.singleton.pitch(0.8, 0.75, true)
		has_failed = true
		Effects.singleton.pop("[wave][font_size=50]Last chance...", global_position)
		await get_tree().create_timer(0.5).timeout
		kicker.pass_ball(false)
		await get_tree().create_timer(0.3).timeout
		kicker.enable_kick()

func wait_and_shake(delay: float):
	await get_tree().create_timer(delay).timeout
	cam.shake(5, 0.1)

func halve_score():
	score = roundi(score * 0.5)

func _on_play_button_pressed() -> void:
	pass # Replace with function body.

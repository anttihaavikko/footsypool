class_name Dude extends Node2D

@export var body: StaticBody2D
@export var player: bool
@export var anim: AnimationPlayer
@export var spot: Sprite2D
@export var number: Label
@export var enemy_colors: Array[Color]
@export var sprite: Sprite2D
@export var brow: Control

var score := 1

signal moved

func move_to(pos: Vector2):
	var speed_mod := 1.0 if player else 1.5
	var duration := pos.distance_to(global_position) * 0.003 / speed_mod
	get_tree().create_tween().tween_property(self, "global_position", pos, duration).set_trans(Tween.TRANS_QUAD)
	anim.play("run")
	anim.speed_scale = 3.5
	await get_tree().create_timer(duration).timeout
	anim.speed_scale = 1
	anim.play("idle")
	moved.emit()

func toggle_collision(state: bool):
	body.process_mode = Node.PROCESS_MODE_INHERIT if state else Node.PROCESS_MODE_DISABLED

func make_enemy():
	spot.self_modulate = Color.WHITE
	number.self_modulate = enemy_colors[0]
	sprite.self_modulate = enemy_colors[0]
	brow.show()

func set_number(num: int):
	score = num
	number.text = str(num)

func kick(left: bool):
	anim.play("kick_left" if left else "kick_right")
	await get_tree().create_timer(0.3).timeout
	anim.play("idle")

func kick_after(left: bool, delay: float):
	await get_tree().create_timer(delay).timeout
	kick(left)

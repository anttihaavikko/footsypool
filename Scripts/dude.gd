class_name Dude extends Node2D

@export var body: StaticBody2D
@export var player: bool
@export var anim: AnimationPlayer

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

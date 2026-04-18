class_name Dude extends Node2D

@export var body: StaticBody2D
@export var player: bool

func move_to(pos: Vector2):
	get_tree().create_tween().tween_property(self, "global_position", pos, 0.3).set_trans(Tween.TRANS_BOUNCE)

func toggle_collision(state: bool):
	body.process_mode = Node.PROCESS_MODE_INHERIT if state else Node.PROCESS_MODE_DISABLED

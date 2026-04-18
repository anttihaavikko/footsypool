class_name Ball extends Node2D

@export var kicker: Kicker

var bounces := 0

func kick(dir: Vector2):
	bounces = 0
	bounce(dir)

func bounce(dir: Vector2):
	bounces += 1
	var result := kicker.get_hit(global_position, dir)
	if result.has("position"):
		get_tree().create_tween().tween_property(self, "position", result.hit, 0.3).set_trans(Tween.TRANS_QUAD)
		await get_tree().create_timer(0.3).timeout
		if can_continue():
			bounce(kicker.reflect(dir, result.normal))
		else:
			kicker.line.show()

func can_continue() -> bool:
	return bounces < 3

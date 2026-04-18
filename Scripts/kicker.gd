class_name Kicker extends Node2D

@export var ball: Ball
@export var line: Line2D
@export var main: Main

var bounces := 0
var placing := true
var current: Dude
var kicking := false

func get_dir() -> Vector2:
	return (line.get_global_mouse_position() - ball.global_position).normalized()

func _process(_delta: float) -> void:
	bounces = 0
	line.clear_points()
	line.add_point(line.to_local(ball.global_position))
	add_bounce(ball.global_position, get_dir())

func add_bounce(from: Vector2, dir: Vector2):
	var result = get_hit(from, dir)
	if result.has("hit") and bounces < 5:
		line.add_point(line.to_local(result.hit))
		bounces += 1
		if not result.goal and not result.catcher:
			add_bounce(result.hit, reflect(dir, result.normal))

func reflect(dir: Vector2, normal: Vector2) -> Vector2:
	return dir - 2 * dir.dot(normal) * normal

func pass_ball():
	current = main.get_closest(ball.global_position)
	current.toggle_collision(false)
	get_tree().create_tween().tween_property(ball, "position", current.global_position, 0.3).set_trans(Tween.TRANS_BOUNCE)

func enable_kick():
	if current and not current.player:
		return
	line.show()
	kicking = true

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if placing:
			placing = false
			main.dudes.back().move_to(get_global_mouse_position())
			await main.dudes.back().moved
			pass_ball()
			await get_tree().create_timer(0.5).timeout
			enable_kick()
			return
		if kicking:
			kicking = false
			line.hide()
			ball.kick(get_dir())
		if current:
			await get_tree().create_timer(0.1).timeout
			current.toggle_collision(true)

func get_hit(from: Vector2, dir: Vector2) -> Dictionary:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(from, from + dir * 1500)
	var result := space_state.intersect_ray(query)
	if result.has("position"):
		result.set("hit", result.position.move_toward(from, 10))
		result.set("goal", result.has("collider") and result.collider.name == "Goal")
		result.set("catcher", null)
		if result.collider is Catcher and (bounces > 0 or not result.collider.dude.player):
			result.set("catcher", result.collider.dude)
	return result

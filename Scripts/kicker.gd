class_name Kicker extends Node2D

@export var ball: Ball
@export var line: Line2D

var bounces := 0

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
		add_bounce(result.hit, reflect(dir, result.normal))

func reflect(dir: Vector2, normal: Vector2) -> Vector2:
	return dir - 2 * dir.dot(normal) * normal

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		line.hide()
		print(event)
		ball.kick(get_dir())

func get_hit(from: Vector2, dir: Vector2) -> Dictionary:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(from, from + dir * 1500)
	var result := space_state.intersect_ray(query)
	if result.has("position"):
		result.set("hit", result.position.move_toward(from, 10))
	return result

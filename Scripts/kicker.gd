class_name Kicker extends Node2D

@export var ball: Ball
@export var line: Line2D
@export var main: Main
@export var field: CollisionPolygon2D
@export var cursor: Node2D
@export var cursor_ring: Node2D
@export var cursor_cross: Node2D

var bounces := 0
var placing := false
var current: Dude
var kicking := false
var line_len := 0.0
var catcher: Dude

func get_dir() -> Vector2:
	return (line.get_global_mouse_position() - ball.global_position).normalized()

func _process(_delta: float) -> void:
	bounces = 0
	line_len = 0
	line.clear_points()
	main.floating_help.hide()

	if catcher: catcher.catch_ring.hide()

	var mp := line.get_global_mouse_position()
	cursor_ring.visible = placing and is_inside(mp)
	cursor_cross.visible = not cursor_ring.visible and placing

	cursor.global_position = mp

	if placing:
		line.add_point(line.to_local(mp))
		line.add_point(line.to_local(main.dudes.back().global_position))
	
	if kicking:
		line.add_point(line.to_local(ball.global_position))
		add_bounce(ball.global_position, get_dir())

func add_bounce(from: Vector2, dir: Vector2):
	var result = get_hit(from, dir, bounces > 0)
	if result.has("hit") and bounces < 5:
		line_len += from.distance_to(result.hit)
		line.add_point(line.to_local(result.hit))
		line.add_point(line.to_local(result.hit))
		bounces += 1
		if not result.goal and not result.catcher and line_len < 1000:
			add_bounce(result.hit, reflect(dir, result.normal))
		if result.catcher:
			catcher = result.catcher
			catcher.catch_ring.show()
			if catcher.touched and main.level < 5:
				main.show_floating_help("Double touches\nare punished", catcher.global_position)

func reflect(dir: Vector2, normal: Vector2) -> Vector2:
	return dir - 2 * dir.dot(normal) * normal

func pass_ball(include_enemies: bool):
	# if current:
	# 	current.kick(false)
	current = main.get_closest(ball.global_position, include_enemies)
	current.toggle_collision(false)
	get_tree().create_tween().tween_property(ball, "position", current.global_position, 0.3).set_trans(Tween.TRANS_BOUNCE)
	current.looker.ignore_target = true
	await get_tree().create_timer(0.3 * 0.5).timeout
	line.show()
	current.hop()
	current.touched = true
	
	if not main.shown_kick_help:
		main.shown_kick_help = true
		main.show_help("Now (shoot) a (goal)!", "(Bounces) increase the (score) (multiplier)...")

	if current.player:
		main.raise_hands()
	else:
		main.bad("LOST THE BALL!", current.global_position + Vector2.UP * 50)
		main.reset_multi()
		main.failed()

func enable_kick():
	if current and not current.player:
		return
	line.show()
	kicking = true

func is_inside(pos: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(pos, field.polygon)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if not main.started:
			return

		var mp := get_global_mouse_position()
		
		if main.menu.open or main.buttons.any(func(b: Button): return b.is_hovered()):
			if main.menu.open and is_inside(mp):
				main.menu.toggle()
			return
		
		if placing:
			main.has_moved = true
			if not is_inside(mp):
				return
			SoundEffects.singleton.add(3, mp)
			SoundEffects.singleton.add(10, mp)
			main.hide_help()
			placing = false
			main.dudes.back().move_to(mp)
			get_tree().create_tween().tween_property(ball, "position", main.global_position, 0.3).set_trans(Tween.TRANS_BOUNCE)
			await main.dudes.back().moved
			pass_ball(true)
			await get_tree().create_timer(0.5).timeout
			enable_kick()
			return
		if kicking:
			main.hide_help()
			kicking = false
			line.hide()
			main.lower_hands()
			var d := get_dir()
			if current:
				current.looker.ignore_target = false
				current.kick(d.x < 0)
				main.wait_and_shake(0.15)
			await get_tree().create_timer(0.1).timeout
			ball.kick(d)
		if current:
			await get_tree().create_timer(0.1).timeout
			current.toggle_collision(true)

func get_hit(from: Vector2, dir: Vector2, can_catch: bool) -> Dictionary:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(from, from + dir * 1500)
	var result := space_state.intersect_ray(query)
	if result.has("position"):
		result.set("hit", result.position.move_toward(from, 10))
		result.set("goal", result.has("collider") and result.collider.name == "Goal")
		result.set("catcher", null)
		if result.collider is Catcher and (can_catch or not result.collider.dude.player):
			result.set("catcher", result.collider.dude)
	return result

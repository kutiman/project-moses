extends "res://core/player.gd"
## Moses in the town: the shared player (core/player.gd), at a walking pace,
## kept out of the water and the houses, and with a camera that never goes
## inside a wall. The shared player is left as it is, for the first slice.
##
## The world must give: ground_height(x, z), step(from, to) and
## clip_camera(focus, want), as the town's place.gd does.

var walk_speed := 1.3
var run_speed := 4.0


func _process(delta: float) -> void:
	var wish := Vector2.ZERO if frozen else _wish_direction()
	var top := run_speed if Input.is_physical_key_pressed(KEY_SHIFT) and not use_auto else walk_speed
	var target_speed := top if wish != Vector2.ZERO else 0.0
	speed = lerpf(speed, target_speed, 1.0 - exp(-delta * 8.0))
	var from := Vector2(position.x, position.z)
	var p := from
	if wish != Vector2.ZERO:
		p += wish * speed * delta
		_facing = lerp_angle(_facing, atan2(-wish.x, -wish.y), 1.0 - exp(-delta * 9.0))
	for o: Vector3 in world.obstacles:
		var c := Vector2(o.x, o.y)
		var off := p - c
		if off.length() < o.z + 0.3:
			p = c + (off.normalized() if off.length() > 0.001 else Vector2.RIGHT) * (o.z + 0.3)
	p = world.step(from, p)
	position = Vector3(p.x, world.ground_height(p.x, p.y), p.y)
	figure.rotation.y = _facing
	figure.animate(delta, speed / walk_speed * 0.6)
	_place_camera(1.0 - exp(-delta * 10.0))


func _place_camera(blend: float) -> void:
	var focus := position + Vector3(0.0, CAM_HEIGHT * 1.06, 0.0)
	var back := Vector3(sin(cam_yaw) * cos(cam_pitch), -sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch))
	var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
	var want: Vector3 = world.clip_camera(focus, focus + back * CAM_DIST + right * 0.55)
	var pos := cam.global_position.lerp(want, blend)
	cam.look_at_from_position(pos, focus + right * 0.55 - back * 6.0, Vector3.UP)

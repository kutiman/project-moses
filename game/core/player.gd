extends Node3D
## The player: the shepherd, walked across the land, with a camera that
## follows over his shoulder.
##
## Movement follows the height of the land directly; there is no physics body.
## A chapter may set:
##   keep_out        a circle the player may not enter, as Vector3(x, z, radius)
##   frozen          true to stop movement
##   auto_target     a point to walk to without input (tests and screenshots)

const Shepherd := preload("res://core/shepherd.gd")

const WALK := 3.0
const RUN := 5.6
const CAM_DIST := 4.4
const CAM_HEIGHT := 1.5
const WORLD_RADIUS := 210.0

var world: Node3D
var figure: Node3D
var cam: Camera3D

var cam_yaw := 0.0
var cam_pitch := -0.12
var frozen := false
var keep_out := Vector3.ZERO
var use_auto := false
var auto_target := Vector2.ZERO
var mouse_look := true
var world_radius := WORLD_RADIUS   # how far from the middle of the world the player may go
var speed := 0.0
var closest_to_keep_out := INF

var _facing := 0.0


func setup(the_world: Node3D, at: Vector2, look_at_point: Vector2) -> void:
	world = the_world
	figure = Shepherd.new()
	add_child(figure)
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 3000.0
	cam.fov = 55.0
	cam.top_level = true
	add_child(cam)
	cam.make_current()
	position = Vector3(at.x, world.ground_height(at.x, at.y), at.y)
	var d := look_at_point - at
	_facing = atan2(-d.x, -d.y)
	cam_yaw = _facing
	figure.rotation.y = _facing
	_place_camera(1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mouse_look and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= event.relative.x * 0.0028
		cam_pitch = clampf(cam_pitch - event.relative.y * 0.0022, -0.9, 0.45)


func _wish_direction() -> Vector2:
	## The direction the player wants to go, on the ground plane, as (x, z).
	if use_auto:
		var to := auto_target - Vector2(position.x, position.z)
		return to.normalized() if to.length() > 0.3 else Vector2.ZERO
	var f := 0.0
	var s := 0.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		f += 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		f -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		s += 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		s -= 1.0
	if f == 0.0 and s == 0.0:
		return Vector2.ZERO
	var forward := Vector2(-sin(cam_yaw), -cos(cam_yaw))
	var right := Vector2(cos(cam_yaw), -sin(cam_yaw))
	return (forward * f + right * s).normalized()


func _process(delta: float) -> void:
	var wish := Vector2.ZERO if frozen else _wish_direction()
	var top := RUN if (Input.is_physical_key_pressed(KEY_SHIFT) or use_auto) else WALK
	var target_speed := top if wish != Vector2.ZERO else 0.0
	speed = lerpf(speed, target_speed, 1.0 - exp(-delta * 8.0))

	var p := Vector2(position.x, position.z)
	if wish != Vector2.ZERO:
		p += wish * speed * delta
		var want := atan2(-wish.x, -wish.y)
		_facing = lerp_angle(_facing, want, 1.0 - exp(-delta * 9.0))

	# Rocks and sheep: step around them.
	for o: Vector3 in world.obstacles:
		var c := Vector2(o.x, o.y)
		var r := o.z + 0.3
		var off := p - c
		if off.length() < r:
			p = c + (off.normalized() if off.length() > 0.001 else Vector2.RIGHT) * r

	# Ground the chapter has closed.
	if keep_out.z > 0.0:
		var c2 := Vector2(keep_out.x, keep_out.y)
		var off2 := p - c2
		if off2.length() < keep_out.z:
			p = c2 + (off2.normalized() if off2.length() > 0.001 else Vector2.DOWN) * keep_out.z
		closest_to_keep_out = minf(closest_to_keep_out, (p - c2).length())

	if p.length() > world_radius:
		p = p.normalized() * world_radius

	position = Vector3(p.x, world.ground_height(p.x, p.y), p.y)
	figure.rotation.y = _facing
	figure.animate(delta, speed / WALK)
	_place_camera(1.0 - exp(-delta * 10.0))


func _place_camera(blend: float) -> void:
	var focus := position + Vector3(0.0, CAM_HEIGHT, 0.0)
	var back := Vector3(sin(cam_yaw) * cos(cam_pitch), -sin(cam_pitch), cos(cam_yaw) * cos(cam_pitch))
	var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
	var want := focus + back * CAM_DIST + right * 0.55
	var floor_y: float = world.ground_height(want.x, want.z) + 0.35
	want.y = maxf(want.y, floor_y)
	var pos := cam.global_position.lerp(want, blend)
	cam.look_at_from_position(pos, focus + right * 0.55 - back * 6.0, Vector3.UP)


func distance_to(point: Vector2) -> float:
	return Vector2(position.x, position.z).distance_to(point)

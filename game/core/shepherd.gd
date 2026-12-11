extends Node3D
## The shepherd: a placeholder figure built from simple shapes.
##
## He is always seen from behind and no face is modelled. How Moses is shown is
## an open question for the project; this is a working default, not a decision.
## The figure faces -Z.

var body: Node3D
var _wood: StandardMaterial3D
var _walk := 0.0
var _bow := 0.0
var bow_target := 0.0


func _ready() -> void:
	body = Node3D.new()
	add_child(body)

	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.3, 0.25, 0.2)
	cloth.roughness = 1.0
	var cloak := StandardMaterial3D.new()
	cloak.albedo_color = Color(0.23, 0.12, 0.09)
	cloak.roughness = 1.0
	_wood = StandardMaterial3D.new()
	_wood.albedo_color = Color(0.17, 0.12, 0.08)
	_wood.roughness = 0.9

	var robe := CylinderMesh.new()
	robe.top_radius = 0.15
	robe.bottom_radius = 0.27
	robe.height = 1.36
	robe.radial_segments = 24
	_part(body, robe, cloth, Vector3(0.0, 0.68, 0.0), Vector3(1.0, 1.0, 0.8))

	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	_part(body, ball, cloak, Vector3(0.0, 1.36, 0.0), Vector3(0.48, 0.24, 0.32))
	_part(body, ball, cloth, Vector3(0.0, 1.59, 0.0), Vector3(0.21, 0.23, 0.22))
	# Head cloth, falling to the shoulders at the back.
	_part(body, ball, cloak, Vector3(0.0, 1.61, 0.02), Vector3(0.25, 0.25, 0.26))
	var drape := CylinderMesh.new()
	drape.top_radius = 0.12
	drape.bottom_radius = 0.19
	drape.height = 0.34
	_part(body, drape, cloak, Vector3(0.0, 1.42, 0.05), Vector3(1.0, 1.0, 0.7))
	# A cloak over the back.
	var back := CylinderMesh.new()
	back.top_radius = 0.2
	back.bottom_radius = 0.27
	back.height = 0.95
	_part(body, back, cloak, Vector3(0.0, 0.9, 0.05), Vector3(1.0, 1.0, 0.75))

	# The arm that holds the staff, and the staff.
	var arm := CapsuleMesh.new()
	arm.radius = 0.055
	arm.height = 0.55
	_part(body, arm, cloth, Vector3(0.25, 1.17, -0.07), Vector3.ONE, Vector3(25.0, 0.0, 22.0))
	var staff := CylinderMesh.new()
	staff.top_radius = 0.016
	staff.bottom_radius = 0.02
	staff.height = 1.9
	staff.radial_segments = 8
	_part(body, staff, _wood, Vector3(0.36, 0.94, -0.16), Vector3.ONE, Vector3(-3.0, 0.0, -2.0))


func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, scl: Vector3 = Vector3.ONE, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi


func animate(delta: float, speed: float) -> void:
	## A small bob while walking, and a bow of the body when the face is hidden.
	_walk += delta * speed * 2.6
	var bob := sin(_walk) * 0.02 * clampf(speed, 0.0, 1.0)
	_bow = lerpf(_bow, bow_target, 1.0 - exp(-delta * 3.0))
	body.position.y = bob
	body.rotation.x = -_bow
	body.rotation.z = sin(_walk * 0.5) * 0.012 * clampf(speed, 0.0, 1.0)


func make_sandals() -> Node3D:
	## The pair of sandals, to be set down on the ground once they are taken off.
	var pair := Node3D.new()
	pair.name = "Sandals"
	var sandal := BoxMesh.new()
	sandal.size = Vector3(0.095, 0.02, 0.25)
	_part(pair, sandal, _wood, Vector3(0.0, 0.02, 0.06), Vector3.ONE, Vector3(0.0, 18.0, 0.0))
	_part(pair, sandal, _wood, Vector3(-0.13, 0.02, -0.04), Vector3.ONE, Vector3(0.0, -25.0, 0.0))
	return pair

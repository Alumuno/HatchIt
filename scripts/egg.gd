extends Node3D
## HatchIt egg — the creature. Stages mirror the page's pet:
## 0 egg, 1 hairline crack, 2 shell giving way, 3 CRACKED OPEN (the eye),
## 4 HATCHED (the creature comes forward).
## A tap never feeds SIGNAL. Only real build work does — world.gd owns the gate.
## Click the egg and you enter the world. The click is a door, not work.

signal egg_clicked

var stage: int = 0
var egg_mesh: MeshInstance3D
var crack: MeshInstance3D
var eye: MeshInstance3D
var spin := 0.0
var bob_t := 0.0
var target_y := 0.0
var target_scale := 1.0
var target_tilt := 0.0


func _ready() -> void:
	_build_egg()
	_build_crack()
	_build_eye()
	set_stage(0)


func _build_egg() -> void:
	var pts := PackedVector2Array()
	for i in range(29):
		var t := float(i) / 28.0
		var y := (t - 0.5) * 1.9
		var u := y / 0.95
		var r := 0.62 * sqrt(maxf(0.0, 1.0 - u * u)) * (1.0 - 0.18 * u)
		pts.append(Vector2(maxf(0.001, r), y))
	var seg := 48
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for j in range(pts.size()):
		for k in range(seg + 1):
			var a := TAU * float(k) / float(seg)
			var p: Vector2 = pts[j]
			verts.append(Vector3(p.x * cos(a), p.y, p.x * sin(a)))
			var p0: Vector2 = pts[maxi(0, j - 1)]
			var p1: Vector2 = pts[mini(pts.size() - 1, j + 1)]
			var tangent := (p1 - p0).normalized()
			var n := Vector2(tangent.y, -tangent.x)
			normals.append(Vector3(n.x * cos(a), n.y, n.x * sin(a)))
			uvs.append(Vector2(float(k) / float(seg), float(j) / float(pts.size() - 1)))
	for j in range(pts.size() - 1):
		for k in range(seg):
			var a0 := j * (seg + 1) + k
			var a1 := a0 + 1
			var b0 := a0 + (seg + 1)
			var b1 := b0 + 1
			idx.append_array([a0, b0, a1, a1, b0, b1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	egg_mesh = MeshInstance3D.new()
	egg_mesh.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.965, 0.937, 0.867)
	mat.roughness = 0.32
	mat.metallic = 0.0
	egg_mesh.set_surface_override_material(0, mat)
	add_child(egg_mesh)
	var area := Area3D.new()
	area.input_event.connect(_on_area_input)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.15
	shape.shape = sphere
	area.add_child(shape)
	add_child(area)


func _on_area_input(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			egg_clicked.emit()


func _build_crack() -> void:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for i in range(8):
		var x := -0.45 + float(i) * 0.128
		var y := 0.15 + (0.07 if i % 2 == 1 else -0.05)
		im.surface_add_vertex(Vector3(x, y, 0.58))
	im.surface_end()
	crack = MeshInstance3D.new()
	crack.mesh = im
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.08, 0.02)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	crack.set_surface_override_material(0, mat)
	crack.visible = false
	add_child(crack)


func _build_eye() -> void:
	eye = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.2
	sphere.height = 0.4
	eye.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.7, 0.53, 1.0)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eye.set_surface_override_material(0, mat)
	eye.position = Vector3(0, 0.78, 0.32)
	eye.visible = false
	add_child(eye)


func set_stage(st: int) -> void:
	stage = st
	match st:
		0:
			crack.visible = false
			eye.visible = false
			target_y = 0.0
			target_scale = 1.0
			target_tilt = 0.0
		1:
			crack.visible = true
			eye.visible = false
			target_y = 0.0
			target_scale = 1.0
			target_tilt = 0.03
		2:
			crack.visible = true
			eye.visible = false
			target_y = 0.0
			target_scale = 1.0
			target_tilt = 0.06
		3:
			crack.visible = false
			eye.visible = true
			target_y = 0.0
			target_scale = 1.0
			target_tilt = 0.14
		4:
			crack.visible = false
			eye.visible = false
			# Hatched: the shell stays in the nest as a small dome, not a
			# big grey blob poking out of the ring. Top of the dome sits
			# just at the ring plane, still clickable as the door.
			target_y = -1.55
			target_scale = 0.5
			target_tilt = 0.0


func _process(delta: float) -> void:
	spin += delta * 0.25
	bob_t += delta * 0.9
	rotation.y = spin
	position.y = lerpf(position.y, target_y + sin(bob_t) * 0.08, 0.08)
	var s := lerpf(scale.x, target_scale, 0.08)
	scale = Vector3(s, s, s)
	rotation.z = lerpf(rotation.z, target_tilt, 0.08)

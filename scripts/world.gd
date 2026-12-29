extends Node3D
## HatchIt world — the game-engine front door, now the WHOLE thing.
## One build, one save, one gate, one brain. The HTML Command Center's logic
## lives here now, in Godot — no second version, no HTML twin.
## Click the egg and you are in the world: the camera dives in, the Command
## Center opens. The chibi guide talks you through the rest after it hatches.
## The SIGNAL gate is the same honest rule as the page:
## a tap is +0.10; app named +0.45; blueprint drafted +0.45.
## Both present = 1.00 evidence, geometry maps it to SIGNAL 0.77-0.88.
## One present = 0.55 PARTIAL. Neither = 0.10 NOISE, and NOISE never feeds.
## Only SIGNAL counts. Promote unlocks at 6 SIGNAL-fed. Final Push at 9 + checks.
## Clicking the egg NEVER feeds SIGNAL — it is a door, not work.
## Progress saves locally to user://hatchit-save.json — his machine, nothing leaves it.

const Coherent := preload("res://scripts/coherent.gd")
const EggScript := preload("res://scripts/egg.gd")
const GuideScript := preload("res://scripts/guide.gd")
const RitualScript := preload("res://scripts/ritual.gd")
const ForgeScript := preload("res://scripts/forge.gd")
const PromoteScript := preload("res://scripts/promote.gd")
const ShipScript := preload("res://scripts/ship.gd")
const SkillsScript := preload("res://scripts/skills.gd")
const LinksScript := preload("res://scripts/links.gd")
const ShipItWindowScript := preload("res://scripts/shipit_window.gd") # Muse-built, Dec 27 2026

const TASKS := [
	"0-0 Idea said out loud",
	"0-1 Who it is for",
	"0-2 The one job",
	"1-0 App named",
	"1-1 Blueprint drafted",
	"1-2 Build step 1 done",
	"1-3 Build step 2 done",
	"2-0 Build step 3 done",
	"2-1 Tested with a real person",
	"2-2 Told someone about it",
	"2-3 Shipped it live",
	"3-0 First buyer proved it",
]

const LINES := {
	"wolf": {"name": "Violet Wolf Cub", "tex": "res://assets/wolf.jpg", "pos": Vector3(-2.35, 0.35, -0.6), "ry": 0.35, "ph": 0.0},
	"phoenix": {"name": "Ember Phoenix", "tex": "res://assets/phoenix.jpg", "pos": Vector3(2.35, 0.55, -0.6), "ry": -0.35, "ph": 2.1},
	"dragon": {"name": "Blue Dragon Hatchling", "tex": "res://assets/dragon.jpg", "pos": Vector3(0.0, 1.15, -1.7), "ry": 0.0, "ph": 4.2},
}

const SAVE_PATH := "user://hatchit-save.json"

var egg: Node3D
var camera: Camera3D
var cam_home := Vector3(0, 0.4, 7.2)
var ring: MeshInstance3D
var cards := {}
var line := "wolf"
var app_name := ""
var blueprint: Variant = null
var builder_unlocked := false
var tasks_done := []
var fed := 0
var stage := 0
var ui_stage := 1
var current_tab := "forge"
var entering := false
var clock := 0.0
var term_log_lines: Array[String] = []

var guide: Node
var ritual: Node
var forge: Node
var promote: Node
var ship: Node
var skills: Node
var links: Node
var shipit_window: Node

var layer: CanvasLayer
var stage_label: Label
var signal_label: Label
var name_edit: LineEdit
var command_center: PanelContainer
var tab_content: Control
var tab_buttons := {}
var tab_roots := {}


func _ready() -> void:
	for i in range(TASKS.size()):
		tasks_done.append(false)
	_build_environment()
	_build_lights()
	_build_camera()
	_build_ring()
	_build_egg()
	_build_cards()
	_build_ui()
	_load_save()
	refresh()


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.039, 0.024, 0.078)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.5, 0.65)
	env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _build_lights() -> void:
	var key := DirectionalLight3D.new()
	key.light_color = Color(1.0, 0.95, 0.85)
	key.light_energy = 1.1
	key.rotation_degrees = Vector3(-45, 30, 0)
	add_child(key)
	var cyan := OmniLight3D.new()
	cyan.light_color = Color(0.0, 0.9, 1.0)
	cyan.light_energy = 0.9
	cyan.position = Vector3(-4, 2, -3)
	add_child(cyan)
	var purple := OmniLight3D.new()
	purple.light_color = Color(0.61, 0.36, 1.0)
	purple.light_energy = 0.7
	purple.position = Vector3(4, -1, -4)
	add_child(purple)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.fov = 42.0
	camera.position = cam_home
	add_child(camera)
	camera.look_at(Vector3(0, 0.2, 0), Vector3.UP)


func _build_ring() -> void:
	ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.15
	torus.outer_radius = 1.45
	torus.rings = 64
	torus.ring_segments = 12
	ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.0, 0.9, 1.0, 0.35)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.set_surface_override_material(0, mat)
	ring.position = Vector3(0, -1.25, 0)
	add_child(ring)


func _build_egg() -> void:
	egg = Node3D.new()
	egg.set_script(EggScript)
	add_child(egg)
	egg.egg_clicked.connect(_on_egg_clicked)


func _build_cards() -> void:
	for key in LINES.keys():
		var d: Dictionary = LINES[key]
		var g := Node3D.new()
		var frame := MeshInstance3D.new()
		frame.mesh = QuadMesh.new()
		(frame.mesh as QuadMesh).size = Vector2(1.47, 1.47)
		var fmat := StandardMaterial3D.new()
		fmat.albedo_color = Color(0.039, 0.024, 0.078)
		fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		frame.set_surface_override_material(0, fmat)
		frame.position = Vector3(0, 0, -0.02)
		g.add_child(frame)
		var card := MeshInstance3D.new()
		card.mesh = QuadMesh.new()
		(card.mesh as QuadMesh).size = Vector2(1.35, 1.35)
		var cmat := StandardMaterial3D.new()
		var tex := load(d["tex"]) as Texture2D
		if tex:
			cmat.albedo_texture = tex
		else:
			cmat.albedo_color = Color(0.16, 0.1, 0.23)
		cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		card.set_surface_override_material(0, cmat)
		g.add_child(card)
		g.position = d["pos"]
		g.rotation.y = d["ry"]
		add_child(g)
		cards[key] = {"node": g, "home": d["pos"], "ry": d["ry"], "ph": d["ph"]}


func _build_ui() -> void:
	layer = CanvasLayer.new()
	add_child(layer)
	var top := VBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top.position = Vector2(16, 14)
	top.add_theme_constant_override("separation", 4)
	layer.add_child(top)
	var title := Label.new()
	title.text = "ALUMUNO TECHNOLOGIES INC. — HATCHIT"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
	top.add_child(title)
	var h1 := Label.new()
	h1.text = "Build the app. No code. Ship it."
	h1.add_theme_font_size_override("font_size", 26)
	top.add_child(h1)
	stage_label = Label.new()
	stage_label.add_theme_font_size_override("font_size", 17)
	top.add_child(stage_label)
	signal_label = Label.new()
	signal_label.add_theme_font_size_override("font_size", 14)
	signal_label.add_theme_color_override("font_color", Color(0.65, 0.7, 0.75))
	top.add_child(signal_label)
	var pricing := Label.new()
	pricing.text = "$0 free / $49 Builder one-time / $199 Incubator one-time — no subscription"
	pricing.add_theme_font_size_override("font_size", 13)
	pricing.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
	top.add_child(pricing)
	# Crowned logo, top-right — his art, the page logo.
	var logo := TextureRect.new()
	logo.texture = load("res://assets/logo-crown.jpg") as Texture2D
	logo.custom_minimum_size = Vector2(64, 64)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	logo.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	logo.position = Vector2(-80, 14)
	layer.add_child(logo)
	var hint := Label.new()
	hint.text = "Click the egg — you're in. The world is the builder."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.position = Vector2(-320, -96)
	hint.size = Vector2(640, 24)
	hint.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
	layer.add_child(hint)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	row.position = Vector2(-320, -64)
	row.size = Vector2(640, 40)
	row.add_theme_constant_override("separation", 8)
	layer.add_child(row)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Name your app…"
	name_edit.custom_minimum_size = Vector2(260, 40)
	name_edit.virtual_keyboard_enabled = true
	name_edit.focus_mode = Control.FOCUS_ALL
	name_edit.gui_input.connect(_on_name_edit_gui_input)
	row.add_child(name_edit)
	var name_btn := Button.new()
	name_btn.text = "Name the app"
	name_btn.custom_minimum_size = Vector2(140, 40)
	name_btn.pressed.connect(_on_name_app)
	row.add_child(name_btn)
	var bp_btn := Button.new()
	bp_btn.text = "Draft blueprint"
	bp_btn.custom_minimum_size = Vector2(140, 40)
	bp_btn.pressed.connect(_on_draft_blueprint)
	row.add_child(bp_btn)
	var shipit_btn := Button.new()
	shipit_btn.text = "ShipIt window"
	shipit_btn.custom_minimum_size = Vector2(140, 40)
	shipit_btn.pressed.connect(func() -> void: shipit_window.open_window())
	row.add_child(shipit_btn)
	_build_command_center()
	guide = GuideScript.new()
	add_child(guide)
	guide.build(layer, self)
	shipit_window = ShipItWindowScript.new()
	add_child(shipit_window)
	shipit_window.build(layer, self)


func _on_name_edit_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		name_edit.grab_focus()
	elif event is InputEventScreenTouch and event.pressed:
		name_edit.grab_focus()

func _build_command_center() -> void:
	command_center = PanelContainer.new()
	command_center.anchor_left = 0.5
	command_center.anchor_top = 0.5
	command_center.anchor_right = 0.5
	command_center.anchor_bottom = 0.5
	command_center.offset_left = -300
	command_center.offset_top = -320
	command_center.offset_right = 300
	command_center.offset_bottom = 320
	command_center.visible = false
	layer.add_child(command_center)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	command_center.add_child(vb)
	var tabbar := HBoxContainer.new()
	tabbar.add_theme_constant_override("separation", 4)
	vb.add_child(tabbar)
	var tabs := [
		["forge", "Forge"], ["ritual", "Ritual"], ["promote", "Promote"],
		["ship", "Final Push"], ["skills", "Skills"], ["links", "Links"],
	]
	for t in tabs:
		var b := Button.new()
		b.text = String(t[1])
		b.toggle_mode = true
		b.pressed.connect(show_tab.bind(String(t[0])))
		tabbar.add_child(b)
		tab_buttons[String(t[0])] = b
	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.pressed.connect(_on_close_center)
	tabbar.add_child(close_btn)
	tab_content = Control.new()
	tab_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_content.custom_minimum_size = Vector2(560, 540)
	vb.add_child(tab_content)
	forge = ForgeScript.new()
	add_child(forge)
	tab_roots["forge"] = forge.build(tab_content, self)
	ritual = RitualScript.new()
	add_child(ritual)
	tab_roots["ritual"] = ritual.build(tab_content, self)
	promote = PromoteScript.new()
	add_child(promote)
	tab_roots["promote"] = promote.build(tab_content, self)
	ship = ShipScript.new()
	add_child(ship)
	tab_roots["ship"] = ship.build(tab_content, self)
	skills = SkillsScript.new()
	add_child(skills)
	tab_roots["skills"] = skills.build(tab_content, self)
	links = LinksScript.new()
	add_child(links)
	tab_roots["links"] = links.build(tab_content, self)


func show_tab(name: String) -> void:
	# Stage gating, same as the page: Promote needs 6 SIGNAL-fed,
	# Final Push needs 9 + the checks passed. A locked tab does not open.
	if name == "promote" and not stage_ready(2)["ok"]:
		ritual.chat_add("luwa", "Promote is locked — " + String(stage_ready(2)["why"]))
		return
	if name == "ship" and not stage_ready(3)["ok"]:
		ritual.chat_add("luwa", "Final Push is locked — " + String(stage_ready(3)["why"]))
		return
	current_tab = name
	ui_stage = 1 if name in ["forge", "ritual", "skills", "links"] else 2 if name == "promote" else 3
	for k in tab_roots.keys():
		(tab_roots[k] as Control).visible = (k == name)
	for k in tab_buttons.keys():
		(tab_buttons[k] as Button).button_pressed = (k == name)
	var m = _module_for_tab(name)
	if m != null and m.has_method("refresh"):
		m.refresh()
	save_game()

func _module_for_tab(name: String) -> Node:
	match name:
		"forge":
			return forge
		"ritual":
			return ritual
		"promote":
			return promote
		"ship":
			return ship
		"skills":
			return skills
		"links":
			return links
	return null

func _on_close_center() -> void:
	command_center.visible = false

func _on_name_app() -> void:
	var n := name_edit.text.strip_edges()
	if n == "":
		return
	app_name = n
	refresh()

func _on_draft_blueprint() -> void:
	blueprint = {
		"name": app_name if app_name != "" else "Untitled App",
		"tagline": "Built for people who need it — one job, done right.",
		"audience": "",
		"feature": "",
		"idea": "",
	}
	refresh()

func set_blueprint(bp: Dictionary) -> void:
	blueprint = bp
	if bp.has("name") and String(bp["name"]) != "":
		app_name = String(bp["name"])
		if name_edit:
			name_edit.text = app_name
	refresh()

func toggle_task(i: int) -> void:
	tasks_done[i] = not tasks_done[i]
	refresh()

func _on_egg_clicked() -> void:
	if entering:
		return
	entering = true
	var tw := create_tween()
	tw.tween_property(camera, "position", Vector3(0, 0.3, 4.2), 0.65).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_show_center)
	tw.tween_property(camera, "position", cam_home, 0.8).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_on_enter_done)

func _show_center() -> void:
	command_center.visible = true
	show_tab("forge")

func _on_enter_done() -> void:
	entering = false

func task_score(i: int) -> Dictionary:
	return Coherent.score_task(i, app_name, blueprint)

func stage_for_fed(f: int) -> int:
	if f >= 9:
		return 4
	if f >= 6:
		return 3
	if f >= 4:
		return 2
	if f >= 1:
		return 1
	return 0

func stage_text(st: int) -> String:
	match st:
		0:
			return "The egg — still an egg"
		1:
			return "Hairline crack — %d SIGNAL-fed" % fed
		2:
			return "Shell giving way — %d SIGNAL-fed" % fed
		3:
			return "CRACKED OPEN at 6 — peeking out"
		4:
			return "HATCHED — %s" % (LINES[line]["name"] as String)
	return "The egg"

func stage_ready(n: int) -> Dictionary:
	if n <= 1:
		return {"ok": true, "why": ""}
	if n == 2:
		if fed >= 6:
			return {"ok": true, "why": ""}
		return {"ok": false, "why": "Promote unlocks at 6 SIGNAL-fed — you are at " + str(fed) + ". Feed real work first."}
	if fed < 9:
		return {"ok": false, "why": "Final Push unlocks at 9 SIGNAL-fed — you are at " + str(fed) + ". The egg has to hatch first."}
	if blueprint == null or app_name == "":
		return {"ok": false, "why": "Final Push needs the blueprint and app name still there — the checks were passed on work that is gone now."}
	if not checks_passed():
		return {"ok": false, "why": "Final Push needs the checks passed — run them in the Final Push tab first."}
	return {"ok": true, "why": ""}

func checks_passed() -> bool:
	if ship == null:
		return false
	return ship.checks_passed()

func term_log(line_text: String) -> void:
	var d := Time.get_datetime_string_from_system(false, true)
	var ts := d.substr(11, 8) if d.length() >= 19 else d
	term_log_lines.append("[" + ts + "] " + line_text)
	while term_log_lines.size() > 14:
		term_log_lines.pop_front()
	if forge != null:
		forge.update_term_log(term_log_lines)

func refresh() -> void:
	fed = 0
	for i in range(TASKS.size()):
		if tasks_done[i]:
			var sc: Dictionary = task_score(i)
			if String(sc["tier"]) == "SIGNAL":
				fed += 1
	stage = stage_for_fed(fed)
	egg.set_stage(stage)
	stage_label.text = stage_text(stage)
	signal_label.text = "%d / 12 SIGNAL-fed tasks · Promote unlocks at 6 · Final Push at 9" % fed
	# Re-lock: if SIGNAL drops, the stage drops back to the highest stage
	# that is actually ready. A stage you unlocked once does not stay
	# unlocked when the work behind it is gone.
	while ui_stage > 1 and not bool(stage_ready(ui_stage)["ok"]):
		ui_stage -= 1
	if current_tab == "promote" and not bool(stage_ready(2)["ok"]):
		current_tab = "forge"
		ui_stage = 1
	if current_tab == "ship" and not bool(stage_ready(3)["ok"]):
		current_tab = "forge"
		ui_stage = 1
	for k in tab_roots.keys():
		(tab_roots[k] as Control).visible = (k == current_tab)
	for k in tab_buttons.keys():
		(tab_buttons[k] as Button).button_pressed = (k == current_tab)
	if tab_buttons.has("promote"):
		(tab_buttons["promote"] as Button).disabled = not bool(stage_ready(2)["ok"])
	if tab_buttons.has("ship"):
		(tab_buttons["ship"] as Button).disabled = not bool(stage_ready(3)["ok"])
	if guide != null:
		guide.refresh()
	if forge != null:
		forge.refresh()
	if ritual != null:
		ritual.refresh()
	if promote != null:
		promote.refresh()
	if ship != null:
		ship.refresh()
	if links != null:
		links.refresh()
	if shipit_window != null:
		shipit_window.refresh()
	save_game()

func save_game() -> void:
	var data := {
		"app_name": app_name,
		"blueprint": blueprint,
		"builder_unlocked": builder_unlocked,
		"tasks_done": tasks_done,
		"line": line,
		"ui_stage": ui_stage,
		"current_tab": current_tab,
		"ritual": ritual.get_save_data() if ritual != null else {},
		"forge": forge.get_save_data() if forge != null else {},
		"promote": promote.get_save_data() if promote != null else {},
		"ship": ship.get_save_data() if ship != null else {},
		"links": links.get_save_data() if links != null else {},
		"shipit_window": shipit_window.get_save_data() if shipit_window != null else {},
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func _load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return
	var d := data as Dictionary
	app_name = str(d.get("app_name", ""))
	# Migration: the old save stored blueprint as a bool.
	var bp: Variant = d.get("blueprint", null)
	if typeof(bp) == TYPE_BOOL:
		if bool(bp):
			blueprint = {"name": app_name if app_name != "" else "Untitled App", "tagline": "", "audience": "", "feature": "", "idea": ""}
		else:
			blueprint = null
	elif typeof(bp) == TYPE_DICTIONARY:
		blueprint = bp
	else:
		blueprint = null
	builder_unlocked = bool(d.get("builder_unlocked", false))
	line = str(d.get("line", "wolf"))
	if not LINES.has(line):
		line = "wolf"
	var td: Variant = d.get("tasks_done", [])
	if typeof(td) == TYPE_ARRAY:
		var arr := td as Array
		for i in range(mini(arr.size(), TASKS.size())):
			tasks_done[i] = bool(arr[i])
	ui_stage = int(d.get("ui_stage", 1))
	current_tab = str(d.get("current_tab", "forge"))
	if name_edit:
		name_edit.text = app_name
	if ritual != null:
		ritual.load_save_data(d.get("ritual", {}) as Dictionary)
	if forge != null:
		forge.load_save_data(d.get("forge", {}) as Dictionary)
	if promote != null:
		promote.load_save_data(d.get("promote", {}) as Dictionary)
	if ship != null:
		ship.load_save_data(d.get("ship", {}) as Dictionary)
	if links != null:
		links.load_save_data(d.get("links", {}) as Dictionary)
	if shipit_window != null:
		shipit_window.load_save_data(d.get("shipit_window", {}) as Dictionary)

func _process(delta: float) -> void:
	clock += delta
	if ring:
		var m := ring.get_surface_override_material(0) as StandardMaterial3D
		if m:
			var c := m.albedo_color
			c.a = 0.3 + sin(clock * 1.4) * 0.08
			m.albedo_color = c
	for key in cards.keys():
		var c: Dictionary = cards[key]
		var node := c["node"] as Node3D
		var home := c["home"] as Vector3
		var ph := float(c["ph"])
		var tx := home.x
		var ty := home.y + sin(clock * 0.9 + ph) * 0.08
		var tz := home.z
		var ts := 1.0
		var tr := float(c["ry"])
		if stage == 4:
			if key == line:
				# The hatched chibi steps forward as the guide: front and
				# center, facing the camera square, at a hero size that
				# leaves the other two readable — not at its side angle,
				# not so big it swallows the scene. That was the Dec 23
				# glitch in Jax's screenshot.
				tx = 0.0
				ty = 0.35
				tz = 0.8
				ts = 1.7
				tr = 0.0
			elif key == "dragon":
				# The dragon lifts so it still shows above the hero.
				ty = 1.7 + sin(clock * 0.9 + ph) * 0.08
			else:
				# The other side card drifts out so the trio stays readable.
				tx = home.x * 1.15
		node.position.x = lerpf(node.position.x, tx, 0.07)
		node.position.y = lerpf(node.position.y, ty, 0.07)
		node.position.z = lerpf(node.position.z, tz, 0.07)
		node.rotation.y = lerpf(node.rotation.y, tr, 0.07)
		var s := lerpf(node.scale.x, ts, 0.07)
		node.scale = Vector3(s, s, s)

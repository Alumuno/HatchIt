extends Node
## shipit_window.gd — the ShipIt window (Jax, Dec 27 2026). Muse-built.
## One window, four steps, one face (JAWMA in the text window):
##   1 Build -> 2 Pay window -> 3 ShipIt -> 4 Promote.
## The pay overlay is a WINDOW, not a wall: offered early, and you can
## step around it to the ShipIt phase. Nothing here blocks the build,
## the checks, or the promoter door. Money is gated on ownership only:
## Free walks the whole arc, $49 Builder takes the file home,
## $199 Incubator Founder's Seat keeps evolving. One-time, no subscription.
## Checkout lives on the live page (alumuno.com/hatchit.html#builder);
## no payment URL is hardcoded here.

const Coherent := preload("res://scripts/coherent.gd")
const JAWMA_TEX := "res://assets/jawma-guide-still.png"
const BUILDER_URL := "https://alumuno.com/hatchit.html#builder"

var world: Node
var panel: PanelContainer
var portrait: TextureRect
var title_label: Label
var body_label: Label
var status_label: Label
var phase := 0 # 0 Build, 1 Pay window, 2 ShipIt, 3 Promote
var stepped_around := false

const PHASE_TITLES := [
	"1 · BUILD IT",
	"2 · THE PAY WINDOW — step around it anytime",
	"3 · SHIP IT",
	"4 · PROMOTE IT",
]

func build(layer: CanvasLayer, w: Node) -> void:
	world = w
	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -300
	panel.offset_top = -300
	panel.offset_right = 300
	panel.offset_bottom = 300
	panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.03, 0.09, 0.97) # dark flare
	style.border_color = Color(0.0, 0.9, 1.0, 0.75)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)
	# Text window header: JAWMA's face, from the beginning, one face only.
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)
	portrait = TextureRect.new()
	portrait.texture = load(JAWMA_TEX) as Texture2D
	portrait.custom_minimum_size = Vector2(64, 64)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	top.add_child(portrait)
	var head := VBoxContainer.new()
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	head.add_child(Coherent.H("SHIPIT WINDOW", 20))
	head.add_child(Coherent.MUT("JAWMA here — build it, ship it, promote it. One step at a time.", 13))
	var close_btn := Coherent.B("✕")
	close_btn.pressed.connect(close_window)
	top.add_child(close_btn)
	title_label = Coherent.H("", 17)
	vb.add_child(title_label)
	body_label = Coherent.L("", 15)
	body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(body_label)
	status_label = Coherent.OUT()
	vb.add_child(status_label)
	# Phase actions
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	vb.add_child(actions)
	var builder_btn := Coherent.B("$49 Builder — own the file")
	builder_btn.pressed.connect(_open_builder)
	actions.add_child(builder_btn)
	var incubator_btn := Coherent.B("$199 Founder's Seat")
	incubator_btn.pressed.connect(_open_builder)
	actions.add_child(incubator_btn)
	var around_btn := Coherent.B("Step around → ShipIt")
	around_btn.pressed.connect(step_around)
	actions.add_child(around_btn)
	var ship_actions := HBoxContainer.new()
	ship_actions.add_theme_constant_override("separation", 6)
	vb.add_child(ship_actions)
	var checks_btn := Coherent.B("Run the checks")
	checks_btn.pressed.connect(_run_checks)
	ship_actions.add_child(checks_btn)
	var export_btn := Coherent.B("Download my app file")
	export_btn.pressed.connect(_export)
	ship_actions.add_child(export_btn)
	var promote_btn := Coherent.B("Promoter door →")
	promote_btn.pressed.connect(_open_promote)
	ship_actions.add_child(promote_btn)
	# Navigation
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	vb.add_child(nav)
	var back_btn := Coherent.B("← Back")
	back_btn.pressed.connect(func() -> void: show_phase(phase - 1))
	nav.add_child(back_btn)
	var next_btn := Coherent.B("Next →")
	next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_btn.pressed.connect(func() -> void: show_phase(phase + 1))
	nav.add_child(next_btn)
	refresh()

func open_window() -> void:
	panel.visible = true
	show_phase(phase)
	refresh()

func close_window() -> void:
	panel.visible = false

func show_phase(p: int) -> void:
	phase = clampi(p, 0, 3)
	refresh()

## The whole point (Jax): the pay overlay never blocks. Step around it
## and land straight in the ShipIt phase.
func step_around() -> void:
	stepped_around = true
	show_phase(2)
	status_label.text = "Stepped around the pay window — no wall here. ShipIt is open; Builder is there when you want the file to leave."

func refresh() -> void:
	if panel == null:
		return
	title_label.text = PHASE_TITLES[phase]
	var app: String = world.app_name if world.app_name != "" else "(not named yet)"
	var bp: String = "drafted" if world.blueprint != null else "not drafted yet"
	match phase:
		0:
			body_label.text = "Build it first.\n\nApp: " + app + "\nBlueprint: " + bp + "\n" + str(world.fed) + " / 12 SIGNAL-fed — Promote opens at 6, ShipIt/Final Push at 9 + checks.\n\nSay the idea in plain words, work the tasks, the egg cracks at 6 and hatches at 9. Free walks the whole arc."
		1:
			body_label.text = "The pay window.\n\nFree $0 — hatch it, build it, walk the whole arc.\nBuilder $49 one-time — the file leaves with you. Yours.\nIncubator $199 one-time — Founder's Seat, it keeps evolving.\n\nNo subscription, ever. And this is a window, not a wall: step around it and go straight to ShipIt."
		2:
			body_label.text = "Ship it.\n\nChecklist:\n" + _checklist() + "\n\nRun the checks, download the file (Builder), upload it as hatchit.html, verify live, post the proof."
		3:
			body_label.text = "Promote it.\n\nPromoters take it to the streets: 30% flat — $14.70 on a $49 Builder sale, $59.70 on $199 Incubator. Monthly payout, $50 minimum, after a 14-day refund window.\n\nPromote opens at 6 SIGNAL-fed (you are at " + str(world.fed) + ")."

func _checklist() -> String:
	var lines: Array[String] = []
	lines.append(("[x] " if world.blueprint != null else "[ ] ") + "blueprint exists")
	lines.append(("[x] " if world.app_name.length() > 2 else "[ ] ") + "app named")
	lines.append(("[x] " if world.fed >= 9 else "[ ] ") + "9 SIGNAL-fed (at " + str(world.fed) + ")")
	lines.append(("[x] " if world.checks_passed() else "[ ] ") + "checks passed")
	lines.append(("[x] " if world.builder_unlocked else "[ ] ") + "Builder unlocked — export/own the file ($49 once)")
	return "\n".join(lines)

func _open_builder() -> void:
	OS.shell_open(BUILDER_URL)
	status_label.text = "Checkout is live at alumuno.com/hatchit.html#builder — $49 Builder / $199 Incubator, one-time, CAD or USD. Then enter your code in Final Push."

func _run_checks() -> void:
	var ok: bool = world.ship.run_checks()
	show_phase(2)
	status_label.text = "Checks passed — ShipIt/Final Push is unlocked at 9 SIGNAL-fed." if ok else "Some checks failed — see Final Push for the list, fix them, run again."
	refresh()

func _export() -> void:
	world.ship.export_app()
	status_label.text = world.ship.export_out.text
	refresh()

func _open_promote() -> void:
	if bool(world.stage_ready(2)["ok"]):
		close_window()
		world.command_center.visible = true
		world.show_tab("promote")
	else:
		show_phase(3)
		status_label.text = "Promote is locked — " + String(world.stage_ready(2)["why"])

func get_save_data() -> Dictionary:
	return {"phase": phase, "stepped_around": stepped_around}

func load_save_data(d: Dictionary) -> void:
	phase = clampi(int(d.get("phase", 0)), 0, 3)
	stepped_around = bool(d.get("stepped_around", false))
	refresh()

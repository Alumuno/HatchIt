extends Node
## forge.gd — the Forge: build workbench (the 12 SIGNAL-gated tasks),
## the blueprint card, the Archive (saved blueprints, max 6, curated),
## the Learn journal (teach it, it seals it locally), the code layer
## (his layer — the live gate, router and field, shown, not hidden),
## and the terminal log (the pet terminal's voice, in text).

const Coherent := preload("res://scripts/coherent.gd")

const GATE_SOURCE := """# The SIGNAL gate — live, from this build (world.gd task_score)
# A tap is +0.10. App named +0.45. Blueprint +0.45.
# Both present = 1.00 evidence, then the geometry maps it to SIGNAL 0.77-0.88.
# One present = 0.55, PARTIAL at best. Neither = 0.10, NOISE.
# Only SIGNAL feeds the egg. A tap alone does not feed; the work behind it has to be there.
func task_score(i):
    ev = Coherent.coh_evidence(app_name, blueprint)   # tap +0.10 / named +0.45 / blueprint +0.45
    s = Coherent.luwo_geometric_score(i, 12, ev.score)
    return {score: s, tier: Coherent.coh_tier(s), why: ev.why}"""

var world: Node
var root: ScrollContainer
var bp_card: Label
var task_rows: Array = []
var forge_draft: Label
var archive_list: Label
var learn_list: Label
var teach_input: LineEdit
var code_box: VBoxContainer
var code_gate: Label
var code_live: Label
var term_label: Label
# The split: the 12 tasks stay visible in demo — they ARE the build.
# Archive / Learn / code layer are Builder depth, locked behind this card.
var archive_box: VBoxContainer
var learn_box: VBoxContainer
var depth_lock_box: VBoxContainer
var code_btn: Button

var archive: Array = []
var learn: Array = []
var forge_draft_text := ""

func build(parent: Control, w: Node) -> Control:
	world = w
	var vb := Coherent.vbox(8)
	root = Coherent.scroll_wrap(vb)
	parent.add_child(root)
	vb.add_child(Coherent.H("FORGE — the build workbench"))
	vb.add_child(Coherent.MUT("A tap is 0.10. App named +0.45. Blueprint +0.45. Both = SIGNAL. Only SIGNAL feeds the egg."))
	bp_card = Coherent.L("No project yet — say the idea in the Ritual and the Forge fills in here.", 14)
	vb.add_child(bp_card)
	vb.add_child(Coherent.H("Build — 12 tasks", 15))
	for i in range(world.TASKS.size()):
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		vb.add_child(r)
		var lab := Coherent.L(String(world.TASKS[i]), 14)
		lab.custom_minimum_size = Vector2(290, 28)
		r.add_child(lab)
		var st := Coherent.L("—", 13, Color(0.65, 0.7, 0.75))
		st.custom_minimum_size = Vector2(120, 28)
		r.add_child(st)
		var btn := Coherent.B("Done")
		btn.custom_minimum_size = Vector2(80, 30)
		btn.pressed.connect(_on_task_pressed.bind(i))
		r.add_child(btn)
		task_rows.append({"status": st, "button": btn})
	vb.add_child(Coherent.H("Forge draft — from approved proposals", 15))
	forge_draft = Coherent.MUT("Nothing executed yet. The Ritual proposes, you approve, it lands here.", 13)
	vb.add_child(forge_draft)
	# Demo sees this card where the depth lives: Archive, Learn, code layer.
	depth_lock_box = Coherent.vbox(8)
	vb.add_child(depth_lock_box)
	depth_lock_box.add_child(Coherent.H("Builder depth — Archive, Learn, code layer", 15))
	depth_lock_box.add_child(Coherent.MUT("The Archive (saved blueprints, max 6), the Learn journal (teach it, it seals it), and the code layer are Builder depth — $49 one-time. The 12 tasks above are the build, and they're yours free. Unlock Builder in the Final Push tab."))
	archive_box = Coherent.vbox(8)
	vb.add_child(archive_box)
	archive_box.add_child(Coherent.H("Archive — saved blueprints (max 6)", 15))
	var save_btn := Coherent.B("Save this blueprint to the Archive")
	save_btn.pressed.connect(save_archive)
	archive_box.add_child(save_btn)
	archive_list = Coherent.OUT()
	archive_box.add_child(archive_list)
	learn_box = Coherent.vbox(8)
	vb.add_child(learn_box)
	learn_box.add_child(Coherent.H("Learn journal — teach it, it seals it", 15))
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 6)
	learn_box.add_child(trow)
	teach_input = LineEdit.new()
	teach_input.placeholder_text = "teach: a lesson to remember…"
	teach_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	teach_input.custom_minimum_size = Vector2(0, 32)
	trow.add_child(teach_input)
	var teach_btn := Coherent.B("Seal it")
	teach_btn.pressed.connect(_on_teach)
	trow.add_child(teach_btn)
	learn_list = Coherent.OUT()
	learn_box.add_child(learn_list)
	code_btn = Coherent.B("Open my code layer — I'm a builder, I use code")
	code_btn.pressed.connect(_on_code_toggle.bind(code_btn))
	vb.add_child(code_btn)
	code_box = VBoxContainer.new()
	code_box.add_theme_constant_override("separation", 6)
	code_box.visible = false
	vb.add_child(code_box)
	code_box.add_child(Coherent.H("Code layer — his, kept for himself", 15))
	code_box.add_child(Coherent.MUT("No-code users never have to see this. This is Jax's layer: the actual logic running this build, live. The no-code path stays the front door — this is the workshop behind it."))
	code_gate = Coherent.OUT()
	code_gate.text = GATE_SOURCE
	code_box.add_child(code_gate)
	code_live = Coherent.OUT()
	code_box.add_child(code_live)
	vb.add_child(Coherent.H("Terminal — the pet watches SIGNAL-fed work", 15))
	term_label = Coherent.OUT()
	term_label.text = "$ watch the pet mutate — it only moves when real SIGNAL-fed work happens…"
	vb.add_child(term_label)
	refresh()
	return root

func refresh() -> void:
	if archive_box != null:
		var paid: bool = world.builder_unlocked
		archive_box.visible = paid
		learn_box.visible = paid
		code_btn.visible = paid
		if not paid:
			code_box.visible = false
		depth_lock_box.visible = not paid
	refresh_blueprint()
	refresh_tasks()
	refresh_archive()
	refresh_learn()
	refresh_code_live()
	if forge_draft_text != "":
		forge_draft.text = forge_draft_text

func refresh_blueprint() -> void:
	if bp_card == null:
		return
	if world.blueprint == null:
		bp_card.text = "No project yet — say the idea in the Ritual and the Forge fills in here."
		return
	var bp: Dictionary = world.blueprint
	bp_card.text = String(bp.get("name", "Untitled App")) + "\n" + String(bp.get("tagline", "")) + "\nAudience: " + String(bp.get("audience", "—")) + "\nOne job: " + String(bp.get("feature", "—"))

func refresh_tasks() -> void:
	for i in range(task_rows.size()):
		var row: Dictionary = task_rows[i]
		var st_lab := row["status"] as Label
		var btn := row["button"] as Button
		var done: bool = world.tasks_done[i]
		if not done:
			st_lab.text = "—"
		else:
			var sc: Dictionary = world.task_score(i)
			st_lab.text = String(sc["tier"]) + " " + str(sc["score"])
		btn.text = "Undo" if done else "Done"

func _on_task_pressed(i: int) -> void:
	world.toggle_task(i)

func set_forge_draft(text: String) -> void:
	forge_draft_text = text
	if forge_draft:
		forge_draft.text = text

func save_archive() -> void:
	if not world.builder_unlocked:
		world.ritual.chat_add("luwa", "Archive is Builder depth — unlock Builder in the Final Push tab to save blueprints.")
		return
	if world.blueprint == null:
		world.ritual.chat_add("luwa", "No blueprint to save yet — talk through the Ritual first.")
		return
	var bp: Dictionary = world.blueprint
	archive.push_front({"name": bp.get("name", "Untitled App"), "tagline": bp.get("tagline", ""), "ts": Time.get_datetime_string_from_system(false, true)})
	while archive.size() > 6:
		archive.pop_back()
	refresh_archive()
	world.save_game()
	world.ritual.chat_add("luwa", "Blueprint saved to the Archive — " + String(bp.get("name", "")) + ". Max 6, curated intent.")

func refresh_archive() -> void:
	if archive_list == null:
		return
	if archive.is_empty():
		archive_list.text = "No blueprints saved yet."
		return
	var lines: Array[String] = []
	for b in archive:
		lines.append(String(b["name"]) + " — " + String(b["tagline"]))
	archive_list.text = "\n".join(lines)

func learn_remember(kind: String, content: String) -> void:
	if content.strip_edges() == "":
		return
	learn.append({"ts": Time.get_datetime_string_from_system(false, true), "kind": kind, "content": content})
	while learn.size() > 40:
		learn.pop_front()
	refresh_learn()
	world.save_game()

func refresh_learn() -> void:
	if learn_list == null:
		return
	if learn.is_empty():
		learn_list.text = "No lessons yet."
		return
	var lines: Array[String] = []
	var tail := learn.slice(maxi(0, learn.size() - 6), learn.size())
	tail.reverse()
	for e in tail:
		lines.append("[" + String(e["kind"]) + "] " + String(e["content"]))
	learn_list.text = "\n".join(lines)

func _on_teach() -> void:
	if not world.builder_unlocked:
		return
	var v := teach_input.text.strip_edges()
	if v == "":
		return
	teach_input.text = ""
	learn_remember("lesson", v)
	world.ritual.chat_add("luwa", "Learned and sealed locally. $LUWO — For Luna")

func _on_code_toggle(btn: Button) -> void:
	if not world.builder_unlocked:
		return
	code_box.visible = not code_box.visible
	btn.text = "Close my code layer" if code_box.visible else "Open my code layer — I'm a builder, I use code"
	refresh_code_live()

func refresh_code_live() -> void:
	if code_live == null:
		return
	var f := Coherent.field_snapshot()
	code_live.text = "LIVE — fed: " + str(world.fed) + " / 12 · app: " + (world.app_name if world.app_name != "" else "—") + " · blueprint: " + ("yes" if world.blueprint != null else "no") + " · builder: " + ("unlocked" if world.builder_unlocked else "locked") + "\nfield: phase=" + String(f["phase"]) + " · conv=" + str(f["convergence"]) + " · strength=" + str(f["cycle_strength"]) + " · φ=" + str(f["phi"]) + " · π_w=" + str(f["wolf_pi"]) + "\nrouter: music/tarot/protect/trade/status/stripe/teach — see Ritual chips. Sources on disk: Coherent Python, OracleBuilder.py, gateway8880.py, luwa_v3.py."

func update_term_log(lines: Array) -> void:
	if term_label == null:
		return
	term_label.text = "\n".join(lines)

func get_save_data() -> Dictionary:
	return {"archive": archive, "learn": learn, "forge_draft": forge_draft_text}

func load_save_data(d: Dictionary) -> void:
	var a: Variant = d.get("archive", [])
	if typeof(a) == TYPE_ARRAY:
		archive = a
	var l: Variant = d.get("learn", [])
	if typeof(l) == TYPE_ARRAY:
		learn = l
	forge_draft_text = String(d.get("forge_draft", ""))

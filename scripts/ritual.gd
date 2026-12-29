extends Node
## ritual.gd — the Ritual: agentic chat, PROPOSE → APPROVE → EXECUTE.
## Nothing executes without his yes. The guide's voice.
## Steps: 0 idea → 1 audience → 2 the one job → 3 name → blueprint.
## LUWA is tried live first (gateway 8880, then LUWA 7878, localhost only);
## when LUWA doesn't answer, the in-page path runs and says so — demo, labelled.

const Coherent := preload("res://scripts/coherent.gd")

var world: Node
var root: ScrollContainer
var log_box: VBoxContainer
var log_scroll: ScrollContainer
var input: LineEdit
var proposal_box: VBoxContainer
var proposal_text: Label
var pae_labels: Array[Label] = []

var chat_step := 0
var idea := ""
var audience := ""
var job := ""
var prop_idx := 0
var pending_proposal := ""
# Demo blueprint proposal: the single-prompt flow drafts a name +
# blueprint and proposes them; approve = named + blueprint = SIGNAL.
var pending_kind := ""
var pending_bp := {}
var pending_name := ""
var yes_btn: Button
var no_btn: Button
var mode_line: Label
var _luwa_http: HTTPRequest
var _luwa_tried_fallback := false
var _luwa_text := ""
var _luwa_waiting := false

func build(parent: Control, w: Node) -> Control:
	world = w
	var vb := Coherent.vbox(8)
	root = Coherent.scroll_wrap(vb)
	parent.add_child(root)
	vb.add_child(Coherent.H("RITUAL — the guide talks, you approve, the Wolf executes"))
	vb.add_child(Coherent.MUT("Guardian here. Talk to me — your app idea, in plain words. I propose, you approve, the Wolf executes. $LUWO — For Luna"))
	mode_line = Coherent.MUT("", 12)
	vb.add_child(mode_line)
	var pae := HBoxContainer.new()
	pae.add_theme_constant_override("separation", 6)
	vb.add_child(pae)
	for t in ["1 · PROPOSE", "2 · APPROVE", "3 · EXECUTE"]:
		var l := Coherent.L(t, 12, Color(0.65, 0.7, 0.75))
		l.custom_minimum_size = Vector2(110, 22)
		pae.add_child(l)
		pae_labels.append(l)
	log_scroll = ScrollContainer.new()
	log_scroll.custom_minimum_size = Vector2(0, 190)
	log_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(log_scroll)
	log_box = VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 4)
	log_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_scroll.add_child(log_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	vb.add_child(row)
	input = LineEdit.new()
	input.placeholder_text = "Say the idea, in plain words…"
	input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input.custom_minimum_size = Vector2(0, 34)
	input.virtual_keyboard_enabled = true
	input.focus_mode = Control.FOCUS_ALL
	input.gui_input.connect(_on_input_gui_input)
	row.add_child(input)
	var send_btn := Coherent.B("Send")
	send_btn.custom_minimum_size = Vector2(80, 34)
	send_btn.pressed.connect(send_from_input)
	row.add_child(send_btn)
	input.text_submitted.connect(_on_input_submitted)
	var chips := HBoxContainer.new()
	chips.add_theme_constant_override("separation", 6)
	vb.add_child(chips)
	for c in [["Tarot", "tarot"], ["Music", "music"], ["Status", "status"], ["Self-test", "test"], ["Protect", "protect"], ["Teach", "teach"]]:
		var b := Coherent.B(String(c[0]))
		b.pressed.connect(_on_chip.bind(String(c[1])))
		chips.add_child(b)
	proposal_box = VBoxContainer.new()
	proposal_box.add_theme_constant_override("separation", 6)
	proposal_box.visible = false
	vb.add_child(proposal_box)
	proposal_text = Coherent.L("", 14, Color(0.85, 0.75, 0.35))
	proposal_box.add_child(proposal_text)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 6)
	proposal_box.add_child(prow)
	yes_btn = Coherent.B("✓ Approve — execute it")
	yes_btn.pressed.connect(approve_proposal)
	prow.add_child(yes_btn)
	no_btn = Coherent.B("✕ Deny — next proposal")
	no_btn.pressed.connect(deny_proposal)
	prow.add_child(no_btn)
	_luwa_http = HTTPRequest.new()
	_luwa_http.timeout = 15.0
	_luwa_http.request_completed.connect(_on_luwa_reply)
	add_child(_luwa_http)
	chat_add("luwa", "Guardian here. Talk to me — your app idea, in plain words. I propose, you approve, the Wolf executes. $LUWO — For Luna")
	return root

func is_demo() -> bool:
	# Demo = free, Builder not unlocked. Paid = Builder unlocked.
	# The split keys off the same flag the export gate uses.
	return not world.builder_unlocked

func refresh() -> void:
	if input == null:
		return
	if is_demo():
		input.placeholder_text = "What do you want to build?"
		if mode_line:
			mode_line.text = "Demo — just say what you want to build. No steps, no manual. I'll walk with you from there."
	else:
		input.placeholder_text = "Say the idea, in plain words…"
		if mode_line:
			mode_line.text = "Builder — the deep build-out: idea, audience, job, name. Four steps, full depth."

func _scroll_bottom() -> void:
	var bar := log_scroll.get_v_scroll_bar()
	if bar:
		log_scroll.scroll_vertical = int(bar.max_value)

func chat_add(who: String, text: String) -> void:
	var l := Coherent.L("", 14)
	var prefix := "You" if who == "me" else "Guardian · LUWA" if who == "luwa" else "—"
	l.text = prefix + ": " + text
	l.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35) if who == "luwa" else Color(0.92, 0.92, 0.95))
	log_box.add_child(l)
	call_deferred("_scroll_bottom")

func set_pae(n: int) -> void:
	for i in range(pae_labels.size()):
		var l := pae_labels[i]
		if i < n - 1:
			l.add_theme_color_override("font_color", Color(0.13, 1.0, 0.53))
		elif i == n - 1:
			l.add_theme_color_override("font_color", Color(0.85, 0.75, 0.35))
		else:
			l.add_theme_color_override("font_color", Color(0.65, 0.7, 0.75))

func propose() -> void:
	pending_proposal = Coherent.PROPOSALS[prop_idx % Coherent.PROPOSALS.size()]
	prop_idx += 1
	pending_kind = "proposal"
	proposal_text.text = "PROPOSE — " + pending_proposal
	proposal_box.visible = true
	if yes_btn:
		yes_btn.text = "✓ Approve — execute it"
	if no_btn:
		no_btn.text = "✕ Deny — next proposal"
	set_pae(1)

func approve_proposal() -> void:
	if pending_kind == "blueprint":
		# Demo: the user confirmed the drafted name + blueprint.
		# Named (+0.45) + blueprint (+0.45) = SIGNAL, same gate as paid.
		proposal_box.visible = false
		pending_kind = ""
		world.app_name = pending_name
		world.set_blueprint(pending_bp)
		pending_bp = {}
		chat_step = 4
		chat_add("luwa", "That's it — " + world.app_name + ". The blueprint's in the Forge, and I'll walk you through the build from here. First move coming up — you approve it, the Wolf executes it.")
		propose()
		return
	if pending_proposal == "":
		return
	proposal_box.visible = false
	set_pae(3)
	var done := "EXECUTED — " + pending_proposal
	world.forge.set_forge_draft(done)
	chat_add("luwa", "Copy that. Executed into the Forge — it is live on the right. " + pending_proposal)
	world.term_log("EXECUTE — approved proposal landed in the Forge")
	world.forge.learn_remember("execute", pending_proposal)
	pending_proposal = ""

func deny_proposal() -> void:
	proposal_box.visible = false
	if pending_kind == "blueprint":
		# Demo: not quite — the user just says it again, in their own words.
		pending_kind = ""
		pending_proposal = ""
		pending_bp = {}
		set_pae(1)
		chat_add("luwa", "No problem — say it again, in your own words, and I'll hear it fresh.")
		return
	set_pae(1)
	pending_proposal = ""
	propose()

func build_blueprint() -> void:
	var bp := {
		"name": world.app_name if world.app_name != "" else "Untitled App",
		"tagline": "Built for " + (audience if audience != "" else "people who need it") + " — " + (job if job != "" else "one job, done right") + ".",
		"audience": audience,
		"feature": job,
		"idea": idea,
	}
	world.set_blueprint(bp)

# Demo name draft: strip the filler people lead with ("I want an app
# that helps…") and the verbs, take the first two real words, Title Case.
# It is a draft the user confirms or re-says — never a final answer.
const _NAME_FILLER := ["i", "want", "an", "app", "that", "a", "the", "to", "me", "build", "make", "please", "need", "help", "with", "for", "my", "and", "of", "it", "is", "can", "you", "we", "lets", "let's", "hey", "hi", "i'd", "like", "this", "do", "does", "should", "would", "could", "application", "program", "tool", "website", "site"]
const _NAME_VERBS := ["helps", "lets", "makes", "tracks", "manages", "sells", "shows", "gives", "sends", "books", "lists", "keeps", "finds", "does"]

func _derive_name(idea_text: String) -> String:
	var clean := ""
	for i in range(idea_text.length()):
		var ch := idea_text[i]
		if (ch >= "A" and ch <= "Z") or (ch >= "a" and ch <= "z") or ch == " " or ch == "'":
			clean += ch
	var words := clean.split(" ", false)
	var picked: Array[String] = []
	for w in words:
		var lw := w.to_lower()
		if lw in _NAME_FILLER or lw in _NAME_VERBS:
			continue
		picked.append(w.capitalize())
		if picked.size() >= 2:
			break
	if picked.is_empty():
		return "Untitled App"
	return " ".join(picked)

func chat_reply(text: String) -> void:
	var low := text.to_lower()
	if is_demo() and chat_step == 0:
		# Demo: ONE prompt, not four steps. Say what you want to build —
		# that's it. The guide drafts the name + blueprint from that one
		# answer and proposes them; the user confirms or says it again.
		# The 4-step interrogation below is the paid Builder's deep build-out.
		if text.length() < 8:
			chat_add("luwa", "Give me a sentence to work with — say what you want to build, like you'd say it to a friend.")
			return
		idea = text
		pending_name = _derive_name(idea)
		pending_bp = {
			"name": pending_name,
			"tagline": "Built from your idea — " + idea.substr(0, 90) + ("…" if idea.length() > 90 else ""),
			"audience": "",
			"feature": idea.substr(0, 140),
			"idea": idea,
		}
		pending_kind = "blueprint"
		proposal_text.text = "Here's what I'm hearing — we call it \"" + pending_name + "\", " + String(pending_bp["tagline"]).to_lower() + ". Sound right?"
		proposal_box.visible = true
		if yes_btn:
			yes_btn.text = "✓ Yes — that's it, let's build"
		if no_btn:
			no_btn.text = "✕ Not quite — let me say it differently"
		set_pae(1)
		return
	if chat_step == 0:
		if text.length() < 8:
			chat_add("luwa", "Give me a sentence to work with — say it like you would say it to a person. What is the app, in plain words?")
			return
		idea = text
		chat_step = 1
		chat_add("luwa", "Got it — \"" + text.substr(0, 90) + ("…" if text.length() > 90 else "") + "\". Who is it for? Say it like: busy parents, dog owners, my night-market customers.")
		return
	if chat_step == 1:
		audience = text
		chat_step = 2
		chat_add("luwa", "Locked: for " + text + ". Now the one job — what is the single thing it does better than anything else? One job, not ten.")
		return
	if chat_step == 2:
		job = text
		chat_step = 3
		chat_add("luwa", "One job locked: " + text + ". Last one — what should we call it? Type a name, or type “you pick” and I will draft one from the idea.")
		return
	if chat_step == 3:
		if low == "you pick":
			var words := idea.split(" ")
			var pick := ""
			for i in range(mini(2, words.size())):
				pick += words[i] + " "
			pick = pick.strip_edges()
			var clean := ""
			for i in range(pick.length()):
				var ch := pick[i]
				if (ch >= "A" and ch <= "Z") or (ch >= "a" and ch <= "z") or ch == " ":
					clean += ch
			world.app_name = clean if clean != "" else "Untitled App"
		else:
			world.app_name = text
		chat_step = 4
		build_blueprint()
		world.refresh()
		chat_add("luwa", "Blueprint drafted — " + world.app_name + ". The Forge has it now. I am going to propose the first move — you approve it, the Wolf executes it.")
		propose()
		return
	chat_add("luwa", "Heard. Say more, or tap a skill chip — tarot, music, status, test. When you are ready for the next move, I will propose it.")
	propose()

func _on_input_submitted(_text: String) -> void:
	send_from_input()

func send_from_input() -> void:
	var text := input.text.strip_edges()
	if text == "":
		return
	input.text = ""
	chat_send(text)

func chat_send(text: String) -> void:
	chat_add("me", text)
	var skill := Coherent.detect_skill(text)
	if skill == "trade":
		chat_add("luwa", "Trade is parked — Jax said no trading right now. I am not running a hunt, and I am not pretending to. Talk build, or tap another skill.")
		return
	if skill == "tarot":
		world.skills.do_tarot(text)
		return
	if skill == "music":
		world.skills.do_music()
		return
	if skill == "status":
		chat_add("luwa", "Status — LUWA: see the mesh bar. Coherent: local only, For Luna. Trade: parked. Mint: preview, not on-chain. $LUWO — For Luna")
		return
	if skill == "test":
		world.skills.do_self_test(true)
		return
	if skill == "teach":
		var low2 := text.to_lower()
		var lesson := text
		if low2.begins_with("teach"):
			lesson = text.substr(5)
		elif low2.begins_with("remember this"):
			lesson = text.substr(13)
		elif low2.begins_with("lesson:"):
			lesson = text.substr(7)
		lesson = lesson.trim_prefix(":").strip_edges()
		world.forge.learn_remember("lesson", lesson)
		chat_add("luwa", "Learned and sealed locally. $LUWO — For Luna")
		return
	if skill == "stripe":
		chat_add("luwa", "Checkout is live — Free hatches, Builder $49 once owns the file, Incubator Founder's Seat $199 once. The Builder gate is in the Final Push tab: alumuno.com/hatchit.html#builder")
		return
	if skill == "protect" or skill == "heal":
		chat_add("luwa", "Protector is local only — the grade lives on your machine, not in a cloud. Open the Skills tab and hit Protector to read it live.")
		return
	_ask_luwa(text)

func _on_input_gui_input(event: InputEvent) -> void:
	# Synchronous in tap gesture: deferred focus will not raise mobile keyboard.
	if event is InputEventMouseButton and event.pressed:
		input.grab_focus()
	elif event is InputEventScreenTouch and event.pressed:
		input.grab_focus()

func _ask_luwa(text: String) -> void:
	if _luwa_waiting:
		return
	# Public web visitors have no localhost LUWA: proposal immediately, no 15s+15s wait.
	if OS.has_feature("web"):
		chat_reply(text)
		return
	_luwa_text = text
	_luwa_tried_fallback = false
	_luwa_waiting = true
	chat_add("luwa", "Contacting LUWA…")
	var url := "http://127.0.0.1:8880/api/chat"
	if not Coherent.egress_allowed(url):
		_luwa_waiting = false
		chat_add("luwa", "LUWA is not answering right now — demo reply, labelled as demo. Start the launcher (LUWA + gateway 8880) and I will answer live. Meantime, the in-page path still works.")
		chat_reply(text)
		return
	var body := JSON.stringify({"message": text, "idea": idea, "audience": audience, "job": job, "step": chat_step})
	var err := _luwa_http.request(url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, body)
	if err != OK:
		_luwa_waiting = false
		chat_add("luwa", "LUWA is not answering right now — demo reply, labelled as demo. Start the launcher (LUWA + gateway 8880) and I will answer live. Meantime, the in-page path still works.")
		chat_reply(text)

func _on_luwa_reply(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_luwa_waiting = false
	var live := ""
	if code == 200 and body.size() > 0:
		var d: Variant = JSON.parse_string(body.get_string_from_utf8())
		if typeof(d) == TYPE_DICTIONARY:
			for key in ["luwa", "reply", "response"]:
				if String(d.get(key, "")).strip_edges() != "":
					live = String(d[key]).strip_edges()
					break
	if live != "":
		chat_add("luwa", live)
		chat_reply(_luwa_text)
		return
	if not _luwa_tried_fallback:
		_luwa_tried_fallback = true
		_luwa_waiting = true
		var url2 := "http://127.0.0.1:7878/chat"
		var body2 := JSON.stringify({"message": _luwa_text, "idea": idea, "audience": audience, "job": job, "step": chat_step})
		if _luwa_http.request(url2, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, body2) == OK:
			return
		_luwa_waiting = false
	chat_add("luwa", "LUWA is not answering right now — demo reply, labelled as demo. Start the launcher (LUWA + gateway 8880) and I will answer live. Meantime, the in-page path still works.")
	chat_reply(_luwa_text)

func _on_chip(skill: String) -> void:
	match skill:
		"tarot":
			world.skills.do_tarot("")
		"music":
			world.skills.do_music()
		"status":
			chat_add("luwa", "Status — see the mesh bar. LUWA, Gateway, Oracle, Coherent UI, Ollama, each probed live. Trade: parked. Mint: preview. $LUWO — For Luna")
		"test":
			world.skills.do_self_test(true)
		"protect":
			world.skills.probe_protector()
		"teach":
			chat_add("luwa", "Type the lesson in the Forge teach box — I will seal it locally.")

func get_save_data() -> Dictionary:
	return {"chat_step": chat_step, "idea": idea, "audience": audience, "job": job, "prop_idx": prop_idx}

func load_save_data(d: Dictionary) -> void:
	chat_step = int(d.get("chat_step", 0))
	idea = String(d.get("idea", ""))
	audience = String(d.get("audience", ""))
	job = String(d.get("job", ""))
	prop_idx = int(d.get("prop_idx", 0))

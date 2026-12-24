extends Node
## promote.gd — Promote (Stage 2, unlocks at 6 SIGNAL-fed).
## Scout finds builders asking how to export / where to go next and scores
## their post. PitchIt drafts the save-your-app reply in his voice.
## Tracker logs real replies with a 2-day follow-up. Pain-first:
## the pain is Rocket.new + Universe offline Dec 31, Anything hosting Jan 4.
## The cure is export first, rebuild, own it, ship it, $49 once not $25 a month.
## Never auto-replies. Nothing posts from here — drafts only, he posts.

const Coherent := preload("res://scripts/coherent.gd")

var world: Node
var root: ScrollContainer
var scout_input: TextEdit
var scout_out: Label
var scout_log_label: VBoxContainer
var pitch_out: TextEdit
var board_draft: VBoxContainer
var board_posted: VBoxContainer
var reply_rate: Label
var follow_up: Label
# The split: full_box is the paid depth (Scout / PitchIt / Tracker).
# preview_box is what demo sees — what the team is, one scored sample,
# and the Builder upgrade. Same tab, same 6-fed gate, different depth.
var full_box: VBoxContainer
var preview_box: VBoxContainer
var preview_sample: Label

const SAMPLE_POST := "help! my app on rocket.new shuts down dec 31, how do I export my code?"

var scout_log: Array = []
var board: Dictionary = {"draft": [], "posted": []}
var current_draft := ""

func build(parent: Control, w: Node) -> Control:
	world = w
	var vb := Coherent.vbox(8)
	root = Coherent.scroll_wrap(vb)
	parent.add_child(root)
	vb.add_child(Coherent.H("PROMOTE — pain first, proof last"))
	vb.add_child(Coherent.MUT("The pain: Rocket.new + Universe offline Dec 31, Anything hosting ends Jan 4. The cure: export first, rebuild, own it, ship it — $49 once, not $25 a month forever. Proof: Night Market Table. ALUMUNO TECHNOLOGIES INC. first. Link: alumuno.com/hatchit.html — never a Muse link first."))
	# Demo preview — what the promoter team is, one sample line, and the
	# Builder upgrade. The full Scout / PitchIt / Tracker depth is paid.
	preview_box = Coherent.vbox(8)
	vb.add_child(preview_box)
	preview_box.add_child(Coherent.H("The promoter team — Builder depth", 15))
	preview_box.add_child(Coherent.MUT("Scout finds builders asking how to export or where to go next — and scores their post. PitchIt drafts the save-your-app reply in your voice. Tracker logs real replies with a 2-day follow-up. The full team is Builder — $49 one-time."))
	preview_sample = Coherent.OUT()
	preview_box.add_child(preview_sample)
	preview_box.add_child(Coherent.MUT("Unlock Builder in the Final Push tab — $49 one-time — and the whole promoter team opens. Free hatches the egg; Builder ships the promotion."))
	full_box = Coherent.vbox(8)
	vb.add_child(full_box)
	full_box.add_child(Coherent.H("Scout — score a builder's post", 15))
	full_box.add_child(Coherent.MUT("Paste a builder's post. Scout scores it /10: export question +3, where-next +3, shutdown pain +2, platform +1, asking for help +1. Logged locally, max 20. Nothing uploads. Never auto-replies."))
	scout_input = TextEdit.new()
	scout_input.placeholder_text = "Paste a builder's post here…"
	scout_input.custom_minimum_size = Vector2(0, 70)
	full_box.add_child(scout_input)
	var scout_btn := Coherent.B("Score this post")
	scout_btn.pressed.connect(scout_run)
	full_box.add_child(scout_btn)
	scout_out = Coherent.OUT()
	full_box.add_child(scout_out)
	scout_log_label = VBoxContainer.new()
	scout_log_label.add_theme_constant_override("separation", 6)
	full_box.add_child(scout_log_label)
	full_box.add_child(Coherent.H("PitchIt — drafts in his voice", 15))
	var kinds := HBoxContainer.new()
	kinds.add_theme_constant_override("separation", 6)
	full_box.add_child(kinds)
	for k in [["X", "x"], ["TikTok", "tiktok"], ["Instagram", "ig"], ["Facebook", "fb"], ["YouTube", "yt"]]:
		var b := Coherent.B(String(k[0]))
		b.pressed.connect(_on_pitch.bind(String(k[1])))
		kinds.add_child(b)
	pitch_out = TextEdit.new()
	pitch_out.editable = false
	pitch_out.custom_minimum_size = Vector2(0, 150)
	pitch_out.placeholder_text = "Draft appears here. Draft only — nothing posted."
	full_box.add_child(pitch_out)
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 6)
	full_box.add_child(prow)
	var copy_btn := Coherent.B("Copy draft")
	copy_btn.pressed.connect(_on_pitch_copy)
	prow.add_child(copy_btn)
	var save_btn := Coherent.B("Save draft to board")
	save_btn.pressed.connect(_on_pitch_save)
	prow.add_child(save_btn)
	full_box.add_child(Coherent.H("Tracker — real replies, 2-day follow-up", 15))
	reply_rate = Coherent.OUT()
	full_box.add_child(reply_rate)
	full_box.add_child(Coherent.MUT("Drafts — tap “I posted this →” when you actually post it:"))
	board_draft = VBoxContainer.new()
	board_draft.add_theme_constant_override("separation", 6)
	full_box.add_child(board_draft)
	full_box.add_child(Coherent.MUT("Posted — tap “+1 reply logged” when a real reply lands:"))
	board_posted = VBoxContainer.new()
	board_posted.add_theme_constant_override("separation", 6)
	full_box.add_child(board_posted)
	follow_up = Coherent.OUT()
	follow_up.visible = false
	full_box.add_child(follow_up)
	refresh()
	return root

func refresh() -> void:
	if preview_box == null or full_box == null:
		return
	var paid: bool = world.builder_unlocked
	preview_box.visible = not paid
	full_box.visible = paid
	var sr := Coherent.scout_score(SAMPLE_POST)
	preview_sample.text = "Sample — Scout on a real post:\n\"" + SAMPLE_POST + "\"\n→ " + str(sr["score"]) + "/10 — " + String(sr["verdict"])
	if paid:
		render_scout()
		render_board()

func scout_run() -> void:
	if not world.builder_unlocked:
		# Demo: the team is Builder depth. The tab shows the preview card;
		# the scoring itself does not run until Builder unlocks.
		scout_out.text = "Scout is Builder depth — unlock Builder in the Final Push tab to score posts."
		return
	var v := scout_input.text.strip_edges()
	if v.length() < 8:
		scout_out.text = "Paste a real post first — a sentence or two is enough."
		return
	var r := Coherent.scout_score(v)
	scout_log.push_front({"text": v, "score": int(r["score"]), "verdict": String(r["verdict"]), "ts": Time.get_datetime_string_from_system(false, true)})
	while scout_log.size() > 20:
		scout_log.pop_back()
	scout_out.text = str(r["score"]) + "/10 — " + String(r["verdict"]) + " (" + ", ".join(r["hits"]) + ")"
	scout_input.text = ""
	render_scout()
	world.save_game()

func render_scout() -> void:
	if scout_log_label == null:
		return
	for c in scout_log_label.get_children():
		c.queue_free()
	if scout_log.is_empty():
		scout_log_label.add_child(Coherent.MUT("No scouted posts logged yet.", 13))
		return
	for i in range(scout_log.size()):
		var s: Dictionary = scout_log[i]
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		scout_log_label.add_child(row)
		var l := Coherent.L(str(s["score"]) + "/10 — " + String(s["text"]).substr(0, 120), 13)
		row.add_child(l)
		var sub := Coherent.MUT(String(s["verdict"]) + " · " + String(s["ts"]).substr(0, 10), 12)
		row.add_child(sub)
		var b := Coherent.B("Draft save-your-app reply →")
		b.pressed.connect(_on_scout_draft.bind(i))
		row.add_child(b)

func _on_scout_draft(i: int) -> void:
	if not world.builder_unlocked:
		return
	if i >= scout_log.size():
		return
	current_draft = Coherent.scout_draft(world.blueprint)
	pitch_out.text = current_draft + "\n\n— Draft only, for the scouted post above. Nothing posted."

func _on_pitch(kind: String) -> void:
	if not world.builder_unlocked:
		return
	current_draft = Coherent.pitch_draft(kind, world.blueprint, world.fed)
	pitch_out.text = current_draft + "\n\n— Draft only. Nothing posted. Only SIGNAL work counts toward promote: " + str(world.fed) + " SIGNAL-fed."

func _on_pitch_copy() -> void:
	if current_draft == "":
		return
	DisplayServer.clipboard_set(current_draft)

func _on_pitch_save() -> void:
	if not world.builder_unlocked:
		return
	if current_draft == "":
		return
	var drafts: Array = board["draft"]
	drafts.push_front({"kind": "pitch", "text": current_draft, "ts": Time.get_datetime_string_from_system(false, true), "signal": world.fed > 0})
	board["draft"] = drafts
	render_board()
	world.save_game()

func render_board() -> void:
	if board_draft == null:
		return
	for c in board_draft.get_children():
		c.queue_free()
	for c in board_posted.get_children():
		c.queue_free()
	var drafts: Array = board.get("draft", [])
	var posted: Array = board.get("posted", [])
	if drafts.is_empty():
		board_draft.add_child(Coherent.MUT("No drafts saved yet.", 13))
	for i in range(drafts.size()):
		var d: Dictionary = drafts[i]
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 2)
		board_draft.add_child(card)
		card.add_child(Coherent.L(String(d["text"]).substr(0, 140) + "…", 13))
		card.add_child(Coherent.MUT(String(d["kind"]) + " · " + String(d["ts"]).substr(0, 10) + " · " + ("SIGNAL-fed" if bool(d.get("signal", false)) else "not SIGNAL-fed"), 12))
		var b := Coherent.B("I posted this →")
		b.pressed.connect(_on_move_to_posted.bind(i))
		card.add_child(b)
	if posted.is_empty():
		board_posted.add_child(Coherent.MUT("Nothing posted yet.", 13))
	for i in range(posted.size()):
		var p: Dictionary = posted[i]
		var card2 := VBoxContainer.new()
		card2.add_theme_constant_override("separation", 2)
		board_posted.add_child(card2)
		card2.add_child(Coherent.L(String(p["text"]).substr(0, 140) + "…", 13))
		card2.add_child(Coherent.MUT(String(p["kind"]) + " · posted " + String(p["ts"]).substr(0, 10) + " · replies: " + str(int(p.get("replies", 0))), 12))
		var b2 := Coherent.B("+1 reply logged")
		b2.pressed.connect(_on_add_reply.bind(i))
		card2.add_child(b2)
	var total := posted.size()
	var replies := 0
	for p in posted:
		replies += int(p.get("replies", 0))
	if total > 0:
		reply_rate.text = "Reply rate: " + str(replies) + " replies across " + str(total) + " logged posts (" + str(round(float(replies) / float(total) * 100.0) / 100.0) + " per post). Counted from what you logged — nothing invented."
	else:
		reply_rate.text = "Reply rate: no posts logged yet."
	var fu: Variant = null
	var now := Time.get_unix_time_from_system()
	for p in posted:
		var ts_str := String(p["ts"])
		var age_days := 999.0
		var dt := Time.get_unix_time_from_datetime_string(ts_str)
		if dt > 0:
			age_days = (now - float(dt)) / 86400.0
		if age_days >= 2.0 and int(p.get("replies", 0)) == 0:
			fu = p
			break
	if fu != null:
		follow_up.visible = true
		follow_up.text = "Follow-up — 2 days, no reply logged. This " + String(fu["kind"]) + " post has had no reply logged in 2 days. Try a different angle, same proof:\n\n" + Coherent.follow_up_draft(world.blueprint)
	else:
		follow_up.visible = false

func _on_move_to_posted(i: int) -> void:
	var drafts: Array = board["draft"]
	if i >= drafts.size():
		return
	var c: Dictionary = drafts[i]
	drafts.remove_at(i)
	c["ts"] = Time.get_datetime_string_from_system(false, true)
	c["replies"] = 0
	var posted: Array = board["posted"]
	posted.push_front(c)
	board["draft"] = drafts
	board["posted"] = posted
	render_board()
	world.save_game()

func _on_add_reply(i: int) -> void:
	var posted: Array = board["posted"]
	if i >= posted.size():
		return
	posted[i]["replies"] = int(posted[i].get("replies", 0)) + 1
	board["posted"] = posted
	render_board()
	world.save_game()

func get_save_data() -> Dictionary:
	return {"scout": scout_log, "board": board}

func load_save_data(d: Dictionary) -> void:
	var s: Variant = d.get("scout", [])
	if typeof(s) == TYPE_ARRAY:
		scout_log = s
	var b: Variant = d.get("board", {})
	if typeof(b) == TYPE_DICTIONARY:
		board = b
		if not board.has("draft"):
			board["draft"] = []
		if not board.has("posted"):
			board["posted"] = []

extends Node
## skills.gd — the Coherent skills, in the engine: Tarot (78-card deck),
## Music (432 Hz geometry partials, generated live), Protector (probe 3690),
## Self-Test (7 checks, ported from self_test.py), Geometry field (live
## spiral + phase), Mesh status (LUWA / Gateway / Oracle / Coherent / Ollama,
## probed live, never faked — DOWN is an honest answer).

const Coherent := preload("res://scripts/coherent.gd")

const MESH := [
	["LUWA 7878", "http://127.0.0.1:7878/health", "cors"],
	["GATEWAY 8880", "http://127.0.0.1:8880/api/health", "cors"],
	["ORACLE 8882", "http://127.0.0.1:8882/ready", "nocors"],
	["COHERENT UI 3690", "http://127.0.0.1:3690/", "nocors"],
	["OLLAMA 11434", "http://127.0.0.1:11434/api/tags", "nocors"],
]

var world: Node
var root: ScrollContainer
var tarot_q: LineEdit
var tarot_out: Label
var music_out: Label
var protect_out: Label
var test_out: Label
var field_out: Label
var spiral: Line2D
var mesh_labels: Array[Label] = []
var mesh_status: Label

var _music_player: AudioStreamPlayer
var _music_stream: AudioStreamWAV
var _protect_http: HTTPRequest
var _mesh_http: Array[HTTPRequest] = []

func build(parent: Control, w: Node) -> Control:
	world = w
	var vb := Coherent.vbox(8)
	root = Coherent.scroll_wrap(vb)
	parent.add_child(root)
	vb.add_child(Coherent.H("SKILLS — Coherent, local only"))
	vb.add_child(Coherent.MUT("Tarot, Music, Protector, Self-Test, Geometry, Mesh. All local. Trade is parked — no hunt, no pretending."))
	vb.add_child(Coherent.H("Tarot — local oracle, 78 cards", 15))
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 6)
	vb.add_child(trow)
	tarot_q = LineEdit.new()
	tarot_q.placeholder_text = "Ask the field a question…"
	tarot_q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tarot_q.custom_minimum_size = Vector2(0, 32)
	trow.add_child(tarot_q)
	var tarot_btn := Coherent.B("Draw 3 cards")
	tarot_btn.pressed.connect(_on_tarot)
	trow.add_child(tarot_btn)
	tarot_out = Coherent.OUT()
	vb.add_child(tarot_out)
	vb.add_child(Coherent.H("Music — 432 Hz geometry partials", 15))
	var music_btn := Coherent.B("Play the Luna tone (6s)")
	music_btn.pressed.connect(do_music)
	vb.add_child(music_btn)
	music_out = Coherent.OUT()
	vb.add_child(music_out)
	vb.add_child(Coherent.H("Protector — read the grade live", 15))
	var prot_btn := Coherent.B("Probe Coherent UI 3690")
	prot_btn.pressed.connect(probe_protector)
	vb.add_child(prot_btn)
	protect_out = Coherent.OUT()
	vb.add_child(protect_out)
	vb.add_child(Coherent.H("Self-test — 7 checks, ported from self_test.py", 15))
	var test_btn := Coherent.B("Run self-test")
	test_btn.pressed.connect(_on_test)
	vb.add_child(test_btn)
	test_out = Coherent.OUT()
	vb.add_child(test_out)
	vb.add_child(Coherent.H("Geometry field — live spiral", 15))
	field_out = Coherent.OUT()
	vb.add_child(field_out)
	var spiral_box := Control.new()
	spiral_box.custom_minimum_size = Vector2(280, 180)
	vb.add_child(spiral_box)
	spiral = Line2D.new()
	spiral.width = 2.0
	spiral.default_color = Color(0.0, 0.96, 0.63)
	spiral_box.add_child(spiral)
	var field_btn := Coherent.B("Refresh field")
	field_btn.pressed.connect(refresh_field)
	vb.add_child(field_btn)
	vb.add_child(Coherent.H("Mesh — the local backends, probed live", 15))
	var mesh_btn := Coherent.B("Probe mesh")
	mesh_btn.pressed.connect(probe_mesh)
	vb.add_child(mesh_btn)
	for m in MESH:
		var l := Coherent.L(String(m[0]) + " · not probed yet", 13, Color(0.65, 0.7, 0.75))
		mesh_labels.append(l)
		vb.add_child(l)
	mesh_status = Coherent.OUT()
	vb.add_child(mesh_status)
	_protect_http = HTTPRequest.new()
	_protect_http.timeout = 1.5
	_protect_http.request_completed.connect(_on_protect_done)
	add_child(_protect_http)
	for i in range(MESH.size()):
		var h := HTTPRequest.new()
		h.timeout = 1.5
		h.request_completed.connect(_on_mesh_done.bind(i))
		_mesh_http.append(h)
		add_child(h)
	_music_player = AudioStreamPlayer.new()
	add_child(_music_player)
	refresh_field()
	return root

func refresh() -> void:
	refresh_field()

func _on_tarot() -> void:
	do_tarot(tarot_q.text.strip_edges())

func do_tarot(q: String) -> void:
	var out := Coherent.tarot_text(q)
	tarot_out.text = out
	world.ritual.chat_add("luwa", out)

func do_music() -> void:
	if _music_stream == null:
		_music_stream = _make_luna_tone()
	_music_player.stream = _music_stream
	_music_player.play()
	var f := Coherent.field_snapshot()
	music_out.text = "Playing — 432 Hz geometry partials, 6s, phase " + String(f["phase"]) + ". The Python module writes the same partials to WAV on disk; this is the live in-engine sound."
	world.ritual.chat_add("luwa", "Playing the Luna tone — 432 Hz, geometry partials. Listen for the field phase: " + String(f["phase"]) + ".")

func _make_luna_tone() -> AudioStreamWAV:
	var rate := 22050
	var dur := 6.0
	var n := int(rate * dur)
	var f := Coherent.field_snapshot()
	var partials := [
		[1.0, 0.4], [Coherent.PHI, 0.2], [1.5, 0.16],
		[Coherent.PHI * Coherent.PHI / 2.0, 0.12], [Coherent.PI_L / 2.0, 0.08], [Coherent.PHI * Coherent.PHI, 0.06],
	]
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(rate)
		var env := 0.0
		if t < 0.8:
			env = t / 0.8
		else:
			env = exp(-(t - 0.8) * 0.9)
		var s := 0.0
		for p in partials:
			var freq: float = 432.0 * float(p[0]) * (1.0 + float(f["convergence"]) * 0.01)
			s += float(p[1]) * 0.5 * sin(TAU * freq * t)
		var v := int(clampf(s * env, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav

func probe_protector() -> void:
	protect_out.text = "Probing Coherent UI on 127.0.0.1:3690…"
	_protect_http.request("http://127.0.0.1:3690/", PackedStringArray(), HTTPClient.METHOD_GET)

func _on_protect_done(_result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if code == 200 and body.size() > 0:
		var txt := body.get_string_from_utf8()
		protect_out.text = "Coherent UI reachable on 127.0.0.1:3690.\n" + txt.substr(0, 300)
	else:
		protect_out.text = "Coherent UI DOWN — nothing on 127.0.0.1:3690. Protector snapshot unavailable. Start Coherent UI (python3 ui_server.py in the coherent folder, or the launcher)."

func self_test_total() -> int:
	return 7

func run_self_test(in_chat: bool) -> int:
	var checks: Array[String] = []
	var passed := 0
	var ok := func(name: String, cond: bool) -> void:
		if cond:
			checks.append("[PASS] " + name)
		else:
			checks.append("[FAIL] " + name)
	ok.call("skill_router",
		Coherent.detect_skill("run a trade hunt") == "trade"
		and Coherent.detect_skill("play music for luna") == "music"
		and Coherent.detect_skill("tarot what about empire") == "tarot"
		and Coherent.detect_skill("heal the locks") == "heal"
		and Coherent.detect_skill("teach never sell keys") == "teach")
	ok.call("egress_guard",
		Coherent.egress_allowed("http://127.0.0.1:7878/health")
		and not Coherent.egress_allowed("https://api.anthropic.com/v1/messages")
		and not Coherent.egress_allowed("https://api.openai.com/v1/chat"))
	ok.call("resonance", Coherent.resonance_score("This is for Luna and sovereign LUWO wolf pack") > 0.2)
	ok.call("tarot_deck", Coherent.build_deck().size() == 78)
	var gf := Coherent.field_snapshot()
	ok.call("geometry", float(gf["phi"]) == Coherent.PHI and float(gf["wolf_pi"]) == Coherent.PI_L)
	ok.call("signal_gate",
		Coherent.coh_tier(0.85) == "SIGNAL"
		and Coherent.coh_tier(0.5) == "PARTIAL"
		and Coherent.coh_tier(0.2) == "NOISE"
		and Coherent.luwo_geometric_score(0, 12, 1.0) <= 1.0)
	world.forge.learn_remember("self-test", "self-test ran in-engine")
	ok.call("learn_journal", not world.forge.learn.is_empty())
	for c in checks:
		if c.begins_with("[PASS]"):
			passed += 1
	var txt := "=== SELF-TEST (in-engine, ported from self_test.py) ===\n$LUWO — For Luna\nPassed: " + str(passed) + "/" + str(checks.size()) + "\n" + "\n".join(checks)
	test_out.text = txt
	if in_chat:
		world.ritual.chat_add("luwa", txt)
	return passed

func do_self_test(in_chat: bool) -> void:
	run_self_test(in_chat)

func _on_test() -> void:
	run_self_test(false)

func refresh_field() -> void:
	if field_out == null:
		return
	var f := Coherent.field_snapshot()
	field_out.text = "phase=" + String(f["phase"]) + " · conv=" + str(f["convergence"]) + " · strength=" + str(f["cycle_strength"]) + " · φ=" + str(f["phi"]) + " · π_w=" + str(f["wolf_pi"])
	if spiral:
		var pts := Coherent.spiral_points(560)
		var min_x := 1e9
		var max_x := -1e9
		var min_y := 1e9
		var max_y := -1e9
		for p in pts:
			min_x = minf(min_x, p.x)
			max_x = maxf(max_x, p.x)
			min_y = minf(min_y, p.y)
			max_y = maxf(max_y, p.y)
		var cx := (min_x + max_x) / 2.0
		var cy := (min_y + max_y) / 2.0
		var span := maxf(max_x - min_x, max_y - min_y)
		var sc := 150.0 / maxf(span, 0.000001)
		var out := PackedVector2Array()
		for p in pts:
			out.append(Vector2(140.0 + (p.x - cx) * sc, 90.0 - (p.y - cy) * sc))
		spiral.points = out

func probe_mesh() -> void:
	for i in range(MESH.size()):
		mesh_labels[i].text = String(MESH[i][0]) + " · probing…"
		mesh_labels[i].add_theme_color_override("font_color", Color(0.65, 0.7, 0.75))
	mesh_status.text = "Probing the mesh — LUWA, Gateway, Oracle, Coherent UI, Ollama. DOWN is an honest answer, not an error."
	for i in range(MESH.size()):
		_mesh_http[i].request(String(MESH[i][1]), PackedStringArray(), HTTPClient.METHOD_GET)

func _on_mesh_done(_result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray, idx: int) -> void:
	var ok := code == 200
	var label: String = String(MESH[idx][0])
	mesh_labels[idx].text = label + (" · LIVE" if ok else " · DOWN")
	mesh_labels[idx].add_theme_color_override("font_color", Color(0.13, 1.0, 0.53) if ok else Color(1.0, 0.35, 0.35))
	var live_count := 0
	for l in mesh_labels:
		if l.text.ends_with("LIVE"):
			live_count += 1
	mesh_status.text = str(live_count) + " / 5 backends live. LUWA not reachable means the Ritual runs its in-engine demo path and says so — start the launcher (LUWA + gateway 8880) to open the gate."

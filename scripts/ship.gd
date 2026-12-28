extends Node
## ship.gd — the Final Push (Stage 3, unlocks at 9 SIGNAL-fed + checks passed).
## Export the file, upload it as hatchit.html, verify it live, post the proof.
## The checks are the ones Jax picked: blueprint exists, app named, SIGNAL-fed
## work, self-test 7/7, links point to alumuno.com/hatchit.html, mint labelled
## preview. Checkout is live: Builder $49 once, Incubator Founder's Seat
## $199 once, at alumuno.com/hatchit.html#builder. Live verify is HARD after upload: 8 seconds or it fails
## and clears any stale verified flag.

const Coherent := preload("res://scripts/coherent.gd")

var world: Node
var root: ScrollContainer
var checks_out: Label
var checks_detail: Label
var live_out: Label
var code_input: LineEdit
var code_out: Label
var export_out: Label
var mint_img: TextureRect
var mint_label: Label

var checks_pass := false
var live_verified := false
var _verify_http: HTTPRequest
var _verify_pending := false

func build(parent: Control, w: Node) -> Control:
	world = w
	var vb := Coherent.vbox(8)
	root = Coherent.scroll_wrap(vb)
	parent.add_child(root)
	vb.add_child(Coherent.H("FINAL PUSH — export, upload, verify, prove"))
	vb.add_child(Coherent.MUT("Export the file, upload it as hatchit.html, verify it live, post the proof. Builder is $49 once and Incubator Founder's Seat is $199 once at alumuno.com/hatchit.html#builder — checkout live, no subscription ever."))
	vb.add_child(Coherent.H("The checks — what I run before I say it is done", 15))
	var run_btn := Coherent.B("Run the checks")
	run_btn.pressed.connect(run_checks)
	vb.add_child(run_btn)
	checks_detail = Coherent.OUT()
	vb.add_child(checks_detail)
	checks_out = Coherent.OUT()
	vb.add_child(checks_out)
	vb.add_child(Coherent.H("Verify live — hard check after upload", 15))
	var verify_btn := Coherent.B("Verify live — alumuno.com/hatchit.html")
	verify_btn.pressed.connect(verify_live)
	vb.add_child(verify_btn)
	live_out = Coherent.OUT()
	vb.add_child(live_out)
	vb.add_child(Coherent.H("Builder gate — export is Builder, $49 one-time", 15))
	vb.add_child(Coherent.MUT("Free $0 hatches the egg and walks the build. Exporting the app file is Builder, $49 one-time; the mint is a preview, not on-chain yet. Checkout is live at alumuno.com/hatchit.html#builder — after payment your Builder code is sent to you, then enter it here. Incubator Founder's Seat is $199 once, checkout live."))
	vb.add_child(Coherent.L(Coherent.STRIPE_LANE, 13, Color(0.85, 0.75, 0.35)))
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 6)
	vb.add_child(crow)
	code_input = LineEdit.new()
	code_input.placeholder_text = "Enter your Builder code…"
	code_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	code_input.custom_minimum_size = Vector2(0, 32)
	crow.add_child(code_input)
	var unlock_btn := Coherent.B("Unlock Builder")
	unlock_btn.pressed.connect(unlock_builder)
	crow.add_child(unlock_btn)
	code_out = Coherent.OUT()
	vb.add_child(code_out)
	vb.add_child(Coherent.H("Export — download your app file", 15))
	var exp_btn := Coherent.B("Download my app file (.html)")
	exp_btn.pressed.connect(export_app)
	vb.add_child(exp_btn)
	var folder_btn := Coherent.B("Open the exports folder")
	folder_btn.pressed.connect(_on_open_exports)
	vb.add_child(folder_btn)
	export_out = Coherent.OUT()
	vb.add_child(export_out)
	vb.add_child(Coherent.H("Mint — preview until the real Solana mint", 15))
	mint_img = TextureRect.new()
	mint_img.custom_minimum_size = Vector2(150, 150)
	mint_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mint_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	vb.add_child(mint_img)
	mint_label = Coherent.OUT()
	vb.add_child(mint_label)
	_verify_http = HTTPRequest.new()
	_verify_http.timeout = 8.0
	_verify_http.request_completed.connect(_on_verify_done)
	add_child(_verify_http)
	refresh()
	return root

func refresh() -> void:
	if mint_img == null:
		return
	var d: Dictionary = world.LINES[world.line]
	var tex := load(String(d["tex"])) as Texture2D
	if tex:
		mint_img.texture = tex
	mint_label.text = "HATCHED — " + String(d["name"]) + " · level 1 chibi\nSigned: " + Coherent.SIGNATURE + "\nPREVIEW — the mint in this build is a preview, not on-chain, until the real Solana mint is live. No wallet signing, nothing on-chain yet."
	if code_out:
		code_out.text = "Builder unlocked — export is open." if world.builder_unlocked else "Builder locked — export needs the $49 Builder unlock."
	if live_out:
		live_out.text = "[PASS] Live — alumuno.com/hatchit.html reached. The push is verified." if live_verified else "Not yet verified live — upload, then hit Verify live."

func checks_passed() -> bool:
	return checks_pass

func run_checks() -> bool:
	var lines: Array[String] = []
	var hard := true
	var bp: Dictionary = world.blueprint if world.blueprint != null else {}
	lines.append(("[PASS] " if world.blueprint != null else "[FAIL] ") + "blueprint exists" + (" — " + String(bp.get("name", "")) if world.blueprint != null else " — say the idea in the Ritual first"))
	if world.blueprint == null:
		hard = false
	lines.append(("[PASS] " if world.app_name.length() > 2 else "[FAIL] ") + "app named" + (" — " + world.app_name if world.app_name.length() > 2 else " — name it in the Ritual first"))
	if world.app_name.length() <= 2:
		hard = false
	lines.append(("[PASS] " if world.fed >= 6 else "[FAIL] ") + "SIGNAL-fed work — " + str(world.fed) + " SIGNAL-fed (6 opens Promote, 9 opens the Final Push)")
	if world.fed < 6:
		hard = false
	var passed: int = world.skills.run_self_test(false)
	var total: int = world.skills.self_test_total()
	lines.append(("[PASS] " if passed == total else "[FAIL] ") + "self-test (in-page) — " + str(passed) + "/" + str(total) + " passed")
	if passed != total:
		hard = false
	var links_ok := Coherent.LINK_HATCHIT.find("alumuno.com/hatchit.html") > -1
	lines.append(("[PASS] " if links_ok else "[FAIL] ") + "links point to your site — alumuno.com/hatchit.html must be the link, never a Muse link first")
	if not links_ok:
		hard = false
	lines.append("[LANE] " + Coherent.STRIPE_LANE)
	var mint_ok := mint_label.text.to_lower().find("preview") > -1
	lines.append(("[PASS] " if mint_ok else "[FAIL] ") + "mint labelled preview — the mint is a preview until the real Solana mint")
	if not mint_ok:
		hard = false
	checks_detail.text = "=== CHECKS — what I run before I say it is done ===\n$LUWO — For Luna\n" + "\n".join(lines)
	checks_pass = hard
	checks_out.text = "All hard checks passed — the Final Push is unlocked at 9 SIGNAL-fed." if hard else "Some checks failed — fix them above, then run the checks again."
	world.save_game()
	world.refresh()
	return hard

func verify_live() -> void:
	if _verify_pending:
		return
	_verify_pending = true
	live_out.text = "Checking alumuno.com/hatchit.html…"
	var err := _verify_http.request(Coherent.LINK_HATCHIT, PackedStringArray(), HTTPClient.METHOD_HEAD)
	if err != OK:
		_on_verify_done(ERR_CANT_CONNECT, 0, PackedStringArray(), PackedByteArray())

func _on_verify_done(_result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	_verify_pending = false
	if code >= 200 and code < 400:
		live_verified = true
		live_out.text = "[PASS] Live — alumuno.com/hatchit.html reached. The push is verified."
	else:
		live_verified = false
		live_out.text = "[FAIL] Could not reach alumuno.com/hatchit.html — upload the file as hatchit.html first, then verify again."
	world.save_game()
	world.refresh()

func unlock_builder() -> void:
	var v := code_input.text.strip_edges()
	if v == "":
		code_out.text = "Enter your Builder code."
		return
	if Coherent.code_matches(v):
		world.builder_unlocked = true
		world.save_game()
		code_out.text = "Builder unlocked — export is open."
		world.ritual.chat_add("luwa", "Builder unlocked. Export is open — download your app file whenever you're ready.")
		world.term_log("BUILDER — unlocked by code")
		export_out.text = "Builder unlocked — hit Download my app file."
		world.refresh()
	else:
		code_out.text = "That code doesn't match. Claim Builder at jax@alumuno.com and use the code you're sent."

func export_app() -> void:
	if world.blueprint == null:
		export_out.text = "No blueprint yet — say the idea in the Ritual first, then export."
		world.ritual.chat_add("luwa", "No blueprint to export yet — talk through the Ritual first, then hit Download my app file.")
		return
	if not world.builder_unlocked:
		export_out.text = "Export is Builder — $49 one-time. Free hatches the egg and walks the build; Builder takes the file home. Claim Builder at jax@alumuno.com, then enter your Builder code above."
		world.ritual.chat_add("luwa", "Export is Builder — $49 one-time. Claim it at jax@alumuno.com and enter the code you're sent, then the download opens.")
		world.term_log("EXPORT — blocked: Builder not unlocked")
		return
	var bp: Dictionary = world.blueprint
	var tasks: Array = []
	for i in range(world.TASKS.size()):
		var sc: Dictionary = world.task_score(i) if world.tasks_done[i] else {"tier": "—", "score": "—"}
		tasks.append({"task": String(world.TASKS[i]), "done": bool(world.tasks_done[i]), "tier": String(sc["tier"]), "score": sc["score"]})
	var html := Coherent.export_html(bp, tasks, world.fed)
	var dir_path := OS.get_user_data_dir() + "/exports"
	DirAccess.make_dir_recursive_absolute(dir_path)
	var slug := Coherent.slugify(String(bp.get("name", "my-app")))
	if slug == "":
		slug = "my-app"
	var fname := slug + "-hatchit.html"
	var f := FileAccess.open(dir_path + "/" + fname, FileAccess.WRITE)
	if f == null:
		export_out.text = "Export failed — could not write the file."
		return
	f.store_string(html)
	f.close()
	export_out.text = "Downloaded — " + fname + ". It is yours: open it, share it, upload it as hatchit.html when you are ready.\nSaved to: " + dir_path + "/" + fname
	world.ritual.chat_add("luwa", "Exported — " + fname + ". That file is yours now, not locked in here. Open it anywhere, upload it when you are ready.")
	world.term_log("EXPORT — app file downloaded: " + fname)

func _on_open_exports() -> void:
	var dir_path := OS.get_user_data_dir() + "/exports"
	DirAccess.make_dir_recursive_absolute(dir_path)
	OS.shell_open(dir_path)

func get_save_data() -> Dictionary:
	return {"checks_pass": checks_pass, "live_verified": live_verified}

func load_save_data(d: Dictionary) -> void:
	checks_pass = bool(d.get("checks_pass", false))
	live_verified = bool(d.get("live_verified", false))

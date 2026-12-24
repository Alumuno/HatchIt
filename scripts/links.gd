extends Node
## links.gd — links INSIDE the engine. The game is not a closed box:
## it points out to the kingdom. Every link opens in the browser via OS.shell_open.
## The live Stripe Builder link slot stays EMPTY and marked NOT VERIFIED until
## Jax pastes the verified URLs — no payment URL is hardcoded unverified.
## The TEST checkout slot holds only the one TEST URL verified end-to-end
## Dec 21, 2026 (test mode — no real money moves).

const Coherent := preload("res://scripts/coherent.gd")

var world: Node
var root: ScrollContainer
var live_input: LineEdit
var live_status: Label
var test_status: Label

var stripe_live_url := ""
var stripe_test_cad_url := ""

func build(parent: Control, w: Node) -> Control:
	world = w
	var vb := Coherent.vbox(8)
	root = Coherent.scroll_wrap(vb)
	parent.add_child(root)
	vb.add_child(Coherent.H("LINKS — the engine points out to the kingdom"))
	vb.add_child(Coherent.MUT("Every link opens in your browser. The engine is not a closed box — it points out to alumuno.com, the proof, the plan, and the pay gate."))
	vb.add_child(Coherent.H("The kingdom", 15))
	_add_link(vb, "🏠 alumuno.com — the front door, 15 eggs", Coherent.LINK_HOME)
	_add_link(vb, "🥚 alumuno.com/hatchit.html — HatchIt itself", Coherent.LINK_HATCHIT)
	_add_link(vb, "📋 Business Plan — the IRAP plan, one tap", Coherent.LINK_PLAN)
	_add_link(vb, "🌮 Night Market Table — the proof app, open it and order", Coherent.LINK_NIGHT_MARKET)
	_add_link(vb, "✉️ jax@alumuno.com — claim Builder, ask anything", "mailto:" + Coherent.EMAIL)
	vb.add_child(Coherent.H("Stripe — Builder $49 one-time", 15))
	vb.add_child(Coherent.L(Coherent.STRIPE_LANE, 13, Color(0.85, 0.75, 0.35)))
	vb.add_child(Coherent.H("LIVE payment links — NOT VERIFIED YET", 15))
	vb.add_child(Coherent.MUT("Both Builder links were created in the Dashboard, but the URLs were never pasted here and never verified. Paste each verified URL below — live mode, $49, USD / CAD, one-time — and the slot opens. Nothing here takes real money until the links are verified and the live swap happens."))
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 6)
	vb.add_child(lrow)
	live_input = LineEdit.new()
	live_input.placeholder_text = "Paste the verified LIVE Builder link (USD or CAD)…"
	live_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	live_input.custom_minimum_size = Vector2(0, 32)
	live_input.text = stripe_live_url
	lrow.add_child(live_input)
	var live_btn := Coherent.B("Open link")
	live_btn.pressed.connect(_on_open_live)
	lrow.add_child(live_btn)
	live_status = Coherent.OUT()
	vb.add_child(live_status)
	vb.add_child(Coherent.H("TEST checkout — test mode, no real money", 15))
	vb.add_child(Coherent.MUT("The Dec 21 test checkout proved the flow in TEST mode (CA$73.27 / US$49.00, no real money moved). Paying customers must NOT be sent into a test checkout — this slot is for testing only."))
	_add_link(vb, "🧪 TEST Builder $49 USD — test checkout (no real money)", Coherent.LINK_TEST_BUILDER_USD)
	test_status = Coherent.OUT()
	test_status.text = "TEST Builder CAD link: not recorded — paste it in the Final Push tab if needed. Live links: see above, NOT VERIFIED until pasted."
	vb.add_child(test_status)
	refresh()
	return root

func _add_link(vb: VBoxContainer, label: String, url: String) -> void:
	var b := Coherent.B(label)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.pressed.connect(_on_open.bind(url))
	vb.add_child(b)

func _on_open(url: String) -> void:
	OS.shell_open(url)

func _on_open_live() -> void:
	var u := live_input.text.strip_edges()
	if u == "":
		live_status.text = "No live link pasted yet — paste the verified URL first."
		return
	if not (u.begins_with("https://buy.stripe.com/") or u.begins_with("https://checkout.stripe.com/")):
		live_status.text = "That doesn't look like a Stripe payment link — check the URL and paste the real one."
		return
	stripe_live_url = u
	live_status.text = "Link saved for this session. Opened in the browser — check $49 / currency / one-time / live mode (not test) before anyone pays."
	world.save_game()
	OS.shell_open(u)

func refresh() -> void:
	if live_status == null:
		return
	if stripe_live_url == "":
		live_status.text = "LIVE link slot: EMPTY — not verified yet. Paste the verified URL above."
	else:
		live_status.text = "LIVE link on file (pasted, not yet verified in the build): " + stripe_live_url

func get_save_data() -> Dictionary:
	return {"stripe_live_url": stripe_live_url, "stripe_test_cad_url": stripe_test_cad_url}

func load_save_data(d: Dictionary) -> void:
	stripe_live_url = String(d.get("stripe_live_url", ""))
	stripe_test_cad_url = String(d.get("stripe_test_cad_url", ""))

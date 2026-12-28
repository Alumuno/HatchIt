extends Node
## links.gd — links INSIDE the engine. The game is not a closed box:
## it points out to the kingdom. Every link opens in the browser via OS.shell_open.
## Checkout is live at alumuno.com/hatchit.html#builder — Builder $49 once,
## Incubator Founder's Seat $199 once. No payment URL is hardcoded here.

const Coherent := preload("res://scripts/coherent.gd")

var world: Node
var root: ScrollContainer
var live_input: LineEdit
var live_status: Label

var stripe_live_url := ""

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
	vb.add_child(Coherent.H("Checkout live — Builder $49 / Incubator $199 one-time", 15))
	vb.add_child(Coherent.L(Coherent.STRIPE_LANE, 13, Color(0.85, 0.75, 0.35)))
	vb.add_child(Coherent.H("Live checkout — alumuno.com/hatchit.html#builder", 15))
	vb.add_child(Coherent.MUT("Builder $49 once and Incubator Founder's Seat $199 once, USD or CAD, checkout live at alumuno.com/hatchit.html#builder. Or paste a verified live Builder link below to open it directly."))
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
		live_status.text = "No link pasted — checkout is live at alumuno.com/hatchit.html#builder."
		return
	if not (u.begins_with("https://buy.stripe.com/") or u.begins_with("https://checkout.stripe.com/")):
		live_status.text = "That doesn't look like a Stripe payment link — check the URL and paste the real one."
		return
	stripe_live_url = u
	live_status.text = "Link saved for this session and opened in the browser — Builder $49 one-time, checkout live."
	world.save_game()
	OS.shell_open(u)

func refresh() -> void:
	if live_status == null:
		return
	if stripe_live_url == "":
		live_status.text = "Checkout live at alumuno.com/hatchit.html#builder — Builder $49 / Incubator $199 once."
	else:
		live_status.text = "Live link on file: " + stripe_live_url

func get_save_data() -> Dictionary:
	return {"stripe_live_url": stripe_live_url}

func load_save_data(d: Dictionary) -> void:
	stripe_live_url = String(d.get("stripe_live_url", ""))

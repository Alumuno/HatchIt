extends Node
## guide.gd — the chibi guide. Phase 1, the heart of the single-form design.
## Before the hatch, the egg talks. After the hatch at 9 SIGNAL-fed, the
## chibi comes out and guides the user through the rest: Build → Promote →
## Final Push → export → mint. The character walks them through it, step by step.
## The guide never feeds SIGNAL and never executes anything. It talks. The user acts.

const Coherent := preload("res://scripts/coherent.gd")

var world: Node
var panel: PanelContainer
var portrait: TextureRect
var name_label: Label
var speech: Label
var hint: Label

func build(layer: CanvasLayer, w: Node) -> void:
	world = w
	panel = PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_top = 1.0
	panel.anchor_right = 0.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 16
	panel.offset_top = -316
	panel.offset_right = 336
	panel.offset_bottom = -108
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.06, 0.12, 0.92)
	style.border_color = Color(0.0, 0.9, 1.0, 0.6)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	panel.add_child(vb)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	vb.add_child(top)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(52, 52)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(portrait)
	name_label = Coherent.L("The Egg", 15, Color(0.85, 0.75, 0.35))
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# EXPAND_FILL is load-bearing: without it the HBox gives this label its
	# minimum width (~1px with autowrap), the wrapped column goes ~447px
	# tall, the row stretches full-panel height and speech/hint get pushed
	# out. That was the Dec 23 corner bug in Jax's screenshot.
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(name_label)
	speech = Coherent.L("", 14)
	speech.size_flags_vertical = Control.SIZE_EXPAND_FILL
	speech.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(speech)
	hint = Coherent.MUT("", 12)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(hint)
	refresh()

func _portrait_tex() -> Texture2D:
	# JAWMA in the text window from the beginning (Jax, Dec 27 2026);
	# after the hatch the hatched guide takes the window. One face only.
	if world.stage < 4:
		return load("res://assets/jawma-guide-still.png") as Texture2D
	var d: Dictionary = world.LINES[world.line]
	return load(String(d["tex"])) as Texture2D

func refresh() -> void:
	if panel == null:
		return
	var fed: int = world.fed
	var st: int = world.stage
	# Demo = companion walking with them, no manual voice.
	# Paid = the step-aware instructional lines from phase 2.
	var demo: bool = not world.builder_unlocked
	var tex := _portrait_tex()
	if tex:
		portrait.texture = tex
	if st < 4:
		# The egg is still the one talking — the chibi isn't out yet.
		portrait.modulate = Color(1, 1, 1)
		name_label.text = "🐉 JAWMA — the egg is listening"
		match st:
			0:
				if demo:
					speech.text = "The egg is listening… just say what you want to build, in your own words. I'll walk with you from there."
					hint.text = "Say what you want to build — that's it."
				else:
					speech.text = "The egg is listening… say the idea in the Ritual tab. A tap is 0.10 — real work is what feeds me."
					hint.text = "Feed real work: name the app + draft the blueprint, then work the 12 tasks."
			1:
				if demo:
					speech.text = "Hairline crack — I heard you. We're in this together."
					hint.text = "1 SIGNAL-fed. The shell cracks at 6, full chibi at 9."
				else:
					speech.text = "Hairline crack — it heard you. Keep feeding real work."
					hint.text = "1 SIGNAL-fed. The shell cracks at 6, full chibi at 9."
			2:
				if demo:
					speech.text = "The shell is giving way. You're doing the real work — keep going, I'm right here."
					hint.text = str(fed) + " SIGNAL-fed. 6 cracks it open, 9 hatches it."
				else:
					speech.text = "The shell is giving way. Name the app, draft the blueprint — both, and every task scores SIGNAL."
					hint.text = str(fed) + " SIGNAL-fed. 6 cracks it open, 9 hatches it."
			3:
				speech.text = "CRACKED OPEN — I can see you now! 9 SIGNAL-fed and I'm all the way out."
				hint.text = "Promote is open at 6. One more push and I hatch."
	else:
		portrait.modulate = Color(1, 1, 1)
		var lname: String = world.LINES[world.line]["name"]
		name_label.text = "🐣 " + lname + " — your guide"
		if world.blueprint == null:
			if demo:
				speech.text = "I'm out! I'm " + lname + ". Tell me what you want to build — say it in your own words and we'll walk through it together."
				hint.text = "Step 1: the idea, in your own words."
			else:
				speech.text = "I'm out! I'm " + lname + ". Now we build — tell me your idea in the Ritual tab, and I'll walk you through it."
				hint.text = "Step 1 of the build: the idea, in plain words."
		elif fed < 6:
			if demo:
				speech.text = "Blueprint's in the Forge. Work the 12 tasks with me — I'll be right here the whole way."
				hint.text = str(fed) + " / 12 SIGNAL-fed · Promote opens at 6."
			else:
				speech.text = "Blueprint's in the Forge. Work the 12 tasks — every SIGNAL-fed task opens the next step. I'll tell you when Promote unlocks."
				hint.text = str(fed) + " / 12 SIGNAL-fed · Promote opens at 6."
		elif fed < 9:
			if demo:
				speech.text = "Promote is open — take a peek at what the promoter team does. The full team is Builder."
				hint.text = str(fed) + " / 12 SIGNAL-fed · Final Push opens at 9 + checks."
			else:
				speech.text = "Promote is open — the Scout finds builders who need saving. Answer their pain first, export first. I'll keep you honest."
				hint.text = str(fed) + " / 12 SIGNAL-fed · Final Push opens at 9 + checks."
		elif not world.checks_passed():
			if demo:
				speech.text = "Final Push is one step away — run the checks with me. I don't let you ship what isn't checked."
				hint.text = str(fed) + " SIGNAL-fed · run the checks to open the Final Push."
			else:
				speech.text = "Final Push is one step away — run the checks in the Final Push tab. I don't let you ship what isn't checked."
				hint.text = str(fed) + " SIGNAL-fed · run the checks to open the Final Push."
		elif not world.builder_unlocked:
			speech.text = "Checks passed. Final Push is open. Export is Builder — $49 one-time. Claim it, enter the code, take the file home."
			hint.text = "Final Push · export + upload + verify live."
		else:
			speech.text = "Builder's unlocked — export is open. Download the file, upload it as hatchit.html, verify it live, post the proof. Let's ship it."
			hint.text = "Final Push · you own the file now."

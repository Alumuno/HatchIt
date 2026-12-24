extends RefCounted
## coherent.gd — the one brain. Shared logic ported verbatim from
## shipit-coherent.html (the HTML Command Center), so the Godot build
## scores, routes, drafts and checks exactly like the page did.
## No Anthropic, no Claude, no cloud. Local only.
## Pure functions + constants + UI helpers. No state lives here.

const PHI := 1.6180339887
const PI_L := 3.14466
const STEP := 1.6

const BUILDER_CODE_HASH := "s9uxpw"
const BUILDER_CODE := "LUNA-WOLF-49"

const LINK_HOME := "https://alumuno.com"
const LINK_HATCHIT := "https://alumuno.com/hatchit.html"
const LINK_PLAN := "https://alumuno.com/business-plan.html"
const LINK_NIGHT_MARKET := "https://muse.ai/s/night-market-table-qxj7dxjxmxexi5xaxq/dTEaUHcqHo2O44RBc6ENjGb4O5ZIdv42lawX0Yquj94"
const LINK_TEST_BUILDER_USD := "https://buy.stripe.com/test_fZu4gs34x4yv0HvcCj3Je04"
const EMAIL := "jax@alumuno.com"

const STRIPE_LANE := "Stripe: TEST only — NOT launch-ready for real money. Free rebuild push: open. Paid launch: locked until live Stripe."
const SIGNATURE := "JAXW01F — Jax Wolf"

const PROPOSALS := [
	"Draft the Specials Card for the Forge — a card that shows today's offer, synced with the idea.",
	"Draft the blueprint's first build step into the Forge workbench, ready to tap as a task.",
	"Draft a PitchIt X post from the blueprint and put it on the content board.",
	"Draft the Validate checklist — 3 checks that prove the idea before you build the whole thing.",
]

const CLOUD_DENY := [
	"api.openai.com", "api.anthropic.com", "generativelanguage.googleapis.com",
	"api.x.ai", "api.groq.com", "api.together.xyz", "api.fireworks.ai",
	"openrouter.ai", "huggingface.co", "api.huggingface.co",
]

# --- Geometry: geometry_bridge.py (PHI, Wolf PI, STEP) ---
static func live_theta() -> float:
	return Time.get_unix_time_from_system() * STEP * 0.01

static func field_snapshot() -> Dictionary:
	var th := live_theta()
	var mod := fmod(th, 2.0 * PI_L)
	var phase := "SEED"
	if mod < PI_L / 2.0:
		phase = "SEED"
	elif mod < PI_L:
		phase = "EXPANSION"
	elif mod < PI_L * 1.5:
		phase = "APEX"
	else:
		phase = "CONTRACTION"
	var conv := absf(sin(th / PHI))
	var strength := absf(cos(th / PHI * 0.5))
	return {
		"theta": th, "phase": phase,
		"convergence": round(conv * 1000.0) / 1000.0,
		"cycle_strength": round(strength * 1000.0) / 1000.0,
		"phi": PHI, "wolf_pi": PI_L, "step": STEP,
	}

static func luwo_xy(theta: float, amp: float) -> Vector2:
	var wob := 1.0 + 0.18 * sin(theta / PHI)
	var r := pow(PHI, theta / PI_L) * wob * 2.0 * amp
	return Vector2(r * cos(theta), r * sin(theta))

static func spiral_points(count: int = 560) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var th0 := 0.35
	var th_max := th0 + 4.5 * 2.0 * PI / PHI
	for i in range(count):
		var t := float(i) / float(count - 1)
		pts.append(luwo_xy(th0 + t * (th_max - th0), 1.0))
	return pts

# --- Coherence SIGNAL gate: luwo-signal-filter.html, verbatim formulas ---
static func luwo_decay(index: int, total: int) -> float:
	return pow(1.0 / PHI, (float(index) / float(total)) * 2.5)

static func luwo_geometric_score(index: int, total: int, ai_score: float) -> float:
	var t := float(index + 1) * STEP
	var osc := absf(sin(t / PHI) / PHI)
	var decay := luwo_decay(index, total)
	return minf(ai_score * 0.75 + osc * decay * 0.25, 1.0)

static func coh_tier(score: float) -> String:
	if score >= 0.72:
		return "SIGNAL"
	if score >= 0.40:
		return "PARTIAL"
	return "NOISE"

# Hole closed Dec 23, 2026: a tap alone used to score +0.30 and a blueprint
# counted twice, so any tap with only a blueprint fed SIGNAL.
# Now: tap +0.10, app named +0.45, blueprint +0.45. Both = 1.00 SIGNAL.
# One present = 0.55 PARTIAL at best. Neither = 0.10 NOISE.
static func coh_evidence(app_name: String, blueprint: Variant) -> Dictionary:
	var why: Array[String] = []
	var score := 0.10
	why.append("tapped task +0.10")
	if app_name.length() > 2:
		score += 0.45
		why.append("app named +0.45")
	else:
		why.append("no app named yet")
	if blueprint != null:
		score += 0.45
		why.append("LUWA blueprint +0.45")
	else:
		why.append("no blueprint yet — say the idea in the Ritual first")
	return {"score": minf(score, 1.0), "why": " · ".join(why)}

static func score_task(index: int, app_name: String, blueprint: Variant) -> Dictionary:
	var ev := coh_evidence(app_name, blueprint)
	var s := luwo_geometric_score(index, 12, float(ev["score"]))
	return {"score": round(s * 100.0) / 100.0, "tier": coh_tier(s), "why": String(ev["why"])}

# --- Skill Router: skill_router.py, ported ---
const ROUTER_PATTERNS := [
	["heal", "\\b(heal|re-?seal|fix locks|harden)\\b"],
	["protect", "\\b(protect|protector|omni|firewall|filevault|sovereign(ty)? status|security)\\b"],
	["trade", "\\b(trade|hunt|pack|wolf|ronin|veyra|btc|eth|xrp|ada|kraken|market|signal)\\b"],
	["music", "\\b(music|song|beat|track|wav|432|compose|partner jam|melody)\\b"],
	["tarot", "\\b(tarot|oracle|reading|cards?|spread)\\b"],
	["teach", "^\\s*teach\\b|\\bremember this\\b|\\blesson\\s*:"],
	["status", "\\b(status|who are you|what can you do|skills?)\\b"],
	["stripe", "\\b(stripe|payment link|checkout|builder \\$49|incubator \\$199)\\b"],
]

static func detect_skill(text: String) -> String:
	var raw := text.strip_edges()
	if raw == "":
		return "chat"
	var low := raw.to_lower()
	if low == "trade" or low == "hunt":
		return "trade"
	if low == "protect" or low == "security":
		return "protect"
	if low == "heal":
		return "heal"
	if low == "status" or low == "help" or low == "?":
		return "status"
	if low.begins_with("music"):
		return "music"
	if low.begins_with("tarot"):
		return "tarot"
	if low.begins_with("teach"):
		return "teach"
	if low.begins_with("chat "):
		return "chat"
	for pair in ROUTER_PATTERNS:
		var re := RegEx.new()
		if re.compile("(?i)" + String(pair[1])) != OK:
			continue
		if re.search(raw) != null:
			return String(pair[0])
	return "chat"

static func resonance_score(text: String) -> float:
	var blob := text.to_lower()
	if blob == "":
		return 0.0
	var kw := ["luna", "luwo", "sovereign", "wolf", "jax", "432", "tarot", "phi", "blood", "protect", "daughter", "smoochy"]
	var hits := 0
	for k in kw:
		if blob.find(k) > -1:
			hits += 1
	return minf(float(hits) / maxf(4.0, float(kw.size()) * 0.25), 1.0)

# --- Egress Guard: egress_guard.py — only localhost, nothing cloud ---
static func egress_allowed(url: String) -> bool:
	var u := url.to_lower()
	if u.begins_with("http://127.0.0.1") or u.begins_with("http://localhost") or u.begins_with("https://127.0.0.1") or u.begins_with("https://localhost"):
		return true
	for host in CLOUD_DENY:
		if u.find(host) > -1:
			return false
	return false

# --- Tarot: tarot_module.py — full 78-card deck ---
const MAJORS := [
	["The Fool", "Beginnings, leap of faith, raw potential"],
	["The Magician", "Will, skill, channeling power into form"],
	["The High Priestess", "Hidden knowledge, intuition, veil"],
	["The Empress", "Creation, abundance, nurture"],
	["The Emperor", "Structure, sovereignty, law"],
	["The Hierophant", "Tradition, teaching, sacred order"],
	["The Lovers", "Choice, union, alignment of values"],
	["The Chariot", "Drive, victory through focus"],
	["Strength", "Courage, soft power, mastery of force"],
	["The Hermit", "Solitude, inner lamp, guidance"],
	["Wheel of Fortune", "Cycles, turning point, fate in motion"],
	["Justice", "Truth, consequence, balance of scales"],
	["The Hanged Man", "Surrender, new angle, pause"],
	["Death", "Transformation, end that feeds beginning"],
	["Temperance", "Alchemy, middle path, blend"],
	["The Devil", "Attachment, shadow contracts, break chains"],
	["The Tower", "Sudden truth, structural collapse, liberation"],
	["The Star", "Hope, healing, clear night vision"],
	["The Moon", "Dream, illusion, lunar navigation"],
	["The Sun", "Clarity, vitality, open success"],
	["Judgement", "Calling, reckoning, rise"],
	["The World", "Completion, integration, empire sealed"],
]
const SUITS := [
	["Wands", "fire", "will, work, ignition"],
	["Cups", "water", "emotion, bond, intuition"],
	["Swords", "air", "mind, conflict, truth-cut"],
	["Pentacles", "earth", "body, money, craft"],
]
const RANKS := [
	["Ace", "seed of the suit"], ["Two", "duality, first step of relation"],
	["Three", "growth, triad, first harvest"], ["Four", "foundation, structure, pause"],
	["Five", "friction, test, instability"], ["Six", "harmony after test, movement"],
	["Seven", "challenge, assessment, skill trial"], ["Eight", "mastery work, acceleration"],
	["Nine", "near completion, intensity"], ["Ten", "culmination, full expression"],
	["Page", "messenger, student, spark"], ["Knight", "pursuit, momentum, quest"],
	["Queen", "embodied mastery, reception"], ["King", "command, sovereignty, outer rule"],
]

static func build_deck() -> Array:
	var deck: Array = []
	for m in MAJORS:
		deck.append({"name": m[0], "arcana": "major", "suit": "", "element": "", "meaning": m[1]})
	for s in SUITS:
		for r in RANKS:
			deck.append({"name": r[0] + " of " + s[0], "arcana": "minor", "suit": s[0], "element": s[1], "meaning": r[1] + "; " + s[2]})
	return deck

static func draw_tarot(question: String, count: int = 3) -> Dictionary:
	var deck := build_deck()
	var seed := hash_code(question + "|" + str(Time.get_unix_time_from_system()))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in range(deck.size() - 1, 0, -1):
		var k := rng.randi_range(0, i)
		var tmp = deck[i]
		deck[i] = deck[k]
		deck[k] = tmp
	var pos := ["Past", "Present", "Path"]
	var cards: Array = []
	for i in range(count):
		var c: Dictionary = deck[i]
		var up := rng.randf() > 0.4
		var meaning: String = c["meaning"] if up else "REVERSED — blocked/inverted: " + String(c["meaning"])
		cards.append({"position": pos[i] if i < pos.size() else "Card " + str(i + 1), "name": c["name"], "upright": up, "meaning": meaning})
	return {"question": question, "cards": cards, "field": field_snapshot()}

static func tarot_text(q: String) -> String:
	var r := draw_tarot(q if q != "" else "the path before you", 3)
	var f: Dictionary = r["field"]
	var out := "=== TAROT — LOCAL ORACLE · GEOMETRY ===\n$LUWO — For Luna\nQ: " + String(r["question"]) + "\nPhase: " + String(f["phase"]) + "  Conv: " + str(f["convergence"]) + "\n\n"
	for c in r["cards"]:
		out += "· " + String(c["position"]) + ": " + String(c["name"]) + " [" + ("UPRIGHT" if bool(c["upright"]) else "REVERSED") + "]\n  " + String(c["meaning"]) + "\n"
	var names: Array[String] = []
	for c in r["cards"]:
		names.append(String(c["name"]))
	out += "\nOn " + String(r["question"]) + ": the field reads " + ", ".join(names) + ". Phase " + String(f["phase"]) + " — hold the center. Do not outsource the choice. $LUWO — For Luna"
	return out

# --- Builder gate: djb2 hash, same as the page ---
static func hash_code(s: String) -> int:
	var h := 5381
	for i in range(s.length()):
		h = ((h << 5) + h + s.unicode_at(i)) & 0x7FFFFFFF
	return h

static func hash_code36(s: String) -> String:
	var h := hash_code(s)
	if h == 0:
		return "0"
	var digits := "0123456789abcdefghijklmnopqrstuvwxyz"
	var out := ""
	while h > 0:
		out = digits[h % 36] + out
		h /= 36
	return out

static func code_matches(input: String) -> bool:
	return hash_code36(input.strip_edges().to_upper()) == BUILDER_CODE_HASH

# --- Scout: score a pasted builder post, never auto-reply ---
static func _scout_hit(low: String, pattern: String) -> bool:
	var re := RegEx.new()
	if re.compile("(?i)" + pattern) != OK:
		return false
	return re.search(low) != null

static func scout_score(t: String) -> Dictionary:
	var low := t.to_lower()
	var score := 0
	var hits: Array[String] = []
	if _scout_hit(low, "export|download|zip|take (my|the) (code|data|app)|get (my|the) (code|data)"):
		score += 3
		hits.append("export question +3")
	if _scout_hit(low, "where (do|to) (i|we) go|what (do|should) (i|we) do (first|next)|where next|what now|alternative|replac"):
		score += 3
		hits.append("where-next +3")
	if _scout_hit(low, "shut ?down|clos|offline|goes (away|offline)|los(e|ing) (my|the|it)|deleted|deadline|dec 31|jan 4"):
		score += 2
		hits.append("shutdown pain +2")
	if _scout_hit(low, "rocket|anything|universe|hopp|buffer"):
		score += 1
		hits.append("shutdown platform +1")
	if _scout_hit(low, "how (do|can|to) (i|we)|help|stuck|scared|worried|panic"):
		score += 1
		hits.append("asking for help +1")
	var verdict := "Low — not a shutdown pain post, skip it."
	if score >= 6:
		verdict = "Worth answering — pain-first reply, export first."
	elif score >= 3:
		verdict = "Maybe — check the pain before you reply."
	return {"score": score, "hits": hits, "verdict": verdict}

static func scout_draft(blueprint: Variant) -> String:
	var nm := "your app"
	if blueprint != null and blueprint is Dictionary and String(blueprint.get("name", "")) != "":
		nm = String(blueprint["name"])
	return "ALUMUNO TECHNOLOGIES INC.\n\nYour app goes offline and you lose it — that is the pain. Export your ZIP first, then rebuild it in HatchIt and own it. $49 once, not $25 a month forever.\n\nProof, not pitch: Night Market Table, a real app you can open and order from.\n\nalumuno.com/hatchit.html\n\n— Draft only. Nothing posted. (" + nm + ")"

# --- PitchIt drafts ---
static func pitch_draft(kind: String, blueprint: Variant, fed: int) -> String:
	var nm := "your app"
	var tag := "Build the app. No code. Ship it."
	var aud := "people who need it"
	if blueprint != null and blueprint is Dictionary:
		if String(blueprint.get("name", "")) != "":
			nm = String(blueprint["name"])
		if String(blueprint.get("tagline", "")) != "":
			tag = String(blueprint["tagline"])
		if String(blueprint.get("audience", "")) != "":
			aud = String(blueprint.get("audience"))
	var head := "ALUMUNO TECHNOLOGIES INC.\nALUMUNO'S SHIPIT — HATCHIT.\nCreated by JAXW01F — Jax Wolf.\n\nBuild the app. No code. Ship it.\n\n"
	var link := LINK_HATCHIT
	match kind:
		"x":
			return head + nm + " — " + tag + "\n\nLUWA turns your idea into a finished build. Your egg hatches as you work.\n\nTry it: " + link + "\n\n$0 / $49 / $199, one-time.\n\nWhat would you build first?"
		"tiktok":
			return "POV: you built your own app with no code.\n\n" + nm + " — " + tag + "\nBuilt for " + aud + ".\n\nALUMUNO TECHNOLOGIES INC. — link in bio: alumuno.com/hatchit.html\n\n$0 / $49 / $199, one-time."
		"ig":
			return nm + " is live. " + tag + "\n\nBuilt with ALUMUNO TECHNOLOGIES INC. — ShipIt · HatchIt. alumuno.com/hatchit.html\n\n$0 free / $49 Builder / $199 Incubator, one-time."
		"fb":
			return head + nm + " is live. " + tag + "\n\nProof, not pitch: Night Market Table — a real app you can open and order from, built from a LUWA blueprint. Pay-at-pickup only.\n\nTry it: " + link + "\n\n$0 / $49 / $199, one-time."
		"yt":
			return head + nm + " — " + tag + "\n\nWatch the egg hatch as you build. LUWA drafts the blueprint, you ship the app, then you promote it and prove it with a first buyer.\n\n" + link
	return pitch_draft("x", blueprint, fed)

static func follow_up_draft(blueprint: Variant) -> String:
	var extra := ""
	if blueprint != null and blueprint is Dictionary and String(blueprint.get("name", "")) != "":
		extra = String(blueprint["name"]) + " was built the same way. "
	return "ALUMUNO TECHNOLOGIES INC.\n\nNot the pitch — the proof. Night Market Table is a real app: open it, order from it, pay at pickup.\n\n" + extra + "What would you build first?\n\nalumuno.com/hatchit.html"

# --- Export: the app file the user owns ---
static func export_html(blueprint: Dictionary, tasks: Array, fed: int) -> String:
	var rows: Array[String] = []
	for t in tasks:
		rows.append("<li>" + String(t["task"]) + " — " + ("done" if bool(t["done"]) else "not done") + " (" + String(t["tier"]) + ")</li>")
	var html := "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n<title>" + String(blueprint.get("name", "Untitled App")) + " — built with ALUMUNO'S SHIPIT — HATCHIT</title>\n</head>\n<body style=\"font-family:system-ui,sans-serif;max-width:680px;margin:40px auto;padding:0 20px;line-height:1.6\">\n<h1>" + String(blueprint.get("name", "Untitled App")) + "</h1>\n<p><b>" + String(blueprint.get("tagline", "")) + "</b></p>\n<p>Audience: " + String(blueprint.get("audience", "—")) + "<br>One job: " + String(blueprint.get("feature", "—")) + "<br>Idea: " + String(blueprint.get("idea", "—")) + "</p>\n<p>Built with ALUMUNO TECHNOLOGIES INC. — ShipIt · HatchIt. Created by JAXW01F — Jax Wolf.<br>SIGNAL-fed tasks: " + str(fed) + " / 12. Exported " + Time.get_date_string_from_system() + ".</p>\n<h2>Build log</h2>\n<ul>\n" + "\n".join(rows) + "\n</ul>\n<h2>Blueprint (JSON)</h2>\n<pre>" + JSON.stringify(blueprint, "\t") + "</pre>\n<p>Your file, your app. Open it anywhere, edit it locally, upload it to your own site.</p>\n</body>\n</html>\n"
	return html

static func slugify(s: String) -> String:
	var out := ""
	for i in range(s.length()):
		var ch := s[i].to_lower()
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			out += ch
		elif out != "" and not out.ends_with("-"):
			out += "-"
	return out.strip_edges().trim_suffix("-")

# --- UI helpers (shared by all modules) ---
static func L(t: String, s: int = 14, c: Color = Color(0.92, 0.92, 0.95)) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", s)
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

static func MUT(t: String, s: int = 13) -> Label:
	return L(t, s, Color(0.65, 0.7, 0.75))

static func B(t: String) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 32)
	return b

static func OUT() -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(0.85, 0.88, 0.9))
	return l

static func H(t: String, s: int = 17) -> Label:
	return L(t, s, Color(0.85, 0.75, 0.35))

static func scroll_wrap(child: Control) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.set_anchors_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.add_child(child)
	return sc

static func vbox(sep: int = 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v

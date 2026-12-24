# HATCHIT — a no-code app builder that plays like a game

**ALUMUNO TECHNOLOGIES INC.** · https://alumuno.com/hatchit.html

HatchIt is a no-code app builder for adults. You start with an egg. You feed it real work — name your app, draft its blueprint — and the egg cracks at 6 SIGNAL-fed tasks and hatches at 9. The hatched chibi, JAWMA (the blue crystal dragon), guides you the rest of the way: Build → Promote → Final Push → export → mint. No code. No subscription. You own the app file you export.

## Play it

- **In your browser:** https://alumuno.github.io/HatchIt/ — the Godot web build, served by GitHub Pages from `/docs`. (The repo owner enables Pages under Settings → Pages → Deploy from a branch → main → /docs.)
- **In Godot 4.8:** clone this repo, open `project.godot` in Godot 4.8, press Play. No accounts, no keys, no network needed — it runs local.

## How it works

1. **Build** — say what you want to build. The guide drafts a name and a blueprint from your one answer; you approve them. A tap alone feeds almost nothing — the work behind it has to be there.
2. **Promote** — unlocks at 6 SIGNAL-fed. Scout finds builders asking how to export; PitchIt drafts the save-your-app reply; Tracker follows up. It never auto-replies and never posts for you.
3. **Final Push** — unlocks at 9 SIGNAL-fed, once the checks pass. Export your app file and take it home.

**Demo vs Builder.** The demo is very, very simple: three characters, you say what you want, the guide walks you through — no instructing. The paid Builder goes deep on the promoter and the builder: the full Scout / PitchIt / Tracker team, the 12-task Forge, the Archive, the Learn journal, and the code layer.

## Pricing — one-time, no subscription

- **Free — $0.** Hatch the egg and walk the build.
- **Builder — $49 one-time.** Export your app file and own it. The real mint is Builder too.
- **Incubator — $199 one-time.** Opens later — the lane isn't open yet.

Free hatches the egg and walks the build. Exporting the app file and the real mint are Builder, $49 one-time.

## What's live, what's preview, what's later

- **LIVE** — The Godot world runs: egg, trio, JAWMA guide, the full Command Center in the engine (Forge, Ritual, Promote, Final Push, Skills, Links). The demo is one box. The egg cracks at 6 SIGNAL-fed and hatches at 9. Export is Builder-gated. Self-test: 115/115 in Godot 4.8 (`scripts/test_phase2.gd`).
- **PREVIEW** — The holographic card mint is a preview in the game, not on-chain. The Solana mint is not live yet.
- **OPENS LATER** — The Incubator lane opens later. It is not something a buyer gets now.
- **STRIPE TEST** — Payments are in Stripe test mode. No real money moves until the live payment links are verified and payouts are confirmed.

## Hackathon notes (for judges)

- Built with Godot 4.8 (open-source MIT engine), GDScript only. Clone and press Play — nothing else to install.
- The whole product is the engine. The HTML build is reference/port source only, not a second version.
- Coherence is the honesty engine: only SIGNAL counts. A tap is +0.10, a named app is +0.45, a drafted blueprint is +0.45. Both present = SIGNAL. One present = PARTIAL at best. Neither = NOISE. Only SIGNAL feeds the egg, and stages re-lock if SIGNAL drops.
- Local only: no accounts, no API keys, no cloud calls. The game talks to nothing unless you run the local stack yourself.
- This repo is a mirror and a door. The home is https://alumuno.com/hatchit.html and the author's Mac.

## Repo layout

- `project.godot` — Godot 4.8 project, main scene `scenes/main.tscn`
- `scripts/` — the whole game: `world.gd`, `guide.gd` (JAWMA), `ritual.gd`, `forge.gd`, `promote.gd`, `ship.gd`, `skills.gd`, `links.gd`, `coherent.gd`, `egg.gd`, `test_phase2.gd` (115/115 harness)
- `assets/` — the creatures and art: wolf, phoenix, dragon, crowned logo, poster, JAWMA still
- `docs/` — the playable web build (Godot Web export, threads off, runs on plain static hosting)
- `export_presets.cfg` — macOS / Web / Linux export presets

© ALUMUNO TECHNOLOGIES INC. — all rights reserved.

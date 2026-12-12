# UI Redesign + MCP Setup — Working Log

**Started:** 2026-12-11
**Branch:** `aesthetic/cassette-futurism`
**Release baseline:** `v1.9.3-class4` (GitHub release published 2026-12-11)
**Status:** Phases 1–4 complete; typography/language sweep and interaction
polish in progress. Changes are uncommitted on `aesthetic/cassette-futurism`.

---

## 1. Mission

Make Nakshatra feel like a designed observatory instrument, not a UI with a cassette
palette and a CRT filter. The 3D hill background is the best part and must stay
untouched. The job is to fix the layer above it: icons, buttons, type, layout,
language access and interactivity.

## 2. User feedback to satisfy

> “why tf is there a cassette here? remove it and use less vector images on the wheel.
> we have comfyui.”

> “the images inside the circle are very bad. also why do we have the choice circle
> over a square? also do think of the text placement, size, formatting throughout the
> game. also the buttons here look very bad and ai like. a bit of curve would be nice
> i think. by cassette futurism it feels like you just took colours and crt like
> effects.”

> “i really love how responsive the background in the wheel scene is so do not touch
> that and try to make other stuff a bit more interactable too throughout the game
> especially the ui.”

> “can the button to switch languages be everywhere?”

## 3. Non-negotiables

- **Do not change the responsive 3D hill / sky / lantern background in the hub.**
  (`Lab.gd` `_build_world`, `_place_camera`, mouse-look/parallax and `SkyHill` stay.)
- Keep the game offline, phone-friendly, keyboard-accessible and Kannada-capable.
- Use ComfyUI for the new hub art; do not replace one set of flat vectors with another.
- Keep the cassette-futurism warmth, but express it through material, depth, type and
  motion — not just scanlines and a palette swap.
- Every scene must expose the English/Kannada switch.
- Log decisions here before large changes.

---

## 4. Current state snapshot

### Relevant files

| Area | File |
|---|---|
| Design tokens / palette / type | `nakshatra/scripts/Design.gd` |
| Shared UI builders | `nakshatra/scripts/UI.gd` |
| Button drawing | `nakshatra/scripts/MechanicalButton.gd` |
| Title screen | `nakshatra/scripts/Boot.gd`, `nakshatra/scripts/CassetteDeck.gd` |
| Hub / wheel | `nakshatra/scripts/Lab.gd`, `nakshatra/scripts/StarWheel.gd` |
| Hub icons | `nakshatra/assets/art/icons/icon_*.png` |
| Icon generator (old) | `tools/make_menu_icons.py` |
| App bar / language button | `UI.app_bar()` in `nakshatra/scripts/UI.gd` |
| Screenshot harness | `nakshatra/tests/deck_capture.gd`, `tools/capture_deck_shots.sh` |

### Problems found

- `CassetteDeck.gd` is drawn entirely as vector shapes and sits above the title.
  User wants it gone.
- Hub medallions are flat vector glyphs (`icon_moon.png` etc.), not illustrations.
- `StarWheel.gd` draws a **rounded square instrument panel** and then a **circle**
  on top of it. The square/circle clash is the specific complaint.
- `MechanicalButton.gd` stamps four screws and a rectangular outline on every button,
  including tiny text links. This is why the UI reads as “AI-like”.
- `Design.BUTTON_RADIUS = 4`; most controls are near-square.
- Typography is partly tokenised (`TYPE_SCALE`) but most call sites pass hard-coded
  sizes (16/17/20/24/26/28/40/56/64). No shared line-height / measure / role system.
- Some screens get the language button through `UI.app_bar()`, but the title, hub,
  seminar and some overlays have their own controls. It is not consistently present.
- Most UI only has hover colour changes; little press travel, focus feedback,
  tooltips or micro-motion.

---

## 5. MCP setup

### Godot Editor MCP

Already installed on this machine:

- Binary: `/home/g1/.local/bin/godot-editor-mcp`
- Package: `godot-editor-mcp v2026.11.4` (uv tool)
- Addon source: `/home/g1/godot/nasa/addons/godot_mcp`
- Existing user service: `godot-mcp.service`
  - HTTP: `127.0.0.1:9090`
  - Bridge: `ws://localhost:9080`
  - Project: `/home/g1/godot/nasa` (this is the other project)
  - Default toolsets: `core,inspection,scene_edit,scripts,runtime,testing`

**Plan for this project**

1. Copy `/home/g1/godot/nasa/addons/godot_mcp` → `nakshatra/addons/godot_mcp`.
2. Enable the plugin in `nakshatra/project.godot`:
   `editor_plugins/enabled=PackedStringArray("res://addons/godot_mcp/plugin.cfg")`.
3. Register the runtime probe autoload:
   `MCPRuntimeProbe="*res://addons/godot_mcp/mcp_runtime_probe.gd"`.
4. Open the project once in the Godot editor so the addon dock connects.
5. Add an OpenCode MCP server for **this project**, separate from the `nasa` service.
   Use a different bridge port to avoid the 9080 clash:

   ```jsonc
   "godot": {
     "type": "local",
     "command": ["/home/g1/.local/bin/godot-editor-mcp"],
     "environment": {
       "GODOT_MCP_PROJECT_DIR": "/home/g1/projects/idt game/nakshatra",
       "GODOT_MCP_GODOT_BIN": "/usr/bin/godot",
       "GODOT_MCP_DEFAULT_TOOLSETS": "core,inspection,scene_edit,scripts,runtime,testing,theme_ui",
       "GODOT_MCP_BRIDGE_URL": "ws://127.0.0.1:9081"
     }
   }
   ```

   Prefer `opencode mcp add godot -- ...` so the CLI writes the correct V2
   `mcp.servers` shape and preserves the rest of the config. The current file still
   uses the older direct-under-`mcp` shape for `searxng`, so edit carefully or let
   the CLI migrate.

**Verify:** `opencode mcp list` shows `godot connected`; `godot_health_check()` /
`godot_get_server_info()` return the project info.

### ComfyUI MCP

ComfyUI is installed locally:

- App: `/home/g1/ComfyUI`
- Python: `/home/g1/ComfyUI/.venv/bin/python`
- Start script: `/home/g1/start-comfyui.sh`
- API: `http://127.0.0.1:8188` (not currently running)
- Models: SDXL base is present; `~/comfyui-mcp/cache` has a partially downloaded
  checkpoint. Check `/home/g1/ComfyUI/models/checkpoints` before generating.

The previous OpenCode logs show a `comfyui` MCP server with **41 tools** connected
successfully. That matches `Comfy-Org/comfy-mcp`, the local MCP server built on
`comfy-cli` (`run_workflow`, `fetch_outputs`, `search_models`, etc.).

**Plan**

1. Start ComfyUI: `bash /home/g1/start-comfyui.sh` (or run the venv command
   directly without opening a browser).
2. Install the MCP server in an isolated uv tool:
   `uv tool install comfy-mcp` or `uvx comfy-mcp` (confirm the exact package name
   from <https://github.com/Comfy-Org/comfy-mcp> before writing config).
3. Add it to OpenCode as `comfyui`.
4. Verify with a small SDXL smoke workflow and one 1024×1024 test image.

**Fallback:** ComfyUI’s HTTP API (`/prompt`, `/history`, `/view`) works without MCP.
Use it if the MCP package is unavailable; the art plan does not depend on the
transport.

### MCP acceptance

- [x] `godot` MCP listed and connected for this project.
- [x] Godot addon dock shows connected; runtime probe autoload present.
- [x] `comfyui` MCP listed and connected.
- [ ] One ComfyUI test image generated through MCP.
- [x] Record exact commands/results in this file.

#### What was actually done (2026-12-11)

- Copied `/home/g1/godot/nasa/addons/godot_mcp` → `nakshatra/addons/godot_mcp`.
- `nakshatra/project.godot`:
  - added autoload `MCPRuntimeProbe="*res://addons/godot_mcp/mcp_runtime_probe.gd"`;
  - added `[editor_plugins] enabled=PackedStringArray("res://addons/godot_mcp/plugin.cfg")`.
- Opened the editor: `GODOT_MCP_BRIDGE_URL=ws://127.0.0.1:9081 godot --editor --path nakshatra`.
- Project config `.opencode/opencode.jsonc` (V2 `mcp.servers` shape) with:
  - `godot`: bridge `ws://127.0.0.1:9081`, project dir `…/idt game/nakshatra`,
    toolsets `core,inspection,scene_edit,scripts,runtime,testing,theme_ui,resources_edit,editor`.
  - `comfyui`: `/home/g1/.local/bin/comfy-mcp`, `COMFY_BIN` inside the
    comfy-mcp venv, `COMFYUI_URL=http://127.0.0.1:8188`.
- Installed ComfyUI MCP: `uv tool install comfy-mcp --with 'comfy-cli>=1.14.0'`
  → `comfy-mcp 0.11.0`, `comfy-cli 1.30.0`.
- Pointed comfy-cli at the existing install: `comfy set-default /home/g1/ComfyUI`.
- Started ComfyUI: `.venv/bin/python main.py --listen 127.0.0.1 --port 8188`.
- `opencode mcp list` → `✓ comfyui connected`, `✓ godot connected`.
- Verified live: Godot bridge `connected: true`, editor `ready`, active scene
  `res://scenes/Boot.tscn`; ComfyUI `server.running: true`, RTX 4060 Laptop,
  SDXL base checkpoint present.

---

## 6. Design direction

### 6.1 Visual language: “Observatory Instrument”

Warm charcoal and brass stay, but the reference is a **well-made 1970s observatory
console / planetarium instrument**:

- materials: brushed dark metal, warm paper labels, amber glass, phosphor only for
  live data;
- depth: real bezels, inset wells, soft ambient shadow, inner highlights;
- shape: **generous radii** on touch controls (10–16 px), circles only where they
  mean something (dials, moons, lenses);
- texture: fine grain, subtle patina, occasional printed-paper panel;
- motion: mechanical press travel, needle/ring movement, hover lift, soft focus glow;
- restraint: scanlines and chromatic aberration dialled down; no CRT “filter” as the
  main idea.

### 6.2 Hub / wheel redesign

Goal: remove the “circle over a square” conflict without touching the 3D background.

Options considered:

1. **Transparent orbit ring over the hill** — delete the square housing from
   `StarWheel.gd`; draw only a thin orbital arc / compass rose and place the seven
   illustrated medallions on it. The hill stays visible inside and outside the ring.
2. **Asymmetric instrument arc** — a 220° arc anchored lower-left, open at the top
   right so the moon and observatory stay visible.
3. **Lantern constellation** — the seven icons float as lanterns connected by a thin
   engraved line; selecting one lights the path.

**Chosen first pass:** option 1 + a little of 3. Keep a full circle for the current
7-item structure, but make the housing transparent and remove the square panel.
The circle becomes a **brass orbit line in the world**, not a card. The centre note
gets a soft radial vignette instead of a filled disc. This preserves the responsive
background and fixes the geometry clash with the least risk. If it still reads as a
“wheel widget”, move to option 3 in a second pass.

Hub interaction plan:

- medallions lift and tilt on hover;
- selected medallion rotates a thin pointer / arc to itself;
- drag anywhere on the ring to rotate the selection (snap to 7 positions);
- mouse wheel / left-right arrows move the selection;
- click opens; Enter opens; Space opens;
- centre note cross-fades and reflows;
- completion shows a warm lit ring segment, not a colour swap only;
- subtle parallax on the ring (2–4 px) while the background keeps its current
  responsive motion.

### 6.3 New hub art (ComfyUI)

Generate **7 illustrated medallions** at 1024×1024, downscaled to 256/512 px:

1. Moon — a crescent over a dark ridge, warm rim light, papercut/engraved feel.
2. Stars — Saptarishi / seven stars with a fine engraved constellation line.
3. Scale — Sun and a small planet on an orbit, depth and glow, not a flat icon.
4. Seasons — tilted Earth with a warm terminator and a small Sun.
5. Solar storm — Sun with a curling prominence / CME, amber and rose.
6. Black hole — a dark lensed core with an accretion ring, grainy paper texture.
7. Riddles — a small brass question-mark instrument / lantern with a question glyph,
   still readable at 76 px.

Style prompt direction: *“hand-printed linocut / papercut observatory medallion,
warm charcoal ground, amber and cream inks, fine grain, subtle depth, no text, no
border, centred, circular composition, 1970s planetarium instrument, high contrast,
readable at small size.”*

Consistency: same seed family, same palette, same camera/scale, negative prompt for
text, letters, UI, glossy 3D render, neon, purple, blue sci-fi.

Pipeline:

1. Write a reusable ComfyUI workflow in `tools/comfy_workflows/` (API format).
2. Generate 3 variants per exhibit, contact sheet, pick the best.
3. Crop/key to a circular medallion with a transparent outside.
4. Add a subtle inner shadow / rim in Godot or Pillow, not baked text.
5. Save as WebP/PNG under `nakshatra/assets/art/icons/`.
6. Keep the generator workflow and prompts in `tools/` so it is reproducible.

### 6.4 Buttons

Replace the “four screws on everything” look.

- `Design.BUTTON_RADIUS`: 4 → **12** (primary 14, chips 999/pill).
- Small links and chips: no screws, no square outline; pill or 8 px radius.
- Primary button: soft capsule, inset top highlight, 2 px bottom shadow, press travel
  2 px, hover lift + warm glow.
- Secondary: dark metal with a 1 px brass rim, 10 px radius.
- Focus: 2 px phosphor ring with 2 px offset, visible on keyboard.
- Disabled: desaturate, no shadow, still readable.
- Add hover/press sound hooks where missing.
- `MechanicalButton.gd` should only draw hardware details for large “instrument”
  buttons, controlled by a `chrome` / `hardware` flag. Default = clean curved button.
- Add a tiny press scale (0.985) and release spring, respecting reduced motion.

### 6.5 Typography

Introduce a role-based type system in `Design.gd`:

| Role | Font | Size (desktop / compact) | Notes |
|---|---|---|---|
| Display | Michroma | 56 / 40 | wordmark only |
| H1 | Michroma / Noto Sans Medium | 34 / 26 | screen titles |
| H2 | Noto Sans Medium | 24 / 20 | section titles |
| Body | Noto Sans | 17 / 16 | 1.55 line height |
| Body small | Noto Sans | 15 / 14 | helper copy |
| Caption | Space Mono | 12 / 11 | labels, tracking +1 |
| Micro | Space Mono | 10 / 9 | readouts |
| Numeric | Space Mono | 15–22 | data |

Rules:

- Body measure: 48–68 characters; never full-width on desktop.
- Labels: sentence case, not all-caps everywhere; reserve mono caps for instrument
  readouts and section eyebrows.
- One primary action per screen; secondary actions get quieter treatment.
- Increase line spacing in lesson panels and app bars.
- Audit all hard-coded `size` arguments; replace with role helpers
  (`UI.type_heading`, `UI.type_body`, etc.) or constants.
- Check Kannada line height and fallback rendering at every size.

### 6.6 Language switch everywhere

- Add `UI.language_button()` as the single source of truth.
- `UI.app_bar()` already adds one; keep it but style it as a pill with `EN | ಕನ್ನಡ`.
- Add the same control to `Boot`, `Lab`, `Seminar`, `Finale`, and any full-screen
  overlay that does not use `app_bar`.
- Add a persistent fallback chip in a small autoload/CanvasLayer for scenes that
  forget it; hide it when a scene already provides one to avoid duplicates.
- Keyboard: `L` toggles language everywhere (unless a text field has focus).
- Announce the change with a 200 ms cross-fade, not a full scene jump.
- Verify all strings use `G.t()` / `G.tr_ui()`; fix raw English labels found in
  buttons, tooltips and quiz feedback.

### 6.7 Interactivity pass

- Buttons: hover lift, press travel, focus ring, sound, tooltip on icon-only controls.
- Hub: ring drag, hover tilt, selection pointer, keyboard/wheel navigation.
- Cards/plates: hover raise + caption reveal; click to enlarge where it makes sense.
- Sliders: larger grabber, value bubble, keyboard step.
- Overlays: click-outside / Esc close, focus trap, return focus.
- Scene transitions: short fade/slide, no hard cuts.
- Add a “?” shortcut sheet accessible from every app bar.
- Respect `G.reduced_motion` for every new animation.

---

## 7. Implementation order

### Phase 0 — safety and setup

- [x] Publish v1.9.3 release (done).
- [x] Write this worklog (this file).
- [ ] Create a working branch/worktree for the redesign, e.g.
      `aesthetic/observatory-ui`, so `aesthetic/cassette-futurism` stays recoverable.
- [x] Set up Godot MCP for this project.
- [x] Set up ComfyUI MCP; one smoke image still to generate.
- [x] Capture current hub/title/buttons as “before” references.

### Phase 1 — design tokens and buttons

- [x] Update `Design.gd`: radii, shadows, type roles, palette refinements.
- [x] Rewrite `MechanicalButton.gd` default behaviour; add `hardware` mode.
- [x] Update `UI.button`, `ink_button`, `ghost_button`, `link_button`, `app_bar`.
- [x] Verify title, hub, one lab, one modal, one phone layout. (first desktop pass)

### Phase 2 — title

- [x] Remove `CassetteDeck` from `Boot.gd` / delete usage.
- [x] Replace with clean typography over the sky (no hero plate needed first pass).
- [x] Rebalance title stack spacing and button hierarchy.
- [x] Keep language + sound + secondary links.
- [x] Show the language switch in the story/credits modal too.

### Phase 3 — hub art

- [x] Build ComfyUI workflow and generate 7 medallions (2 variants each).
- [x] Pick/retouch, save into `nakshatra/assets/art/icons/`.
- [ ] Remove/retire `tools/make_menu_icons.py` or mark it legacy.

### Phase 4 — hub layout

- [x] Remove square housing from `StarWheel.gd`.
- [x] Rebuild the ring as a transparent orbit line; keep 3D background untouched.
- [x] Implement hover tilt, drag-to-rotate, keyboard/wheel selection.
- [x] Rework centre note typography and hierarchy.
- [x] Capture desktop + portrait.

### Phase 5 — typography and language sweep

- [x] Add role helpers; migrate primary screens and shared widgets.
- [x] Add language button to every full-screen surface.
- [x] Add global `L` shortcut and language pill in `app_bar`.
- [x] Give progress bars, chips, cards and frames the new curved language.
- [x] Audit `G.t()` coverage and Kannada line heights at key screen sizes.

### Phase 6 — interaction polish

- [ ] Button press/hover/focus/sound pass across all scenes.
- [ ] Overlay close/focus behaviour.
- [ ] Shortcut sheet.
- [ ] Reduced-motion pass.

### Phase 7 — verify and ship

- [ ] `bash tools/run_tests.sh`
- [ ] `tools/capture_deck_shots.sh` + review all screenshots.
- [ ] Rebuild web export: `bash tools/build_web.sh`
- [ ] `python3 tools/package_itch.py`
- [ ] Refresh `itch/` screenshots and PPT kit if requested.
- [ ] Tag a new release after approval.

---

## 8. Verification checklist

- [ ] Hub 3D background still responds exactly as before (do not touch camera/hill).
- [ ] No cassette emblem remains on the title.
- [ ] No flat vector glyphs in the hub circle.
- [ ] No square panel behind the circular hub.
- [ ] Buttons have curved corners, no screw dots on links/chips.
- [ ] Type hierarchy is consistent on desktop and phone.
- [ ] Language switch visible on every screen; `L` works everywhere.
- [ ] Keyboard-only path through title → hub → lab → quiz works.
- [ ] Reduced motion disables new motion.
- [ ] Kannada text does not clip or overlap.
- [ ] Web build and itch zip still pass `tools/check_web.py`.
- [ ] All tests pass.

## 9. Rollback

- Current release and tag: `v1.9.3-class4`.
- Keep changes on a new branch; do not rewrite the release tag.
- If the hub redesign fails, revert only `StarWheel.gd` + `Lab.gd` hub block.
- If ComfyUI art is rejected, the old icons remain in git history at
  `nakshatra/assets/art/icons/`.

## 10. Open questions

- Should the title keep any physical object, or be pure typography over the sky?
- Do we want one large illustrated hero plate on the title (ComfyUI), or keep it
  text-first?
- Hub: transparent orbit ring (chosen first pass) vs. lantern constellation.
- How much of the 7-item circle should stay? The 7-item structure is strong; the
  square housing is the problem, not the circle itself.
- Should language switch be a pill in the app bar, or a persistent floating chip?

---

## 11. Session log

### 2026-12-11

- Published GitHub release `v1.9.3-class4` with web build + PPT kit.
- Found GitHub Pages 404: repo is private on a free plan and Pages was never
  enabled. Updated `gh-pages` to the v1.9.3 build, but Pages cannot be enabled
  without making the repo public or upgrading the account.
- Captured 16 current English screenshots for the PPT kit.
- Started UI redesign research: identified cassette title ornament, flat hub icons,
  square-over-circle hub, screw-heavy buttons, ad-hoc type sizes, inconsistent
  language switch.
- Confirmed Godot MCP install and ComfyUI install locations (see §5).

### 2026-12-11 (later) — implementation started

- MCP setup finished and verified (see §5). Both `godot` and `comfyui` connect.
- `Design.gd`: new “Observatory Instrument” token set.
  - Radii: `BUTTON_RADIUS 12`, `BUTTON_RADIUS_LG 16`, `PANEL_RADIUS 12`,
    `CORNER_RADIUS 6`, `PILL_RADIUS 999`, `BEZEL_CORNER 8`.
  - Typography roles: `display/title/h1/h2/h3/body/body_sm/caption/micro/terminal`.
  - Display font switched to Cormorant Garamond; Michroma kept for the wordmark.
  - Added material colours (`METAL_HI`, `METAL_LO`, `BRASS`, `BRASS_DEEP`, `GLOW`).
- `MechanicalButton.gd`: default is now a clean curved button with a top
  highlight and bottom shadow. Screws + inset plate are opt-in (`hardware`).
- `UI.gd`: rebuilt `button`, `ink_button`, `ghost_button`, `link_button`,
  `pill`, `language_button`; added `wordmark()` and `size_role()`; language pill
  is now added by `app_bar` on every screen; `focus_ring` follows the new radius.
- `G.gd`: `L` toggles language globally (skipped while typing).
- `Boot.gd`: cassette emblem removed. Title is now a printed station line, a
  hairline rule with one lit pip, the Michroma wordmark, bilingual subtitle and
  a curved primary button. Language pill wired to `UI.language_button`.
- `StarWheel.gd`: square housing and screws deleted. Draws a transparent brass
  orbit with cardinal ticks, seven engraved segments, a selection needle and a
  soft radial vignette. The 3D hill is untouched.
- `Lab.gd`: hub rebuilt around the transparent orbit.
  - Wider medallions, centre kicker (`EXHIBIT 01 · 5 min`), wrapped title/body,
    no text overlap with medallions.
  - Mouse wheel steps selection; drag around the ring selects the nearest
    exhibit; hover previews in the centre; selection updates the needle.
  - `UI.language_button` in the top bar.
- First desktop captures: `art_raw/shots_redesign/boot.png`, `hub.png`.
- ComfyUI medallion pipeline finished: `tools/gen_hub_medallions.py` (SDXL,
  768², circular feather mask, warm rim, grain, 512 px output). Seven medallions
  generated and installed into `nakshatra/assets/art/icons/`; seasons redrawn
  after the first pass read as a landscape.
- Hub reshoots: `art_raw/shots_redesign/hub_en4.png` (desktop) and
  `hub_phone2.png` (780×1688 portrait). Medallions read clearly at ~70–92 px.
- `Seminar.gd`: language pill in the compact and desktop bars, plus a Language
  row in the presenter overlay.
- `Boot.gd` / `Lab.gd`: Esc and click-outside close overlays; `Lab` tracks and
  clears its presenter menu so it cannot stack.
- Curvature sweep: Briefing buttons and note box, FieldGuide sheet and open
  button, Juice result stamp, hub shelf/poster cards, Moon frame, Seminar frame,
  black-hole clock box, and all progress bars now use the shared radii.
- Added the language switch to the title/story modal.
- Full test suite passing at this point (`bash tools/run_tests.sh`).
- Captured all 13 desktop scenes plus the hub at portrait 780×1688. Reviewed
  each for clipping, overlap and language-pill placement.
- `Lab.gd` hub footer now carries a quiet control hint
  (“DRAG THE RING · SCROLL TO STEP · TAP TO OPEN”) when the festival is not
  unlocked, which also gives the portrait layout a bottom anchor.
- Restored the project settings the Godot editor had dropped while saving
  `project.godot` (`keep_screen_on`, touch emulation, texture filter, MSAA),
  keeping only the MCP autoload/plugin additions.
- Legacy icon generator marked LEGACY; new pipeline remains authoritative.
- Files committed on `aesthetic/cassette-futurism`: redesign `cc2c1bc`, MCP
  addon `9a4a462`. `.opencode/` stays machine-local (ignored).

## Session — classroom pass on the Black Hole Lab

- Rewrote the lab's visible copy for Classes 4–6: "event horizon" → "edge",
  "Rs" → "steps from the edge", "10 Suns" → "black hole weight", and removed
  the Rs formula from the panel. The big clock now reads
  "1 hour on the probe = 1.4 hours on Earth".
- Simplified the challenge prompts, answer options, hints and finish card to
  match the new wording; the learning checks keep the same answers.
- Fixed the RHS rail alignment at 1366×768 and 1920×1200: the scroll area has a
  fixed floor, the lower instrument takes the remaining height, and all four
  answer buttons now fit without an inner scrollbar.
- Moved the depth gauge's marker value to the left of the axis so it no longer
  collides with the tick labels; relabelled the axis "steps".
- Removed the decorative screen-facing rings that read as a vector circle over
  the accretion disk. The probe now rides the disk plane, and its orbit line
  shares that plane, so the scene reads as one 3D object.
- Portrait: aimed the camera lower so the black hole sits fully above the
  bottom control sheet.
- Captures: `bh_kids13_768.png`, `bh_kids13_1200.png`, `bh_kids9_phone.png`,
  `bh_kids13_stage1.png`.

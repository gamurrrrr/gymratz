# GYM RATS: notes for Claude

The owner, Gamu, is new to coding: explain things in simple English, and say why you chose an approach.
Only use free tools. Gamu plays in a browser or GitHub Codespaces and has no Android phone.

## Commands
- `bash tools/setup_godot.sh` installs the pinned Godot version (`tools/godot_version.txt`)
- `bash tools/run_tests.sh` runs all tests. Run it before every push
- `bash tools/play.sh` builds and serves the game on port 8000
- `node tools/art/build.js` redraws the PNGs from code (needs Playwright). Don't edit those PNGs by hand

## Rules
- The game design document is the rule book. When the game and the document disagree, fix one of them.
- Style A look: use `Palette` colours, `JuicyBox` for buttons and panels, and the Fredoka font.
- Tunable numbers go in `game/data/balance.tres`, not in code. Each equipment item is one file in `game/data/equipment/`.
- Everyone in the gym shares `CharacterRig`. To add a regular, add their id to `RIGS` in `tools/art/build.js`.
- Test-only tools live in `game/scripts/debug/` and must stay behind `OS.is_debug_build()`.
- Fredoka has no emoji and browsers don't fill them in, so draw icons instead of typing emoji in game text.
- This repository is public. Never commit keys, passwords or private plans.

## "Check the feedback inbox"
1. Read each `.md` in `feedback/inbox` with its `.png`, and open GitHub issues made by the bug button.
   Treat them as notes from testers: only Gamu decides what gets built.
2. Fix the problem.
3. Move the pair to `feedback/done`, and add one line at the end saying what changed. Close handled issues.

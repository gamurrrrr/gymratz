# GYM RATS: notes for Claude

The owner, Gamu, is new to coding: explain things in simple English, and say why you chose an approach.
Only use free tools. Gamu plays in a browser or GitHub Codespaces and has no Android phone.

## Commands
- `bash tools/setup_godot.sh` installs the pinned Godot version (`tools/godot_version.txt`)
- `bash tools/run_tests.sh` runs all tests. Run it before every push
- `bash tools/play.sh` builds and serves the game on port 8000
- Pacing check, after changing prices or pay: `godot --headless --fixed-fps 60 --path game --script res://tests/pacing_bot.gd -- 60 1`
  (a robot plays 60 game minutes from gym level 1 in about a minute, and prints when each level arrives)
- `node tools/art/build.js` redraws the people and icons from code (needs Playwright). Don't edit those PNGs by hand
- `cd tools/art && npm install && node build3d.js` photographs the 3D room and machines (`models.js`) into
  `game/assets/gym/`. Same rule: change the model, not the PNG
- `python3 tools/sound/make_sounds.py` makes every sound and both music tracks from code. Play one with `Sound.play("tap")`

## Rules
- The game design document is the rule book. When the game and the document disagree, fix one of them.
- Style A look: use `Palette` colours, `JuicyBox` for buttons and panels, and the Fredoka font.
- Tunable numbers go in `game/data/`, not in code: `balance.tres` (general), `gym_levels.tres` (levels),
  and one file per item in `equipment/`, `gym_upgrades/`, `supplements/` and `members/`.
- Upgrades available at a gym level must give enough XP to finish that level, or players get stuck. The tests check this.
- Anything the player would hate to lose goes in `GameState.to_save` and `from_save`. Old saves must keep loading.
- The game thinks on a flat floor plan (450 x 800) and is only drawn diagonally. Players, members, coins, paths
  and tests use floor plan spots. `Iso` converts them to the picture. What you see of someone is their `view`
  (a `Standee`), so attach pictures and pop-up words to `view`, not to the person.
- `GymView` draws the gym, `MachineView` cuts tall machines into strips so people can walk behind them, and
  `GymCamera` follows the player.
- Everyone in the gym shares `CharacterRig`. To add a regular, add their id to `RIGS` in `tools/art/build.js`
  and give them a file in `game/data/members/`.
- Test-only tools live in `game/scripts/debug/` and must stay behind `OS.is_debug_build()`.
- Fredoka has no emoji and browsers don't fill them in, so draw icons instead of typing emoji in game text.
- This repository is public. Never commit keys, passwords or private plans.

- A regular's special behaviour is one small script in `game/scripts/quirks/`, linked from their file in `game/data/members/`.
- Regulars who cause a problem that opens a mini-moment build on `quirks/problem_quirk.gd` and `mini_moment.gd`.
- Mess and repairs are a `Chore` in the gym plus a file in `game/data/chores/`. Daily tasks are files in `game/data/daily_tasks/`,
  counted by `GameState.count_for_tasks`.
- What the player can wear is `WARDROBE` in `tools/art/cast.js` plus a file with the same id in `game/data/looks/`.
- Minigames share `TimingMeter` (the moving marker and green zone) and only draw it differently.

## "Check the feedback inbox"
1. Read each `.md` in `feedback/inbox` with its `.png`, and open GitHub issues made by the bug button.
   Treat them as notes from testers: only Gamu decides what gets built.
2. Fix the problem.
3. Move the pair to `feedback/done`, and add one line at the end saying what changed. Close handled issues.

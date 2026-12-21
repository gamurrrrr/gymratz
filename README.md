# GYM RATS

A cute, funny phone game about running a scruffy little gym called **The Rat Shack**.
Android first. Made with [Godot 4](https://godotengine.org), a free game engine.

## Play the newest version

**In your browser:** https://gamurrrrr.github.io/gymratz/
This updates by itself a few minutes after a change is merged into `main`.

**In a Codespace** (to try changes before they are merged):

1. On the GitHub page, pick the branch you want to try.
2. Press **Code > Codespaces > Create codespace**.
3. Wait for the setup. The first time takes a few minutes.
4. A pop-up says "Play GYM RATS". Press **Open in Browser**.

If you miss the pop-up, open the **Ports** tab and press the globe next to port 8000.
To rebuild after a change, press Ctrl+C in the terminal and run `bash tools/play.sh`.

**Controls:** press and drag anywhere to walk, or use the arrow keys or W A S D.

**Your progress saves by itself** every few seconds, inside your browser. The web link and a
Codespace each keep their own save. To begin again, press the ladybug and then **Start over**.

## Send feedback from inside the game

Press the **ladybug button** (or F1). The game pauses and takes a screenshot.
Tap the picture to point at the problem, type a note, and press **Send**.

- In a **Codespace**, the note is saved in `feedback/inbox`. Then tell Claude: "check the feedback inbox".
- On the **web link**, a GitHub issue opens, already filled in. Press Ctrl+V to add the screenshot, then **Create**.

The ladybug and the cheats only exist in test builds. Real players will never see them.

## What's in each folder

| Folder | What it's for |
|---|---|
| `game/` | The game itself (open this one in Godot) |
| `game/data/` | All the numbers: prices and pay (`equipment/`), gym levels, members, supplements, and general settings (`balance.tres`) |
| `game/scripts/` | The code. Each file starts with a plain-English note |
| `game/assets/` | Pictures and fonts |
| `tools/` | Helpers that build, test and draw things |
| `feedback/` | Notes sent from the game: `inbox` is new, `done` is fixed |

## Copyright

The game, its characters and its art belong to the project owner. All rights reserved.
The Fredoka font is free to use under its own licence, in `game/assets/fonts/Fredoka-OFL.txt`.

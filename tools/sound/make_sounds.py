"""Makes every sound and song in the game from simple waves, so nothing needs a licence.
Run:  python3 tools/sound/make_sounds.py      (needs numpy, and ffmpeg for the music)
"""
import subprocess, tempfile, wave
from pathlib import Path
import numpy as np

RATE = 32000
OUT = Path(__file__).resolve().parents[2] / "game/assets/sounds"
rng = np.random.default_rng(7)  # the same "random" noise every time


def note(name):
    """'A4' becomes 440 (Hz)."""
    steps = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}[name[0]] + name.count("#")
    return 440 * 2 ** (steps / 12 + int(name[-1]) - 4)


def tone(pitch, seconds, fade=8.0, shape="soft", slide=1.0):
    """One plucked note. "slide" bends the pitch: 2 ends an octave higher."""
    t = np.arange(int(RATE * seconds)) / RATE
    freq = pitch * slide ** (t / seconds)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    sound = {"soft": np.sin(phase) + 0.25 * np.sin(2 * phase),
             "bell": np.sin(phase) + 0.5 * np.sin(2.76 * phase) * np.exp(-t * 14) + 0.2 * np.sin(5.4 * phase) * np.exp(-t * 25),
             "wood": np.sin(phase) + 0.4 * np.sin(4 * phase) * np.exp(-t * 40),
             "buzz": np.tanh(2.5 * np.sin(phase))}[shape]
    return sound * np.exp(-t * fade) * np.minimum(1, t * 400) * np.minimum(1, (seconds - t) * 200)


def noise(seconds, fade=30.0, bright=True):
    t = np.arange(int(RATE * seconds)) / RATE
    hiss = rng.uniform(-1, 1, len(t))
    if bright:
        hiss = np.diff(hiss, prepend=0)
    else:
        hiss = np.convolve(hiss, np.ones(24) / 8, "same")
    return hiss * np.exp(-t * fade)


def mix(*parts):
    """Each part is (start in seconds, loudness, sound)."""
    end = max(int(at * RATE) + len(sound) for at, _, sound in parts)
    out = np.zeros(end)
    for at, loud, sound in parts:
        start = int(at * RATE)
        out[start:start + len(sound)] += loud * sound
    return out


def tune(names, gap, **how):
    return mix(*[(i * gap, 1, tone(note(n), 0.4, **how)) for i, n in enumerate(names)])


SOUNDS = {
    "tap": tone(520, 0.07, 45, "wood", 1.3),
    "coin": mix((0, 1, tone(note("B5"), 0.08, 18, "bell")), (0.06, 1, tone(note("E6"), 0.3, 12, "bell"))),
    "pick_up": tone(300, 0.14, 14, "soft", 2.2),
    "rack": mix((0, 1, tone(410, 0.35, 14, "bell")), (0.05, 0.8, tone(560, 0.35, 14, "bell")), (0, 0.6, noise(0.06, 60))),
    "done": tune(["E5", "A5"], 0.08, fade=11, shape="wood"),
    "buy": mix((0, 0.8, noise(0.05, 60)), (0.03, 1, tune(["C5", "E5", "G5", "C6"], 0.06, fade=9, shape="bell"))),
    "level_up": mix((0, 1, tune(["C5", "E5", "G5", "C6", "G5", "C6"], 0.11, fade=6, shape="bell")), (0.55, 0.6, tone(note("E6"), 0.8, 4, "bell")), (0, 0.5, tune(["C4", "G4", "C4"], 0.22, fade=6))),
    "boost": tone(180, 0.45, 4, "buzz", 4.0) * 0.6,
    "squeak": mix((0, 1, tone(1500, 0.08, 10, "soft", 1.5)), (0.1, 1, tone(1700, 0.1, 10, "soft", 1.4))),
    "alert": mix((0, 1, tone(note("A5"), 0.12, 10, "wood")), (0.13, 1, tone(note("A5"), 0.2, 10, "wood"))),
    "hit": mix((0, 1, tone(note("G5"), 0.25, 12, "bell")), (0.05, 0.7, tone(note("D6"), 0.25, 12, "bell"))),
    "miss": tone(220, 0.28, 8, "buzz", 0.55) * 0.6,
    "win": tune(["G4", "C5", "E5", "G5", "C6"], 0.09, fade=6, shape="bell"),
    "lose": tune(["E4", "D#4", "D4", "C#4"], 0.16, fade=6, shape="buzz") * 0.6,
}


def song(beats_per_minute, chords, melody, busy):
    """Loops perfectly: anything ringing past the end is folded back to the start."""
    step = 60 / beats_per_minute / 2  # an eighth note
    length = int(len(chords) * 8 * step * RATE)
    out = np.zeros(length)

    def put(at_step, loud, sound):
        spots = (int(at_step * step * RATE) + np.arange(len(sound))) % length
        np.add.at(out, spots, loud * sound)

    for bar, chord in enumerate(chords):
        root = note(chord[0])
        for beat, bend in [(0, 1), (3, 1), (4, 1.5), (6, 1), (7, 2)]:
            put(bar * 8 + beat, 0.5, tone(root, 0.35, 7, "soft"  if bend < 2 else "wood") if bend == 1 else tone(root * bend, 0.25, 9))
        for beat in (1, 5) if not busy else (1, 3, 5, 7):
            for name in chord[1:]:
                put(bar * 8 + beat, 0.11, tone(note(name), 0.3, 9, "wood"))
        for beat in range(8):
            put(bar * 8 + beat, 0.10 if beat % 2 else 0.05, noise(0.05, 80))
        for beat in (0, 4) if not busy else (0, 2, 4, 6):
            put(bar * 8 + beat, 0.75, tone(120, 0.18, 18, "soft", 0.35))
        for beat in (2, 6):
            put(bar * 8 + beat, 0.22, noise(0.14, 28, False))
    for i, name in enumerate(melody.split()):
        if name != "-":
            put(i, 0.2, tone(note(name), 0.5, 7, "bell"))
    return out


CHILL = [["A2", "G4", "C5", "E5"], ["D2", "F#4", "A4", "C5"], ["G2", "F#4", "B4", "D5"], ["C2", "E4", "G4", "B4"]] * 2
SONGS = {
    "gym": song(100, CHILL, "E5 - G5 - A5 - - G5  F#5 - D5 - - - E5 -  D5 - B4 - D5 - G5 -  E5 - - - - - - - "
                            "A5 - G5 - E5 - - D5  F#5 - A5 - - - F#5 -  G5 - D5 - B4 - D5 -  C5 - E5 - - - - -", False),
    "minigame": song(138, [["A2", "C5", "E5"], ["F2", "A4", "C5"], ["G2", "B4", "D5"], ["E2", "G#4", "B4"]],
                     "A5 - E5 A5 - C6 - B5  A5 - F5 A5 - C6 - -  B5 - G5 B5 - D6 - C6  B5 - G#5 - E5 - - -", True),
}


def save(sound, path, loud):
    sound = np.tanh(sound / np.abs(sound).max() * 1.1) * loud
    with wave.open(str(path), "wb") as file:
        file.setnchannels(1); file.setsampwidth(2); file.setframerate(RATE)
        file.writeframes((sound * 32767).astype("<i2").tobytes())


OUT.mkdir(parents=True, exist_ok=True)
for name, sound in SOUNDS.items():
    save(sound, OUT / f"{name}.wav", 0.7)
for name, sound in SONGS.items():
    with tempfile.TemporaryDirectory() as folder:
        save(sound, Path(folder) / "song.wav", 0.8)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", f"{folder}/song.wav", "-c:a", "libvorbis", "-q:a", "3", "-map_metadata", "-1",
                        "-fflags", "+bitexact", "-flags:a", "+bitexact", OUT / f"{name}.ogg"], check=True)
print("Saved to", OUT)

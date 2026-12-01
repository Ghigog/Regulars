"""Writes the "Regulars" hooks as melody-only MIDI files into docs/music/.

Run: python3 tools/make_motifs.py

One single-track file per moment, phrased to be played over a backing track:
accents, staccato and tenuto, grace notes, a little human looseness in time and
velocity, and repeats that vary. The hook and its versions are described in
docs/AUDIO_GUIDE.md under "The motif".
"""
import os, random, struct

PPQ = 480
OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "music")
random.seed(7)

NOTE = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6,
        "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11}
# How much of its written length a note sounds.
ART = {"s": 0.42, "t": 0.97, "l": 1.04, "": 0.85}


def midi(name):
    return 12 * (int(name[-1]) + 1) + NOTE[name[:-1]]


def vlq(v):
    out = [v & 0x7F]
    v >>= 7
    while v:
        out.append(0x80 | (v & 0x7F))
        v >>= 7
    return bytes(reversed(out))


class Hook:
    def __init__(self, name, bpm, beats=4, swing=True, program=0):
        self.name, self.beats, self.swing, self.program = name, beats, swing, program
        self.tempos = [(0, bpm)]
        self.notes = []   # (start tick, length ticks, note, velocity)

    def at(self, bar, beat):
        whole = int(beat)
        frac = beat - whole
        if self.swing and abs(frac - 0.5) < 1e-6:
            frac = 2 / 3
        return int(round(((bar - 1) * self.beats + whole - 1 + frac) * PPQ))

    def tempo(self, bar, bpm):
        self.tempos.append((self.at(bar, 1), bpm))

    def play(self, bar, phrase):
        """phrase: (beat, length in beats, note, velocity, articulation) tuples.
        A note name starting with '~' is a grace note just before the beat."""
        for beat, length, name, vel, art in phrase:
            start = self.at(bar, beat)
            if name.startswith("~"):
                self.notes.append((start - 45, 40, midi(name[1:]), vel))
                continue
            eb = beat + length
            end = self.at(bar + int((eb - 1) // self.beats), (eb - 1) % self.beats + 1)
            jitter = random.randint(-8, 8) if beat != 1 else random.randint(-3, 3)
            dur = max(40, int((end - start) * ART[art]))
            v = max(20, min(127, vel + random.randint(-4, 4)))
            self.notes.append((max(0, start + jitter), dur, midi(name), v))

    def save(self, filename):
        os.makedirs(OUT, exist_ok=True)
        ev = [(t, 0, b"\xff\x51\x03" + (60_000_000 // bpm).to_bytes(3, "big")) for t, bpm in self.tempos]
        ev.append((0, 0, b"\xff\x58\x04" + bytes([self.beats, 2, 24, 8])))
        ev.append((0, 0, b"\xff\x03" + vlq(len(self.name)) + self.name.encode()))
        ev.append((0, 0, bytes([0xC0, self.program])))
        for t, d, n, v in self.notes:
            ev.append((t, 2, bytes([0x90, n, v])))
            ev.append((t + d, 1, bytes([0x80, n, 0])))
        ev.sort(key=lambda e: (e[0], e[1]))
        data, last = b"", 0
        for t, _, msg in ev:
            data += vlq(t - last) + msg
            last = t
        data += b"\x00\xff\x2f\x00"
        with open(os.path.join(OUT, filename), "wb") as f:
            f.write(b"MThd" + struct.pack(">IHHH", 6, 0, 1, PPQ))
            f.write(b"MTrk" + struct.pack(">I", len(data)) + data)


# The hook: the bell (G G), the name (E D C, the C pushed ahead of the beat), the
# smile (A, the 6th), then the wink: a jump of a tenth to a high C, the same C as
# the stove's ding, so a patty coming off the heat answers the tune.
BELL = [(4, 0.5, "G4", 80, "s"), (4.5, 0.5, "G4", 72, "s")]


def name_cell(top, mid, low, tail, vel=112, grace=None):
    cell = [(1, 1, top, vel, "t"), (2, 0.5, mid, vel - 28, ""), (2.5, 1.5, low, vel - 14, "t"),
            (4, 0.5, tail, vel - 30, "s")]
    if grace:
        cell.insert(0, (1, 0, "~" + grace, vel - 40, ""))
    return cell


# ---------------------------------------------------------------- the hook alone
core = Hook("Regulars hook", 112, program=0)
core.play(1, BELL)
core.play(2, name_cell("E5", "D5", "C5", "A4"))
core.play(3, [(1.5, 0.5, "C6", 108, "s")])
core.save("hook_core.mid")

# ---------------------------------------------------------------- day: swung, cheeky, call and wink
# Over C6 | A7 | Dm7 | G7 | C6 | A7 | Dm7 G7 | C6. Bar 1 is the pickup; bars 2-9 loop.
day = Hook("Day hook (clarinet)", 112, program=71)
day.play(1, BELL)
day.play(2, name_cell("E5", "D5", "C5", "A4"))
day.play(3, [(1.5, 0.5, "C6", 108, "s"), (4, 0.5, "A4", 78, "s"), (4.5, 0.5, "A4", 72, "s")])
day.play(4, name_cell("F5", "E5", "D5", "B4"))                 # the same shape a step up
day.play(5, [(1.5, 0.5, "D6", 110, "s"), (4, 0.5, "G4", 80, "s"), (4.5, 0.5, "G4", 74, "s")])
day.play(6, name_cell("E5", "D5", "C5", "A4", 116, grace="D#5"))  # back home, with a slide in
day.play(7, [(1.5, 0.5, "C6", 110, "s"),                       # wink, then climb to the peak
             (3, 0.5, "C5", 74, ""), (3.5, 0.5, "D5", 80, ""), (4, 0.5, "D#5", 88, ""), (4.5, 0.5, "E5", 94, "l")])
day.play(8, [(1, 1.5, "G5", 120, "t"), (2.5, 0.5, "F5", 90, ""), (3, 0.5, "E5", 86, ""),
             (3.5, 0.5, "D5", 84, ""), (4, 1, "B4", 92, "t")])
day.play(9, [(1, 1.5, "C5", 102, "t"), (2.5, 0.5, "C6", 104, "s")] + BELL)   # the bell loops it
day.save("hook_day.mid")

# ---------------------------------------------------------------- title: straight and skipping
# Dotted rhythms, walking to the café. Over an intro of Fmaj7 G7sus4, then the day's chords.
title = Hook("Title hook (toy piano)", 96, swing=False, program=8)
title.play(1, [(1, 0.5, "C5", 70, ""), (1.5, 0.5, "E5", 76, ""), (2, 0.5, "G5", 82, ""),
               (2.5, 0.5, "A5", 88, ""), (3, 1, "C6", 108, "t"),
               (4, 0.75, "G4", 84, "s"), (4.75, 0.25, "G4", 74, "s")])


def skip(top, mid, low, tail, wink, vel=114):
    return [(1, 0.75, top, vel, "t"), (1.75, 0.25, mid, vel - 30, ""), (2, 1, low, vel - 14, "t"),
            (3, 0.5, tail, vel - 30, "s"), (4, 0.5, wink, vel - 4, "s")]


title.play(2, skip("E5", "D5", "C5", "A4", "C6"))
title.play(3, [(2, 0.25, "C#5", 70, ""), (2.25, 0.25, "D5", 74, ""), (2.5, 0.5, "E5", 82, ""),
               (3, 0.5, "G5", 88, "s"), (4, 0.75, "A4", 84, "s"), (4.75, 0.25, "A4", 74, "s")])
title.play(4, skip("F5", "E5", "D5", "B4", "D6"))
title.play(5, [(2, 0.25, "B4", 70, ""), (2.25, 0.25, "C5", 74, ""), (2.5, 0.5, "D5", 82, ""),
               (3, 0.5, "F5", 88, "s"), (4, 0.75, "G4", 86, "s"), (4.75, 0.25, "G4", 76, "s")])
title.play(6, skip("E5", "D5", "C5", "A4", "C6", 118))
title.play(7, [(2, 0.5, "C5", 76, ""), (2.5, 0.5, "D5", 82, ""), (3, 0.5, "D#5", 88, ""),
               (3.5, 0.5, "E5", 94, ""), (4, 1, "G5", 112, "t")])
title.play(8, [(1, 0.75, "F5", 104, ""), (1.75, 0.25, "E5", 80, ""), (2, 0.75, "D5", 96, ""),
               (2.75, 0.25, "B4", 80, ""), (3, 1, "G5", 116, "t")])
title.play(9, [(1, 2.5, "C6", 122, "t"), (4, 0.75, "G4", 80, "s"), (4.75, 0.25, "G4", 72, "s")])
title.save("hook_title.mid")

# ---------------------------------------------------------------- night: a lullaby waltz
# Over Fmaj7 | Em7 | Dm9 | G7sus4 | Fmaj7 | Em7 A7 | Fm6 | Cmaj9. One bell, not two.
night = Hook("Night hook (music box)", 80, beats=3, swing=False, program=10)
night.play(1, [(3, 1, "G4", 54, "t")])
night.play(2, [(1, 3, "E5", 72, "t")])                          # the major 7th: lamplight
night.play(3, [(1, 2, "D5", 62, "t"), (3, 1, "C5", 58, "t")])
night.play(4, [(1, 2, "A4", 58, "t"), (3, 1, "C6", 40, "s")])   # the wink, sleepy
night.play(5, [(3, 1, "G4", 52, "t")])
night.play(6, [(1, 1.5, "E5", 70, "t"), (2.5, 0.5, "F5", 58, ""), (3, 1, "E5", 62, "t")])
night.play(7, [(1, 2, "D5", 60, "t"), (3, 1, "C5", 56, "t")])
night.play(8, [(1, 2, "Ab4", 64, "t"), (3, 1, "G4", 50, "t")])  # the sigh: tired but content
night.play(9, [(1, 2, "C5", 56, "t"), (3, 1, "C6", 34, "s")])
night.tempo(8, 74)
night.tempo(9, 66)
night.save("hook_night.mid")

# ---------------------------------------------------------------- closed: the hook in C minor
closed = Hook("Closed hook (clarinet)", 70, program=71)
closed.play(1, [(4, 0.5, "G4", 64, "s"), (4.5, 0.5, "G4", 56, "s")])
closed.play(2, [(1, 1, "Eb5", 84, "t"), (2, 0.5, "D5", 64, ""), (2.5, 1.5, "C5", 72, "t"),
                (4, 1, "Ab4", 66, "t")])
closed.play(3, [(1.5, 0.5, "G3", 70, "s"),                      # the wink falls flat
                (2.5, 0.5, "Eb4", 62, "l"), (3, 0.5, "D4", 58, "l"), (3.5, 0.5, "Db4", 54, "l"),
                (4, 1, "C4", 50, "t")])
closed.play(4, [(2.5, 0.5, "C6", 38, "s")])                     # and one tiny wink: we'll be back
closed.save("hook_closed.mid")

print("wrote", sorted(os.listdir(OUT)))

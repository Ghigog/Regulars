"""Writes the "Regulars" motif sketches as MIDI files into docs/music/.

Run: python3 tools/make_motifs.py

One file per moment (title, day, night, closed) plus the stingers, each a type-1
MIDI file with one named track per part and General MIDI instruments, ready to drop
into a DAW. The motif and its versions are described in docs/AUDIO_GUIDE.md under
"The motif". Swung parts are written swung (2:1); straight ones are marked.
"""
import os, struct

PPQ = 480
OUT = os.path.join(os.path.dirname(__file__), "..", "docs", "music")

NOTE = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6,
        "Gb": 6, "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11}


def n(name):
    """'C#5' -> MIDI number (C4 = 60)."""
    pitch, octave = name[:-1], int(name[-1])
    return 12 * (octave + 1) + NOTE[pitch]


def vlq(v):
    out = [v & 0x7F]
    v >>= 7
    while v:
        out.append(0x80 | (v & 0x7F))
        v >>= 7
    return bytes(reversed(out))


class Song:
    def __init__(self, bpm, beats=4, swing=True):
        self.bpm, self.beats, self.swing = bpm, beats, swing
        self.tracks = []   # (name, channel, program, [(tick, dur, note, vel)])

    def track(self, name, channel, program):
        notes = []
        self.tracks.append((name, channel, program, notes))
        return notes

    def at(self, bar, beat):
        """Tick of a bar (from 1) and beat (from 1; .5 is the "and", swung if the song swings)."""
        whole = int(beat)
        frac = beat - whole
        if self.swing and abs(frac - 0.5) < 1e-6:
            frac = 2 / 3
        return int(round(((bar - 1) * self.beats + whole - 1 + frac) * PPQ))

    def put(self, notes, bar, beat, length, names, vel=80, straight_len=False):
        """Adds a note or chord. length is in beats; the end is swung like a start."""
        if isinstance(names, str):
            names = names.split()
        start = self.at(bar, beat)
        end_beat = beat + length
        end_bar = bar + int((end_beat - 1) // self.beats)
        end_beat = (end_beat - 1) % self.beats + 1
        end = self.at(end_bar, end_beat)
        dur = max(30, int((end - start) * 0.92))
        for nm in names:
            notes.append((start, dur, n(nm) if isinstance(nm, str) else nm, vel))

    def save(self, filename):
        os.makedirs(OUT, exist_ok=True)
        chunks = []
        tempo = 60_000_000 // self.bpm
        meta = (b"\x00\xff\x51\x03" + tempo.to_bytes(3, "big")
                + b"\x00\xff\x58\x04" + bytes([self.beats, 2, 24, 8])
                + b"\x00\xff\x59\x02\x00\x00"   # C major
                + b"\x00\xff\x2f\x00")
        chunks.append(meta)
        for name, ch, prog, notes in self.tracks:
            ev = []
            for t, d, note, vel in notes:
                ev.append((t, 1, bytes([0x90 | ch, note, vel])))
                ev.append((t + d, 0, bytes([0x80 | ch, note, 0])))
            ev.sort(key=lambda e: (e[0], e[1]))
            data = b"\x00\xff\x03" + vlq(len(name)) + name.encode()
            data += b"\x00" + bytes([0xC0 | ch, prog])
            last = 0
            for t, _, msg in ev:
                data += vlq(t - last) + msg
                last = t
            data += b"\x00\xff\x2f\x00"
            chunks.append(data)
        with open(os.path.join(OUT, filename), "wb") as f:
            f.write(b"MThd" + struct.pack(">IHHH", 6, 1, len(chunks), PPQ))
            for c in chunks:
                f.write(b"MTrk" + struct.pack(">I", len(c)) + c)


# GM programs and drum notes
CLARINET, MARIMBA, PIANO, BASS, MUTED_TPT, CELESTA, GLOCK, MUSIC_BOX = 71, 12, 0, 32, 59, 8, 9, 10
TROMBONE, ACCORDION = 57, 21
DRUMS = 9
WB_HI, WB_LO, PEDAL_HAT, BRUSH, RIDE = 76, 77, 44, 40, 51

# The A section: (chord, call, answer). A call is the bell cell then the name.
CHORDS = ["C6", "A7", "Dm7", "G7", "C6", "A7", "Dm7 G7", "C6"]
VOICING = {"C6": "E3 G3 A3 C4", "A7": "G3 C#4 E4", "Dm7": "F3 A3 C4", "G7": "F3 B3 D4"}
WALK = [["C2", "E2", "G2", "G#2"], ["A2", "G2", "E2", "C#2"], ["D2", "F2", "A2", "G#2"],
        ["G2", "F2", "D2", "B1"], ["C2", "E2", "G2", "G#2"], ["A2", "G2", "E2", "C#2"],
        ["D2", "F2", "G2", "B1"], ["C2", "G2", "A2", "B2"]]
# The diatonic sixth below each melody note, for the title's second voice.
SIXTH_BELOW = {"E5": "G4", "D5": "F4", "C5": "E4", "A4": "C4", "F5": "A4", "B4": "D4",
               "G4": "B3", "G5": "B4"}


def a_section(s, start, calls, answers, comp, bass, drums, plain=False, second=None):
    """Writes the 8-bar A section from bar `start`. The pickup goes on the bar before."""
    def call(notes, bar, pick, name, vel=88):
        p = pick
        s.put(notes, bar - 1, 4, 0.5, p, vel - 10)
        s.put(notes, bar - 1, 4.5, 0.5, p, vel - 14)
        if second is not None:
            s.put(second, bar - 1, 4, 0.5, SIXTH_BELOW[p], vel - 22)
            s.put(second, bar - 1, 4.5, 0.5, SIXTH_BELOW[p], vel - 26)
        top, mid, low, tail = name
        if plain:   # straight quarters, as a child picks it out
            rhythm = [(1, 1, top), (2, 1, mid), (3, 1, low), (4, 1, tail)]
        else:       # the hook: C anticipated on the "and" of 2
            rhythm = [(1, 1, top), (2, 0.5, mid), (2.5, 1.5, low), (4, 0.75, tail)]
        for beat, ln, nm in rhythm:
            s.put(notes, bar, beat, ln, nm, vel + (8 if beat == 1 else 0))
            if second is not None:
                s.put(second, bar, beat, ln, SIXTH_BELOW[nm], vel - 20)

    if calls is not None:
        call(calls, start, "G4", ("E5", "D5", "C5", "A4"))
        call(calls, start + 2, "A4", ("F5", "E5", "D5", "B4"))
        call(calls, start + 4, "G4", ("E5", "D5", "C5", "A4"))
        # bar 7: landing, straight quarters
        for i, nm in enumerate(("F5", "E5", "D5", "B4")):
            s.put(calls, start + 6, 1 + i, 1, nm, 84)
            if second is not None:
                s.put(second, start + 6, 1 + i, 1, SIXTH_BELOW[nm], 64)
        s.put(calls, start + 7, 1, 3, "C5", 86)
        if second is not None:
            s.put(second, start + 7, 1, 3, "E4", 66)
    if answers is not None:   # the kitchen answers the guest
        for bar, ns in ((1, ["C#5", "D5", "E5"]), (3, ["B4", "C5", "D5"]), (5, ["C#5", "D5", "E5"])):
            for i, nm in enumerate(ns):
                s.put(answers, start + bar, 2.5 + 0.5 * i, 0.5, nm, 74 + 4 * i)
        s.put(answers, start + 5, 4, 1, "G5", 86)          # bar 6 reaches up
        s.put(answers, start + 7, 4, 0.5, "G5", 70)        # bar 8: the bell, which loops
        s.put(answers, start + 7, 4.5, 0.5, "G5", 66)
    for i, chord in enumerate(CHORDS):
        bar = start + i
        parts = chord.split()
        if comp is not None:
            if len(parts) == 1:   # Charleston: beat 1 and the "and" of 2
                s.put(comp, bar, 1, 1.5, VOICING[parts[0]], 58)
                s.put(comp, bar, 2.5, 0.5, VOICING[parts[0]], 52)
            else:
                s.put(comp, bar, 1, 1.5, VOICING[parts[0]], 58)
                s.put(comp, bar, 3, 1.5, VOICING[parts[1]], 58)
        if bass is not None:
            for b, nm in enumerate(WALK[i]):
                s.put(bass, bar, 1 + b, 1, nm, 78 if b == 0 else 68)
        if drums is not None:
            s.put(drums, bar, 4, 0.25, [WB_HI], 70)       # tok-tok: the bell cell's rhythm
            s.put(drums, bar, 4.5, 0.25, [WB_HI], 62)
            for beat in (2, 4):
                s.put(drums, bar, beat, 0.25, [PEDAL_HAT], 50)
            for beat in (1, 2, 2.5, 3, 4, 4.5):
                s.put(drums, bar, beat, 0.25, [BRUSH], 34 if beat % 1 else 42)


# ---------------------------------------------------------------- day (service)
day = Song(112)
cl = day.track("Clarinet - guests' call (lunch layer)", 0, CLARINET)
ma = day.track("Marimba - kitchen's answer (lunch layer)", 1, MARIMBA)
pc = day.track("Piano comp (lunch layer)", 2, PIANO)
ba = day.track("Upright bass (morning layer)", 3, BASS)
dr = day.track("Brushes and woodblock tok-tok (morning layer)", DRUMS, 0)
tp = day.track("Muted trumpet - name riff, 3 against 4 (rush layer)", 4, MUTED_TPT)
tn = day.track("Woodblock clock on G (tension layer)", DRUMS, 0)
# bar 1 is a lead-in (bass, brushes, the pickup); bars 2-9 loop.
for b, nm in enumerate(["C2", "G1", "A1", "B1"]):
    day.put(ba, 1, 1 + b, 1, nm, 70)
day.put(dr, 1, 4, 0.25, [WB_HI], 70)
day.put(dr, 1, 4.5, 0.25, [WB_HI], 62)
a_section(day, 2, cl, ma, pc, ba, dr)
cell = ["E4", "D4", "C4"]
for i in range(8 * 8):   # straight eighths of E D C across eight bars
    bar, eighth = 2 + i // 8, i % 8
    day.put(tp, bar, 1 + eighth / 2, 0.5, cell[i % 3], 72 if i % 3 == 0 else 58)
for bar in range(2, 10):
    for e in range(8):
        day.put(tn, bar, 1 + e / 2, 0.25, [WB_HI], 60 if e % 2 == 0 else 48)
day.save("day_service.mid")

# ---------------------------------------------------------------- title
title = Song(100)
door = title.track("Glockenspiel - the door bell", 0, GLOCK)
toy = title.track("Toy piano (celesta) - plain statement", 1, CELESTA)
up = title.track("Upright piano - answers, then comp", 2, PIANO)
cl2 = title.track("Clarinet - pass 2", 3, CLARINET)
six = title.track("Toy piano - a sixth below, pass 2", 4, CELESTA)
ma2 = title.track("Marimba - answers, pass 2", 5, MARIMBA)
ba2 = title.track("Upright bass", 6, BASS)
dr2 = title.track("Brushes and woodblock", DRUMS, 0)
title.put(door, 1, 4, 0.5, "G5", 80)
title.put(door, 1, 4.5, 0.5, "G5", 72)
# pass 1, bars 3-10: plain quarters; the swing written into the answers is gentle
title.swing = False
a_section(title, 3, toy, up, None, None, None, plain=True)
for i, nm in enumerate(["C2", "A1", "D2", "G1", "C2", "A1", "D2", "C2"]):
    if i >= 2:
        title.put(ba2, 3 + i, 1, 2, nm, 68)
        title.put(ba2, 3 + i, 3, 2, nm, 60)
title.swing = True
# pass 2, bars 11-18: the day version, clarinet with a toy piano a sixth below
a_section(title, 11, cl2, ma2, up, ba2, dr2, second=six)
# bars 19-20: the vamp, then the door again
for bar, chords in ((19, ("C6", "A7")), (20, ("Dm7", "G7"))):
    for half, ch in enumerate(chords):
        title.put(up, bar, 1 + 2 * half, 1.5, VOICING[ch], 56)
        title.put(ba2, bar, 1 + 2 * half, 2, {"C6": "C2", "A7": "A1", "Dm7": "D2", "G7": "G1"}[ch], 70)
    title.put(dr2, bar, 4, 0.25, [WB_HI], 70)
    title.put(dr2, bar, 4.5, 0.25, [WB_HI], 62)
title.put(door, 20, 4, 0.5, "G5", 80)
title.put(door, 20, 4.5, 0.5, "G5", 72)
title.save("title.mid")

# ---------------------------------------------------------------- night (receipt and build)
night = Song(78, beats=3, swing=False)
mel = night.track("Piano - melody", 0, PIANO)
box = night.track("Music box - answers", 1, MUSIC_BOX)
lh = night.track("Piano - left hand waltz", 2, PIANO)
# bars 1-4: solo piano over a low C, room for the receipt's ticks
for bar in range(1, 5):
    night.put(lh, bar, 1, 3, "C2", 50)
    night.put(lh, bar, 2, 2, "E3 B3 D4" if bar % 2 else "G3 B3 E4", 36)
night.put(mel, 4, 3, 1, "G4", 56)   # one soft ring: the door is shut
WALTZ = [("F2", "A3 C4 E4", "Fmaj7"), ("E2", "G3 B3 D4", "Em7"), ("D2", "F3 C4 E4", "Dm9"),
         ("G2", "F3 C4 D4", "G7sus4"), ("F2", "A3 C4 E4", "Fmaj7"), ("E2", "G3 B3 D4", "Em7 > A7"),
         ("F2", "Ab3 C4 D4", "Fm6"), ("C2", "E3 B3 D4", "Cmaj9")]
MELODY = [[(1, 3, "E5")], [(1, 2, "D5"), (3, 1, "C5")], [(1, 3, "A4")], [],
          [(1, 3, "E5")], [(1, 2, "D5"), (3, 1, "C5")], [(1, 3, "Ab4")], [(1, 3, "G4")]]
for i in range(8):
    bar = 5 + i
    root, upper, name = WALTZ[i]
    night.put(lh, bar, 1, 1, root, 58)
    night.put(lh, bar, 2, 1, upper, 40)
    night.put(lh, bar, 3, 1, upper if i != 5 else "G3 C#4 E4", 36)
    for beat, ln, nm in MELODY[i]:
        night.put(mel, bar, beat, ln, nm, 66)
night.put(box, 8, 1, 1, "G5", 60)    # the closing chime as the answer
night.put(box, 8, 2, 1, "E5", 56)
night.put(box, 8, 3, 1, "C5", 52)
night.put(box, 12, 2, 1, "D6", 50)
night.put(box, 12, 3, 1, "C6", 46)
night.save("night_closing_time.mid")

# ---------------------------------------------------------------- closed (game over)
closed = Song(70)
cl3 = closed.track("Clarinet - the motif in C minor", 0, CLARINET)
pn3 = closed.track("Piano", 1, PIANO)
tb3 = closed.track("Trombone - the sigh", 2, TROMBONE)
ba3 = closed.track("Upright bass - the shrug", 3, BASS)
dr3 = closed.track("Woodblock - one ring, nobody comes", DRUMS, 0)
closed.put(cl3, 1, 4, 0.5, "G4", 70)
closed.put(cl3, 1, 4.5, 0.5, "G4", 64)
for beat, ln, nm in [(1, 1, "Eb5"), (2, 0.5, "D5"), (2.5, 1.5, "C5"), (4, 1, "Ab4")]:
    closed.put(cl3, 2, beat, ln, nm, 74)
closed.put(pn3, 2, 1, 4, "C3 Eb3 G3 A3", 46)          # Cm6
closed.put(pn3, 3, 1, 4, "F2 Ab3 C4 D4", 42)          # Fm6
for i, nm in enumerate(("Eb4", "D4", "C4")):          # the slide, played as legato steps
    closed.put(tb3, 3, 1 + 0.5 * i, 0.5 if i < 2 else 2, nm, 64 - 6 * i)
closed.put(ba3, 4, 3, 0.25, "C2", 72)                 # a beat of nothing, then the shrug
closed.put(dr3, 4, 4, 0.25, [WB_LO], 64)
closed.save("closed.mid")

# ---------------------------------------------------------------- stingers (match assets/sfx)
st = Song(112, swing=False)
g = st.track("Stingers, one per two bars", 0, GLOCK)
wb = st.track("Woodblock", DRUMS, 0)
st.put(g, 1, 1, 0.5, "G5", 80); st.put(g, 1, 1.5, 0.5, "G5", 72)       # day: G G, then home
st.put(g, 1, 2, 2, "C5 C6 E6", 84)
for i, nm in enumerate(("E6", "D6", "C6")):                              # perfect: the name, then a lift
    st.put(g, 3, 1 + 0.25 * i, 0.25, nm, 82)
st.put(g, 3, 1.75, 1.5, "G6", 86)
for beat, ln, nm in ((1, 1, "G5"), (2, 1.25, "E5"), (3.25, 0.5, "D5"), (3.75, 2, "C5")):
    st.put(g, 5, beat, ln, nm, 70)                                       # close: the night motif
st.put(wb, 7, 1, 0.25, [WB_HI], 80); st.put(wb, 7, 1.5, 0.5, [WB_LO], 76)  # fail: bonk-bonk
st.put(g, 9, 1, 0.25, "C7", 70); st.put(g, 9, 1.25, 1, "G7", 76)          # coin
st.save("stingers.mid")

print("wrote", sorted(os.listdir(OUT)))

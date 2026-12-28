# Music

All music is composed for this game, written as notes and rendered by code. There are no audio files in
the repository. `src/music/` is a module that does not know the game (our own, shared with Plumbline and
Formic). `MusicBook` (menu, victory, defeat, ending) and `RoomScore` (the five rooms) and `CellarScore` in `src/data/` hold
the compositions, `MusicPlan` says which layers are heard when, `RoomMusic` (`src/game/`) watches the run.

```
MusicBook -> MusicTheme -> MusicRenderer -> MusicStem -> AudioStreamWAV (QOA) -> MusicCache
 (notes)     (layers,       (MusicVoices,    (samples)    one per layer         user://music
              parts)         room, balance)                    |
                                                    MusicDeck (AudioStreamSynchronized)
                                                               |
                          MusicPlan levels ----------> MusicPlayer ---> Music bus
```

What it wants to be: a room after dark in which old toys still work. A music box with worn tines, a felt
piano, plucked and bowed low strings, clockwork. A little uncanny, never cute, no nursery tune, and calm
enough for hours.

| Theme | Where | Key | Bar | Length |
| --- | --- | --- | --- | --- |
| `menu` | menu, pages after a run | A minor, 50 bpm | 4.8 s | 58 s |
| `bedroom` | the box itself | D dorian | 4.1 s | 66 s |
| `kitchen` | plucked, in three | A minor | 2.7 s | 65 s |
| `bathroom` | breath, drops, low strings | E phrygian | 5.1 s | 61 s |
| `attic` | bows, wood | C harmonic minor | 4.7 s | 56 s |
| `garden` | felt and breath | G dorian | 3.9 s | 62 s |
| `ending` | the house at the end | D major | 4.1 s | 66 s |
| `victory`, `defeat` | once, after a run | C | | 11 s, 18 s |

## How it plays

- A room has eight layers over the same chords: `bed`, `voice`, `tune`, `answer`, `clock`, `march`, `strain`, `boss`.
  Building is the first four, a wave grows out of them: the clockwork starts, the march comes in and gets
  fuller up to wave 9, `strain` joins from wave 15 on or when few lives are left, `boss` while a boss or a guest walks.
  A guest knocks three times first and a low string answers (`CardSounds`, `guest_in`).
  Nothing stops and nothing starts anew, the levels move over 3.5 seconds.
- **A phone speaker plays little below 500 Hz.** `voice` is one bowed voice an octave or two over the bed, there
  whenever the bed is. A test holds what a room has above 500 Hz at -30 dB (RMS, 24 dB per octave) or more, while
  building and in every wave. These are measures; no ear has checked the voice, on a phone or elsewhere.
- **It is not there all the time.** `MusicPlan.PLAN` is thirteen stretches of 37 seconds: the tune is heard in
  four of them, far answers in five, and in two there is nothing at all.
- The layers of a theme have different lengths. All of them meet again at the same bar after 21 to 37
  minutes, and a stretch never begins at the same bar.
- When a run ends the room falls silent, the box says how it went, and after eight seconds the menu is heard
  quietly under the results. The last win of the story plays `ending`.
- `Audio.DUCKS` lists the sounds the music steps back for. Pause: the music goes on at 40 percent.
- Fades use real time: game speed and hit-stop change nothing.

## Rendering

The first `play()` starts an own low priority thread that reads the theme from `user://music` or renders it,
two layers at once at most, and then does the rest of the book. Only the theme that is wanted stays in
memory (6.5 MB for a room). On the very first start the menu is silent for a few seconds.

A loop is rendered as a circle: notes and reverb that run over the end go on at the start, so nothing is
faded at the seam. Every stroke rises along half a cosine of 72 frames, so no voice begins with a step.
`MusicRenderer` gives every layer the loudness it asks for (`MusicLayer.loud`).

Without a sound device (headless runs, tests, CI) no theme is given to the player and nothing is rendered.

The cache key holds the whole composition and `MusicCache.VERSION`. **Raise `VERSION` after changing a
voice, the reverb or the mixing.** Damaged files are rendered again.

## Writing music

The notation is explained at the top of `music_part.gd`. Numbers are steps of the scale, so a note outside of
it cannot be written; `chordal()` counts from the chord of the bar. Voices are in `music_voices.gd`.

Write your own tunes. Do not copy or imitate an existing one.

```
tools\music_export.cmd [theme]     out\music: one WAV and one spectrogram per theme, played the way a run
                                  plays it, and the loudness, peak, largest step and seam of every layer
```

## Measured

Version 0.18.0, a room played the way a run plays it (build, waves, boss), 168 seconds each:

| Theme | RMS | Peak | Largest step | Above 900 Hz |
| --- | --- | --- | --- | --- |
| menu | -26.7 dB | -6.9 dB | 0.04 | 1% |
| bedroom | -25.6 dB | -6.2 dB | 0.04 | 0% |
| kitchen | -26.7 dB | -6.6 dB | 0.11 | 3% |
| bathroom | -24.4 dB | -6.2 dB | 0.05 | 1% |
| attic | -25.4 dB | -6.0 dB | 0.05 | 1% |
| garden | -24.5 dB | -3.8 dB | 0.05 | 1% |
| ending | -23.8 dB | -7.2 dB | 0.06 | 1% |
| victory | -23.1 dB | -5.6 dB | 0.13 | 5% |
| defeat | -24.9 dB | -7.2 dB | 0.04 | 0% |

- **Clicks**: the roughest frame of any layer stands 8.0 times over its surroundings, a click starts at 9. No
  clipped frame.
- **No noise in the strings**: a plucked string starts from its own overtones, not from a burst of noise. With the
  noise the wave stepped by up to 0.17 between two samples in the garden, kitchen, bedroom and attic; now by 0.05,
  and what is left in the kitchen (0.11) is a wood block and in the victory (0.13) a music box, both smooth waves.
  `music_book_test.gd` holds the steps of every layer, `music_engine_test.gd` the start of every voice.
- **Seams**: the step from the last to the first frame of a loop is never larger than 0.82 of the largest step
  inside that loop.
- **Room for the game**: the sounds of a fight live above 900 Hz and reach -5 dB, the music keeps 95 to 99
  percent of its energy below. The boss layer and the march lie under 350 Hz.
- **An hour in one room**: building, the bed is heard in 77 percent of the time, the tune in 31, the far
  answers in 38, and 15 percent are silent. The same bars of all layers meet at most twice an hour.

`music_engine_test.gd` (the module), `music_book_test.gd` (the compositions) and `room_music_test.gd` (the
plan) hold these: notation, tuning, clicks, seams, loudness, long notes on tones of the chord, the cache, no
restart of a theme that already plays.

**Nobody has listened to this music while it was made.** Numbers find clicks, silence and wrong notes. They
do not tell whether a tune is good or whether a loop gets on your nerves. That needs ears.

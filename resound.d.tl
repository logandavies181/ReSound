global record ReSound
  -- All the methods chain

  --- Instrument names must be unique, but different instruments may load the same preset file.
  addInstrument: function(InstrumentConfig): ReSound

  addSample: function(SampleConfig): ReSound

  copyInstrument: function(sourceName: string, destName: string): ReSound

  setDefaultBpm: function(bpm: number): ReSound
  --- This is in terms of quarter notes, so 4/4 is just `4`. 5/8 is `1.25`.
  setDefaultMeter: function(barLength: number): ReSound

  --- Set the size of the lead-in (0th) bar in quarter notes. Defaults to 0.15.
  setLeadInBarLength: function(length: number): ReSound

  --- Value is normalized to the inclusive 0..1 range. May also be called from EffectFn for per-sample automation.
  setParamValue: function(instrumentName: string, paramName: string, value: number): ReSound

  -- Adds chords to the state. The sequencer is responsible for determining which bar each Chord falls
  -- under, based on the starting bar (`PushChordsInput.at`) and the lengths of the preceding notes.
  -- The sequencer also must match the pushed notes against the correct instrument name.
  pushChords: function(instrumentName: string, {Chord}, PushChordsInput): ReSound

  pushKitChords: function({KitChord}, PushChordsInput): ReSound
end

global record PushChordsInput
  at: number
  times: number|nil
end

-- Define the internal state, managed in the ReSound Host.
local record ReSoundConfig
  instruments: {InstrumentConfig}
  defaultBpm: number
  defaultMeter: number
end

-- Not part of the API, just here to silence lsp warnings.
local _: ReSoundConfig = {}

global record InstrumentConfig
  name: string
  plugin: string
  preset: string|nil -- Path to preset file. Only pass to plugin if present.
  volume: number|nil -- Defaults to 1
end

global record SampleConfig
  name: string
  path: string
  volume: number|nil -- Defaults to 1
end

global record Chord
  pitches: {Pitch}
  duration: Duration
  effectFn: EffectFn|nil
  velocity: number|nil
end

global record ChordOptionals
  effectFn: EffectFn|nil
  velocity: number|nil
end

-- Called once per sample from note start through gate end, then once with playing=false for cleanup.
-- t is elapsed time in quarter notes since note start, starting at zero.
global type EffectFn = function(t: number, playing: boolean)

global record Duration
  --- How long the note lasts, in terms of quarter notes.
  length: number
  --- Actual gate duration. Used to allow simple interface for having notes continue to ring over subsequent notes.
  playLength: number|nil
end

global type DurationTuple = {number, number|nil}

global record KitChord
  instruments: {string}
  duration: Duration
end

-- From lib.tl
--- Note
global n: function(Pitch, DurationTuple, ?ChordOptionals): Chord -- Just the note.
--- Octave
global o: function(Pitch, DurationTuple, ?ChordOptionals): Chord -- The note and the same note one octave higher.
--- Chord
global c: function({Pitch}, DurationTuple, ?ChordOptionals): Chord -- Just the notes.
--- Percussion (sample)
global p: function(DurationTuple, ?ChordOptionals): Chord -- No pitch, just the "x".
--- Rest
global r: function(DurationTuple, ?ChordOptionals): Chord -- No sounds, just used for adjusting timing.
--- Kit Chord
global k: function({string}, DurationTuple): KitChord

global pitchShift: function(input: Pitch, shift: number): Pitch
global pitchShiftChords: function(input: {Chord}, shift: number): {Chord}
global validatePitch: function(string): Pitch

global strum: function(notes: {Pitch}, input: DurationTuple, lengths: {number}): {Chord}
global pianoStrum: function(notes: {Pitch}, input: DurationTuple): {Chord}
global delay: function(chords: {Chord}, delayLength?: number): {Chord}
global arpeggiate: function(notes: {Pitch}, input: DurationTuple, spacing: number): {Chord}
global straighten: function(input: {any}): {Chord}
-- End lib.tl

global enum Pitch
  -- an atonal percussion. mainly used to signal samples to play.
  "x"

  -- regular notes
  "cb0"
  "c0"
  "cs0"
  "db0"
  "d0"
  "ds0"
  "eb0"
  "e0"
  "es0"
  "fb0"
  "f0"
  "fs0"
  "gb0"
  "g0"
  "gs0"
  "ab0"
  "a0"
  "as0"
  "bb0"
  "b0"
  "bs0"
  "cb1"
  "c1"
  "cs1"
  "db1"
  "d1"
  "ds1"
  "eb1"
  "e1"
  "es1"
  "fb1"
  "f1"
  "fs1"
  "gb1"
  "g1"
  "gs1"
  "ab1"
  "a1"
  "as1"
  "bb1"
  "b1"
  "bs1"
  "cb2"
  "c2"
  "cs2"
  "db2"
  "d2"
  "ds2"
  "eb2"
  "e2"
  "es2"
  "fb2"
  "f2"
  "fs2"
  "gb2"
  "g2"
  "gs2"
  "ab2"
  "a2"
  "as2"
  "bb2"
  "b2"
  "bs2"
  "cb3"
  "c3"
  "cs3"
  "db3"
  "d3"
  "ds3"
  "eb3"
  "e3"
  "es3"
  "fb3"
  "f3"
  "fs3"
  "gb3"
  "g3"
  "gs3"
  "ab3"
  "a3"
  "as3"
  "bb3"
  "b3"
  "bs3"
  "cb4"
  "c4"
  "cs4"
  "db4"
  "d4"
  "ds4"
  "eb4"
  "e4"
  "es4"
  "fb4"
  "f4"
  "fs4"
  "gb4"
  "g4"
  "gs4"
  "ab4"
  "a4"
  "as4"
  "bb4"
  "b4"
  "bs4"
  "cb5"
  "c5"
  "cs5"
  "db5"
  "d5"
  "ds5"
  "eb5"
  "e5"
  "es5"
  "fb5"
  "f5"
  "fs5"
  "gb5"
  "g5"
  "gs5"
  "ab5"
  "a5"
  "as5"
  "bb5"
  "b5"
  "bs5"
  "cb6"
  "c6"
  "cs6"
  "db6"
  "d6"
  "ds6"
  "eb6"
  "e6"
  "es6"
  "fb6"
  "f6"
  "fs6"
  "gb6"
  "g6"
  "gs6"
  "ab6"
  "a6"
  "as6"
  "bb6"
  "b6"
  "bs6"
  "cb7"
  "c7"
  "cs7"
  "db7"
  "d7"
  "ds7"
  "eb7"
  "e7"
  "es7"
  "fb7"
  "f7"
  "fs7"
  "gb7"
  "g7"
  "gs7"
  "ab7"
  "a7"
  "as7"
  "bb7"
  "b7"
  "bs7"
  "cb8"
  "c8"
  "cs8"
  "db8"
  "d8"
  "ds8"
  "eb8"
  "e8"
  "es8"
  "fb8"
  "f8"
  "fs8"
  "gb8"
  "g8"
  "gs8"
  "ab8"
  "a8"
  "as8"
  "bb8"
  "b8"
  "bs8"
  "cb9"
  "c9"
  "cs9"
  "db9"
  "d9"
  "ds9"
  "eb9"
  "e9"
  "es9"
  "fb9"
  "f9"
  "fs9"
  "gb9"
  "g9"
  "gs9"
  "ab9"
  "a9"
  "as9"
  "bb9"
  "b9"
  "bs9"
end

-- Midi note names. These are exposed as ambient variables by the ReSound Host.
global x: Pitch = "x"
global cb0: Pitch = "cb0"
global c0: Pitch = "c0"
global cs0: Pitch = "cs0"
global db0: Pitch = "db0"
global d0: Pitch = "d0"
global ds0: Pitch = "ds0"
global eb0: Pitch = "eb0"
global e0: Pitch = "e0"
global es0: Pitch = "es0"
global fb0: Pitch = "fb0"
global f0: Pitch = "f0"
global fs0: Pitch = "fs0"
global gb0: Pitch = "gb0"
global g0: Pitch = "g0"
global gs0: Pitch = "gs0"
global ab0: Pitch = "ab0"
global a0: Pitch = "a0"
global as0: Pitch = "as0"
global bb0: Pitch = "bb0"
global b0: Pitch = "b0"
global bs0: Pitch = "bs0"
global cb1: Pitch = "cb1"
global c1: Pitch = "c1"
global cs1: Pitch = "cs1"
global db1: Pitch = "db1"
global d1: Pitch = "d1"
global ds1: Pitch = "ds1"
global eb1: Pitch = "eb1"
global e1: Pitch = "e1"
global es1: Pitch = "es1"
global fb1: Pitch = "fb1"
global f1: Pitch = "f1"
global fs1: Pitch = "fs1"
global gb1: Pitch = "gb1"
global g1: Pitch = "g1"
global gs1: Pitch = "gs1"
global ab1: Pitch = "ab1"
global a1: Pitch = "a1"
global as1: Pitch = "as1"
global bb1: Pitch = "bb1"
global b1: Pitch = "b1"
global bs1: Pitch = "bs1"
global cb2: Pitch = "cb2"
global c2: Pitch = "c2"
global cs2: Pitch = "cs2"
global db2: Pitch = "db2"
global d2: Pitch = "d2"
global ds2: Pitch = "ds2"
global eb2: Pitch = "eb2"
global e2: Pitch = "e2"
global es2: Pitch = "es2"
global fb2: Pitch = "fb2"
global f2: Pitch = "f2"
global fs2: Pitch = "fs2"
global gb2: Pitch = "gb2"
global g2: Pitch = "g2"
global gs2: Pitch = "gs2"
global ab2: Pitch = "ab2"
global a2: Pitch = "a2"
global as2: Pitch = "as2"
global bb2: Pitch = "bb2"
global b2: Pitch = "b2"
global bs2: Pitch = "bs2"
global cb3: Pitch = "cb3"
global c3: Pitch = "c3"
global cs3: Pitch = "cs3"
global db3: Pitch = "db3"
global d3: Pitch = "d3"
global ds3: Pitch = "ds3"
global eb3: Pitch = "eb3"
global e3: Pitch = "e3"
global es3: Pitch = "es3"
global fb3: Pitch = "fb3"
global f3: Pitch = "f3"
global fs3: Pitch = "fs3"
global gb3: Pitch = "gb3"
global g3: Pitch = "g3"
global gs3: Pitch = "gs3"
global ab3: Pitch = "ab3"
global a3: Pitch = "a3"
global as3: Pitch = "as3"
global bb3: Pitch = "bb3"
global b3: Pitch = "b3"
global bs3: Pitch = "bs3"
global cb4: Pitch = "cb4"
global c4: Pitch = "c4"
global cs4: Pitch = "cs4"
global db4: Pitch = "db4"
global d4: Pitch = "d4"
global ds4: Pitch = "ds4"
global eb4: Pitch = "eb4"
global e4: Pitch = "e4"
global es4: Pitch = "es4"
global fb4: Pitch = "fb4"
global f4: Pitch = "f4"
global fs4: Pitch = "fs4"
global gb4: Pitch = "gb4"
global g4: Pitch = "g4"
global gs4: Pitch = "gs4"
global ab4: Pitch = "ab4"
global a4: Pitch = "a4"
global as4: Pitch = "as4"
global bb4: Pitch = "bb4"
global b4: Pitch = "b4"
global bs4: Pitch = "bs4"
global cb5: Pitch = "cb5"
global c5: Pitch = "c5"
global cs5: Pitch = "cs5"
global db5: Pitch = "db5"
global d5: Pitch = "d5"
global ds5: Pitch = "ds5"
global eb5: Pitch = "eb5"
global e5: Pitch = "e5"
global es5: Pitch = "es5"
global fb5: Pitch = "fb5"
global f5: Pitch = "f5"
global fs5: Pitch = "fs5"
global gb5: Pitch = "gb5"
global g5: Pitch = "g5"
global gs5: Pitch = "gs5"
global ab5: Pitch = "ab5"
global a5: Pitch = "a5"
global as5: Pitch = "as5"
global bb5: Pitch = "bb5"
global b5: Pitch = "b5"
global bs5: Pitch = "bs5"
global cb6: Pitch = "cb6"
global c6: Pitch = "c6"
global cs6: Pitch = "cs6"
global db6: Pitch = "db6"
global d6: Pitch = "d6"
global ds6: Pitch = "ds6"
global eb6: Pitch = "eb6"
global e6: Pitch = "e6"
global es6: Pitch = "es6"
global fb6: Pitch = "fb6"
global f6: Pitch = "f6"
global fs6: Pitch = "fs6"
global gb6: Pitch = "gb6"
global g6: Pitch = "g6"
global gs6: Pitch = "gs6"
global ab6: Pitch = "ab6"
global a6: Pitch = "a6"
global as6: Pitch = "as6"
global bb6: Pitch = "bb6"
global b6: Pitch = "b6"
global bs6: Pitch = "bs6"
global cb7: Pitch = "cb7"
global c7: Pitch = "c7"
global cs7: Pitch = "cs7"
global db7: Pitch = "db7"
global d7: Pitch = "d7"
global ds7: Pitch = "ds7"
global eb7: Pitch = "eb7"
global e7: Pitch = "e7"
global es7: Pitch = "es7"
global fb7: Pitch = "fb7"
global f7: Pitch = "f7"
global fs7: Pitch = "fs7"
global gb7: Pitch = "gb7"
global g7: Pitch = "g7"
global gs7: Pitch = "gs7"
global ab7: Pitch = "ab7"
global a7: Pitch = "a7"
global as7: Pitch = "as7"
global bb7: Pitch = "bb7"
global b7: Pitch = "b7"
global bs7: Pitch = "bs7"
global cb8: Pitch = "cb8"
global c8: Pitch = "c8"
global cs8: Pitch = "cs8"
global db8: Pitch = "db8"
global d8: Pitch = "d8"
global ds8: Pitch = "ds8"
global eb8: Pitch = "eb8"
global e8: Pitch = "e8"
global es8: Pitch = "es8"
global fb8: Pitch = "fb8"
global f8: Pitch = "f8"
global fs8: Pitch = "fs8"
global gb8: Pitch = "gb8"
global g8: Pitch = "g8"
global gs8: Pitch = "gs8"
global ab8: Pitch = "ab8"
global a8: Pitch = "a8"
global as8: Pitch = "as8"
global bb8: Pitch = "bb8"
global b8: Pitch = "b8"
global bs8: Pitch = "bs8"
global cb9: Pitch = "cb9"
global c9: Pitch = "c9"
global cs9: Pitch = "cs9"
global db9: Pitch = "db9"
global d9: Pitch = "d9"
global ds9: Pitch = "ds9"
global eb9: Pitch = "eb9"
global e9: Pitch = "e9"
global es9: Pitch = "es9"
global fb9: Pitch = "fb9"
global f9: Pitch = "f9"
global fs9: Pitch = "fs9"
global gb9: Pitch = "gb9"
global g9: Pitch = "g9"
global gs9: Pitch = "gs9"
global ab9: Pitch = "ab9"
global a9: Pitch = "a9"
global as9: Pitch = "as9"
global bb9: Pitch = "bb9"
global b9: Pitch = "b9"
global bs9: Pitch = "bs9"

local M = {} as ReSound

return M

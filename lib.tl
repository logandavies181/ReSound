require("resound")

local function _durationFromTuple(d: DurationTuple): Duration
    return {
        length = d[1],
        playLength = d[2],
    }
end

local function _chordBlueprint(pitches: {Pitch}, d: DurationTuple, opt?: ChordOptionals): Chord
    local validatedPitches: {Pitch} = {}
    for _, pitch in ipairs(pitches) do
        table.insert(validatedPitches, validatePitch(pitch))
    end
    return {
        pitches = validatedPitches,
        duration = _durationFromTuple(d),
        effectFn = opt and opt.effectFn or nil,
        velocity = opt and opt.velocity or nil,
    }
end

global function n(pitch: Pitch, d: DurationTuple, opt?: ChordOptionals): Chord
    return _chordBlueprint({pitch}, d, opt)
end

global function o(pitch: Pitch, d: DurationTuple, opt?: ChordOptionals): Chord
    return _chordBlueprint({pitch, pitchShift(pitch, 1)}, d, opt)
end

global function c(pitches: {Pitch}, d: DurationTuple, opt?: ChordOptionals): Chord
    return _chordBlueprint(pitches, d, opt)
end

global function p(d: DurationTuple, opt?: ChordOptionals): Chord
    return _chordBlueprint({"x"}, d, opt)
end

global function r(d: DurationTuple, opt?: ChordOptionals): Chord
    return _chordBlueprint({}, d, opt)
end

global function k(instruments: {string}, d: DurationTuple): KitChord
    return {
        instruments = instruments,
        duration = _durationFromTuple(d),
    }
end

global function pitchShift(input: Pitch, shift: number): Pitch
    local v = validatePitch(input) as string
    local octave = (v:sub(-1) as number) + shift

    if shift == 1 and octave > 9 then
        error("cannot raise " .. v .. " by an octave: pitch range ends at octave 9")
    end
    return validatePitch((v:sub(1, #v - 1) .. octave) as Pitch)
end

global function pitchShiftChords(input: {Chord}, shift: number): {Chord}
    local ret: {Chord} = {}

    for _, chord in ipairs(input) do
        local pitches: {Pitch} = {}
        for _, _v in ipairs(chord.pitches) do 
            -- TODO: throw
            table.insert(pitches, pitchShift(_v, shift))
        end
        table.insert(ret, {
            pitches = pitches,
            duration = chord.duration,
            effectFn = chord.effectFn,
            velocity = chord.velocity,
        })
    end

    return ret
end

global function strum(notes: {Pitch}, input: DurationTuple, lengths: {number}): {Chord}
    local len = input[1]
    local playLen = input[2] or len

    local ret = {}
    local currentOffset = 0.0
    local totalOffset = 0.0

    for i, v in ipairs(notes) do
        if i == #notes then break end

        currentOffset = lengths[i] or 0.001

        table.insert(ret, n(v, {currentOffset, playLen - totalOffset}))
        totalOffset = totalOffset + currentOffset
    end

    table.insert(ret, n(notes[#notes], {len - currentOffset, playLen - currentOffset}))

    return ret
end

global function pianoStrum(notes: {Pitch}, input: DurationTuple): {Chord}
    local len = input[1]
    local playLen = input[2] or len

    local ret = {}
    local currentOffset = 0.05
    local totalOffset = 0.0

    for i, v in ipairs(notes) do
        if i == #notes then break end

        local outputLen = currentOffset

        table.insert(ret, n(v, {outputLen, playLen - totalOffset}))
        totalOffset = totalOffset + currentOffset
        currentOffset = 0.001
    end

    table.insert(ret, n(notes[#notes], {len - currentOffset, playLen - currentOffset}))

    return ret
end

global function delay(chords: {Chord}, delayLength?: number): {Chord}
    delayLength = delayLength or 0.1
    local ret = {r({delayLength})}

    for i, v in ipairs(chords) do
        if i == #chords then break end
        table.insert(ret, v)
    end
    local last = chords[#chords]
    last.duration.length = last.duration.length - delayLength
    last.duration.playLength = (last.duration.playLength or last.duration.length) - delayLength
    table.insert(ret, last)

    return ret
end

global function arpeggiate(notes: {Pitch}, input: DurationTuple, spacing: number): {Chord}
    local len = input[1]
    local playLen = input[2] or len

    local ret = {}
    for i, v in ipairs(notes) do
        if i == #notes then break end

        local offset = (i-1) * spacing
        table.insert(ret, n(v, {spacing, playLen - offset}))
    end
    local totalOffset = spacing * #notes
    table.insert(ret, n(notes[#notes], {len - totalOffset + spacing, playLen - totalOffset + spacing}))

    return ret 
end

--- Convert {Chord|{Chord}} to {Chord}
global function straighten(input: {any}): {Chord}
    local ret = {}

    for _, v in ipairs(input) do
        local val = (v as {any})[1]
        if val ~= nil then
            for _, w in ipairs(v as {any}) do
                table.insert(ret, w as Chord)
            end
        else
            table.insert(ret, v as Chord)
        end
    end

    return ret
end

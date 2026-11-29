# voices

Speech made by code: the words the games' announcers say ("Fight!",
"Excellent", "One", "You win"), spoken by a formant synthesizer.

A word is read from the sound's name and turned into phonemes (a small
dictionary of the games' words, then English letter rules). The phonemes
are laid out with their usual lengths and spoken as Klatt's synthesizer
speaks: a glottal pulse train whose closing edge carries the voice's upper
harmonics drives five resonances in cascade (so their levels come out as a
throat's do), with the upper ones also fed in parallel so vowels keep their
brightness; hissed sounds are noise through resonances placed where each
one hisses (high for s, lower for sh, flat for f); stops are a silence, a
burst and, when voiceless, a breath before the voice starts. Formants bend
toward a neighbour across each join, a vowel before a nasal turns nasal,
hiss fades out under a voice fading in, and the line's pitch rises to its
stress and falls to its end.

The levels and timings were tuned by having a speech recogniser transcribe
the words; the announcer's pitch is the games' (about 72 Hz).

## Band

A band of noise a hissed sound or a burst is shaped into.

## Phone

A phoneme: three formant targets and bandwidths (hertz), how voiced, hissed
and breathy it is, its usual length (ms), its kind (vowel "v", diphthong "d",
nasal "n", liquid or glide "l", hiss "f", stop "s", breath "h", pause "x"), a
diphthong's second targets, and where its hiss or burst sits.

## Phone.end_formant

The formant a diphthong ends on (its only one for anything else).

## PHONES

ARPAbet phonemes: male formants (Peterson and Barney) and Klatt's
durations.

## VOICE_LEVEL

The levels the recogniser's tuning settled on: the voice against the
hiss, a stop's burst, breath, the upper formants' branch, and how much the
output is brightened.

## words_of_sound

The words a sound's name says: its file's name, its underscores spaces,
its digits words, a trailing variant letter (excellent_a) dropped.

## SPOKEN

The games' words, which the letter rules would get wrong.

## word_phones

A word's phonemes by letter rules.

A silent e at the end of a word after a consonant.

## Resonator

A two-pole resonator (Klatt's): unity gain at 0 Hz, which in cascade
gives each formant the level a throat would; `peak` scales it to unity at
its centre instead, for the parallel branches.

## Antiresonator

An antiresonator: the zero a nasal's side branch puts in the spectrum.

## Segment

A phoneme laid out in the line: its name and its samples.

## Frame

What the synthesizer does over one 5 ms frame.

## word_final

Whether the phoneme at `i` ends its word.

## lay_out

The phonemes laid end to end, at their usual lengths times `pace`: a
word's first hiss held longer, its last sonorant or hiss drawn out, the
line's last vowel lengthened, a word-final voiceless stop given time for
its release.

## frames_of

Each 5 ms frame of the line: formants bent toward the neighbours, the
sources' levels, nasality and pitch.

Halfway toward a neighbour's formants across each join.

A closure, a burst, and (a word's last voiceless stop) a breath
through the mouth's last shape.

The voice starts late after an aspirated stop, breath first.

The hiss fades out under a voice fading in.

A word's first hiss rises out of silence.

The pitch rises to the stress and falls to the end of the line.

## speak_phones

Speak `phones` at `pitch` hertz, `pace` times their usual lengths.

The upper formants again in parallel, fed the source's edges, so the
vowels keep their energy above 3 kHz.

The glottis (KLGLOTT88): open for 60% of each period, its flow's
slope (the radiation at the lips) the source.

Breath, stronger while the glottis is open.

A little brightening, as a microphone close to the mouth gives.

## phones_of

The phonemes of `text`, words parted by a short pause.

## speak

Speak `text` in about `seconds`: at its natural pace when that fits,
slowed a little (never more than 1.1 times) to fill a longer line, quickened
to fit a shorter one.

## spoken

Whether a sound's path is a line spoken by an announcer or a voice.

## spoken_line

The spoken line for a sound path: its words, as long as `seconds`, in
the announcer's deep voice and the hall it speaks in.

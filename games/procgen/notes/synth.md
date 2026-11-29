# synth

Sounds made from numbers, in the manner of the small effect synthesizers
(sfxr and its kin): one oscillator whose pitch slides and wobbles, shaped by
an envelope, passed through filters that can sweep, and then echoed,
distorted, layered and joined with others.

A `Wave` is one channel of samples from -1 to 1 at its own rate. Every
sound is a pure function of its numbers and seed.

## Voice

One synthesized voice: its waveform ("sine", "square", "saw", "triangle",
"noise", "pink", "metal"), its pitch and how the pitch moves, its envelope
and its filters. Times are in seconds, pitches in hertz; a slide is how many
octaves a second the pitch climbs (negative falls).

## envelope

The envelope at time t: up over the attack, held (with a punch that
falls away) over the sustain, down over the decay.

## render

A voice played at `rate` samples a second.

Filter states: a two-pole low pass (state variable) and a one-pole high pass.

A new cycle: noise takes a new value, as sfxr's did.

Inharmonic partials, as struck metal rings.

The state-variable filter is stable only well below a sixth
of the rate; above that it is left open.

## layered

Waves laid over each other, each `gains[i]` loud and starting
`starts[i]` seconds in.

## echoed

The wave with echoes: each `delay` seconds later and `feedback` as loud
as the one before, for `count` of them.

## driven

The wave driven into soft clipping: `drive` 1 leaves it nearly as it was,
more squares it off (as a gun's report or a growl is).

## peaked

The wave scaled so its loudest sample is `peak`.

## looped

The wave made to loop: its end faded into its beginning over `fade`
seconds, so the join is not heard.

## fitted

The wave cut or padded with silence to `seconds` long.

## resampled

The wave at another rate, read between its samples.

## muffled

A one-pole low pass over a whole wave (`cutoff` hertz).

## loudness_of

How loud a wave is while it sounds: the root mean square over its
stretches of 512 samples at least a tenth as loud as its loudest (as
games/procgen/manifest.jac measures the games' own).

## made_loud

A wave made `loudness` loud while it sounds (see loudness_of), its
loudest sample kept below full scale.

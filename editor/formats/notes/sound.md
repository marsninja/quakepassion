# sound

Sounds brought in and made what the games play. A sound is a WAV file of
plain samples; the games want one channel, 8 or 16 bits a sample, at 11025
or 22050 samples a second (Quake mixes at 11025, the later two at 22050).
A sound from elsewhere is mixed down to one channel, played at another rate
by measuring between its samples, and written at another width.

## Sound

A sound as numbers: one channel, each sample from -1 to 1.

## sound_facts

What a WAV file says of itself: its rate, bits a sample, channels and
length in seconds, or why it is not one this reads.

## read_sound

Read a WAV file's samples, its channels mixed into one. None when it is
not a WAV of plain samples 8, 16, 24 or 32 bits wide.

Eight bits are kept from 0 to 255, silence in the middle.

## sound_at

The sound at another rate: each new sample measured between the two old
ones it falls between.

## sound_peak

The loudest a sound gets, from 0 to 1.

## sound_normalized

The sound made as loud as it can be without clipping (a silent one is
left as it is).

## write_sound

The sound as a WAV file: one channel, 8 or 16 bits a sample.

A chunk of odd length is padded to an even one.

## converted_sound

A WAV file made what a game plays: one channel at `rate` and `bits`.
Empty when it is not a WAV this reads.

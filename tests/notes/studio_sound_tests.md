# studio_sound_tests

## tone

A tone: so many cycles a second for so long, at half strength.

## stereo

A WAV file of two channels, 16 bits, with a tone in the left and silence in the right.

## test a sound is written as a WAV the engine reads, at either width

Eight bits: an odd count of them is padded, and they come back nearly as they were.

## test a sound from elsewhere is mixed to one channel and played at the games' rate

Left and right mixed: half the left's strength.

The same tone: a quarter of the way round its cycle at the same moment.

Up to a rate between: more samples, the same length of time, no louder.

All at once: what Quake plays.

## wal

A WAL of a size: a name, four sizes of picture one after another, and no facts.

## test a wall texture's flags, contents and value are read, changed and written back

Its pictures are not touched: the engine reads the same texture.

The chain ends when the next name is taken away.

## test a Quake texture that is one of an animation is followed by the rest of its row

The frames shown while it is pressed are a row of their own.

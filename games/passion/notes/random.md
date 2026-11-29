# random

Counter-based deterministic randomness with labelled, independent substreams.

Every value is a pure function of (key, counter), so a subsystem that draws more
or fewer numbers never shifts another subsystem's results. Arithmetic stays in
32-bit words split into 16-bit halves, keeping native and interpreted results
identical without relying on integer overflow behavior.

## mix32

Wellons' lowbias32 finalizer: full avalanche on 32-bit words.

## Stream.below

Unbiased bounded integers by rejecting the incomplete top interval.

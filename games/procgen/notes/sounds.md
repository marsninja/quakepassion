# sounds

Sound effects: a recipe for each family of sound (gunshots, explosions,
pickups, doors, lifts, buttons, ambient loops, splashes, footsteps,
teleports, creature voices...), chosen from the sound's path by the same
walk over family nodes the textures use.

A sound is made as long as the one it stands in for, at its rate, and a
sound that loops (Quake marks its loop with a cue) is made to loop: its end
faded into its beginning. Creatures' voices are pitched by the size of the
creature their folder names: a shambler growls low, a dog yelps high.

## Tone

What a sound may vary on, from its name.

## creature_size

How big the creature a sound's path names is: 0 a small one (a dog, a
fish), 1 a giant (a shambler, a tank, a boss); a half when it says nothing.

## gunshot

A longer report rings off the walls.

## launch

A rocket in flight: a steady roar that loops.

## mover

A stop: a clunk.

## ambient

An ambient loop: wind, hum, a drone, drips, bubbling water, buzzing or a
computer's chatter, as the name says.

## creature

A creature's cry: a buzzing throat (a saw under a low pass that sweeps
like a mouth opening and closing), breath, and a pitch set by the
creature's size that rises for a sight, falls for a death and wavers in
pain.

## make_sound

Make the sound a game names `path`, as long as `seconds`, at `rate`;
looping (its end joined to its beginning) when `loops`.

The energy weapons' bolts are made by the lightning's recipe (its
zap), but are coloured and levelled as a family of their own.

Made a little long, then its tail faded into its head.

As loud as the sound it stands in for.

## sound_calibration

How each family of a game's sounds is coloured and how loud it is,
against the game's own: a tilt (above 0 darker, a one-pole low-pass keeping
1 - tilt of each step; below 0 brighter, each sample less -tilt of the one
before) and a level in decibels below full. Each was found by matching the
median brightness and loudness of the family's generated sounds to the
median of the game's own sounds of that family (none fitted to a single
sound, and only for families of four sounds or more); a family the game
plays louder than its generated sounds can go is left at full level.

## tilted

A sound made darker (tilt above 0) or brighter (below 0).

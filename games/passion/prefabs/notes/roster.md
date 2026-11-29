# roster

The foes and supplies the hand-made prefabs cast, by game: what each
original's stretches fill their rooms with.

## q1_foe

A foe of Quake's by weights over its kinds (a kind left out weighs
nothing): `weights` maps a monster's classname to its weight. When none
weighs anything, a grunt.

## q1_palette

The weights of a palette of Quake's foes for a stretch's danger (0 to
1): `light` kinds always, `heavy` ones growing with the danger.

## FoeMix

An original's foes as data: its `light` kinds always, its `strong` ones
growing with a stretch's danger (by `scale`), and for a heavy pick kinds and a
scale of their own (`q1_palette`'s weights over them); a flyer, when one is
asked for, is `flying` (or `flying_other` as often as `flying_odds`).

## FoeMix.pick

A foe by a stretch's danger, heavy or a flyer when asked.

## FoeMix.squad

`count` foes, the first heavy when `heavy`.

## Q2_HEALTH

Quake II's supplies by what they restore: health, the ammunition its
foes' weapons want, armor.

## q2_foe

Quake II's foes, light and heavy, by a stretch's danger (0 to 1): its
soldiers and infantry first, gunners and berserkers growing with the
danger (the weights of `q1_palette`, for Quake II's kinds).

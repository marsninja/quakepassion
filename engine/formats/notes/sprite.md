# sprite

Archive-independent sprite frames and named projectile effects.

## EffectRule

A named effect: what a missile looks like in `flight` and as it bursts, or
an `explosion` (a model or sprite; Q2's change `skins` and start on one of
`frames`, a tenth of a second a frame at `fps`). A Q3 explosion draws a
`shader`: over its model when `flight` names one, else as a sprite
`sprite_size` across growing by `grow` over its life
(CG_AddSpriteExplosion).

## EffectRule.entity_fade

LE_FADE_RGB: drawn on the world's axes, its shader's entity colour
fading with its life (the teleport effect).

## EffectRule.sound

The looping sound it makes in flight (Q2 s.sound, Q3 missileSound).

## effect_game

The game an effect is drawn from: its key's prefix (q1_, q2_, q3_);
Quake III's medals and the rest are Quake III's.

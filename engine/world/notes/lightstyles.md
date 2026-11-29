# lightstyles

Animated and switchable light styles (Q1 world.qc, Q2 g_spawn.c
SP_worldspawn). A style is a string of brightness letters played at 10 Hz, 'a'
for dark and 'm' for normal up to 'z'; lightmaps store one layer per style.
Lights a mapper made switchable (styles 32-62) toggle between 'm' and 'a' when
triggered, and start dark when flagged START_OFF.

## letter_scale

A style letter's brightness relative to a raw lightmap sample. Q1
R_AnimateLight gives each letter 22/256 ('m' is 264/256, 'z' 550/256); Q2
CL_RunLightStyles scales so 'm' is exactly 1 ('a' is 0 in both).

## LightStyles.refresh

Brightness of every animated or switched style at the current frame.

## LightRamp

Q2 g_target.c target_lightramp: when used, its target light's style runs
from the message's first letter to its second over `speed` seconds; flagged
TOGGLE, each later use runs it back.

## LightStyleTick

Advance every style at 10 Hz and flip switched lights that were triggered.

## LightStyleTick.play

light_use toggles on every use.

## load_light_styles

The styles of a Q1 or Q2 map: the fixed animated set, plus a lamp for each
targetable light, joined to the level's signal graph by its entity index.

A level the studio bakes takes Quake's styles: its switched lights
are given styles from 32 up as Quake's light tool gives them.

A named light without a switchable style still receives its uses,
so trigger chains through it resolve, but changes nothing.

target_lightramp drives the style of the light it targets.

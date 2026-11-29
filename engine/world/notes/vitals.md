# vitals

The player's body noises and landings: falling damage and the sounds of
jumping, landing, pain, death, water and burning, each game by its own rules.

## CrashLand

A landing at `speed` units a second (downward). Q1 PlayerPostThink: over
300 plays land.wav (h2ojump.wav into water), over 650 also hurts 5 with
land2.wav. Q2 P_FallingDamage: delta = speed^2 / 10000, cut by water depth;
from 15 the view dips by delta/2 (at most 40), past 30 it hurts (delta-30)/2
with fall2/fall1 (fall1 from 55); 15-30 plays land1.wav. Q3 PM_CrashLand:
past 7 land1.wav, past 40 a 5 point fall (EV_FALL_MEDIUM), past 60 10
(EV_FALL_FAR), doubled when ducked; the view dips 8 or 16 units.

## HasVoice

What the body last sounded like; lets the voice notice changes between
ticks (entering water, surfacing, taking damage) whatever caused them.

## q3_gibbed

Q3 GIB_HEALTH: a player killed 40 or more past zero bursts (GibEntity). A
body with a death of its own (demise.jac) says whether it did, once it has
fallen: player_die never gibs one in a nodrop void.

## VoiceTick

Once per tick: Q1 client.qc WaterMove (inh2o/inlava/slimbrn2 on entry,
outwater.wav on leaving, gasp1/gasp2 surfacing), player.qc PainSound (drown
and lava/slime burn sounds, pain1-6 at most twice a second) and DeathSound
(death1-5, h2odeath under water); Q2 p_view.c
P_WorldEffects (watr_in/lava_in, watr_out, watr_un, gasp1/gasp2, for the dead
too; burn1/burn2 in lava once a second and gurp while drowning, for the living) and P_DamageFeedback's pain
sounds by health (0.7 s apart), with p_client.c death1-4; Q3 only
the water events (EV_WATER_TOUCH/LEAVE/UNDER/CLEAR) and the gib sound. A
body killed past the gib health gibs with its game's sound instead of the
death cry (Q1 GibPlayer, Q2 player_die, Q3 EV_GIB_PLAYER), and a Q2 or Q3
body shot past it after death gibs with that sound then. `jumped` is the pmove
jump this tick (Q1 plyrjmp8.wav, Q2 *jump1.wav).

## VoiceTick.listen

Seconds the head was under before this tick (air_finished).

g_combat.c player_die and body_die: at GIB_HEALTH the body gibs
(EV_GIB_PLAYER's gibSound) instead of its death cry.

## VoiceTick.q1

Surfacing: gasp2 after running out of air, gasp1 after holding
the breath more than three seconds.

player.qc PlayerDie: below -40 health GibPlayer's
teledth1 for a telefrag, else gib or udeath at even odds.

## VoiceTick.q2

P_WorldEffects plays its water-level sounds whatever the player's
health, so a dead body splashes, goes under and comes up gasping
too; only the drown and burn sounds ask for health.

P_WorldEffects: lava burns sound once a second.

p_client.c player_die: below -40 health the body gibs, at the
death or when a later hit takes it there.

# powerups

Timed powerups and lasting actor effects, attached to actors as graph nodes.

Each active effect is a `Powerup` node hanging off its actor through an
`Empowered` edge. Walkers grant, advance, use and query those nodes; damage,
movement, weapons and AI consult them rather than keeping parallel flags.

## powerup_rules

Durations, cues and screen blends follow each game's original client code:
Q1 items.qc/client.qc/view.c, Q2 g_items.c/p_view.c, Q3 bg_misc.c/cg_view.c.

## warning_marks

Q1/Q2 warn once three seconds before expiry; Q3 ticks each of the last five.

## PowerupTick

Advance an actor's effects on the fixed simulation clock.

Timers count down, expiry cues fire at the original marks, and the lasting
health rules (Q1/Q2 megahealth rot, Q3 regeneration and overcharge decay) run
from their own one-second clocks.

## PowerupTick.drained

Health the lasting rules took back (rot and overcharge decay): a
loss no hit dealt, so nothing cries out or flinches at it.

## PowerupTick.advance

Rot starts five seconds after pickup, then drains one point a second.

Protected hits sound at most once a second (Q1 every two seconds).

## PowerupTick.vitality_second

Q3 ClientTimerActions: regeneration, otherwise health/armor overcharge decay.

## stored_kinds

Q2 stored powerups and Q3 holdables live in the ordinary inventory until used.

## UseItem

Activate one stored item. `teleport` is filled for the caller to place the
actor, because choosing a destination needs the level's spawn points.

## power_armor_save

Q2 power armor (g_combat.c CheckPowerArmor): cells absorb part of each hit.

The screen only covers attacks from the front; the shield covers every side at
twice the cell cost. Returns the damage saved and spends the matching cells.

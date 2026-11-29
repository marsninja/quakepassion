# hud_head_tests

## test the q3 status bar head only kicks for real damage

Spawn health counting down from 125 is no damage event.

## test a hit swells the head and kicks it toward the damage

A hit from the left (cg.damageX -1) just now: 1.5 times the size, the
head turned 45 degrees toward it, the box pushed right by the stretch.

From the right, halfway through DAMAGE_TIME: 1.25 times, shifted left
by the whole stretch.

After half a second the head is back to its size.

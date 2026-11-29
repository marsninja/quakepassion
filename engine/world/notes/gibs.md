# gibs

Overkill deaths. A monster hit far enough past zero health bursts into a head
and gibs: Q1 ThrowHead/ThrowGib, Q2 ThrowHead/ThrowGib and Q3 CG_GibPlayer.
Each monster links to the models it breaks into through GibsInto edges; the
pieces are Gib entities that tumble, bounce, settle and fade on the world clock.

## GibRule

How one kind of monster comes apart. `threshold` is the health at or below
which a death gibs; `head` and `pieces` are model paths; `style` picks the
original game's gib physics.

## GibDice

The seeded stream behind gib velocities, as random() and crandom().

## gib_velocity

Q1 VelocityForDamage and Q2 VelocityForDamage/ClipGibVelocity; Q3 throws
every gib at GIB_VELOCITY with a GIB_JUMP lift.

## gibs_at

True when a death this far past zero health gibs the monster.

## launch_gib

Throw one piece of `model` from `origin` in `rule`'s style (Q1 ThrowGib and
ThrowHead, Q2 ThrowGib, Q3 CG_LaunchGib). Q1 heads stay where they land;
every other piece fades after 10 to 20 seconds (Q3: 5 to 8).

## throw_gibs

Burst `victim` into its linked gib models at `origin` (the model origin).

## GibTick

Gib flight: gravity, MOVETYPE_BOUNCE/TOSS clipping (Q3 reflection with a 0.6
bounce factor), landing and fading.

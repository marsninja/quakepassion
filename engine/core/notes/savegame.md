# savegame

Versioned text snapshots, restored only into a newly loaded world.

## POWERUP_KINDS

Deliberately simple data-only format: no code evaluation or graph deserialization.

## snapshot

Missiles keep their owner (never hit) and homing target as opponent indices.

Loading must rebuild the entity set of the skill that was saved.

The content pack the map came from: packs share map names (`start`).

Shared attack rotations (Q1 hknight_type).

Each turret's aim (its angles and the ones asked of it) and, while it
is manned, its driver's targeting (turret_driver_think).

Q2 WriteLevel keeps a func_areaportal's count (Use_Areaportal's
toggle) and SV_WriteLevelFile the portals' state
(CM_WritePortalState). A portal a door holds follows its saved door.

Where each campaign monster is walking: its patrol corner, pause and Q2
combat point, as indices into the path graph (-1 for none).

How each campaign monster is moving (engine/world/monster_move.jac):
its ideal_yaw and the yaw its steps have turned it to, the step it is
part-way through, its random stream, FL_PARTIALGROUND, AS_SLIDING and
lefty, and Q2's pursuit of a lost enemy (flags, saved_goal and what is
left of search_time).

Corpse health and gibbing, for Q2/Q3 corpses that can still be blown apart.

Arena bots keep their weapon, ammo and holdables: one BOTITEM per stack.

A power screen's remaining cells, and whether a medic raised the monster
(a raised monster's targets are cleared).

The death a corpse drew and how far it has played, an attack a monster
is holding until it faces its enemy, and how long since its pain was
last due.

What a death has set down beside the body (the Makron's torso): where,
facing which way and how far round its frames.

What dying players dropped (TossClientItems): which item, where, how
long it has left, a powerup's remaining time, and its throw while it
is still in the air.

A benched team member is saved with the placed items.

A Q2 item still falling from where droptofloor left it: which item and
how fast it is falling.

A Q2 accelerated move's moveinfo state follows the members' health.

Q2 WriteGame keeps game.helpmessage1/2 and the client's helpchanged.

The third number is a spare (once a beep timer).

## restore

Items falling as the level loaded fall on from where the save has them.

The dropped items are the save's.

Flying gibs belong to the moment that was left; the saved one has none.

The step and the turn in progress go on from where the body
was saved.

The shots a held death frame still has to fire (absent from
the first saves with this record).

The corpse lies on, or is still falling through, the death
it drew.

The content pack the save was made with: put in play by the
loader before the level opened (play_pack).

A SEQUENCE record, if one follows, names the death drawn and
an attack held.

Items stay where they had fallen or ridden to; one a dead
monster already dropped is its own again.

Saves from before accelerated moves have no ramp state.

Saves from before trigger health leave shootable triggers whole.

CM_ReadPortalState: the portals open as the restored doors and toggles
leave them, and the areas flood again.

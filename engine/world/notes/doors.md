# doors

Shared translating proximity doors. Unsupported activation stays static.

## Floods

A func_water door carries its liquid volumes with it.

## mover_voices

The start, moving (looped) and stop sounds of a mover. Q1 doors.qc,
plats.qc, buttons.qc and func_train pick them by `sounds` (the moving sound
loops by its cue point until the stop sound replaces it); Q2 g_func.c uses
dr1_*, pt1_* and butn2 unless `sounds` is 1, and a train's `noise` loops.
Q3 g_mover.c gives doors and plats a sound as they set off either way
(sound1to2, sound2to1) and one as they arrive (soundPos1, soundPos2), and
buttons one as they are pressed; nothing loops, since no mover sets a
soundLoop and Reached_Train clears a train's `noise` at its first corner.

## mover_voice

A positional mover sound as a world speaker (ATTN_NORM for Q1, ATTN_STATIC
for Q2's movers; Q3 mixes every positioned sound alike).

Q2 g_func.c starts and stops movers on CHAN_NO_PHS_ADD.

## key_text

Q1 door_touch and Q2 trigger_key wording for a missing key.

## touches_mover

Whether a player standing at `origin` touches one of the mover's brushes
at its current pose (a one-unit reach around the player box).

## door_span

Full travel of a mover: units for sliding movers, degrees for rotating doors.

## flood_doors

Join each func_water door to the liquid volumes of its brush model.

## apply_pose

Place one mover's faces and hulls at `position` along its travel.

## DoorTick.pushables

Everything a mover could push this tick, gathered once when needed.

## DoorTick.obstruct

A mover stopped by `obstacle`: Q2 and Q3 doors and plats clear an item
out of the way (door_blocked, plat_blocked, Blocked_Door) and try again
next frame; anyone else is crushed and the mover reverses unless it is a
crusher (door_blocked, plat_crush).

## DoorTick.voice

Start the moving loop and the start sound when a mover sets off; stop
the loop and play the stop sound when it comes to rest. A mover turned
back in mid travel sets off again, with its start sound (Q2 door_blocked
through door_go_up and door_go_down, Q3 Use_BinaryMover's reversals).

A mover at rest neither moves its sounds nor starts or stops them.

## DoorTick.crush

Blocked movers hurt what stops them (Q1 door_blocked/plat_crush, Q2
door_blocked/plat_blocked), at most ten times a second.

## DoorTick.blocked

Crushers and doors with a negative wait keep pushing; others reverse.

## DoorTick.advance

killtarget removes the whole mover group (G_FreeEdict).

Q1 door_touch / Q2 door_touch: a door that opens elsewhere tells the
player who touches it, until it is first used.

Who stands on a raised platform, each in its own box
(plat_center_touch keeps it up while a player rides it).

Q3's bots ride as players do; a monster keeps no plat up.

Only a player in touch with the world sets off a field: not one
flying through it, and not the dead (demise.jac in_touch).

g_mover.c Touch_Button: any client presses a Q3 button, bots too.

door_touch: the key message and try sound every 2 seconds.

door_use: messages are for touch only and end with the first use.

A pressed button shows its alternate (Q1 +a) or next (Q2) texture.

Q2 Think_AccelMove ramps plats (and doors given accel/decel).

A step covering what is left ends the move exactly (Move_Final);
so does one leaving less than a millionth of a unit, which the
position fraction may not be able to take another step through.

SV_PushMove / SV_Push: the whole group moves, taking along or
pushing everyone in its way, or none of it does.

A ramped move sits still for its first frame, so arrival is judged
in the direction of travel.

## door_start_bounds

A door's bounds where it starts, as its game sizes the opening field from
them. Q1 LinkDoors reads the model's own mins and maxs, which a START_OPEN
door's move to its second position does not shift. Q2 and Q3 read the linked
absmin and absmax: at the starting position, a unit wider all round
(SV_LinkEdict, SV_LinkEntity) and, for a Q2 door that starts turned, the box
its turning sweeps about its origin.

## door_field

The field around a door team's starting bounds that opens it for whoever
comes near. Q1 doors.qc spawn_field grows the bounds 60 units sideways and 8
up and down. Q2 g_func.c Think_SpawnDoorTrigger grows them 60 sideways only.
Q3 g_mover.c Think_SpawnNewDoorTrigger grows them 120 each way along their
thinnest axis, whichever of the three that is.

## field_reach

A touch field as the box a toucher's origin has to be inside: grown by the
toucher's own box (Q1 and Q2 16 units to each side, Q3 15; 24 below the
origin and 32 above). Q1 SV_TouchLinks and Q2 G_TouchTriggers compare linked
bounds, a unit wider all round on the field and on the toucher; Q3
G_TouchTriggers tests the player's own box against the field.

## load_doors

Build movers. Level loading passes `connect=False` and resolves every
activation chain once, after all other activatable entities are loaded.

g_func.c SP_func_water: a door whose brush is liquid.

Keep unsupported members in the graph so a locked half disables its group.

Q1 buttons.qc reads no spawnflags; Q2 func_door's bit 2 is unused ("x").

Q2/Q3 CRUSHER; Q2 rotating doors add REVERSE and the X/Y axis flags.

g_func.c SP_func_door: ANIMATED (16) and ANIMATED_FAST (64) only
animate the door's textures (EF_ANIM_ALL, EF_ANIM_ALLFAST).

killtarget is a Kills edge fired with the mover's targets.

Water rises at 25 units a second and toggles unless given a wait.

g_func.c SP_func_door_rotating: degrees, 90 by default.

A mover whose lip swallows its size still runs its cycle and fires its
targets (Move_Calc finishes at once); negative distances reverse it.

A button answers the touch of a standing player; a door's field is
sized from its whole team once the team is assembled.

g_mover.c: a Q3 mover has no health of its own; g_combat.c G_Damage
uses one that takes damage whenever it rests at its first position.
SP_func_door and SP_func_button mark the ones given `health`, and
Think_SpawnNewDoorTrigger every door that opens by its own field.

A button's message is printed when it fires (SUB_UseTargets).

Q1 door_touch prints any door's message; Q2 only a named, unshot door's.

Crush damage defaults: Q1 plats 1, other movers 2 (Q1/Q2/Q3 "dmg").

Only players set off a plat's centre trigger (Q1
plat_center_touch, Q2 Touch_Plat_Center, Q3
Touch_PlatCenterTrigger); Q3's bots are players.

Liquid movers have no solid hulls; their volumes move instead.
A member without clip hulls (drawn-only brushes) still moves in view.

A team containing another mover class cannot be animated partially.

LinkDoors: the master takes a member's message and key wording.

## connect_targets

Touch triggers are relays of their own, so use by name, touch and
shooting all fire the same targets (Q1 multi_trigger, Q2 Touch_Multi).

NOMESSAGE (1) silences the counter's progress.

Recipients with no use behaviour here (visibility portals, markers, path
and combat points, teleport destinations) accept uses as no-ops, as the
originals ignore those uses.

No use function in the originals: worldspawn, exploding barrels and
monster jump triggers are named but never react to a use.

Resolve every recipient; recipients without a use are only noted.

Trains follow their target; Q2 changelevels never use theirs.

Path points and Q2 clocks fire their pathtarget; other users hand
theirs to the elevators they call.

Q1 SUB_UseTargets and Q2 G_UseTargets skip targets without a
use; the rest of the chain still fires.

killtarget recipients without a graph identity cannot be removed; the rest
of the chain still runs rather than being disabled.

## authored_cue

Activation sounds: Q1/Q2 trigger `sounds` (secret, beep, switch), message
beeps (Q1 SUB_UseTargets misc/talk, Q2 G_UseTargets misc/talk1 unless
`noise`), Q1 secrets' default.

Q1 SUB_UseTargets: a message without a noise sounds misc/talk.

## resolve_targets

Recipients without a use are skipped, as G_UseTargets does.

## door_parts

Every door, plat and button of the level: each team's leader and its
members (a double door's other leaf).

## door_starts_open

Whether a door starts open (Q1/Q2 START_OPEN): stored with its rest
where it is open and its travel closing it.

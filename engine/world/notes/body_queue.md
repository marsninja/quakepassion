# body_queue

g_client.c's body queue. When a Q3 player respawns, CopyToBodyQue leaves a
copy of its body where it lies (none in a CONTENTS_NODROP void), still
finishing its death sequence. Like the dead player it copies, a body is
CONTENTS_CORPSE: players walk through it and shots hit it. Five
seconds later BodySink lowers it into the floor a unit every tenth of a second
and removes it after a second and a half. Eight bodies are kept at most. A body
still takes damage, and bursts into gibs once its health reaches GIB_HEALTH
(g_combat.c body_die).

## BODY_QUEUE_SIZE

g_local.h BODY_QUEUE_SIZE.

## Corpse

A body left behind. `remains` is its health, below zero; `gibs` how it
comes apart (None once it cannot, as for a body already gibbed) and
`burst_sound` the speaker that voices it.

## CONTENTS_NODROP

Q3 CONTENTS_NODROP (0x80000000).

## NoDropSpace

The map's CONTENTS_NODROP brushes (the void around q3dm17 and the like):
CopyToBodyQue leaves no body there.

## load_no_drop

Gather a Q3 map's world brushes with CONTENTS_NODROP.

## in_no_drop

trap_PointContents(point) & CONTENTS_NODROP.

## leave_corpse

CopyToBodyQue: a dead body left where `actor` fell, wearing the same part
models and carrying on with its death sequence. It keeps the dead player's
health (`remains`) and, while that is above `gibs`' threshold, its gib
models, so it can still be blown apart.

"if client is in a nodrop area, don't leave the body"

"don't take more damage if already gibbed"

## damage_corpse

G_Damage on a body: its health falls, and at GIB_HEALTH body_die throws its
gibs (CG_GibPlayer) and the body is gone. Returns whether it burst.

## shootable

Whether a body can still be shot apart.

## CorpseTick

BodySink: bodies settle for five seconds, sink for one and a half, and go.

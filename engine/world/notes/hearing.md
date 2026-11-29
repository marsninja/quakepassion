# hearing

Which sounds reach the player.

Quake II sends a sound only where it could be heard. A sound started on an
entity or at a point (sv_send.c SV_StartSound) goes to clients in the
potentially hearable set of the cluster it starts in, and only across open
area portals (SV_Multicast's MULTICAST_PHS and its CM_AreasConnected test),
unless it does not attenuate (ATTN_NONE) or asks for no PHS
(CHAN_NO_PHS_ADD). Explosions are temp entities multicast to the PHS, shot
impacts to the PVS. A looping sound belongs to its entity and is heard
while that entity is in the client's frame (sv_ents.c SV_BuildClientFrame):
its area connected to the view's, its cluster in the fat PVS of the eye.

Quake III has no PHS. A sound is an event on an entity or a temp entity
(g_utils.c G_AddEvent, G_TempEntity), and loops ride on their entities; all
reach a client only with the entity, which sv_snapshot.c
SV_AddEntitiesVisibleFromPoint sends when its area is connected and its
cluster is in the eye's PVS. Global sounds are broadcast.

Quake sends every sound to every client (WinQuake sv_main.c SV_StartSound
writes sv.datagram); only distance silences it there. QuakeWorld's
SV_CalcPHS belongs to its multiplayer server alone.

`SoundReach` carries the listener to every emitter of the world once a tick
and settles which are heard; the audio layer plays what is left.

## HearingRule

How a game's server decides who gets each kind of sound: a sound
started on an entity or at a point, an entity's loop, an explosion and a
shot's impact. "phs" and "pvs" multicast it from where it starts to the
clients in that cluster's potentially hearable or visible set; "frame"
sends it with its entity, when that is in the client's frame; "" sends it
to everyone. `fat` is SV_FatPVS's reach around the eye.

## hearing_rule

The game's rule, or None when it sends every sound to everyone.

## SoundReach.origin

The client's origin (SV_Multicast tests the player entity's leaf)
and its eye (frames are built from the view point).

## SoundReach.silenced

Missiles out of the frame: their flight loops are not heard.

## SoundReach.hears

Whether the listener gets a sound from `leaf` under the rule `how`.

## SoundReach.sent

SV_Multicast: a sound started in `leaf` goes across connected areas
to the clients in the PHS or PVS of its cluster.

A listener in solid (flying through walls) is in no cluster;
nothing is withheld from it.

## SoundReach.framed

SV_BuildClientFrame and SV_AddEntitiesVisibleFromPoint: an entity in
`leaf` is in the listener's frame when its area is connected to the
eye's and its cluster is in the eye's (fat) PVS.

## SoundReach.speaker

Q3's global and activator speakers are broadcast or the player's own.

The loop, and what a Q3 speaker plays over it by itself
(CG_Speaker), need the entity in the frame.

ATTN_NONE and CHAN_NO_PHS_ADD sounds go to everyone.

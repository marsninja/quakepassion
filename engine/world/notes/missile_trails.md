# missile_trails

Missile and gib trails, laid from where each was when its trail was last
laid to where it is now, as the clients do every frame: Q1
CL_RelinkEntities (R_RocketTrail by the model's flags), Q2
CL_AddPacketEntities (by the entity's effects: EF_ROCKET, EF_BLASTER,
EF_GRENADE, EF_GIB, and EF_BFG's and EF_TELEPORTER's particles laid anew
each client frame), Q3 CG_Missile's missileTrailFunc (the rocket's and
grenade's smoke) and a gib's LETT_BLOOD trail.

Each missile or gib keeps its trail state on a TrailEmitter node: where the
trail last reached, Q2's diminishing trail count (centity_t trailcount,
1024 when the entity first appears), Q3's trailTime, and the client frame
(the effect time) it last laid particles on.

A client frame is a drawn frame at a new effect time. The Q2 client runs a
frame at most cl_maxfps times a second and lays EF_BFG's and EF_TELEPORTER's
particles once in each; here the effect clock moves on with the physics
tick (120 a second, as if cl_maxfps were 120), so a frame drawn at a time
already laid lays nothing, and a slower drawing rate lays fewer, just as a
slower client does.

## TrailEmitter.new_frame

Whether this draw is a new client frame for the emitter (its effect
time moved on since it last laid a frame's particles), noting it so.

## QUAKE_MISSILE_TRAILS

Q1 R_RocketTrail types of the missiles whose models carry trail flags
(missile.mdl and lavaball.mdl EF_ROCKET, grenade.mdl EF_GRENADE, w_spike.mdl
EF_TRACER, k_spike.mdl EF_TRACER2, v_spike.mdl EF_TRACER3, zom_gib.mdl
EF_ZOMGIB); the spikes and the enforcer's laser.mdl carry none.

## EmitTrails

Lay every missile's and gib's trail up to where the frame draws it (`blend`
of the way through the last physics tick, as the clients lay trails to the
interpolated origin).

## EmitTrails.emitter_of

The emitter of a missile, gib or fixture, made where it first shows
(its first trail runs from there, so it lays nothing).

## EmitTrails.missile

CG_RocketTrail: a stationary missile tosses up no smoke.

## EmitTrails.gib

The gib's model flags choose its trail (EF_GIB blood).

## EmitTrails.sparkle

EF_TELEPORTER (CL_TeleporterParticles): eight green specks rising from
the pad each client frame.

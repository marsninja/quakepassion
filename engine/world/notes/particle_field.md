# particle_field

The particles of Q1 (r_part.c) and Q2 (cl_fx.c), and Q3's smoke puffs
(cg_effects.c CG_SmokePuff local entities), as each client makes them.

Particles are spawned once and never updated: each is its spawn record, and
where it is and what colour at any later time follow in closed form from the
original per-frame rules (evaluated on the GPU by the effect renderer, and
by `particle_state` here). Q1 kinds (ptype_t) integrate R_DrawParticles'
steps: gravity of sv_gravity * 0.05 a second (fire rises by it), explosion
velocities growing 4 times a second or shrinking by their own speed, and
colour ramps advancing 5, 10 or 15 steps a second until they run out. Q2
particles are CL_AddParticles' org + vel t + accel t^2, their alpha falling
by alphavel. A particle's life is `life` seconds from `born`.

Q3 trails are smoke puffs: sprites of a shader that drift, grow and fade
(LE_SCALE_FADE, LE_FALL_SCALE_FADE).

Randomness is the field's own rand() (a cosmetic stream, never gameplay
random numbers).

---------------------------------------------------------------------------
Quake 1 (r_part.c)

---------------------------------------------------------------------------
Quake 2 (cl_fx.c)

---------------------------------------------------------------------------
Quake 3 (cg_weapons.c, cg_effects.c)

---------------------------------------------------------------------------
Shared entry points

## PARTICLE_STATIC

Q1 ptype_t, then Q2's single particle model, a plain coloured spark (Q3
and Passion impacts, which have no palette) and a glow (a round mote of a
plain colour that keeps its size far off: the breadcrumb trail).

## QUAKE_RAMP1

r_part.c ramp1-ramp3: the fire and explosion colour ramps.

## QUAKE_PARTICLE_GRAVITY

sv_gravity 800 times R_DrawParticles' 0.05; Q2 PARTICLE_GRAVITY.

## PARTICLE_LIMIT

The most particles alive at once (r_part.c MAX_PARTICLES 2048; Q2 4096).

## Particle

One particle as spawned. `color` is a palette index (or, for a spark,
0xRRGGBB); `ramp` a Q1 ramp position; `alpha` and `fade` Q2's alpha and
alphavel.

## ParticleState

Where a particle is at a time, its colour (palette index or spark RGB) and
opacity, and whether it still shows.

## Puff

Q3 CG_SmokePuff: a sprite of `shader` `radius` across (growing to it from
8 as it fades, or with `fall`, from 16 while dropping `fall` units), its
colour and alpha fading from `color`/`alpha` over its life, drifting at
`velocity`, turned by `rotation` degrees.

## PuffState

A Q3 puff at a time: its centre, radius and alpha, or not shown.

## ParticleField

A world's particles and puffs. `fresh` are the particles spawned since the
renderer last took them into its ring; `clock` the effect time they are born
on (it runs with the simulation); `seed` the rand() stream; `tracers`
R_RocketTrail's static tracercount; `avelocities` cl_fx.c's static spin
rates for the NUMVERTEXNORMALS directions, rolled on first use.

## ParticleField.rand

Q1/Q2 rand(): 0 to 32767.

## ParticleField.frand

Q2 frand(): 0 to 1.

## ParticleField.crand

Q2 crand(): -1 to 1.

## ParticleField.roll

C's rand() % n for a possibly negative-offset spread (always positive
here, as rand() is).

## ParticleField.add

Spawn a particle. Unless a renderer takes them, the oldest half give
way once the limit is reached (the ring would have overwritten them).

## particle_field

The world's particle field, made on first use.

## quake_ramp

A Q1 particle's ramp colour and end, or the particle's own colour.

## particle_state

Where a particle is at `now` (the GPU evaluates the same).

v' = 4v, less gravity: v = g/4 + (v0 - g/4) e^4t.

v' = -v, less gravity: v = -g + (v0 + g) e^-t.

Across: v' = -4v; up: gravity only.

## puff_state

A Q3 puff at `now`: LE_SCALE_FADE grows from 8 to 8 + radius as its
alpha falls to nothing (and is gone once the eye is inside it);
LE_FALL_SCALE_FADE grows from 16 while it drops `fall` units.

## quake_rocket_trail

R_RocketTrail from `start` to `end`: 0 rocket fire, 1 grenade smoke, 2
blood (EF_GIB), 3 wizard and 5 hell knight tracers (EF_TRACER,
EF_TRACER2), 4 slight blood (EF_ZOMGIB), 6 the vore's trail (EF_TRACER3).
A particle every 3 units, trails live 2 seconds.

## quake_jitter

`point` moved by (rand() % span) - offset on each axis.

## quake_particle_explosion

R_ParticleExplosion (TE_EXPLOSION): 1024 particles, half on ramp1 growing
outward, half on ramp2 slowing, for up to 5 seconds.

## quake_blob_explosion

R_BlobExplosion (TE_TAREXPLOSION, the spawn's burst): 1024 particles,
purple blobs growing and blue ones drifting down, a second or so.

## quake_particle_effect

R_RunParticleEffect (TE_GUNSHOT, TE_SPIKE, SpawnBlood's particle()):
`count` specks of `color`'s row, drifting along `direction` * 15 under light
gravity, living up to 0.4 seconds; a count of 1024 is an explosion.

## quake_lava_splash

R_LavaSplash (TE_LAVASPLASH, Chthon's death): fire-coloured specks rising
out of a 256-unit square.

## quake_teleport_splash

R_TeleportSplash (TE_TELEPORT): grey specks thrown out of a box around the
arrival point.

## quake2_particle

A Q2 particle: alpha 1 falling by `fade` a second (its life ends at 0).

## quake2_particle_effect

CL_ParticleEffect (TE_GUNSHOT 0/40, TE_SHOTGUN 0/20, TE_BLOOD 0xe8/60,
TE_SPARKS 0xe0/6, target_splash): `count` specks of `color`'s row spread
along `direction`, falling and fading in about half a second.

## quake2_explosion_particles

CL_ExplosionParticles (TE_ROCKET_EXPLOSION, TE_GRENADE_EXPLOSION): 256
yellow-orange specks thrown up to 192 units a second.

## quake2_blaster_particles

CL_BlasterParticles (TE_BLASTER): 40 yellow specks off the wall.

## quake2_teleport_particles

CL_TeleportParticles (a player teleporting): grey specks thrown out of a
box around the arrival point.

## quake2_teleporter_particles

CL_TeleporterParticles (EF_TELEPORTER, a misc_teleporter's pad): eight
green specks rising from around the pad.

## QUAKE2_VERTEX_NORMALS

cl_fx.c NUMVERTEXNORMALS (the anorms.h directions, bytedirs) and
CL_BfgParticles' BEAMLENGTH.

## quake2_bfg_particles

CL_BfgParticles (EF_BFG with EF_ANIM_ALLFAST, the flying ball), one client
frame's worth at `origin`: a speck for each of the 162 anorms.h directions,
out along it by sin(ltime + i) * 64 and 16 further along a spin whose angles
are ltime times its avelocities (rolled once, (rand()&255) * 0.01), green
(0xd0) toward white and fading with distance from the ball. Each lives only
its own frame (alphavel -100): the client lays a fresh set every frame.

## quake2_rail_trail

CL_RailTrail: a spiral of blue specks a unit apart, three units out and
drifting outward, round a core of grey specks every 0.75 units.

MakeNormalVectors: a right vector off the axis, and up across both.

## quake2_blaster_trail

CL_BlasterTrail (EF_BLASTER): a yellow speck every 5 units.

## quake2_diminishing_trail

CL_DiminishingTrail (EF_GIB blood, EF_GRENADE and the rocket's smoke): a
speck every half unit while `count` (the entity's trailcount, 1024 at
first) beats rand()&1023, the count dropping 5 a speck to no less than 100;
wider and faster while it is high. Returns the new count.

## quake2_rocket_trail

CL_RocketTrail (EF_ROCKET): the diminishing smoke, and a falling fire speck
one unit in eight. Returns the new trail count.

## quake3_smoke_trail

CG_RocketTrail / CG_GrenadeTrail: a smokePuff every 50 ms of the missile's
flight (from `since` to `until`, positions along `start` to `end`), `radius`
across and living `life` seconds, a third opaque, each turned at random.
Returns the time of the last puff.

## quake3_blood_trail

CG_BloodTrail (a gib's LETT_BLOOD): a bloodTrail puff every 150 ms, 20
across, falling 40 units over its 2 seconds.

## spark_spray

Plain sparks for games without a palette (Q3 and Passion impacts): dust,
blood or embers thrown along `direction`, fading within half a second.

## quake_trail_kind

Q1 R_RocketTrail's type for a model's flags (EF_ROCKET 1, EF_GRENADE 2,
EF_GIB 4, EF_TRACER 16, EF_ZOMGIB 32, EF_TRACER2 64, EF_TRACER3 128), in
CL_RelinkEntities' order; -1 for none.

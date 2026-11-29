# particles

Q1 and Q2 particles on the GPU.

A particle is spawned once (particle_field.jac) and never updated on the
CPU: its spawn record goes into a ring of instance records, and the vertex
shader works out where it is, what colour and how opaque at the effect time
from the same closed forms `particle_state` gives. The CPU only uploads the
records spawned since the last frame; a record stays in the ring until a
newer one takes its place, and shows only while its time lasts.

Q1 particles look as the software renderer drew them (d_part.c
D_DrawParticle): solid squares about 1.6 units across, never under a pixel
nor over four at 320 pixels wide, writing depth. Q2 particles are ref_gl's
(GL_DrawParticles): the round particle texture's dot in the corner of a
triangle 1.5 units a side from the particle, growing with distance (1 +
0.004 a unit past 20), blended by alpha without writing depth. Colours are
palette entries; Q1 fire and explosions run through r_part.c's ramps.
Sparks (Q3 and Passion impacts) are plain coloured squares; glows (the
breadcrumb trail) plain coloured dots that grow with distance as Q2's do.

## PARTICLE_STRIDE

One particle record: origin, velocity and acceleration (9 floats), born,
life, ramp and kind (4), colour, alpha and alpha rate (3).

## pack_particle

A particle's instance record, packed once at upload.

## ParticleRing

The ring of particle records on the GPU, the program that draws them and
the palette their colours index.

## ParticleRing.open

Load the program, the ring and the game's 256-colour `palette` (768
RGB bytes; empty for games without one). Q1 particles write depth.

## ParticleRing.feed

Take the particles spawned since the last frame into the ring.

Up to the ring's end, then on from its start.

## ParticleRing.draw

Draw every particle still showing at `now`, for a view turned `yaw`
and `pitch`.

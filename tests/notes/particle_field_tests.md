# particle_field_tests

Particles, trails, puffs and dynamic lights as the original clients make
them (r_part.c, cl_fx.c, cg_weapons.c, cl_main.c, cl_tent.c).

## test Q1 rocket trails drop fire every 3 units that rises and burns through ramp3

Ramp 5 a second: the colour steps through ramp3 and dies at 6.

Grenade smoke starts two steps further along the ramp.

## test Q1 tracers alternate sideways and slight blood skips ahead

Wizard tracers are colour 52 or 60, hell knight ones 230 or 238.

Model flags pick the trail in CL_RelinkEntities' order.

## test closed-form Q1 motion matches R_DrawParticles' per-frame steps

Explosions run ramp1 at 10 steps a second and end at 8.

## test Q2 particles fall as org + vel t + accel t^2 and fade by alphavel

The diminishing trail thins: its count drops 5 a half unit, to 100.

Gib blood is 0xe8-0xef and drops at PARTICLE_GRAVITY from the start.

## test Q3 smoke puffs follow the missile every 50 ms, growing and fading

Half its life: 8 + half the radius, a third opaque times half.

Gone once the eye is inside it.

## test missiles lay their trails as they move, from where they first showed

Nails carry no trail.

## test the flying BFG ball wears CL_BfgParticles' sphere, laid anew each client frame

The spin rates are rolled once; each client frame lays a fresh sphere.

Bursting, it lays none.

## test explosions burst as each game does and impacts spray their counts

Chthon's TE_LAVASPLASH: R_LavaSplash's 32 by 32 specks, and nothing else.

A wizard spike striking a wall: TE_WIZSPIKE, 30 of colour 20's row.

Q3 missiles burst through their hit events (impact_tests), with no
explosion of their own and no particles.

The particle clock runs with the world.

## test dynamic lights follow each game's client

Only the eight nearest the viewer are kept.

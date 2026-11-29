# particles

Bounded, transient combat feedback; never consumes gameplay random numbers.

## ShotTrail

A beam or rail shown for a moment from `start` to `finish`: `width` is a
Q2 laser's diameter (target_laser's s.frame).

## rail_trail

A railgun trail. Q2 CL_RailTrail is particles (a blue spiral round a
grey core, fading in about a second). Q3 CG_RailTrail's core fades over
cg_railTrailTime and, with cg_oldRail 0, each ring of its spiral lives 600 ms
plus half its distance along the beam in milliseconds; the trail is kept
until the last ring could go, and the renderer ends each part by its own
time.

## beam_trail

Monster beams (lightning, drains) share the bounded trail budget.

## impact_spray

A hitscan shot of `weapon` striking a wall or a body at `origin` on a
surface facing `normal`: Q1 TE_GUNSHOT (R_RunParticleEffect, 20 specks of
grey) or SpawnBlood (73, twice a pellet's 4 damage); Q2 TE_GUNSHOT (grey,
40) or TE_BLOOD (0xe8, 60); Q3 CG_Bleed on a body (the rail draws none, its
hits send no EV_MISSILE_HIT) and nothing on a wall, where the shot's
CG_MissileHitWall (wall_impact) makes its whole impact; Passion a small
spray of dust or blood.

## missile_impact_particles

A missile's own impact particles, by game and effect: Q1 CL_ParseTEnt
TE_SPIKE (10), TE_SUPERSPIKE (20), TE_WIZSPIKE (colour 20, 30),
TE_KNIGHTSPIKE (226, 20) and the enforcer laser's TE_GUNSHOT; Q2
TE_BLASTER (CL_BlasterParticles).

## teleport_splash

The arrival flash of a teleport: Q1 TE_TELEPORT (R_TeleportSplash), Q2
EV_PLAYER_TELEPORT (CL_TeleportParticles), Q3 CG_SpawnEffect; elsewhere a
brief spray.

## HasMark

A scorch or bullet hole on a wall (Q3 cg_marks.c CG_ImpactMark): the mark
shader's square, `radius` from its centre, turned by `angle` on the surface
facing `normal`, cut into the `fragments` of the world's faces it lies on
(R_MarkFragments). Marks stay MARK_TOTAL_TIME and fade over the last
MARK_FADE_TIME; energy marks fade their alpha, the others their colour.

## MAX_MARK_POLYS

cg_marks.c MAX_MARK_POLYS: the oldest marks give way when the pool is full.

## MarkSurfaces

The world's surfaces marks are laid on. A level supplies them
(R_MarkFragments over its faces); without one a mark is its own square.

## MarkSurfaces.fragments

The pieces of the polygon `points` projected along `projection` onto
the surfaces behind it, each a polygon of its own.

## HasImpactSound

A one-off sound where a shot struck (ricochets, blaster hits); the game
plays it once, as it plays an explosion's.

## impact_roll

A cosmetic roll in [0, 1) from where something struck, so impact sounds
and mark turns vary without consuming gameplay random numbers.

## impact_mark

CG_ImpactMark: the mark's square turned at random on the surface, cut by
the world's surfaces 20 units behind it (CM_MarkFragments); a mark that
lands on nothing is not left. The oldest marks give way while the pool of
polygons (MAX_MARK_POLYS) is full.

## mark_fragments

CG_ImpactMark's polygons: the mark's square, `radius` from `origin` and
turned by `angle` on the surface facing `facing`, cut by the world's surfaces
20 units behind it (CM_MarkFragments). A world without mark surfaces gives
the square itself.

## mark_axes

The two axes across a surface facing `normal`, turned by `angle`
(cg_marks.c: PerpendicularVector, then RotatePointAroundVector).

## ricochet_sound

The sound a shot makes striking a wall, by game and weapon or missile:
Q1 CL_ParseTEnt TE_SPIKE/TE_SUPERSPIKE (tink1 four times in five, else ric1,
ric2 or ric3), TE_WIZSPIKE, TE_KNIGHTSPIKE and Laser_Touch's enfstop; Q2
TE_GUNSHOT (ric1-3 three times in sixteen; TE_SHOTGUN is silent) and
TE_BLASTER's lashit; Q3 CG_MissileHitWall (the machine gun always
ricochets, the lightning gun hits, the rocket, grenade and BFG explode
with sfx_rockexp and the plasma and rail with sfx_plasmaexp; the shotgun
is silent). `roll` stands for rand()&3 in Q3.

## MarkLook

Q3 CG_MissileHitWall's mark for each weapon: its shader, radius and
whether it fades its alpha (the energy marks) or its colour.

## RAIL_MARK_COLOR

The rail mark takes the trail's colour (the magenta railDisc rings).

## wall_impact

A shot striking the world at `origin` on a surface facing `normal`: its
ricochet sound and a missile's own impact particles, or in Q3 the whole of
CG_MissileHitWall (quake3_missile_hit_wall). `surface` is
CollisionMap.surface_class: the sky takes nothing, SURF_NOMARKS no mark.
`model` is the brush model struck; movers take no marks, as Q3 marks only
the world.

## Quake3Blast

Q3 CG_MissileHitWall's explosion for each weapon (cg_weapons.c; with
cg_oldRocket's default of 1 the rocket adds no particle explosion): the
effect it is drawn as (a model under a shader, or a shader sprite 16 units
out from the wall), how long it lasts, and its dynamic light and colour.

## quake3_blast

The lightning gun's hit is drawn with its beam.

## QUAKE3_LOCAL_ENTITIES

cg_localents.c MAX_LOCAL_ENTITIES: the oldest local entity gives way.

## quake3_local_explosion

A Q3 local entity for an explosion (cg_effects.c CG_MakeExplosion, or
CG_Bleed's): its time skewed back by rand()&63 ms so bursts are not in
step, turned rand()%360 degrees (a sprite about the view, a model about
`direction`).

## quake3_missile_hit_wall

Q3 CG_MissileHitWall: a shot of `weapon` striking the world at `origin`
facing `direction`: its sound, its explosion (CG_MakeExplosion: a sprite
explosion sits 16 units out from the wall) and, when `marked`, its mark
(CG_ImpactMark; the rail's in its colour).

## quake3_missile_hit_player

Q3 CG_MissileHitPlayer: blood where a missile strikes someone (not drawn
for the viewer's own body, CG_Bleed's RF_THIRD_PERSON), and for the
grenade and the rocket the explosion of CG_MissileHitWall too.

## quake3_bleed

Q3 CG_Bleed: a spurt of blood, the bloodExplosion shader as a sprite 24
units across turned at random, for half a second.

## missile_hit_flesh

A missile striking flesh at `origin` facing `direction` (a body, a monster
or a player; `viewer` the one whose eyes the view is): Q3 sends
EV_MISSILE_HIT (CG_MissileHitPlayer); the other games burst as they do
anywhere (explode).

## BlastLook

How each game's explosion looks and sounds, and its dynamic light: Q1
BecomeExplosion (s_explod.spr, TE_EXPLOSION particles and light, r_exp3.wav),
Q2 CL_ParseTEnt (r_explode model, 350 light, rocket or grenade sound). Q3's
come with the missile's hit (quake3_missile_hit_wall).

## blast_kind

Which explosion a missile makes on bursting, by game and missile effect;
none in Q3, whose missiles burst through their hit events
(quake3_missile_hit_wall, quake3_missile_hit_player).

## HasExplosion

An explosion showing: where, which effect draws it, how long it lasts and
how far in, its light and sound, a variant (Q2's starting frame), and for
Q3 the direction it faces and its turn in degrees.

## SPAWN_EFFECT_KIND

The effect rule CG_SpawnEffect's local entity draws with, and its life.

## spawn_effect

cg_effects.c CG_SpawnEffect: a player teleporting in or out
(EV_PLAYER_TELEPORT_IN and _OUT, and every ClientSpawn): the teleportEffect
model 24 units below the player's `origin`, fading over half a second.

## explode

Start an explosion at `origin`: its look, light and sound, and its burst of
particles (Q1 TE_EXPLOSION's R_ParticleExplosion, Q2 CL_ExplosionParticles).
Q1 TE_LAVASPLASH (Chthon rising and dying) is R_LavaSplash's particles
alone: no sprite, sound or light.

## ParticleTick.advance

The particle clock runs with the world; spent puffs go (particles are
spawn records the renderer keeps until they die).

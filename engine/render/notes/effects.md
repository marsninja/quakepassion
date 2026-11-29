# effects

Camera-facing archive sprites with explicit GPU ownership and depth testing:
projectiles, explosions, weapon trails, wall marks and impact particles.

Every sprite, ribbon, mark and particle is one instance of a single unit
quad. Per frame the CPU packs one small record per quad (centre, axes,
extent, texture rectangle, tint, spin) and the vertex shader places the
corners; a record without axes of its own faces the camera along the view's
right and up vectors (r_part.c R_DrawParticles, tr_surface.c
RB_SurfaceSprite). Quads draw in the old order, one instanced draw per run
of the same texture and blend.

## EFFECT_STRIDE

One quad instance: centre, two axes (zero: the camera's right and up),
extent (x0 y0 x1 y1 along the axes), texture rectangle (u0 v0 u1 v1 at
those corners), RGBA tint bytes and a texture spin in radians.

## EFFECT_RINGS

Instance buffers rotate so a frame never refills one the GPU may still be
drawing from: rlgl's buffer updates wait for it (see Renderer's batch).

## EFFECT_BLEND_ALPHA

How a run of quads blends: by alpha, added, or darkening what is behind
(Q3 marks' blendFunc GL_ZERO GL_ONE_MINUS_SRC_COLOR).

## view_cone

The cone round the view being drawn (rlgl's projection): from `eye` along
`forward` out to the corners of the screen.

## sight_cone

A view's cone from the tangents of half its angles across and up.

## effect_byte

A colour channel in [0, 1] as a byte, as rlColor4ub was given it.

## SpriteRun

Consecutive quads sharing a texture and blend: one instanced draw.

## EffectQuads

The quads of one drawing pass, packed for the GPU, and the instanced
unit-quad meshes they are drawn with.

## EffectQuads.add

Queue one quad: `center` plus `across` and `along` (zero vectors: the
camera's right and up) scaled over [x0, x1] and [y0, y1]; texture
coordinates run from (u0, v0) at the first corner to (u1, v1) at the
last, turned by `spin` about the texture's middle; `texture` 0 is plain
white.

## EffectQuads.ring

The next ring mesh, its instance buffer holding at least `count`.

## EffectQuads.point

Point the instance attributes at record `first` (the mesh is bound):
GL 3.3 has no base instance for instanced draws.

## EffectQuads.flush

Draw the queued quads, depth tested, both sides, and empty the queue.
`depth_write` keeps them writing depth (particles); sprites do not.
Without `depth_test` they draw over everything (flares).

A blend change flushes rlgl's batch, which unbinds any shader
and vertex array: set it before binding ours.

## BALLOON_SHADER

cg_main.c's balloonShader, floated over a player typing a message, and the
medal shaders floated over one just given an award.

## Awarded

A player wearing an award sprite (EF_AWARD_IMPRESSIVE and the like).

## GatherEffects

The effects in a world, gathered in one walk over its effect edges, and,
with `balloons`, the Q3 players with a sprite over their heads
(CG_PlayerSprites): those typing a message (EF_TALK), else those just given
an award. The human's own sprite shows only in third person and mirrors
(RF_THIRD_PERSON), so only bots are gathered.

## GatherEffects.honour

The competitors wearing an award; talking comes first.

## GatherEffects.talker

A bot holding its talk button while it types a chat line (the
BUTTON_TALK that bg_pmove.c turns into EF_TALK).

## ShaderSprite

One stage of a Q3 shader drawn as a sprite: its image frames on the GPU
and the stage (animMap rate, rgbGen, alphaGen, blend).

## STYLED_TRAILS

Trails this scene draws itself; the line renderer leaves them alone.

## QUAKE2_LASER_COLORS

Q2 target_laser_start's beam colours: four palette entries each, packed
in its skinnum (red 0xf2f2f0f0, green 0xd0d1d2d3, blue 0xf3f3f1f1, yellow
0xdcdddedf, orange 0xe0e1e2e3); the BFG's lasers are green.

## EffectCvars

The cvars the effects own (cg_main.c): whether a Q3 rail is its core
alone, how long the core shows, and the players' shadows.

## RAIL_SPIRAL_RADIUS

cg_weapons.c CG_RailTrail: the spiral's RADIUS and SPACING, how far along
the beam it starts, the first of the 36 perpendiculars it uses, each ring's
sprite radius and drift, and the least a ring lives.

## RAIL_RING_SPIN

The railDisc shader's tcMod rotate, degrees a second.

## RailRing

One ring of a rail's spiral, where it is now.

## rail_core_ends

CG_RailTrail's beam: the start drops 4 units, and with cg_oldRail both
ends of the core drop another 8 so it is not dead centre.

## rail_rings

CG_RailTrail's spiral (cg_oldRail 0) `age` seconds after the shot: from 20
units along the lowered beam, every other 5-unit step leaves a ring 4 units
off the axis on a perpendicular that turns 10 degrees a step from the 18th
(so 20 degrees from ring to ring, 10 units apart), drifting outward 6 units
a second (LE_MOVE_SCALE_FADE, TR_LINEAR) and living 600 ms plus half its
distance in milliseconds.

The original's `skip`: a step that left a ring makes the next leave none.

## EffectScene.shadow_source

The level's collision the shadows were last cast on, and the box view
of it they are traced with.

## EffectScene.shadow_cuts

The marks the last frame's shadows were cut into (ShadowCut).

## EffectScene.declare

Register the effects' cvars.

## EffectScene.upload

Each effect from its own game's archive (a Passion level draws all
three games' missiles and blasts).

The palette particle colours index: Q1 gfx/palette.lmp, Q2
the one pics/colormap.pcx carries. Q1 particles write depth;
a Passion level's particles are Quake's.

Q2 explosions change skin as they burn (CL_AddExplosions).

## EffectScene.upload_shader_blast

A Q3 explosion drawn with its shader (cg_weapons.c CG_MissileHitWall's
customShader): the shader's stages over `rule.flight`'s model (the
bullet, plasma and rail hits' LE_EXPLOSION), or as sprite stages (the
rocket, grenade and BFG's LE_SPRITE_EXPLOSION, CG_Bleed's blood).

## EffectScene.billboard

One camera-facing quad of `sprite` at `center`, scaled and tinted,
its texture turned by `angle`.

## EffectScene.draw_bfg_lasers

The BFG ball's lasers to whatever it sees (TE_BFG_LASER): green RF_BEAM
tubes four across, redrawn as long as they last.

## EffectScene.draw_particles

Lay the missiles' and gibs' trails up to where the frame shows them
(`blend`), then draw every Q1/Q2 particle still showing (particles.jac
ParticleRing).

## EffectScene.add_balloons

cg_players.c CG_PlayerSprites: over each player typing a message, the
talk balloon. True when any was added to the quads.

## EffectScene.add_awards

CG_PlayerSprites: the medal of each player just given an award. True
when any was added to the quads.

## EffectScene.float_sprite

cg_players.c CG_PlayerFloatSprite: a sprite 10 units in radius 48 units
above the player's origin.

## EffectScene.shadow_marks

cg_players.c CG_PlayerShadow with cg_shadows 1: this frame's blob marks
under the players, when the level has the markShadow art (Q3). They are
CG_ImpactMark's temporary marks: drawn this frame and not kept.

## EffectScene.draw_puffs

Q3's smoke and blood puffs (cg_localents.c CG_AddScaleFade and
CG_AddFallScaleFade): each a turned sprite of its shader, blended by the
alpha it fades by.

## EffectScene.draw_blasts

Explosions: Q1 s_explod.spr at 10 frames a second; Q2's r_explode
model, full bright, changing skin and fading after its tenth frame
(CL_AddExplosions); Q3's local entities drawn with their shaders at the
time since they began (refEntity shaderTime): a model facing the wall
turned about it (CG_AddExplosion), or a sprite turned in the view, a
blast growing from 30 to 72 units over its life (CG_AddSpriteExplosion)
and blood 24 across (CG_Bleed).

CG_AddFadeRGB: on the world's axes, the entity colour its
shader takes fading with its life.

## EffectScene.shader_sprite

A Q3 sprite local entity (tr_surface.c RB_SurfaceSprite): each stage of
its shader at the time since it began, a square `radius` from its centre
turned `rotation` degrees in the view; a growing blast's radius is 30
plus 42 of its life gone (CG_AddSpriteExplosion).

## EffectScene.draw_marks

Q3 cg_marks.c CG_AddMarks: each mark's pieces on the faces it was cut
to (CG_ImpactMark's R_MarkFragments), textured from the mark's own
square, lifted off the wall a little (the shaders' polygonOffset) and
fading over its last second. The bullet, burn and hole marks darken
what is behind them (blendFunc GL_ZERO GL_ONE_MINUS_SRC_COLOR) and fade
their colour; energy marks blend by alpha, their glow dying over three
seconds.

Depth precision falls with distance; so does the lift grow.

## EffectScene.beam_quad

A quad from `start` to `finish`, `width` across along `across`, its
texture running from (u0, v0) at the start's first edge to (u1, v1) at
the finish's other edge (tr_surface.c DoRailCore).

## EffectScene.beam_side

RB_SurfaceRailCore's side vector: square to the beam and both ends'
lines of sight.

## EffectScene.draw_trails

Beams and rails. Q1 CL_UpdateTEnts: a beam model every 30 units (the
player's bolt2.mdl, monsters' bolt.mdl, Chthon's bolt3.mdl); Q2
CL_AddBeams' parasite segments, R_DrawBeam's tubes (target_laser, the
BFG's lasers); Q3 CG_LightningBolt and CG_RailTrail (cg_oldRail's core).

Chthon's TE_LIGHTNING3 (CL_ParseBeam): bolt3.mdl every 30 units.

A plain rail (Passion): a thin red core.

## EffectScene.rail_core

CG_RailTrail's core (RT_RAIL_CORE, tr_surface.c RB_SurfaceRailCore): the
railCore shader's quad 12 units across (r_railCoreWidth 6 each side), its
texture a repeat per 256 units scrolling back a repeat a second (tcMod
scroll -1), in three quarters of the shooter's color1, fading over
cg_railTrailTime (LE_FADE_RGB).

## EffectScene.rail_spiral

CG_RailTrail's spiral: each ring a railDisc sprite 1.1 units in radius
in the shooter's color2, its texture turning with the shader's tcMod
rotate. The local entity fades only the sprite's alpha, which the
additive shader's rgbGen vertex does not read, so a ring keeps its colour
until it expires.

## EffectScene.lightning_bolt

CG_LightningBolt's beam (RB_SurfaceLightningBolt): four quads 16
across turned 45 degrees apart about the beam, drawn with each stage of
lightningBoltNew: the lightning3new image a repeat per 256 units, scaled
by 2 and scrolling -5, then by -1.3 (and flipped across) scrolling
-7.2, each added at its wave's brightness (1 + 0.5 sin 7.1 Hz, 1 + 0.8
sin 8.1 Hz, held to full).

RotatePointAroundVector by 45 degrees about the beam.

## EffectScene.laser_beam

R_DrawBeam (RF_BEAM, alpha 0.30): a six-sided tube `diameter` across
in one of the four palette colours packed in its skin, picked afresh
each frame (CL_AddPacketEntities' rand()%4).

## EffectScene.palette_color

A palette entry's colour (white without a palette).

## EffectScene.draw_segments

Beam models along a beam (Q1 CL_UpdateTEnts, Q2 CL_AddBeams): one
every `step` units, pitched and turned along it and rolled at random,
lit where each lies. Q2 spaces them evenly over the whole length.

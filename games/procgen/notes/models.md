# models

Models made by code: pickups, weapons (as the world shows them and as the
player holds them), projectiles, gibs, powerups, keys, flames and the
objects levels are dressed with.

A model is built from shapes (games/procgen/shapes.jac) chosen by what its
path says it is, then fitted into the box the game's own model fills, so it
stands, floats and is held where the original was. It keeps the original's
frames (their names, and for Quake its frame and skin groups), its flags
(which choose a projectile's trail), its surfaces and their shaders, and
its tags, all read from the original's header and tables; its shape and its
motion from frame to frame are its own.

Every generated model lays its pieces on one material atlas: a skin cut
into four by four tiles, each a material (steel, brass, wood, flesh, ...).
So every model skin a game names, whatever model uses it, is painted as
that atlas (`material_atlas`).

## MATERIALS

The atlas's tiles, by material.

## ModelFacts

What is known of a model a game names, read from it: its frames (names,
and Quake's grouping), its skins, its flags, its surfaces with their skins
(Quake II's skin files, Quake III's shaders), its tags, and the box all its
frames fill.

## ModelFacts.first_low

The box of the first frame alone: what a character stands in at rest.

## ModelFacts.rest_low

The box of the frame the model rests in (one named idle or stand,
else the first): where a held weapon is shown.

## ModelFacts.tag_origins

Each tag's place and axes at each frame: how the game hangs one
model on another (a weapon in the hand, a head on a torso), which
are rules, as an animation.cfg's numbers are, not a shape.

## ModelFacts.tag_track

Where tag `name` hangs at each frame, or [] when it is not known.

## keep_tags

Every tag's place and axes, frame by frame, into `facts`.

## read_model_facts

Read a model's facts from its file.

A model of tags alone (a player's hand, where a weapon hangs).

## model_family

What a model is, from its path: a kind of thing the shapes below know.

Weapons by their prefixes first (Quake's v_shot is a shotgun, not a shot).

Quake III keeps its pickups by kind (models/ammo/ holds its rockets
and grenades in flight, which are projectiles).

## Motion

How a model's frames move: its pose at a frame (a transform of each point
from the rest shape), by its family and the frame's name.

## Motion.step_of

A frame's name without its number, and how far through the run of
frames sharing that name it is.

## Motion.pose

By the frame's name: raised from below as it is taken up,
lowered as it is put away, kicked back on a shot; still
otherwise.

Quake's view weapons name their frames by number alone:
the first stands, the rest fire.

Anything else turns slowly about its height (a model the game does
not turn itself keeps its frames' small sway).

## sculpt_shaper

A sculpted mesh as a shaper's: each triangle takes the material most of
its corners have, and a point where materials meet is made once for each,
so every material keeps to its own tile. Returns the shaper and, for each
of its points, the sculpted point it came from.

## part

A sculpted solid on the gun's line (+x forward, z up).

## barrel

A cylinder along the gun's line from `x0` to `x1`.

## band

A ring round the gun's line at `x`.

## sculpt_gun

A weapon sculpted from parts by what its name says it is: a receiver,
a grip and a trigger guard, then the parts of its kind (a shotgun's pump
and long barrels, a machinegun's barrel cluster and drum, a rocket
launcher's tube and sight, the lightning gun's prongs and coils, the
railgun's rings, the plasma gun's cell, the BFG's bulk and dish, an axe's
head, a gauntlet's blade). Measured along +x, about a unit long.

The kind decides the body's bulk and the barrel's reach and bore.

The receiver, a rail along its top, the grip and its guard.

The hand that holds it, gloved, and the forearm behind it.

The forearm runs back and a little down, most of the length
of what the player sees (the gun at its end).

## turned_axes_for

A grip's axes: tilted back `degrees` about the gun's side.

## build_shape

Build the rest shape of a model of `family`; empty for one this does not
make.

Quake II's view weapons are held in a hand (Quake's show the gun
alone).

A breastplate (wider across the shoulders than deep), its two
shoulder guards and a collar.

Coloured by what it feeds, as the games colour their ammunition.

A muzzle flash: a star of glow across the muzzle (two crossed
blades and a disc), a little deep along +x.

Nothing to see: where a weapon hangs, by its tags.

A dressing object: a turned column of some sort.

## placed_points

The shape scaled evenly (keeping its proportions) to fit within the box
from `low` to `high`, centred in it, standing on its floor.

A weapon is as long as the original's box, whatever else the box
holds (a held weapon's box takes in the hand and arm too).

## turned_to_fit

The shape turned a quarter about its up axis when its long side would
then lie along the box's long side.

## fitted_points

The shape fitted into the box from `low` to `high` (each axis stretched
to fill it).

## model_doc

The model `path` as a document: its shape fitted into the original's box,
a pose at each of the original's frames, a part for each of its surfaces
(the first carries the shape, the others a small piece each, so every
surface and shader is still there), and its tags. None for a character
(made elsewhere) or a shape this does not make.

Not known: a weapon's muzzle at its front, anything else at
its middle.

## material_atlas

A skin painted as the material atlas, `w` by `h`: each tile its material,
seeded by the skin's name so no two skins are quite alike.

## material_tile

A tile of a model's skin painted as its material is, not as a wall:
plate metal brushed, seamed, riveted and worn at its edges (paint chipped
to the metal beneath); flesh mottled and veined; leather grained and
stitched; bone cracked; rubber matte; a glow bright at its heart.

Seams between plates dark, their bevels catching light.

Paint worn off where knocks and edges take it.

## normal_index

Which of Quake's 162 normals is nearest a direction.

## point_facing

Each point's normal: the sum of its triangles' faces about it.

## mdl_bytes

A Quake MDL of a document, keeping the original's skin groups (`skins`:
one picture of palette numbers for each skin, in order), its frame groups,
its flags and its skin size.

The editor winds triangles the other way round from the games.

## simple_frame

One frame as an MDL keeps it: its box, its name and each point packed into
the model's box, with its normal's number.

## release_doc

Let go of a document's frames and parts once it is written, so a bake
that makes hundreds of models does not keep every pose of every one.

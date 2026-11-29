# characters

Characters made by code: the monsters of Quake and Quake II and the
players of all three games, with their animations.

A character is a skeleton of bones (a `Bone` node for each, `Child` edges
from each to the bones that hang from it) and a body plan that says what
the skeleton is (two legs, four, wings, a fish's spine) and how bulky each
limb is. Each limb is a tapered capsule that rides on its bone, so a frame
is posed by turning the bones and carrying each limb's points with its own.
A `PoseWalk` walker goes down the skeleton from the hips, turning each bone
by its own angles on top of its parent's.

Every frame the game's own model has is kept, by name and in order, and
posed from its name: the run of frames a name belongs to (`run3` is the
third of `run1`..`run6`) says the action and how far through it the frame
is. Walking and running swing the legs and the arms against them;
attacking lifts the striking arm and brings it down; pain throws the body
back; dying topples it to the floor; standing breathes. Quake III's players
are three models (legs, torso, head) joined by tags, and their animations
come from the frame ranges their `animation.cfg` gives.

## Bone.offset

Where the bone's joint is from its parent's, at rest, and how long
it reaches (along its own -z: limbs hang down) and how thick it is.

## Bone.pitch

The bone's turn at the frame being posed (degrees about x, y, z).

## Bone.world

Where the bone stands in the frame being posed: its joint and axes.

## Wears

A solid a bone carries: its flesh, armour or horn.

## turned

A rotation of `v` about x (roll), y (pitch) and z (yaw), degrees.

About x.

About y.

About z.

## PoseWalk

Places every bone for the frame being posed: each bone's joint is its
parent's frame carrying its offset, its axes its parent's turned by its
own angles.

## carried

A child's frame: its joint at `offset` in its parent's frame, its axes the
parent's turned by its angles.

## Gather

Every bone under (and including) `start`, parents before children.

## Body

A body: its skeleton's first bone (the hips, or a fish's or a flyer's
body), its plan, and how high its hips stand at rest.

## body_plan

What kind of body a character's path calls for, and how big it is.

## build_body

Build a body of a plan; proportions from its size and seed.

Flesh under gunmetal, mostly, as the games' creatures are; now and
then leather, a green hide or stone, brass or red plate.

Two legs (a biped, a brute, a giant, a flyer's dangling ones).

Turned up by a roll, not a pitch, so it still faces +x as the games'
models do.

## actions_of

The action a frame's name belongs to and how far through it the frame
is: the name's letters say the action, its number the step, out of how
many frames share those letters.

## action_kind

What an action's name means for the body.

## pose_bones

Turn the body's bones for one frame of an action, `t` from 0 to 1 through
it (an action that loops comes round to its start).

The rest angles each plan's builder set: limbs hang, torsos point up.

Arms held a little away from the body, elbows a little bent, and a
brute's back hunched: a body ready to move, not a statue's.

Wind up, strike, follow through.

Over backwards (or to a side, by seed), the knees giving first.

Standing: breathing, a little sway.

## Traits

What a creature's name says of how it is made: armoured, helmeted,
horned, spiked, clawed, lumpy (living flesh, not plate), carrying a pack.

## on_bone

A place on a bone at rest: `f` of the way along it, `ahead` forward of
it and `side` to its side.

## limb

A bone's flesh along it: a tapered capsule.

## lump

A lump on a bone: an ellipsoid with the bone's axes (`rx` forward, `ry`
across, `rz` along it).

## slab

A plate on a bone: a rounded box with the bone's axes.

## point_from

A horn, spike or claw: a capsule tapering to a point.

## dress

Dress a body at rest: every bone `Wears` its solids, by the body's plan
and its name's traits. The body's bones must stand where the rest pose
puts them.

A brute is broad, but not so broad its arms vanish into it.

A face: eyes under a heavy brow, a nose, cheekbones, ears.

A blade held forward and up from the fist.

## Skin

A body's mesh carried by its bones: each point at rest, the two bones
that hold it most and how much, and where it sits in each one's frame at
rest, so it can be posed with them.

## Skin.posed

Its points at the bones' present pose.

## skin_of

The skin of a dressed body at rest, its points those of the bones in
`names` (all of them when empty), at most `budget` of them.

Where materials meet a point is made once for each, so the mesh is
sampled more coarsely until the whole still fits.

## point_budget

How many points a model of `kind` may have (Quake's 1024, Quake II's
2048, about a thousand a Quake III surface), room left for its other
surfaces' tokens.

## armed_kind

Whether a character carries a gun in its hands.

## fit_to

Points scaled and moved so the body's rest pose fills the original's
first frame: as tall as it, its feet on its floor, centred on it.

Each way across as far as the original's box reaches, but never
more than 1.8 times (or less than 0.6 of) the height's scale: a
weapon held out at arm's length should not stretch the body.

## character_doc

A character model (Quake's or Quake II's, one piece) as a document: a pose
for each of the original's frames, by its name, fitted into the original's
first frame. `first_low`/`first_high` are that frame's box.

Any further surfaces keep their names with a token piece each.

## Q3_ANIMATIONS

The animations of a Quake III player's animation.cfg, in its order
(bg_public.h animNumber_t).

## animation_ranges

The frame ranges of an animation.cfg: (first, count) for each animation
in order.

## q3_action

The body action and its progress for frame `frame` of a player's `part`
("lower" or "upper"), from its animation ranges; legs' frames are
numbered after the both-part ones, as cg_players.c CG_ParseAnimationFile
renumbers them.

## in_frame

Points in world space as seen from a tag's frame.

## player_part_doc

One part of a Quake III player ("lower", "upper" or "head") as a document:
a pose at each frame from its animation, its tags (tag_torso on the legs;
tag_head and tag_weapon on the torso) where the skeleton puts them, each
part's points in the frame of the tag it hangs from, all scaled so the legs
stand as tall as the original's (`legs_low`/`legs_high`, the legs' first
frame).

The scale: the rest pose's hips over its feet to the original legs.

The torso moves on the legs' tag: its own frame has no lean of the whole.

A bone grows down its frame (limbs hang); the head stands up
from the neck its tag is at, so it is turned half about its
forward axis.

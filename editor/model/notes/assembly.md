# assembly

Models put together as the game puts them together, to be looked at as
one: a Quake III body, whose legs, torso and head are models of their own
joined each frame through the tags `tag_torso` and `tag_head`, with what it
holds on `tag_weapon`; and a weapon as the player sees it in hand, which in
Quake III rides a hand model's `tag_weapon`. The joining is the engine's own
(`lerp_tag`, `Placement.on_tag`); what is made here is one model whose
frames are the figure's, so that whatever shows a model shows the figure.

## standing

Where a figure stands before anything is hung on anything: at the origin,
facing along x.

## placed_points

A model's points at one of its frames, carried to where a placement puts
them: one list for each of its surfaces.

## clip_frames

The frames a sequence of a body plays, in the order it plays them.

## rule_frames

The frames a weapon in hand shows: at rest, and then through a shot. A
last frame below zero is the model's last.

## begun

Start a figure's model: a surface for each surface of each part, named by
the part, with no frames yet.

## body_model

A body as one model. Frame i of it has the legs at `legs[i]` and the
torso at `torso[i]` (the shorter list going round again), the torso on the
legs' `tag_torso`, the head on the torso's `tag_head`, and a weapon, when
there is one, on the torso's `tag_weapon`. A part whose tag is missing is
left where the part it should hang from stands.

## held_model

A weapon as it is held in view, as one model: at each of `frames`, the
gun's own frame; or, when it rides a hand, the gun (and its barrel, on the
gun's `tag_barrel`) placed on the hand's `tag_weapon` at that frame of the
hand. The eye is at the origin, looking along x.

# playback

A model's frames played: which frame comes next within a range, the
frame between two frames, the edges of the triangles that face the eye, and
a box as a mesh, to keep a model's bounds as a part of it.

## frame_after

The frame after one when frames from `first` to `last` are played: on
round to `first` when it loops, else staying on `last`. A range that is the
wrong way round, or outside the model, is the whole model.

## edges_between

The edges part of the way from one frame's to the next's. The first
frame's own when the two do not have the same edges.

## facing_edges

The edges, each once, of the triangles of a model's frame that face an
eye: the games wind a triangle clockwise as seen from outside.

## box_corners

The eight corners of a box, in the order `box_mesh` has them.

## box_mesh

A box as a closed mesh of twelve triangles, facing outward as the
editor's meshes do.

## SEQUENCES

What a Quake III body's sequences are called, by their numbers in its
animation.cfg: six of the whole body, seven of the torso, twelve of the legs.

## sequence_range

How a part of a body plays a sequence of its animation.cfg, whose rows
are [first, count, looping, fps]: [first frame, last frame, frames a
second, 1 when it plays round]. The legs' file has none of the torso's own
frames, so the legs' sequences begin that many sooner. None for a sequence
the part does not play.

## share_stepped

How far from one frame to the next is drawn, when only so many frames
are drawn between the two (none asked: wherever it has got to).

## box_round

The box round some points: [low, high].

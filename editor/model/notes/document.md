# document

A model being edited, as a graph: the model, its parts (each a mesh of
its own, with its own skins), each part's poses (where its points stand at
each frame) and its tags (places other models are hung from). A model may
have bones as well: each jointed to those that hang from it, each with a
grip on the points it carries of each part, to pose the model by.

A part's triangles and its places on the skin are the same at every frame;
only the points move. So a tool that moves points works on one pose or on
all of them, and a tool that changes the triangles is carried to every pose
by a walker, which leaves each pose with the same points in the same order.

A model's bones: made, jointed, given points to carry, posed, spread
between frames and kept as text. Declarations live in document.jac.

## HasPart

A model has its parts, in order.

## HasPose

A part has a pose for each frame, in order.

## HasBone

A model has its bones.

## Jointed

A bone is jointed to each bone that hangs from it.

## Holds

A bone has a grip on each part it carries points of.

## Bone

A bone: where its joint is and where it reaches to, at each frame, and
the colour it and what it carries are shown in.

## Grip

What a bone carries of one part: points by number, and how much of each
(from nothing to all of it).

## Pose

Where a part's points stand at one frame.

## Part

A part of a model: a mesh with skins of its own, and what of it is picked.

## Part.tints

A colour for each point (below zero for a point with none), or
nothing when no point of the part has been given one.

## Tag

A place on a model that another is hung from: where it is at each frame,
and how it is turned (three axes a frame).

## PartState

A part as it was, whole: what an edit is undone to.

## BoneState

A bone's ends as they were, at every frame.

## ModelStep

One edit of one part: how it stood before and after. A pose made with
bones changes more than one part, and the bones: the other parts as steps
of their own in `rest`, and the bones as they stood.

## Swing

Carry a turn or a move down a bone and all that hangs from it, at one
frame. The walker starts on the bone and takes its ends where they go, then
goes to each grip it has and on to the bones jointed to it, which go round
whole: ends and all. Of the points it does not move any itself: it gathers,
for each part it meets, how much of each point the bones it passed carry
between them, for the points to be moved once by that much.

## Swing.start

The bone asked for turns about its own joint, which stays;
one that hangs from it is taken round, joint and all.

## Reshape

Carry a tool to every pose of a part (or to one). The walker starts on
the part, visits its poses in turn and leaves each with its points as the
tool left them; the triangles and the skin the tool made are the same for
every pose and are left on the walker for the part to take.

## Reshape.only

The one frame to work on (every frame when below zero).

## Reshape.guide

The pose that says where things are, for tools that measure.

## Reshape.shape

Another frame than the one asked for: left as it is. (A tool
that changes the triangles is never asked for one frame.)

## ModelDoc

The model: what it is called, which frame and part are in hand, and the
edits made, to undo.

------------------------------------------------------------------
What is picked

------------------------------------------------------------------
The whole model

------------------------------------------------------------------
Frames

------------------------------------------------------------------
Tags

------------------------------------------------------------------
Bones (impl/document.rig.impl.jac)

## ModelDoc.frames

How many frames the model has: its first part's.

## ModelDoc.part

The part in hand, or none when the model has no parts.

## ModelDoc.mesh

A part's mesh at a frame (the frame in hand when below zero).

## ModelDoc.add_part

Add a part from a mesh: it stands the same at every frame the model
has (one, when this is its first part).

## ModelDoc.state

A part as it stands, whole.

## ModelDoc.reshape

Carry a tool to the part in hand and remember how it stood before.
False when there is no part, or the tool changed nothing.

Other points than there were: each keeps its colour, or takes its nearest's.

The triangles are others now: what was picked by number is
not what those numbers mean any more.

## ModelDoc.tint_points

Give points of the part in hand a colour (or below zero, none), as
one edit. False when there is no part, no such point, or nothing changed.

A part none of whose points has a colour has no colours.

## ModelDoc.reskin

Give the part in hand other places on its skin, as one edit. False
when there are not two numbers for each of its points, or nothing changed.

## ModelDoc.undo

Undo the last edit. Answers what it was called ("" when there is none).

## ModelDoc.pick_points

Pick points of the part in hand: those numbered, alone or added.

## ModelDoc.pick_faces

Pick triangles of the part in hand, and with them their points.

## ModelDoc.pick_facing

Pick the triangles that face toward where one looks from, or away.

## ModelDoc.picked_middle

The middle of what is picked (of the whole part when nothing is).

## ModelDoc.bounds

The box round every part at a frame: [low, high].

## ModelDoc.faults

What is wrong with the model: each part's mesh faults, and parts
that do not have the frames the first has.

## ModelDoc.match_frames

Give every part the frames the first has: missing ones are copies of
its last, and ones too many are dropped. Answers how many parts changed.

## ModelDoc.copy_frame

Add a frame after one, a copy of it in every part. Answers its number.

The poses are kept in order by taking them all off and
putting them back with the new one in its place.

A tag stands in the copy where it stood in what was copied.

## ModelDoc.drop_frame

Take a frame out of every part. A model keeps one frame at least.

## ModelDoc.move_frame

Move a frame to another place in the order, in every part.

## ModelDoc.add_tag

Add a tag at a place: there at every frame, turned as the model is.

## ModelDoc.move_tag

Put a tag somewhere else: at the frame in hand, or at every frame.

A tag from before the model had so many frames.

## ModelDoc.turn_tag

Turn a tag about one of the world's axes where it stands, by degrees:
at the frame in hand, or at every frame. What hangs from it turns with it.

## ModelDoc.bone_parent

The bone a bone hangs from, and those that hang from it.

## ModelDoc.add_bone

Add a bone from one place to another, the same at every frame,
hanging from the bone named (from none when no name is given). None
when the name is taken or empty, or there is no such bone to hang from.

## ModelDoc.continue_bone

Carry a chain on: a new bone from the end of one to a place, hanging
from it.

It starts, at every frame, where the bone it carries on from ends there.

## ModelDoc.drop_bone

Take a bone away: what hung from it hangs from what it hung from,
and the points it carried are carried by nothing.

## ModelDoc.set_bone_end

Put one end of a bone somewhere else at the frame in hand (or at
every frame), leaving what it carries where it is.

## ModelDoc.grip

The grip a bone has on a part (made when asked for and missing).

## ModelDoc.hold_points

Give a bone points of the part in hand to carry, each by a weight;
what other bones carry of them is cut down to what is left of one
whole. Answers how many points the bone took.

What the other bones carry of these points fits in what is left of one whole.

## ModelDoc.release_points

Let go points of the part in hand: from the bone named, or from every
bone when no name is given. Answers how many were let go.

## ModelDoc.hold_nearest

Give every point of every part to the bone it is nearest at the
frame in hand, wholly. Answers how many points were given.

## ModelDoc.point_shares

How much of a point of the part in hand each bone carries: the bones'
names and their shares, for those that carry any.

## ModelDoc.point_tints

The colour each point of a part is shown in: its bones' colours mixed
by their shares, what is left of one whole going to `plain`.

## ModelDoc.rig_states

Every part and every bone as they stand, to undo a pose to.

## ModelDoc.swing_bone

Turn a bone about its joint by degrees round an axis, at the frame in
hand: what it carries goes with it by its shares, and all that hangs
from it goes round whole. One edit.

## ModelDoc.shift_bone

Move a bone and all that hangs from it, at the frame in hand.

## ModelDoc.spread_frames

Spread the frames between two evenly: points and bones' ends alike.

A bone's two ends go as two points do.

## ModelDoc.keep_pose

Keep an edit that changed parts and bones: what stood before, against
what stands now. False when nothing changed.

Only bones moved: the step still names a part, which it leaves as it is.

## ModelDoc.rig_text

The bones as text, to keep beside a model's file, and read back.

The colours its points were given, in the points' order.

## ModelDoc.read_rig

Only when they are the colours of the points it has.

# layhandle

Handles that lie on a face and say how its material lies there: a dot,
and from the dot an arm along each of the two ways the material runs, each
as long as one repeat of it. Taking the dot somewhere slides the material;
taking the end of an arm somewhere stretches the material that way and
swings that way round, the other staying as it was (so the two need not
stay square: a shear); or turns both together; or only stretches.

## plane_frame

Two unit vectors at right angles in the plane a normal faces.

## turned_in

A vector lying in a plane, turned in it by an angle in radians
(anticlockwise seen from the side the normal points to).

## onto_plane

A point dropped straight onto a plane.

## lay_arms

The two arms of a face's material: in the face's plane, how far and which
way a point goes for the material to run `wide` texels along its first way
and none along its second, and `tall` along its second and none along its
first. None when the material lies edge on to the face.

How fast the material runs each of its ways along each of the frame's.

## swept_between

The angle in degrees from one vector of a plane round to another.

## lay_dragged

How a face's material lies once a handle on it has been taken to a place.
The handles stand at `anchor`; `part` 0 is the dot there (the material
slides with it), 1 the end of the arm along the material's first way and 2
of the arm along its second. An arm's end follows the pointer, stretching
and swinging that way alone (in steps of `turn_step` degrees when given);
`how` "turn" turns both ways together and stretches neither, and "size"
stretches the one way and swings nothing. None when nothing would change.

What was under the dot is under it still, where it has gone.

# pain_render_smoke

Check native pain and death poses, and mid-reaction save restoration, with original assets.

## with entry

The infantry stands at the first clear spot round the player, the
soldier at the next but one.

Room for a body there, not only a line to it.

Let both settle on the floor before anything is done to them.

infantry_pain drew pain1 or pain2, ten frames each, and both stagger
back 9 units over the first five (less where a wall stands behind).

infantry_die draws one of three deaths; soldier_die takes death3 for
a head shot. Both are caught part way through, striding as they fall.

soldier_move_death3 falls back 15 by 1.2 in its first three frames.

# overlays

What a brush is for, when it is not a wall: the volumes that set things
off, and the brushes a player cannot see that hold him in, tell the
compiler where to look, or are left out of the picture. An editor shows
these apart from the rest, each kind in a colour of its own.

## UNSEEN_WORDS

The words in a material's name that say a brush is not there to be seen,
with what each makes it.

## brush_kind

What kind of brush this is, of the kinds shown apart: "trigger" (a volume
that sets things off: a brush of a `trigger_` entity, or in the trigger
material), "clip" (it stops movement and is not drawn), "hint" (it is for
the compiler: hint, skip, caulk, nodraw), or "" for a brush like any other.
`materials` are the materials of its sides.

A game's own spellings: common/clip, e1u1/clip, clip_monster ...

One side that is seen makes it a brush like any other.

## kind_tint

The colour each kind is outlined in.

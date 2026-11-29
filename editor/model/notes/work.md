# work

A model's work file: everything the editor knows of a model, as text a
line at a time. The games' files keep a model as a game draws it (points as
bytes or sixty-fourths, no bones, nothing of what was in hand); this keeps
the graph as it is, so work is taken up where it was left: the parts with
their poses to the last decimal, what is picked of each, the tags, the
bones with what they carry, and the frame and part in hand.

    qpmodel 1
    model <name>
    hand <frame> <part>
    part <name>
    skin <name>
    corners <numbers>
    uvs <numbers>
    picked points|faces <numbers>
    pose <name>
    points <x y z ...>
    tag <name>
    at <origin: x y z> <three axes: nine numbers>
    rig
    <the bones, as a .rig file has them>

## work_name

A name as one line holds it: no ends of lines in it.

## work_text

The model as its work file's text.

## doc_from_work

A work file's text as a model again. None when it is not one, or a line
of it cannot be read; a part's numbers that point past its points make it
no model either.

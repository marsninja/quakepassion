# graph

Recipes as graphs: every generated picture is made by a graph of
operators, each an `Op` node, joined by `Feeds` edges from the ops whose
results it takes (an edge's `slot` says which of its inputs it is). An
`Evaluate` walker starts at the op whose result is wanted, walks back over
the edges into what it needs (depth first, so an op's inputs are made before
it), and on its way out makes each op's result and keeps it on the node, so
an op two others take from is made once.

A recipe is written through a `Recipe`, which makes the nodes and edges:

    r = Recipe(seed=hash_label(0, "metal1_2"));
    plate = r.op("panels", {"nx": 2.0, "ny": 2.0, "seam": 2.0, "bevel": 3.0});
    lit = r.op("shade", {"depth": 3.0}, [plate]);
    out = r.op("ramp", {}, [lit], "3b3b4b,8b8b9b");
    picture = r.picture(out);

Everything an op makes is a pure function of its kind, its numbers, its
text and its inputs, so a recipe's `signature` (all of those, in order)
names what it makes: the bake keeps what it made under that name and makes
it again only when the signature changes.

## Made

What an op makes: a field or a picture.

## Op.words

The op's own words in a recipe's signature.

## Evaluate

Makes the result of every op the start needs, inputs first.

## Sign

Writes the signature of what an op makes, its inputs before it.

## Recipe.release

Let go of everything the recipe made and of its graph: each op's
result, and the edges between the ops, so a bake that makes thousands of
pictures does not keep every step of every one.

## Recipe.op

A new op of `kind` taking `inputs` in order. Each op draws its own seed
from the recipe's, by its place in the recipe, unless `numbers` gives
one ("seed").

## signature

What a recipe makes, named: every op it takes, in the order they are
made.

## ramp_of

A ramp's colours from text: hex colours joined by commas.

## make

Make one op's result from its inputs.

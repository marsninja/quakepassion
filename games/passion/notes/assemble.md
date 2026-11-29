# assemble

A level assembled from prefabs: a chain of them chosen by the seed, laid
out and raised (`prefab.jac`).

Two libraries:

- `derived`: the originals' own stretches (`derive.jac`), e1m1's and
  e1m2's for now, mixed: a level begins in a stretch holding an original's
  start, goes on through two or three stretches from either, and ends in a
  stretch holding an original's way out (another original's than the one
  it began in, when there is one). Its lights are the originals'.
- `handmade`: prefabs written after every original of the three games
  (`prefabs/<original>.jac`, gathered in `prefabs/library.jac`), mixed in a
  tree: a level begins at any original's start stretch and goes on through
  a flow or two to a hub. From the hub a branch of stretches leads to a key
  room and ends there; the hub's way on is locked by that key, so the key
  is fetched and the branch walked back. From level 2 a second hub and
  branch lock the way on with the gold key, and the level ends at a gate
  that wants it (else at an end, or a gate wanting the silver key). No
  stretch follows itself. It is dressed as every Passion level is, each
  stretch in its own original's materials.

## Assembly

A level assembled: its massing and spaces, its dressing, what it holds,
the prefabs it was made of, and notes on how it went.

## pick_stretch

A stretch of the library for a role, [original, name]: most of the time
one of `focus`'s (always under QP_PREFAB_PURE=1), now and then a guest from
the rest of the library, and not one the level already holds (`used`, each
`original:name`, which it joins) while another will do: the rest of the
library before a stretch comes round again.

## solo_chain

One stretch alone between the testbed's plain rooms, to try it
(QP_PREFAB_SOLO=original:name:role): a start before it, the way out after
it; a key room hung off a start whose way on its key unlocks; a gate after
a start whose branch holds its key.

## prefab_chain

The hand-made prefabs of one try as a tree joined by `Next`, its root
first: the library's stretches mixed, with a key's branch off each hub
(the module's note says how). `grand` lets it be as long as it may be; a
try that did not fit is made shorter. QP_PREFAB_FOCUS names an original
(or several, a comma between) whose stretches are taken first (to try
them).

The branch to the key, ending at its room.

The way on from the hub, locked by the key.

## derived_chain

A chain of the originals' stretches, joined by `Next`: one that begins
an original, two or three from the middle of either, one that ends an
original (another's than the first, when one can).

## PROVISION_RATE

The rate a fight is reckoned at when supplies are shared out: about the
start's guns (the nailgun, the machinegun).

## provision

Supplies for a level made of hand-made prefabs, after what each stretch
put down: health where every second foe stands (every one of Quake II's),
more by each heavy foe for what it costs to fight, and ammunition where
every third does (in the foe's own game's kinds, for the weapons the start
gives, there for the taking once it falls), and at the start the weapons
both Quake's and Quake II's foes want, so either game's ammunition feeds
one of them.

What the heavy foes cost past what a light one does (the budget's own
estimate of a fight, with the start's guns): health for it, a pack of
health a 25 owed; armour by a foe that costs 60 or more; and
ammunition by how much there is of a foe to kill.

Quake II's foes hit harder for their numbers: health at every one.

Beside the foe, a step round it each.

At the start itself: wherever the start lies turned, there is floor.

## settle_chain

Move every prefab of a laid chain so the whole stands inside a massing
with `PREFAB_MARGIN` cells to spare; answers the massing's size.

Its ways back.

The passage into it, from the prefab before it in the tree.

## assemble_prefabs

Assemble a level from prefabs for a seed and a depth: a chain laid out
(another chain tried when one does not fit), raised and dressed. None when
no try fits (`notes` says why). `weaving` 2 weaves it in full (ways
back, hatches, windows, shortcuts), 1 without hatches, 0 not at all.

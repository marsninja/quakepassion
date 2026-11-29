# prove

Proving a level graph: that the level can be finished, whatever geometry
carries the graph.

A player's state is a place and the tokens held (keys taken, gates opened);
tokens only grow. The proof searches every state the *may* moves reach from
the start, and asks of each whether the way out is reached from it over
*must* moves, taking tokens where their openers are done and passing gates
only with all they need. The level finishes when the start's state does;
a softlock is a state that does not, outside a death place (the level
begins again from a death). An arena has no way out of its own: there, the
way out is the start's own places, so no state may strand a player from the
rest of the arena.

Each token is then left out in turn: the ones the level cannot be finished
without are the ones it requires. Each place's stage is the smallest
holding of tokens it is first reached with: the level's progression.

## Proof

What a proof found.

## Proof.states

States the possible moves reach, and those with no sure way on.

## Proof.route

The sure route from the start to the way out: areas in order, and
the holding at each.

## Search

The search's view of a graph: per area, the sure and possible steps
([to, tokens wanted]) and the moves they are (`ways`, beside `maybe`), what
being there gives, the death places, the starts and the ways out.

## Search.gives_if

Per area, the tokens it gives only once others are held (a
counter's door, opened by the last of its buttons): [bit, needs].

## Search.exit_wants

Per area, the tokens its way out takes beyond being there.

## Search.give

What being in `area` holding `held` gives: its tokens, and those
whose needs its own tokens and `held` complete.

## Search.out_with

Whether `area` holding `held` is out: a way out, with the way out's
token when the level has one and what this way out takes.

## search_of

The search's view of a graph, with some tokens left out (nothing gives
them).

## bits_of

How many tokens a holding has.

## prove

Prove a graph (with some tokens left out).

## reach_states

Every state the possible moves reach from `first`.

## good_states

The states (of those seen) from which the way out is reached over sure
moves. Larger holdings first: a sure move into a place that gives more
leads to a holding already settled.

## sure_route

The shortest sure route from the start to the way out, tokens gathered
on the way (breadth first over states).

## explain_proof

A few lines on why a proof failed: where the states that strand a
player are (and what kind of place), and the ways the search found barred
from what the start reaches.

The first trap: what it reaches for sure, and the possible-only moves
out of that (what the level would need to be sure of).

The edge of what the start reaches for sure (tokens taken on
the way): the possible moves that leave it.

## prove_level

Prove a graph in full: the proof, the tokens it requires (each left out
in turn; a proof a token, so only when `required`), and each place's stage
written onto it.

## mark_stages

Each place's stage: the smallest holding (fewest tokens) any reachable
state has it with; -1 where nothing reaches.

## prune_traps

Prune a graph that finishes but strands a player somewhere: the places
no reachable state can ever leave for the way out (pits, pockets, ledges
fallen to), when nothing needs them (no opener is done there, it is not the
start nor a way out, and no body dies there) are taken out, with the ways
into them; again until the graph proves clean or nothing more goes.
Answers how many places went. A level made from the graph has none of
them: no pocket to fall into.

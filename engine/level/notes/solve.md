# solve

Solving a level graph: the plan a player follows from where they stand,
with what they hold, to the way out.

The proof's own search (`prove.jac`), begun at the player's place and
holding: the cheapest way over the graph's moves to the way out, a token
taken where its opener is done from. The plan is a chain of steps, each a
node: a `MoveStep` for each move taken, and a `DoStep` where the way needs a
token taken (press, touch, shoot, pick up, kill: at its opener's point).
The breadcrumb trail lays its motes along the plan's first steps; the player
(`engine/world/plan_player.jac`) walks the whole chain.

A plan is made again whenever what it stood on changes: the player is
somewhere it did not lead, a token came or went (a door shut again), or a
step failed. A failed step is *banned* (that move from that place, that
token from that place), so the next plan goes another way: what the level
showed the graph had wrong, kept for the rest of the level.

## SOLVE_TOKEN_COST

What taking a token costs the plan over the way's length: a token is
taken only when no way round it is that much shorter, so a plan leads
past a secret's button to what the level needs. A move the graph is
only sure might work (a hard jump) costs three times its length, and a
place a body dies in (lava, slime) is gone into only when nothing else
will do (a player already in the slime, wading out).

## Step

One step of a plan, from place `area`.

## MoveStep

A move to place `to`: its kind (botlib's travel types), the mover it
rides, where it is taken from and arrives, its time (hundredths of a
second), and whether the graph is sure of it.

## DoStep

A token taken where the player stands: its opener's kind (press, touch,
shoot, pickup, kill), the token, the opener's point, and what stands there
(a key's or a monster's classname).

## Plan

A plan: from `area` holding `held`, whether it reaches the way out
(else it only leads to the nearest token to be had), and why there is
none when there is none.

## Plan.steps

Its steps in order.

## Bans

The steps a player found do not work, kept for the rest of a level or
until a time (`now` is the level's clock as the plan is made): moves
(`area:to:kind`) and tokens taken from a place (`area:token`).

## Solver

A level graph made ready to solve: the search's view, its places by
area, and what each place gives with the bans taken off.

## Solver.falls

Falls (found by running a body off a ledge) are moves only a graph
proof takes: no router follows them.

## Solver.gives

What being in `area` holding `held` gives, without the tokens banned
there.

## Solver.solve

The plan from `area` holding `held`, the player at `origin`; a way
out in `passed_over` does not count (one back to a level already
played).

## Solver.begin

The same plan's search, not yet run: for what can't stop the game for
it, a piece at a time (`SolveJob.run`).

The search begins holding what this place gives too.

## Solver.takes

The steps that take each token of `gained` in `area`: each its
opener done from there nearest `near`.

## Solver.token_bit

The bit of `token`, 0 when the graph has none.

## Solver.held_words

A holding in words: its tokens' names.

## SolveJob

A plan's search under way: its states so far, run as far as it is let.

## SolveJob.came

Each state's way there: the state before and which of its ways.
Plain numbers, not a list each: a search's worth of lists is a frame's
time to free.

## SolveJob.run

Search on for at most `states` states (0: until it ends); answers
whether the plan is made.

## SolveJob.lay_out

The search ended: its way as the plan's chain of steps.

The states back to the start, and the tokens the way's steps want
(and the way out, when it wants one): only those are taken. A token
taken on the way and wanted by nothing (a button seen in passing)
is no step.

## solve_link

Put `step` after `last` in `plan` (first when there is none).

## solve_heap_push

Push onto a binary heap of [cost, state] (cheapest first).

## solve_heap_pop

Pop the cheapest of a binary heap of [cost, state].

# gib_tests

## test only a hit far enough past zero health gibs, at each game's threshold

Q2 soldiers gib at exactly their gib_health of -30.

Q1 zombies always come apart; monsters without gib models never do.

## test Q2 corpses soak damage until they gib, Q1 corpses take none

Shots stop at a Q2 corpse's low box but pass over a Q1 corpse.

## test gibs fly from their linked models, settle on the floor and fade

Only the Q1 head outlasts the 10 to 20 second fade.

## test Q3 bodies left behind soak shots and splash until they gib

CopyToBodyQue keeps the dead player's health; a body already past
GIB_HEALTH takes no more damage.

Shots meet the body's lowered box: 24 to 8 units below its origin,
which is its eye height (26) below the recorded eye.

At GIB_HEALTH (-40) it bursts into its gib models and is gone.

A player's machine gun and a rocket's splash reach bodies too.

The body that was already past GIB_HEALTH is still lying there.

## test no body is left in a nodrop void, and bodies do not block movement

CONTENTS_NODROP below z=-500 (as the void around q3dm17).

CONTENTS_CORPSE is not in MASK_PLAYERSOLID: a player walks through.

## test a Q3 bot killed in a nodrop void is not gibbed, until its body is hit again

CONTENTS_NODROP below z=-500 (as the void around q3dm17).

g_combat.c player_die: "never gib in a nodrop".

body_die: a later hit finds the body at GIB_HEALTH.

On solid ground the same blow gibs at once.

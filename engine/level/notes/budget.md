# budget

The budget: health, armour and ammunition along the route a proof found.

A ledger is walked along the sure route. Supplies standing in the places it
passes, or in sight a short detour off it, are taken; each monster is fought when the route first comes where
it stands or sees it within 640 units. A fight is won with the best weapon
held that has the ammunition for it (the melee weapon at worst): it costs
the monster's health in ammunition, and its damage a second for as long as
killing it takes (twice that in melee), armour taking its share. The ledger
says how low health fell and what was left; it is an estimate of the
fights, not a simulation of them.

`stage_budget` sums what each progression stage of a level holds (the
threat of its monsters, the health, armour and damage in ammunition of its
supplies): the curve a level made from it is cast to.

## Arm

A weapon for the ledger: the ammunition it spends, the damage a unit of
it does, the damage a second it deals (melee: no ammunition).

## BUDGET_DETOUR

How far off the route a supply in sight is fetched, and the share of a
fight a player stands exposed to a foe's fire (the rest is cover and
dodging).

## BUDGET_FOES

Monsters: [health, damage a second to a player it fights].

## foe_stats

A foe's [health, damage a second]; unknown ones are middling.

## arm_of

A weapon's rules; None for one not known.

## supply_of

What a supply gives, as (kind, amount) pairs: `health`, `mega` (health
over the maximum), `armor:<share it takes>`, an ammunition's kind, or
`weapon` (amount ignored).

## start_kit

What a player starts with in each game: weapons (game:classname) and
ammunition.

## Budget

The ledger along a route.

## Budget.take

Take a supply.

## Budget.fight

Fight a monster: with the best weapon that can kill it, else in melee.

## budget_route

Walk a sure route with a ledger that starts as `kit` (copied).

What stands where the route comes is taken before what is fought
from there (the start's weapons before the foes in sight of it).

A supply on the way, or a short detour off it in sight.

## stage_budget

What each progression stage holds: stage -> [threat (the monsters'
health), health, armour (as what it absorbs), ammunition (as damage it
does with the best weapon of its kind)].

## ammo_damage

The damage a unit of an ammunition does with the best weapon that
spends it.

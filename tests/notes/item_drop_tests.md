# item_drop_tests

## test a team shows one member and respawns a random one (RespawnItem)

Benched members never come back on their own.

Take it again wherever it appeared.

## test a Q2 item team starts with one member chosen at random and keeps to it

droptofloor hides the whole team and DoRespawn shows rand() % count;
nothing respawns in single player (mine3's megahealth or body armour).

The one that is away cannot be picked up and never comes back.

A team of one is simply present.

## test an untouchable item is shown and stays where it is

ITEM_NO_TOUCH: droptofloor takes its touch away (a power cube in its
socket, shown once its trigger spawns it).

## test a dying player drops its weapon and powerups, which vanish after 30 s

The body's origin stands 24 units over the floor, its eye 26 above that.

Drop_Item throws each from the body's origin: the weapon straight
ahead, the powerup 45 degrees round, rising at first.

They land a unit off the floor (their boxes reach 15 down) some way out.

The quad keeps the carrier's remaining whole seconds.

The rest are freed after thirty seconds.

A dropped item stops dead against a wall (physicsBounce 0) and drops.

Machine guns, gauntlets and empty weapons stay with the body.

## test powerups dress bodies and weapons in their shaders

Invisibility replaces the model; regeneration flashes a tenth of the time.

## test dropped items are kept in saves: where they lie, the time they have left and a throw in the air

The railgun comes to rest; the quad is thrown again and still flying.

A fresh level has the drop table and none of the dropped items.

Bots are told of them again (BotUpdateEntityItems watches the serial).

## test a thrown item rests on player clip in Q3 and falls through it in Q2

Q3 G_RunItem traces with MASK_PLAYERSOLID less bodies; Q2
SV_Physics_Toss traces an item with MASK_SOLID.

Brushes as a Q2 or Q3 map loads them: a floor with its top at 0
and a sheet of player clip from 92 to 100 over it.

# pickups

Shared item contacts, inventory effects and arena respawn behavior.

## PickupRule.mins

The low corner of a Q1 item's box about its origin (items.qc setsize:
health and ammo '0 0 0', armor and weapons '-16 -16 0', keys, sigils
and artifacts '-16 -16 -24'); every one is the player hull's size. Q2
and Q3 items are 15 each way about their origin.

## RaiseCapacity

Raise an ammunition limit without granting ammunition (Q2 bandolier/pack).

## Pickup

An item. Q2 and Q3 items may belong to a team, of which one member is
present at a time (`benched` marks the rest); `jitter` is Q3's `random`
respawn spread; `dropped` items were thrown by a dying player and vanish after
`lifetime`. An `untouchable` item is shown but never picked up (Q2
ITEM_NO_TOUCH: a power cube sitting in its socket).

## ItemTeam

g_main.c G_FindTeams for items: every item with the same `team` key is in
one chain, and g_items.c RespawnItem brings back a random member of it.

## ItemTeam.pick

A random member (rand() % count).

## start_item_team

Q2 g_items.c droptofloor and DoRespawn: every member of an item team
starts hidden and, a frame later, one chosen at random (rand() % count)
appears. Items do not respawn in single player, so the rest never do.

## respawn_wait

The respawn wait after a pickup: g_items.c adds crandom() * random, at
least a second.

## item_view

The view that traces an item's own box. Q1 items.qc gives every item
setsize('0 0 0', '32 32 56'), the player hull's size with its origin at the
box's low corner; Q2 droptofloor and Q3 ITEM_RADIUS make it 15 each way.
Q2 droptofloor and SV_Push and Q3 FinishSpawningItem and G_MoverPush trace
an item with MASK_SOLID, which no clip brush stops.

## item_lift

An item's position less the origin of the box its view traces. A Q1
item is traced in the player hull (SV_HullForEntity), whose origin sits at
the item's origin plus the hull's reach below it past its own low corner;
Q2 and Q3 boxes are centred.

## Landing

Where a newly spawned item ends up.

## drop_to_floor

Put a newly spawned item down as its game does. Q1 PlaceItem lifts it 6
units and droptofloor traces its box 256 down (SV_Move, which carries a box
starting partly in solid on out of it to the floor below); an item that
finds no floor there, or never gets out of the solid, fell out of the level
and goes. Q2 droptofloor traces 128 down and leaves the item wherever that
ends, to fall on from there (MOVETYPE_TOSS); one starting in solid goes. Q3
FinishSpawningItem traces 4096 down unless the item is SUSPENDED; starting
in solid, it goes.

PF_droptofloor: fraction 1 or allsolid fails; else the end.

## remove_pickup

Take a dropped item out of the world.

## touch_reach

Where a player's origin can be, less an item's origin, for the player to
touch the item, by game (the player's box is `body_mins`..`body_maxs`):
- Q1 SV_TouchLinks: the player's box, a unit bigger all round (SV_LinkEdict),
  meets the item's (items.qc setsize from `mins`, 32 by 32 by 56), which
  FL_ITEM widens by 15 each way across so items come off shelves.
- Q2 G_TouchTriggers: both boxes, each a unit bigger all round, meet; the
  item's reaches 15 each way (droptofloor).
- Q3 G_TouchTriggers' BG_PlayerTouchesItem: the origins are within 44
  ahead and 50 behind across x, 36 either way across y and z, ducked or not.
Passion items touch as Q2's do.

## pickup_contact

Whether a player's origin moving from `start` to `finish` passes through
`reach` (a touch_reach placed at the item); a fast crossing still counts.

## PickupTick

Items touched, taken, respawned and timed out this tick. `start` and
`finish` are the player's origin (its box's) before and after its move;
`body_mins`/`body_maxs` its standing box, `top_drop` lower when crouched.

## PickupTick.touches

Whether the player's move touches the item, in its game's way.

## PickupTick.collect

Q3 target_give hands items over directly, without placing them.

LaunchItem: dropped items are freed after thirty seconds.

RespawnItem: a team brings back one member at random.

g_items.c RespawnItem: EV_ITEM_RESPAWN, poweruprespawn for powerups.

A dropped powerup keeps the time its carrier had left.

Q3 carries one holdable item at a time.

Q2 adrenaline also heals to the new maximum; the ancient head does not.

Q3 Pickup_Health caps at the handicapped maximum (or twice it).

Q3 Pickup_Weapon: top up to the pickup's count, or one
shot when already above it; the weapon is always taken.

## load_pickup_signals

target_spawner (Q2) creates its item or monster when used.

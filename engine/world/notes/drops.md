# drops

g_combat.c TossClientItems: a Q3 player who dies throws down the weapon it
held (never the gauntlet or machine gun, and only with ammo left) and every
powerup it carried, with the time that was left on it. Dropped items do not
respawn and are gone after thirty seconds (LaunchItem). Each is thrown from
the body (Drop_Item) and flies under gravity until it lands (G_RunItem).

## ItemDrop

An item a dying player can drop: the rule it gives and how it is drawn
(its models by `DropsAs` edge, the first the main one).

## DROP_LIFETIME

g_items.c: dropped items are freed after 30 seconds.

## DROPPED_POWERUPS

The Q3 powerups TossClientItems throws, by effect name.

## ITEM_RADIUS

bg_public.h ITEM_RADIUS: an item's box reaches 15 units each way.

## Flight

A dropped item in flight (LaunchItem's TR_GRAVITY trajectory), carrying
the item it throws.

## Flight.rest_lift

G_BounceItem leaves a landed Q3 item a unit off the floor along
its normal; a Q2 MOVETYPE_TOSS item stops on it.

## toss_crandom

The seeded crandom() behind a throw's lift (each drop moves the item
serial on, so every throw rolls anew).

## drop_kind

The name a dying player's item goes by in the drop table: the powerup's
own, or the item kind.

## place_drop

LaunchItem's entity: the dropped item `drop` at `origin`, drawn with its
models, in `area` and in the world's pickups. None when the drop has no
model to show.

## drop_item

Drop_Item: throw one item from `actor`'s origin along `yaw`, level, at
150 units a second with a 200 (±50) unit lift.

## dropped_items

The dropped items of a world, in order.

## flight_of

The flight carrying an item still being thrown, or None.

## restore_drop

A dropped item out of a save: the drop table's `kind` at `origin`, with
`lifetime` seconds left before it vanishes and, for a powerup, the
`duration` its carrier had left; still flying at `velocity` when that is
given. None when the level's drop table has no such item.

## TossTick

G_RunItem for thrown items: gravity carries each along its arc, the
bottom of its box traced through the world. LaunchItem leaves a dropped
item's physicsBounce at 0, so G_BounceItem stops it dead at the first
surface: it rests on a floor, or falls straight down from a wall. Q3's
G_RunItem traces with MASK_PLAYERSOLID less bodies, so player clip stops a
thrown item there; Q2's SV_Physics_Toss traces an item with MASK_SOLID,
which goes through clip.

## TossTick.clipped

Q3: the level as a point with the player's mask meets it.

## TossTick.fly

At rest on the floor (Q3: off it by a unit).

A wall or ceiling takes all its speed; it drops from there.

## TossTick.settle

The throw is over: the flight lets go of its item and leaves.

## end_flight

A flight is over: it lets go of its item and leaves the world.

## let_fall

Let an item with nothing under it fall (Q2 MOVETYPE_TOSS after
droptofloor found no floor within reach), landing flat on what it meets;
`velocity` is how fast it is already falling.

## in_flight

Whether an item is still being thrown.

## toss_items

TossClientItems for `actor`, which was holding `weapon`. Its powerups
are spent (player_die clears them). Returns the items dropped.

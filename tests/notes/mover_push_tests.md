# mover_push_tests

Movers push what they carry or meet in each body's own box (SV_PushMove,
SV_Push, G_MoverPush), and items settle as their game spawns them.

## test a lift carries a big monster in its own box and stops for one too tall

The lowered plat's top is at 32; a ceiling above the raised plat
leaves room for a 56-unit player box but not an 88-unit tank.

Set going as a player stepping on would: a monster does not
(Touch_Plat_Center answers players only).

Blocked on the way up, it came back down with the tank.

## test items settle as each game spawns them

Q1 PlaceItem: up 6, then droptofloor puts the box's low corner down.

Nothing within 256 below: the item fell out of the level.

Armor and weapons reach from '-16 -16 0', keys and artifacts from
'-16 -16 -24': each lands with its own box's bottom on the floor.

Against a wall, only the item's own box decides whether it fits.

PF_droptofloor's SV_Move carries a box starting partly in a ledge on
out of it, down to the floor.

One never getting out of the solid it starts in goes (allsolid).

Out of the floor it starts in with nothing further below: no floor.

Q2 droptofloor: the 15-unit box, 128 down, or left hanging to fall.

Q3 FinishSpawningItem: 4096 down unless suspended.

## test items ride lifts and Q2 doors clear an item in their way

Resting on the lowered plat's top at 32.

An item on the floor where the door comes down.

Items entering the world at runtime move its item serial on.

door_blocked: BecomeExplosion1, and the door closes after all.

Q1 items (SOLID_TRIGGER) never hold up a door.

## test a rider on a Q3 rotating mover is carried round and turns with it

A quarter of 90 degrees a second times half a second, about the origin.

## turret_map

The breach's barrel: 80 long from its pivot at (0, 0, 100).

## test a turning turret pushes what it swings into and crushes what it cannot

Just beside the barrel's tip, in the way of its swing to the left.

Pinned against a wall, it stops the turret and takes turret_blocked's dmg.

## test a clip brush on a mover carries and pushes only the bodies it stops

Q2 SV_Push tests each body with its own clipmask: a monster clip
brush riding a lift lifts the monster standing on it and goes through
the player; a player clip brush does the opposite.

A slab on the floor, 64 square, its top at 16.

Only the one it stops stands on it.

## test an item over a clip brush is put down through it

Q2 droptofloor and Q3 FinishSpawningItem trace with MASK_SOLID: an
item standing in a player clip brush is not in solid, and comes down
onto the floor under the clip. (q3dm19's items all sit over one.)

A slab on the floor, 64 square, its top at 16.

Its box reaches from 9 to 39: into the slab.

The player's own box still stands on the clip.

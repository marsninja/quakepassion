# items

Original campaign/arena pickups adapted to shared engine item behavior.

## pickup_sound

Pickup sounds from Q1 items.qc/weapons.qc, Q2 g_items.c itemlist and Q3
bg_misc.c bg_itemlist, for rules that do not name their own.

## Q2_PICKUPS

Q2 g_items.c itemlist pickup names and status bar icons (pics/*.pcx).

## Q3_PICKUPS

Q3 bg_misc.c bg_itemlist pickup names and icons.

## Q1_NAMES

Q1 items.qc / weapons.qc netnames for "You got the ..." (id 1.06).

## q1_item_mins

items.qc setsize: health and ammo boxes (and item_weapon) reach from their
origin to '32 32 56', armor and weapons from '-16 -16 0', and keys, sigils
and artifacts from '-16 -16 -24'; all are the player hull's size.

## present_pickup

What picking the item up says and shows: Q1 sprints ("You got the Rocket
Launcher", "You receive 25 health", "You got armor", centerprinted "You got
the rune!"); Q2 and Q3 put the item's icon and name on the status bar
(STAT_PICKUP_ICON/STRING, CG_DrawPickupItem). Q3 weapons top up their ammo
(Pickup_Weapon) and items announce their respawn.

## pickup_rule

The entity's classname, as botlib's item configs know the item.

## item_rule

g_items.c Pickup_Health: capped at max_health, except the
stimpack and mega health (HEALTH_IGNORE_MAX).

## special_rule

Powerups, holdables and capacity items from each game's original item table.

Normal skill stores at most two of each powerup (g_items.c Pickup_Powerup).

bg_itemlist names shard_sphere.md3 beside it, but CG_Item
draws the second model of health and powerups only.

## item_spin

Q1 spins MDL items flagged EF_ROTATE, Q2 its EF_ROTATE item table entries,
and Q3 every item with cg.autoAngles (one turn per 2048 ms).

## item_light_flags

How an item's model takes light: Q2 SpawnItem and Drop_Item give every
item RF_GLOW, so bonus items pulse; droptofloor takes it from ITEM_NO_TOUCH
(2) items again.

## passion_pickup

A pickup in a Passion level: its weapon held as its own game's
(weapon_<game>:<key>, so Quake's shotgun and Quake II's are two), its
ammunition in the pools every game's guns share (PASSION_AMMO_CAPS), and
its sounds from its own game's archive.

## populate_pickups

The item appears at the spawner once the spawner is used.

g_items.c droptofloor: an ITEM_NO_TOUCH (2) item is shown, still
and unlit by the item glow, and cannot be picked up.

cg_weapons.c CG_RegisterItemVisuals: a second model the game
does not have registers as nothing and is not drawn.

g_items.c RESPAWN_* values; powerups first appear 30-60 s in.

Q1 PlaceItem, Q2 droptofloor, Q3 FinishSpawningItem.

A Q1 model's origin is on the floor (PlaceItem); Passion's rules
hold every item's box, whoever's it is, a radius above it.

cg_ents.c CG_Item: bob 4 +/- 4 units at a per-entity rate.

G_FindTeams: the first item of a Q3 team is present, the rest
wait for RespawnItem to pick them. A Q2 team's one member is
chosen once every item is placed.

## monster_drop

What a monster leaves when it dies. Q1 DropBackpack: grunts carry 5
shells, enforcers 5 cells and ogres 2 rockets (their ammo_* fields), and
BackpackTouch prints what the player gets. Q2 monster_death_use: Drop_Item
of the monster's `item` key.

## Q3_DROPPABLE

The weapons and powerups g_combat.c TossClientItems can throw.

## prepare_drops

Every item a dying Q3 player may drop, with its models loaded now so the
renderer has them before any are thrown.

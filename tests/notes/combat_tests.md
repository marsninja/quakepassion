# combat_tests

## test arena opponents respawn campaign opponents remain dead

g_client.c ClientSpawn: arena competitors return with 25 extra health.

## test opponents remember last sight and stop at expired alert

Facing the player: idle monsters only notice what is in front of them.

## test idle monsters notice by facing, range, gunfire and each other

Q1 show_hostile: a fresh shot lets near monsters notice without facing.

Q2 hearing reaches 1000 units, but never ambush monsters.

A monster that spots the player wakes others that can see it.

The wall hides the player from the watcher but not the spotter.

## test skill shortens or lengthens attack pauses as the originals do

SUB_AttackFinished (2*random()) after a ranged attack; none after melee.

Q2 skill scales the attack chance rather than the pause.

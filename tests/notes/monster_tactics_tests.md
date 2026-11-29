# monster_tactics_tests

## test monsters keep running at the player between attacks

Ten seconds: it runs at the player between its shots (movetogoal)
rather than standing to fire.

## test a hit from the player's rockets or nails wakes a monster and turns it on the player

A newly woken Q1 monster waits a moment before firing (HuntTarget).

## test a Q1 monster that has found the player keeps hunting after losing sight

A wall between them hides the player.

## test a Q2 medic runs to a corpse and raises it with its cable

The cable reaches 256 units at most.

## test dead monsters drop what they carry where they fall

BackpackTouch: "You get " and each kind of ammunition it holds.

army_die3 / army_cdie3 call DropBackpack: the third frame of the death.

A grunt that gibs plays no death frames and so drops nothing.

Q2 monster_death_use drops the item as the monster is killed.

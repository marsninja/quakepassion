# flyers

Q2 fly-bys (g_misc.c): misc_viper and misc_strogg_ship stay hidden until
used, then fly their path_corner chain like a func_train (300 units a second
by default), firing each corner's pathtarget. A misc_viper_bomb, when used,
drops with the viper's velocity and bursts on impact (BecomeExplosion2) for
its dmg in radius damage.

## load_flyers

Flyers and bombs join the signal graph before targets are connected; their
models are attached when the level is populated.

## FlyerTick.fly

misc_viper_use: appear, then train_use from the first corner.

## FlyerTick.drop

misc_viper_bomb_use: fall with the viper's velocity.

misc_viper_bomb_touch: BecomeExplosion2, the grenade burst.

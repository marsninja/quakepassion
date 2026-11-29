# targets

Q2 scripted target entities (g_target.c) as activatable graph nodes.

target_explosion deals `dmg` radius damage (radius dmg+40) with a rocket-style
blast; target_splash sprays particles and optionally hurts; target_earthquake
jolts grounded actors for `count` seconds; target_laser is a toggled damaging
beam; target_help updates the help computer's objectives; target_temp_entity
shows its client effect.

## HasHelp

The help computer's current objectives (game.helpmessage1/2) and
game.helpchanged. `unread` is pers.helpchanged: 0 once the player has
looked, else 1 plus the beeps given so far (no more than three).
Both belong to the game, not the level: they carry from level to level
(carry_help) and are kept in saves.

## carry_help

Hand the help computer's objectives and news to the next level's world.

## help_field

A help message as one blank-free save field: its character codes.

## TargetTick.clock

level.time once this tick has run (level.framenum counts its tenths).

## TargetTick.remind

p_view.c G_SetClientSound's help beep: while the news is unread,
misc/pc_up.wav on each server frame whose number is a multiple of 64
(!(level.framenum & 63), every 6.4 s of the level's clock), three in
all.

## TargetTick.act

g_target.c Use_target_remove_powerups / Use_Target_Print.

g_target.c Use_Target_Give: touch every targeted item for the user.

g_misc.c use_killbox: KillBox telefrags whatever stands inside.

Use_Target_Help: game.helpchanged++. G_SetClientSound sees
the change and sets pers.helpchanged to 1; the status bar's
help icon blinks until the computer is opened.

g_target.c target_explosion_explode: TE_EXPLOSION1.

g_target.c Use_Target_Tent: only the client-side effect.

## TargetTick.quake

g_target.c target_earthquake_think: grounded actors get random shoves.

## TargetTick.laser

target_laser_think: trace the beam each server frame (10 Hz), hurting
whatever it meets.

## load_targets

A Passion level's targets are each of the game it casts them from.

Q1/Q2 named lights are LightSwitch nodes (see lightstyles.jac).

The effect number is `style`; boss1 uses TE_BOSSTPORT (22), which
the client shows as a big teleport burst with misc/bigtele.wav.

target_laser_start: START_ON 1, colours 2..32, default 1 damage.

The beam's diameter (s.frame): 16 when FAT, else 4.

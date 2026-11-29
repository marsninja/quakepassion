# bot_tactics_tests

## WEAPON_SLOTS

Each weapon's inventory index and its ammo's (botfiles/inv.h), by number.

## armed_mind

A character whose weapon weights are fw_weap.c's switches (none without
the weapon or its ammo) returning `weights` by weapon number; the lightning
gun's falls to $evalint(W*0.1) = 0 beyond 768 units.

## pick_weapon

BotChooseWeapon against an enemy `gap` units away.

## keen

BotAggression holding weapon number `weapon`.

## test botlib characters load exact skills and interpolate between them

Characteristic_BFloat clamps to [0, 1]; per-weapon values override.

Normal is Q3's default Bring It On; handicaps from G_AddBot.

The fifth setting is Nightmare!: the character's own skill 5 block and
no handicap.

## test bots pick their heaviest loaded weapon and shun a distant lightning gun

A launcher without rockets is not a choice.

No switching while a weapon is still coming up.

## test bot views turn at their characters' limited speed

BotChangeViewAngles: a quarter turn is capped at 240 degrees a second.

With no enemy the view drifts toward the movement at a slow 0.05.

The drawn view moves every tick, between 50 ms server frames.

The "over reaction" model overshoots, then settles on the target.

## test outgunned bots want to retreat and well-armed ones to fight

Hurt without armor, or below an enemy far overhead, it would rather not.

## test unskilled bots stand, mediocre ones only close or open the distance, good ones strafe

At the ideal distance BotAttackMove strafes sideways (or backs off).

## test bots find enemies as BotFindEnemy does: in view, seen, closer, or when hurt

The view widens from 90 degrees up close to 180 at 810 units, and is
all round for a hurt bot or a firing enemy.

BotEntityVisible sees the middle, bottom or top of a player's box.

A bot facing away from a quiet enemy does not notice it, until hurt.

Only a closer enemy replaces the current one.

## test the reaction time runs from finding an enemy, not from each glimpse

A new enemy replacing a living one counts as seen two seconds ago.

Lost from sight, a bot not keen to chase gives its enemy up; found
again, its reaction time starts afresh (enemysight_time = now).

## test a fighting bot does not step toward a gap

A floor that ends 60 units to the bot's left (+y), with nothing beyond.

There is floor 40 units on; the gap (BotGapDistance, up to 100 units
ahead) is just past it.

## test a fight's jump is predicted, and refused when it would not land

A floor that ends 60 units to the bot's left (+y), with nothing beyond.

Running for the edge: friction leaves 128 of its 320, the frame's air
acceleration adds 32, and 16 units a frame carry the jump past it.

Away from the edge it comes down on the floor after seven frames.

A walk toward a gap is tried as a jump: across a 40-unit slot at a
run, refused from a standstill (it would land short, the gap ahead).

Off the ground a fighting bot makes no move of its own.

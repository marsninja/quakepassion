# bot_tactics

Q3 bot combat after ai_dmq3.c: BotChooseWeapon's choice by the
character's fuzzy weapon weights, BotAimAtEnemy's leading and accuracy error,
BotChangeViewAngles' limited turn speed, BotCheckAttack's reaction time, fire
throttle and field-of-fire test, and BotAttackMove's strafing, range keeping
and jumping. Shots use the real weapon rules: hitscan, rails, lightning and
live projectiles. The AI that decides what to do (bot_ai.jac) uses these, and
act_bot turns the view and pulls the trigger every frame.

## Arms

The weapon kits a bot can hold, one edge per weapon.

## hold_weapon

Put the weapon a bot now holds in its body's hand.

## IDEAL_ATTACKDIST

ai_dmq3.c attack distances: keep IDEAL_ATTACKDIST, within ATTACKRANGE.

## choose_weapon

ai_dmq3.c BotChooseWeapon: the weapon BotChooseBestFightWeapon rates
highest over the bot's `inventory` (BotUpdateInventory, with the enemy's
distance and height in a fight), or the current one while a weapon is still
being raised or lowered or when none rates above zero.

## turn_between

Signed shortest turn from `a` to `b`, in radians.

## aim_point

ai_dmq3.c BotAimAtEnemy: the point a bot means to hit, from its accuracy,
aim skill and the enemy's remembered motion.

Unskilled bots aim worse at an enemy that has just changed direction.

Splash weapons are aimed at the ground under a grounded enemy.

The view turns toward the aim point with more error: instant-hit
weapons lose accuracy within 150 units, and below 0.8 accuracy the
direction takes up to 0.3 of random error per axis.

## view_delta

q_math.c AngleDifference, in degrees folded into [-180, 180).

## look_at

Aim the bot's ideal view at a point (vectoangles; Quake pitch is positive
looking down).

## change_view

ai_main.c BotChangeViewAngles, the "over reaction" model, for one server
frame of `seconds`: each view angle gains speed toward its ideal by the view
factor, overshoots a little, and is damped; against an enemy the character's
view factor and maximum change apply, otherwise a slow 0.05 and 360 a second.

Pitch stays in (-180, 180].

## BOT_VIEW_FRAME

Q3 servers run bots at sv_fps 20; clients draw between the frames.

## PITCH_CLAMP

bg_pmove.c PM_UpdateViewAngles clamps the pitch to 16000 short units.

## steer_view

Turn a bot's view every tick: BotChangeViewAngles steps each 50 ms server
frame and the drawn view moves smoothly between frames, as cgame interpolates
entity angles. Anything else that turned the bot (a spawn or teleporter)
restarts the view from there.

The AI's own view may swing past straight down; the player's view is
held within PM_UpdateViewAngles' 16000 (about 87.9 degrees) either way.

## look_ahead

BotMovementViewTarget: look at the point 300 units along the bot's route
(at eye height), or along its steering when it has no route.

## spread_direction

The view's spread for one hitscan pellet (Q3 spreads bullets in a disc).

## bot_fire

One trigger pull along the bot's current view.

EV_FIRE_WEAPON: the torso's attack and the muzzle flash.

G_Damage scales a handicapped attacker's damage by its maximum health.

g_missile.c fire_grenade lofts the throw a little.

EV_BULLET_HIT_FLESH / EV_MISSILE_HIT: CG_Bleed, unseen on the
viewer's own body.

A shot on a mover damages it (a button or door with health).

## ready_to_fire

ai_dmq3.c BotCheckAttack: whether the bot fires its `rule` weapon now at
its enemy. It waits out its reaction time (clamped to a second), a weapon
change and the fire throttle, fires the gauntlet only within 60 units, needs
the aim point inside its field of fire (120 degrees up close, 50 further)
and in sight, and holds a splash weapon whose shot would burst on something
within its radius short of the enemy.

"if won't hit the enemy" a splash shot must not burst close by.

## walk_in_direction

be_ai_move.c BotWalkInDirection for a bot on the ground: 0 when it will
not make the move along `direction`, 1 for a walk and 2 for a walk with a
jump. `jump` asks for one, and a gap within 100 units ahead (BotGapDistance;
water under it is no gap, by the level's `liquids`) turns a walk into one
("if there is a gap, try to jump over it"). A walk is refused into a wall
within 40 units or with no floor there. A jump is predicted first
(`predict_jump`) and refused when the bot would not come down within three
seconds, would land hard enough to hurt or in slime or lava, would land
with a gap ahead of it along its flight or along the move, or would get
less than 20 units away. A swimming bot goes any way (BotSwimInDirection).

## can_step

Whether the bot can walk a step along `direction` without a jump
(`walk_in_direction`), for a sidestep that does not try one.

## attack_move

ai_dmq3.c BotAttackMove. Below 0.2 attack skill the bot stands; up to
0.4 it only closes or opens the distance; above that it strafes, flipping
now and then after 0.4-0.6 s and whenever blocked, backs off at random,
and keeps the ideal distance. It jumps as its jumper characteristic likes
(at most once a second) and crouches as its croucher one does. The jump
goes with the move BotWalkInDirection accepts (`walk_in_direction`), and
off the ground the bot makes no move of its own (BotWalkInDirection gives
none there).

Swimming, the bot closes and opens the distance up and down too
(BotMoveInDirection swims along the whole direction).

"some magic number": a 6.5% chance per think once due.

EA_Jump goes with the move BotWalkInDirection accepted.

## act_bot

What a Q3 bot does every frame between its thinks (bot_ai.jac thinks at
10 Hz): its weapon and fire timers, its view turned toward what its AI node
looks at (BotChangeViewAngles), and its trigger (BotCheckAttack in the
battle nodes that attack, or the movement's own shot for a rocket jump).

PM_FinishWeaponChange: the new weapon appears once the old one is down.

BotChangeViewAngles turns toward the node's ideal view: the aim point,
the enemy's last position in a chase, what the bot shoots to open its
way (unless a weapon jump has the view), or the movement's.

A camping bot looks round (BotRoamGoal); its view stays where it
was until it picks somewhere new.

MOVERESULT_MOVEMENTVIEWSET: the movement needs this view.

A rocket jump fires as it jumps (EA_Attack from the movement).

AINode_Seek_ActivateEntity: with its target in sight, the right weapon
up and the view within 20 degrees' field of it, the bot shoots.

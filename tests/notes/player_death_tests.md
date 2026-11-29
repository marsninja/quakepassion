# player_death_tests

The player's own death: the world running on around the body, the body
touching nothing, how it lies and moves in each game, the buttons that bring
the player back, and the body's gibs with the head the player then rides.

## mortal

A player with its game's death, standing (its origin) at `origin`.

## death_floor

A floor whose top is at z = 0, under the player's box.

## lie

Run the dead body for `seconds`.

## test a door finishes its close over a dead player lying in its field

Alive, the player standing there holds it open.

## test a monster's missile in flight lands after the player has died

The Q1 body is SOLID_NOT: the nail flies on through where it lies.

## test a monster whose enemy has died goes back to standing and takes no new one

Facing the player: idle monsters only notice what is in front of them.

ai.qc / g_ai.c FindTarget: a dead client is nobody to get mad at.

An attack it was turning to make is called off.

## test a dead player touches no trigger, item, exit, teleporter, hazard or door field

A trigger.

A trigger_hurt.

An item.

An exit.

A teleporter.

## test the Q1 body is tossed: kicked up, falling, and stopped dead by the floor

PlayerDie: SOLID_NOT in its standing box, the eye 8 below the origin,
off the ground with up to 300 more upward speed.

SV_Physics_Toss: it keeps its sideways speed in the air, and the first
floor stops it for good.

A body already rising faster than 10 gets no kick.

## test Q2 and Q3 bodies lie in their dead boxes and slide to a stop by the player's move

Q2 PM_DEAD is ducked (maxs 4, viewheight -2); Q3 PM_CheckDuck gives
maxs -8 and DEAD_VIEWHEIGHT.

PM_DeadMove: 20 off the speed each move, besides the ground's friction.

Dead in the air, it falls like the living.

Q3 ClientSpawn: alive again, the body stands where it was.

## test Q1 comes back on a button pressed after its death frames and a release

Nothing counts before the body has fallen.

player_die_ax1 to ax9: PlayerDead on the ninth frame, 0.8 s in.

DEAD_DEAD: a button still held must be let go first (DEAD_RESPAWNABLE).

Without the axe one of player_diea1 to player_diee1 plays: 11, 9, 15, 9
or 9 frames.

## test Q2 comes back on any button pressed, a second after dying at the earliest

A button held since before the death is no press.

latched_buttons: a press during the wait counts once it is over.

## test Q3 comes back on a held button after 1.7 s, or by itself 20 s later

g_forcerespawn 20.

A new death waits again.

## gib_room

A room for the gibs to fly in, with the death floor under it.

## gibbable

A player with its game's death, standing in `area` and linked to the
models its body bursts into.

## test a blow far enough past zero throws the player's own gibs, at each game's health

GibPlayer gib1 to gib3; player_die four sm_meat; CG_GibPlayer the skull
and ten pieces.

Q1 and Q2 gib below -40 health, Q3 at GIB_HEALTH (-40).

A body that has burst bursts no more.

## test the Q1 player is the head: thrown anew, bouncing, the eye 8 above its foot

ThrowHead: the box as it stood (-16 -16 0 to 16 16 56 about an origin
24 lower), view_ofs 8 above it, and VelocityForDamage in place of the
speed it had: -60 health doubles it.

GibPlayer: deadflag DEAD_DEAD at once, with no death frames to wait out.

MOVETYPE_BOUNCE: off the floor again with half its speed, until it
leaves it slower than 60.

At rest the camera is 8 units off the floor.

## test the Q2 player rides its head as PM_GIB: 32 up, a 16 unit box, the eye 8 above

ThrowClientHead: origin 32 higher with mins 0 0 0 and maxs 16 16 16
(the box's foot 56 above where the body's was), viewheight 8, and
VelocityForDamage added to its speed: 60 past zero is the 1.2 scale.

It lands on the floor and the ground's friction stops it; the eye is 8
above the head's origin, which rests on the floor.

## test Q2 and Q3 bodies are still shot, and burst when that takes them past the gib health

Q1 PlayerDie makes the body SOLID_NOT; Q2 player_die leaves it
DAMAGE_YES and Q3 "can still be gibbed".

A nail in flight: through the Q1 body, into the others.

A monster's line of fire stops at a body shots still strike.

A weak blast on it.

Past the gib health the body bursts then, with the gib sound.

Burst, it is struck no more.

## test a Q3 player killed in a nodrop void falls on whole, until a later hit bursts it

CONTENTS_NODROP below z = -500, as the void around q3dm17.

The player's own rig, as the death view shows it.

The void's trigger_hurt: far past GIB_HEALTH.

Until the body has taken its death nothing is decided: no gib sound,
and the rig is not yet dying.

player_die: "never gib in a nodrop". The body dies whole, with its cry.

It falls on as it is.

body_die: any later hit finds it at GIB_HEALTH and bursts it.

Out of the void the same blow gibs at once.

Q1 and Q2 know no such void.

## q2_monster

A Q2 monster of `kind` standing on the death floor at `origin`, facing
the level's origin.

## test a Q2 tank keeps after the player it killed, strikes over the body once and lets it go

tank_run sets AI_BRUTAL; no other monster of the game has it.

Dead at -10 health: ai_checkattack gives a brutal monster's enemy up
only at -80, and only a player is its prey (tank_run: enemy->client).

tank_attack: over an enemy below zero health, tank_move_attack_strike
and none of its weapons.

TankStrike is a sound and no more; tank_poststrike lets the enemy go.

A body at -80 or lower it lets go at once.

One dead at exactly zero it fires on at with its weapons.

It takes no dead player for a new enemy (FindTarget).

## test a dead Q2 body lying in lava or slime burns down to its gib health; Q1 and Q3 bodies do not

Waist deep in lava for half a second. Q2 P_WorldEffects sizzles a
player 3 a water level each 0.1 s frame with no test of its
health; Q1's dead take no damage and Q3's test comes first.

Past -40 the body bursts, and what is left burns no more.

Slime sizzles 1 a level; the dead do not drown.

## test a dead Q2 body still splashes: only the drown and burn sounds ask for health

P_WorldEffects: entering, going under, coming up and leaving.

Out of air it makes no drowning sound: that one asks for health.

Lava has its own splash, but the dead make no burn sound in it.

Q1 WaterMove leaves at once below zero health: its dead are silent.

## test a blast and a shot push a dead Q2 body, but not its head and not a Q3 body

A blast 40 units to one side. Q2 T_Damage: 500 * knockback / mass
(a client's is 200) away from it, dead or alive; the knockback is
the blast's strength there, 60 less half the distance to the
body's centre (40 across and 6 up).

G_Damage: the dead are FL_NO_KNOCKBACK.

A monster's shot pushes it along the shot: 500 * 2 / 200.

Past -40 it bursts, and the head is pushed by nothing
(ThrowClientHead: DAMAGE_NO and FL_NO_KNOCKBACK).

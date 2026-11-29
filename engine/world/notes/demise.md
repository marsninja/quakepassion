# demise

What becomes of the player's own body once its health is gone: how it lies
and moves, when its buttons bring the player back, and when it bursts. The
world runs on around it, and it touches nothing in it.

Q1 player.qc PlayerDie, GibPlayer and ThrowHead with client.qc
PlayerDeathThink and sv_phys.c SV_Physics_Toss; Q2 p_client.c player_die,
ThrowClientHead and ClientBeginServerFrame's dead branch with pmove.c's
PM_DEAD and PM_GIB; Q3 g_combat.c player_die, body_die and GibEntity with
bg_pmove.c PM_DeadMove and g_active.c ClientThink_real.

## BodyForm

How a body occupies the world: how far its box's top is lowered, where its
eye sits from its origin, and how far the origin rises on taking this form.

## DeathRule

One game's rules for a dead player.

## DeathRule.lying

The body lying dead. Q1 PlayerDie keeps the box and puts the eye 8
below the origin (view_ofs); Q2 PM_DEAD is ducked (maxs 4, viewheight
-2); Q3 PM_CheckDuck gives it maxs -8 and DEAD_VIEWHEIGHT.

## DeathRule.tossed

Its motion. Q1 tosses it (MOVETYPE_TOSS: it falls, and stops dead on
the first floor), lifted by up to `kick` if it was rising slower than
10; Q2 and Q3 go on running the player's move with no command. On the
ground each move takes `drag` off its speed (PlayerDeathThink,
PM_DeadMove).

## DeathRule.delay

Coming back. The buttons count once the body has been dead `delay`
seconds (Q2 respawn_time, Q3 respawnTime) and, in Q1, one of its death
`sequences` has played out (deadflag DEAD_DEAD; `weapon_sequences`
names the one a weapon in hand picks, the axe's). Q1 then wants every
button let go before one pressed counts (DEAD_RESPAWNABLE); Q2 takes
any button going down, the delay included (latched_buttons); Q3 a
button held, and brings the player back by itself `forced` seconds on
(g_forcerespawn). `any_key` counts every key as a button (Q2
BUTTON_ANY). `looks` leaves the view to the mouse (Q1); Q2 and Q3 fix
it.

## DeathRule.gibs

Bursting. `gibs` names the pieces and the health that throws them; a
`shootable` body is still hit once dead (Q2 player_die leaves it
DAMAGE_YES, Q3 body_die) and bursts when that takes it there. The
player then rides what is left in the `head` form. Q1 ThrowHead throws
the player as the head: a new velocity, MOVETYPE_BOUNCE keeping
`head_bounce` of its speed off each surface, the eye 8 above the box's
foot. Q2 ThrowClientHead adds the throw to its speed and moves it as
PM_GIB: a 16 unit box resting on an origin 32 higher, the eye 8 above
that, without the dead drag. Q3 GibEntity only hides the body, and
player_die never gibs one that dies in a CONTENTS_NODROP void
(`whole_in_void`): it falls on whole unless a later hit bursts it.

## Mortality

The player's death: its game's rule, and how the body lies while dead.
`clock` counts the seconds dead and `ready` is when the buttons begin to
count. `spared` is the health below zero of a body its death left whole in
a void (-1: none), which only a hit taking it lower bursts.

## Mortality.random

random(), from the body's own stream.

## Mortality.struck

Whether shots still strike the body.

## Mortality.wants_back

This frame's buttons (`held`: any of them down). True once they bring
the player back: Q1 PlayerDeathThink, Q2 ClientBeginServerFrame, Q3
ClientThink_real.

## in_touch

Whether the player is in the world to touch things: walking it rather than
flying through it, not `away` at an intermission or finale camera, and alive.
The dead touch no trigger, item, exit, teleporter, hazard or door field: Q1
PlayerDie makes the body SOLID_NOT, and Q2 and Q3 G_TouchTriggers pass over
the dead ("dead things don't activate triggers").

## mortality_of

The player's death, with the default rule until its game's is given.

## body_struck

Whether the player lies dead where shots still strike the body.

## death_pending

Whether the player has died and the body has not yet taken its death (the
tick that makes it fall decides, among other things, whether it bursts).

## body_gibbed

Whether the player's body has burst.

## take_form

Put the body in `form`, its origin where it was (raised by the form's
lift).

## stand_again

The player is alive again (Q3 ClientSpawn): the death is over and the body
stands, its origin where it was.

## head_velocity

Q1 and Q2 VelocityForDamage as ThrowHead and ThrowClientHead use it for
the player; Q2's is not held to a gib's limits (ClipGibVelocity).

## LieDead

One fixed step of the dead player's body. The first one is the death
itself (PlayerDie, player_die): the body takes its lying form, a Q1 body is
kicked off the ground and its death sequence chosen. A killing blow past the
gib health bursts it there, as does later damage to a body still shootable:
the pieces fly into `world` and the player rides the head. Then it moves:
tossed (Q1) or by the player's move with no command (Q2, Q3). `weapon` is
the weapon in hand at death, `water_depth` and `current` what the body lies
in (Level.immersion). `died` and `burst` report this step's death and
gibbing, `thrown` the pieces thrown.

## LieDead.fall

PlayerDie / player_die: the moment of death.

Q3 player_die: "never gib in a nodrop".

Its random stream starts from where it fell, so deaths differ.

PlayerDie clears FL_ONGROUND and adds random() * 300 upward to
a body rising slower than 10.

GibPlayer is DEAD_DEAD at once; otherwise PlayerDead ends one of
the death sequences, picked as PlayerDie does.

## LieDead.burst_body

GibPlayer, player_die's gib branch and GibEntity: the pieces fly and
the player rides the head.

## LieDead.drag

PlayerDeathThink / PM_DeadMove: the extra friction of a body on the
ground.

## LieDead.toss

SV_Physics_Toss: gravity, one straight move, and off whatever it hits
(MOVETYPE_TOSS keeps none of its speed into the surface, the bouncing
head `head_bounce` of it). A floor stops the body for good, and the head
once it leaves it slower than 60.

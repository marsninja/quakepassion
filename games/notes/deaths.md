# deaths

How each game's player dies (engine/world/demise.jac plays these rules):
Q1 player.qc PlayerDie, GibPlayer and client.qc PlayerDeathThink, Q2
p_client.c player_die, ThrowClientHead and ClientBeginServerFrame with
pmove.c PM_CheckDuck, Q3 g_combat.c player_die and GibEntity with bg_pmove.c
PM_CheckDuck and g_active.c ClientThink_real.

## death_rule

PlayerDie picks player_diea1 to player_diee1 from 1 + floor(random()
* 6), the last twice; PlayerDead ends them on their 11th, 9th, 15th,
9th and 9th frame at 10 Hz, and the axe's player_die_ax1 on its 9th.

## prepare_death

Give the level's player its game's death. With a `world` and the game's
`directory` the body is linked to the gib models it bursts into, sharing
those the level's monsters already loaded; a game whose data lacks them
leaves the body whole.

# environment

Liquid exposure runs on simulation time, independently of render frequency.

## EnvironmentTick.expose

Only Q2 goes on burning the dead. p_view.c P_WorldEffects asks for
health before it drowns a player, but not before lava or slime
sizzles one, so a body lying in either burns down to its gib
health. Q1's dead take no damage (Killed: DAMAGE_NO, and WaterMove
leaves below zero health); Q3's P_WorldEffects asks for health.

Biosuit/environment suit rules follow Q1 client.qc and Q2 p_view.c.

# damage

Shared health and armor mutations, independent of input and rendering.

## Damage

Apply one hit to an actor. `means` separates direct hits from "splash",
"environment" (liquids), "drown" and "fall" damage, which some powerups
ignore; `bypass_protection` marks telefrags and kill volumes; `energy` marks
Q2 energy weapons, which armor stops less well.

## Damage.apply

A dead player's body is still struck where its game leaves it
shootable (Q2 player_die DAMAGE_YES, Q3 "can still be gibbed"):
its health goes on down toward the gib health.

None for the world (lasthurt_client ENTITYNUM_WORLD).

Health stops at zero; how far past it the hit went decides gibbing.

Collected for the view's damage blend and kick, as Q1 T_Damage
sums dmg_take/dmg_save and Q2 T_Damage damage_blood/armor.

Match scoring credits the attacker; None means a world death.

Past the gib health (Q1/Q2 health < -40, Q3 GIB_HEALTH) the
body bursts instead of falling.

## energy_protection

Q2 g_items.c armor info: energy weapons (DAMAGE_ENERGY: blasters, the
BFG) meet jacket armor's 0 energy protection, combat armor's 0.3 and body
armor's 0.6 instead of their 0.3/0.6/0.8 normal protection.

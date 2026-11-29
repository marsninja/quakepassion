# gibs

Which monsters gib, and into what, from the original die functions. Q1
thresholds come from `self.health < N` (stored as N - 1 so every game tests
health <= threshold); Q2 from each monster's gib_health; Q3 from GIB_HEALTH.
The player's own body ("player") gibs too: its rule names the pieces thrown
beside it, and it goes on as the head itself (engine/world/demise.jac).

## gib_rule

player.qc PlayerDie: below -40 health GibPlayer throws gib1 to gib3
and the player is the head (ThrowHead, h_player.mdl), which its
own view never draws.

oldone.qc finale_4 throws fifty of these; no damage gibs her.

Zombies only die by being blown apart.

p_client.c player_die: below -40 health four sm_meat gibs, and the
player is the head (ThrowClientHead: head2 or the skull).

m_supertank.c BossExplode (also boss2 and Jorg): once the death
animation ends the wreck blows apart; damage never gibs them.

cg_players.c CG_GibPlayer, thrown when health falls to GIB_HEALTH.

## link_gibs

Link a monster to the models it breaks into, loading each once per level.
Returns False when the game data lacks any of them, leaving the monster to die
whole. A rule with no head links its pieces alone.

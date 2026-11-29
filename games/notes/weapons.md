# weapons

Original base-game arsenals expressed as shared weapon rules.

Animation timing, charged hand grenades and the Q2 BFG secondary laser phase
remain separate fidelity work; ballistic effects use the common simulation.

## weapon_rules

A game's weapons, each knowing its game and its own slot; a Passion
level's are all three games' together (passion_arsenal).

## PASSION_ROLES

Which number key takes up each game's weapon in a Passion level, in the
order a key steps through them: 1 melee, 2 the blaster and machine guns,
3 shotguns, 4 nail and chain guns, 5 grenades, 6 rockets, 7 energy, 8 rail,
9 the BFG.

## PASSION_AMMO_CAPS

How much of each kind of ammunition a Passion player can carry: one pool
for each kind, whichever game's guns spend it.

## passion_arsenal

A Passion level's arsenal: every weapon of the three games, each with
its own game's rules, numbered apart (passion_slot), held as
weapon_<game>:<key> and taken up by its role's number key.

## lead_game

The game a level's things come from most (their asset_game), which a
Passion player starts out armed for; Quake's when none says.

## PassionKit

What a Passion player starts with: the weapons held, the one taken up,
and its ammunition.

## passion_start

The start when the level draws most on `lead`: that game's melee weapon
(Quake II has none) and its first gun, and the gun's own ammunition.

## game_weapon_rules

fire_blaster(hyper): EF_HYPERBLASTER, lit but trailless.

## equip_player

Out of ammunition, the strongest held weapon first, by role.

## fire_sound

A weapon's shot as heard: in a Passion level its own game's sound
(game:path), "" when it has none.

## weapon_sounds

Archive spelling is preserved: original Q2 PAK filenames are case-sensitive.

## missile_sounds

Each missile effect's looping flight sound; in a Passion level from its
own game's archive (game:path).

## weapon_effects

Missiles, explosions and the like: a game's own, or in a Passion level
every game's (their keys never meet).

## game_effects

BecomeExplosion: s_explode1-6 at 10 Hz.

Beam segments: shambler bolt.mdl, the player's bolt2.mdl.

Chthon's electrodes (TE_LIGHTNING3).

g_weapon.c: fire_bfg, fire_blaster, fire_grenade2 and fire_rocket
give their missiles a looping s.sound.

fire_blaster(hyper): the same bolt, EF_HYPERBLASTER.

CL_AddBeams: the parasite's drain and the medic's cable.

cl_tent.c: rocket bursts start on frame 0 or 15, grenades on 30.

cg_weapons.c CG_RegisterWeapon: each missile's missileSound.

cg_weapons.c CG_MissileHitWall's explosions, drawn with their
gfx.shader shaders: the bullet, plasma and rail hits over their
models, the rocket, grenade and BFG blasts as sprites, and
CG_Bleed's blood.

cg_main.c CG_RegisterGraphics registers these by shader name;
they draw gfx/misc/railcorethin_mono, raildisc_mono2 and
lightning3new.

lightningBoltNew, the 1.32 beam shader.

CG_SmokePuff shaders: the rocket and grenade smoke, gib blood.

cg_main.c CG_RegisterGraphics: the impact mark shaders.

cgs.media.balloonShader: the talk balloon (CG_PlayerSprites).

cgs.media.medalImpressive, medalExcellent and medalGauntlet,
floated over a player they were just awarded to.

cgs.media.shadowMarkShader (CG_PlayerShadow).

cgs.media.teleportEffectModel and teleportEffectShader (CG_SpawnEffect).

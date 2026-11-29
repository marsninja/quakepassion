# combat

Shared weapon simulation and graph-driven opponents.

## Opponent.sound_prefix

Put before each of its sound paths: its own game's archive in a Passion
level ("q2:"), nothing elsewhere.

## Opponent.pain_animation

The frames of each of the rule's `pains`; a body without any
flinches on `pain_animation`.

## Opponent.death_animation

The frames of each of the rule's `deaths`, which of them the
monster drew as it died (1 the first, 0 none) and that death's
frames: until then the first's.

## Opponent.death_burst

Shots still to leave of a burst a frame of its death is held for.

## Opponent.pain_rested

Seconds since pain was last due (the originals' time - pain_finished).

## Opponent.walk_animations

Frames of the rule's `other_walks`, and which walk cycle the monster
took when it last set off walking (0 its `walk`, n other walk n).

## Opponent.readied

An attack chosen but held until the monster faces its target (Q1/Q2
attack_state AS_MISSILE or AS_MELEE): its profile index, else -1.

## Opponent.struck

Where the hit about to be applied landed (Q2 T_Damage's point: a
bullet's end, a missile's origin); the damage that follows takes it.

## Opponent.flash_origin

The last muzzle flash: where, its colour and the attack clock it fired at.

## Opponent.hunted

The chase: the enemy and the path corner `ideal_yaw` was last turned
on (Q1/Q2 HuntTarget, t_movetarget / path_corner_touch), and Q2 ai_run's
pursuit of an enemy out of sight: AI_LOST_SIGHT, AI_PURSUIT_LAST_SEEN,
AI_PURSUE_NEXT, AI_PURSUE_TEMP with its saved_goal, and the seconds
left of search_time's twenty (`searching` while it is set).

## rest_disturbed

Whether a monster's resting place may have changed: it has moved since it
settled, or a hull near it (a door, lift or train) has moved or gone since.
A settled monster runs no movement at all until then; its last move left it
exactly where it was, so another would too.

## solid_actor

Whether an actor's box is solid to the player and to monsters' steps: the
living (SOLID_SLIDEBOX, and Q1/Q2 barrels' SOLID_BBOX), and a dying Q1
monster until the frame its die function sets SOLID_NOT. Corpses (Q1
SOLID_NOT, Q2 SVF_DEADMONSTER), a zombie lying flat, dead figures and the
unspawned are not.

## actor_overlap

How far the player's box (at origin `body`) reaches into an actor's box,
horizontally, or None when they do not overlap. Living monsters and bots are
solid to the player (SOLID_SLIDEBOX); corpses are not.

## box_overlap

Leave along the shallower side.

## ClearActors

Push the player back out of any living monster or bot it walked into,
and stop its motion into that body, so actors block the player.

## Bloodied

A Q2 monster's bloodied skin, shown once it falls below half health.

## show_wounds

Swap a monster's model skin between healthy and bloodied (Q2 skinnum |= 1).

## Drops

The item a monster leaves where it dies (Q1 backpacks, Q2 `item`).

## Mends

A Q2 medic's claim on the corpse it is going to raise (AI_MEDIC with the
corpse as its enemy and the corpse's owner set to the medic).

## FindPatient

Q2 m_medic.c medic_FindDeadMonster: the healthiest-born corpse within 1024
units the medic can see, that has finished dying and nobody else is raising.

## raise_patient

m_medic.c medic_cable_attack: stand the corpse back up as a fresh monster
(ED_CallSpawn with its targets cleared) hunting the medic's old enemy.

## cable_event

One event of the medic's cable: within 256 units and in sight the cable
reaches the corpse, and at the profile's raise time the corpse stands up.

## WEAPON_SWITCH_TIME

Q3 bg_pmove.c: dropping then raising a weapon before it can fire.

## BOT_STANDOFF

How near a bot that is not fighting closes on an enemy in sight before it
stops.

## arm_bot

g_client.c ClientSpawn arms every Q3 player, bots included, with a
gauntlet, a machine gun and 100 bullets.

## notices

Q1 ai.qc / Q2 g_ai.c FindTarget: idle monsters never notice beyond 1000 units,
need to face the target at mid range (500-1000), and at near range unless the
target just fired; melee range only needs visibility.

## skips_attack_waits

Q1 subs.qc SUB_AttackFinished: on Nightmare (skill 3) a monster's
attack_finished is never set, so none of its waits to attack apply.

## attack_pause

The wait after an attack before the next may start (attack_finished).
Q1 SUB_AttackFinished and Q2 M_CheckAttack wait a random time after a ranged
attack (0-2 seconds unless the monster sets its own), and none after melee
or on Q1 Nightmare.

Drawn beside the monster's stream (another multiplier) rather than from
it, so the attack sequence's own choices keep their order.

## attack_chance

Q1 fight.qc CheckAttack and Q2 g_ai.c M_CheckAttack: each 10 Hz decision
a monster in range only starts an attack with a chance that falls with range
class, so between attacks it keeps running at its target. Melee reach always
attacks (Q2 Easy: one time in four). Q2 scales the chance by skill, and
monsters standing their ground fire more often.

## attack_roll

Roll a decision's attack chance with the monster's own random stream.

## CombatState.turns

Attack rotations taken in turn, by name (Q1's global hknight_type).

## CombatState.spin

Weapon handling state: Q2 chaingun spin frames, BFG wind-up, machinegun
climb (machinegun_shots); the firing view punch; sounds and messages
for the game to play and print; whether the last shot keeps quiet
(Q3's lightning hums rather than refiring its sound); hits landed.

## CombatState.holstered

The last weapon change, for the view: the slot put away, how long it
takes to lower and the new one to rise, and a count of changes.

## actor_fraction

Finite ray versus actor box. A value of 1 means no hit before the endpoint.

## opponent_fraction

A segment against an opponent's own box (its SP_monster_* mins/maxs).

## ensure_profiles

Whether a route waypoint is reached. Arena routes come from the AAS, whose
points sit at standing-origin height, so height gets a step's slack.

Profiles derive from the rule once per opponent; rules are immutable data.

## select_profile

Restore the compatibility selection flags from the chosen profile.

## provoked

Infighting: whether a campaign monster turns on another monster that hurt
it. Q1 T_Damage: any other class, and soldiers even at their own kind. Q2
M_ReactToDamage: another class of the same walk/fly/swim type, unless the
attacker is a tank-class sprayer.

## react_to_damage

Retaliate against a provoking attacker. Q2 monsters also shoot back at an
attacker aiming at them, or otherwise join the attacker's fight; a foe of None
means the player.

Q1/Q2 oldenemy: a monster already hunting the player returns to it later.

Help a buddy: take up the attacker's own fight.

## gibbable_corpse

Q2 and Q3 corpses stay shootable until they are gibbed; Q1 monster corpses
take no damage.

## brutal_toward

Q2 AI_BRUTAL, which m_tank.c tank_run sets whenever its enemy is a player:
whether `enemy` keeps after `foe`, the enemy it has, though it is dead. It
does until the body's health is its rule's `brutal_health` or lower (g_ai.c
ai_checkattack's hesDeadJim), or it has made its strike over the body, which
lets it go (tank_attack clears the flag and tank_poststrike the enemy).

## corpse_attack

The sequence a monster plays over a dead enemy (a "corpse" trigger), or
-1.

## in_void

Q3 player_die's trap_PointContents: whether a player stands in a
CONTENTS_NODROP void of its world, where it is never gibbed.

## pain_sequence

The pain sequence a monster is playing, if its rule authors it.

## death_sequence

The death sequence a dead monster drew, if its rule authors it.

## reaction_length

How long a sequence takes: its frames at 10 Hz and its hold.

## frame_sounds

Play the sounds of the frames a sequence enters while its pose goes from
frame `pose` to `reached`.

## choose_reaction

Which of a monster's pain or death sequences a hit draws, as its Q1
*_pain / *_die or Q2 m_*.c function does: the airborne pain or the head-shot
death when that is how the hit found it, otherwise by weight among those
whose damage bracket holds the hit, which may then play only some of the
time. Counted from 1; 0 draws none.

## pain_cry

One of the rule's pain sounds, picked beside the monster's stream.

## knock_down

Lay a monster out on its knockdown sequence (Q1 zombie_paine1).

## dying_solid

Whether a dying monster still blocks: until the frame of its death whose
function clears its solidity (Q1 `self.solid = SOLID_NOT` part way through
a *_die chain).

## lying_down

Whether a knocked-down monster is on the ground, where it is passable:
from the frame it lands on (zombie_paine10's SOLID_NOT) until it gets up
(zombie_paine12's SOLID_SLIDEBOX).

## feel_pain

A monster's pain function (Q1 th_pain, Q2 edict_t pain) for a hit that
took `taken` health and left it alive: whether it flinches, on which of its
pain sequences, and what it cries.

zombie_pain: hit again while it flinches, it only arms
pain_finished; hit while that runs, it goes down.

soldier_pain, gladiator_pain: thrown into the air while it
flinches, a monster changes to its airborne pain.

A body with no authored pains flinches on its model's first family.

m_*.c *_pain: on Nightmare a Q2 monster has no pain frames, save a
sequence its function picks before that test (soldier_move_pain4).

A sequence's own sound goes with its frames; the rule's is cried
before the Nightmare test, flinch or not.

## begin_death

A monster's die function (Q1 th_die, Q2 edict_t die) for a death that
leaves a body: which of its death sequences it falls on and the sound that
goes with it. `taken` is the damage of the killing hit, `point` where it
landed; soldier_die calls a hit within 4 units of the eye (origin plus
viewheight 25) a head shot.

## select_death

Give a dead monster the frames of the death it drew.

## dying_shot

A shot a frame of a monster's death fires along the way the body faces,
with the weapon of one of its attack sequences (Q2 soldier_fire with flash 5
or 6 in soldier_move_death1, InfantryMachineGun in infantry_move_death2).

## death_events

Run what the frames of a death do as it plays on by `advance` frames:
their sounds and their shots. Returns how far the pose moves: a frame held
for a burst fires again each time it would end, and stays.

soldier_fire: pausetime 3 to 10 frames on, a shot on each.

## Sheds

What a monster's death leaves beside it (Q2 makron_torso), standing
hidden and silent in the world from the level's load until the frame of its
death that sets it down.

## leaving_of

What a monster's death leaves or has left beside it.

## place_leaving

Stand what a monster's death leaves at `spot` facing `yaw`, `clock` frames round
their loop, shown and sounding. They are drawn with the monster's own
leaf.

## leave_behind

Set down what a dying monster leaves beside it: `leaves.offset` from
where its model stands, along the map's axes, facing as it does, its frames
starting over and its sound looping (m_boss32.c makron_die: the torso 84 units along -y,
makron_torso).

## corpse_settled

Whether a dead monster's death sequence has played out, which is when its
*_dead function leaves the corpse its low box.

## drop_due

Whether a dead monster lets go of the item it carried. Q2
monster_death_use drops it as the monster is killed. Q1 DropBackpack is
called by a frame of the death sequence, so it waits for that frame and a
monster that gibs instead drops nothing.

## InstagibState

Instagib: any damage to a monster bursts it into gibs (`qp_instagib`,
set by the host each step).

## damage_opponent

Instagib: whatever hurts it at all is its health and then some, past
any armour or screen, so it bursts (an arena's bots excepted).

g_combat.c CheckPowerArmor: a monster's power screen takes a third of
the damage from in front of it, one cell per point, until its cells run
out (the Q2 brain carries 100). Ducking brains drop the screen.

Q1/Q2 Killed counts every monster death, whoever caused it; Q2
leaves out its AI_GOOD_GUY figures.

A raised monster's targets were cleared (m_medic.c ED_CallSpawn).

Q3 player_die: "never gib in a nodrop"; body_die may burst it later.

Q1 T_Damage / Q2 M_ReactToDamage: any hit from the player, a
projectile or splash included, makes the player the enemy at once,
even over a monster it was fighting.

Hitscan has already recorded the shooter with their stance.

Q3 players never stop to flinch: the body twitches and cries out
(CG_PainEvent) while it keeps moving.

g_combat.c T_Damage: a ducked Q2 monster's pain function is not called.

combat.qc T_Damage, g_combat.c T_Damage: on Nightmare every hit that
reaches the pain function puts the next pain five seconds off.

## Q2_MASSES

Q2 m_*.c self->mass (misc_explobox 400); the player and the rest weigh 200.

## knock_back

Knockback, figured before armor and protection. Q1 T_Damage pushes only
walking bodies (the player) by dir*damage*8; Q2 T_Damage pushes anything that
moves by 500*knockback/mass, the rocket-jump hack using 1600 when a player
hurts himself, and nothing once killed (FL_NO_KNOCKBACK); Q3 G_Damage pushes
players and bots by g_knockback 1000 * min(damage, 200) / mass 200 and holds
off ground friction for 2 ms a point (PMF_TIME_KNOCKBACK, 50-200 ms).

G_Damage: monsters stand fast, and so do the dead (FL_NO_KNOCKBACK).

## strike

One hit from an opponent. Opponent victims (arena bots fighting each other,
or campaign monsters caught in infighting) go through the full opponent damage
path so they die, animate, score and retaliate. `kick` is the Q2 knockback
(-1 takes the damage); the push runs from `source` to the target.

## Aim.begin

Q3 bodies left behind (CONTENTS_CORPSE) stop shots too.

## Aim.test_corpse

A dead player's box top is lowered to -8 (player_die).

## Aim.test_target

A Q2 corpse keeps its box until its death sequence ends and
*_dead leaves it the low one; a Q3 body's top drops to the corpse
height at once. A ducking Q2 monster lowers its own by 32.

## LineHit

The first actor a monster's line of fire meets before `limit`: the player or
any monster other than the shooter, as Q1 traceline and Q2 gi.trace hit
whatever stands in the way.

## line_of_fire

The player, or the body where shots still strike it (demise.jac).

## Q3_MISSILE_MEANS

A Q3 missile's direct hit is its weapon's means of death (MOD_ROCKET...).

## Projectile.lead

Flight time already owed when the missile first moves.

## Projectile.game

The game whose rules the missile follows (a Passion player's gun's
own); "" for the level's.

## Projectile.base

Where the missile's flight began or last bounced (its trajectory's
trBase), which is what Q3's bots see of a grenade.

## selected_weapon

Passion retains its existing two-weapon rules until its combat design resumes.

## shot_game

The game a shot of `rule` follows: the weapon's own (a Passion level holds
every game's), else the level's.

## weapon_cue

A weapon's sound as the level's audio reads it: in a Passion level from
the weapon's own game's archive (game:path).

## muzzle_point

Where a weapon's trail leaves the view: Q2 P_ProjectSource (7 right, 8
down), Q3 CalcMuzzlePoint and the gun's flash tag, Q1 W_FireLightning's
origin + 16 (6 below the eye).

## launch_point

Where a weapon's shots start: its rule's muzzle offset from the eye,
`direction` being the aim. A muzzle that a wall cuts off from the eye fires
from the eye, so the shot stops at that wall (Q2 fire_lead's trace from the
origin; a Q1 or Q3 missile spawned in a wall goes off there at once).

## discharge_lightning

Q1 W_FireLightning under water (waterlevel above 1): every cell goes at
once as T_RadiusDamage(self, self, 35 * cells), the shooter taking half.

## fire_weapon

Q3 PM_Weapon: the gauntlet only "fires" when it touches someone.

FireWeapon counts every shot but the gauntlet's for accuracy.

Q2 Machinegun_Fire: each shot of a burst aims 1.5 degrees higher,
up to nine (machinegun_shots), and the view climbs with it.

g_weapon.c weapon_grenadelauncher_fire: aim a little upward.

g_missile.c MISSILE_PRESTEP_TIME: a Q3 missile's flight is
dated 50 ms back, so its first move carries it that much on.

Aggregate pellet damage before armor, death targets and kill credit.

Q3 Bullet_Fire: a random angle around the aim, a random reach.

Q2 fire_rail TE_RAILTRAIL / Q3 CG_RailTrail, to the wall.

Q1 TE_LIGHTNING2 (bolt2.mdl) / Q3 CG_LightningBolt, to the hit.

Bullet_Fire, ShotgunPattern, weapon_railgun_fire and the lightning gun
count a shot that strikes someone alive once toward accuracy.

Q2 fire_lead / Q3 Bullet_Fire push along the aim.

g_weapon.c: every two railgun hits in a row earn Impressive; a miss
resets the count.

## throw_hand_grenade

Input-driven weapons keep their timers on the fixed simulation clock.

## release_live_grenade

p_weapon.c Think_Weapon: a dead player's weapon is put away, and
ChangeWeapon lets a grenade whose pin is out (grenade_time set) go with no
time left, so it bursts in the hand (weapon_grenade_fire, fire_grenade2
with a zero timer).

## bfg_wind_up

The BFG's wind-up: when it ends the cells are checked again, since power
armor may have spent them, and the orb leaves.

## chaingun_frame

p_weapon.c Chaingun_Fire: at 10 frames a second it fires one bullet a
frame for five frames, two for the next five, then three while the trigger
holds; chngnu1a.wav spins it up and chngnd1a.wav winds it down.

## out_of_ammo

Firing without ammo: Q2 and Q3 click (noammo.wav), then all change to the best weapon with ammo (Q1 W_CheckNoAmmo,
Q2 NoAmmoWeaponChange, Q3 CG_OutOfAmmoChange).

## weapon_rule

The weapon a slot names, if the rules have one.

## swap_weapon

Swap to `slot`, holding fire while the old weapon lowers and the new one
rises: Q1 changes at once, Q2 plays each weapon's deactivate and activate
frames, Q3 drops for 200 ms and raises for 250 ms (bg_pmove.c).

## change_weapon

The player's weapon command: Q1 W_ChangeWeapon ("no weapon.", "not enough
ammo."), Q2 Use_Weapon ("No shells for Shotgun."), Q3 CG_Weapon_f (silently
refuses a weapon without ammo). Returns whether the weapon changed.

A Passion arsenal's number keys take up a role (1 to 9); a weapon's
own slot in it (11 and on) takes up that weapon, as the player bot asks.

## change_role

A Passion player's number key: the weapons of that role held, in the
arsenal's order. Pressed while one of them is held it steps to the next
with ammunition, round to the first; otherwise it takes up the first with
ammunition. Returns whether the weapon changed.

## cycle_weapon

Next or previous weapon (Q1 impulse 10/12 CycleWeaponCommand, Q2
weapnext/weapprev, Q3 CG_NextWeapon_f): the nearest slot either way that
holds an owned weapon with ammo.

In the order of the number keys (a Passion arsenal's by role).

## pickup_switch

Changing to a picked-up weapon: Q1 weapon_touch always does in single
player; Q2 Pickup_Weapon does the first time one is picked up; Q3
CG_ItemPickup (cg_autoswitch) does for any weapon but the machinegun.

A Passion player takes up a weapon the first time it is found.

## weapon_input

p_weapon.c weapon_bfg_fire: the muzzle flash and sound at gunframe
9, the orb itself eight frames later.

cg_weapons.c: the lightning gun sounds lg_fire once, then hums.

Weapon_Grenade: the pin comes out as gunframe 5 passes.

## blast_actors

The game whose blast this is: a Passion player's missile's own.

G_RadiusDamage reaches the bodies left behind as well.

G_RadiusDamage measures from the nearest point of the box.

Q1/Q2 T_RadiusDamage and Q3 G_Damage halve an attacker's own
splash; Q3 figures the knockback before halving (rocket jumps).

A monster's corpse is not pushed. The player's body is, where it
is still struck: Q2 T_Damage knocks a dead client back like a
living one (the head is FL_NO_KNOCKBACK, and takes no damage to
be asked), while Q3's dead are FL_NO_KNOCKBACK (knock_back).

Q3 pushes the centre of mass 24 units higher.

## missile_knock

A missile's direct hit pushes along its flight (Q3 G_MissileImpact, Q2
touch functions) or away from it (Q1 T_Damage). Q2 rockets and the BFG pass
no knockback on contact; their blast does the pushing.

## projectile_blast

G_MissileImpact: splash that hurts anyone counts toward accuracy.

## death_explosion

Exploding monsters damage everything nearby, including their own kind.

Q1 barrels BecomeExplosion; Q2 barrel_explode shows the grenade burst on
the ground and the rocket burst in the air, as flyer_die does.

## projectile_energy_burst

The delayed energy burst needs line of sight from both the orb and its owner.

## ProjectileTick.move

The game the missile follows: a Passion player's gun's own.

Homing pods retarget at the original 5 Hz cadence; a dead target ends pursuit.

Monster missiles and world traps strike any monster but their owner.

A missile bursts on a body it strikes (G_MissileImpact).

LogAccuracyHit: a player's missile striking someone alive.

Q3 G_BounceMissile keeps 65% and rests below 40 u/s on any
floor steeper than 0.2.

Q2 rocket_touch / Q3 G_MissileImpact: a missile striking the
sky (SURF_SKY, SURF_NOIMPACT) just vanishes.

G_ExplodeMissile: a missile bursting in its own time (a grenade's
fuse, the others' lifetime) sends EV_MISSILE_MISS facing up;
its mark lands on a floor within 20 units below (CG_ImpactMark).

Nonexplosive missiles expire quietly at the end of their lifetime.

Original orb backs away from impact before its delayed burst.

## current_profile

Without a selection, timing and aim follow the primary ranged sequence, as
the single-attack definitions did.

## Q1_ATTACK_STATE_CHECKS

Q1 CheckAnyAttack's own checks that choose an attack state rather than
launching the attack (OgreCheckAttack, ShamCheckAttack, DemonCheckAttack,
DogCheckAttack, WizardCheckAttack). The marksman keeps its own classname
and so takes the plain CheckAttack.

## faces_to_attack

Whether a chosen attack waits for the monster to face its target. Every
Q2 M_CheckAttack sets attack_state, and so do the Q1 checks above; Q1's
CheckAttack and SoldierCheckAttack call th_missile/th_melee at once.

## facing_ideal

Q1/Q2 FacingIdeal: the monster's yaw is within 45 degrees of the yaw
toward `target` (anglemod(angles_y - ideal_yaw) outside 45..315).

## ready_attack

Start the chosen attack, or, for a monster that faces its target first,
hold it (ai_run_missile / ai_run_melee turn it in place by ChangeYaw and
launch once FacingIdeal).

## draw_burst

How many shots the burst now starting fires: drawn each time the held
frame is entered afresh (Q2 soldier_fire sets pausetime only when it is not
already holding).

## attack_pose_at

The frame of its sequence an attack shows `clock` seconds in: a burst
holds its frame while the further shots leave (Q2 AI_HOLD_FRAME).

## attack_clock_at

When on the attack clock an authored time falls: later by the burst's
hold once the held frame has passed.

## choose_attack

Weighted choice among sequences whose range brackets contain the target.
Close attacks take priority, as in the original decision tables. Randomness
is consumed only when more than one sequence qualifies.

Triggered sequences (a run-cycle charge) are not decisions.

A rotation is taken in turn on its shared count (hknight_type).

## muzzle_origin

Where the `index`th shot of a sequence leaves the monster: Q2
G_ProjectSource(s.origin, monster_flash_offset[flash], forward, right) (the
up offset is not turned), QuakeC's origin + v_forward * x + v_right * y + z.
A wall between the origin and the muzzle stops the shot there, as fire_lead's
origin-to-start trace does. Without muzzles shots leave the eye.

## flash_muzzle

A shot's muzzle flash: its light shows for MUZZLE_FLASH_TIME from the
attack clock it fired at.

## MUZZLE_FLASH_TIME

Q1 EF_MUZZLEFLASH's dlight dies after 0.1 s; a Q2 MZ2 flash lasts a frame.

## muzzle_flash_age

How long ago the monster's last muzzle flash fired, or -1 when none shows.

## opponent_shot

Enemy spread has its own saved stream; effects and AI cannot alter player spread.

A shot not aimed at anyone (a dying monster's) names where it leaves
and where it goes.

Q1 multidamage / Q2 fire_lead: pellets add up per actor before applying.

Q2 monster_fire_bullet's TE_GUNSHOT ricochets; the shotgun's
TE_SHOTGUN and Q1's TE_GUNSHOT are silent.

## opponent_beam

Instant beams stop at world geometry; a hit needs the target box before it.

## monster_collision

The collision a monster moves with. On its own game's maps that is its
own box: Q2's mins/maxs (SV_Move's box trace), or Q1's hull 2 for monsters
wider than 32 units (SV_HullForEntity). Elsewhere, and for bots, it is the
player's box. A monster is stopped by monster clip brushes and not by
player clip (Q2 MASK_MONSTERSOLID); a bot is a player.

## striding

Whether a body moves by monster steps (engine/world/monster_move.jac):
one whole step each 0.1 s frame of its walk or run cycle, rather than
accelerating and braking like a player. Arena bots move as players do.

## monster_random

A roll in [0, 1) from the monster's own random stream.

## seed_steps

Seed the stream a monster's steps draw their rand() from, beside its
attack rolls, the first time it steps.

## walk_gait

The walk cycle a monster is on: its rule's `walk`, or the other walk it
took when it set off.

## walk_frames

The model frames of the walk cycle a monster is on.

## choose_walk

Setting off walking, a monster with several walks takes one of them, all
equally likely (Q2 soldier_walk).

## frame_step

The distance the frame a monster is showing in its walk or run cycle
steps it (Q1 ai_run(dist) / ai_walk(dist) on that frame's 0.1 s think; Q2
M_MoveFrame's dist times the model's monsterinfo.scale). A body without
frame tables covers a tenth of its rule's speed.

## monster_body_key

Which cached body view a monster shares with others of its size.

## bucket_key

The key of the 64-unit bucket a body is filed in.

## StepField

What a level holds for monsters' steps to be traced against, gathered
once a tick (CombatTick.begin): its solid bodies in 64-unit buckets, each
filed where its own step ends, how wide the widest of them is, the player,
and the liquids. `space` gives one monster the StepSpace of a step.

## StepField.space

What `opponent`'s step of `dist` is traced against (StepSpace): the
view of its own box, the box SV_CheckBottom tests the floor under, the
liquids and its Q2 waterlevel, and every other solid body such a step
could reach: monsters from the buckets, and the player while it lives.
A body `opponent` already overlaps is in its way like any other, as in the
originals: a step whose end is clear of it is taken, one that ends still
inside it starts solid and is not. `foe` is its enemy, whose height a
flier or swimmer holds its own by.

Away from its own game's maps a monster moves in the map's box.

Q1 `enemy != world`, Q2 `ent->enemy`: an alerted monster has one.

M_CatagorizePosition: the feet, 26 units up and 22 more.

## BodyStop

Where a sweep of a monster's box is stopped by another body: how far
along it gets, and the body and its box.

## body_stop

The first solid body `opponent`'s box meets on a sweep from `start` to
`finish` (origins): the entities of an SV_Move or gi.trace whose mask has
CONTENTS_MONSTER in it.

## body_sweep

How far `opponent`'s box gets along such a sweep, as a fraction of it.

## stands_clear

Q1/Q2 walkmove(0, 0): whether a monster can stand where it is, on a
floor and with no other body in its box (zombie_paine12 gets up only if it
can).

## sequence_space

The StepSpace of a step a sequence's frame takes. Stepped on its own,
outside a level's tick, a monster has only its enemy in its way.

## frames_begun

The frames of the pain or death a monster is playing that begin while
its pose goes from `pose` up to `reached` (a frame begins as the pose
reaches its number), each once: `step_frame` remembers the last one taken,
so a frame whose number falls between two slices of time is neither missed
nor taken twice.

The sequence is only now beginning.

## sequence_steps

Whether a sequence's frames may step a monster at all: a flier or
swimmer that is dead falls instead, and a swimmer out of its depth stays
where it is.

## sequence_step

Q1 walkmove / Q2 M_walkmove for a frame of a sequence (an attack's
`steps`, the frames of a pain or a death): one step of `dist` along `yaw`
degrees, all of it or none, over stairs but not off a ledge, into a wall or
into another body, as SV_movestep takes it. The step moves the monster at
once and is then carried over the `seconds` its frame has left. A frame
with no distance takes no step, unless it is `still` one: Q2's ai_move
calls M_walkmove whatever the distance, which for a flier or swimmer is
SV_movestep's rise or fall toward its height over its enemy.

## pain_stagger

Play the pain a monster is in on for the next `dt` seconds: what its
frames do as they are entered, and the step each takes (Q1 ai_painforward
against ai_pain's step back, Q2 `{ai_move, dist}`). It staggers but keeps
the ground it stands on and stops at walls and other bodies, as every
sequence step does.

zombie_paine12: it gets up only if nothing stands where it lies
(walkmove(0, 0)); otherwise it lies through another hold.

Every Q2 pain frame is an ai_move, whether or not the sequence
authors a distance for it.

Q1 ai_painforward is walkmove(ideal_yaw, dist); ai_pain steps back
along the facing, as Q2's ai_move steps either way.

## death_stride

Step the frames of the death a monster is falling on as they begin (Q1
ai_back and ai_forward in the die frames, Q2 `{ai_move, dist}`): walkmove
along its facing.

## attack_charge

The steps an attack's frames take as they begin, each the frame's
distance scaled like the gaits (monsterinfo.scale). A frame a burst holds
steps once, as it is first shown (Q2 M_MoveFrame passes a held frame no
distance).

- Q2 ai_charge and ai_move walk along the monster's own facing
  (M_walkmove(self, self->s.angles[YAW], dist)), which ai_charge has turned
  toward the enemy.
- Q1 ai_charge is ai_face then movetogoal: a step at the enemy, not taken
  where it would reach the enemy's box (SV_CloseEnough).
- Q1 ai_charge_side walks at a point `side` units to the left of the enemy,
  for a flyby.

A flier or swimmer takes these steps by SV_movestep's FL_FLY / FL_SWIM
branch, rising or sinking toward its height over the enemy as it goes; a
walker off the ground takes none.

## advance_attack_segment

Attack events run on the simulation clock, independently of the 10 Hz steering query.

knight_runatk1: sword2 when random() > 0.5, drawn beside
the monster's stream so its own choices keep their order.

Each further shot of a burst sounds again (the muzzle flash event).

An attack under way plays out on a body shots still strike.

Q2 fire_hit adds its own kick below (DAMAGE_NO_KNOCKBACK).

The last frame's function may set the next sequence itself.

## refires

Whether a sequence at its refire frame goes round again (Q2 chick_rerocket,
soldier_attack1_refire1 and their like). A target closer than `repeat_near`
always sends it back. Otherwise it rolls `repeat_chance`, from skill
`repeat_skill` up, with the target at least `repeat_from` away and, unless the
refire is `repeat_unseen`, in sight and inside the sequence's own range.

## seek_attack

Move a running sequence to `clock`; the events before it count as done.

## advance_attack

Split a tick at the refire boundary so recovery and repeated attack movement
never run in the same slice. The saved clock/cursor/random stream are sufficient
to restore a sequence; no hidden per-frame refire flag is needed. The refire
frame's think (Q2 monsterinfo.nextframe) sends the sequence back to
`repeat_start`, on to `repeat_skip`, or lets it play on; on the last frame it
decides whether the sequence ends.

The burst a repeated frame fires is drawn afresh.

A shot on the first pose played next happens at the boundary.

## pain_pose_at

The frame of its pain a monster shows `seconds` into it; a knockdown
lies on its hold frame for the hold.

## KillBox

Telefrags (Q1 spawn_tdeath, Q2 KillBox, Q3 G_KillBox): an actor arriving
with its origin at `origin` kills every other actor its box overlaps, through
armor and protection. Q3 only kills players and bots; Q1's teleport-death box
reaches a unit further.

## duck_length

The seconds a Q2 duck lasts: its frames at 10 Hz, holding the hold frame
until a second after the duck-down frame (monster_duck_down sets pausetime).

## crouching

Whether the monster's box top is lowered 32 units: between the duck-down and
duck-up frames of a duck, or through a crouched attack's window.

## Dodge

A Q2 monster's dodge (soldier_dodge, infantry_dodge, gunner_dodge,
chick_dodge, medic_dodge, brain_dodge): a quarter of the time it takes the
shooter as its enemy and ducks, interrupting whatever it was doing. Soldiers
on medium and hard sometimes crouch and fire instead.

## Dodge.duck

soldier_dodge: easy always ducks; medium ducks two times in three
and hard one in three, otherwise attack3.

gunner_duck_down: on hard, half the time lob a grenade straight
ahead going down (GunnerGrenade fires along the gunner's facing).

## check_dodge

g_weapon.c check_dodge: a player's blaster bolt or rocket warns the first
monster along its line, if that monster faces the shooter. On easy the warning
itself comes only a quarter of the time.

infront(target, shooter): the shooter is within the monster's forward cone.

## CombatTick.liquids

What monsters' steps are traced against: the level's liquids, and the
solid bodies filed in 64-unit buckets as the tick begins.

## CombatTick.bumped

What the monster being thought ran into as its velocity carried it
(SV_Impact, for a leap's touch function) and how fast it was going.

## CombatTick.walk_profile

Monsters walk by the shared rules; Q3 bots are players and move by
bg_pmove.c's.

## CombatTick.stride_heading

The heading a monster on its feet is going in, or none: it walks its
path corners, runs to a combat point or hunts (Q1/Q2 th_walk, th_run)
whether or not this frame's step can be taken. A Q2 monster with only a
noise to go on (AI_SOUND_TARGET) stands its ground within 64 units of
it.

## CombatTick.stride_frame

One frame of a monster's walk or run cycle, its 0.1 s think: Q1
ai_walk / ai_run, Q2 ai_walk / ai_run.

- Walking, or bound for a Q2 combat point (AI_COMBAT_POINT), it moves to
  that corner (movetogoal).
- Holding an attack until it faces its enemy (ai_run_missile,
  ai_run_melee) it turns in place and takes no step.
- Sliding (AS_SLIDING) it strafes (ai_run_slide).
- A Q1 monster moves at its enemy, seen or not. A Q2 monster moves at an
  enemy in sight; one it has lost it pursues (`pursue`); with only a
  noise to go on it moves to where the noise was.

The step it takes (monster_move.jac) moves it at once; `stride` then
hands it to the ticks left of the frame.

t_movetarget / path_corner_touch turn it on its next corner.

Out of sight with no trail to follow: where it last
knew its enemy to be (for Q2, where the noise was).

Q2 ai_run with the enemy in sight: no longer lost, and
search_time is five seconds on.

## CombatTick.pursue

Q2 ai_run once its enemy is out of sight. The monster first makes
for where it last saw the enemy (AI_LOST_SIGHT, AI_PURSUIT_LAST_SEEN);
reaching a goal (AI_PURSUE_NEXT) it takes the next: the goal a detour
put off (AI_PURSUE_TEMP), else the first crumb of the player's trail
laid since, else the crumb after that, turning to the crumb's own
heading. A new goal the monster's box cannot reach in a straight line is
corrected: it traces 16 units to the left and right of the line, and
makes for whichever side reaches further than the middle. Twenty seconds
after search_time it takes one step at the enemy itself.

Just lost sight of the player: decide where to go first.

Give ourself more time since we got this far.

Was a temp goal; retry the original.

Checking for course correction: the monster's box against
MASK_PLAYERSOLID, the world as a player meets it and the
other bodies.

An incomplete path goes part way and adjusts again.

The goal is a spot, not a client: a flier comes level with it.

## CombatTick.carry

A monster between its frames: the step its frame took is carried on
a tick, and whatever else moves it runs at the tick rate. A walker that
is knocked (Q2 SV_Physics_Step), in the air, or whose floor may have
gone is finished with its step first and then falls and slides; at
rest it probes its support at 20 Hz, and a settled one only once its
place is disturbed. A flier's or swimmer's knock is rubbed off as it
slides (SV_Physics_Step), and a swimmer out of water falls. Every such
move stops at other bodies (stop_at_bodies).

A move that went nowhere settles the monster (on the
ground, or wedged where gravity cannot move it).

SV_Physics_Step: a flier given vertical velocity sheds it at a
third of sv_friction, a swimmer at sv_waterfriction for each of
its water levels, and either rubs its level speed off at
sv_friction; the control speed is never under sv_stopspeed.

## CombatTick.stop_at_bodies

SV_FlyMove against the other bodies, for a monster its velocity has
just moved from `before` (a knock, a fall, a leap; the move itself is
traced against the world): it stops where its box meets another solid
body's, goes on along that face, and loses its speed into it
(ClipVelocity). What it struck is `bumped`, for a leap's touch. Landed
on another's head it rests there off the ground (only the world is
ground to SV_FlyMove) and is looked at again every tick, so that it
falls when the one below moves away.

## CombatTick.tend

A medic's current patient, searching twice a second for a new one.

## CombatTick.clear_shot

Q1 CheckAttack / Q2 M_CheckAttack: hold a ranged attack unless the
shot from the eye reaches the target, not another monster in the way.

## CombatTick.run_start

Start a sequence the run cycle begins itself on its first frame (Q1
hknight_run1's CheckForCharge): with the target in sight, attacks due,
the target in range and, if the sequence asks, nearly level with it.

## CombatTick.trigger_start

Start the first sequence with this `trigger` whose conditions hold: a
sequence begun by the run cycle (above) or by first sighting the enemy
(Q2 soldier_sight's run-and-shoot, half the time above Easy with the
enemy at RANGE_MID or beyond). The monster launches it as it stands,
without first turning to face.

## CombatTick.select_foe

Q3 BotFindEnemy: keep a living, visible enemy; otherwise take the
nearest visible competitor, falling back to the player.

BotFindEnemy notes whether the bot's health just fell.

The current enemy is kept while it is in sight, while the bot is
alerted, or while a battle node (fighting, retreating from or
chasing it) still has it in mind.

ai_dmq3.c BotFindEnemy: alert characters see further; only a closer
enemy replaces the current one; a new enemy must be inside the view
(enemy_view) unless the bot was hurt or the enemy is firing.

## CombatTick.other_bodies

The origins of the living players a bot can bump into (BotCheckBlocked):
the bots near it and the human.

## CombatTick.sees

BotEntityVisible from a bot's eye to another player's box.

## CombatTick.pose_body

A Q3 body follows its bot the way bg_pmove.c animates every player:
legs from its movement, torso from its weapon, and cg_event.c's sounds
from where it stands.

## CombatTick.begin

The level's AAS mesh, looked up once per level.

The dead are filed only while they still block (a Q1
monster dying, until its SOLID_NOT frame).

The world runs on while the player lies dead, in every game.

## CombatTick.think

Inert targets (exploding barrels) only wait to be destroyed.

Targeted static figures leave the scene, as the original teleport-away bodies do.

A ducked bot moves in the crouching player's box (PM_CheckDuck).

Q3 players drop their weapon when they die.

TossClientItems as the body starts to fall; in a nodrop
void nothing is dropped.

Q1 DropBackpack / Q2 Drop_Item: the carried item lands at the
body's feet (Q2 items sit 15 units up, as droptofloor leaves them).

The frames it plays step it as they begin, and it is carried
through the step it was taking, as the living are.

A dead player keeps falling (its pmove runs on); so do fliers.

BossExplode: a settled Q2 boss wreck blows apart.

The mech's pilot bursts out toward the player once the wreck settles.

CopyToBodyQue: the old body stays where it fell.

g_client.c ClientSpawn: 25 over maximum, empty armor and inventory.

g_client.c ClientSpawn: G_KillBox telefrags whoever stands there,
and EV_PLAYER_TELEPORT_IN shows the spawn effect.

Arena bots fight every competitor; campaign monsters hunt the player
unless infighting has turned them on another monster (ai.qc ai_run
returns to the old enemy once that one dies).

ai_main.c: a bot looks for enemies at its think rate (10 Hz), not
every physics tick, and keeps its enemy in between. Each bot
starts at its own decision offset, so their looks are staggered.

Q2 m_medic.c: a medic makes the best corpse in sight its enemy
(AI_MEDIC), runs to it and raises it with its cable.

Q1 ai_run and Q2 ai_checkattack (hesDeadJim): with its enemy dead a
monster goes back to standing, or to the path it walked, once the
attack it was in is done. FindTarget never takes a dead client.

An alerted monster leaves its patrol unless it is bound for a combat point.

Q2 ai_stand / Q1 idle frames: an unalerted monster mutters now and
then, every 15 to 30 seconds.

Q2 AI_GOOD_GUY (misc_insane): passive figures never hunt.

Q2 PlayerNoise: gunfire is heard within 1000 units.

Q1 sight_entity / Q2 sight_client: a monster that has just
spotted the player wakes others that can see it.

Q1 ai.qc FindTarget / Q3 BotFindEnemy: invisible players are
not newly noticed, though Q3 bots still spot muzzle flashes.

Q1 ai.qc HuntTarget: SUB_AttackFinished(1), a moment
to react before a newly woken monster first fires.

soldier_sight: either sight sound, drawn beside
the monster's stream.

Attack only with a fresh sight query, never cached visibility.

Q2 tank_attack: over an enemy lying dead below zero
health, its strike and nothing else.

A flier that holds its fire may side-step
(AS_SLIDING) until its check next decides. Q2
M_CheckAttack: three times in ten. Q1
WizardCheckAttack: whenever the shot is clear and
the enemy nearer than mid range.

Q2 ai_run keeps an enemy it has seen until one of them dies
too; out of sight it makes for where it last saw the enemy and
then along the player's trail (`pursue`).

Q1 ai_run keeps its enemy until one of them dies, and movetogoal
steers at the enemy itself whether it is visible or not, so a
woken monster follows the player through the level.

Bots steer here unless they are fighting (BotTactics steers
them then); monsters move by their frames' steps (stride_frame).

Arena goals sit at the bot's own eye height above the item.

A bot's way to a new goal is chosen at once
(BotMoveToGoal picks a reachability every frame).

AAS routes are followed every tick below; local routes here.

Q3 bots route over the map's AAS, the original bots' own data.

botlib avoids goals it cannot route to; pick another.

moveresult.failure: the AI gives the goal up.

The bot's travel follows the plan itself (its
passages); the waypoint lists are the same lists.

A route waypoint is walked right up to until it counts as
reached.

A bot with the map's AAS moves by its travel alone
(BotMoveToGoal, below): with no route it makes no move, as
with no reachability there, where heading straight for the
goal would take it off a ledge or a platform.

Local separation is evaluated with steering, not every physics tick.

AAS legs are known passable (drops, jumps and pads included);
a floor probe would reject some, so the bot heads straight on.

A blocked local route is searched again; an AAS
route is authoritative, so only this heading fails.

Candidates are ordered by descending directional score.

Bots travel their AAS route every frame (be_ai_move.c BotMoveToGoal).

EA_Crouch from the movement.

Swimming, the bot heads straight for the point, up or down
(be_ai_move.c MFL_SWIMMING keeps the direction's height).

BotAIBlocked: the move its last think made round an obstacle.

A monster starting or holding an attack is no longer sliding
(ai_run_missile and ai_run_melee leave AS_STRAIGHT); one
gone idle has no enemy its heading was turned on.

HuntTarget turns its heading on a new enemy: on the
enemy itself, or on where the noise of one was.

Bots run at their rule's speed; monsters step by their frames.

bg_pmove.c pm_duckScale: crouching Q3 bots move at a quarter speed.

Travel slows a bot onto a mover or a rocket jump's takeoff.

Bots keep steering over stair steps and drops, but not while a jump or
pad launch is still carrying them upward (weapon jumps steer through
the air, BotFinishTravel_WeaponJump).

A held attack turns the monster in place toward its enemy.

Q1 ai_face/ChangeYaw, Q2 M_ChangeYaw: toward the goal by the
monster's yaw speed each 0.1 s frame, spread over the frame's
ticks. A monster walking or running is turned by its steps instead
(SV_StepDirection), and one in pain does not turn at all: its
frames only step it (ai_pain, ai_painforward, Q2 ai_move).

Once it faces its enemy the held attack starts. The attack state
outlives a change of enemy (HuntTarget leaves it), so it turns on
the enemy it now has.

Motion and gravity run at 120 Hz. Resting actors probe support
at 20 Hz, and a settled one only once its place is disturbed.

A Q3 bot swims by its steering, up and down too (its
water level is sampled like the player's, ImmerseBots).

A move that went nowhere settles the actor (on the ground,
or wedged where gravity cannot move it).

A bot cannot walk into the player (a leap is a toss that
lands on it instead).

Demon_JumpTouch, mutant_jump_touch: the leap has run into
its enemy (SV_Impact, at the speed it met it with).

A monster turning to a held attack stays on its run frames (their
ai_run calls ai_run_missile / ai_run_melee), without moving.

Idle patrols use the walk cycle (Q1 prowl/walk, Q2 walk) at 10 Hz.

Q1 wiz_side1-8: a sliding Scrag hovers.

Whether the cycle has just come round to its first frame.

Every monster frame is a 0.1 s think (Q1 QuakeC frame
functions, Q2 FRAMETIME).

A branching frame's think may send the cycle back (Q2
soldier_walk1_random) once the frame has played.

Each new frame of a walk or run cycle is one think of the monster
(Q1 ai_walk(dist) / ai_run(dist), Q2 M_MoveFrame), taking that
frame's step.

The cycle's first frame thinks a tick on, when a monster
alerted this tick has its combat point (FoundTarget).
Attack frames leave it facing its enemy (ai_face,
ai_charge), so its heading is turned on the enemy again.

The cycle keeps time with the monster's own 10 Hz
decisions, which are spread over the ticks: its frames
turn over as it decides, and monsters woken together do
not all think on one tick.

A bot's held weapon is baked along its body's poses, frame for frame.

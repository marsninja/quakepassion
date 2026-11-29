# enemies

Campaign enemy definitions; behavioral special cases remain explicit work.

## Q1_FLASH

Muzzle-flash light colours: Q1 EF_MUZZLEFLASH (the engine's orange flash)
and Q2 CL_ParseMuzzleFlash2's per-weapon dlight colours.

## two

Q2 model frames use two digit numbering within each family.

## span

Frames `first` to `last` of a numbered family: span("pain", 101, 105).

## on_frame

A sound on one frame of a pain or death.

## span2

The same in two digits: span2("death", 1, 11) is death01 to death11.

## soldier_shot

One m_soldier.c attack sequence firing the weapon of its class
(soldier_fire): the light soldier's blaster bolt, the soldier's shotgun or
the machine gunner's burst, which holds the fire frame for 4 to 11 shots
(AI_HOLD_FRAME until pausetime). Every shot is aimed with the same scatter.

## soldier_attacks

m_soldier.c: the sequences a soldier of this class attacks with. Muzzles
are m_flash.c's MZ2_SOLDIER_* offsets for each sequence's flash number, already
scaled by 1.2.

soldier_attack: the machine gunner only has attack4 (flash 3).

soldier_attack: attack1 or attack2 at even odds. Each has a refire
frame for the blaster (refire1) and a later one for the shotgun
(refire2), after soldier_cock: with the enemy alive, back to the
frame before the shot when it is in RANGE_MELEE or, on skill 3,
half the time. A blaster soldier otherwise skips the cocking
frames (attak110, attak216); a shotgun soldier plays on.

soldier_dodge's attack3 (flash 2): duck and shoot, crouched from
soldier_fire3's duck-down on attak303 to soldier_duck_up on attak307.
soldier_attack3_refire goes back from attak306 to attak303 while the
second-long duck has more than 0.4 s left, which is once. The machine
gunner's burst resets that pause, so it holds attak303 and never loops.

soldier_sight's attack6 (flash 7): above Easy, half the soldiers that
sight an enemy at RANGE_MID or beyond run at it through runs01-14,
firing on runs04. soldier_attack6_refire runs on from runs03 on skill 3
while the enemy is still that far.

## infantry_dying_shots

m_infantry.c InfantryMachineGun in infantry_move_death2: on each of
death211-222 the dying infantry's gun fires, from flashes
MZ2_INFANTRY_MACHINEGUN_2 to _13 and along its facing less `aimangles` (so
many degrees up and to its right).

## insane_pains

m_insane.c insane_pain: these frames with one of the player's two pain
cries for the marine's health (under 25, 50 or 75, or more), which it makes
before its Nightmare test.

## insane_deaths

insane_die: these frames with one of the player's four death cries.

## enemy_rule

Exploding barrels: Q1 misc.qc barrel_explode (160 radius damage) and Q2
g_misc.c barrel_explode (150 plus 40 radius). They take any damage.

g_turret.c SP_turret_driver: an infantry body with 100 health that
stands its ground, never attacks by itself and neither flinches, sights
nor dodges; its turret does the shooting.

SP_misc_explobox: -16 -16 0 to 16 16 40.

boss.qc: a 256-wide box from 24 below its origin to 256 above;
boss_awake sets its health (1 on Easy, else 3).

boss_awake: yaw_speed 20.

hknight_pain: the cry whenever pain is due, then a flinch when
random()*30 does not exceed the damage, or without the roll
once 5 s have gone since pain was last due; pain_finished one
second.

hknight_die: die or dieb at even odds; die lurches forward (ai_forward).

hellknight.qc hknight_run1-8 ai_run, hknight_walk1-20 ai_walk.

th_missile hknight_magicc1-11: six spikes from magicc6,
each 6 degrees further round (hknight_shot(-2..3)).

hknight_shot: the box centre, 20 ahead.

th_melee hknight_melee: in melee range (CheckAttack's
RANGE_MELEE, 120) the slice, the smash and the wide
attack in turn (the global hknight_type), each slash1
at its start and ai_melee hits within 60.

CheckForCharge from hknight_run1: a visible target at
least 80 away and within 20 in height, once attacks
are due, draws the charge (hknight_char_a1-16) with
SUB_AttackFinished(2); ai_melee hits on char_a6-11.

army_pain: random() under 0.2 pain, under 0.6 painb, else painc, each
with its own sound and pain_finished; ai_painforward steps on,
ai_pain steps back.

army_die: die or cdie at even odds; cdie backs away (ai_back). The
third frame drops the backpack.

grunt.qc army_run1-8 ai_run, army_walk1-24 ai_walk.

FireBullets: 10 ahead at 0.7 of the box's height.

rottweiler.qc: DogCheckAttack bites in melee range and otherwise
leaps (CheckDogJump, 80 to 150 units) at 300 forward and 200 up.

dog_pain: pain or painb at even odds on every hit, with no
pain_finished to wait out; painb backs away (ai_pain).

dog_die: die or dieb at even odds.

rottweiler.qc dog_run1-12 ai_run, dog_walk1-8 ai_walk.

knight_pain: pain when random() is under 0.85, else painb stumbling
forward (ai_painforward); pain_finished one second.

knight_die: die or dieb at even odds.

knight.qc knight_run1-8 ai_run, knight_walk1-14 ai_walk.

th_melee knight_attack: in melee range (CheckAttack's
RANGE_MELEE, 120) a standing swing when closer than 80,
otherwise the running attack.

knight_atk1-10: ai_charge steps, ai_melee on atk6-8.

knight_runatk1-11: ai_charge(20), then 20-unit strides
at a point 30 left of the target (ai_charge_side) that
bring it up alongside, ai_melee_side on runatk5-9, and
ai_charge(10).

enf_pain: one random() picks the sequence (under 0.2 paina, 0.4
painb, 0.7 painc, else paind) and the sound (under 0.5 pain1), so
painc is heard with either.

enf_die: die or fdie at even odds; die lunges forward (ai_forward).
The third frame drops the backpack.

enforcer.qc enf_run1-8 ai_run, enf_walk1-16 ai_walk.

enforcer_fire: v_forward * 30 + v_right * 8.5 + '0 0 16'.

VEC_HULL2_MIN/MAX.

ogre_pain: random() under 0.25 pain, 0.5 painb, 0.75 painc, 0.88
paind, else paine; the last two stagger back (ai_pain) and set
pain_finished two seconds, the rest one.

ogre_die: die or bdie at even odds; bdie steps forward (ai_forward).
The third frame drops the backpack.

ogre.qc ogre_run1-8 ai_run, ogre_walk1-16 ai_walk.

OgreFireGrenade: from the origin.

Wiz_Pain: the cry on every hit, a flinch when random()*70 does not
exceed the damage, and no pain_finished.

wiz_death1 throws the corpse: up to 200 either way along x
and y, and 100 to 200 upward.

scrag.qc wiz_run1-14 ai_run, wiz_walk1-8 ai_walk.

flymonster_start_go: yaw_speed 10.

Wiz_StartFast: '0 0 30' + v_forward * 14 and
v_right * -14 for the first spike, 14 the second.

demon1_pain: the cry whenever pain is due, a flinch when
random()*200 does not exceed the damage.

fiend.qc demon1_run1-6 ai_run, demon1_walk1-8 ai_walk.

sham_pain: the cry on every hit, a flinch when random()*400 does
not exceed the damage and pain_finished (two seconds) has passed.

shambler.qc sham_run1-6 ai_run, sham_walk1-12 ai_walk.

sham_swingr9: half the time straight into the other swing.

sham_swingl9: half the time straight into the other swing.

sham_magic11: a fourth bolt on skill 3.

zombie_pain: one of four quick pains at even odds, each with its
own sound and ai_pain / ai_painforward steps.

zombie_paine: knocked flat. It slides back, lies on paine11 for
five seconds (nextthink + 5) and gets up again.

zombie.qc zombie_run1-18 ai_run, zombie_walk1-19 ai_walk.

zombie_pain: the quick pains set no pain_finished. A hit
during one arms three seconds in which the next hit knocks
it down, as a hit of 25 or more does at once.

ZombieFireGrenade(st): st_x ahead, st_y right,
st_z - 24 up.

vore.qc shal_run1-12 ai_run and shal_walk1-12 ai_walk (frames walk2-12, walk1).

ShalMissile: '0 0 10' above the origin.

spawn.qc tbaby_run1-25: ten ai_face frames, then ai_run(2); tbaby_walk1-25 likewise.

fish_pain: always, backing away 6 units a frame (ai_pain).

rotfish.qc f_run1-9 ai_run over the odd swim frames, f_walk1-18 ai_walk.

swimmonster_start_go: yaw_speed 10.

gunner_pain: pain3 for 10 damage or less, pain2 up to 25, else pain1.

m_gunner.c gunner_move_run / gunner_move_walk, MODEL_SCALE 1.15.

gunner_opengun on attak209, the first frame.

GunnerFire: MZ2_GUNNER_MACHINEGUN_1 to 8, scaled 1.15.

flyer_pain: rand() % 3, each sequence with its sound.

m_flyer.c flyer_move_run / flyer_move_walk.

flymonster_start_go: yaw_speed 10.

flyer_frames_attack2: it backs off 10 on each of
the eight frames it fires.

flyer_fireleft / flyer_fireright in turn.

floater_pain: (rand() + 1) % 3 is pain1 one time in three, else pain2.

m_float.c floater_move_run / floater_move_walk.

flymonster_start_go: yaw_speed 10.

hover_pain: pain3 or pain2 at even odds for 25 damage or less, else
pain1, each with its sound.

hover_die: one sequence, either death sound at even odds.

m_hover.c hover_move_run / hover_move_walk.

flymonster_start_go: yaw_speed 10.

hover_frames_start_attack, attack1 and end_attack.

mutant_pain: random() under 0.33 pain1, under 0.66 pain2, else pain3.

mutant_die: death1 or death2 at even odds.

m_mutant.c mutant_move_run / mutant_move_walk.

mutant_move_jump's ai_charge distances; it is off
the ground from mutant_jump_takeoff on attack03.

parasite_pain: one sequence, either pain sound at even odds, both
after the Nightmare test.

m_parasite.c parasite_move_run / parasite_move_walk.

brain_pain: random() under 0.33 pain1, under 0.66 pain2, else pain3.

brain_die: death1 or death2 at even odds.

m_brain.c brain_move_run / brain_move_walk1.

medic_pain: pain1 or pain2 at even odds, each with its sound.

m_medic.c medic_move_run / medic_move_walk.

medic_move_attackCable (attack33-60): the hook launches
at attack42, the cable holds from attack43 to 51 and the
corpse stands up at attack50; then it retracts.

medic_move_attackBlaster's ai_charge distances.

medic_continue on attack14: with the enemy in sight,
95 times in 100 it goes on to the hyperblaster
(attack15-30); otherwise the attack ends there.

flipper_pain: pain1 (flppn201-205) or pain2 at even odds.

m_flipper.c flipper_move_run_loop (FLIPPER_RUN_SPEED) / flipper_move_walk.

swimmonster_start_go: yaw_speed 10.

tank_pain: nothing for 10 damage or less; up to 30 it shrugs off
four hits in five; on Hard and above no pain while firing its
blaster or rockets. pain1 up to 30 damage, pain2 up to 60, else pain3.

tank_dead: -16 -16 -16 to 16 16 0.

m_tank.c tank_move_run / tank_move_walk.

tank_run: AI_BRUTAL against a player.

tank_move_attack_blast and tank_move_attack_post_blast.

tank_reattack_blaster: on Hard and above, with the
enemy alive and in sight, six times in ten it fires
attak111-116 again (tank_move_reattack_blast).

TankMachineGun: MZ2_TANK_MACHINEGUN_1 to 19 as the gun sweeps.

tank_move_attack_pre_rocket, _fire_rocket and
_post_rocket.

tank_refire_rocket: on Hard and above, with the
enemy alive and in sight, four times in ten it fires
attak322-330 again.

tank_move_attack_strike (attak201 to attak238), which
tank_attack plays over an enemy below zero health:
tank_windup on the 19th frame and TankStrike, a sound
and no more, on the 26th. tank_poststrike then lets the
enemy go.

supertank_pain: up to 25 damage it shrugs off one hit in five; on
Hard and above no pain while firing its rockets. pain1 for 10
damage or less, pain2 up to 25, else pain3, each with its sound.

supertank_dead: -60 -60 0 to 60 60 72.

m_supertank.c supertank_move_run / supertank_move_forward.

boss2_pain: the light pain under 30 damage (its own sound under
10), else the heavy one; it has no Nightmare test.

boss2_dead: -56 -56 0 to 56 56 80.

m_boss2.c boss2_move_run / boss2_move_walk.

flymonster_start_go: yaw_speed 10.

boss2_frames_attack_pre_mg, attack_mg and post_mg.

Boss2MachineGun: the left and right guns together.

boss2_frames_attack_rocket: the recoil on the
frame it fires (ai_move -20).

Boss2Rocket: MZ2_BOSS2_ROCKET_1 to 4 at once.

jorg_pain: up to 40 damage it shrugs off six hits in ten. pain1 up
to 50 damage, pain2 up to 100; beyond that pain3 three times in ten.

jorg_move_death: fifty frames; the shipped model names the
23rd "death33" as well as the 33rd.

m_boss31.c jorg_move_run / jorg_move_walk.

jorg_pain: a little less pain while it winds up
(attak101-108) and next to none while it fires.

jorg_firebullet: the left and right arm guns together.

jorg_pain: attak201-208.

makron_pain: up to 25 damage it shrugs off one hit in five. pain4 up
to 40 damage, pain5 up to 110. From there to 150 the dangling else
gives pain6 two chances (0.45, then 0.35 of the rest); above 150
there is no pain at all.

makron_die: the torso is put down 84 units
along -y as the death begins. makron_torso_think
plays death301 round to death319.

makron_dead: -60 -60 0 to 60 60 72.

m_boss32.c makron_move_run / makron_move_walk.

MakronHyperblaster: MZ2_MAKRON_BLASTER_1 to 17 by frame.

m_insane.c: harmless marines (AI_GOOD_GUY) that never hunt the
player; they moan and scream, crawl with spawnflag 4, and hang
crucified with spawnflag 8. All of them can be killed.

insane_pain: crucified, it struggles (cross16-30) with
insane_scream, one of eight screams. insane_die leaves
it hanging as it is.

insane_run / insane_walk: the crawl (insane_move_runcrawl) or the
normal walk (insane_move_run_normal), both stepping with ai_walk.

insane_pain, insane_die: the crawling or the standing sequence.

chick_pain: pain1 for 10 damage or less, pain2 up to 25, else pain3.

chick_die: death1 or death2 at even odds, each with its sound.

chick_dead: -16 -16 0 to 16 16 16.

m_chick.c chick_move_run / chick_move_walk.

berserk_pain: pain1 under 20 damage, and half the time from there up;
otherwise pain2.

berserk_die: death1 for a killing hit of 50 or more, else death2.

m_berserk.c berserk_move_run1 / berserk_move_walk.

gladiator_pain: its airborne pain when thrown upward faster than 100.

m_gladiator.c gladiator_move_run / gladiator_move_walk.

infantry_pain: pain1 or pain2 at even odds, each with its sound.

infantry_die: rand() % 3; death2 has the other death sound.

m_infantry.c infantry_move_run / infantry_move_walk.

infantry_move_attack1's ai_charge distances.

infantry_cock_gun on attak104.

infantry_swing on attak203; infantry_smack's melee2 when
the punch lands.

soldier_sight: solsght1 or solsrch1 at even odds.

soldier_pain: random() under 0.33 pain1, under 0.66 pain2, else
pain3; thrown upward faster than 100 it takes pain4 instead, which
it picks before the Nightmare test.

soldier_die: death3 for a head shot, otherwise rand() % 5 among
death1, death2, death4, death5 and death6.

soldier_fire6 on death122 and soldier_fire7 on death125: its gun
goes off along the way it faces (flashes 5 and 6), the machine
gunner holding each frame for a burst.

m_soldier.c soldier_move_run; MODEL_SCALE 1.2.

soldier_walk: soldier_move_walk1 or soldier_move_walk2 at
random. walk1's soldier_walk1_random goes back from walk110
to walk101 nine times in ten, else it stands through
walk111-133.

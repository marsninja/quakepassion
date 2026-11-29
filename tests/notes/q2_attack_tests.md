# q2_attack_tests

Start one of a monster's attack sequences by name, as its decision would.

## run_sequence

Run a started sequence on for `seconds` in 20 Hz slices.

## refire_soldier

A soldier of `kind` with a speaker for its cocking sound.

## expected_muzzle

Where a monster's `index`th shot should leave, from its origin.

## test monster shots leave their muzzles and light a flash there

MZ2_SOLDIER_BLASTER_1: 10.6, 7.7, 7.8 scaled by 1.2.

The flash is gone a tenth of a second later.

## test a volley fires each rocket from its own tube and walls stop muzzles short

Q1 enforcer_fire: a wall between the origin and the muzzle holds the shot.

Without muzzles a shot still leaves the eye.

## test soldier attack tables follow m_soldier.c

Frames play at 10 Hz for the whole sequence.

soldier_attack: skin 4 and up only has attack4.

The burst resets soldier_attack3_refire's pause: no loop.

attak101-112 with soldier_fire1 on attak103; attak201-218 with
soldier_fire2 on attak205.

MZ2_SOLDIER_BLASTER_1/_2 and _SHOTGUN_1/_2, scaled by 1.2.

soldier_cock on attak108 and attak213.

refire1 (blaster) on attak106/attak208 goes back to attak102/
attak204 or on to attak110/attak216; refire2 (shotgun) on
attak109/attak215 goes back or plays on.

attak301-309 going back once from attak306 to attak303.

soldier_move_attack6: runs01-14, soldier_fire8 on runs04.

MZ2_SOLDIER_BLASTER_8, or _SHOTGUN_8 / _MACHINEGUN_8.

## test soldier_attack picks attack1 or attack2 at even odds

Never the dodge's attack3 or the sighting's attack6.

## test a blaster soldier refires up close or by skill and otherwise skips the cocking frames

Past attak106 with the enemy out of RANGE_MELEE: on to attak110.

In RANGE_MELEE: back to attak102, and the bolt leaves again on attak103.

attack2 goes back to attak204 or on to attak216.

Skill 3 goes back half the time at any range, without needing sight.

A dead enemy: the frames play on, through soldier_cock on attak108.

## test a shotgun soldier cocks its gun and refires after it

Out of RANGE_MELEE below skill 3 the twelve frames play straight through.

Up close it goes back from attak109 to attak102, having cocked.

attack2: soldier_cock on attak213, back from attak215 to attak204.

## test the run-and-shoot strides its frames, fires on runs04 and runs on only on skill 3

The machine gunner holds runs04 for its burst: the frame steps as
it is first shown (M_MoveFrame) and not again while it is held.

(A slice before runs05 begins.)

The fourteen ai_charge distances, by MODEL_SCALE 1.2, each along
the soldier's own facing.

soldier_attack6_refire: back to runs03 on skill 3 with the enemy still
at RANGE_MID or beyond; otherwise the sequence ends.

## test a crouched machine gunner holds attak303 for its burst and a refire survives a save

soldier_duck_up on attak307, the burst's hold later.

A sequence sent back by its refire resumes from the saved clock.

## voiced

A monster of `kind` with a speaker for each of `sounds`.

## test the infantry cocks its gun and its punch smacks when it lands

infantry_cock_gun on attak104, before the burst on attak111.

infantry_smack: melee2 only when fire_hit lands.

## test the tank refires its blaster and rockets on Hard, and the medic goes on to its hyperblaster

tank_reattack_blaster (0.6) and tank_refire_rocket (0.4), skill 2 up.

The ai_charge and ai_move distances of its blast and rocket moves.

medic_continue on attack14: in sight, 95 times in 100 on to attack15-30.

Out of sight it always ends there.

mutant_move_jump: 17 forward on attack02 before it takes off.

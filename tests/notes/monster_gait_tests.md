# monster_gait_tests

Per-frame monster locomotion: Q1 ai_run/ai_walk distances and Q2 mframe_t
move tables give each frame of a monster's cycle its one step.

## test every moving Q1 and Q2 monster has run and walk distances for each frame

m_soldier.h and m_gunner.h MODEL_SCALE; Q1 moves by the raw distance.

## test each frame of the cycle steps the monster that frame's distance

ogre_run4: ai_run(22).

The cycle wraps: frame 9 is run2, ai_run(12).

Unalerted it walks: ogre_walk6, ai_walk(5).

Q2 M_MoveFrame scales distances: soldier run03 is 10 * 1.2.

A backwards frame steps back (soldier walk110, ai_walk(-1)).

Bots have no frame tables: they run, at their rule's speed.

## test a running monster takes one whole step a frame, carried over the frame's ticks

A tick of 1/128 s keeps the frame clock exact: the cycle is entered
on the first tick, its first frame thinks on the second, and frame n
begins on tick ceil(12.8 n).

Between thinks the body only glides toward where its step ended.

ogre_run1's ai_run(9) is already taken: other steps find the
ogre there, though it is drawn at its start.

run2 begins: the first step has ended, exactly.

ogre_run1-8: 9 + 12 + 8 + 22 + 16 + 4 + 13 + 24 = 108 units, and run1
again has begun.

## test a Q2 knockback slides on under friction

SV_Physics_Step friction takes 6 * speed a second off the knock.

A knocked monster's carried step ends at once, and the knock slides
it on from there.

## test each monster turns by its own yaw speed a frame

walkmonster_start 20; flymonster_start and swimmonster_start 10;
Chthon's boss_awake 20.

Alerted to a player square to the left, a grunt's first step turns it
20 degrees and a Scrag's 10 (SV_StepDirection's ChangeYaw), carried
over the frame's twelve ticks.

## test a Q2 soldier sets off on either walk and walk1 mostly loops at walk110

soldier_move_walk1 (walk101-133) and soldier_move_walk2 (walk209-218).

On walk2 the steps are its own frames' (walk209: 4, scaled 1.2).

Once walk110 has played, soldier_walk1_random: back to walk101
nine times in ten, else on into walk111.

Both walks are taken about as often; walk1 goes round far more often
than it stands.

## turning_fight

A monster on open ground with its enemy square behind it, ready to attack.

## test a Q2 monster turns in place to face its enemy before it attacks

Always take the shot when it rolls for one.

Held: it stays where it is, turning toward its enemy.

ai_run_missile launched it only once within 45 degrees: 135 degrees
at 20 a frame takes the turn into its seventh frame.

## test Q1 CheckAttack launches at once while the ogre's check waits to face

FacingIdeal's 45 degrees either way round.

A monster in pain holds its attack until the pain is over.

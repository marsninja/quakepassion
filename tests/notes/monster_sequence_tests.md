# monster_sequence_tests

Pain and death sequences: each monster's tables against the originals', the
selection rules of its pain and die functions, and the strides they carry.

## ORIGINAL_SEQUENCES

Each original pain and death sequence as "frames:net stride:total stride",
pains then deaths, read from the mmove_t tables of m_*.c and the frame
functions of the v101 QuakeC (ai_painforward and ai_forward ahead, ai_pain
and ai_back behind).

## signatures

A sequence list as the table above writes one, each sequence once.

## sequenced

A monster of `kind` with a speaker for every sound its pain and death make.

## pain_drawn

The name of the pain a hit of `damage` draws, or "" for none.

## death_drawn

The name of the death a killing hit of `damage` draws.

## tally

How often each name comes up over `trials` seeds.

## heard

How many times the speaker for `path` has been asked to play.

## strip

A floor from `back` to `front` along x, its top at z 0.

## stagger

Play out the pain a monster is in, in 20 Hz slices, and return its x.
Each frame's step is carried over the frame's slices, as the combat tick
carries it.

## test every monster's pain and death tables match the originals

zombie_paine, the knockdown: thirty frames, 15 back in all.

paine11 waits five seconds (nextthink + 5) before it gets up.

m_insane.c: the standing or the crawling sequences, by its stance.

Only the soldiers and the gladiator have a pain for being thrown.

## test pain sequences are drawn by damage where the originals do

chick_pain, gunner_pain, tank_pain, supertank_pain: damage brackets.

tank_pain ignores 10 damage or less; up to 30 it flinches one time in five.

supertank_pain and makron_pain shrug off a fifth of hits up to 25, jorg_pain
six in ten up to 40.

jorg_pain: pain3 three times in ten past 100 damage, and the wait is
spent either way. makron_pain: pain6 from 111 to 150, nothing above.

berserk_pain: pain1 under 20 damage, either from there up.

hover_pain: pain3 or pain2 at even odds up to 25 damage.

tank_pain, supertank_pain: on Hard, none while the rockets fire.

## test pain sequences are drawn at the originals' odds with their own waits and sounds

army_pain: 0.2 pain (pain_finished 0.6), 0.4 painb and 0.4 painc (1.1).

knight_pain: painb 15 times in 100. ogre_pain: paind and paine a quarter
between them, with two seconds' pain_finished.

enf_pain: one random() picks sequence and sound, so paina and painb are
heard with pain1, paind with pain2 and painc with either.

dog_pain and fish_pain have no pain_finished: every hit starts the pain again.

floater_pain: pain1 one time in three. flipper_pain, infantry_pain,
medic_pain: even odds, each with its sound.

boss2_pain: the light pain's sound changes at 10 damage.

## test who cries out and who flinches follows each pain function

On Nightmare a Q2 monster has no pain frames. Those whose sound comes
before that test still cry; the rest are silent. boss2_pain has no test.

T_Damage: every hit on Nightmare puts the next pain five seconds off.

g_combat.c T_Damage: a ducked monster's pain function is not called.

Wiz_Pain and sham_pain cry on every hit, flinch or not.

hknight_pain and demon1_pain cry when pain is due, before the flinch
roll. A Hell Knight left alone for more than 5 s flinches without it.

Not again until pain_finished.

A turret's driver never flinches.

## test pain frames stagger a monster along its facing without leaving its ground

soldier_move_pain2: 13 back on the first frame by MODEL_SCALE 1.2,
ending 1 back in all.

The first frame's step is taken as the frame begins.

army_painb: ai_painforward 13 and 9, then ai_pain 2.

The stride follows the facing.

mutant_move_pain2 throws it 24 back in its first frame. With the
floor ending, or a wall standing, 18 behind it, it takes none of that
step (M_walkmove: the whole step or nothing).

On open ground the step is taken at once and the body carried
through it over the frame.

A monster in the air does not stride.

fish_pain backs a swimming fish away 6 a frame (SV_movestep's swim
move: the whole step or none); out of the water it stays put.

zombie_paine: the knockdown slides back before it lies still, and
shuffles forward as it gets up after the hold.

The combat tick drives it.

infantry_move_pain1 and pain2 both start 3 back: the step is taken
with the frame and the body is half-way through it half a frame on.

## test a monster thrown into the air takes its airborne pain

soldier_pain: pain4 when velocity z is over 100, even on Nightmare.

Thrown while it flinches on pain1-3, it changes to pain4; the cry and
the wait are not repeated.

gladiator_pain tests Nightmare first.

## test death sequences are drawn by each die function's rule

soldier_die: death3 for a hit within 4 units of the eye (origin plus
viewheight 25), otherwise one of the other five.

The point is the hit's alone.

berserk_die: by the killing hit's damage.

infantry_die: rand() % 3; death2 has the other sound. chick_die: each its own.

Even odds: army_die, dog_die, knight_die, hknight_die, enf_die,
ogre_die, brain_die, mutant_die, chick_die.

A death sound, whichever falls: the rule's where the sequence has none.

A monster that gibs draws no sequence.

## test death frames carry their strides and stay on the ground

army_cdie backs away 29; enf_die lunges 34; ogre_bdie steps 41;
hknight_die lurches 46; soldier_move_death1 falls back 35 by 1.2.

Not off a ledge: the backing grunt stops where the floor ends 12
behind it.

The combat tick plays the death it drew and strides it.

## test a corpse keeps its box until its death ends and is then left its dead box

Falling, it is still hit at eye height.

soldier_dead: -16 -16 -24 to 16 16 -8.

tank_dead: -16 -16 -16 to 16 16 0 from a body 32 wide and 72 tall.

## test a death in progress and a held attack survive a save

It falls on from where it was.

A save without the record leaves no death drawn and no attack held.

## in_pain

Give a monster the named pain to play from its first frame.

## test pain and death frames make the sounds their frame functions do

tank_footstep on the last frame of tank_move_pain3.

jorg_step_left and jorg_step_right through jorg_move_pain3.

makron_popup on pain616, then makron_taunt: voice4 and voice3 three
times in ten each, voice the rest.

zombie_painb9's z_fall; the knockdown's on paine10, and z_idle as it
gets up after the five seconds on the ground.

It gets up by walkmove(0, 0), which wants a floor under it.

tank_thud on death128, and the Makron's nine steps, makron_hit and
makron_brainsplorch through makron_move_death2.

## test the fiend, the zombie and the Scrag follow their own pain and die functions

demon1_pain: none in mid-leap; otherwise pain_finished is set before
the flinch roll, so a hit shrugged off spends the second too.

zombie_pain: under 9 damage is ignored. A quick pain sets no
pain_finished, so once it is over another may follow.

Hit again while it flinches: the pain runs on, and for three seconds
after the next hit knocks it down.

Down, it is hit by nothing more.

wiz_death1 throws the Scrag's corpse.

## test a Q1 body blocks until the frame its die function clears it

army_die3, knight_die3 and their like set SOLID_NOT on the third
frame, demon1_die6 on the sixth, f_death21 on the last; dog_die and
shalrath_die before any frame.

A Q2 body does not block once it is dying.

zombie_paine10 to paine12: flat on the ground the zombie is passable,
and it gets up only if nothing stands where it lies.

Blocked: back on the ground for another five seconds.

Another monster standing where it lies keeps it down as the player
does, and with nobody there it gets up.

## test an insane marine cries with the player's voice for its health

insane_pain: pain25, pain50, pain75 or pain100 by its health, either
of two, and it cries on Nightmare though it does not flinch.

Crawling it has its own frames; crucified it struggles and screams.

insane_die: one of the player's four death cries.

## test Jorg shrugs off a little more pain while it attacks

jorg_pain: random() <= 0.005 through attak101-108 and attak201-208,
<= 0.00005 through attak109-114, and nothing extra after.

The shrug is taken frame by frame of the attack being played.

## fall

Kill a monster onto the named death and play it for `seconds` at 60 Hz.

## test a dying soldier's and a dying infantry's guns go off as they fall

soldier_move_death1: soldier_fire6 on death122, soldier_fire7 on
death125, along the body's facing from flashes 5 and 6.

MZ2_SOLDIER_BLASTER_6: 27.6, 3.4, -10.4 by 1.2, forward, right and up.

Another death fires nothing.

The machine gunner holds death122 and death125 for a burst of 4 to 11.

infantry_move_death2: twelve rounds on death211-222, climbing and
swinging to its right (aimangles).

Someone standing ahead and a little to its right is caught by the first.

## test the dying Makron leaves its torso twitching beside it

m_boss32.c makron_die: a torso is put down 84 units along -y from the
Makron, facing as it does, as its death begins. makron_torso: the
rider's frames 346 to 364 (death301-death319) round at 10 Hz, with
makron/spine.wav looping.

Nothing else in either game leaves a part of itself.

While the Makron lives the torso is unseen and silent.

It plays its nineteen frames round.

The death goes on without setting it down again.

A save keeps where it lies and how far round it is.

One torn apart outright leaves none.

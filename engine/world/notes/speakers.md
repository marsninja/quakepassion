# speakers

Authored sound emitters with shared activation and persistent loop state.

Q2 and Q3 target_speaker (g_target.c SP_target_speaker, Use_Target_Speaker):
spawnflags 1 and 2 make a looping sound that each use toggles (1 starts it
on); otherwise each use plays the sound once. Q2 loops always play at volume
1 and the looping attenuation, and "attenuation" -1 means heard everywhere.
Q3 global (4) and activator (8) speakers play at full volume, and a Q3
speaker with a "random" of a tenth or more also sounds by itself every
"wait" seconds, give or take "random" (cg_ents.c CG_Speaker).

## Speaker.no_phs

Q2 CHAN_NO_PHS_ADD: a sound sent to everyone, wherever it starts
(movers' start and stop sounds).

## Speaker.audible

Whether a looping sound's entity is in the listener's frame
(engine/world/hearing.jac), and the leaf found for `origin`.

## Speaker.repeat_wait

CG_Speaker's s.frame and s.clientNum: wait and random in tenths.

## Speaker.crandom

crandom(): a value between -1 and 1.

## SpeakerTick.update

CG_Speaker: an automatic speaker sounds whenever its time comes.

## load_speakers

Sexed sounds: Q3 plays them on the activator; Q2 plays them at
the speaker in the default male voice (S_RegisterSexedSound).

Q2 SP_target_speaker: 0 means 1, and -1 means no attenuation.

Q2 looped sounds are always volume 1 at the looping falloff.

SP_target_speaker stores them in tenths of a second.

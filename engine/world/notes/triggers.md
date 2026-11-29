# triggers

Brush-contact activation of named doors through shared graph relationships.

## trigger_ready

A trigger's own signal gates it: killtargets retire it, Q2 TRIGGERED ones wait
to be armed, and one-shot relays close once they fire.

## TriggerTick.contact

multi_wait: a shot trigger takes damage again once its wait is
over; damage short of killing it stays until then.

Directional triggers only fire for players facing along them.

Q2 MONSTER triggers also fire for monsters standing in them
(Touch_Multi); their messages go to no one. A Q3 trigger fires for
every client, so for the arena's bots too (g_trigger.c Touch_Multi).

## ShootTrigger

Shootable triggers (Q1 `health`): solid until destroyed, then they fire.

## load_triggers

Passion casts Quake's secrets.

Q1 reads only NOTOUCH (1); Q2 only MONSTER, NOT_PLAYER and TRIGGERED
(1, 2, 4). Other bits are editor leftovers the games ignore.

Quake's triggers that open to a shot (a Passion level's too).

Q1 shootable triggers become solid boxes (trigger_multiple SOLID_BBOX).

## HasMonsterJump

trigger_monsterjump (Q1 trigger_monsterjump_touch, Q2 trigger_monsterjump_touch):
grounded walking monsters inside it leap along its angle at `speed` and `height`.

## MonsterJumpTick.launch

Only a monster inside the volume's bounds can be touching it.

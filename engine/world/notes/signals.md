# signals

Shared activation graph. Relays forward; consumers drain queued requests.

## Kills

killtarget: firing the source removes each killed recipient (SUB_UseTargets).

## HasChainNote

Load-time diagnostics: an entity a chain skips or a mover left static, and
why. scripts/chain_audit.jac reports them per map.

## KEY_NAMES

Q2 key pickup names (g_items.c itemlist) for trigger_key_use's message.

## counter_text

trigger_counter progress: Q1 counter_use and Q2 trigger_counter_use.

## Signal.fired

How many times a firing has come to it: for a workbench to watch.

## Signal.schedule

Timer variance belongs to its interval, not its output delay.

## Fire.announce

SUB_UseTargets/G_UseTargets: show the message, remove killtargets, then
the caller visits the targets.

Q2 trigger_elevator_use reads the caller's pathtarget (`other`).

## Fire.deliver

target_crosslevel_target fires only once its unit flags are all set.

target_crosslevel_trigger records its flags for the rest of the unit.

Q2 TRIGGERED triggers: the first use only enables touching.

trigger_key_use: "You need the <item>" with misc/keytry.wav at
most every five seconds, misc/keyuse.wav when the key is taken.

## SignalTick

Collect first, deliver second: newly scheduled events never age in this tick.

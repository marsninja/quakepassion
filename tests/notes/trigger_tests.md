# trigger_tests

## test trigger flags load and a partial target fan-out still opens its door

Q2 MONSTER and NOT_PLAYER triggers load as monster triggers; bits the
original never reads are ignored, as SP_trigger_multiple ignores them.
Named, directional, killtarget and random triggers load.

G_UseTargets skips a recipient without a use and still uses the rest.

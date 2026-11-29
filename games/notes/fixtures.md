# fixtures

Original decorative models and ambient emitters from map entities.

Q1 torches and flames (misc.qc) carry their model, frame group and the
ambientsound call each makes; Q1 ambient_* entities, fluorescent lights and
teleporters (the hum at the trigger's centre, unless SILENT) are static
looping sounds at ATTN_STATIC. Q2 dead bodies, mine lights, banners and
novelty models follow g_misc.c, and a Q2 teleporter pad hums world/amb10.

## FixtureRule.centered

The sound sits at the centre of the entity's brush model.

## fixture_rule

triggers.qc trigger_teleport: the hum unless SILENT (2).

g_misc.c SP_misc_gib_*: severed remains left lying in the level.

SP_misc_teleporter: the pad (dmspot, skin 1), its EF_TELEPORTER
sparkle and amb10 hum; a pad without a target is removed. The
teleport itself is traversal.jac's.

## populate_fixtures

Fly-by ships and their bombs take their original models.

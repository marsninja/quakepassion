# bot_bodies_smoke

Original arenas: Q3 bots fight with bodies on the three-part rig, and each
pose the audit asked for is captured from beside the bot: running, strafing,
backpedalling, firing with a muzzle flash, aiming up and down, dying, a corpse
left behind after the respawn, a quad damage shell, an item dropped on death,
the medal over a bot that just earned an award and the spawn effect where one
respawns. Each bot stands on its blob shadow. Awards come by chance in a
match this short, so from three seconds in a living bot is given one outright
every two seconds (show_award, as the game gives one) until its medal has
been captured, which the run requires.

## camera_for

A camera spot beside `target` with a clear view of it, looking at its
middle, or None.

## with entry

The camera is its own dead player. On q3dm7 the bots fight each
other; q3dm1's lone Ranger gets an unkillable human to fight.

One bot carries a quad damage, to show its shell (and drop it).

A shot is caught on its own tick, while its flash shows (sampling
every few ticks would miss flashes fired in step with them).

Mid-fall: a third of a second to a second into the death.

A bot wearing an award's medal (CG_PlayerSprites).

CG_SpawnEffect, early in its half second.

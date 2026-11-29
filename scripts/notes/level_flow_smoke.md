# level_flow_smoke

Level flow through the real game loop, with screenshots: Q1 e1m7's exit
shows the intermission plaque, then the episode text, then loads start; the
Q1 solo scoreboard and the Q2 help computer show kills, goals and secrets; a
Q2 unit exit pauses on its stats; and dying restarts a level with the state
the player entered it with (Q1 parms, Q2 autosave with keys and unit flags).

## enter_exit

Stand the player inside the level's first exit volume.

## with entry

Q1 e1m7: the exit's stats, the episode text, then start.

IntermissionThink: keys do nothing during the enforced wait.

Q1 death restart: the level entry state comes back, not a fresh loadout.

Q2: keys and unit flags survive a death restart; the help computer tallies.

A unit exit pauses on the unit's stats and keeps the keys.

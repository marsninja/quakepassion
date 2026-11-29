# aas_smoke

Original Q3 maps: parse the AAS, set up the level items bots go for
(BotInitLevelItems, with jump pad goals for floating items), and plan routes
between every pair of spawn points and item goals, with TFL_DEFAULT and with
rocket jumps. Counts the routes that take a rocket jump or ride a mover.

## with entry

Where bots start (players drop from spawn points to the floor) and
the goals of the items they go for.

A floating item's goal is the jump pad throwing bots through it: a
place to go, not one to set off from.

Bots build their travel tables in the background; here, up front.

Goals the AAS joins to nothing, which bots never choose (their
travel time is 0), are reported and left out.

With a rocket launcher, rockets and health to spare.

With rocket jumps every goal is in reach; on q3dm17 some only with them.

# q3dm12_live_player_crash_repro

Soak and profile of an arena with a live player standing at spawn:
QP_SECONDS (default 30) of play on each map in QP_MAPS (default q3dm12, the
heaviest ladder arena, and q3dm7), timing the navigation, doors, combat
(movement and routes) and bot (AI and aim) walkers per 120 Hz tick. Built
natively it is the headless repro for the arena crashes the bots' weapon
pickups (string views stored in lists) and the collector (a collection inside
a destructor) caused; it should finish every map with exit 0.

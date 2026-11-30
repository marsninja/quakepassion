# campaign_walkthrough_tests

Walk the whole Q1 and Q2 campaigns through the real game loop.

Starting from each campaign's first map, every level exit is followed. For each
exit the level is loaded as the menu loads it and the player is placed inside
the exit trigger (Q1 trigger_changelevel) or inside a touch trigger whose
chain reaches the exit (Q2 target_changelevel). The game then runs, scripted
input passing any stats screen, until the next level loads. Exits no touch
trigger reaches (buttons, shooting, monster deaths) are fired directly and
reported as such. Every map is also played for a few seconds, god mode on,
to catch crashes, stuck starts and runaway frame times.

It is a test, run where the acceptance runs are asked for (support.jac); the
test fails with the problems it found:

    QP_ACCEPTANCE=1 neojac test tests/acceptance/campaign_walkthrough_tests.jac   # QP_WALK_GAMES=q2 limits the games

Frames are a sixtieth of a second of game time each (QP_WALK_DT sets another
step; 0 uses the renderer's frame time).

## volume_center

The middle of a trigger volume's first hull, or None when it has none.

## trigger_reaching

A touch trigger whose signal chain reaches `goal`, found by walking the
Targets edges backwards from it.

## settle

Play `frames` frames with idle input; each frame's time in milliseconds.

## follow

Load `name` and reach exit number `which`, by standing in its trigger or a
touch trigger whose chain fires it (otherwise firing it directly), then play
until another level loads. Returns how it was reached and where it led.

A directional trigger (Q1/Q2 "angle") only fires for a player moving
along its facing: start behind its middle and walk through.

The first free spot behind the trigger (a doorway may be shut).

A Q2 TRIGGERED trigger waits to be armed by a use (boss1: buttons
feeding a trigger_counter). Use what feeds it, once per press it still
needs, the way the buttons would.

Pass stats screens and episode texts: fire on alternate frames.

The wait before a key may leave a stats screen (five seconds at
the end of a Q2 unit) is not what is being checked.

## walk_campaigns

Each frame is a sixtieth of a second of game time, so the frame counts
below are seconds of play whatever pace the display sets (a hidden
window is not held to the refresh rate). QP_WALK_DT=0 plays at the
renderer's own frame time.

A few seconds of play at the start, god mode on.

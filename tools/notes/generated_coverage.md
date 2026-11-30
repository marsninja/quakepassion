# generated_coverage

What the generator covers of a game, and what it leaves to the game's
own data: a count by kind of asset, and the names it leaves, by folder.

    neojac run tools -- coverage q1            # or q2, q3; QP_ASSETS as for the game
    QP_COVERAGE_NAMES=1 neojac run tools -- coverage q3   # every name left, too

Text (scripts, configs, bot files), shader scripts and maps are left by
design: the generator makes what a game draws and plays, not what it
reads as rules or what its levels are built of.

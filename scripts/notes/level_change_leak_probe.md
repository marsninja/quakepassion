# level_change_leak_probe

Level-change leak probe: load the listed maps one after another through
App.load_destination (the menu / changelevel path) and time 240 app frames
after each load. Memory is sampled from outside (see
docs/performance-status.md): the probe prints one LOAD line per map so a
wrapper can read the process RSS between loads.

QP_MAPS is a comma list of game:map (default: base1 five times); QP_FRAMES
overrides the frame count.

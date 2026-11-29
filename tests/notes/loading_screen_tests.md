# loading_screen_tests

Each game's loading screen: where Quake and Quake II put their plaque,
and the lines Quake III's information screen gives about the arena.

## test SCR_DrawLoading centres Quake's plaque above the status bar and Quake II's in the screen

gfx/loading.lmp is 144 by 24: (320 - 144) / 2, (200 - 48 - 24) / 2.

At three times the size on a 1280 by 720 window.

pics/loading.pcx: (viddef.width - w) / 2, (viddef.height - h) / 2.

## test CG_DrawInformation's lines for a local game

An arena that sets neither limit is played to ten frags (G_InitBots),
and the screen shows the limit the match has.

A map the arena list does not know.

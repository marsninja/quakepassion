# cinematic_smoke

Every original film through the one cinematic player: Quake III's RoQ
films from the pk3s and Quake II's .cin films from baseq2/video.

Each film is decoded to its end with the player's own clock stepped a
picture at a time. The report gives its size, pictures, length and decode
cost; chosen pictures are drawn through the player's screen path and
saved to .jac/screenshots/films/<film>_<picture>.png (tier1_roq_45.png).

    jac build scripts/cinematic_smoke.jac --native -o .jac/cinematic-smoke
    DYLD_LIBRARY_PATH=vendor .jac/cinematic-smoke

QP_FILMS=intro.RoQ,eou1_.cin narrows the run; QP_FILM_SHOTS=30,200 chooses
the pictures saved (counted from 1).

QP_FILM_FLOW=1 then runs Quake III's films through the game loop on the
training arena: the start-up chain (the id logo going on to the introduction
through `nextmap`, a key ending each), and a won match whose postgame plays
tier1.RoQ once and then opens the level menu. This part records ladder
progress, so give it a disposable HOME:

    HOME=/tmp/qp-films QP_GAME=q3 QP_ASSETS=$HOME/quake-assets/baseq3         QP_FILMS=idlogo.RoQ QP_FILM_FLOW=1 DYLD_LIBRARY_PATH=vendor .jac/cinematic-smoke

## draw_picture

Two frames, so the capture reads a presented picture.

## with entry

Just under a picture's time, so no step ever reads two.

## run_frames

Step the game `frames` times at 30 frames a second.

## press_key

A key press as the film sees it: let go, then held for a frame.

## film_flow

Com_Init: the id logo, then the introduction through nextmap.

A won training match: the postgame's third phase plays tier1.RoQ once.

Past the podium and the awards.

The final arena's win plays end.RoQ, which holds its last picture.

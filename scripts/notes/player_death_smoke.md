# player_death_smoke

Kill the player in each game through the real game loop and watch the level
run on around the body: it lies in its game's form touching nothing, a
missile lands, a door opens and closes, an alerted monster goes back to its
stand, saving is refused, and the buttons bring the player back. Then a
blow far past zero: the body's gibs fly and the player rides the head (Q1,
Q2) or is gone (Q3), and a Q2 body shot where it lies bursts then. Q3 shows
its dead player from outside, the body dying in view, and leaves the body
behind on the respawn; in q3dm17's nodrop void neither the player nor a bot
is gibbed by the blow that kills it. Captures qp_death_<game>.png,
qp_death_gib_<game>.png and qp_death_void_q3.png.

## run_for

Run `seconds` of the game at 20 frames a second.

## enter

Load `name`, in walk mode, with its opponents holding their fire.

## plain_door

A door the level opens and shuts by itself, if it has one.

## with entry

A monster on the player's trail when the player dies.

The body lies in its game's form, and the level runs on.

CG_CalcViewValues: Q3 renders its dead in third person, the
body in view, 40 units off (less against a wall) and 8 up.

Q1 Host_Savegame_f and Q2 SV_Savegame_f refuse a dead player.

A monster's missile already in the air lands.

ai_run / ai_checkattack: its enemy dead, it stands again.

The body lies on an item and takes nothing (the item furthest
from anyone else who might).

A door opens and shuts again while the player lies dead.

Coming back.

CopyToBodyQue: the body stays where it lay.

Q1 wants the buttons let go and then one pressed; Q2 any
button going down.

A blow far past zero bursts the body: GibPlayer's three gibs,
player_die's four, CG_GibPlayer's skull and ten pieces.

(Arena bots may have gibbed each other meanwhile.)

GibEntity: the body is gone from the death view.

The head has come to rest and the eye rides 8 above its
foot (ThrowHead view_ofs, PM_GIB viewheight).

A body shot where it lies goes on down and bursts then.

Q3 player_die: "never gib in a nodrop". q3dm17 floats in one.

A bot killed there is not gibbed either.

body_die: a later hit finds the body at GIB_HEALTH and bursts it.

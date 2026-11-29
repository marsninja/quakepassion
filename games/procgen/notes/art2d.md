# art2d

The 2D art: console fonts, the status bar's numbers and its backgrounds,
item, weapon and ammo icons, the status bar's face, plaques and menu
titles, crosshairs, level shots. Each picture is chosen from its name and
drawn at the size the game's own has.

Everything is drawn with the stroke font (games/procgen/glyphs.jac) and the
shapes of games/procgen/canvas.jac, cast in each game's colours: Quake's
bronze and rust, Quake II's green and amber, Quake III's chrome and red.

## look_of

Each game's looks: its numbers, its alternate (warning) numbers, its
icons and its text.

## font_sheet

A sheet of 16 by 16 characters, Quake's console font: the first half
the font, the second the same in its alternate colour. `transparent` is the
colour the game skips (Quake's black, a clear texel for Quake III).

Quake's small digits.

## prop_font

Quake III's proportional font (menu/art/font1_prop): each character drawn
in the box the game's table (PROP_MAP) gives it.

## big_character

One of the status bar's big characters: a digit, a minus, a colon or a
slash.

## icon

An icon, drawn from what its name says it shows.

## weapon_icon

A weapon's silhouette, side on: a stock, a body and a barrel whose length
and bulk the weapon's name decides.

## face

The face on Quake's status bar: grim and whole at full health (face1),
bloodied and bruised as health falls (to face5), a grimace in pain
(face_p*), and the powerups' faces.

Quake's face1 is the healthiest (Sbar_Init: sb_faces[4 - i] is face(i + 1)).

Eyes, brows and a mouth.

Blood, more the more hurt.

## panel

A background for a bar or a screen: a surface of the game's own kind,
framed by a raised border.

## screen

A screen the game draws behind its help or inventory: a dark glass in a
frame, with faint lines.

## plaque

A plaque of words, cast in the game's colours, over clear.

Small letters are drawn thin, or their strokes run together.

## carved_plaque

Quake's titles: a board of dark wood, its edge bevelled, the words cut
into it (dark in the cut, lit along its lower edge).

## crosshair

A crosshair: a cross, a ring, a dot or brackets, by its letter.

## level_shot

A level shot: the level's name over a view made of its seed, a sky over
rising shapes.

## words_of

Words a picture shows, from its name: a menu title's word, a plaque's.

## picture_2d

What a 2D picture called `name` (a path or a WAD lump's name) shows,
drawn at its size for `game`; None when it is not 2D art this draws.

## q3_weapon_colour

A weapon's colour in Quake III's icons and ammo boxes.

## weapon_sign

A weapon's sign in Quake III's icons: its rounds or what it throws (three
shells, a belt of bullets, a rocket, a grenade, a bolt, a coil, a ball of
plasma, the BFG's trefoil, a fist), drawn into `mask` within the square of
side `s` about (cx, cy).

## ring_around

A ring around the square of side `s` about (cx, cy).

## q3_icon

Quake III's icons by their names; None for one this does not know.

Health: a cross in a ring, green, yellow, red as it grows; the
mega health an M.

Armor: a breastplate, yellow or red; a shard a green diamond.

A weapon's sign; its ammo's the same sign in a frame.

## mark

A mark left on a wall, or a shadow: Quake III takes most of them away
from what is under them (white takes away the most), so they are white on
black; the plasma's scorch and blood are laid over by their coverage, in
their colours.

A small dark pit and a ragged ring of chipped paint.

Soot: dark in the middle, streaks running outward.

A splash: a ragged middle and drops thrown out of it.

## medal

A medal: a laurel ring and its sign (a skull for frags and excellence,
a fist for the gauntlet, cross hairs for accuracy and impressiveness,
crossed blades for victory).

## menu_art

Quake III's menu pieces by their names: round buttons with their word
(`_1` lit), arrows, frames and arcs, sliders and their knob, switches,
colour swatches, the skill marks and the cursor; None for the rest (titles
and logos stay plaques).

A red ball with a chrome rim, its word across it.

An arc of chrome round the menu's middle.

A skill: as many marks as its number.

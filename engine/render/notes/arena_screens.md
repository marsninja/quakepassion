# arena_screens

Q3's arena screens in its own 2D art, on the 640x480 virtual screen scaled
to the window's height and centred: the in-game scoreboard
(cg_scoreboard.c CG_DrawOldScoreboard), the single-player postgame menu
over the podium (q3_ui/ui_sppostgame.c UI_SPPostgameMenu) and the loading
screen (cg_info.c CG_DrawInformation).

## PROP_MAP

q3_ui/ui_atoms.c propMap: each character's column, row and width in
menu/art/font1_prop.tga (256x256, 27 units tall); -1 has no glyph.

## MEDAL_NAMES

ui_sppostgame.c: medal art and announcer lines by award, in order, and where
the medals stand along the top.

## AWARD_TIME

AWARD_PRESENTATION_TIME: each award takes the stage for two seconds.

## prop_width

Where a proportional string starts for its alignment.

## BoardLine

One scoreboard line (CG_DrawClientScore), ready to draw: `rank` counts
from 0; `skill` is a bot's skill (0 for the human); `icon` the character's
2D icon and `head` its head model, placed at `head_origin`.

## Screen

The virtual 640x480 screen on the window: scaled to its height, centred.

## fill

A solid rectangle (CG_FillRect) from a white texel.

## cell_text

A line in gfx/2d/bigchars (CG_DrawStringExt), `w` by `h` cells, with the
black drop shadow of CG_DrawBigString.

## prop_text

UI_DrawProportionalString in menu/art/font1_prop: `align` is "left",
"center" or "right"; `size` scales it (0.75 for UI_SMALLFONT).

## right_aligned

printf's %Ni: `value` right-aligned in `digits` columns.

## left_aligned

printf's %-Ns: `text` padded to `digits` columns.

## place_tint

CG_PlaceString colours: 1st blue, 2nd red, 3rd yellow.

## rank_highlight

CG_DrawClientScore's highlight behind the player's own line, by rank.

## draw_scoreboard

CG_DrawOldScoreboard for a free-for-all: "Fragged by" when a killer is
named, the player's place, the column headers, and a 40-unit line per
competitor with its bot skill icon, its head (the 3D head model with
cg_draw3dIcons, or the character icon), score, time and name. There is no
ping to show in a local game; instead each line lists its excellent,
impressive and gauntlet awards under the name, as counted on the match.

SB_HEADER: the score, time and name tabs (SB_SCORE_X, SB_TIME_X,
SB_NAME_X, each half a rating width in).

## draw_score_line

The bot skill marker (cgs.media.botSkillShaders).

CG_DrawHead: the head model turned to face the viewer, or its icon.

The awards counted for this competitor, small, under its name.

## Postgame

The postgame menu's state (postgameMenuInfo): three phases timed from
`start` — the finishers' names on the podium for five seconds, each award
presented for two, then the medals with the menu, replay and next buttons —
with the scoreboard lines along the top right.

## Postgame.tier

postgameMenuInfo.won and lastTier: what the win completed
(UI_TierCompleted; -1 for nothing) and the ladder's last tier.

## Postgame.update

Advance the phases to `now`; returns the sounds to play.

## Postgame.key

UI_SPPostgameMenu_MenuKey: a key skips the podium and then the awards;
once the buttons show, left and right choose among them. Returns the
button to act on ("menu", "replay" or "next"), or "".

## draw_loading_info

cg_info.c CG_DrawInformation: the arena's levelshot over the whole
screen, the levelShotDetail texture multiplied over it two and a half times
across and twice down (blendFunc GL_DST_COLOR GL_SRC_COLOR), what is being
loaded, and the lines about the game from 148 down, a line every 27.

UI_CENTER | UI_SMALLFONT | UI_DROPSHADOW.

## draw_postgame

UI_SPPostgameMenu_MenuDraw.

The finishers' names over their pads.

The menu, replay and next buttons, the focused one lit and pulsing.

ui_spScoreboard: three lines at the top right, rolling every 1.5 s
when there are more than three players.

## draw_medals

UI_SPPostgameMenu_DrawAwardsMedals: the first `shown` medals along the
top, each with its count (a percentage for accuracy) in yellow beneath.

## postgame_score_line

UI_SPPostgameMenu_MenuDrawScoreLine's text: "#rank: name score", with
"(tie)" before a shared rank.

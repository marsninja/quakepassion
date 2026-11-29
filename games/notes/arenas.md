# arenas

Q3's single-player arena ladder and bot roster, read from scripts/arenas.txt
and scripts/bots.txt exactly as the original UI and game module did.

## info_blocks

Brace-delimited `key value` blocks. Values may be quoted; `//` comments end a line.

## arena_limits

g_bot.c G_InitBots: the frag limit and the time limit in minutes a
single-player arena is played to, from its `fraglimit` and `timelimit` keys;
a missing key is no limit, and an arena with neither is played to 10 frags.

## ladder

The single-player order: training, then tiers of four, then the final.

## arena_loading_lines

cg_info.c CG_DrawInformation's lines for a local game: the map's message
(the arena's long name), the game type and the frag limit. An arena of the
single-player ladder says "Single Player"; any other map is run free for
all with twenty frags.

## ArenaProgress

Completed ladder arenas and their best finishing place, kept beside settings.

## next_arena

The arena after `name` in the single-player order, or "" at the end.

## ARENAS_PER_TIER

ui_local.h: the ladder's tiers are four arenas each.

## tier_arenas

The arenas UI_LoadArenas numbers as the tiers': those of type "single"
without a `special` tag, less any left over from whole tiers.

## tier_completed

ui_gameinfo.c UI_TierCompleted for the arena just won, given every
arena's best finish: 0 for the training arena, a tier's number (from 1) once
all four of its arenas have been won, one past the last tier for the final
arena, and -1 when nothing was completed.

## last_tier

UI_SPPostgameMenu_f's lastTier: the tiers, and one more for a final arena.

## info_value

q_shared.c Info_ValueForKey: a key's value in a `\key\value` string.

## info_with

q_shared.c Info_SetValueForKey: the string with `key` set to `value`
(the old pair removed, the new one added at the end).

## postgame_film

UI_SPPostgameMenu_MenuDraw's film for a completed tier, with the command
that follows it (`nextmap`): end.RoQ after the last tier and then nothing,
else the next tier's film (tier1.RoQ after the training arena) and then the
level menu.

## tier_video_due

UI_ShowTierVideo's test: a tier's film is shown once, `videos` being
g_spVideos' record of the ones already seen.

## AwardLog

ui_gameinfo.c UI_LogAwardData: the award totals kept across matches
(accuracy medals, impressives, excellents, gauntlet frags, frags and
perfects), in ~/.quakepassion-awards.txt.

## AwardLog.log

Add `amount` to an award's total (UI_LogAwardData) and save.

## AWARD_KINDS

ui_sppostgame.c's medals in presentation order.

## Medal

One medal of the postgame presentation: its kind and the number shown
under it (a percentage for accuracy).

## postgame_medals

UI_SPPostgameMenu_f's awards from the match: accuracy of 50% or better,
any impressives, excellents and gauntlet frags, a frags medal each time the
career total passes another hundred, and perfect. `career` is the frag
total before this match.

# clocks

Q2 digital clocks (g_misc.c). A func_clock counts up or down each second and
writes its time into a target_string, which spreads the text over its team of
target_character brushes by switching each one's texture frame: digits 0-9,
'-' 10, ':' 11, anything else 12. When a timer runs out the clock fires its
pathtarget, and restarts if flagged MULTI_USE.

## clock_text

func_clock_format_countdown: "%2i", "%2i:%02i" or "%2i:%02i:%02i".

## glyph_frame

target_string_use: each glyph shows the message character at its count.

## load_clocks

Build clocks, readouts and glyphs from a Q2 map's entities.

Glyphs may follow their string in the entity list; join them by team.

func_clock_reset: up from 0 to count, or down from count to 0.

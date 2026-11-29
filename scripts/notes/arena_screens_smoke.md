# arena_screens_smoke

Q3 arena presentation captures on q3dm7: the scoreboard with heads, skill
marks and awards; a bot typing with its talk balloon up; a bot beside a wall
lit from the light grid and, for comparison, full bright as before; a body
left behind and its gibs once shot apart; items thrown from a dying bot in
flight and landed; the five-skill settings row; and the postgame menu's
three phases over the podium, with the bots' end-of-level lines. Run
with HOME pointing somewhere disposable (the postgame logs career awards
there) and QP_GAME=q3 QP_ASSETS=<baseq3>.

## camera_at

A camera spot `reach` from `middle` with a clear view of it, looking at
it, or None.

## with entry

The effect scene's art, the talk balloon's among it.

Awards to show on the scoreboard lines.

A bot typing a chat line (BUTTON_TALK): the balloon over its head.

A bot dies holding a railgun and a quad: its drops are thrown.

Short of GIB_HEALTH, so the body stays whole until it is shot apart.

The body stays when the bot respawns; shot apart, it bursts into gibs.

The skill row at its fifth step.

The player wins; the podium and postgame menu follow.

The intermission: every bot that wants to says how the match went, over
the podium (BotChat_EndLevel, Con_DrawNotify).

A bot beside a wall, lit from the light grid, then full bright as
models were before. (Last: the grid is switched off for good, as saving
and restoring it hits a native Jac defect, see the report.)

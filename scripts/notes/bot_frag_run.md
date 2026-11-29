# bot_frag_run

A longer headless arena match to judge how hard bots fight. Every map in
QP_MAPS (default q3dm7, q3dm6, q3dm12) runs QP_SECONDS (default 180) of bot
against bot at the game skill QP_SKILL (0-4, default 2: Hurt Me Plenty), and
prints the frags, deaths and shots of each bot, the share of time it spent in
each battle node and with its enemy in sight, and how the frags were made.

## with entry

QP_SEED varies the bots' dice between runs of the same code.

No frag limit: the run measures the pace of a whole stretch of play.

Bots open doors by walking into their trigger fields (Touch_DoorTrigger).

Bobbing platforms carry bots across (q3dm19, q3tourney6).

What the bots say (ai_chat.c), as it would show.

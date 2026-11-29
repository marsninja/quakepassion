# monster_count

The level's monster total, as the intermission and help computer count it.

## monster_total

Q1 monsters.qc walkmonster_start and the like add each monster to
total_monsters, and so do monster_boss (Chthon) and monster_oldone
(Shub-Niggurath) themselves; Q2 monster_start counts every monster but the
AI_GOOD_GUY ones (misc_insane). Arena bots,
decorations and inert bodies are not monsters.

# bot_files_smoke

The original bot files through botlib's precompiler: every bot's character
with its item and weapon weights and chats, items.c, weapons.c and rnd.c.
Prints what each bot would fight with and go for with a fresh spawn's
inventory, and the lightning gun's weight either side of 768 units.

## with entry

$evalint(W_LIGHTNING*0.1) truncates 0.1 to an integer first.

rchat.c, syn.c and match.c, as every bot answers by them.

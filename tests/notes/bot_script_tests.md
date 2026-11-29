# bot_script_tests

botlib's precompiler and configs: bot files as botlib reads them.

## ITEM_FILES

fw_items.c's balance macros, over a character's #defines (sarge_i.c style).

## test the precompiler expands macros, evaluates $eval and follows includes

ARMOR_SCALE(20) with FS_ARMOR 2: balance(40, 10, 70); MZ keeps 0 for
ARMOR_SCALE(1)'s 2 - 30.

The character's W_KAMIKAZE came first, so fw_items.c keeps it.

A float's integer value is truncated before $evalint multiplies.

Strings join across white space; names, numbers and strings keep their kinds.

## test fuzzy weights take the case above the inventory and draw balanced weights

No armor: below case 10.

10 up to 100 armor falls in case 100 (botlib's integer blend scale is 0).

FuzzyWeightUndecided draws within balance(30, 0, 60).

The scout's switch falls to its default of 0 with a scout.

A switch without a default gets botlib's zero one.

## test chats fill their variables and random strings and say each line once a while

Random strings nest and fill the same variables.

BotChooseInitialChatMessage avoids lines said in the last 20 seconds.

BotEnterChat removes the tildes and says it with the bot's name.

EasyClientName: no spaces, clans, Mr or capitals.

## REPLY_FILES

syn.c, match.c and rchat.c in little.

## test synonyms, match templates and reply chats load as botlib reads them

The precompiler's "\\x19" and joined strings make EC": " one string.

Reply chats, their keys and messages last read first.

## test chat lines are matched, their synonyms replaced, and answered by the reply chat that fits best

UnifyWhiteSpaces, StringContainsWord, StringReplaceWords.

A synonym that is the first word in other letters counts as there
already (the comparison ignores case), so only the abbreviation goes.

BotFindMatch: the chat line's envelope, and a game message.

BotReplyChat.

## test a chat its file does not hold is told apart from one it does

The game's default character names a chat of this name in a file that has none.

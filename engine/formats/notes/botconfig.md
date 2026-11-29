# botconfig

botlib's configurations read from precompiled bot scripts: fuzzy weights
(be_ai_weight.c ReadWeightConfig and FuzzyWeight), item info (be_ai_goal.c
LoadItemConfig over items.c), weapon info (be_ai_weap.c over weapons.c),
initial chats (be_ai_chat.c BotLoadInitialChat over bots/*_t.c) and random
strings (BotLoadRandomStrings over rnd.c).

## MAX_INVENTORYVALUE

be_ai_weight.c: the value a `default` case stands for.

## TokenCursor

A reader over precompiled tokens.

## TokenCursor.check

Takes `text` when it comes next (PC_CheckTokenString).

## TokenCursor.signed_number

A number, with its sign (a minus is a separate token).

## WeightDice

The dice fuzzy weights draw with (random() in botlib).

## FuzzySeparator

One case of a fuzzy weight switch (fuzzyseperator_t): the inventory
`index` switched on, the `value` it is below, and either a nested switch
(`child`, its cases in order) or a weight, a `balance(weight, min, max)`
weight ranging from `low` to `high`.

## fuzzy_weight

be_ai_weight.c FuzzyWeight_r over a switch's cases from `k` on. Between
two cases the weights are mixed by a scale botlib figures in integers, so
it is always 0 and the later case's weight is taken whole.

## undecided_weight

be_ai_weight.c FuzzyWeightUndecided_r: as fuzzy_weight, but a balanced
weight is drawn at random within its range (a nested switch under the later
of two cases is still decided, as in botlib).

## WeightConfig

A weight config (weightconfig_t): named fuzzy weights.

## WeightConfig.find

FindFuzzyWeight: the weight's number, or -1.

## WeightConfig.weight

FuzzyWeight.

## WeightConfig.undecided

FuzzyWeightUndecided.

## read_weight_value

ReadValue: a number; a leading minus is warned about and dropped.

## read_fuzzy_weight

ReadFuzzyWeight: `balance(weight, min, max);` or `weight;`.

## read_separators

ReadFuzzySeperators_r: `(index) { case N: ... default: ... }`, with a
zero default added when the switch has none.

## read_weight_config

ReadWeightConfig: `weight "name" { switch(...) {...} }` or
`weight "name" { return ...; }`, one after another.

## read_structure

l_struct.c ReadStructure for the plain configs: `{ field value ... }`
where a value is a string, a (signed) number or a `{a, b, c}` array.

## ItemInfo

iteminfo_t: an item bots know (items.c).

## read_item_config

LoadItemConfig: every `iteminfo "classname" {...}`.

## read_weapon_names

be_ai_weap.c LoadWeaponConfig's weapon names by weapon number (the
`weaponinfo` structures; `projectileinfo` ones are passed over).

## ChatPart

A piece of a chat message: plain text, a variable (`number`) filled by
the chat's caller, or a random string (`text` names it, from rnd.c).

## ChatMessage

One chat message (bot_chatmessage_t) and when it was last said.

## read_chat_message

BotLoadChatMessage: strings, variable numbers and random string names
separated by commas, ending at a semicolon.

## chat_in_file

Whether a chat file holds a chat called `name` (case-insensitive).
BotLoadInitialChat says "couldn't find chat" and gives nothing back when it
does not: a character may name a chat its file does not have (the game's
own bots/default_c.c names `player` in a file that has none).

## read_initial_chat

BotLoadInitialChat: the chat types of the chat `name` (case-insensitive)
in a chat file, each with its messages.

## read_random_strings

BotLoadRandomStrings: `NAME = { message; message; }` lists.

## SynonymList

be_ai_chat.c bot_synonymlist_t: words that mean the same in a `context`
(syn.h CONTEXT_*), the first the one the others are replaced by, each with
the weight it is chosen by when a chat is worded.

## read_synonyms

BotLoadSynonyms: `[("word", weight), ("word", weight)]` lists inside
`CONTEXT { }` blocks, whose contexts add up when nested.

## MatchPiece

be_ai_chat.c bot_matchpiece_t: a piece of a match template, either a
variable (`variable` its number) or one of several strings (MT_STRING).

## read_joined_string

A string, with the strings right after it: the precompiler joins
adjacent strings (match.c writes EC"(").

## read_match_pieces

BotLoadMatchPieces: variables and `"a"|"b"` string alternatives separated
by commas, up to the `end` token.

## MatchTemplate

be_ai_chat.c bot_matchtemplate_t: what a line of chat or console text has
to look like to be a message of `kind` and `subtype`, in a match `context`
(match.h MTCONTEXT_*).

## read_match_templates

BotLoadMatchTemplates: `CONTEXT { pieces = (type, subtype); ... }`.

## RCKFL_AND

be_ai_chat.c reply chat key flags.

## ReplyKey

be_ai_chat.c bot_replychatkey_t: one key of a reply chat: a word to be
found (`text`), a match template with variables (`pieces`), the bot's own
name, a list of bot names, or the bot's gender; with RCKFL_AND it must hold
and with RCKFL_NOT it must not.

## ReplyChat

be_ai_chat.c bot_replychat_t: the keys a message is answered by, the
priority among the reply chats that fit, and the answers.

## check_word

Takes the word `name` when it comes next as a bare word.

## read_reply_chats

BotLoadReplyChat: `[keys] = priority { message; message; }`. Botlib
links each key, message and reply chat in at the head of its list, so they
are kept here last read first, the order it goes through them in.

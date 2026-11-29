# bot_chat

What Q3 bots say, after be_ai_chat.c and ai_chat.c. A bot's character has
its initial chats by type (game_enter, kill_rail, death_insult, ...), each a
list of messages built from text, the chat's variables (the victim's name,
the weapon...) and rnd.c's random strings, which may hold more. A bot chats
at most every 25 seconds (TIME_BETWEENCHATTING), as likely as its character's
CHARACTERISTIC_CHAT_* tendencies, and stands still while it types
(AINode_Stand) before the line goes out as `say`: "Name: text".

Bots also answer what is said (BotReplyChat). Every chat line reaches each
bot as a console message; rchat.c's reply chats are tried against it, each a
set of keys (words, match templates with variables, the bot's name or
gender) with a priority and answers, and syn.c's synonyms reword what is
matched and what is said.

## TIME_BETWEENCHATTING

ai_chat.c and be_ai_chat.c.

## BotChatState

A bot's chat state (bot_chatstate_t with ai_chat.c's bookkeeping): the
message it is typing, when it last chatted, and when it entered the game
and whether it has greeted it (entergame_time, entergamechat). It lasts
the whole match, unlike the bot's state, which each respawn renews.

## BotChatState.console

The console messages waiting to be read (bot_consolemessage_t) and the
last chat line of the match queued.

## CONTEXT_NORMAL

syn.h synonym contexts and match.h match contexts and types.

## CHAT_EC

g_cmds.c G_Say's escape character between a name and what it says.

## ConsoleMessage

be_ai_chat.c bot_consolemessage_t for a chat line (CMS_CHAT): who said
it, the line as every client gets it and when it came.

## ChatMatch

be_ai_chat.c bot_match_t: a string and where its match variables lie in
it.

## ChatMatch.variable

BotMatchVariable.

## unify_white_spaces

be_ai_chat.c UnifyWhiteSpaces: runs of anything but letters, digits and
( ) ? : ' / , . [ ] - _ + = become one space, and those at either end go.

## string_contains

be_ai_chat.c StringContains without regard to case: where `part` first
is in `text`, or -1.

## string_contains_word

be_ai_chat.c StringContainsWord without regard to case: where `word`
first stands in `text` as whole words (ended by a space, full stop, comma,
exclamation mark or the end; begun at the start or after one of those), or
-1.

## string_replace_words

be_ai_chat.c StringReplaceWords: every `synonym` in `text` becomes
`replacement`, except where it is part of a `replacement` already there.

## replace_synonyms

be_ai_chat.c BotReplaceSynonyms: in the lists of the `context`, every
synonym becomes the list's first word.

## replace_weighted_synonyms

be_ai_chat.c BotReplaceWeightedSynonyms: in each list of the `context`
one word is drawn by weight and the others become it.

## replace_reply_synonyms

be_ai_chat.c BotReplaceReplySynonyms: word by word, a word that begins a
synonym of the `context` (and not the list's first word) is replaced by the
first word, once.

## strings_match

be_ai_chat.c StringsMatch: whether `found.text` is the match `pieces`
one after another, filling in where the variables lie. A string piece is
any of its alternatives (an empty one always fits) found right where the
last piece ended, or anywhere further on when a variable comes before it.

## find_match

be_ai_chat.c BotFindMatch: the first match template of the `context`
that `text` fits, with its variables; None when none does.

## reply_chat

be_ai_chat.c BotReplyChat: type an answer to `message`. Of the reply
chats whose keys fit (in botlib's order, each key in turn: one that must
hold and does not, or must not and does, rules the chat out; any other that
holds rules it in), the one with the highest priority that has a message
gives it: a random one of those not said in the last 20 seconds. The
answer's variables are the match variables of the chat's keys, with the
bot's own `name` as variable 6 and the speaker's as 7, reworded by the
synonyms of the `vcontext`; the whole by the weighted synonyms of the
`mcontext`. False when no reply chat fits.

A random one among as many as are not recently said (botlib counts
those, then takes that many steps down the whole list).

## chat_time

ai_chat.c BotChatTime: how long a bot types (always two seconds).

## random_string

be_ai_chat.c RandomString: one of the named random strings.

## construct_chat

BotConstructChatMessage: a message's text with its variables filled in
and random strings chosen, those in turn expanded, up to ten deep, and its
words drawn among the `synonyms` of the message context `mcontext`. The
variables of a `reply` are reworded by the reply synonyms of `vcontext`.

A variable is reworded on its way in: a reply's by the
reply synonyms, any other by those of its context.

BotExpandChatMessage ends by wording the message with the weighted
synonyms of its context.

## choose_chat

BotChooseInitialChatMessage: a random message of the type not said in the
last 20 seconds, or else the one said longest ago.

## initial_chat

BotInitialChat: type a message of the chat type with its variables from
the character's `chats` and the `randoms` strings; False when the character
has none of that type.

BotAI_BotInitialChat words it in BotSynonymContext's context.

## enter_chat

BotEnterChat for `say`: the line everyone sees (G_Say: the name, then the
text in green) with BotRemoveTildes' tildes gone, or "" when there is
nothing typed. The typed message is cleared.

## easy_client_name

ai_dmq3.c EasyClientName: a player's name as bots write it: no spaces,
clan brackets or "Mr" prefix, lower case letters, digits and underscores.

Q3 color codes (^N) are not part of the name.

## weapon_name_for_means

ai_chat.c BotWeaponNameForMeansOfDeath, from how a player died.

## random_weapon_name

ai_chat.c BotRandomWeaponName.

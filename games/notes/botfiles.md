# botfiles

Q3 botlib bot files (botfiles/ in the game's pk3s). A character file holds
`skill N { KEY value }` blocks for skills 1, 4 and 5; be_ai_char.c loads an
exact block or interpolates the float characteristics between 1 and 4 (or 4
and 5), and fills anything missing from bots/default_c.c. The character
names its item and weapon weight files and its chat file, which, like items.c,
weapons.c and rnd.c, go through botlib's precompiler (engine/formats).

## BotFiles

The botfiles folder of the game's assets, and what has been read from it:
script texts by path (relative to botfiles/, as botlib's PC_SetBaseFolder
makes them), weight configs by path, the item and weapon configs, the
random strings and chats. Without a `library` only `texts` are known.

## BotFiles.text

A script's text, "" when there is none.

## BotFiles.sources

A script and everything it includes, by path.

## BotFiles.weight_config

ReadWeightConfig, once per file.

## BotFiles.item_config

LoadItemConfig("items.c").

## BotFiles.weapon_names

LoadWeaponConfig("weapons.c")'s names by weapon number.

## BotFiles.random_strings

BotLoadRandomStrings("rnd.c").

## BotFiles.read_replies

BotSetupChatAI's rchat.c, syn.c and match.c, read once: every bot
answers from the same reply chats, as in botlib.

## BotFiles.initial_chat

BotLoadInitialChat: the chat `name`'s types in a chat file. Each bot
keeps its own copy, as it marks the messages it has used.

BotLoadInitialChat's own complaint: the bot is left with
nothing to say rather than the level with no bot.

## skill_blocks

`skill N { KEY value }` blocks, keyed by skill.

## values_at

be_ai_char.c BotLoadCharacter: an exact skill block, or float values
interpolated between the neighbouring authored skills.

## bounded

be_ai_char.c Characteristic_BFloat: a float characteristic kept within
[`low`, `high`], or `fallback` when missing.

## character_from

Build a bot's character from its aifile at a Q3 skill level (1-5); with
`files`, its fuzzy weights and chats too (ai_main.c BotAISetupClient).

## attach_bot_files

The character's weights and chats (BotLoadItemWeights with
ItemWeightIndex, BotLoadWeaponWeights with WeaponWeightIndex,
BotLoadChatFile).

# bot_weights

What a Q3 bot's fuzzy weights read: its inventory as botlib numbers it
(botfiles/inv.h), filled by ai_dmq3.c BotUpdateInventory and, in a fight,
BotUpdateBattleInventory; and be_ai_weap.c BotChooseBestFightWeapon over
the character's weapon weights.

## INVENTORY_ARMOR

botfiles/inv.h inventory indices.

## BOT_INVENTORY_SIZE

be_ai_goal.c MAX_ITEMS: the size of a bot's inventory.

## INVENTORY_WEAPONS

Each Q3 weapon's inventory index and its ammo's, by the game's weapon key.

## INVENTORY_POWERUPS

The powerups by the game's kinds.

## bot_inventory

ai_dmq3.c BotUpdateInventory: armor, weapons owned, ammo, health, the
holdable item and the powerups running.

## battle_inventory

ai_dmq3.c BotUpdateBattleInventory: the enemy's height over the bot and
its horizontal distance (from origin to origin).

## best_fight_weapon

be_ai_weap.c BotChooseBestFightWeapon: the weapon number whose fuzzy
weight is highest (the lowest number among equals), 0 when none weighs
anything. `numbers` gives each weapon number's weight in `weights` (the
character's WeaponWeightIndex).

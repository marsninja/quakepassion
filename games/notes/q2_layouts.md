# q2_layouts

Quake II's 2D screens as the game wrote them: the help computer as a
layout program (p_hud.c HelpComputer, drawn by the client's
SCR_ExecuteLayoutString), the inventory list (cl_inv.c CL_DrawInventory) and
the item it has selected (g_cmds.c SelectNextItem, ValidateSelectedItem).

## help_skill

p_hud.c HelpComputer's skill word.

## layout_text

A layout string argument: quotes would end it early, so they go.

## help_tallies

The tallies line under " kills     goals    secrets"
("%3i/%3i     %i/%i       %i/%i").

## help_computer_layout

HelpComputer: help.pcx with the skill, the level name, the primary and
secondary objectives (game.helpmessage1/2) and the kill, goal and secret
counts.

## Q2_INVENTORY_ORDER

g_items.c itemlist order for what the inventory lists: armor, power armor,
weapons (the hand grenades are the "Grenades" ammo), ammo, stored
powerups, keys. Each entry is (inventory kind, pickup name).

## Q2_USABLE_ITEMS

g_items.c: the itemlist entries with a `use` function, which
SelectNextItem stops at and invuse uses, and their status bar icons
(STAT_SELECTED_ICON). Armor, the other ammo and keys have none.

## Q2_KEY_NUMBERS

client/keys.h: Quake II's key numbers for the keys named rather than
typed (a character's number is its code). CL_DrawInventory shows the
lowest-numbered key bound to an item.

## q2_key_number

A key's Quake II number: its character's code, or its name's in keys.h
(a key Quake II never had sorts after them all).

## q2_item_hotkeys

CL_DrawInventory's search of the bindings: for each "use <item>" binding
(compared without case), the lowest-numbered key that holds it. `names` and
`bindings` are the bound keys and what each is bound to.

## q2_item_counts

pers.inventory[] for the itemlist entries the inventory lists: worn armor
as its points, each owned weapon as one, everything else by its count.

Worn armor is one item whose count is its points (ArmorIndex).

## q2_step_item

g_cmds.c SelectNextItem and SelectPrevItem with every item flag
(invnext, invprev): from `selected`, the next carried item with a use in
itemlist order (`step` 1) or the one before (-1), wrapping round; "" when
nothing carried can be used (selected_item -1).

From no selection the scan starts off the end it walks away from.

## q2_validate_item

g_cmds.c ValidateSelectedItem: the selection stands while the player
carries it; otherwise the next usable item takes its place.

## q2_inventory_rows

What CL_DrawInventory lists for `player`: every carried item with its
count in itemlist order, the key bound to "use <item>" (`hotkeys`, from
q2_item_hotkeys) and the selected item marked.

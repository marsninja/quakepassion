# menu

Pause menu and archive-backed map catalogue: a tab for each game, the
content packs installed for it, and the maps of the pack chosen.

## SETTING_PITCH

The settings rows' pitch: all of them above the buttons under the list.

## game_directory

The search path of what a game is playing (engine/assets/content.jac).

## loose_maps

The map files lying loose in a folder's maps/, named as archives name
them (maps/<name>.bsp).

## note_level

A Quake or Quake II map file a pack lists: its name, and the title its
worldspawn gives it. Quake's brush models for items are not levels.

## map_entity_text

A map file's entities: Quake's lump table follows its four-byte version,
Quake II's follows its magic and version. Their text is bytes, not UTF-8.

## is_q1_level

Quake also stores standalone brush models under maps/*.bsp.

## map_title

The name a map gives itself, its worldspawn's `message`: "" when it has
none, or only a key into the re-release's string tables ($map_...).

## LevelMenu

The pause menu: the level list, the settings and the controls (Q1/Q2
Customize Controls). Its 720 by 610 panel is laid out for a 1280 by 720
window and stays centred in the live one.

## LevelMenu.seed_text

Passion's seed as typed, and the characters typed this frame (the
app hands them over while the menu is open).

## LevelMenu.passion_engine

The engine Passion's run is made by: essences (v4) or prefabs.

## LevelMenu.pack

The chosen game's installed packs, and the one whose maps are listed.

## LevelMenu.listed_maps

A pack's maps and their titles, by pack id, once listed.

## LevelMenu.scan

List the chosen game: its installed packs, and the maps of the one it
is playing.

## LevelMenu.chosen_pack

The id of the pack whose maps are listed; "" for Passion.

## LevelMenu.choose_pack

List another of the game's packs.

## LevelMenu.list_maps

List the chosen pack's own maps: those in its folder, not the ones
beneath it. Each is named by its file and titled by its worldspawn, with
a pack's start map first.

## LevelMenu.roll_seed

A fresh seed for Passion, from the clock.

## LevelMenu.choose_seed

The run the typed seed starts: its first level is the one loaded.

## LevelMenu.show_run

The seed of the Passion run a level belongs to, typed in.

## LevelMenu.read_pack

Read a pack's archives for its maps and their titles.

Map files lying loose beside the paks.

## LevelMenu.order_arenas

Q3 lists its single-player ladder first, with names and best finishes.

## LevelMenu.place

Where the panel's 1280 by 720 layout sits in a `width` by `height`
window.

## LevelMenu.box

A rectangle in panel coordinates.

## LevelMenu.label

Text in panel coordinates.

## LevelMenu.show

Open one page: "levels", "settings" or "controls".

## LevelMenu.update

Returns load, quit, a settings or controls action, or an empty string.
Escape is handled by the app.

## LevelMenu.update_seed

Passion's page: digits typed into the seed, Backspace taking one
away, the dice for a fresh one, and Enter (or the button) to start the
run.

## LevelMenu.update_controls

M_Keys_Key: Up and Down choose an action, Enter (or a click on the
chosen one) waits for the key to bind to it, Backspace and Delete clear
its keys.

## LevelMenu.draw

The game's packs, beside its maps.

## LevelMenu.draw_seed

Passion's page: the seed of the run, and how a run goes.

## LevelMenu.draw_controls

M_Keys_Draw: each action with the keys bound to it.

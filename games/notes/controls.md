# controls

Each game's controls as data: the actions its Customize Controls menu lists
(Q1 and Q2 menu.c bindnames, Q3 ui_controls2.c g_bindings) and the bindings
QuakePassion adds after the game's own default.cfg.

The layer keeps the originals' keys and adds what later ports settled on: the
WASD keys, the mouse wheel changing weapons, quick save and load where the
game had none, and the engine's own tools (F3 overlay, F4 walk / fly). A game
without a default.cfg (Passion, or missing archives) starts from a complete
layout in the same spirit.

## GAME_CONTROL_ACTIONS

(command, label) rows of the controls menu for each game.

## ENGINE_CONTROL_ACTIONS

The engine's own actions, listed after the game's.

## GAME_BINDING_LAYERS

The bindings QuakePassion adds after each game's default.cfg.

## FALLBACK_BINDINGS

A complete layout for a game that ships no default.cfg.

## control_actions

The controls menu's rows for `game`: its own actions, then the engine's.

## binding_layer

What runs after `game`'s default.cfg (or, when it has none, instead).

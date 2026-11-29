# console_bindings_tests

## run_config

Cbuf_Execute as the app runs it: the shell's own commands, then the keys'
and the input layer's.

## test a game's default.cfg binds keys, and the layer and the console rebind them

Unknown commands and cvars print, as the originals did.

The written lines rebuild the same bindings.

## test a smoke run keeps the validation window whatever default.cfg asks for

Quake II's default.cfg asks for fullscreen.

## test buttons build the move as CL_BaseMove: walking, running and two keys on one button

CL_KeyState: half the frame on the frame a key goes down, then all of it.

cl_run is on: forward runs at the full speed.

A press and release inside one frame still counts (CL_KeyState 0.25).

Arrow keys turn at cl_yawspeed.

## test the console edits a line, runs it, remembers it and completes names

Keys the console does not use run their bindings.

## test the controls menu lists each game's actions, then the engine's

The engine's seven actions follow the game's own.

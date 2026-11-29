# models

Models from the games' archives, for looking at: Quake's MDL, Quake II's
MD2 and Quake III's MD3, read by the engine's own parsers.

## ModelLook

A model as the viewer shows it.

## ModelLook.frame_name

What a frame is called (the first surface's name for it).

## ModelLook.edges

The edges of every triangle at a frame, each once, as pairs of points.

## ModelLook.bounds

The box round the model at a frame: [low, high].

## is_model

Whether a file is a model this reads.

## load_model

A model from a game's archives, or none when it does not read.
